"""Validate all standard P-core attempts and reproduce the published medians."""

import argparse
import json
import sys
from pathlib import Path

from measure import NAMES, qualified, run
from report import source_digest, summarize

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
LABELS = ["ftftlc", "previous", "ftlc", "clang", "gcc"]
HEADER = "| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |"
RULE = "|---|---:|---:|---:|---:|---:|"


def check_inputs(data, archived, *, focus="nginx_escape"):
    assert not data["smoke"] and data["flags"] == ["-O3"]
    assert "arm64" in data["os"]
    if archived:
        assert data["cpu"] == "Apple M4 Max"
    assert list(data["workers"]) == list(NAMES)
    if focus != "nginx_escape":
        assert set(data["results"]) == set(data["batches"]) == set(NAMES)
    else:
        assert list(data["rounds"]) == list(NAMES)
    assert set(data["binaries"]) == set(data["compilers"]) == set(LABELS)
    if archived:
        path = {
            "nginx_escape": "escape.asm",
            "q8": "q8/loops.asm",
            "q8-loads": "q8-loads/loops.asm",
            "q8-wide": "q8-wide/loops.asm",
            "q8-ahead": "q8-ahead/loops.asm",
            "q8-middle": "q8-middle/loops.asm",
            "q8-tail": "q8-tail/loops.asm",
            "q8-eight": "q8-eight/loops.asm",
            "q8-fifteen": "q8-fifteen/loops.asm",
            "q8-full-stream": "q8-full-stream/loops.asm",
            "q8-short-loads": "q8-short-loads/loops.asm",
            "q8-pairs": "q8-pairs/loops.asm",
            "q8-throughput": "q8-throughput/loops.asm",
            "q8-31": "q8-31/loops.asm",
            "nginx_hash": "hash/loops.asm",
            "sad": "sad/loops.asm",
            "sobel": "sobel/loops.asm",
        }
        asm = (HERE / path[focus]).read_text()
        if focus.startswith("q8-"):
            focus = "q8"
    for label in LABELS:
        assert set(data["binaries"][label]) == {"native", "cpp", "c"}
        if archived and label != "ftlc":
            assert data["binaries"][label][data["workers"][focus]] in asm
    sources = data["sources"]
    assert {
        "benchmarks/" + name
        for name in (
            "standard.py",
            "apple/measure.py",
            "suite/counters.c",
            "native10/run.py",
            "native10/worker.c",
            "native10/fluid.c",
            "native10/fixtures.py",
            "suite/kernels.c",
            "extended/operations.c",
            "compute/bench.py",
            "compute/kernels.c",
            "compute/kernels.cpp",
            "compute/worker.h",
            "compute/fixtures.py",
        )
    } <= sources.keys()
    for path, digest in sources.items():
        if path.startswith("benchmarks/"):
            assert source_digest(ROOT / path, digest) == digest, path
    # Match the archived fixture hashes independently of the local build.
    native = json.loads((ROOT / "study/windows/results/apple.json").read_text())
    compute = json.loads((HERE.parent / "compute/results/blocks.json").read_text())
    assert sources["build/codec.c"] == native["sources"]["codec.c"]
    prefix = "build/standard/fixtures/"
    assert sources[prefix + "members.json"] == native["sources"]["members.json"]
    for name, worker in data["workers"].items():
        assert worker == (
            "native" if name in run.NAMES else "cpp" if name in ("q8", "sobel") else "c"
        )
        reference = native if name in run.NAMES else compute
        for ext in (".bin", ".ref"):
            assert sources[prefix + name + ext] == reference["sources"][name + ext]


def render(data, archived):
    check_inputs(data, archived)
    stats, selected = {}, []
    rejected = total = 0
    for name, rounds in data["rounds"].items():
        assert 1 <= len(rounds) <= 10
        assert min(len(qualified(rounds[:-1], k)) for k in LABELS) < 10
        results = {}
        for group in rounds:
            assert set(group) == set(LABELS)
            for k, item in group.items():
                summarize({"results": {name: group}}, name, k)
                if name != "fluid":
                    assert item["max_error"] == 0
                for s in item["samples"]:
                    assert 0 <= s["p_instructions"] <= s["instructions"]
                    rejected += 100 * s["p_instructions"] < 99 * s["instructions"]
                    total += 1
        for k in LABELS:
            samples = qualified(rounds, k)[:10]
            selected.extend(samples)
            results[k] = {"samples": samples, "max_error": rounds[0][k]["max_error"]}
        stats[name] = {
            k: summarize({"results": {name: results}}, name, k) for k in LABELS
        }
    minimum = min(100 * s["p_instructions"] / s["instructions"] for s in selected)
    share = (
        100
        * sum(s["p_instructions"] for s in selected)
        / sum(s["instructions"] for s in selected)
    )
    lines = [
        f"# {data['cpu']} performance-core results",
        "",
        "[Method and assembly](README.md) · [All measured intervals](performance.json)"
        if archived
        else "[All measured intervals](performance.json)",
        "",
        (
            f"On {data['os']}, {len(selected)} intervals were used for the tables. "
            f"The lowest P-core instruction share among them was {minimum:.3f}% and the combined share was {share:.3f}%. "
            f"Of {total} recorded intervals, {rejected} fell below 99% and {total - rejected - len(selected)} "
            "were extra qualifying intervals from concurrent reruns."
        ),
    ]
    return tables(
        lines, stats, "nginx_escape", {n: len(r) for n, r in data["rounds"].items()}
    )


def tables(lines, stats, focus, rounds=None):
    lines.extend(
        [
            "",
            "## Median CPU time per call in µs",
            "",
            "Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.",
            "",
            HEADER + " Savings |" + (" Rounds |" if rounds else ""),
            RULE + "---:|" + ("---:|" if rounds else ""),
        ]
    )
    for name, row in stats.items():
        times = [r["cpu_us"] for r in row.values()]
        saved = 100 * (1 - times[0] / min(times[-2:]))
        values = " | ".join(f"{v:.4f}" for v in times)
        extra = f" {rounds[name]} |" if rounds else ""
        lines.append(f"| {NAMES[name]} | {values} | {saved:.1f}% |" + extra)
    lines.extend(
        [
            "",
            "## " + NAMES[focus],
            "",
            (
                "The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. "
                "Positive percentages mean FTFTLC used less of the indicated resource."
            ),
            "",
            "| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |",
            "|---|---:|---:|---:|---:|---:|",
        ]
    )
    row = stats[focus]
    for metric, title in [
        ("cpu_us", "CPU time"),
        ("cycles", "Cycles"),
        ("instructions", "Instructions"),
    ]:

        def saved(label, reference, metric=metric):
            return 100 * (1 - row[label][metric] / row[reference][metric])

        values = [
            saved(k, other)
            for other in ("clang", "gcc")
            for k in ("previous", "ftftlc")
        ]
        values.append(saved("ftftlc", "previous"))
        cells = ("0.0%" if abs(v) < 0.05 else f"{v:.1f}%" for v in values)
        lines.append(f"| {title} | " + " | ".join(cells) + " |")
    for key, title, fmt in [
        ("cycles", "Median cycles per call", ",.0f"),
        ("instructions", "Median retired instructions per call", ",.0f"),
        (
            "cpu_mad_pct",
            "Median absolute deviation as a percentage of median CPU time",
            ".2f",
        ),
        ("p_instructions_pct", "Percentage of instructions on P cores", ".3f"),
        ("scheduled_pct", "Process CPU time as a percentage of wall time", ".1f"),
    ]:
        lines.extend(["", "## " + title, "", HEADER, RULE])
        for name, row in stats.items():
            values = " | ".join(format(r[key], fmt) for r in row.values())
            lines.append(f"| {NAMES[name]} | {values} |")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--write", action="store_true", help="regenerate the archived tables"
    )
    mode.add_argument(
        "--local",
        action="store_true",
        help="summarize the five-compiler run under build/standard",
    )
    args = parser.parse_args()
    folder = ROOT / "build/standard" if args.local else HERE
    output = render(
        json.loads((folder / "performance.json").read_text()), not args.local
    )
    if args.local:
        (folder / "performance.md").write_text(output)
    elif args.write:
        (HERE / "results.md").write_text(output)
    else:
        assert (HERE / "results.md").read_text() == output
