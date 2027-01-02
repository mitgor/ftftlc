"""Check the Apple measurements or regenerate published files with --write."""

import csv
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
STUDY = HERE.parent
cell_study = "--cells" in sys.argv
if cell_study:
    HERE = STUDY / "apple_cells"
sys.path.insert(0, str(STUDY))
from cpu.metrics import collect, labels, summarize
from native_chart import chart
from release05.report import TASKS, value, COLORS

if not __debug__:
    raise RuntimeError("Enable assertions")


def read(path):
    return json.loads((HERE / path).read_text())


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
        "| " + " | ".join(cols) + " |",
        "|---|" + "---:|" * (len(cols) - 1),
    ]


def delta(x, base):
    return f"{100*(x/base-1):+.2f}%"


def extra(record, task):
    r = summarize(task, record)
    samples = record["samples"]
    if task == "fluid" or "accepted" in samples[0]:
        assert all(
            x["attempted"] >= x["accepted"] > 0 and x["p_instructions"] >= 0.99 * x["instructions"]
            for x in samples
        )
    assert all(x["instructions"] >= x["p_instructions"] > 0 for x in samples)
    r["instructions"] = median(x["instructions"] / x["repeats"] for x in samples)
    r["performance_pct"] = (
        100 * sum(x["p_instructions"] for x in samples) / sum(x["instructions"] for x in samples)
    )
    return r


def lzma_chart(results):
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        width="1040",
        height="476",
        viewBox="0 0 1040 476",
        role="img",
    )
    ET.SubElement(svg, "title").text = (
        "7-Zip LZMA on Apple M4 Max. Median process CPU milliseconds per buffer."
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

    rect(0, 0, 1040, 476, "white")
    text(24, 38, "7-Zip 26.06   /   LZMA on Apple M4 Max", 24, True)
    text(1016, 38, "Process CPU time in ms   ·   Shorter is faster", 16, False, True)
    text(
        24,
        68,
        "1.0625 MiB input    ·    1 MiB dictionary    ·    Single thread    ·    Native targets at -O3",
    )
    for j, key in enumerate(("encode", "decode")):
        x = 24 + j * 504
        rect(x, 89, 480, 315, "#f0f4f8")
        text(x + 16, 120, key.title(), 20, True)
        top = max(r["cpu_us"] for r in results[key].values())
        for i, c in enumerate(all_labels):
            y = 154 + 43 * i
            t = results[key][c]["cpu_us"]
            text(x + 16, y, names[c], 15, c == "ftftlc")
            rect(x + 166, y - 14, 214 * t / top, 16, ["#8998a9", "#529f90", *COLORS][i])
            text(x + 462, y, f"{t/1000:.3f}", 15, True, True)
    text(
        24,
        435,
        "Each panel has its own scale. All samples include time on performance and efficiency cores.",
    )
    text(
        24,
        459,
        "The previous and current locked builds use -lockcputype. The three peers use -mcpu=native.",
    )
    ET.indent(svg)
    return ET.tostring(svg, encoding="unicode") + "\n"


apple = read("apple.json")
previous = read("../apple_fluid/apple.json" if cell_study else "../apple_fir/apple.json")
aux = read("control.json")
for key in ("profile", "cpu", "sources", "workers"):
    assert apple[key] == previous[key], key
for cc in labels[2:]:
    assert apple["compilers"][cc] == previous["compilers"][cc]
data = collect("apple", apple)
names = {
    "previous": "PR #41 locked" if cell_study else "Previous locked",
    "default": "FTFTLC default",
    "ftftlc": "FTFTLC locked",
    "ftlc": "FTLC 0.6.2",
    "clang": "Apple Clang",
    "gcc": "GCC",
}
all_labels = list(names)
assert aux["prior_native"] == previous["binaries"]["ftftlc"]["native"]
assert aux["common_flags"] == ["-DZ7_ST", "-U__aarch64__", "-U__AARCH64EL__"]
assert aux["archive"] == "63bbf0ede83e4286ec8a2905ed732a12acc36dd4771984d870b054240ce761fa"
assert aux["inputs"] == dict(
    plain=dict(
        bytes=1114112, sha256="e92d9ba5a4447cdbf5a26dea8544f483b4d5028611ae460f5ec234aed3907110"
    ),
    packed=dict(
        bytes=451050, sha256="42838563a93780d4d46e60675161cd39d0136f548a639aaf695a20198d15dbcf"
    ),
)
for p in ("worker.c", "generate.cpp"):
    assert (
        aux["sources"]["study/apple_fluid/" + p]
        == sha256((STUDY / "apple_fluid" / p).read_bytes()).hexdigest()
    )
assert aux["workers"].keys() == names.keys() == aux["compilers"].keys()
for cc in labels:
    assert aux["compilers"][cc] == apple["compilers"][cc]
assert aux["compilers"]["previous"]["flags"] == ["-O3", "-lockcputype"]
asm = (HERE / "loops.asm").read_text()
for h in (
    aux["prior_native"],
    apple["binaries"]["ftftlc"]["native"],
    aux["workers"]["previous"],
    aux["workers"]["ftftlc"],
):
    assert "# Worker SHA-256 " + h in asm
if cell_study:
    assert apple["compilers"]["ftftlc"]["version"].startswith("ftftlc 0.6.2-ftftlc.2 ")
    assert aux["sources"] == read("../apple_fluid/control.json")["sources"]
    assert "fdiv.4s" in asm and "adc " in asm and "subs " in asm
controls = {}
for task in ("fluid", "encode", "decode"):
    row = aux["results"][task]
    assert set(row) == ({"previous", "ftftlc"} if task == "fluid" else names.keys())
    controls[task] = {c: extra(r, task) for c, r in row.items()}

save(
    "comparison.svg",
    chart(
        data,
        title="Native ARM64 at -O3 on Apple M4 Max",
        heading="Apple Silicon   /   M4 Max",
        build_label="FTFTLC -lockcputype   ·   Others -mcpu=native",
        instructions="Retired instructions",
        footer="Medians per call   ·   Ten process CPU samples   ·   At least 99% performance-core instructions in each accepted batch",
    ),
)
save("lzma.svg", lzma_chart(controls))
buf = StringIO()
writer = csv.writer(buf, lineterminator="\n")
writer.writerow(
    [
        "suite",
        "task",
        "compiler",
        "cpu_us",
        "wall_us",
        "cycles",
        "instructions",
        "cpu_mad_pct",
        "performance_pct",
    ]
)
suites = [("standard", data, apple), ("controls", controls, aux)]
if cell_study:
    pair = read("paired.json")
    assert pair["inputs"] == aux["inputs"]
    locked = ("previous", "ftftlc")
    assert pair["workers"] == {c: aux["workers"][c] for c in locked}
    assert set(pair["results"]) == {"encode", "decode"}
    filtered = {}
    for task, row in pair["results"].items():
        assert set(row) == set(locked)
        assert all("accepted" in x for r in row.values() for x in r["samples"])
        filtered[task] = {c: extra(r, task) for c, r in row.items()}
    suites.append(("paired", filtered, pair))
for suite, records, source in suites:
    for task, row in records.items():
        for cc, r in row.items():
            raw = source["results"][task][cc]
            perf = extra(raw, task)["performance_pct"]
            writer.writerow(
                [
                    suite,
                    task,
                    cc,
                    *(
                        f"{r[k]:.7f}"
                        for k in ("cpu_us", "wall_us", "cycle_units", "instructions", "cpu_mad_pct")
                    ),
                    f"{perf:.5f}",
                ]
            )
save("apple.csv", buf.getvalue())

lines = [
    "# Apple M4 Max native comparison",
    "",
    "[Method and assembly](README.md) · [CSV](apple.csv) · [Standard samples](apple.json) · [Controls and 7-Zip](control.json)",
    "",
    "All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Apple Clang and GCC added `-mcpu=native`. Ratios are geometric means of the comparison median divided by the locked median for each of the 15 workloads. Wins count lower locked medians against all three peers.",
    "",
    "| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |",
    "|---|---:|---:|---:|---:|---:|",
]
metrics = {
    "cpu_us": "Process CPU time (µs)",
    "cycle_units": "Cycles",
    "instructions": "Retired instructions",
}
for k, title in metrics.items():
    ratios = [
        geometric_mean(row[c][k] / row["ftftlc"][k] for row in data.values())
        for c in ["default", *labels[2:]]
    ]
    wins = sum(row["ftftlc"][k] < min(row[c][k] for c in labels[2:]) for row in data.values())
    lines.append(f"| {title} | " + " | ".join(f"{r:.3f}×" for r in ratios) + f" | {wins}/15 |")
lines += [
    "",
    "![CPU time and retired instructions](comparison.svg)",
    "",
    "Figures are medians per call. Bold marks the lowest value before rounding. Negative changes indicate lower values for locked FTFTLC.",
]
for k, title in metrics.items():
    lines += table(
        title, ["Workload", "Default", "Locked", "FTLC 0.6.2", "Clang", "GCC", "vs Clang"]
    )
    for task, row in data.items():
        numbers = [row[c][k] for c in labels]
        cells = [f"**{value(n,k)}**" if n == min(numbers) else value(n, k) for n in numbers]
        lines.append(
            f"| {TASKS[task]} | " + " | ".join(cells) + f" | {delta(numbers[1],numbers[3])} |"
        )
lines += table(
    "Timing dispersion and batch retention",
    ["Workload", "Default", "Locked", "FTLC", "Clang", "GCC", "Accepted range"],
)
for task, row in data.items():
    keep = []
    for record in apple["results"][task].values():
        samples = record["samples"]
        keep.append(
            100 * sum(x["accepted"] for x in samples) / sum(x["attempted"] for x in samples)
        )
    dispersion = " | ".join(f'{row[c]["cpu_mad_pct"]:.2f}%' for c in labels)
    lines.append(f"| {TASKS[task]} | {dispersion} | {min(keep):.1f}–{max(keep):.1f}% |")
lines += [
    "",
    "Dispersion is median absolute deviation divided by median CPU time. The range shows the smallest and largest fraction of batches accepted across the five workers. Every timed sample includes at least two accepted CPU seconds.",
]
lines += table(
    "Same-session locked controls",
    [
        "Workload",
        "Previous µs",
        "New µs",
        "Time change",
        "Cycle change",
        "Previous instructions",
        "New instructions",
        "Instruction change",
    ],
)
for task, row in controls.items():
    a, b = row["previous"], row["ftftlc"]

    def time_cell(r):
        return f'{r["cpu_us"]:,.4f} ± {r["cpu_mad_pct"]:.2f}%'

    lines.append(
        f'| {task} | {time_cell(a)} | {time_cell(b)} | {delta(b["cpu_us"],a["cpu_us"])} | {delta(b["cycle_units"],a["cycle_units"])} | {a["instructions"]:,.0f} | {b["instructions"]:,.0f} | {delta(b["instructions"],a["instructions"])} |'
    )
lines += [
    "",
    "Fluid ran separately with two locked workers. LZMA measurements below include both locked workers, default FTFTLC and the three peers. The ± values give relative median absolute deviations.",
    "",
    "![LZMA CPU time](lzma.svg)",
]
for task in ("encode", "decode"):
    lines += table(
        "7-Zip LZMA " + task,
        [
            "Compiler",
            "CPU ms",
            "Wall ms",
            "MiB/CPU s",
            "Cycles",
            "Instructions",
            "MAD",
            "P-core instructions",
        ],
    )
    for c in all_labels:
        r = controls[task][c]
        lines.append(
            f'| {names[c]} | {r["cpu_us"]/1000:.3f} | {r["wall_us"]/1000:.3f} | {1062500/r["cpu_us"]:.2f} | {r["cycle_units"]:,.0f} | {r["instructions"]:,.0f} | {r["cpu_mad_pct"]:.2f}% | {r["performance_pct"]:.2f}% |'
        )
lines += [
    "",
    "Throughput uses uncompressed bytes for both operations. The SDK runs retain all core placements. Neither operation enters the suite averages.",
]
if cell_study:
    lines += table(
        "Paired 7-Zip check on performance cores",
        ["Operation", "Build", "CPU ms", "MAD", "Cycles", "Instructions", "Accepted batches"],
    )
    for task, row in filtered.items():
        for c in locked:
            r = row[c]
            samples = pair["results"][task][c]["samples"]
            accepted = sum(x["accepted"] for x in samples)
            attempted = sum(x["attempted"] for x in samples)
            lines.append(
                f'| {task} | {names[c]} | {r["cpu_us"]/1000:.3f} | {r["cpu_mad_pct"]:.2f}% | {r["cycle_units"]:,.0f} | {r["instructions"]:,.0f} | {accepted}/{attempted} |'
            )
    lines += [
        "",
        "This [additional run](paired.json) uses the same SDK binaries and inputs. Only the two locked workers ran together. Each accepted batch retired at least 99% of instructions on performance cores.",
    ]
save("results.md", "\n".join(lines) + "\n")
print(
    "\n".join(
        x
        for x in lines
        if x.startswith(("| Process", "| Cycles", "| Retired", "| fluid", "| encode", "| decode"))
    )
)
