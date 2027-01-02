"""Validate both x64 studies. Regenerate the tables and charts with --write."""

import csv
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
STUDY = HERE.parent
sys.path.insert(0, str(STUDY))
from cpu.metrics import collect, labels, summarize
from native_chart import chart
from release05.report import TASKS, value

sys.path[:0] = [str(STUDY.parent / "benchmarks" / d) for d in ("native10", "extended")]
import cases
import order
import run


def read(name):
    return json.loads((HERE / (name + ".json")).read_text())


def save(name, text):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def table(title, cols):
    return [
        "",
        "## " + title,
        "",
        "| Workload | " + " | ".join(cols) + " |",
        "|---|" + "---:|" * len(cols),
    ]


def controls(host, data):
    raw = read(host + "-control")
    prev = raw["binaries"]["previous"]
    if host == "windows":
        assert prev == prior["binaries"]["ftftlc"]["native"]
        assert raw["previous_compiler"] == prior["compilers"]["ftftlc"]["sha256"]
    asm = (HERE / "loops.asm").read_text()
    for cc in ("previous", "ftftlc", "clang", "gcc"):
        h = raw["binaries"][cc]
        if cc != "previous":
            assert h == data["binaries"][cc]["native"]
        if cc != "gcc":
            assert asm.count("# Worker SHA-256 " + h) == 2
    inputs = raw["inputs"]
    for key in ("fir", "varints"):
        for ext, digest in inputs[key].items():
            assert digest == data["sources"]["build/cpu/fixtures/" + key + ext]
    both = ["previous", "ftftlc"]
    four = both + ["clang", "gcc"]
    metrics = ["cpu_us", "cycle_units"]
    if host == "linux":
        metrics.append("instructions")
    rows = table(
        "Same-session controls",
        [
            "Previous µs",
            "Locked µs",
            "Clang µs",
            "GCC µs",
            "CPU change",
            "Cycle change" if host == "linux" else "Cycle-unit change",
        ]
        + (["Instruction change"] if host == "linux" else []),
    )
    assert inputs.keys() == raw["results"].keys()
    for key in inputs:
        records = raw["results"][key]
        assert set(records) == set(four if key.startswith("varints-") else both)
        cells = []
        results = {}
        for cc in four:
            if cc not in records:
                cells.append("—")
                continue
            r = results[cc] = summarize(key, records[cc])
            if host == "linux":
                r["instructions"] = median(
                    x["instructions"] / x["repeats"] for x in records[cc]["samples"]
                )
                assert r["instructions"] > 0
            cells.append(f'{r["cpu_us"]:.4f} ± {r["cpu_mad_pct"]:.1f}%')
        for metric in metrics:
            cells.append(f'{100*(results["ftftlc"][metric]/results["previous"][metric]-1):+.2f}%')
        rows.append(f"| {key} | " + " | ".join(cells) + " |")
    return rows


def compare(measurements, metric):
    ratios = [
        geometric_mean(row[c][metric] / row["ftftlc"][metric] for row in measurements.values())
        for c in ["default", *labels[2:]]
    ]
    wins = sum(
        row["ftftlc"][metric] < min(row[c][metric] for c in labels[2:])
        for row in measurements.values()
    )
    return ratios, wins


def publish(host):
    win = host == "windows"
    data = read(host)
    sources = dict(data["sources"])
    if win:
        assert data["profile"] == prior["profile"]
        for cc in labels[2:]:
            assert data["compilers"][cc] == prior["compilers"][cc]
        assert trace["client"] == read("../windows/fir/trace")["client"]
    else:
        assert "WSL2" in data["os"]
        sources.pop("study/cpu/linux_perf.py")
    assert sources == prior["sources"] and data["workers"] == prior["workers"]
    first = read(host + "-first")
    assert all(first[k] == v for k, v in data.items() if k != "results")
    initial = collect(host, first, trace if win else None)
    result = collect(host, data, trace if win else None)
    platform = "Windows 11" if win else "Ubuntu 24.04 on WSL 2"
    instr = "Estimated instructions" if win else "Retired instructions"
    save(
        host + ".svg",
        chart(
            result,
            title=platform + " x64 at -O3 on Ryzen 9 9950X3D",
            heading=platform + "   /   AMD Ryzen 9 9950X3D",
            build_label="FTFTLC -lockcputype   ·   Others -march=native",
            instructions=instr,
            footer="All builds at -O3   ·   Median process CPU time per call   ·   "
            + (
                "Separate DynamoRIO counts on the timed executables"
                if win
                else "Grouped user counters on each timed Linux worker"
            ),
        ),
    )
    buf = StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["workload", "compiler", *result["fir"]["ftftlc"]])
    for key, row in result.items():
        for cc, r in row.items():
            writer.writerow([key, cc, *(f"{x:.7f}" for x in r.values())])
    save(host + ".csv", buf.getvalue())
    rows = [
        f"# {platform} x64 on AMD Ryzen 9 9950X3D",
        "",
        f"[Methods and assembly](README.md) · [CSV]({host}.csv) · [Raw samples]({host}.json) · [Controls]({host}-control.json)"
        + f" · [First pass]({host}-first.json)"
        + (" · [Counts](trace.json)" if win else ""),
        "",
        "All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Clang and GCC added `-march=native`. Each ratio is the geometric mean of the other build’s median divided by locked FTFTLC’s median across the 15 workloads. Wins count lower locked medians against all three external compilers.",
        "",
        "| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    metrics = {"cpu_us": "Process CPU time (µs)", "instructions": instr}
    if not win:
        metrics["cycle_units"] = "User cycles"
    for metric, title in metrics.items():
        ratios, wins = compare(result, metric)
        rows.append(f"| {title} | " + " | ".join(f"{r:.3f}×" for r in ratios) + f" | {wins}/15 |")
    rows += [
        "",
        f"![{platform} timings and instructions]({host}.svg)",
        "",
        "Values are medians per call. Bold marks the lowest before rounding. Negative changes indicate lower values for locked FTFTLC. Timing dispersion is median absolute deviation divided by the median.",
    ]
    cols = ["Default", "Locked", "FTLC 0.6.2", "Clang", "GCC"]
    for metric, title in metrics.items():
        rows += table(title, [*cols, "vs Clang"])
        for task, row in result.items():
            nums = [row[cc][metric] for cc in labels]
            cells = [f"**{value(n,metric)}**" if n == min(nums) else value(n, metric) for n in nums]
            rows.append(
                f"| {TASKS[task]} | " + " | ".join(cells) + f" | {100*(nums[1]/nums[3]-1):+.2f}% |"
            )
    rows += table("Timing dispersion", cols)
    for task, row in result.items():
        rows.append(
            f"| {TASKS[task]} | "
            + " | ".join(f'{row[cc]["cpu_mad_pct"]:.2f}%' for cc in labels)
            + " |"
        )
    rows += [
        "",
        "## Timing repeatability",
        "",
        "Both passes use the same executables. The second pass supplies the headline results. MAD here is the median of the 15 locked timing dispersions. A small advantage within the observed variation can reverse on another run.",
        "",
        "| Pass | Locked MAD | vs FTLC | vs Clang | vs GCC | CPU wins |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for name, measurements in (("First", initial), ("Repeat", result)):
        ratios, wins = compare(measurements, "cpu_us")
        ratios = ratios[1:]
        mad = median(row["ftftlc"]["cpu_mad_pct"] for row in measurements.values())
        rows.append(
            f"| {name} | {mad:.2f}% | "
            + " | ".join(f"{r:.3f}×" for r in ratios)
            + f" | {wins}/15 |"
        )
    if not win:
        drift = max(
            abs(result[k][c]["instructions"] / initial[k][c]["instructions"] - 1)
            for k in TASKS
            for c in labels
        )
        rows += [
            "",
            f"The largest change in median retired instructions across the 75 workload and compiler pairs between passes was {drift:.5%}.",
        ]
    rows += table("First pass with background load (µs)", cols)
    for task, row in initial.items():
        rows.append(
            f"| {TASKS[task]} | "
            + " | ".join(
                f'{row[cc]["cpu_us"]:.4f} ± {row[cc]["cpu_mad_pct"]:.1f}%' for cc in labels
            )
            + " |"
        )
    rows += controls(host, data)
    save(host + ".md", "\n".join(rows) + "\n")
    print(platform)
    print(
        "\n".join(
            row
            for row in rows
            if row.startswith(
                ("| Process", "| Estimated", "| Retired", "| User", "| fir", "| varints")
            )
        )
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    prior = read("../windows/fir/windows")
    trace = read("trace")
    inputs = read("windows-control")["inputs"]
    assert inputs == read("linux-control")["inputs"]
    assert set(inputs) == {
        "varints",
        "fir",
        "varints-shuffled",
        "varints-grouped",
        "fir-asymmetric",
    }
    with TemporaryDirectory() as tmp:
        run.D = run.F = Path(tmp)
        (run.F / "varints.ref").write_bytes(cases.fixtures()["varints"][2])
        for key in order.prepare():
            if key.startswith("varints-"):
                for ext in (".bin", ".ref"):
                    assert run.sha((run.F / (key + ext)).read_bytes()) == inputs[key][ext]
    calibration = (HERE / "calibration.txt").read_text().splitlines()
    assert len(calibration) == 3
    for line in calibration:
        small, large, diff = map(int, line.split())
        assert large - small == diff and abs(diff - 200_000_000) <= 20_000
    for host in ("windows", "linux"):
        publish(host)
