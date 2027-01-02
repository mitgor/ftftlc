"""Check the Windows or --apple comparison. Regenerate tables and chart with --write."""

import csv
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys
from tempfile import TemporaryDirectory

STUDY = Path(__file__).resolve().parents[2]
apple = "--apple" in sys.argv
host = "apple" if apple else "windows"
HERE = STUDY / ("apple_fir" if apple else "windows/fir")
sys.path.insert(0, str(STUDY))
from cpu.metrics import collect, labels, summarize
from native_chart import chart
from release05.report import TASKS, value

sys.path[:0] = [str(STUDY.parent / "benchmarks" / d) for d in ("native10", "extended")]
import cases
import order
import run


def read(name, folder=HERE):
    return json.loads((folder / (name + ".json")).read_text())


def save(name, text):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def controls(new, old):
    control = read("control")
    with TemporaryDirectory() as tmp:
        run.D = run.F = Path(tmp)
        reference = cases.fixtures()["varints"][2]
        assert run.sha(reference) == new["sources"]["build/cpu/fixtures/varints.ref"]
        (run.F / "varints.ref").write_bytes(reference)
        for task in order.prepare():
            if task.startswith("varints-"):
                for ext in (".bin", ".ref"):
                    assert (
                        run.sha((run.F / (task + ext)).read_bytes()) == control["inputs"][task][ext]
                    )
    hashes = {"previous": old["binaries"]["ftftlc"]["native"]}
    for cc in ("ftftlc", "clang", "gcc"):
        hashes[cc] = new["binaries"][cc]["native"]
    assert control["binaries"] == hashes
    asm = (HERE / "loops.asm").read_text()
    for cc in ("previous", "ftftlc", "clang"):
        assert asm.count("# Worker SHA-256 " + hashes[cc]) == 2
    rows = [
        "## Same-session controls",
        "",
        "CPU time in µs per call with median absolute deviation as a percentage of the median. The original cases ran two locked builds together. The reordered inputs ran four builds together. Negative changes mean less time than the previous locked build.",
        "",
        "| Input | Previous | Locked | Clang | GCC | Change |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    tasks = ["fir", "varints", "varints-shuffled", "varints-grouped"]
    if apple:
        rows[2] += " The asymmetric FIR case also ran two locked builds."
        tasks.append("fir-asymmetric")
        counter_rows = [
            "",
            "### Locked FTFTLC counters in the control runs",
            "",
            "| Input | Previous cycles | New cycles | Change | Previous instructions | New instructions | Change |",
            "|---|---:|---:|---:|---:|---:|---:|",
        ]
    assert set(tasks) == control["results"].keys() == control["inputs"].keys()
    for task in tasks:
        case = control["results"][task]
        if task == "fir-asymmetric":
            assert set(case) == {"previous", "ftftlc"}
            for ext in (".bin", ".ref"):
                assert control["inputs"][task][ext] != control["inputs"]["fir"][ext]
        elif "-" not in task:
            assert set(case) == {"previous", "ftftlc"}
            for ext in (".bin", ".ref"):
                assert (
                    control["inputs"][task][ext]
                    == new["sources"]["build/cpu/fixtures/" + task + ext]
                )
        else:
            assert case.keys() == hashes.keys()
        if apple:
            for record in case.values():
                for x in record["samples"]:
                    assert x["p_instructions"] >= 0.99 * x["instructions"] > 0
                    assert x["attempted"] >= x["accepted"] > 0
            counters = []
            for field in ("cycles", "instructions"):
                before, after = [
                    median(x[field] / x["repeats"] for x in case[cc]["samples"])
                    for cc in ("previous", "ftftlc")
                ]
                counters.extend(
                    [f"{before:,.0f}", f"{after:,.0f}", f"{100*(after/before-1):+.2f}%"]
                )
            counter_rows.append(f"| {task} | " + " | ".join(counters) + " |")
        t = {cc: summarize(task, record) for cc, record in case.items()}
        change = 100 * (t["ftftlc"]["cpu_us"] / t["previous"]["cpu_us"] - 1)
        cells = [
            f'{t[c]["cpu_us"]:.4f} ({t[c]["cpu_mad_pct"]:.2f}%)' if c in t else "—" for c in hashes
        ]
        rows.append(f"| {task} | " + " | ".join(cells) + f" | {change:+.2f}% |")
    if apple:
        rows.extend(counter_rows)
    return rows


if not __debug__:
    raise RuntimeError("Enable assertions")
new = read(host)
old = read(host, STUDY / "cpu/raw")
trace = None if apple else read("trace")
for field in ("sources", "cpu", "profile", "workers"):
    assert old[field] == new[field], field
for cc in labels[2:]:
    assert old["compilers"][cc] == new["compilers"][cc]
if not apple:
    assert trace["client"] == read("trace", STUDY / "cpu/raw")["client"]
data = collect(host, new, trace)
flag = "-mcpu=native" if apple else "-march=native"
platform = "Apple M4 Max" if apple else "Windows x64"
instruction_label = "Retired instructions" if apple else "Estimated instructions"
comparisons = (
    "FTLC 0.6.2, Apple Clang 21.0.0 and GCC 16.2.0"
    if apple
    else "FTLC 0.6.2, Clang 23.1.8 and GCC 16.2.0"
)
save(
    "comparison.svg",
    chart(
        data,
        title=(
            "Native ARM64 at -O3 on Apple M4 Max"
            if apple
            else "Native Windows x64 at -O3 on Ryzen 9 9950X3D"
        ),
        heading="Apple Silicon   /   M4 Max" if apple else "Windows x64   /   AMD Ryzen 9 9950X3D",
        build_label=f"FTFTLC -lockcputype   ·   Others {flag}",
        instructions=instruction_label,
        footer=(
            "All builds at -O3   ·   Medians per call   ·   Ten process CPU samples   ·   At least 99% P-core instructions per accepted batch"
            if apple
            else "All builds at -O3   ·   Median CPU time per call   ·   Separate DynamoRIO counts on the timed executables"
        ),
    ),
)
buf = StringIO()
writer = csv.writer(buf, lineterminator="\n")
writer.writerow(["workload", "compiler", *data["fir"]["ftftlc"]])
for task, row in data.items():
    for cc, r in row.items():
        writer.writerow([task, cc, *(f"{x:.7f}" for x in r.values())])
save(host + ".csv", buf.getvalue())
lines = [
    f"# {platform} native results",
    "",
    (
        "[Method and assembly](README.md) · [CSV](apple.csv) · [Timing and counters](apple.json) · [Controls](control.json)"
        if apple
        else "[Method and assembly](README.md) · [CSV](windows.csv) · [Timing](windows.json) · [Counts](trace.json) · [Controls](control.json)"
    ),
    "",
    f"FTFTLC used plain `-O3` (default) and `-O3 -lockcputype` (locked). {comparisons} used `-O3 {flag}`. Ratios are geometric means of the comparison result divided by the locked result per workload. Wins count locked medians lower than all three other compilers.",
    "",
    "| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |",
    "|---|---:|---:|---:|---:|---:|",
]
metrics = {"cpu_us": "Process CPU time (µs)", "instructions": instruction_label + " per call"}
if apple:
    metrics["cycle_units"] = "CPU cycles per call"
for key, title in metrics.items():
    ratios = [
        geometric_mean(row[c][key] / row["ftftlc"][key] for row in data.values())
        for c in ["default", *labels[2:]]
    ]
    wins = sum(row["ftftlc"][key] < min(row[c][key] for c in labels[2:]) for row in data.values())
    lines.append(f"| {title} | " + " | ".join(f"{r:.3f}×" for r in ratios) + f" | {wins}/15 |")
lines.extend(["", "![Native Windows comparison](comparison.svg)"])
for key, title in metrics.items():
    lines.extend(
        [
            "",
            "## " + title,
            "",
            "Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.",
            "",
            "| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |",
            "|---|---:|---:|---:|---:|---:|---:|",
        ]
    )
    for task, row in data.items():
        nums = [row[c][key] for c in labels]
        cells = [f"**{value(n,key)}**" if n == min(nums) else value(n, key) for n in nums]
        lines.append(
            f"| {TASKS[task]} | " + " | ".join(cells) + f" | {100*(nums[1]/nums[3]-1):+.2f}% |"
        )
if apple:
    retention = []
    for row in new["results"].values():
        for record in row.values():
            samples = record["samples"]
            retention.append(
                100 * sum(x["accepted"] for x in samples) / sum(x["attempted"] for x in samples)
            )
    lines += [
        "",
        "## Batch retention",
        "",
        f"Across the 75 workload and build combinations, {min(retention):.2f}% to {max(retention):.2f}% of timed batches met the 99% performance-core instruction threshold. Each sample accumulated at least two accepted CPU seconds.",
        "",
        "## Executable sizes in bytes",
        "",
        "| Worker | Previous locked | Default | Locked | FTLC 0.6.2 | Clang | GCC |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for kind in ("native", "c", "cpp"):
        sizes = [old["sizes"]["ftftlc"][kind], *(new["sizes"][cc][kind] for cc in labels)]
        lines.append(f"| {kind} | " + " | ".join(f"{n:,}" for n in sizes) + " |")
lines.extend(["", *controls(new, old)])
save("results.md", "\n".join(lines) + "\n")
print(
    "\n".join(
        line
        for line in lines
        if line.startswith(
            ("| Process", "| Estimated", "| Retired", "| CPU cycles", "| fir", "| varints")
        )
    )
)
