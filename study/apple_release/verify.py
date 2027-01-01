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
    control_rows,
    paired_rows,
    summarize,
    tables,
    verify_task,
)


def load(name):
    return json.loads((HERE / (name + ".json")).read_text())


def verify(run):
    check_inputs(run, archived=False, focus="q8")
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest, path
    assert run["cpu"] == "Apple M4 Max" and tuple(run["fields"]) == FIELDS
    # Pin the driver and all workers built from the PR #12 merge.
    assert run["compilers"]["previous"]["sha256"] == (
        "39cfffcc9c58e62ebab3d3977c97e381da0086a3f08d5d64e26d6e4043f75dbb"
    )
    assert run["binaries"]["previous"] == {
        "native": "0da9d538799f62df32c8db7202a5f8a5107f395ba3551f2a3681a606fe7bd85d",
        "c": "d1eb925936d79a46ed120c94bc3297e5386222d3b6b66b03615492820b3aa8e4",
        "cpp": "832a7e1d1d22083387e5cc7d96b5892a52c51fc08b919d1b022bc9e2794540d2",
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
        for lang in ("c", "cpp"):
            assert run["binaries"][label][lang] in asm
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
        f"All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #12. Each of the {len(samples)} samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted {accepted:,} of {attempted:,} batches in chronological order. The table below also reports CPU time including migrations.",
    ]
    report = tables(lines, stats, "q8")
    extra = [
        "",
        "## Changes from PR #12",
        "",
        "A negative percentage means FTFTLC used less of that resource. The last column counts samples in which the new compiler used less CPU time than PR #12. Both workers started each numbered sample together.",
        "",
        "| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |",
        "|---|---:|---:|---:|---:|",
    ]
    for name in ("q8", "sobel", "nginx_escape", "sad", "nginx_hash"):
        before, after = (stats[name][k] for k in ("previous", "ftftlc"))
        changes = " | ".join(
            f"{100 * (after[m] / before[m] - 1):+.2f}%"
            for m in ("cpu_us", "cycles", "instructions")
        )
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
    extra.extend(paired_rows(data, unfiltered["q8"], "q8", "Q8"))
    extra.extend(control_rows(HERE, data, "q8", "Q8", archived=True))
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
    print(
        "Verified 750 Apple samples, five continuous Q8 controls and the release rebuild"
    )
