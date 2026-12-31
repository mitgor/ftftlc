"""Combine the unchanged core suite and the extended workloads."""

import argparse
import csv
import io
import json
import sys
import statistics
from cases import HERE, NAMES, LABELS, OUT, fixtures

sys.path.insert(0, "benchmarks/suite")
import report_suite as core
from inputs import sha

DETAILS = {
    "composite": ["Alpha compositing", "2,048 RGBA pixels"],
    "structural": ["JSON structure", "160 records, 13,474 bytes"],
    "varints": ["Varint decoding", "3,072 unsigned integers"],
    "lookup": ["Key-value lookup", "2,048 probes, 75% hits"],
}


def read(name):
    return json.loads((OUT / name).read_text())


def collect():
    platforms, results = core.collect()
    native = read("sustained.json")
    rotated = read("rotating.json")
    guest = read("guests.json")
    original = core.read("sustained.json")
    assert set(guest["targets"]) == set(platforms) - {"apple"}
    assert (
        native["cpu"] == original["cpu"] and native["versions"] == original["versions"]
    )
    assert native["binaries"] == rotated["binaries"]
    assert set(native["results"]) == set(DETAILS) == set(NAMES)
    assert set(rotated["results"]) == {"varints", "lookup"}
    for path in [
        HERE / name for name in ("cases.py", "operations.c", "worker.c", "native.py")
    ] + [core.SOURCE / "counters.c"]:
        assert native["sources"][path.name] == sha(path.read_bytes()), path
    assert native["sources"]["operations.c"] == guest["kernels_sha256"]
    timing = io.StringIO()
    writer = csv.writer(timing, lineterminator="\n")
    writer.writerow(
        [
            "workload",
            "compiler",
            "schedule",
            "median_cpu_us",
            "median_elapsed_us",
            "measured_cpu_s",
            "measured_elapsed_s",
            "cycles_per_cpu_ns",
            "p_core_instruction_pct",
            "items_per_cpu_second",
        ]
    )
    for name, (data, n, expected) in fixtures().items():
        assert guest["inputs"][name] == sha(data)
        assert guest["outputs"][name] == sha(expected)
        for schedule, run in [("single", native), ("rotating", rotated)]:
            if name not in run["results"]:
                continue
            entries = results["apple"][name] = []
            assert set(run["results"][name]) == set(LABELS)
            for label in LABELS:
                row = run["results"][name][label]
                assert row["input_sha256"] == sha(data) and row["output_sha256"] == sha(
                    expected
                )
                stats = core.summarize(row)
                entries.append(stats)
                rate = statistics.median(
                    s["cycles"] / s["cpu_ns"] for s in row["samples"]
                )
                writer.writerow(
                    [
                        name,
                        label,
                        schedule,
                        stats["cpu_us"],
                        stats["wall_us"],
                        stats["measured_cpu_s"],
                        stats["measured_wall_s"],
                        round(rate, 3),
                        stats["p_core_pct"],
                        round(n * 1e6 / stats["cpu_us"]),
                    ]
                )
        for cpu, target in guest["targets"].items():
            ref = core.read(cpu + ".json")
            assert target["versions"] == ref["versions"]
            entries = results[cpu][name] = []
            for label in LABELS:
                key = label if label != "ftlc" else "ftlc+exporter"
                config = target["builds"][key]
                assert config.get("option") == ref["builds"][
                    "base" if label == "ftlc" else label
                ].get("option")
                count = config["instructions"][name]
                assert isinstance(count, int) and count > 0
                entries.append({"instructions": count})
    return platforms, results, timing.getvalue()


def files():
    platforms, results, timing = collect()
    work = {**core.WORK, **DETAILS}
    data = json.dumps(
        dict(
            platforms=platforms,
            work=work,
            labels=core.TITLES,
            colors=core.COLORS,
            results=results,
        ),
        ensure_ascii=False,
        separators=(",", ":"),
    ).replace("<", "\\u003c")
    html = (
        (core.SOURCE / "dashboard.template.html")
        .read_text()
        .replace("/*DATA*/", data)
        .replace("The five operations", "The nine operations")
        .replace('tree/main/benchmarks"', 'tree/main/benchmarks/extended"')
    )
    html = html.replace(
        "Each sample covers at least two CPU seconds.",
        "Each sample covers at least two CPU seconds. Server tests used rotating runs on a busy host. Compare within each workload.",
    )
    # Use the same renderers as the core report, preserving its original
    # five-workload files. The standalone chart shows just the four additions.
    saved = core.WORK
    try:
        core.WORK = work
        md = core.markdown(platforms, results).replace(
            "[Native samples](sustained.json)",
            "[Core samples](../../results/sustained.json) · [Extension samples](sustained.json) · [Server repeats](rotating.json)",
        )
        md = md.replace(
            "## Physical timings",
            "Server timings use the rotating runs on a busy host. See [CPU and elapsed time by schedule](timings.csv).\n\n## Physical timings",
        )
        core.WORK = DETAILS
        svg = core.svg(platforms["apple"], results["apple"])
        svg = (
            svg.replace('height="636"', 'height="552"')
            .replace("1120 636", "1120 552")
            .replace("M32 564h", "M32 480h")
            .replace('y="605"', 'y="521"')
        )
        svg = svg.replace("Warm-up excluded.", "Server tests on a busy host.")
    finally:
        core.WORK = saved
    return {
        "suite.csv": core.csv_data(results),
        "summary.md": md,
        "dashboard.html": html,
        "cpu.svg": svg,
        "timings.csv": timing,
    }


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    for name, value in files().items():
        path = OUT / name
        if args.write:
            path.write_text(value)
        else:
            assert path.read_text() == value, path
    print(
        "Verified 396 comparisons, including 360 selected native samples and 80 initial server samples"
    )
