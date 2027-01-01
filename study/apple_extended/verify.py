"""Recompute the M4 Max comparison from the original five-way batch logs."""

import hashlib
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "benchmarks/apple"))
from batch_report import (
    FIELDS,
    HEADER,
    LABELS,
    NAMES,
    RULE,
    check_inputs,
    summarize,
    tables,
    verify_task,
)


def load(name):
    return json.loads((HERE / (name + ".json")).read_text())


def verify(run):
    check_inputs(run, archived=False, focus="composite")
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest, path
    assert run["cpu"] == "Apple M4 Max" and tuple(run["fields"]) == FIELDS
    # Pin the driver and all workers built from the PR #16 merge.
    assert run["compilers"]["previous"]["sha256"] == (
        "2f95796657929ec79512023ddcd15da6ede2a4c72b8293adc4555c7a4d78de1f"
    )
    assert run["binaries"]["previous"] == {
        "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
        "cpp": "e1e9daa0e9e92682e40af2f6751a6c83da226eeb72d7fba469c2bf1bb6de6961",
        "native": "bd2c2ea6725d3db7f943bcbffb1a797a9958e3bce9bc34ab59c77c98d27c47d3",
    }
    assert run["compilers"]["ftftlc"]["version"].startswith("ftftlc 0.5.9-ftftlc.3 ")
    rebuild = load("rebuild")
    assert rebuild["smoke"] and rebuild["flags"] == run["flags"]
    assert rebuild["workers"] == run["workers"]
    assert set(rebuild["results"]) == set(NAMES)
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in rebuild["results"].values())
    for key in ("binaries", "compilers"):
        assert rebuild[key]["ftftlc"] == run[key]["ftftlc"]
    assert all(run["sources"][k] == v for k, v in rebuild["sources"].items())
    asm = (HERE / "loops.asm").read_text()
    for label in LABELS:
        assert run["binaries"][label]["native"] in asm
    return {n: verify_task(HERE, run, n) for n in NAMES}


def render():
    data = load("run")
    unfiltered = verify(data)
    stats = {n: {k: summarize(data, n, k) for k in LABELS} for n in NAMES}
    samples = [
        s
        for row in data["results"].values()
        for item in row.values()
        for s in item["samples"]
    ]
    accepted, attempted = (
        sum(s[k] for s in samples) for k in ("accepted", "attempted")
    )
    lines = [
        "# Apple Silicon · M4 Max",
        "",
        "[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)",
        "",
        f"All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #16. Each of the {len(samples)} samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted {accepted:,} of {attempted:,} batches in chronological order. The table below also reports CPU time including migrations.",
    ]
    report = tables(lines, stats, "composite")
    extra = [
        "",
        "## Changes from PR #16",
        "",
        "Negative percentages indicate reductions from PR #16. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.",
        "",
        "| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |",
        "|---|---:|---:|---:|---:|",
    ]
    for name in NAMES:
        before, after = (stats[name][k] for k in ("previous", "ftftlc"))
        deltas = [
            100 * (after[m] / before[m] - 1)
            for m in ("cpu_us", "cycles", "instructions")
        ]
        changes = " | ".join("0.00%" if abs(v) < 0.005 else f"{v:+.2f}%" for v in deltas)
        times = [
            [r["cpu_ns"] / r["repeats"] for r in data["results"][name][k]["samples"]]
            for k in ("previous", "ftftlc")
        ]
        faster = sum(new < old for old, new in zip(*times, strict=True))
        extra.append(f"| {NAMES[name]} | {changes} | {faster}/10 |")
    extra += [
        "",
        "## CPU time including all batches in µs",
        "",
        "Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.",
        "",
        HEADER,
        RULE,
    ]
    for n in NAMES:
        values = " | ".join(f"{unfiltered[n][k]/1000:.4f}" for k in LABELS)
        extra.append(f"| {NAMES[n]} | {values} |")
    extra.extend(
        [
            "",
            "## Batches retained (%)",
            "",
            "Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).",
            "",
            HEADER,
            RULE,
        ]
    )
    for n in NAMES:
        parts = []
        for k in LABELS:
            group = data["results"][n][k]["samples"]
            parts.append(
                f"{100*sum(s['accepted'] for s in group)/sum(s['attempted'] for s in group):.1f}"
            )
        extra.append(f"| [{NAMES[n]}]({n}.json.gz) | " + " | ".join(parts) + " |")
    return report + "\n".join(extra) + "\n"


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    output = render()
    path = HERE / "results.md"
    if "--write" in sys.argv:
        path.write_text(output)
    else:
        assert path.read_text() == output
    print("Verified 750 Apple samples, the raw batches and the independent rebuild")
