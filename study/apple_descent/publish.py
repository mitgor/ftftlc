"""Verify the M4 Max samples and regenerate results with --write."""

import csv
import gzip
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "study"))
from native_chart import chart
from release05.report import CC, TASKS, value

RAW = HERE / "raw"
CONTROL = HERE / "control"
PAIRS = {
    "heapsort": "Heapsort",
    "sad": "Block SAD",
    "heap-4096": "Heap, 4,096 keys",
    "sad-4": "SAD, 4 blocks",
    "sad-31": "SAD, 31 blocks",
}
METRICS = {"cpu_us": "CPU time", "cycles": "Cycles", "instructions": "Instructions"}


def save(name, text):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def verify_samples(folder, data, tasks, labels):
    assert data["results"].keys() == data["batches"].keys() == tasks.keys()
    assert data["fields"] == [
        "repeats",
        "cpu_ns",
        "instructions",
        "cycles",
        "p_instructions",
        "wall_ns",
    ]
    table = {}
    for task in tasks:
        blob = (folder / (task + ".json.gz")).read_bytes()
        assert sha256(blob).hexdigest() == data["batches"][task]
        raw = json.loads(gzip.decompress(blob))
        assert raw.keys() == data["results"][task].keys() == set(labels)
        row = table[task] = {}
        for cc in labels:
            record = data["results"][task][cc]
            assert 0 <= record["max_error"] <= (1e-6 if task == "fluid" else 0)
            samples = record["samples"]
            assert len(samples) == 10
            all_cpu = []
            for part, sample in zip(raw[cc], samples, strict=True):
                assert all(min(r[0:4]) > 0 and 0 <= r[4] <= r[2] and r[5] > 0 for r in part)
                kept = [r for r in part if 100 * r[4] >= 99 * r[2]]
                assert kept[-1] is part[-1]
                totals = dict(zip(data["fields"], map(sum, zip(*kept, strict=True)), strict=True))
                assert 2e9 <= totals["cpu_ns"] < 2e9 + kept[-1][1]
                assert sample == dict(**totals, accepted=len(kept), attempted=len(part))
                all_cpu.append(sum(r[1] for r in part) / sum(r[0] for r in part) / 1000)

            def series(field):
                return [s[field] / s["repeats"] for s in samples]

            mid = median(series("cpu_ns"))
            row[cc] = dict(
                cpu_us=mid / 1000,
                cycles=median(series("cycles")),
                instructions=median(series("instructions")),
                wall_us=median(series("wall_ns")) / 1000,
                cpu_mad_pct=100 * median(abs(x - mid) for x in series("cpu_ns")) / mid,
                kept_pct=100
                * sum(s["accepted"] for s in samples)
                / sum(s["attempted"] for s in samples),
                all_cpu_us=median(all_cpu),
            )
    return table


def collect():
    run = json.loads((RAW / "run.json").read_text())
    release = json.loads((ROOT / "study/release05/raw/apple.json").read_text())
    assert not run["smoke"] and run["flags"] == ["-O3"]
    assert run["cpu"] == "Apple M4 Max" and run["os"].startswith("macOS-")
    assert run["workers"] == release["workers"] and run["sources"] == release["sources"]
    assert run["compilers"].keys() == run["binaries"].keys() == CC.keys()
    assert run["compilers"]["ftlc"]["version"].startswith("ftlc 0.6.2 ")
    for name in ("ftlc", "clang", "gcc"):
        assert run["compilers"][name] == release["compilers"][name]
        assert run["binaries"][name] == release["binaries"][name]
    assert run["binaries"]["ftftlc"]["cpp"] == release["binaries"]["ftftlc"]["cpp"]
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert sha256((ROOT / path).read_bytes()).hexdigest() == digest, path
    table = verify_samples(RAW, run, TASKS, CC)
    control = json.loads((CONTROL / "run.json").read_text())
    assembly = (HERE / "loops.asm").read_text()
    for kind in ("native", "c"):
        for name, manifest in (("ftftlc", run), ("release", release)):
            digest = control["binaries"][kind][name]
            assert digest == manifest["binaries"]["ftftlc"][kind] and digest in assembly
    for task in ("heapsort", "sad"):
        for ext in (".bin", ".ref"):
            assert (
                control["inputs"][task][ext]
                == run["sources"][f"build/standard/fixtures/{task}{ext}"]
            )
    extra = json.loads((ROOT / "study/cycles/results/windows-extra.json").read_text())
    assert control["inputs"]["heap-4096"][".bin"] == extra["inputs"]["heap-4096"]
    pairs = verify_samples(CONTROL, control, PAIRS, ("ftftlc", "release"))
    return table, pairs


def write_csv(name, table):
    buf = StringIO()
    out = csv.writer(buf, lineterminator="\n")
    out.writerow(["task", "compiler", *table["sad"]["ftftlc"]])
    for task, row in table.items():
        for cc, item in row.items():
            out.writerow([task, cc, *(f"{v:.8f}" for v in item.values())])
    save(name, buf.getvalue())


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    table, pairs = collect()
    write_csv("apple.csv", table)
    write_csv("control.csv", pairs)
    svg = chart(
        table,
        title="Apple Silicon at -O3 on M4 Max",
        heading="Apple Silicon   /   M4 Max",
        instructions="Retired instructions",
        footer="Per call   ·   Ten process CPU samples   ·   At least 99% of instructions on performance cores per retained batch",
    )
    save("comparison.svg", svg)
    rows = [
        "# Apple M4 Max results",
        "",
        "[Assembly and method](README.md) · [CSV](apple.csv) · [Raw counters](raw/run.json) · [All batches](raw/) · [Release control](control/run.json)",
        "",
        "All four compilers built the same 15 workloads at `-O3`. Each ratio divides the rival median by the FTFTLC median. The geometric mean gives each task equal weight. The last column uses the best rival for each task and metric.",
        "",
        "| Metric | FTFTLC wins | vs FTLC 0.6.2 | vs Apple Clang 21 | vs GCC 16.2 | vs best rival |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for field, title in METRICS.items():
        rivals = ["ftlc", "clang", "gcc"]

        def ratios(group):
            return [min(r[cc][field] for cc in group) / r["ftftlc"][field] for r in table.values()]

        means = [geometric_mean(ratios(g)) for g in [[cc] for cc in rivals] + [rivals]]
        wins = sum(r > 1 for r in ratios(rivals))
        rows.append(f"| {title} | {wins}/15 | " + " | ".join(f"{r:.2f}×" for r in means) + " |")
    rows += [
        "",
        "![CPU time and retired instructions](comparison.svg)",
        "",
        "## Changes from 0.5.0",
        "",
        "A separate two-worker run compared the release and current executables. Negative values mean a reduction. The last three inputs are additional checks outside the standard suite. See the [control CSV](control.csv) for absolute counts and dispersion.",
        "",
        "| Task | 0.5.0 ns | Current ns | CPU change | Cycle change | Instruction change | CPU change including migrations |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for task, name in PAIRS.items():
        now, old = pairs[task]["ftftlc"], pairs[task]["release"]
        change = [100 * (now[k] / old[k] - 1) for k in (*METRICS, "all_cpu_us")]
        rows.append(
            f"| {name} | {1000*old['cpu_us']:,.2f} | {1000*now['cpu_us']:,.2f} | "
            + " | ".join(f"{x:+.2f}%" for x in change)
            + " |"
        )
    rows += [
        "",
        "## Standard suite",
        "",
        "Bold marks the lowest unrounded median. Each worker warmed up for three CPU seconds, then collected ten samples of at least two CPU seconds each. The CSV includes all-batch CPU time, the fraction of retained batches, wall time and median absolute deviation. Small timing differences can reverse with scheduling or frequency changes.",
    ]
    for field, title in [
        ("cpu_us", "Process CPU time in µs"),
        ("cycles", "CPU cycles"),
        ("instructions", "Retired instructions"),
    ]:
        rows += [
            "",
            "### " + title + " per call",
            "",
            "| Workload | FTFTLC | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2 |",
            "|---|---:|---:|---:|---:|",
        ]
        for task, row in table.items():
            nums = [row[cc][field] for cc in CC]
            cells = [value(x, field) for x in nums]
            rows.append(
                "| "
                + TASKS[task]
                + " | "
                + " | ".join(f"**{c}**" if n == min(nums) else c for c, n in zip(cells, nums))
                + " |"
            )
    save("results.md", "\n".join(rows) + "\n")
    print("Verified 60 standard and 10 control measurements on Apple M4 Max.")


if __name__ == "__main__":
    main()
