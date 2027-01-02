"""Recompute the Pi 5 report from the sustained measurements."""

import argparse
import csv
from io import StringIO
import json
from pathlib import Path
from statistics import geometric_mean, median, quantiles

RESULTS = Path(__file__).parent / "results"
NAMES = dict(
    decimal="Decimal",
    histogram="Histogram",
    fir="FIR",
    heapsort="Heapsort",
    gzip="Gzip",
    composite="Composite",
    structural="JSON scan",
    varints="Varints",
    lookup="Lookup",
    fluid="Fluid",
    q8="Q8 dot",
    sobel="Sobel",
    sad="Block SAD",
    nginx_hash="NGINX hash",
    nginx_escape="NGINX escape",
)
COMPILERS = dict(ftftlc="FTFTLC", ftlc="FTLC", clang="Clang", gcc="GCC")


def load(path, names, labels, perf=True):
    data = json.loads(path.read_text())
    assert data["cpu"].startswith("Raspberry Pi 5 Model B")
    assert data["flags"] == ["-O3", "-mcpu=cortex-a76"] and not data["smoke"]
    assert set(data["results"]) == set(data["workers"]) == set(names)
    assert set(data["compilers"]) == set(data["binaries"]) == set(labels)
    assert bool(data.get("counters")) == perf
    for name, items in data["results"].items():
        assert set(items) == set(labels)
        for label, item in items.items():
            assert data["binaries"][label][data["workers"][name]]
            assert 0 <= item["max_error"] <= (1e-6 if name == "fluid" else 0)
            assert len(item["samples"]) == 10
            for sample in item["samples"]:
                assert sample["repeats"] > 0 and sample["cpu_ns"] >= 2_000_000_000
                if perf:
                    assert sample["cycles"] > 0 and sample["instructions"] > 0
    return data


def per_call(item, key="cpu_ns"):
    return [s[key] / s["repeats"] for s in item["samples"]]


def medians(data, out):
    times = {}
    for name in NAMES:
        times[name] = {}
        for label in COMPILERS:
            item = data["results"][name][label]
            samples = per_call(item)
            q1, _, q3 = quantiles(samples, method="inclusive")
            us = times[name][label] = median(samples) / 1000
            counts = [median(per_call(item, k)) for k in ("cycles", "instructions")]
            out.writerow(
                [
                    name,
                    label,
                    f"{us:.6f}",
                    f"{(q3 - q1) / 1000:.6f}",
                    *(f"{v:.2f}" for v in counts),
                ]
            )
    return times


def check_control(suite, paired, names):
    assert (paired["cpu"], paired["os"]) == (suite["cpu"], suite["os"])
    for path, digest in paired["sources"].items():
        assert suite["sources"][path] == digest, path
    assert paired["compilers"]["ftftlc"] == suite["compilers"]["ftftlc"]
    for name in names:
        worker = suite["workers"][name]
        assert worker == paired["workers"][name]
        assert (
            paired["binaries"]["ftftlc"][worker] == suite["binaries"]["ftftlc"][worker]
        )
        assert (
            paired["binaries"]["previous"][worker]
            != suite["binaries"]["ftftlc"][worker]
        )


def heap_comparison(suite, paired):
    before = load(RESULTS / "heap-before.json", ["heapsort"], COMPILERS, perf=False)
    assert (before["cpu"], before["os"]) == (suite["cpu"], suite["os"])
    for path, digest in before["sources"].items():
        # The original baseline predates optional PMU support.
        if path not in ("benchmarks/standard.py", "benchmarks/native10/run.py"):
            assert suite["sources"][path] == digest, path
    for label in ("ftlc", "clang", "gcc"):
        assert before["compilers"][label] == suite["compilers"][label]
        assert before["binaries"][label]["native"] == suite["binaries"][label]["native"]
    assert paired["compilers"]["previous"] == before["compilers"]["ftftlc"]
    assert (
        paired["binaries"]["previous"]["native"]
        == before["binaries"]["ftftlc"]["native"]
    )

    heap = paired["results"]["heapsort"]
    changes = []
    for key, title, scale in (
        ("cpu_ns", "CPU time (µs)", 1000),
        ("cycles", "User cycles", 1),
        ("instructions", "Retired user instructions", 1),
    ):
        old, new = (
            median(per_call(heap[k], key)) / scale for k in ("previous", "ftftlc")
        )
        changes.append(
            f"| {title} | {old:,.2f} | {new:,.2f} | {100 * (new / old - 1):+.1f}% |"
        )
    start = before["results"]["heapsort"]
    return f"""## Heapsort experiment

In the [initial four-way run](heap-before.json), FTFTLC took {median(per_call(start['ftftlc'])) / 1000:.2f} µs and upstream FTLC took {median(per_call(start['ftlc'])) / 1000:.2f} µs.
The [A76 change](../../../src/arch/selected_load.h) separates the two-child descent from the guarded tail and computes both possible next indices alongside the loads.
The kernel and its input stayed unchanged.

A [separate two-worker run](control.json) compared the exact pre-change and optimized executables concurrently. These medians are from that comparison alone.

| Per call | Before | After | Change |
|---|---:|---:|---:|
{chr(10).join(changes)}"""


RUNS = {
    RESULTS: ["heapsort"],
    RESULTS / "four": ["fir", "varints", "fluid", "sad"],
    RESULTS / "lookup": ["lookup", "histogram", "sad"],
    RESULTS / "blend": ["heapsort", "composite", "varints", "fluid"],
    RESULTS / "recovery": ["lookup", "histogram", "heapsort", "sad"],
    RESULTS / "blocks": ["lookup", "histogram", "sad", "q8"],
    RESULTS / "short": ["lookup", "histogram", "sad", "q8"],
    RESULTS / "alignment": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "tails": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "halves": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "pairs": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "groups": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "quartets": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "linear": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "early": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "batched": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "hashes": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "overlap": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "exits": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "fourbins": ["varints", "lookup", "histogram", "sad", "q8"],
    RESULTS / "latest": ["varints", "lookup", "histogram", "sad", "q8"],
}

# RUNS is chronological. Each new report keeps earlier probes unless
# the corresponding format has an explicit historical case below.
def runs_since(first):
    runs = tuple(RUNS)
    return runs[runs.index(RESULTS / first):]


def changes_table(paired, names):
    changes = []
    separated = 0
    for name in names:
        items = paired["results"][name]
        separated += max(per_call(items["ftftlc"])) < min(per_call(items["previous"]))
        values = [NAMES[name]]
        for key in ("cpu_ns", "cycles", "instructions"):
            old, new = (median(per_call(items[k], key)) for k in ("previous", "ftftlc"))
            if key == "cpu_ns":
                values.append(f"{old / 1000:.4f} → {new / 1000:.4f}")
            else:
                values.append(f"{old:,.1f} → {new:,.1f}")
            delta = round(100 * (new / old - 1), 1)
            values.append(f"{delta:+.1f}%" if delta else "0.0%")
        changes.append("| " + " | ".join(values) + " |")
    return f"""On {separated} of {len(names)} workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
{chr(10).join(changes)}"""


def tuned_comparison(paired, names, directory):
    if "composite" in names:
        section = "heapsort-composite-varints-and-fluid"
        previous = (
            "[Earlier lookup, histogram and SAD experiment](../lookup/summary.md)"
        )
    elif directory == RESULTS / "latest":
        section = "masked-retries-and-short-histograms"
        previous = "[Previous four-bin counts and short reductions](../fourbins/summary.md)"
    elif directory == RESULTS / "fourbins":
        section = "four-bin-counts-and-short-reductions"
        previous = "[Previous longer probes and short vector tails](../exits/summary.md)"
    elif directory == RESULTS / "exits":
        section = "longer-probes-and-short-vector-tails"
        previous = "[Previous overlapping probes, two-bin counts and block remainders](../overlap/summary.md)"
    elif directory == RESULTS / "overlap":
        section = "overlapping-probes-two-bin-counts-and-block-remainders"
        previous = "[Previous lookup hashes, short histograms and vector tails](../hashes/summary.md)"
    elif directory == RESULTS / "hashes":
        section = "lookup-hashes-short-histograms-and-vector-tails"
        previous = "[Previous results for batched lookup and vector histograms](../batched/summary.md)"
    elif directory == RESULTS / "batched":
        section = "batched-lookup-and-vector-histograms"
        previous = "[Previous results for Q8 early loads and SAD layout](../early/summary.md)"
    elif directory == RESULTS / "early":
        section = "q8-early-loads-and-sad-layout"
        previous = "[Earlier dense lookup and short vector tails](../linear/summary.md)"
    elif directory == RESULTS / "linear":
        section = "dense-lookup-and-short-vector-tails"
        previous = "[Earlier four-bin histograms and short Q8](../quartets/summary.md)"
    elif directory == RESULTS / "quartets":
        section = "four-bin-histograms-and-short-q8"
        previous = "[Earlier grouped lookup and Q8 remainders](../groups/summary.md)"
    elif directory == RESULTS / "groups":
        section = "grouped-lookup-and-q8-remainders"
        previous = "[Earlier Q8 pairs and short histograms](../pairs/summary.md)"
    elif directory == RESULTS / "pairs":
        section = "q8-pairs-and-short-histograms"
        previous = "[Earlier Q8 at 20 to 30 blocks](../halves/summary.md)"
    elif directory == RESULTS / "halves":
        section = "q8-at-20-to-30-blocks"
        previous = "[Earlier Q8 boundaries and SAD tails](../tails/summary.md)"
    elif directory == RESULTS / "tails":
        section = "q8-boundaries-and-sad-tails"
        previous = "[Earlier varint recovery and Q8 regressions](../alignment/summary.md)"
    elif directory == RESULTS / "alignment":
        section = "varint-alignment-and-short-blocks"
        previous = "[Earlier short inputs and varint regression](../short/summary.md)"
    elif directory == RESULTS / "short":
        section = "short-inputs-and-cortex-a76-scheduling"
        previous = "[Earlier block scheduling and short-input regressions](../blocks/summary.md)"
    elif "q8" in names:
        section = "lookup-histogram-sad-and-q8-dot"
        previous = "[Earlier lookup recovery and loop scheduling](../recovery/summary.md)"
    elif "lookup" in names and "heapsort" in names:
        section = "lookup-recovery-and-loop-scheduling"
        previous = "[Earlier suite and lookup regression](../blend/summary.md)"
    elif "lookup" in names:
        section = "lookup-histogram-and-sad"
        previous = (
            "[Earlier FIR, varints, fluid and SAD experiment](../four/summary.md)"
        )
    else:
        section = "four-workload-follow-up"
        previous = "[Earlier suite and heapsort experiment](../summary.md)"
    return f"""## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
{changes_table(paired, names)}

[Code generation and safeguards](../../README.md#{section}) · {previous}"""


def counter_trials(path, names, extended=False):
    note = (
        "These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction."
        if "lookup" in names
        else "These trials helped select the schedules and are separate from the sustained comparisons above."
    )
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    rounds = 15 if extended else 8
    assert len(rows) == len(names) * 2 * rounds
    table = []
    for name in names:
        values = [NAMES[name]]
        for key in ("cycles", "instructions", "branch_misses", "cache_misses"):
            pair = []
            for label in ("previous", "ftftlc"):
                samples = [
                    r for r in rows if r["workload"] == name and r["compiler"] == label
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, rounds + 1))
                pair.append(median(float(r[key]) for r in samples))
            values.append(f"{pair[0]:,.2f} → {pair[1]:,.2f}")
        table.append("| " + " | ".join(values) + " |")
    if extended:
        return f"""## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
{chr(10).join(table)}"""
    return f"""## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. {note}

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
{chr(10).join(table)}"""


def lookup_table(path, field, cases, rounds, labels=("previous", "ftftlc")):
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    assert len(rows) == len(cases) * len(labels) * rounds
    table = []
    for case in cases:
        values = [str(case)]
        for key in ("cycles", "branch_misses", "cache_misses"):
            pair = []
            for label in labels:
                samples = [
                    r for r in rows if r["workload"] == "lookup"
                    and r["compiler"] == label and int(r[field]) == case
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, rounds + 1))
                pair.append(median(float(r[key]) for r in samples))
            values.append(" → ".join(f"{n:,.2f}" for n in pair))
        table.append("| " + " | ".join(values) + " |")
    return "\n".join(table)


def regression_checks(path):
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    show_instructions = path.parent in runs_since("linear")
    if show_instructions:
        if __package__:
            from .probe import OCCUPANCIES, SAD_CHECKS, SHORT_HISTOGRAMS
        else:
            from probe import OCCUPANCIES, SAD_CHECKS, SHORT_HISTOGRAMS
        if path.parent == RESULTS / "linear":
            earlier, pushed, end, folder = "b4b19df", "19a13c8", "fd882e2", "quartets"
        elif path.parent == RESULTS / "early":
            earlier, pushed, end, folder = "19a13c8", "513a923", "d815bc9", "linear"
        elif path.parent == RESULTS / "batched":
            earlier, pushed, end, folder = "513a923", "c484305", "227fc00", "early"
        elif path.parent == RESULTS / "hashes":
            earlier, pushed, end, folder = "c484305", "4f48d06", "37459f6", "batched"
        elif path.parent == RESULTS / "overlap":
            earlier, pushed, end, folder = "4f48d06", "98a1deb", "ed7110a", "hashes"
        elif path.parent == RESULTS / "exits":
            earlier, pushed, end, folder = "8437574", "be1de4a", "172bb33", "overlap"
        elif path.parent == RESULTS / "fourbins":
            earlier, pushed, end, folder = "be1de4a", "b7dc178", "8898153", "exits"
        else:
            earlier, pushed, end, folder = "b7dc178", "e3d178b", "ca42d24", "fourbins"
        if path.parent == RESULTS / "batched":
            sad_lengths = (1, 2, 3, 4, 6, 7, 8, 13, 16, 17, 18, 24, 29, 32)
        elif path.parent == RESULTS / "hashes":
            sad_lengths = (1, 2, 3, 4, 6, 7, 8, 13, 16, 17, 18, 24, 26, 27, 28, 29, 32)
        elif path.parent not in runs_since("overlap"):
            sad_lengths = (2, 3, 4, 6, 7, 13, 17, 18, 24, 29, 32)
        else:
            sad_lengths = SAD_CHECKS
        title = "Dense lookup, histogram and SAD"
        cases = [(f"lookup-{n}", f"Lookup, {n} slots occupied") for n in OCCUPANCIES]
        if path.parent in runs_since("batched"):
            cases.append(("1", "Single-bin histogram"))
        if path.parent != RESULTS / "linear":
            cases.append(("2", "Two-bin histogram"))
        cases += [("4", "Four-bin histogram"), ("8", "Eight-bin histogram")]
        if path.parent in runs_since("batched"):
            cases.append(("16", "Sixteen-bin histogram"))
        if path.parent in runs_since("hashes"):
            cases += [(f"histogram-{words}-{bins}", f"Histogram, {words} words, {bins} bins")
                      for words, bins in SHORT_HISTOGRAMS]
        cases += [(f"sad-{n}", f"SAD, {n} blocks") for n in sad_lengths]
    else:
        earlier, pushed, end, folder = "088fad4", "b4b19df", "4e449ba", "groups"
        title = "Four-bin histogram and full-size SAD"
        cases = [("4", "Four-bin histogram"), ("sad", "SAD, 32 blocks")]
    assert len(rows) == 45 * len(cases)
    table = []
    for case, name in cases:
        values, instructions = [], []
        for label in (earlier, "previous", "ftftlc"):
            group = [r for r in rows if r["case"] == case and r["compiler"] == label]
            assert sorted(int(r["sample"]) for r in group) == list(range(1, 16))
            assert all(float(r["cycles"]) > 0 and float(r["instructions"]) > 0 for r in group)
            values.append(median(float(r["cycles"]) for r in group))
            instructions.append(median(float(r["instructions"]) for r in group))
        old, start, new = values
        table.append(
            f"| {name} | {old:,.2f} | {start:,.2f} | {new:,.2f} "
            f"| {100 * (new / old - 1):+.2f}% | {100 * (new / start - 1):+.2f}% |"
        )
        if show_instructions:
            table[-1] += f" {instructions[1]:,.0f} → {instructions[2]:,.0f} |"
    extra = " Instructions, push → tuned |" if show_instructions else ""
    control = control_sources(path, folder)
    first = "Main" if path.parent == RESULTS / "exits" else "Earlier"
    return f"""## {title}

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the {control} by SHA-256.

| Input | {first} `{earlier}` | Push `{pushed}` | Tuned `{end}` | vs {first.lower()} | vs push |{extra}
|---|---:|---:|---:|---:|---:|{"---:|" if show_instructions else ""}
{chr(10).join(table)}"""


def control_sources(path, folder, previous="earlier measurements"):
    if path.parent == RESULTS / "exits":
        return "[main comparison](main.json) and [previous run](../overlap/control.json)"
    return f"[{previous}](../{folder}/control.json)"


def lookup_recovery(path):
    if path.parent == RESULTS / "latest":
        earlier, start, end, folder = "b7dc178", "e3d178b", "ca42d24", "fourbins"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "fourbins":
        earlier, start, end, folder = "be1de4a", "b7dc178", "8898153", "exits"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "exits":
        earlier, start, end, folder = "8437574", "be1de4a", "172bb33", "overlap"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "overlap":
        earlier, start, end, folder = "4f48d06", "98a1deb", "ed7110a", "hashes"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "hashes":
        earlier, start, end, folder = "c484305", "4f48d06", "37459f6", "batched"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "batched":
        earlier, start, end, folder = "513a923", "c484305", "227fc00", "early"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "early":
        earlier, start, end, folder = "19a13c8", "513a923", "d815bc9", "linear"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "linear":
        earlier, start, end, folder = "b4b19df", "19a13c8", "fd882e2", "quartets"
        title = "Lookup across three builds"
    elif path.parent == RESULTS / "quartets":
        earlier, start, end, folder = "088fad4", "b4b19df", "4e449ba", "groups"
        title = "Lookup across three builds"
    else:
        earlier, start, end, folder = "d2f060d", "088fad4", "2370c13", "pairs"
        title = "Lookup against the pre-regression worker"
    first = "main" if path.parent == RESULTS / "exits" else "earlier"
    return f"""## {title}

The [three-way check](lookup-verify.csv) compares the {first} worker (`{earlier}`), the push (`{start}`) and the grouped loop (`{end}`), in that order. The first two binary hashes match the {control_sources(path, folder, "previous comparison")}. Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
{lookup_table(path, "core", range(4), 18, (earlier, "previous", "ftftlc"))}"""


def retry_counts(path):
    return f"""## Isolating the lookup retry count

This [follow-up](lookup-verify.csv) used three workers on each core. The first is the pushed build. The second keeps the new histogram and restores the 48-retry loop. The third uses the new histogram and 58 retries. Each cell gives median user events per call in that order. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
{lookup_table(path, "core", range(4), 18, ("previous", "48", "ftftlc"))}"""


def lookup_density(path):
    if __package__:
        from .probe import OCCUPANCIES
    else:
        from probe import OCCUPANCIES
    return f"""## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
{lookup_table(path, "occupied", OCCUPANCIES, 8)}"""


def lookup_cores(path):
    return f"""## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
{lookup_table(path, "core", range(4), 10)}"""


def histogram_trials(path, latest=False):
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    bins = (256, 128, 64, 32, 16, 8, 4, 2, 1) if latest else (256, 64, 16, 4, 2, 1)
    schedules = ("previous", "ftftlc") if latest else ("previous", "two", "adaptive")
    columns = (
        ("Starting checkout", "Optimized")
        if latest
        else ("Previous four arrays", "Always two arrays", "Adaptive")
    )
    assert len(rows) == len(bins) * len(schedules) * 8
    table = []
    for n in bins:
        cycles = []
        for schedule in schedules:
            samples = [
                r
                for r in rows
                if int(r["active_bins"]) == n and r["schedule"] == schedule
            ]
            assert sorted(int(r["sample"]) for r in samples) == list(range(1, 9))
            cycles.append(median(float(r["cycles"]) for r in samples))
        table.append(f"| {n} | " + " | ".join(f"{c:,.0f}" for c in cycles) + " |")
    note = "Both schedules" if latest else "All three schedules"
    return f"""## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | {" | ".join(columns)} |
|---:|{"---:|" * len(columns)}
{chr(10).join(table)}

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. {note} count every byte."""


def short_histograms(path):
    if __package__:
        from .probe import HISTOGRAM_WORDS
    else:
        from probe import HISTOGRAM_WORDS
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    bins = (256, 8, 4, 2, 1) if path.parent in runs_since("quartets") else (256, 8, 2, 1)
    if path.parent in runs_since("batched"):
        bins = (256, 16, 8, 4, 2, 1)
    assert len(rows) == len(HISTOGRAM_WORDS) * len(bins) * 2 * 8
    table = []
    for words in HISTOGRAM_WORDS:
        cells = [str(words)]
        for n in bins:
            medians = []
            for label in ("previous", "ftftlc"):
                samples = [
                    r for r in rows if int(r["words"]) == words
                    and int(r["active_bins"]) == n and r["schedule"] == label
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, 9))
                assert all(float(r["cycles"]) > 0 for r in samples)
                medians.append(median(float(r["cycles"]) for r in samples))
            start, end = medians
            delta = round(100 * (end / start - 1), 1)
            cells.append(f"{start:,.0f} → {end:,.0f} ({delta or 0:+.1f}%)")
        table.append("| " + " | ".join(cells) + " |")
    return f"""## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | {" | ".join(f"{n} bins" if n > 1 else "1 bin" for n in bins)} |
|---:|{"---:|" * len(bins)}
{chr(10).join(table)}"""


def length_trials(path, recovery=False, both=False):
    if __package__:
        from .probe import LENGTHS, REGRESSIONS, SHORT, SWEEP
    else:
        from probe import LENGTHS, REGRESSIONS, SHORT, SWEEP

    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    sizes_by_name = SWEEP if path.parent in runs_since("tails") else LENGTHS
    if recovery:
        sizes_by_name = REGRESSIONS
    baseline = "original" if recovery else "previous"
    if both:
        sizes_by_name = {
            name: sorted((*REGRESSIONS[name], *SHORT[name])) for name in LENGTHS
        }
    assert len(rows) == 16 * sum(map(len, sizes_by_name.values()))
    lines = []
    for name, sizes in sizes_by_name.items():
        for n in sizes:
            pair = []
            if both:
                baseline = "7744d4a" if n in REGRESSIONS[name] else "6af77b5"
            for label in (baseline, "ftftlc"):
                samples = [
                    r for r in rows
                    if r["workload"] == name and int(r["blocks"]) == n
                    and r["compiler"] == label
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, 9))
                assert all(float(r["cycles"]) > 0 for r in samples)
                pair.append(median(float(r["cycles"]) for r in samples))
            old, new = pair
            change = round(100 * (new / old - 1), 1)
            delta = f"{change:+.1f}%" if change else "0.0%"
            revision = f" `{baseline}` |" if both else ""
            lines.append(
                f"| {NAMES[name]} | {n} |{revision} {old:.1f} | {new:.1f} | {delta} |"
            )
    if both:
        return f"""## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
{chr(10).join(lines)}"""
    if recovery:
        return f"""## Short inputs against the pre-regression build

The [additional trials](recovery.csv) cover every length that took more cycles in the [earlier comparison](../blocks/summary.md#effect-of-block-count). The C and C++ workers from `7744d4a` matched the SHA-256 hashes in the [earlier run](../blocks/control.json). Each cell gives median user cycles per call across eight alternating rounds on the same board. These trials ran separately from the length sweep above.

| Workload | Blocks | Pre-regression | Optimized | Change |
|---|---:|---:|---:|---:|
{chr(10).join(lines)}"""
    return f"""## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
{chr(10).join(lines)}"""


def other_workloads(directory, suite, paired):
    names = ("varints", "decimal", "heapsort")
    earlier = load(RESULTS / "blocks/final.json", NAMES, COMPILERS)
    assert earlier["sources"] == suite["sources"]
    extra = load(directory / "extra.json", names, ["ftftlc", "previous"])
    check_control(suite, extra, names)
    assert extra["compilers"] == paired["compilers"]
    assert extra["binaries"]["previous"]["native"] == paired["binaries"]["previous"]["native"]
    rows = []
    for name in names:
        old, new, start, end = (
            median(per_call(data["results"][name][label])) / 1000
            for data, label in (
                (earlier, "ftftlc"), (suite, "ftftlc"),
                (extra, "previous"), (extra, "ftftlc"),
            )
        )
        rows.append(
            f"| {NAMES[name]} | {old:.4f} → {new:.4f} | {100 * (new / old - 1):+.1f}% "
            f"| {start:.4f} → {end:.4f} | {100 * (end / start - 1):+.2f}% |"
        )
    return f"""## Other changes since the previous report

Three other workloads took over 3% more CPU time than in the [previous four-compiler run](../blocks/summary.md). The first comparison spans separate runs and intervening commits. The [additional paired run](extra.json) compares only the starting checkout and this optimization on the same board. All values are median CPU microseconds per call.

| Workload | Earlier → current suite | Change | Starting → optimized pair | Change |
|---|---:|---:|---:|---:|
{chr(10).join(rows)}"""


def varint_recovery(directory, suite, paired):
    old = load(RESULTS / "blocks/final.json", NAMES, COMPILERS)
    prior = load(RESULTS / "short/final.json", NAMES, COMPILERS)
    reference = load(directory / "reference.json", ["varints"], ["ftftlc", "previous"])
    check_control(suite, reference, ["varints"])
    assert old["sources"] == prior["sources"] == suite["sources"]
    assert paired["binaries"]["previous"] == prior["binaries"]["ftftlc"]
    assert reference["binaries"]["previous"]["native"] == old["binaries"]["ftftlc"]["native"]
    rows = []
    for key, title, scale in (
        ("cpu_ns", "CPU time (µs)", 1000),
        ("cycles", "User cycles", 1),
        ("instructions", "Retired instructions", 1),
    ):
        before, after = (
            median(per_call(reference["results"]["varints"][label], key)) / scale
            for label in ("previous", "ftftlc")
        )
        precision = 4 if key == "cpu_ns" else 1
        change = round(100 * (after / before - 1), 2)
        delta = f"{change:+.2f}%" if change else "0.00%"
        rows.append(
            f"| {title} | {before:,.{precision}f} | {after:,.{precision}f} | {delta} |"
        )
    return f"""## Varints against the pre-regression build

The [earlier report](../short/summary.md#other-changes-since-the-previous-report) showed a 25.6% increase in varint CPU time across independent runs. In this [additional paired run](reference.json), the Pi rebuilt `6af77b5` and reproduced its original native benchmark executable by SHA-256. The optimized worker matched the one in both runs above. Each entry is a median per call over ten samples.

| Metric | Pre-regression | Optimized | Change |
|---|---:|---:|---:|
{chr(10).join(rows)}"""


def boundary_trials(path):
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    heading = "Longer checks near 16 blocks"
    duration = 400
    if path.parent in runs_since("linear"):
        if __package__:
            from .probe import Q8_BOUNDARIES
        else:
            from probe import Q8_BOUNDARIES
        heading = "Q8 short inputs and wide loop remainders"
        duration = 180
        if path.parent == RESULTS / "batched":
            Q8_BOUNDARIES = (*range(1, 34), 256)
        elif path.parent not in runs_since("hashes"):
            Q8_BOUNDARIES = (*range(1, 9), *range(13, 18), *range(20, 34), 256)
        earlier, start, folder = {
            "linear": ("b4b19df", "19a13c8", "quartets"),
            "early": ("19a13c8", "513a923", "linear"),
            "batched": ("513a923", "c484305", "early"),
            "hashes": ("c484305", "4f48d06", "batched"),
            "overlap": ("4f48d06", "98a1deb", "hashes"),
            "latest": ("b7dc178", "e3d178b", "fourbins"),
            "fourbins": ("be1de4a", "b7dc178", "exits"),
            "exits": ("8437574", "be1de4a", "overlap"),
        }[path.parent.name]
        trials = (("q8", Q8_BOUNDARIES, earlier),)
        first = "main" if path.parent == RESULTS / "exits" else "earlier"
        note = (
            f"The {first} worker came from `{earlier}` and the starting worker from `{start}`. "
            f"Their SHA-256 hashes match the {control_sources(path, folder, 'previous comparison')}."
        )
    elif path.parent == RESULTS / "quartets":
        Q8_BOUNDARIES = (*range(1, 9), 14, 16, 17, *range(20, 34), 256)
        heading = "Q8 triples and other block counts"
        duration = 180
        trials = (("q8", Q8_BOUNDARIES, "088fad4"),)
        note = (
            "The earlier worker came from `088fad4` and the starting worker from `b4b19df`. "
            "Their SHA-256 hashes match the [previous comparison](../groups/control.json)."
        )
    elif path.parent == RESULTS / "groups":
        Q8_BOUNDARIES = (1, 2, 6, 16, 17, *range(20, 34), 256)
        heading = "Q8 recovery at 20 to 30 blocks"
        duration = 180
        trials = (("q8", Q8_BOUNDARIES, "d2f060d"),)
        note = (
            "The earlier worker came from `d2f060d` and the starting worker from `088fad4`. "
            "Their SHA-256 hashes match the [previous comparison](../pairs/control.json)."
        )
    elif path.parent == RESULTS / "pairs":
        heading = "Short Q8 inputs and selected longer lengths"
        duration = 180
        trials = (("q8", (*range(1, 9), 10, 14, 15, 16, 17, 20, 26, 29, 30, 33), "2d20763"),)
        note = (
            "The earlier worker came from `2d20763` and the starting worker from `d2f060d`. "
            "Their SHA-256 hashes match the [previous comparison](../halves/control.json)."
        )
    elif path.parent == RESULTS / "halves":
        heading = "Q8 at 20 to 30 blocks and nearby lengths"
        duration = 180
        trials = (("q8", (16, 17, *range(20, 32), 33, 255), "cab48ef"),)
        note = (
            "The earlier worker came from `cab48ef` and the starting worker from `2d20763`. "
            "Their SHA-256 hashes match the [previous comparison](../tails/control.json)."
        )
    elif path.parent == RESULTS / "tails":
        trials = (("q8", (16, 17, 31, 33, 255), "40f2eb8"),)
        note = (
            "The earlier worker came from `40f2eb8` and the starting worker from `cab48ef`. "
            "Their SHA-256 hashes match the [previous comparison](../alignment/control.json)."
        )
    else:
        trials = (("sad", (16,), "6af77b5"), ("q8", (16, 17, 33), "7744d4a"))
        note = "The earlier worker came from `6af77b5` for SAD and `7744d4a` for Q8, as in the historical comparisons above."
    assert len(rows) == sum(len(sizes) for _, sizes, _ in trials) * 3 * 15
    table = []
    for name, sizes, revision in trials:
        for n in sizes:
            values = []
            for label in (revision, "previous", "ftftlc"):
                samples = [
                    r for r in rows
                    if r["workload"] == name and int(r["blocks"]) == n
                    and r["compiler"] == label
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, 16))
                assert all(float(r["cycles"]) > 0 for r in samples)
                values.append(median(float(r["cycles"]) for r in samples))
            old, start, new = values
            table.append(
                f"| {NAMES[name]} | {n} | {old:.2f} | {start:.2f} | {new:.2f} "
                f"| {100 * (new / old - 1):+.2f}% | {100 * (new / start - 1):+.2f}% |"
            )
    first = "Main" if path.parent == RESULTS / "exits" else "Earlier"
    return f"""## {heading}

The [follow-up](boundaries.csv) ran the {first.lower()}, starting and optimized workers together in rotating order for 15 rounds of about {duration} ms per worker. {note} These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | {first} | Starting | Optimized | vs {first.lower()} | vs starting |
|---|---:|---:|---:|---:|---:|---:|
{chr(10).join(table)}"""


def core_trials(path, name="q8"):
    with path.open() as stream:
        rows = list(csv.DictReader(stream))
    if path.parent in runs_since("batched"):
        if __package__:
            from .probe import DENSE_LOOKUP, HISTOGRAM_REPEAT, PINNED, Q8_REPEAT, SAD_PINNED
        else:
            from probe import DENSE_LOOKUP, HISTOGRAM_REPEAT, PINNED, Q8_REPEAT, SAD_PINNED
        revision = "b7dc178"
        if path.parent in (RESULTS / "exits", RESULTS / "fourbins"):
            revision = "8437574" if path.parent == RESULTS / "exits" else "be1de4a"
            Q8_REPEAT = (1, 8, 9, 10, 14, 18, 23, 27, 28, 29, 255)
            HISTOGRAM_REPEAT = ((31, 16), (32, 16), (96, 1), (96, 4), (191, 4), (511, 4), (None, 4))
        if path.parent == RESULTS / "overlap":
            revision = "4f48d06"
            Q8_REPEAT = (21, 22, 25, 26, 28, 255)
        if path.parent not in runs_since("overlap"):
            PINNED = (2, 3, 4, 6, 7, 10, *range(16, 32))
        if path.parent == RESULTS / "hashes":
            revision = "c484305"
            SAD_PINNED = (1, 2, 3, 4, 8, 17, 24, 26, 27, 28, 29, 32)
            Q8_REPEAT = (22, 25, 26)
        elif path.parent == RESULTS / "batched":
            revision = "513a923"
            SAD_PINNED = (1, 2, 3, 4, 17, 24, 32)
            Q8_REPEAT = (19, 20, 23, 24)
        lengths = SAD_PINNED if name == "sad" else PINNED
        if name == "histogram":
            lengths = [f"{words or 'full'}/{bins}" for words, bins in HISTOGRAM_REPEAT]
        elif name == "lookup":
            lengths = DENSE_LOOKUP
        if path.name == "repeat.csv":
            lengths = Q8_REPEAT
    elif path.parent == RESULTS / "early":
        revision = "19a13c8"
        lengths = (2, 3, 4, 17, 24, 32) if name == "sad" else (3, 4, 6, 7, 15, *range(20, 28))
        if path.name == "repeat.csv":
            lengths = (4, 7, 20)
    elif path.parent == RESULTS / "linear":
        lengths = (2, 3, 4, 17, 32) if name == "sad" else (4, 7, 15, *range(20, 28), 29, 30)
        revision = "b4b19df"
        if path.name == "repeat.csv":
            lengths = (21, 27)
    elif path.parent == RESULTS / "quartets":
        lengths, revision = ((32,) if name == "sad" else (1, 2, 3, 4, 6, 7)), "088fad4"
    elif path.parent == RESULTS / "groups":
        lengths, revision = (2, 6, 20, 22, 24, 25, 29, 30), "d2f060d"
    elif path.parent == RESULTS / "pairs":
        lengths, revision = (1, 2, 3, 4, 6), "2d20763"
    elif path.parent == RESULTS / "halves":
        lengths, revision = (20, 23, 26, 29, 30), "cab48ef"
    else:
        lengths, revision = (16, 17, 33), "40f2eb8"
    size = {"histogram": "words_bins", "lookup": "occupied"}.get(name, "blocks")
    assert len(rows) == 4 * len(lengths) * 3 * 9
    table = []
    for n in lengths:
        for core in range(4):
            times = []
            for label in (revision, "previous", "ftftlc"):
                samples = [
                    r for r in rows
                    if r["workload"] == name and r[size] == str(n)
                    and int(r["core"]) == core and r["compiler"] == label
                ]
                assert sorted(int(r["sample"]) for r in samples) == list(range(1, 10))
                assert all(float(r["cycles"]) > 0 for r in samples)
                times.append(median(float(r["cycles"]) for r in samples))
            old, start, new = times
            changes = [round(100 * (new / t - 1), 2) for t in (old, start)]
            table.append(
                f"| {n} | {core} | {old:.2f} | {start:.2f} | {new:.2f} "
                f"| {changes[0] or 0:+.2f}% | {changes[1] or 0:+.2f}% |"
            )
    heading = "Q8 repeat at 21 and 27 blocks" if path.name == "repeat.csv" else f"{name.upper()} on individual cores"
    if path.name == "repeat.csv" and path.parent in runs_since("exits"):
        heading = "Q8 repeat at selected lengths"
    elif path.name == "repeat.csv" and path.parent == RESULTS / "overlap":
        heading = "Q8 repeat at 21, 22, 25, 26, 28 and 255 blocks"
    elif path.name == "repeat.csv" and path.parent == RESULTS / "hashes":
        heading = "Q8 repeat at 22, 25 and 26 blocks"
    elif path.name == "repeat.csv" and path.parent == RESULTS / "batched":
        heading = "Q8 repeat at 19, 20, 23 and 24 blocks"
    elif path.name == "repeat.csv" and path.parent == RESULTS / "early":
        heading = "Q8 repeat at 4, 7 and 20 blocks"
    first = "Main" if path.parent == RESULTS / "exits" else "Earlier"
    column = "Blocks"
    if name == "histogram":
        column = "Words / bins"
        heading = "Histogram on individual cores"
    elif name == "lookup":
        column = "Occupied slots"
        heading = "Dense lookup on individual cores"
    return f"""## {heading}

In this [additional check]({path.name}), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| {column} | Core | {first} | Starting | Optimized | vs {first.lower()} | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
{chr(10).join(table)}"""


def render(directory):
    follow_up = directory != RESULTS
    suite = load(directory / "final.json", NAMES, COMPILERS)
    names = RUNS[directory]
    paired = load(directory / "control.json", names, ["ftftlc", "previous"])
    check_control(suite, paired, names)
    comparison = (
        tuned_comparison(paired, names, directory)
        if follow_up
        else heap_comparison(suite, paired)
    )
    if directory in runs_since("blocks"):
        assert set(paired["binaries"]["previous"]) == {"native", "c", "cpp"}
        start, end = {
            "blocks": ("7744d4a", "6af77b5"),
            "short": ("3d0c618", "c29a8c4"),
            "alignment": ("40f2eb8", "94ffd87"),
            "tails": ("cab48ef", "2039588"),
            "halves": ("2d20763", "5945a47"),
            "pairs": ("d2f060d", "7b83fe5"),
            "groups": ("088fad4", "2370c13"),
            "quartets": ("b4b19df", "4e449ba"),
            "linear": ("19a13c8", "fd882e2"),
            "early": ("513a923", "d815bc9"),
            "batched": ("c484305", "227fc00"),
            "hashes": ("4f48d06", "37459f6"),
            "overlap": ("98a1deb", "ed7110a"),
            "latest": ("e3d178b", "ca42d24"),
            "fourbins": ("b7dc178", "8898153"),
            "exits": ("be1de4a", "172bb33"),
        }[directory.name]
        comparison += f"""

The starting compiler was built from `{start}` on main. The optimized compiler was built from `{end}`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options."""
        if directory == RESULTS / "latest":
            comparison += """

After the timed run, main advanced to `aa68142`. The merge at `055ec21` included the CPU profile and Windows changes. The Pi rebuilt the native and standalone compilers and reran the 15-workload smoke test. Both compilers and the macOS cross-build reproduced the three timed FTFTLC executables byte for byte."""
        if directory == RESULTS / "fourbins":
            initial = load(directory / "initial.json", NAMES, COMPILERS)
            before = load(directory / "initial-control.json", names, ["ftftlc", "previous"])
            check_control(initial, before, names)
            assert before["binaries"]["previous"] == paired["binaries"]["previous"]
            for key in ("cpu", "os", "flags", "sources", "workers"):
                assert initial[key] == suite[key], key
            for label in ("gcc", "clang", "ftlc"):
                assert initial["binaries"][label] == suite["binaries"][label]
            for lang in ("native", "c", "cpp"):
                same = initial["binaries"]["ftftlc"][lang] == suite["binaries"]["ftftlc"][lang]
                assert same == (lang != "cpp")
            boundary_trials(directory / "initial-q8.csv")
            regression_checks(directory / "initial-regressions.csv")
            comparison += f"""

The [first run](initial.json) at `c237f01` included [board readings](initial-thermal.csv), a [control](initial-control.json) and [three-way checks](initial-regressions.csv). Its [Q8 results](initial-q8.csv) showed extra cycles at one through seven blocks. After revising the Q8 exit, the Pi reran all 15 workloads and the counter trials at `{end}`. The native and C workers were byte-identical across the two runs. The tables use the final run."""
        if directory.name in ("linear", "early", "batched"):
            initial = load(directory / "initial.json", NAMES, COMPILERS)
            boundary_trials(directory / "initial-q8.csv")
            for key in ("cpu", "os", "flags", "sources", "workers"):
                assert initial[key] == suite[key], key
            for label in ("gcc", "clang", "ftlc"):
                assert initial["binaries"][label] == suite["binaries"][label]
            before, after = initial["binaries"]["ftftlc"], suite["binaries"]["ftftlc"]
            assert before["native"] == after["native"]
            assert before["cpp"] != after["cpp"]
            assert (before["c"] != after["c"]) == (directory == RESULTS / "batched")
            if directory == RESULTS / "batched":
                regression_checks(directory / "initial-regressions.csv")
                comparison += f"""

The [first run](initial.json) at `7b76796` exposed slowdowns at [two and three Q8 blocks](initial-q8.csv) and [24 SAD blocks](initial-regressions.csv). After changing the Q8 exit and SAD branches and merging the Apple changes through `53be383`, the Pi reran all 15 workloads, the paired comparison and all supplementary trials at `{end}`. The two builds produced identical native workers. The tables use only the final measurements."""
            elif directory == RESULTS / "early":
                comparison += f"""

The [first four-way run](initial.json) at `e54f537` improved Q8 at 20 blocks but left [four and seven blocks](initial-q8.csv) close to the starting times. The Pi reran all 15 workloads, the paired comparison and every Q8 probe at `{end}` after merging the Apple changes through `4fa42b2`. Both versions produced identical native and C workers. The supplementary tables retain the original trials for those two workers. The sustained tables use only the final run."""
            else:
                comparison += """

The [first four-way run](initial.json) at `be82f5f` preceded a Q8 scheduling change prompted by [extra cycles at 21–23 blocks](initial-q8.csv). The Pi reran all 15 workloads, the paired comparison and every Q8 probe at `fd882e2` after merging the Apple changes through `cb065b1`. The two builds produced byte-identical native and C workers. The supplementary tables retain their original trials and add checks at 18, 24 and 29 SAD blocks. The sustained tables use only the final run."""
        if directory == RESULTS / "quartets":
            comparison += """

The last change affected only the C worker. The Pi reran the full 15-workload suite and the paired comparison at `4e449ba`. For the supplementary trials below, it reran every SAD case and kept the measurements of the native and C++ workers from `68731b0` after confirming identical executable hashes."""
        comparison += "\n\n" + counter_trials(directory / "probes.csv", names)
        if directory in runs_since("tails"):
            comparison += "\n\n" + counter_trials(
                directory / "extended.csv", ["lookup", "histogram", "sad", "q8"], extended=True
            )
        if directory in runs_since("halves"):
            comparison += "\n\n" + lookup_cores(directory / "lookup-cores.csv")
        if directory == RESULTS / "pairs":
            comparison += "\n\n" + retry_counts(directory / "lookup-verify.csv")
        if directory in runs_since("quartets"):
            comparison += "\n\n" + regression_checks(directory / "regressions.csv")
            comparison += "\n\n" + core_trials(directory / "sad-cores.csv", "sad")
        if directory in runs_since("groups"):
            comparison += "\n\n" + lookup_recovery(directory / "lookup-verify.csv")
        if directory in runs_since("pairs"):
            comparison += "\n\n" + lookup_density(directory / "lookup-density.csv")
        if directory == RESULTS / "latest":
            comparison += "\n\n" + core_trials(directory / "dense-cores.csv", "lookup")
        comparison += "\n\n" + histogram_trials(directory / "histogram.csv", latest=True)
        if directory in runs_since("pairs"):
            comparison += "\n\n" + short_histograms(directory / "histogram-lengths.csv")
        if directory in runs_since("exits"):
            comparison += "\n\n" + core_trials(directory / "histogram-repeat.csv", "histogram")
        comparison += "\n\n" + length_trials(directory / "lengths.csv")
    if directory in runs_since("tails"):
        runs = tuple(RUNS)
        archive = runs[runs.index(directory) - 1].name
        earlier = load(RESULTS / archive / "final.json", NAMES, COMPILERS)
        assert earlier["binaries"]["ftftlc"] == paired["binaries"]["previous"]
        assert earlier["sources"] == suite["sources"]
        if directory == RESULTS / "exits":
            main = load(directory / "main.json", names, ["ftftlc", "previous"])
            check_control(suite, main, names)
            initial = load(directory / "initial.json", NAMES, COMPILERS)
            original = load(directory / "initial-control.json", names, ["ftftlc", "previous"])
            check_control(initial, original, names)
            assert original["binaries"]["previous"] == paired["binaries"]["previous"]
            assert initial["sources"] == suite["sources"]
            for label in ("gcc", "clang"):
                assert earlier["binaries"][label] == initial["binaries"][label] == suite["binaries"][label]
            assert earlier["binaries"]["ftlc"] == initial["binaries"]["ftlc"]
            assert initial["binaries"]["ftlc"] != suite["binaries"]["ftlc"]
            merged = load(directory / "merged-first.json", NAMES, COMPILERS)
            for key in ("cpu", "os", "flags", "sources", "workers"):
                assert merged[key] == suite[key], key
            for label in ("gcc", "clang", "ftlc"):
                assert merged["binaries"][label] == suite["binaries"][label]
            for label, control in (("control", paired), ("main", main)):
                before = load(directory / f"merged-first-{label}.json", names, ["ftftlc", "previous"])
                check_control(merged, before, names)
                assert before["binaries"]["previous"] == control["binaries"]["previous"]
            boundary_trials(directory / "merged-first-q8.csv")
            regression_checks(directory / "merged-first-regressions.csv")
            comparison += f"""

## Isolating the Pi changes on FTLC 0.6.2

The Pi first ran [all 15 workloads](initial.json) with [board monitoring](initial-thermal.csv) and a [paired control](initial-control.json) at `f986393` on FTLC 0.5.9. Main then integrated FTLC 0.6.2. The merge at `871a70b` changed all three FTFTLC executables. Its [four-compiler run](merged-first.json), [board readings](merged-first-thermal.csv), [comparison with the push](merged-first-control.json) and [comparison with main](merged-first-main.json) are separate from the final measurements.

The first [Q8](merged-first-q8.csv) and [SAD](merged-first-regressions.csv) checks after the merge exposed extra instructions on each trip through the caller. The Pi reran the suite after the loop changes at `172bb33`, which also includes main through `b568102`. The table at the top uses this last run.

The [comparison below](main.json) uses FTLC 0.6.2 on both sides. It compares main at `8437574` with `172bb33`. The previous push at `be1de4a` used FTLC 0.5.9. All three native builds matched their cross-built executables byte for byte.
{changes_table(main, names)}

The 71 lengths above compare against the push. The three-way checks give cycles for main without the Pi changes, the previous push and the tuned build, in that order."""
        else:
            for label in ("gcc", "clang", "ftlc"):
                assert earlier["binaries"][label] == suite["binaries"][label]
            comparison += f"""

The 71 lengths above compare against the pushed build. The [previous four-way run](../{archive}/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed."""
        comparison += "\n\n" + boundary_trials(directory / "boundaries.csv")
        comparison += "\n\n" + core_trials(directory / "cores.csv")
        if directory in runs_since("linear"):
            comparison += "\n\n" + core_trials(directory / "repeat.csv")
        comparison += "\n\n" + length_trials(directory / "recovery.csv", both=True)
    if directory == RESULTS / "alignment":
        comparison += "\n\n" + length_trials(directory / "recovery.csv", both=True)
        comparison += "\n\n" + varint_recovery(directory, suite, paired)
    if directory in (RESULTS / "short", RESULTS / "alignment", RESULTS / "halves", RESULTS / "groups",
                     RESULTS / "batched", RESULTS / "hashes", RESULTS / "overlap"):
        merged = json.loads((directory / "merged.json").read_text())
        assert merged["smoke"]
        for key in ("cpu", "os", "flags", "sources", "workers", "binaries"):
            assert merged[key] == suite[key], key
        for name in NAMES:
            for label in COMPILERS:
                result = merged["results"][name][label]
                assert 0 <= result["max_error"] <= (1e-6 if name == "fluid" else 0)
    if directory == RESULTS / "overlap":
        comparison += """

After the sustained measurements, a [native smoke test](merged.json) checked all 15 workloads at `dfedf27` with the Apple lookup and overlap changes through `484f168`. The native compiler and macOS cross-build reproduced every timed worker byte for byte. The comparisons exclude smoke timings."""
    if directory == RESULTS / "hashes":
        comparison += """

After the sustained measurements, the [native smoke test](merged.json) checked all 15 workloads at `55660fa` with the Apple and Windows updates through `23298a1`. Both the native compiler and the macOS cross-build reproduced every timed worker byte for byte. The comparisons exclude smoke timings."""
    if directory == RESULTS / "batched":
        comparison += """

After the sustained measurements, a [native smoke test](merged.json) checked all 15 workloads at `f0eaa03`, including the Windows changes through `79b7e52`. The native and cross-built compilers reproduced all three timed executables byte for byte. The tables exclude smoke timings."""
    if directory == RESULTS / "groups":
        comparison += """

After the sustained run, main advanced to `8d5436d`, including these Pi changes, additional Apple and Windows updates and the version change to `0.5.9-ftftlc.4`. A fresh [native smoke test](merged.json) checked all 15 workloads. The rebuilt compiler generated the same three timed executables byte for byte. The sustained tables exclude smoke timings."""
    if directory == RESULTS / "halves":
        comparison += """

After the sustained run, the [native smoke test](merged.json) checked the Windows and Apple updates through `6aa5f7f` on main. The rebuilt compiler at `08e52f4` produced all three timed executables byte for byte. The tables exclude smoke timings."""
    if directory == RESULTS / "alignment":
        comparison += "\n\n" + boundary_trials(directory / "boundaries.csv")
        comparison += """

After the sustained run, the [native smoke test](merged.json) verified the merge with `9d4fda0` on main. The rebuilt compiler generated the same three benchmark executables byte for byte. Smoke timings are excluded from the comparisons."""
    if directory == RESULTS / "short":
        comparison += """

During final verification, main advanced to `f8c27a5` with changes to the shared ARM64 backend for Apple Silicon. A [fresh native smoke test](merged.json) of the merged sources verified all 15 workloads. All three FTFTLC executables matched the timed binaries byte for byte. The smoke timings are excluded from the comparisons."""
        comparison += "\n\n" + length_trials(directory / "recovery.csv", recovery=True)
        comparison += "\n\n" + other_workloads(directory, suite, paired)
    if directory == RESULTS / "recovery":
        regression = load(RESULTS / "blend/final.json", NAMES, COMPILERS)
        earlier = load(RESULTS / "lookup/final.json", NAMES, COMPILERS)
        recovery = load(directory / "recovery.json", ["lookup"], ["ftftlc", "previous"])
        check_control(suite, recovery, ["lookup"])
        assert suite["sources"] == regression["sources"] == earlier["sources"]
        assert (
            recovery["binaries"]["previous"]["native"]
            == earlier["binaries"]["ftftlc"]["native"]
        )
        for worker in paired["binaries"]["previous"]:
            assert (
                paired["binaries"]["previous"][worker]
                == regression["binaries"]["ftftlc"][worker]
            )
        values = recovery["results"]["lookup"]
        old, new = (median(per_call(values[k])) / 1000 for k in ("previous", "ftftlc"))
        historical, start, current = (
            median(per_call(run["results"]["lookup"]["ftftlc"])) / 1000
            for run in (earlier, regression, suite)
        )
        comparison += f"""

## Lookup against the earlier worker

The [additional paired run](recovery.json) compared this build directly with the worker from [before the regression](../lookup/summary.md). The earlier binary matched by SHA-256. Median CPU time went from {old:.4f} to {new:.4f} µs per call ({100 * (new / old - 1):+.1f}%). The starting checkout in the table above matches the [subsequent build](../blend/summary.md#lookup-regression). The two comparisons ran separately.

Across the three independent four-compiler runs, lookup took {historical:.4f}, {start:.4f} and {current:.4f} µs, respectively. The latest median was {100 * (current / historical - 1):+.1f}% relative to the first and {100 * (current / start - 1):+.1f}% relative to the second. These runs differ in system load and timing. Use the paired results above for the direct comparisons."""
        comparison += "\n\n" + counter_trials(directory / "probes.csv", names)
        comparison += "\n\n" + histogram_trials(
            directory / "histogram.csv", latest=True
        )
    if directory == RESULTS / "lookup":
        trial = load(directory / "two-bank-control.json", names, ["ftftlc", "previous"])
        for key in ("cpu", "os", "flags", "sources", "workers"):
            assert trial[key] == paired[key]
        for key in ("compilers", "binaries"):
            assert trial[key]["previous"] == paired[key]["previous"]
        comparison += "\n\n" + histogram_trials(directory / "histogram.csv")
    if "composite" in names:
        comparison += "\n\n" + counter_trials(directory / "probes.csv", names)
        lookup = load(directory / "lookup.json", ["lookup"], ["ftftlc", "previous"])
        check_control(suite, lookup, ["lookup"])
        for key in ("compilers", "binaries"):
            assert lookup[key] == paired[key]
        old, new = (
            median(per_call(lookup["results"]["lookup"][label])) / 1000
            for label in ("previous", "ftftlc")
        )
        comparison += f"""

## Lookup regression

The [additional paired run](lookup.json) measured {old:.4f} µs per call before tuning and {new:.4f} µs after ({100 * (new / old - 1):+.1f}%). The lookup instructions were byte-identical but moved within the native executable. This comparison cannot isolate the effect of code placement."""
        prior = json.loads((RESULTS / "lookup/final.json").read_text())
        assert prior["sources"] == suite["sources"]
        assert (
            prior["binaries"]["ftftlc"]["native"]
            == paired["binaries"]["previous"]["native"]
        )
    root = "../../../.." if follow_up else "../../.."
    nice = 19 if follow_up else 12
    csv_file = StringIO()
    out = csv.writer(csv_file, lineterminator="\n")
    out.writerow(
        [
            "workload",
            "compiler",
            "median_cpu_us",
            "iqr_cpu_us",
            "median_user_cycles",
            "median_user_instructions",
        ]
    )
    times = medians(suite, out)
    rows, ratios = [], []
    separated = 0
    for name, values in times.items():
        items = suite["results"][name]
        fastest_sample = min(min(per_call(items[k])) for k in ("ftlc", "clang", "gcc"))
        separated += max(per_call(items["ftftlc"])) < fastest_sample
        best = min(("ftlc", "clang", "gcc"), key=values.get)
        ratio = values[best] / values["ftftlc"]
        ratios.append(ratio)
        cells = [f"{values[k]:.4f}" for k in COMPILERS]
        cells.append(f"{COMPILERS[best]} ({ratio:.2f}×)")
        rows.append("| " + NAMES[name] + " | " + " | ".join(cells) + " |")
    speeds = []
    for label in ("ftlc", "clang", "gcc"):
        speed = geometric_mean(v[label] / v["ftftlc"] for v in times.values())
        speeds.append(f"{speed:.2f}× against {COMPILERS[label]}")
    with (directory / "thermal.csv").open() as stream:
        readings = list(csv.DictReader(stream))
    temp = [int(r["temp_mC"]) / 1000 for r in readings]
    clock = [int(r["arm_hz"]) / 1e9 for r in readings]
    flags = sum(int(r["throttle"], 16) != 0 for r in readings)
    versions = "\n".join(
        f"* {title} reported `{suite['compilers'][key]['version']}`."
        for key, title in COMPILERS.items()
    )
    md = f"""# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **{sum(r > 1 for r in ratios)} of 15** workloads.
The geometric mean speedup was **{geometric_mean(ratios):.2f}×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were {", ".join(speeds)}.
On {separated} of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
{chr(10).join(rows)}

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

{comparison}

## Measurement conditions

* {suite['cpu']}, four Cortex-A76 cores, 16 KiB pages, Debian 12, `{suite['os']}`.
* All compilers received `{" ".join(suite["flags"])}`. Each compiler chose its own code generation and runtime.
{versions}
* [Standard suite]({root}/benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +{nice} without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from {readings[0]['utc']} to {readings[-1]['utc']}. The ondemand governor was unchanged. The clock read {min(clock):.6f}–{max(clock):.6f} GHz and the temperature ranged from {min(temp):.1f} to {max(temp):.1f} °C. Of {len(readings)} readings, {flags} had nonzero throttle flags.
"""
    return {"summary.md": md, "medians.csv": csv_file.getvalue()}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if not __debug__:
        parser.error("Enable assertions to verify measurements")
    for directory in RUNS:
        for filename, text in render(directory).items():
            path = directory / filename
            if args.write:
                path.write_text(text)
            elif path.read_text() != text:
                raise SystemExit(f"Out of date: {path}")
