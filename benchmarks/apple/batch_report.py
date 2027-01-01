"""Recompute the Apple performance-core studies from all batches, including migrations."""

import argparse
import gzip
import json
import sys
from statistics import median

from batches import DEST, FIELDS, NAMES, combine, run
from publish import HEADER, HERE, LABELS, RULE, check_inputs, summarize, tables
from q8_control import SCHEDULES, add_studies, by_length
from q8_lengths import COMPILERS, LENGTHS, prefixes


def verify_task(folder, data, name, labels=LABELS):
    path = folder / (name + ".json.gz")
    raw = path.read_bytes()
    assert run.sha(raw) == data["batches"][name], name
    groups = json.loads(gzip.decompress(raw))
    result = data["results"][name]
    assert set(result) == set(groups) == set(labels)
    unfiltered = {}
    for label in labels:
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


def paired_rows(data, unfiltered, focus, workload):
    results = data["results"][focus]
    times = {
        k: [s["cpu_ns"] / s["repeats"] for s in results[k]["samples"]] for k in LABELS
    }
    lines = [
        "",
        f"## Paired {workload} CPU time in ns per call",
        "",
        "Workers began each numbered sample together. Each call "
        + {
            "q8": "computes 256 signed 32-byte dot products.",
            "nginx_hash": "hashes 512 HTTP field names.",
            "sobel": "writes both gradients for the 62×62 interior of a 64×64 image.",
            "sad": "computes 32 sums of absolute differences for pairs of 16×16 byte blocks.",
        }[focus],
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


def schedule_rows(folder, control, archived):
    schedule = control["schedule"]
    for k in ("previous", "ftftlc"):
        assert schedule["binaries"][k] == control["binaries"][k]
    if archived:
        assert schedule["binaries"]["forward"] in (folder / "loops.asm").read_text()
    unfiltered = verify_task(folder, schedule, "schedule", SCHEDULES)
    lines = [
        "",
        "## SAD load order",
        "",
        "A separate [three-worker run](schedule.json.gz) uses the same P-core rule and fixtures. Each row gives the median of ten samples.",
        "",
        "| Schedule | CPU ns | Cycles | Instructions | CPU MAD (%) | CPU ns including migrations |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for label, title in zip(
        SCHEDULES,
        (
            "32 bytes, prior",
            "64 bytes, both forward",
            "64 bytes, second pair first on B",
        ),
        strict=True,
    ):
        row = summarize(schedule, "schedule", label)
        lines.append(
            f"| {title} | {1000 * row['cpu_us']:.2f} | {row['cycles']:.2f} | "
            f"{row['instructions']:.2f} | {row['cpu_mad_pct']:.2f} | {unfiltered[label]:.2f} |"
        )
    return lines


def control_rows(folder, data, focus, workload, archived):
    control = json.loads((folder / "control.json").read_text())
    worker = data["workers"][focus]
    assert control["binaries"] == {k: data["binaries"][k][worker] for k in LABELS}
    lines = continuous_rows(control, focus, workload)
    if focus == "sad" and (archived or "schedule" in control):
        lines.extend(schedule_rows(folder, control, archived))
    if focus == "nginx_hash":
        assert control["sorted_hash"] == {
            ext: run.sha(blob) for ext, blob in by_length(data).items()
        }
        lines.extend(continuous_rows(control, "sorted_hash", "NGINX hash by length"))
    return lines


def continuous_rows(control, focus, workload):
    assert set(control["results"][focus]) == set(LABELS)
    lines = [
        "",
        f"## Continuous {workload} control",
        "",
        "Supplemental [round](control.json) with the same 512 names sorted by length. All ten intervals per worker are included."
        if focus == "sorted_hash"
        else "One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.",
        "",
        "| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |",
        "|---|---:|---:|---:|---:|",
    ]
    for label, title in zip(
        LABELS, ("FTFTLC", "Prior FTFTLC", "FTLC", "Clang", "GCC"), strict=True
    ):
        item = control["results"][focus][label]
        assert item["max_error"] == 0
        assert all(
            0 <= s["p_instructions"] <= s["instructions"] for s in item["samples"]
        )
        row = summarize(control, focus, label)
        lines.append(
            f"| {title} | {1000 * row['cpu_us']:.2f} | {row['cycles']:.2f} | "
            f"{row['cpu_mad_pct']:.2f} | {row['p_instructions_pct']:.3f} |"
        )
    return lines


def length_rows(folder, data):
    extra = json.loads((folder / "lengths.json").read_text())
    assert extra["binaries"] == {k: data["binaries"][k]["cpp"] for k in COMPILERS}
    inputs = {
        f"q8_{n}": [run.sha(raw), run.sha(ref)]
        for n, raw, ref in prefixes(data)
        if n in LENGTHS
    }
    assert inputs == extra["inputs"]
    assert set(extra["results"]) == set(extra["batches"]) == set(inputs)
    lines = [
        "",
        "## Q8 by block count",
        "",
        "Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.",
        "",
        "| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for n in LENGTHS:
        name = f"q8_{n}"
        verify_task(folder, extra, name, COMPILERS)
        stats = [summarize(extra, name, k) for k in COMPILERS]
        cells = [1000 * r["cpu_us"] for r in stats]
        for metric in ("cycles", "instructions"):
            cells.extend(r[metric] for r in stats[:2])
        lines.append(
            f"| [{n}]({name}.json.gz) | " + " | ".join(f"{v:.2f}" for v in cells) + " |"
        )
    return lines


def render(folder, archived, focus):
    title, study = {
        "q8": ("Q8", "Q8 store scheduling"),
        "q8-loads": ("Q8", "Q8 loads and cleanup"),
        "nginx_hash": ("NGINX hash", "NGINX header hashing"),
        "sobel": ("OpenCV Sobel", "OpenCV Sobel halfword accumulation"),
        "sad": ("FFmpeg SAD", "FFmpeg SAD load scheduling"),
    }[focus]
    data = json.loads((folder / "run.json").read_text())
    check_inputs(data, archived, focus=focus)
    lengths = focus == "q8-loads"
    if lengths:
        focus = "q8"
        if archived:
            prior = json.loads(
                (HERE.parents[1] / "study/apple_pair/run.json").read_text()
            )
            assert data["compilers"]["previous"] == prior["compilers"]["ftftlc"]
            assert data["sources"] == prior["sources"]
            for worker in ("native", "c"):
                assert (
                    data["binaries"]["ftftlc"][worker]
                    == prior["binaries"]["ftftlc"][worker]
                )
    if archived and focus == "sobel":
        baseline = json.loads(
            (HERE.parents[1] / "study/apple_packed/run.json").read_text()
        )
        assert data["compilers"]["previous"] == baseline["compilers"]["ftftlc"]
        assert data["sources"] == baseline["sources"]
        rebuild = json.loads((folder / "rebuild.json").read_text())
        assert rebuild["smoke"] and set(rebuild["results"]) == set(NAMES)
        for key in ("cpu", "os", "flags", "workers", "binaries"):
            assert rebuild[key] == data[key]
        for name, result in rebuild["results"].items():
            assert set(result) == set(LABELS)
            for item in result.values():
                assert item["max_error"] <= (1e-6 if name == "fluid" else 0)
        assert all(data["sources"][k] == v for k, v in rebuild["sources"].items())
        for worker in ("native", "c"):
            assert (
                data["binaries"]["ftftlc"][worker]
                == baseline["binaries"]["ftftlc"][worker]
            )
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
        f"# {data['cpu']} performance cores · {study}",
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
    output = tables(lines, stats, focus)
    extra = paired_rows(data, unfiltered[focus], focus, title)
    if archived or (folder / "control.json").exists():
        extra.extend(control_rows(folder, data, focus, title, archived))
    if lengths:
        extra.extend(length_rows(folder, data))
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
    add_studies(parser).add_argument(
        "--q8-loads",
        action="store_const",
        const="q8-loads",
        dest="focus",
        help="check the Q8 loads and cleanup study",
    )
    args = parser.parse_args()
    folder = (
        DEST
        if args.local
        else HERE / ("hash" if args.focus == "nginx_hash" else args.focus)
    )
    output = render(folder, not args.local, args.focus)
    path = folder / "results.md"
    if args.write or args.local:
        path.write_text(output)
    else:
        assert path.read_text() == output
