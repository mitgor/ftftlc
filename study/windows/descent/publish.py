"""Verify the stored Windows run and regenerate the comparison with --write."""

import csv
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ARCHIVE = ROOT / "study/release05/raw"
sys.path.insert(0, str(ROOT / "study/release05"))
from report import CC, COLORS, TASKS, value


def read(name, folder=HERE):
    return json.loads((folder / (name + ".json")).read_text())


def save(path, text):
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def stats(record, task):
    samples = record["samples"]
    assert len(samples) == 10
    assert record["max_error"] <= (1e-6 if task == "fluid" else 0)
    assert all(s["cpu_ns"] >= 2e9 and s["repeats"] > 0 and s["cycles"] > 0 for s in samples)

    def per_call(key):
        return [s[key] / s["repeats"] for s in samples]

    cpu = per_call("cpu_ns")
    mid = median(cpu)
    return dict(
        cpu_us=mid / 1000,
        wall_us=median(per_call("wall_ns")) / 1000,
        cycle_units=median(per_call("cycles")),
        cpu_mad_pct=100 * median(abs(x - mid) for x in cpu) / mid,
    )


def instructions(trace, task, cc):
    pairs = trace["totals"][task][cc]
    assert len(pairs) == 3 and all(b > a > 0 for a, b in pairs)
    return median((b - a) / 256 for a, b in pairs)


def collect():
    run, trace = read("run"), read("trace")
    release, prior = read("windows", ARCHIVE), read("trace", ARCHIVE)
    assert not run["smoke"] and run["flags"] == ["-O3"]
    assert run["workers"] == release["workers"]
    assert run["sources"] == release["sources"]
    assert run["compilers"].keys() == CC.keys()
    for cc in ("ftlc", "clang", "gcc"):
        assert run["compilers"][cc] == release["compilers"][cc]
    assert run["compilers"]["ftlc"]["version"].startswith("ftlc 0.6.2 ")
    for name, h in run["sources"].items():
        if name.startswith("benchmarks/"):
            assert sha256((ROOT / name).read_bytes()).hexdigest() == h, name
    assert run["binaries"] == trace["binaries"]
    assert release["binaries"] == prior["binaries"]
    assert run["results"].keys() == trace["totals"].keys() == TASKS.keys()
    data = {}
    for task in TASKS:
        row = data[task] = {}
        assert run["results"][task].keys() == trace["totals"][task].keys() == CC.keys()
        for cc in CC:
            row[cc] = dict(
                **stats(run["results"][task][cc], task), instructions=instructions(trace, task, cc)
            )
    control = read("control")
    assembly = (HERE / "loops.asm").read_text()
    for cc, kind in (("gcc", "native"), ("gcc", "c"), ("clang", "c"), ("ftlc", "c")):
        assert run["binaries"][cc][kind] in assembly
    paired = {}
    for task in ("heapsort", "sad", "heap-1024", "heap-4096"):
        kind = "c" if task == "sad" else "native"
        if task in TASKS:
            for ext in (".bin", ".ref"):
                assert (
                    control["inputs"][task][ext]
                    == run["sources"]["build/standard/fixtures/" + task + ext]
                )
        else:
            assert (
                control["inputs"][task][".bin"]
                == read("windows-extra", ROOT / "study/cycles/results")["inputs"][task]
            )
        values = paired[task] = {}
        for cc in ("ftftlc", "release", "gcc", "clang"):
            binary = release["binaries"]["ftftlc"] if cc == "release" else run["binaries"][cc]
            assert control["binaries"][kind][cc] == binary[kind]
            if cc in ("ftftlc", "release"):
                assert binary[kind] in assembly
            elif task in TASKS:
                continue
            values[cc] = stats(control["results"][task][cc], task)["cpu_us"]
    return data, paired, prior


def chart(data):
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        viewBox="0 0 1120 1296",
        width="1120",
        height="1296",
        role="img",
    )
    ET.SubElement(svg, "title").text = "Windows x64 at -O3 on Ryzen 9 9950X3D"
    ET.SubElement(svg, "desc").text = (
        "Process CPU microseconds and estimated instructions per task. Shorter bars are better. Exact values appear in results.md."
    )

    def rect(x, y, width, height, color):
        ET.SubElement(
            svg,
            "rect",
            x=str(x),
            y=str(y),
            width=str(width),
            height=str(height),
            fill=color,
            rx="2",
        )

    def label(x, y, text, size=16, color="#172f49", bold=False, right=False):
        ET.SubElement(
            svg,
            "text",
            x=str(x),
            y=str(y),
            fill=color,
            **{
                "font-family": "Arial, Helvetica, sans-serif",
                "font-size": str(size),
                "font-weight": "bold" if bold else "normal",
                "text-anchor": "end" if right else "start",
            },
        ).text = text

    rect(0, 0, 1120, 1296, "#fff")
    label(22, 38, "Windows x64   /   AMD Ryzen 9 9950X3D", 25, bold=True)
    label(1096, 37, "FTFTLC   ·   -O3", 18, COLORS[0], True, True)
    for i, (name, col) in enumerate(zip(CC.values(), COLORS)):
        x = 24 + i * 149
        rect(x, 62, 18, 11, col)
        label(x + 26, 74, name, 16, col, True)
    label(1096, 74, "Lower is better   ·   Independent scales per task", 15, right=True)
    rect(10, 91, 1100, 42, "#172f49")
    for x, title in [
        (24, "Workload"),
        (200, "Process CPU time (µs)"),
        (666, "Estimated instructions"),
    ]:
        label(x, 118, title, 18, "#fff", True)
    for i, (task, name) in enumerate(TASKS.items()):
        y = 133 + i * 75
        if not i % 2:
            rect(10, y, 1100, 75, "#f1f5f9")
        label(24, y + 43, name, bold=True)
        for x, key in [(200, "cpu_us"), (666, "instructions")]:
            rect(x - 16, y, 1, 75, "#d0dbe7")
            nums = [data[task][cc][key] for cc in CC]
            for j, (n, col) in enumerate(zip(nums, COLORS)):
                top = y + 7 + 17 * j
                rect(x, top, round(323 * n / max(nums), 3), 10, col)
                label(x + 426, top + 10, value(n, key), 14, col, n == min(nums), True)
    label(
        24,
        1284,
        "Per call   ·   Median of ten CPU samples   ·   Separate DynamoRIO traces on the same executables",
        15,
    )
    ET.indent(svg)
    return ET.tostring(svg, encoding="unicode") + "\n"


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    data, paired, prior = collect()
    save(HERE / "comparison.svg", chart(data))
    table = StringIO()
    out = csv.writer(table, lineterminator="\n")
    out.writerow(["task", "compiler", *data["sad"]["ftftlc"]])
    for name, row in data.items():
        for cc, item in row.items():
            out.writerow([name, cc, *(f"{v:.7f}" for v in item.values())])
    save(HERE / "windows.csv", table.getvalue())
    rows = [
        "# Windows x64 results",
        "",
        "[Assembly and method](README.md) · [CSV](windows.csv) · [Raw timings](run.json) · [Instruction traces](trace.json) · [Release control](control.json)",
        "",
        "All 15 tasks used unchanged sources at `-O3` on a Ryzen 9 9950X3D. A speedup is the rival median divided by FTFTLC's median, combined across tasks with a geometric mean.",
        "",
        "| Metric | FTFTLC wins | vs FTLC 0.6.2 | vs Clang | vs GCC | vs fastest rival per task |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for field, title in [("cpu_us", "CPU time"), ("instructions", "Instructions")]:

        def ratio(r, rival):
            return min(r[cc][field] for cc in rival) / r["ftftlc"][field]

        rivals = list(CC)[1:]
        values = [
            geometric_mean(ratio(r, group) for r in data.values())
            for group in [[c] for c in rivals] + [rivals]
        ]
        wins = sum(ratio(r, rivals) > 1 for r in data.values())
        rows.append(f"| {title} | {wins}/15 | " + " | ".join(f"{r:.2f}×" for r in values) + " |")
    rows += [
        "",
        "![CPU time and instruction counts](comparison.svg)",
        "",
        "## Changes from 0.5.0",
        "",
        "CPU medians below come from a separate two-worker comparison on the same fixtures. Instruction estimates use [0.5.0 traces](../../release05/raw/trace.json) and fresh [traces](trace.json) of those binaries. Negative changes indicate a reduction.",
        "",
        "| Task | 0.5.0 µs | Current µs | CPU change | 0.5.0 instructions | Current instructions | Instruction change |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for task in ("heapsort", "sad"):
        cpu = paired[task]["ftftlc"]
        ins = data[task]["ftftlc"]["instructions"]
        prior_ins = instructions(prior, task, "ftftlc")
        rows.append(
            f"| {TASKS[task]} | {paired[task]['release']:.5f} | {cpu:.5f} | {100*(cpu/paired[task]['release']-1):+.2f}% | {prior_ins:,.0f} | {ins:,.0f} | {100*(ins/prior_ins-1):+.2f}% |"
        )
    rows += [
        "",
        "## Additional heap inputs",
        "",
        "These separate four-worker trials include the release control, Clang and GCC. They use the existing [heap sensitivity inputs](../../cycles/sensitivity.py). The CPU change is relative to 0.5.0. These inputs are excluded from the standard benchmarks.",
        "",
        "| Elements | 0.5.0 µs | FTFTLC µs | CPU change | Clang µs | GCC µs |",
        "|---:|---:|---:|---:|---:|---:|",
    ]
    for n in (1024, 4096):
        r = paired[f"heap-{n}"]
        rows.append(
            f"| {n:,} | {r['release']:.4f} | {r['ftftlc']:.4f} | {100*(r['ftftlc']/r['release']-1):+.2f}% | {r['clang']:.4f} | {r['gcc']:.4f} |"
        )
    rows += [
        "",
        "## Standard suite",
        "",
        "Bold marks the lowest unrounded median per task. Small differences can reverse with scheduling, code layout and clock changes. The CSV includes wall time, process cycle units and CPU median absolute deviation as a percentage of the median.",
    ]
    for field, title in [
        ("cpu_us", "Median CPU µs per call"),
        ("instructions", "Estimated dynamic instructions per call"),
    ]:
        rows += [
            "",
            "### " + title,
            "",
            "| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |",
            "|---|---:|---:|---:|---:|",
        ]
        for task, row in data.items():
            nums = [row[cc][field] for cc in CC]
            cells = [value(x, field) for x in nums]
            rows.append(
                "| "
                + TASKS[task]
                + " | "
                + " | ".join(f"**{c}**" if n == min(nums) else c for c, n in zip(cells, nums))
                + " |"
            )
    save(HERE / "results.md", "\n".join(rows) + "\n")
    print("\n".join(rows[8:10] + rows[19:21] + rows[28:30]))


if __name__ == "__main__":
    main()
