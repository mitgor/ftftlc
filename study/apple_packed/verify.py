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
    assert run["cpu"] == "Apple M4 Max" and tuple(run["fields"]) == FIELDS
    previous = json.loads((ROOT / "benchmarks/apple/sad/run.json").read_text())
    for key in ("compilers", "binaries"):
        assert run[key]["previous"] == previous[key]["previous"]
    assert run["sources"] == previous["sources"]
    rebuild = load("rebuild")
    assert rebuild["smoke"] and rebuild["flags"] == run["flags"]
    assert rebuild["workers"] == run["workers"]
    assert set(rebuild["results"]) == set(NAMES)
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in rebuild["results"].values())
    assert rebuild["binaries"]["ftftlc"] == run["binaries"]["ftftlc"]
    assert (
        rebuild["binaries"]["ftftlc"]["native"]
        == previous["binaries"]["ftftlc"]["native"]
    )
    assert all(run["sources"][k] == v for k, v in rebuild["sources"].items())
    assert run["compilers"]["ftftlc"] == rebuild["compilers"]["ftftlc"]
    initial = run["initial_build"]["binaries"]
    assert {k for k, v in run["binaries"]["ftftlc"].items() if initial[k] != v} == {"c"}
    asm = (HERE / "loops.asm").read_text()
    for label in LABELS:
        for lang in ("c", "cpp"):
            assert run["binaries"][label][lang] in asm
    return {n: verify_task(HERE, run, n) for n in NAMES}


def short_test(run):
    data = load("short")
    assert data["source"] == hashlib.sha256((HERE / "short.c").read_bytes()).hexdigest()
    assert data["drivers"]["previous"] == run["compilers"]["previous"]["sha256"]
    assert data["drivers"]["ftftlc"] == load("rebuild")["compilers"]["ftftlc"]["sha256"]
    assert (
        set(data["results"])
        == set(data["binaries"])
        == set(data["drivers"])
        == {"ftftlc", "previous"}
    )
    rows = [
        "",
        "## Short dot-product regression test",
        "",
        "This [separate test](short.c) calls a function with a maximum of 15 blocks once for each length 1 through 15. Each reported unit covers 15 calls and 120 dot products. The standard Q8 benchmark always uses 256 blocks. All ten intervals in [this control](short.json) are included, regardless of core placement.",
        "",
        "| Driver | CPU ns | Cycles | Instructions | P-core instructions |",
        "|---|---:|---:|---:|---:|",
    ]
    for key in ("previous", "ftftlc"):
        group = data["results"][key]
        assert len(group) == 10
        assert all(
            s["cpu_ns"] >= 2e9
            and s["repeats"] > 0
            and s["cycles"] > 0
            and 0 <= s["p_instructions"] <= s["instructions"]
            for s in group
        )
        row = summarize(
            {"results": {"short": {key: {"samples": group, "max_error": 0}}}},
            "short",
            key,
        )
        label = "PR #8" if key == "previous" else "FTFTLC"
        rows.append(
            f"| {label} | {1000*row['cpu_us']:.2f} | {row['cycles']:,.1f} | {row['instructions']:,.1f} | {row['p_instructions_pct']:.2f}% |"
        )
    return rows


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
        f"All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #8. Each of the {len(samples)} samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted {accepted:,} of {attempted:,} batches in chronological order. The table below also reports CPU time including migrations.",
    ]
    report = tables(lines, stats, "nginx_escape")
    extra = [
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
    extra.extend(short_test(data))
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
        "Verified 750 Apple samples, five continuous Q8 controls and both short-dot tests"
    )
