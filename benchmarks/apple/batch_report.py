"""Recompute the Apple Q8 study from all batches, including migrations."""

import argparse
import gzip
import json
import sys
from statistics import median

from batches import DEST, FIELDS, NAMES, combine, run
from publish import HEADER, HERE, LABELS, RULE, check_inputs, summarize, tables


def verify_task(folder, data, name):
    path = folder / (name + ".json.gz")
    raw = path.read_bytes()
    assert run.sha(raw) == data["batches"][name], name
    groups = json.loads(gzip.decompress(raw))
    result = data["results"][name]
    assert set(result) == set(groups) == set(LABELS)
    unfiltered = {}
    for label in LABELS:
        item = result[label]
        assert len(groups[label]) == len(item["samples"]) == 10
        assert name == "fluid" or item["max_error"] == 0
        times = []
        for rows, sample in zip(groups[label], item["samples"], strict=True):
            for count, cpu, inst, cycles, perf, wall in rows:
                assert count >= 2 and cpu > 0 and cycles > 0 and wall > 0
                assert 0 <= perf <= inst and inst > 0
            assert combine(rows) == sample, (name, label)
            times.append(sum(r[1] for r in rows) / sum(r[0] for r in rows))
        unfiltered[label] = median(times)
    return unfiltered


def q8_rows(data, unfiltered):
    q8 = data["results"]["q8"]
    times = {k: [s["cpu_ns"] / s["repeats"] for s in q8[k]["samples"]] for k in LABELS}
    lines = [
        "",
        "## Paired Q8 CPU time in ns per call",
        "",
        "Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.",
        "",
        HEADER.replace("Workload", "Sample"),
        RULE,
    ]
    for i in range(10):
        values = " | ".join(f"{times[k][i]:.2f}" for k in LABELS)
        lines.append(f"| {i + 1} | {values} |")
    for title, values in [
        ("P-core median", [median(times[k]) for k in LABELS]),
        ("Median including migrations", [unfiltered[k] for k in LABELS]),
    ]:
        lines.append(f"| {title} | " + " | ".join(f"{v:.2f}" for v in values) + " |")
    return lines


def control_rows(folder, data):
    control = json.loads((folder / "control.json").read_text())
    assert control["binaries"] == {k: data["binaries"][k]["cpp"] for k in LABELS}
    assert set(control["results"]["q8"]) == set(LABELS)
    lines = [
        "",
        "## Continuous Q8 control",
        "",
        "One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.",
        "",
        "| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |",
        "|---|---:|---:|---:|---:|",
    ]
    for label, title in zip(
        LABELS, ("FTFTLC", "Prior FTFTLC", "FTLC", "Clang", "GCC"), strict=True
    ):
        item = control["results"]["q8"][label]
        assert item["max_error"] == 0
        assert all(
            0 <= s["p_instructions"] <= s["instructions"] for s in item["samples"]
        )
        row = summarize(control, "q8", label)
        lines.append(
            f"| {title} | {1000 * row['cpu_us']:.2f} | {row['cycles']:.2f} | "
            f"{row['cpu_mad_pct']:.2f} | {row['p_instructions_pct']:.3f} |"
        )
    return lines


def render(folder, archived):
    data = json.loads((folder / "run.json").read_text())
    check_inputs(data, archived, grouped=True)
    assert (
        tuple(data["fields"]) == FIELDS
        and "benchmarks/apple/batches.py" in data["sources"]
    )
    stats, samples, unfiltered = {}, [], {}
    for name in NAMES:
        unfiltered[name] = verify_task(folder, data, name)
        stats[name] = {k: summarize(data, name, k) for k in LABELS}
        for item in data["results"][name].values():
            samples.extend(item["samples"])
    attempted = sum(s["attempted"] for s in samples)
    accepted = sum(s["accepted"] for s in samples)
    minimum = min(100 * s["p_instructions"] / s["instructions"] for s in samples)
    share = (
        100
        * sum(s["p_instructions"] for s in samples)
        / sum(s["instructions"] for s in samples)
    )
    lines = [
        f"# {data['cpu']} performance cores · Q8 store scheduling",
        "",
        "[Method and assembly](README.md) · [Sample counters and hashes](run.json)"
        if archived
        else "[Samples](run.json)",
        "",
        (
            f"The {len(samples)} samples include {accepted:,} of {attempted:,} timed batches. "
            f"Every included batch ran at least 99% of its instructions on P cores. "
            f"The lowest share in a two-second sample was {minimum:.3f}% and the combined share was {share:.3f}%."
        ),
    ]
    output = tables(lines, stats, "q8")
    extra = q8_rows(data, unfiltered["q8"])
    if archived or (folder / "control.json").exists():
        extra.extend(control_rows(folder, data))
    extra.extend(
        [
            "",
            "## Batches retained (%)",
            "",
            "The workload links contain the complete compressed JSON records in chronological order.",
            "",
            HEADER,
            RULE,
        ]
    )
    for name in NAMES:
        cells = []
        for label in LABELS:
            rows = data["results"][name][label]["samples"]
            ratio = sum(s["accepted"] for s in rows) / sum(s["attempted"] for s in rows)
            cells.append(f"{ratio * 100:.1f}")
        extra.append(f"| [{NAMES[name]}]({name}.json.gz) | " + " | ".join(cells) + " |")
    return output + "\n".join(extra) + "\n"


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--write", action="store_true", help="regenerate archived results"
    )
    mode.add_argument(
        "--local", action="store_true", help="summarize the local batch run"
    )
    args = parser.parse_args()
    folder = DEST if args.local else HERE / "q8"
    output = render(folder, not args.local)
    path = folder / "results.md"
    if args.write or args.local:
        path.write_text(output)
    else:
        assert path.read_text() == output
