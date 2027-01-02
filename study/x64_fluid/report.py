"""Validate both x64 studies. Regenerate the tables and charts with --write."""

import csv
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys
from xml.etree import ElementTree as ET

HERE = Path(__file__).resolve().parent
STUDY = HERE.parent
sys.path.insert(0, str(STUDY))
from cpu.metrics import collect, labels, summarize
from native_chart import chart
from release05.report import TASKS, value, COLORS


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


names = {
    "previous": "PR #40 locked",
    "default": "FTFTLC default",
    "ftftlc": "FTFTLC locked",
    "ftlc": "FTLC 0.6.2",
    "clang": "Clang",
    "gcc": "GCC",
}


def sdk_chart(platform, results):
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        width="1040",
        height="448",
        viewBox="0 0 1040 448",
        role="img",
    )
    ET.SubElement(svg, "title").text = (
        "7-Zip LZMA on " + platform + " x64. Median process CPU milliseconds per buffer."
    )

    def rect(x, y, w, h, fill):
        ET.SubElement(
            svg, "rect", x=str(x), y=str(y), width=str(w), height=str(h), fill=fill, rx="3"
        )

    def text(x, y, msg, size=15, bold=False, right=False):
        ET.SubElement(
            svg,
            "text",
            x=str(x),
            y=str(y),
            fill="#172f49",
            **{
                "font-family": "Arial, sans-serif",
                "font-size": str(size),
                "font-weight": "700" if bold else "400",
                "text-anchor": "end" if right else "start",
            },
        ).text = msg

    rect(0, 0, 1040, 448, "white")
    text(24, 38, "7-Zip 26.06   /   " + platform + " x64", 24, True)
    text(1016, 38, "Process CPU time in ms   ·   Shorter is faster", 16, False, True)
    text(
        24,
        68,
        "Ryzen 9 9950X3D    ·    1.0625 MiB plain data    ·    1 MiB dictionary    ·    Single thread    ·    All builds at -O3",
    )
    for j, key in enumerate(("encode", "decode")):
        x = 24 + j * 504
        rect(x, 89, 480, 315, "#f0f4f8")
        text(x + 16, 120, "LZMA " + key, 20, True)
        top = max(r["cpu_us"] for r in results[key].values())
        for i, c in enumerate(names):
            y = 154 + 43 * i
            t = results[key][c]["cpu_us"]
            text(x + 16, y, names[c], 15, c == "ftftlc")
            rect(x + 166, y - 14, 214 * t / top, 16, ["#8998a9", "#529f90", *COLORS][i])
            text(x + 462, y, f"{t/1000:.3f}", 15, True, True)
    text(
        24,
        432,
        "Each panel has its own scale. Locked builds use -lockcputype. FTLC, Clang and GCC use -march=native.",
    )
    ET.indent(svg)
    return ET.tostring(svg, encoding="unicode") + "\n"


def controls(host, main, prior, platform):
    aux = read(host + "-control")
    apple = read("../apple_fluid/control")
    assert aux["archive"] == apple["archive"] and aux["inputs"] == apple["inputs"]
    for path, digest in apple["sources"].items():
        assert aux["sources"][path] == digest
    for path in ("study/apple_fluid/worker.c", "study/apple_fluid/generate.cpp"):
        assert aux["sources"][path] == sha256((STUDY.parent / path).read_bytes()).hexdigest()
    assert aux["common_flags"] == ["-DZ7_ST"]
    assert aux["workers"].keys() == names.keys() == aux["compilers"].keys()
    assert aux["prior_native"] == prior["binaries"]["ftftlc"]["native"]
    assert aux["compilers"]["previous"]["flags"] == ["-O3", "-lockcputype"]
    for cc in labels:
        assert aux["compilers"][cc] == main["compilers"][cc]
    asm = (HERE / "loops.asm").read_text()
    for h in (
        aux["prior_native"],
        main["binaries"]["ftftlc"]["native"],
        aux["workers"]["previous"],
        aux["workers"]["ftftlc"],
    ):
        assert "# Worker SHA-256 " + h in asm
    win = host == "windows"
    if win:
        sdk = read("sdk-trace")
        assert (
            sdk["workers"] == aux["workers"]
            and sdk["client"] == trace["client"]
            and sdk["flags"] == trace["flags"]
        )
        for op in ("encode", "decode"):
            probes = sdk["checks"][op]
            assert probes.keys() == names.keys()
            assert all(p["plain_dr"] == p["counter"] for p in probes.values())
            assert any(not p["counter"]["verified"] for p in probes.values())
    results = {}
    buff = StringIO()
    writer = csv.writer(buff, lineterminator="\n")
    writer.writerow(
        ["task", "compiler", "cpu_us", "wall_us", "cycle_units", "cpu_mad_pct", "instructions"]
    )
    for task in ("fluid", "encode", "decode"):
        row = results[task] = {}
        records = aux["results"][task]
        assert set(records) == ({"previous", "ftftlc"} if task == "fluid" else names.keys())
        for cc, record in records.items():
            r = row[cc] = summarize(task, record)
            if win:
                if task == "fluid":
                    counts = read("../x64_pair/trace") if cc == "previous" else trace
                    assert counts["binaries"]["ftftlc"]["native"] == (
                        aux["prior_native"] if cc == "previous" else main["binaries"][cc]["native"]
                    )
                    pairs = counts["totals"][task]["ftftlc"]
                    assert len(pairs) == 3 and all(y > x > 0 for x, y in pairs)
                    r["instructions"] = median((y - x) / 256 for x, y in pairs)
                else:
                    # No valid cross-compiler SDK trace on Windows.
                    r["instructions"] = None
            else:
                r["instructions"] = median(
                    x["instructions"] / x["repeats"] for x in record["samples"]
                )
                assert r["instructions"] > 0
            writer.writerow([task, cc, *(f"{v:.7f}" if v is not None else "" for v in r.values())])
    save(host + "-control.csv", buff.getvalue())
    save(host + "-lzma.svg", sdk_chart(platform, results))
    rows = [
        "",
        "## Fluid and 7-Zip controls",
        "",
        f"[Control CSV]({host}-control.csv) · [Raw samples]({host}-control.json)"
        + (" · [SDK instrumentation checks](sdk-trace.json)" if win else ""),
        "",
        "PR #40 and current locked FTFTLC ran side by side for fluid. The separate SDK tests ran all six builds. Changes compare current locked FTFTLC with PR #40. The suite averages exclude these controls.",
        "",
        f"![LZMA timings]({host}-lzma.svg)",
    ]
    for key, title in (
        ("cpu_us", "CPU time per call in µs ± relative MAD"),
        ("instructions", "Instructions per call"),
        ("cycle_units", "Windows cycle units per call" if win else "User cycles per call"),
    ):
        if win and key == "instructions":
            rows += [
                "",
                "Windows SDK counts are unavailable because instrumentation changed the output. Native timing passed the byte checks.",
            ]
        rows += table(title, [*names.values(), "Change"])
        for task, row in results.items():
            if row["ftftlc"][key] is None:
                continue

            def cell(cc):
                if cc not in row:
                    return "—"
                r = row[cc]
                return (
                    f'{r[key]:,.3f} ± {r["cpu_mad_pct"]:.1f}%'
                    if key == "cpu_us"
                    else f"{r[key]:,.0f}"
                )

            change = row["ftftlc"][key] / row["previous"][key] - 1
            rows.append(
                "| " + task.title() + " | " + " | ".join(map(cell, names)) + f" | {change:+.2%} |"
            )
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
    prior = read("../x64_pair/" + host)
    for k in ("sources", "workers", "profile", "cpu"):
        assert data[k] == prior[k], k
    for cc in labels[2:]:
        assert data["compilers"][cc] == prior["compilers"][cc]
    if win:
        assert trace["client"] == read("../x64_pair/trace")["client"]
    else:
        assert "WSL2" in data["os"]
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
    rows += controls(host, data, prior, platform)
    first_path = HERE / (host + "-first.json")
    if first_path.exists():
        first = read(host + "-first")
        assert all(first[k] == v for k, v in data.items() if k != "results")
        initial = collect(host, first, trace if win else None)
        rows += [
            "",
            f"The chart uses the full repeat. The [first pass]({host}-first.json) ran under variable background load on these same binaries.",
        ]
        rows += table("First pass with background load (µs)", cols)
        for task, row in initial.items():
            rows.append(
                "| "
                + TASKS[task]
                + " | "
                + " | ".join(
                    f'{row[cc]["cpu_us"]:.4f} ± {row[cc]["cpu_mad_pct"]:.1f}%' for cc in labels
                )
                + " |"
            )
    save(host + ".md", "\n".join(rows) + "\n")
    print(platform)
    for row in rows:
        if row.startswith(
            ("| Process", "| Estimated", "| Retired", "| User", "| Fluid", "| Encode", "| Decode")
        ):
            print(row)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    trace = read("trace")
    assert read("windows-control")["sources"] == read("linux-control")["sources"]
    calibration = (HERE / "calibration.txt").read_text().splitlines()
    assert len(calibration) == 3
    for line in calibration:
        small, large, diff = map(int, line.split())
        assert large - small == diff and abs(diff - 200_000_000) <= 20_000
    for host in ("windows", "linux"):
        publish(host)
