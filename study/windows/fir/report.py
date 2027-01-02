"""Check the Windows comparison. Regenerate tables and chart with --write."""

import csv
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
STUDY = HERE.parents[1]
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
    for task in ("fir", "varints", "varints-shuffled", "varints-grouped"):
        case = control["results"][task]
        if "-" not in task:
            assert set(case) == {"previous", "ftftlc"}
            for ext in (".bin", ".ref"):
                assert (
                    control["inputs"][task][ext]
                    == new["sources"]["build/cpu/fixtures/" + task + ext]
                )
        else:
            assert case.keys() == hashes.keys()
        t = {cc: summarize(task, record) for cc, record in case.items()}
        change = 100 * (t["ftftlc"]["cpu_us"] / t["previous"]["cpu_us"] - 1)
        cells = [
            f'{t[c]["cpu_us"]:.4f} ({t[c]["cpu_mad_pct"]:.2f}%)' if c in t else "—" for c in hashes
        ]
        rows.append(f"| {task} | " + " | ".join(cells) + f" | {change:+.2f}% |")
    return rows


if not __debug__:
    raise RuntimeError("Enable assertions")
new = read("windows")
old = read("windows", STUDY / "cpu/raw")
trace = read("trace")
for field in ("sources", "cpu", "profile", "workers"):
    assert old[field] == new[field], field
for cc in labels[2:]:
    assert old["compilers"][cc] == new["compilers"][cc]
assert trace["client"] == read("trace", STUDY / "cpu/raw")["client"]
data = collect("windows", new, trace)
save(
    "comparison.svg",
    chart(
        data,
        title="Native Windows x64 at -O3 on Ryzen 9 9950X3D",
        heading="Windows x64   /   AMD Ryzen 9 9950X3D",
        build_label="FTFTLC -lockcputype   ·   Others -march=native",
        instructions="Estimated instructions",
        footer="All builds at -O3   ·   Median CPU time per call   ·   Separate DynamoRIO counts on the timed executables",
    ),
)
buf = StringIO()
writer = csv.writer(buf, lineterminator="\n")
writer.writerow(["workload", "compiler", *data["fir"]["ftftlc"]])
for task, row in data.items():
    for cc, r in row.items():
        writer.writerow([task, cc, *(f"{x:.7f}" for x in r.values())])
save("windows.csv", buf.getvalue())
lines = [
    "# Windows x64 native results",
    "",
    "[Method and assembly](README.md) · [CSV](windows.csv) · [Timing](windows.json) · [Counts](trace.json) · [Controls](control.json)",
    "",
    "FTFTLC used plain `-O3` (default) and `-O3 -lockcputype` (locked). FTLC 0.6.2, Clang 23.1.8 and GCC 16.2.0 used `-O3 -march=native`. Ratios are geometric means of the comparison result divided by the locked result per workload. Wins count locked medians lower than all three other compilers.",
    "",
    "| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |",
    "|---|---:|---:|---:|---:|---:|",
]
metrics = {"cpu_us": "Process CPU time (µs)", "instructions": "Estimated instructions per call"}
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
lines.extend(["", *controls(new, old)])
save("results.md", "\n".join(lines) + "\n")
print("\n".join(lines[8:10] + lines[-4:]))
