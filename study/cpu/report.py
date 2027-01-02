"""Validate the CPU profile study and rebuild derived files with --write."""

import csv
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import median, geometric_mean
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE.parent))
from release05.report import TASKS, HOSTS, value

if not __debug__:
    raise RuntimeError("Enable assertions")
labels = ["default", "ftftlc", "ftlc", "clang", "gcc"]
hosts = ["apple", "windows"]


def read(name):
    return json.loads((HERE / "raw" / name).read_text())


def save(name, text):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def collect(host):
    data = read(host + ".json")
    win = host == "windows"
    assert not data["smoke"] and data["cpu"].startswith(
        HOSTS[host] if not win else "AMD " + HOSTS[host]
    )
    assert data["compilers"]["ftlc"]["version"].startswith("ftlc 0.6.2 ")
    assert data["compilers"]["default"]["sha256"] == data["compilers"]["ftftlc"]["sha256"]
    assert data["results"].keys() == data["workers"].keys() == TASKS.keys()
    for cc in labels:
        flags = ["-O3"]
        if cc != "default":
            flags.append(
                "-lockcputype" if cc == "ftftlc" else ("-march=native" if win else "-mcpu=native")
            )
        assert data["compilers"][cc]["flags"] == flags
        for kind in ("native", "c", "cpp"):
            assert len(data["binaries"][cc][kind]) == 64 and data["sizes"][cc][kind] > 0
    for name, h in data["sources"].items():
        if name.startswith("benchmarks/"):
            assert sha256((ROOT / name).read_bytes()).hexdigest() == h, name
        if win:
            assert apple["sources"][name] == h, name
    if win:
        trace = read("trace.json")
        assert trace["binaries"] == data["binaries"]
        assert trace["flags"] == ["-disable_traces", "-tls_flags", "0"]
    rows = {}
    for task in TASKS:
        row = rows[task] = {}
        for cc in labels:
            record = data["results"][task][cc]
            assert record["max_error"] <= (1e-6 if task == "fluid" else 0)
            samples = record["samples"]
            assert len(samples) == 10
            assert all(
                x["cpu_ns"] >= 2e9 and min(x["cycles"], x["repeats"], x["wall_ns"]) > 0
                for x in samples
            )

            def series(field):
                return [x[field] / x["repeats"] for x in samples]

            cpu = median(series("cpu_ns"))
            if win:
                pairs = trace["totals"][task][cc]
                assert len(pairs) == 3 and all(y > x > 0 for x, y in pairs)
                counts = median((y - x) / 256 for x, y in pairs)
            else:
                assert all(
                    x["p_instructions"] >= 0.99 * x["instructions"] > 0
                    and x["attempted"] >= x["accepted"] > 0
                    for x in samples
                )
                counts = median(series("instructions"))
            row[cc] = dict(
                cpu_us=cpu / 1000,
                instructions=counts,
                wall_us=median(series("wall_ns")) / 1000,
                cycle_units=median(series("cycles")),
                cpu_mad_pct=100 * median(abs(x - cpu) for x in series("cpu_ns")) / cpu,
            )
    return rows


def delta(row):
    return 100 * (row["ftftlc"]["cpu_us"] / row["default"]["cpu_us"] - 1)


def plot(tables):
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        width="1060",
        height="764",
        viewBox="0 0 1060 764",
        role="img",
    )
    ET.SubElement(svg, "title").text = (
        "Change in process CPU time with -lockcputype relative to plain -O3"
    )

    def text(x, y, s, size=16, align="start", bold=False, color="#17344a"):
        ET.SubElement(
            svg,
            "text",
            x=str(x),
            y=str(y),
            fill=color,
            **{
                "font-size": str(size),
                "text-anchor": align,
                "font-family": "Arial, Helvetica, sans-serif",
                "font-weight": "bold" if bold else "normal",
            },
        ).text = s

    def box(x, y, w, h, col):
        ET.SubElement(
            svg,
            "rect",
            x=str(round(x, 2)),
            y=str(y),
            width=str(round(w, 2)),
            height=str(h),
            fill=col,
        )

    box(0, 0, 1060, 764, "#ffffff")
    text(22, 39, "What changes with -lockcputype?", 28, bold=True)
    text(
        22,
        69,
        "Median process CPU time vs FTFTLC -O3    /    Negative means faster    /    Shared scale",
        17,
    )
    box(12, 89, 1036, 40, "#17344a")
    text(24, 115, "Workload", 17, bold=True, color="white")
    extent = max(2, max(abs(delta(row)) for t in tables.values() for row in t.values()))
    for i, host in enumerate(hosts):
        text(234 + 411 * i, 115, HOSTS[host], 18, bold=True, color="white")
    for j, (key, name) in enumerate(TASKS.items()):
        y = 129 + 39 * j
        if j % 2 == 0:
            box(12, y, 1036, 39, "#f1f5f9")
        text(24, y + 25, name, bold=True)
        for i, host in enumerate(hosts):
            x = 379 + 411 * i
            d = delta(tables[host][key])
            w = 155 * d / extent
            col = "#00735b" if d < 0 else "#a2481a"
            box(x + min(0, w), y + 12, abs(w), 15, col)
            box(x, y, 1, 39, "#8da0af")
            text(x + 221, y + 25, f"{d:+.2f}%", 16, "end", True, col)
    text(
        22,
        743,
        "Ten samples per build. Small changes can reflect scheduling, frequency and code alignment.",
        15,
    )
    ET.indent(svg)
    save("comparison.svg", ET.tostring(svg, encoding="unicode") + "\n")


apple = read("apple.json")
tables = {host: collect(host) for host in hosts}
plot(tables)
out = StringIO()
csvout = csv.writer(out, lineterminator="\n")
csvout.writerow(["host", "task", "compiler", *tables["apple"]["sad"]["default"]])
lines = [
    "# Native compilation results",
    "",
    "[Method and flags](README.md) · [CSV](native.csv) · [Raw samples](raw) · [Calibration](calibration.md)",
    "",
    "The table gives the geometric mean of each comparison build’s median divided by locked FTFTLC’s median. A ratio above 1 favors the locked build. The last column counts outright wins against all three other compilers, excluding default FTFTLC.",
    "",
    "| Host | Metric | vs default FTFTLC | vs FTLC 0.6.2 | vs Clang | vs GCC | Wins |",
    "|---|---|---:|---:|---:|---:|---:|",
]
metrics = {"cpu_us": "Process CPU time (µs)", "instructions": "Instructions per call"}
for host, t in tables.items():
    for key, name in metrics.items():
        others = labels[2:]
        ratios = [
            geometric_mean(row[c][key] / row["ftftlc"][key] for row in t.values())
            for c in ["default", *others]
        ]
        wins = sum(row["ftftlc"][key] < min(row[c][key] for c in others) for row in t.values())
        lines.append(
            "| "
            + HOSTS[host]
            + " | "
            + name
            + " | "
            + " | ".join(f"{r:.3f}×" for r in ratios)
            + f" | {wins}/15 |"
        )
    for task, row in t.items():
        for cc, v in row.items():
            csvout.writerow([host, task, cc, *(f"{x:.7f}" for x in v.values())])
lines += [
    "",
    "![Change versus default](comparison.svg)",
    "",
    "## Executable sizes",
    "",
    "File sizes in bytes include runtime, headers, alignment and all kernels in the worker.",
    "",
    "| Host | Worker | Default | Locked | Change |",
    "|---|---|---:|---:|---:|",
]
for host in hosts:
    s = read(host + ".json")["sizes"]
    for k in ("native", "c", "cpp"):
        a, b = s["default"][k], s["ftftlc"][k]
        lines.append(f"| {HOSTS[host]} | {k} | {a:,} | {b:,} | {b-a:+,} |")
for host, t in tables.items():
    lines += [
        "",
        "## " + HOSTS[host],
        "",
        "Bold marks the lowest unrounded result. The change column compares the locked build to default FTFTLC. Negative values mean a reduction.",
    ]
    for key, name in metrics.items():
        lines += [
            "",
            "### " + name,
            "",
            "| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | Change |",
            "|---|---:|---:|---:|---:|---:|---:|",
        ]
        for task, row in t.items():
            nums = [row[c][key] for c in labels]
            cells = [value(x, key) for x in nums]
            lines.append(
                "| "
                + TASKS[task]
                + " | "
                + " | ".join(f"**{c}**" if n == min(nums) else c for c, n in zip(cells, nums))
                + f" | {100*(nums[1]/nums[0]-1):+.2f}% |"
            )
save("results.md", "\n".join(lines) + "\n")
save("native.csv", out.getvalue())
print("\n".join(lines[8:12]))


def calibration(host):
    data = read(host + ".cpu.samples.json")
    tuned = read(host + ".cpu")
    base = data["detected"].copy()
    assert base == read(host + ".json")["profile"]
    result = []
    assert len(data["working_sets"]) == 3
    for k, trials in enumerate(zip(*data["working_sets"], strict=True)):
        size = 2 ** (k + 2)
        assert all(r[0] == size and len(r) == 5 and min(r) > 0 for r in trials)
        result.append(
            (size, median(r[2] / r[1] for r in trials), median(r[3] / r[4] for r in trials))
        )
    assert len(result) == 17
    choices = []
    for field, test in data["search"].items():
        times = test["ns"]
        assert all(len(t) == 5 and min(t) > 0 for n in times.values() for t in n.values())
        scores = {
            v: geometric_mean(median(t[n]) / median(times["0"][n]) for n in times["0"])
            for v, t in times.items()
        }
        assert all(abs(scores[k] - v) < 1e-8 for k, v in test["relative_time"].items())
        chosen = min(scores, key=scores.get)
        base[field] = int(chosen) if scores[chosen] < 0.97 else 0
        assert base[field] == test["selected"]
        for k, r in scores.items():
            choices.append(
                f"| {HOSTS[host]} | `{field}` | {k if k!='0' else 'Automatic'} | {r:.4f} | {'Selected' if int(k)==base[field] else ''} |"
            )
    assert base == tuned
    return result, choices


cal = {h: calibration(h) for h in hosts}
lines = [
    "# Calibration measurements",
    "",
    "Calibration ran separately after the standard suite. [Raw files](raw) include the full profiles and samples. The profile flags in the standard suite use automatic detection only.",
    "",
    "## Cache sensitivity",
    "",
    "Each row describes a different working set. Random access follows a single dependent chain with one link per cache line. Sequential access sums all 32-bit words. Each figure is the median of three wall-clock measurements. The scan rate counts logical bytes read, including cache hits. Processor placement, address translation and prefetching also affect these measurements.",
    "",
    "| KiB | Apple ns/hop | Windows ns/hop | Apple scan GB/s | Windows scan GB/s |",
    "|---:|---:|---:|---:|---:|",
]
for a, b in zip(cal["apple"][0], cal["windows"][0], strict=True):
    lines.append(f"| {a[0]:,} | {a[1]:.2f} | {b[1]:.2f} | {a[2]:.2f} | {b[2]:.2f} |")
lines += [
    "",
    "## Candidate selection",
    "",
    "Relative time is the geometric mean across three input lengths of each candidate’s median time divided by the automatic median. Each length has five measurements. A candidate must lower the geometric mean by more than 3% to replace the automatic setting. The tree search runs with the selected probe setting.",
    "",
    "| CPU | Setting | Candidate | Relative time | Decision |",
    "|---|---|---:|---:|---|",
]
for h in hosts:
    lines.extend(cal[h][1])
save("calibration.md", "\n".join(lines) + "\n")
