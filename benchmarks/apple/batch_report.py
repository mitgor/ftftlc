"""Recompute the Apple performance-core studies from all batches, including migrations."""

import argparse
import gzip
import json
import re
import sys
from statistics import median

from batches import DEST, FIELDS, NAMES, combine, run
from publish import HEADER, HERE, LABELS, RULE, check_inputs, summarize, tables
from q8_control import SCHEDULES, add_studies, by_length
from q8_lengths import CLEANUP, COMPILERS, GENERATIONS, LENGTHS, PAIRS, SHORT_STREAMS, prefixes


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


def length_rows(folder, data, *, cleanup=False):
    lengths = CLEANUP if cleanup else LENGTHS
    path = "cleanup.json" if cleanup else "lengths.json"
    extra = json.loads((folder / path).read_text())
    assert extra["binaries"] == {k: data["binaries"][k]["cpp"] for k in COMPILERS}
    inputs = {
        f"q8_{n}": [run.sha(raw), run.sha(ref)]
        for n, raw, ref in prefixes(data)
        if n in lengths
    }
    assert inputs == extra["inputs"]
    assert set(extra["results"]) == set(extra["batches"]) == set(inputs)
    lines = [
        "",
        "## Q8 cleanup groups" if cleanup else "## Q8 by block count",
        "",
        "Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call."
        if cleanup else "Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.",
        "",
        "| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for n in lengths:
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


def rotation_rows(folder, data, lengths, *, pilot=False):
    directory = "preload" if pilot else "pairs"
    folder = folder / directory
    extra = json.loads((folder / "run.json").read_text())
    binaries = {k: data["binaries"][k]["cpp"] for k in COMPILERS}
    if pilot:
        # Only the FTFTLC C++ worker changed between the two layouts.
        binaries["ftftlc"] = "6d7cb4efe28089061ecec104417cae20c484e4d654c50262cfec71a58f585b07"
    assert extra["binaries"] == binaries
    assert extra["inputs"] == {
        f"q8_{n}": [run.sha(raw), run.sha(ref)]
        for n, raw, ref in prefixes(data)
        if n in lengths
    }
    rounds = range(len(COMPILERS))
    keys = {f"q8_{n}_{i}" for i in rounds for n in lengths}
    assert keys == set(extra["results"]) == set(extra["batches"])
    note = ""
    if pilot:
        note = (
            "The [earlier build](https://github.com/mitgor/ftftlc/commit/2036a655288d6eb19f28561a6e2fcae8e29004c7) "
            "loaded four A blocks before joining the shared code. Only this table uses that build as FTFTLC. "
        )

    lines = [
        "",
        "## Rejected four-block preload" if pilot else "## Rotating worker order",
        "",
        f"{note}Four [additional rounds]({directory}/run.json) rotate submission order. "
        "Each round has ten synchronized samples per worker. The combined "
        "rows use all 40 sample averages for each length and compiler.",
        "",
        "| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |",
        "|---:|---|---|---:|---:|---:|---:|",
    ]

    def append_medians(label, samples):
        for metric, unit in (("cpu_ns", "CPU ns"), ("cycles", "Cycles")):
            cells = [
                median(r[metric] / r["repeats"] for r in samples[k]) for k in COMPILERS
            ]
            lines.append(f"| {label} | {unit} | " + " | ".join(f"{v:.4f}" for v in cells) + " |")

    for n in lengths:
        combined = {k: [] for k in COMPILERS}
        for i in rounds:
            key = f"q8_{n}_{i}"
            result = extra["results"][key]
            assert tuple(result) == COMPILERS[i:] + COMPILERS[:i]
            verify_task(folder, extra, key, COMPILERS)
            samples = {k: result[k]["samples"] for k in COMPILERS}
            for k in COMPILERS:
                combined[k].extend(samples[k])
            append_medians(f"[{n}]({directory}/{key}.json.gz) | {COMPILERS[i]}", samples)
        append_medians(f"{n} | All orders", combined)
    return lines


def generation_rows(folder, data, archived, baseline):
    lengths = (*SHORT_STREAMS, 256) if baseline in ("q8-short-loads", "q8-fifteen") else GENERATIONS
    folder = folder / "generations"
    extra = json.loads((folder / "run.json").read_text())
    labels = ("ftftlc", "previous", "before", "clang", "gcc")
    if archived:
        old = json.loads((HERE / baseline / "run.json").read_text())
        assert extra["binaries"]["before"] == old["binaries"]["previous"]["cpp"]
    for k in COMPILERS:
        assert extra["binaries"][k] == data["binaries"][k]["cpp"]
    inputs = {
        f"q8_{n}": [run.sha(raw), run.sha(ref)]
        for n, raw, ref in prefixes(data)
        if n in lengths
    }
    assert inputs == extra["inputs"]
    assert set(extra["results"]) == set(extra["batches"]) == set(inputs)
    change, description = {
        "q8-fifteen": ("standalone 15", "the standalone 15-block change"),
        "q8-eight": ("fixed offsets", "the fixed-offset change"),
        "q8-31": ("streamed remainder", "the streamed remainder"),
        "q8-throughput": ("midpoint preload", "the midpoint preload"),
        "q8-short-loads": ("eight-block loads", "the eight-block load change"),
        "q8-pairs": ("short streams", "the short streams"),
    }[baseline]
    lines = [
        "",
        "## Three FTFTLC generations",
        "",
        "A [separate run](generations/run.json) includes the worker from before "
        f"{description}. Each row uses ten synchronized samples per worker.",
        "",
        f"| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before {change} | Clang | GCC |",
        "|---:|---|---:|---:|---:|---:|---:|",
    ]
    for n in lengths:
        name = f"q8_{n}"
        verify_task(folder, extra, name, labels)
        stats = [summarize(extra, name, k) for k in labels]
        for metric, title, scale in (("cpu_us", "CPU ns", 1000), ("cycles", "Cycles", 1)):
            cells = " | ".join(f"{r[metric] * scale:.3f}" for r in stats)
            lines.append(f"| [{n}](generations/{name}.json.gz) | {title} | {cells} |")
    return lines


def gzip_repeat(folder, rebuild):
    # The integrated compiler changed three address calculations in
    # native/ftftlc's gzip wrapper. Keep this repeat outside the suite.
    repeat = json.loads((folder / "recheck/repeat.json").read_text())
    for key in ("binaries", "compilers"):
        assert repeat[key] == rebuild[key]
    assert tuple(repeat["fields"]) == FIELDS
    verify_task(folder / "recheck", repeat, "gzip")
    lines = [
        "",
        "## Gzip after integration",
        "",
        "The [rebuilt workers](recheck/rebuild.json) ran a separate [five-way repeat](recheck/repeat.json) under the same P-core rule. The [raw batches](recheck/gzip.json.gz) include migrations.",
        "",
        HEADER.replace("Workload", "Gzip"),
        RULE,
    ]
    rows = [summarize(repeat, "gzip", k) for k in LABELS]
    for metric, title in (
        ("cpu_us", "CPU µs"),
        ("cycles", "Cycles"),
        ("instructions", "Instructions"),
    ):
        lines.append(
            f"| {title} | " + " | ".join(f"{r[metric]:,.2f}" for r in rows) + " |"
        )
    return lines


def check_ahead(body):
    # The single-block branch must precede alignment and land on the
    # two paired loads, with no reads from the next block.
    code = [line.split() for line in body]
    assert code[3][1:] == ["cmp", "w1,", "#0x1"] and code[4][1] == "b.eq"
    assert code[5][1] == "and"
    target = int(code[4][2], 16)
    first = next(i for i, row in enumerate(code) if int(row[0], 16) == target)
    ops = [row[1] for row in code]
    assert ops[first : first + 9] == [
        "add",
        "ldp",
        "ldp",
        "movi.2d",
        "sdot.4s",
        "sdot.4s",
        "addv.4s",
        "str",
        "b",
    ]
    loop = code[ops.index("ld1.16b") : ops.index("b.ne")]
    loads = [row[-2] for row in loop if row[1] == "ld1.16b"]
    # One group from A, then fifteen A/B pairs and one final B.
    a, b = loads[0], loads[-1]
    assert a != b and loads == [a] + [a, b] * 15 + [b]


def check_longest(tail, count, exit_address, carry):
    # Check the longest remainder only when the full loop leaves work.
    assert tail[1][1:] == ["b.hs", exit_address]
    assert tail[2][1] == "and" and tail[2][3:] == [count, "#0xf"]
    assert tail[3][1:] == ["cmp", tail[2][2], "#0xf"] and tail[4][1] == "b.eq"
    target = int(tail[4][-1], 16)
    start = next(i for i, row in enumerate(tail) if int(row[0], 16) == target)
    group = tail[start:]
    ops = [row[1] for row in group]
    end = ops.index("stp")
    assert ops[:end].count("ld1.16b") == (14 if carry else 12)
    assert ops[:end].count("sdot.4s") == 24 and ops[:end].count("addp.4s") == 9
    loads = [row[-2] for row in group if row[1] == "ld1.16b" and row[-1] == "#64"]
    a, b = loads[0], loads[2]
    assert a != b and loads == [a] + [a, b] * (6 if carry else 5) + [b]
    if carry:
        assert ops[end - 3 : end] == ["ldp", "ld1.16b", "ldp"]
        assert [row[-1] for row in group if row[1] == "ldp"] == [a[:-1], b[:-1]]
        base = group[end][-1][:-1] + ","
        assert group[-4][3:] == [base, "#0x30]"]
        assert group[-2][3:] == [base, "#0x38]"]
    assert ops[end:] == (
        ["stp", "str"]
        + ([] if carry else ["add"] + 6 * ["ldp"])
        + 3 * ["movi.2d"]
        + 6 * ["sdot.4s"]
        + ["addp.4s", "addp.4s", "str", "addv.4s", "str", "b"]
    )
    assert group[-4][2].startswith("d") and group[-2][2].startswith("s")
    assert group[-1][-1] == exit_address
    return tail[:start]


def check_short_loads(group):
    # B starts with two four-register reads and two paired reads. A
    # then advances in two 64-byte steps before switching to LD1.
    ops = [row[1] for row in group]
    assert len(ops) == 45 and all("[sp" not in " ".join(row) for row in group)
    assert ops[:7] == ["ld1.16b"] * 2 + ["ldp"] * 4 + ["add"]
    assert ops[7:13] == ["movi.2d"] * 2 + ["sdot.4s"] * 4
    assert ops[13:18] == ["ldp"] * 4 + ["add"]
    loads = [row for row in group if row[1] == "ld1.16b"]
    b, a = loads[0][-2], loads[2][-2]
    assert a != b and [row[-2] for row in loads] == [b, b, a, a]
    assert all(row[-1] == "#64" for row in loads)
    a, b = (base.removeprefix("[").removesuffix("],") for base in (a, b))
    for row in (group[6], group[17]):
        assert row[1:] == ["add", a + ",", a + ",", "#0x40"]
    paired = [row[4:] for row in group if row[1] == "ldp"]
    first = [[f"[{a}]"], [f"[{a},", "#0x20]"]]
    assert paired == (
        [[f"[{b}]"], [f"[{b},", "#0x20]"]] + first
        + [[f"[{b},", "#0x40]"], [f"[{b},", "#0x60]"]] + first
    )
    return b


def check_eight(tail, start, end, deep):
    group = tail[start + 1 : end]
    if deep:
        cursor = check_short_loads(group)
    else:
        loads = [row for row in group if row[1] == "ld1.16b"]
        a, b = loads[0][-2], loads[2][-2]
        assert a != b and [row[-2] for row in loads] == [a, a, b, a, a]
        assert all(row[-1] == "#64" for row in loads)
        paired = [row[4:] for row in group if row[1] == "ldp"]
        cursor = b.removeprefix("[").removesuffix("],")
        assert paired == [[f"[{cursor}]"]] + [
            [f"[{cursor},", f"#0x{32 * j:x}]"] for j in range(1, 6)
        ]
    # Only B and the output need advancing when more results follow.
    dest = group[-1][-1][1:-1]
    assert tail[end + 2][1:] == ["add", cursor + ",", cursor + ",", "#0x80" if deep else "#0xc0"]
    assert tail[end + 3][1:] == ["add", dest + ",", dest + ",", "#0x20"]
    assert int(tail[start][-1], 16) == int(tail[end + 4][0], 16)


def stream_back_edge(code):
    # The standalone fifteen uses a forward B.NE before the wide loop.
    return next(
        i for i, row in enumerate(code)
        if row[1] == "b.ne" and int(row[-1], 16) < int(row[0], 16)
    )


def check_fifteen_entry(code, tail, addresses):
    # A nonzero aligned count must bypass the short length test. Smaller
    # inputs skip every preload unless the count is exactly fifteen.
    count = code[0][2]
    assert code[10][1:3] == ["cbnz", code[7][2]]
    assert addresses[int(code[10][-1], 16)] == 18 and code[18][1] == "tbnz"
    assert code[11][1:] == ["cmp", count, "#0xf"]
    assert code[12][1] == "b.ne" and int(code[12][-1], 16) == int(tail[5][0], 16)
    # Compare both entries up to the second A load. The paired
    # loads must supply the same registers as the first LD1 on the long path.
    long = addresses[int(tail[4][-1], 16)]
    assert code[17][1] == "b" and addresses[int(code[17][-1], 16)] == long + 1
    first = code[long]
    regs = ["q" + v[1:].rstrip(",") + "," for v in first[3:7]]
    base = code[8][3].rstrip(",")
    assert code[13][1:] == ["ldp", *regs[:2], f"[{base}]"]
    assert code[14][1:] == ["ldp", *regs[2:], f"[{base},", "#0x20]"]
    assert code[15][1:] == ["add", first[-2][1:-2] + ",", base + ",", "#0x40"]
    assert code[16][1:] == code[20][1:] and code[16][1] == "mov"


def check_middle(
    body, *, early_exit=False, fixed=False, longest=False, carry=False, deep=False, standalone=False
):
    code = [line.split() for line in body]
    ops = [row[1] for row in code]
    count = code[0][2]
    assert code[3][1:] == ["cmp", count, "#0x1"] and ops[4] == "b.eq"
    assert code[5][1:] == ["cmp", count, "#0x3"]
    assert ops[6:8] == ["b.ls", "and"]
    addresses = {int(row[0], 16): i for i, row in enumerate(code)}
    pair = addresses[int(code[6][2], 16)]
    # The short path stores exactly two words. Only a third block
    # falls through to the same final dot as the odd-length cleanup.
    assert ops[pair : pair + 16] == (
        ["add"]
        + 4 * ["ldp"]
        + 2 * ["movi.2d"]
        + 4 * ["sdot.4s"]
        + ["addp.4s", "addp.4s", "str", "b.ne", "mov"]
    )
    assert code[pair + 13][2].startswith("d")
    assert code[pair + 14][-1] == code[2][-1]  # Same exit as the zero case.
    odd = next(row for row in code if row[1] == "tbnz" and row[3] == "#0x0,")
    assert addresses[int(odd[-1], 16)] == pair + 16
    back = stream_back_edge(code)
    tail = code[back + 1 : pair]
    if longest:
        if standalone:
            check_fifteen_entry(code, tail, addresses)
        else:
            assert ops[10] == "cbz" and int(code[10][-1], 16) == int(tail[5][0], 16)
        tail = check_longest(tail, count, code[2][-1], carry)
    assert [row[3] for row in tail if row[1] == "tbz"] == ["#0x3,", "#0x2,", "#0x1,"]
    assert sum(row[1] == "sdot.4s" for row in tail) == 28
    if fixed:
        assert sum(row[1] == "ld1.16b" for row in tail) == (4 if deep else 5 if carry else 0)
        for bit, blocks in ((3, 8), (2, 4)):
            start = next(
                i for i, row in enumerate(tail)
                if row[1:4] == ["tbz", count, f"#0x{bit},"]
            )
            end = next(i for i in range(start, len(tail)) if tail[i][1] == "tst")
            group = [row[1] for row in tail[start + 1 : end]]
            if carry and blocks == 8:
                assert group.count("ldp") == (8 if deep else 6)
            else:
                assert group.count("ldp") == 2 * blocks
            assert group.count("sdot.4s") == 2 * blocks
            assert group.count("addp.4s") == 3 * blocks // 4
            assert group.count("add") == (2 if deep and blocks == 8 else 0)
            assert group[-1] == ("stp" if blocks == 8 else "str")
            assert tail[end][2:] == [count, f"#0x{blocks - 1}"]
            assert tail[end + 1][1:] == ["b.eq", code[2][-1]]
            if carry and blocks == 8:
                check_eight(tail, start, end, deep)
                continue
            updates = tail[end + 2 : end + 5]
            for row, stride in zip(updates, (32, 32, 4), strict=True):
                assert row[1:] == ["add", row[2], row[2], f"#0x{blocks * stride:x}"]
            # Each plane is addressed from the same base up to the last block.
            for update in updates[:2]:
                base = "[" + update[2].rstrip(",")
                loads = [
                    row[4:] for row in tail[start + 1 : end]
                    if row[1] == "ldp" and row[4].rstrip(",]") == base
                ]
                assert loads == [[base + "]"]] + [
                    [base + ",", f"#0x{32 * j:x}]"] for j in range(1, blocks)
                ]
            assert int(tail[start][-1], 16) == int(tail[end + 5][0], 16)
        return
    assert sum(row[1] == "ld1.16b" for row in tail) == (8 if early_exit else 12)
    if early_exit:
        start = next(i for i, row in enumerate(tail) if row[1] == "tbz")
        end = next(i for i, row in enumerate(tail) if row[1] == "tst")
        eight = [row[1] for row in tail[start + 1 : end]]
        assert eight.count("ld1.16b") == 4 and eight.count("ldp") == 8
        assert eight.count("sdot.4s") == 16 and eight.count("stp") == 1
        assert eight.index("movi.2d") < eight.index("ldp")
        assert tail[end][2:] == [count, "#0x7"]
        assert tail[end + 1][1:] == ["b.eq", code[2][-1]]


def check_dispatch(body, stack_reads):
    # The repeat loop still reads the volatile function pointer. Only
    # the two stack loads may move out of the loop.
    code = [line.split() for line in body]
    back = next(row for row in code if row[1] == "b.lo")
    first = next(i for i, row in enumerate(code) if int(row[0], 16) == int(back[-1], 16))
    entry = next(i for i, row in enumerate(code) if row[1] == "cmp" and row[-1] == "#0x100")
    jump = next(i for i, row in enumerate(code) if row[1] == "b.eq")
    assert int(code[jump][-1], 16) == int(code[entry][0], 16)
    loads = [row for row in code[first:jump] if row[1] == "ldr"]
    assert sum(row[3] == "[sp," for row in loads) == stack_reads
    assert sum(row[-1] == "#3]" and row[3] != "[sp," for row in loads) == 1
    return body[entry:]


def check_stream_entry(body):
    code = [line.split() for line in body]
    index = {int(row[0], 16): i for i, row in enumerate(code)}
    end = stream_back_edge(code)
    start = index[int(code[end][-1], 16)]
    branch = next(row for row in code if row[1] == "tbnz" and row[3] == "#0x4,")
    odd = index[int(branch[-1], 16)]
    assert code[odd - 1][1:] == ["b", code[end][-1]]
    assert [row[1] for row in code[odd:start]] == ["ld1.16b", "mov", "mov", "b"]
    mid = index[int(code[start - 1][-1], 16)]
    assert code[mid - 1][1] == "st1.16b"
    # Both entries supply the same four registers before the second half.
    loads = [row for row in code[start:end] if row[1] == "ld1.16b"]
    assert code[odd][1:] == loads[15][1:] and loads[15][-1] == "#64"
    assert sum(row[1] == "ld1.16b" for row in code[start:mid]) == 17
    assert code[mid] == loads[17]
    bases = [row[-2] for row in loads]
    b, a = bases[0], bases[-1]
    assert b != a and bases == [b] + [b, a] * 15 + [a]
    return start


def check_full_stream(body, previous):
    # Compare complete schedules, allowing the allocator to rename cursors.
    # Preserve the vector registers, the offsets and all pointer dependencies.
    def schedule(rows):
        names = {}

        def rename(match):
            return names.setdefault(match[0], f"p{len(names)}")

        return [re.sub(r"\bx[0-9]+\b", rename, " ".join(row[1:])) for row in rows]

    old = check_dispatch(previous, 0)
    check_middle(old, fixed=True, longest=True, carry=True, deep=True, standalone=True)
    ref = [line.split() for line in old[check_stream_entry(old) :]]
    code = [line.split() for line in check_dispatch(body, 0)]
    index = {int(row[0], 16): i for i, row in enumerate(code)}

    def target(row):
        return index[int(row[-1], 16)]

    # A nonzero aligned count enters the preload. Only one full group
    # bypasses the loop, landing immediately after its backward CBNZ.
    assert code[3][1:] == ["cmp", code[0][2], "#0x1"] and code[4][1] == "b.eq"
    assert code[5][1:] == ["cmp", code[0][2], "#0x3"] and code[6][1] == "b.ls"
    assert code[7][1:] == ["and", code[9][2], code[0][2], "#0xfffffff0"]
    assert code[9][1] == "cbnz" and target(code[9]) == 17
    pre = code[17:25]
    assert [row[1] for row in pre] == ["ld1.16b", "sub", "cbnz", "mov", "mov", "b", "mov", "mov"]
    counter = pre[1][2]
    assert pre[1][3:] == [code[7][2], "#0x10"]
    assert pre[2][2] == counter and target(pre[2]) == 23
    assert [row[1:] for row in pre[3:5]] == [row[1:] for row in pre[6:]]
    last = target(pre[5])
    assert code[last - 2][1:] == ["sub", counter, counter, "#0x10"]
    assert code[last - 1][1:3] == ["cbnz", counter] and target(code[last - 1]) == 25
    loop = code[25 : last - 2]
    finish = code[last : last + 76]
    assert len(loop) == 77
    assert schedule([pre[0], *loop, *finish]) == schedule(ref[:154])
    loads = [row for row in loop if row[1] == "ld1.16b"]
    assert len(loads) == 16 and loads[-2][1:] == pre[0][1:]
    assert sum(row[1] == "ld1.16b" for row in finish) == 15
    assert all("[sp" not in " ".join(row) for row in code[: last + 76])

    # The long fifteen moves its advanced A cursor before joining the
    # standalone preload. Both start the shared arithmetic on a 32-byte boundary.
    tail = code[last + 76 : target(code[6])]
    assert tail[1][1:] == ["b.hs", code[2][-1]]
    assert code[10][1:] == ["cmp", code[0][2], "#0xf"]
    assert code[11][1] == "b.ne" and code[target(code[11])] == tail[5]
    assert tail[5][1] == "add" and tail[5][-1] == "#2"
    assert tail[2][1] == "and" and tail[2][3:] == [code[0][2], "#0xf"]
    assert tail[3][1:] == ["cmp", tail[2][2], "#0xf"]
    assert tail[4][1] == "b.eq" and target(tail[4]) + 3 == target(code[16])
    start = target(code[16])
    assert int(code[start][0], 16) % 32 == 0
    assert [row[1] for row in code[start - 3 : start]] == ["ld1.16b", "mov", "nop"]
    assert code[start - 2][2:] == [code[14][2], code[start - 3][-2][1:-2]]
    assert [row[1] for row in code[12:17]] == ["ldp", "ldp", "add", "mov", "b"]
    regs = ["q" + v[1:].rstrip(",") + "," for v in code[start - 3][3:7]]
    assert code[12][2:4] + code[13][2:4] == regs

    def short_paths(rows, skip):
        ops = [row[1] for row in rows]
        eight = ops.index("tbz") + 1
        fifteen = ops.index("ld1.16b", ops.index("tbnz")) + skip
        return (
            schedule(rows[eight : ops.index("tst", eight)]),
            schedule(rows[fifteen : ops.index("b", fifteen)]),
        )

    assert short_paths(code, 3) == short_paths(ref, 1)
    return 1 + 15 * (len(loop) + 2) + len(finish)


def check_wide(folder, data, focus):
    flow = focus == "q8-full-stream"
    middle = focus == "q8-middle"
    ahead = focus == "q8-ahead"
    tail = focus == "q8-tail"
    eight = focus == "q8-eight"
    longest = focus == "q8-31"
    standalone = focus == "q8-fifteen"
    deep = focus == "q8-short-loads" or standalone
    carry = focus == "q8-pairs" or deep
    throughput = focus == "q8-throughput" or carry
    if flow:
        source = HERE / "q8-fifteen"
        prior = json.loads((source / "rebuild.json").read_text())
        assert data["sources"] == json.loads((source / "run.json").read_text())["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "df9e820b95a05107fb726b91a86e470dc906f599cf3d8bf9f6dcfd6cc7e41967"
        )
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == prior["binaries"]["ftftlc"][worker]
    elif standalone:
        source = HERE / "q8-short-loads"
        prior = json.loads((source / "merged/run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "d06b5bf97a660704a4d74a41e5625c2272d866b54b9e1a52c61042225061f382"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "de44789821ce1a3aebce634bee3ba9d80d8c8343a78bbd942777ef42df52c16e"
        )
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == prior["binaries"]["ftftlc"][worker]
    elif deep:
        source = HERE / "q8-pairs"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "8d7fd4b8430d21b89fdc6b2345bb70d600d6bc5e3681fd06de1fc61acdd73c5b"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "a2f74ad46eca07a8a3fbfdc66260e639e9ce2f4953d39b1cc637ddc085f2ffb5"
        )
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == prior["binaries"]["ftftlc"][worker]
    elif carry:
        source = HERE / "q8-throughput"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "176e23dc1bff45fae584669cef7774d084a752db2e4135085873c7bb8c278eed"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "e0f737490a676ad514d74a07fbd331ce6a56c38e540a7a3ad11cbfff4a38505f"
        )
        merged = json.loads((HERE.parents[1] / "study/apple_groups/run.json").read_text())
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == merged["binaries"]["ftftlc"][worker]
    elif throughput:
        source = HERE / "q8-31"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "076316ce91473ee208e795b90409de29aa05f0960e6c81cc2b506e2c9a7956d6"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "944a21062f929ae7b6d41bb90f0109f764728154131a9a7b8c73b747fe731250"
        )
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == prior["binaries"]["ftftlc"][worker]
    elif longest:
        source = HERE / "q8-eight"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "67e655558422d2d7cdf90eaf407386401062a45bc58999016a13adb5bd77dae9"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "b3b8f9b0fbb153ec592ebd516e256e958945f4c97b90bf0c1a3bdfc0a8a528ec"
        )
        # The control includes the compositing and lookup changes from PR 17.
        merged = json.loads((HERE.parents[1] / "study/apple_extended/run.json").read_text())
        for worker in ("native", "c"):
            assert data["binaries"]["ftftlc"][worker] == merged["binaries"]["ftftlc"][worker]
    elif eight:
        source = HERE / "q8-tail"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "2f95796657929ec79512023ddcd15da6ede2a4c72b8293adc4555c7a4d78de1f"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "e1e9daa0e9e92682e40af2f6751a6c83da226eeb72d7fba469c2bf1bb6de6961"
        )
        for worker in ("native", "c"):
            assert (
                data["binaries"]["ftftlc"][worker]
                == prior["binaries"]["ftftlc"][worker]
            )
    elif tail:
        source = HERE / "q8-middle"
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "6b6a12fec8f24012a9c2fa614dbd80e21febe7ba1de85fda455b5895dc6b4ce1"
        )
        assert data["binaries"]["previous"]["cpp"] == (
            "d57fccf03825b40ff893ebe7bf895fa6d587a02d42b6780d72da9f785de17c49"
        )
        assert data["binaries"]["ftftlc"]["native"] == prior["binaries"]["ftftlc"]["native"]
    elif ahead or middle:
        source = HERE.parents[1] / "study" / ("apple_compress" if middle else "apple_release")
        prior = json.loads((source / "run.json").read_text())
        assert data["sources"] == prior["sources"]
        assert data["compilers"]["previous"]["sha256"] == (
            "00c753563809f52b1bfec1ec42950b8dda4ed1016c6238fc2ef245522fdd7f09"
            if middle
            else "f38fc4231bee6924b3b09ac92199ccd067e2fb382ac7d108c97632b341d84a0d"
        )
        for worker in ("native", "c"):
            assert (
                data["binaries"]["ftftlc"][worker]
                == prior["binaries"]["ftftlc"][worker]
            )
    else:
        source = HERE / "q8-loads"
        prior = json.loads((source / "run.json").read_text())
        for key, digest in prior["sources"].items():
            if key not in ("benchmarks/native10/run.py", "benchmarks/standard.py"):
                assert data["sources"][key] == digest, key
    for label in ("clang", "gcc", "ftlc"):
        assert data["binaries"][label] == prior["binaries"][label]

    # The control must execute the preceding study's Q8 code even if
    # its executable name changed. Match each loop to its timed worker.
    sections = (folder / "loops.asm").read_text().split("\n\n")
    if middle:
        # The PR #15 merge combines the half-loop entry and staggered loads.
        assert data["binaries"]["previous"]["cpp"] == (
            "9998740b73c433dff2b1948acb3a2149182b47f0bee0c6cba242202d3267bd82"
        )
    else:
        old = (source / "loops.asm").read_text().split("\n\n")[0]
        previous = sections[1].splitlines()[2:]
        if tail:
            previous = check_dispatch(previous, 2)[:-4]  # Omit the repeat latch.
        assert previous == old.splitlines()[2:]
    counts = {}
    for label, section in zip(COMPILERS, sections, strict=True):
        header, digest, *body = section.splitlines()
        assert header.startswith(f"; {label} |")
        assert digest == "; SHA-256 " + data["binaries"][label]["cpp"]
        if flow and label == "ftftlc":
            counts[label] = check_full_stream(body, previous)
            continue
        if (tail or eight or longest or throughput) and label == "ftftlc":
            body = check_dispatch(body, 0)
            check_middle(
                body, early_exit=tail, fixed=eight or longest or throughput,
                longest=longest or throughput, carry=carry, deep=deep, standalone=standalone,
            )
            if throughput:
                body = body[check_stream_entry(body) :]
        if (carry or flow) and label == "previous":
            body = check_dispatch(body, 0)
            body = body[check_stream_entry(body) :]
        if deep and label in ("ftftlc", "previous"):
            # Compare the 15-block remainder without relocated addresses.
            ops = [line.split()[1] for line in body]
            if standalone:
                start = ops.index("tbz") + 1
                group = [row.split()[1:] for row in body[start : ops.index("tst", start)]]
                if label == "ftftlc":
                    eight_group = group
                else:
                    assert group == eight_group
            first = ops.index("ld1.16b", ops.index("tbnz"))
            last = ops.index("b", first)
            remainder = [row.split()[1:] for row in body[first:last]]
            assert len(remainder) == 77
            if label == "ftftlc":
                fifteen = remainder
            else:
                assert remainder == fifteen
        ops = [line.split()[1] for line in body if line.startswith("0")]
        if ahead and label == "ftftlc":
            check_ahead(body)
        if middle and label == "ftftlc":
            check_middle(body)
        start = "ld1.16b" if "ld1.16b" in ops else "ldp"
        loop = ops[ops.index(start) : ops.index("b.ne") + 1]
        if (middle or tail or eight or longest or carry) and label in ("ftftlc", "previous"):
            # Compare register assignments and operands up to the relocated back edge.
            timed = [
                row.split()[1:] for row in body[ops.index(start) : ops.index("b.ne")]
            ]
            if label == "ftftlc":
                full_loop = timed
            else:
                assert timed == full_loop
        trips = 256 if label in ("clang", "gcc") else 8
        assert loop.count("sdot.4s") * trips == 512
        counts[label] = len(loop) * trips
        if label == "ftftlc":
            assert loop.count("addp.4s") == 24 and loop.count("movi.2d") == 32
            assert loop.count("ld1.16b") == 32 and loop.count("st1.16b") == 2
    assert counts == {
        "ftftlc": 1262 if flow else 1248,
        "previous": 1248 if flow or ahead or middle or tail or eight or longest or throughput else 1576,
        "clang": 2816,
        "gcc": 2816,
    }


def standard_rows(folder, data, study, focus, title, notes):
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
        f"[Method and assembly]({notes}) · [Sample counters and hashes](run.json)"
        if notes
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
    return output, extra


def finish_report(data, output, extra):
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


def check_rebuild(path, data):
    rebuild = json.loads((path / "rebuild.json").read_text())
    assert rebuild["smoke"] and set(rebuild["results"]) == set(NAMES)
    for key in ("cpu", "os", "flags", "workers"):
        assert rebuild[key] == data[key]
    for name, result in rebuild["results"].items():
        assert set(result) == set(LABELS)
        for item in result.values():
            assert item["max_error"] <= (1e-6 if name == "fluid" else 0)
    assert all(data["sources"][k] == v for k, v in rebuild["sources"].items())
    return rebuild


def integrated_report(folder, focus, native_study):
    # The merge also picked up the lookup and compositing changes. Only
    # the native worker differs from the original Q8 comparison.
    study = json.loads((folder.parent / "run.json").read_text())
    native = json.loads((HERE.parents[1] / "study" / native_study / "run.json").read_text())
    data = json.loads((folder / "run.json").read_text())
    check_inputs(data, True, focus=focus)
    for key in ("cpu", "os", "flags", "workers", "sources"):
        assert data[key] == study[key]
    expected = study["binaries"]
    expected["ftftlc"]["native"] = native["binaries"]["ftftlc"]["native"]
    assert data["binaries"] == expected
    for label in LABELS:
        if label != "ftftlc":
            assert data["compilers"][label] == study["compilers"][label]
    if focus == "q8-fifteen":
        # PR #25 landed after timing. Check the final build separately.
        rebuild = check_rebuild(folder.parent, data)
        latest = json.loads((HERE.parents[1] / "study/apple_runs/run.json").read_text())
        expected["ftftlc"]["native"] = latest["binaries"]["ftftlc"]["native"]
        assert rebuild["binaries"] == expected
    output, extra = standard_rows(
        folder, data, "Q8 after integration", "q8", "Q8", "../README.md"
    )
    return finish_report(data, output, extra)


def render(folder, archived, focus):
    title, study = {
        "q8": ("Q8", "Q8 store scheduling"),
        "q8-loads": ("Q8", "Q8 loads and cleanup"),
        "q8-wide": ("Q8", "Q8 four-register transfers"),
        "q8-full-stream": ("Q8", "Q8 carry across loop iterations"),
        "q8-fifteen": ("Q8", "Q8 standalone 15-block inputs"),
        "q8-short-loads": ("Q8", "Q8 eight-block load order"),
        "q8-pairs": ("Q8", "Q8 at eight and 31 blocks"),
        "q8-throughput": ("Q8", "Q8 at 256 blocks"),
        "q8-31": ("Q8", "Q8 at 31 blocks"),
        "q8-eight": ("Q8", "Q8 fixed-offset loads"),
        "q8-tail": ("Q8", "Q8 eight- and 31-block paths"),
        "q8-middle": ("Q8", "Q8 short inputs and cleanup"),
        "q8-ahead": ("Q8", "Q8 single block and load order"),
        "nginx_hash": ("NGINX hash", "NGINX header hashing"),
        "sobel": ("OpenCV Sobel", "OpenCV Sobel halfword accumulation"),
        "sad": ("FFmpeg SAD", "FFmpeg SAD load scheduling"),
    }[focus]
    data = json.loads((folder / "run.json").read_text())
    check_inputs(data, archived, focus=focus)
    wide = focus == "q8-wide"
    generation_base = {
        "q8-full-stream": "q8-fifteen",
        "q8-fifteen": "q8-short-loads",
        "q8-short-loads": "q8-pairs",
        "q8-31": "q8-eight", "q8-throughput": "q8-31", "q8-pairs": "q8-throughput",
    }.get(focus)
    cleanup = generation_base is not None or focus in ("q8-middle", "q8-tail", "q8-eight")
    lengths = focus.startswith("q8-")
    if lengths:
        if archived and focus != "q8-loads":
            check_wide(folder, data, focus)
        elif archived:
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
        focus = "q8"
    if archived and focus == "sobel":
        baseline = json.loads(
            (HERE.parents[1] / "study/apple_packed/run.json").read_text()
        )
        assert data["compilers"]["previous"] == baseline["compilers"]["ftftlc"]
        assert data["sources"] == baseline["sources"]
        for worker in ("native", "c"):
            assert (
                data["binaries"]["ftftlc"][worker]
                == baseline["binaries"]["ftftlc"][worker]
            )
    if archived and (wide or focus == "sobel"):
        path = folder / "recheck" if wide else folder
        rebuild = check_rebuild(path, data)
        changed = {
            (label, worker)
            for label, files in data["binaries"].items()
            for worker, digest in files.items()
            if rebuild["binaries"][label][worker] != digest
        }
        assert changed == ({("ftftlc", "native")} if wide else set())
    output, extra = standard_rows(
        folder, data, study, focus, title, "README.md" if archived else None
    )
    if archived or (folder / "control.json").exists():
        extra.extend(control_rows(folder, data, focus, title, archived))
    if lengths:
        extra.extend(length_rows(folder, data))
    if cleanup:
        extra.extend(length_rows(folder, data, cleanup=True))
    if generation_base and (archived or (folder / "generations/run.json").exists()):
        extra.extend(generation_rows(folder, data, archived, generation_base))
    if generation_base in ("q8-throughput", "q8-pairs", "q8-short-loads", "q8-fifteen") and (
        archived or (folder / "pairs/run.json").exists()
    ):
        sizes = {
            "q8-fifteen": (*SHORT_STREAMS, 256),
            "q8-short-loads": SHORT_STREAMS,
        }.get(generation_base, PAIRS)
        extra.extend(rotation_rows(folder, data, sizes))
        if archived and generation_base == "q8-short-loads":
            extra.extend(rotation_rows(folder, data, sizes, pilot=True))
    if archived and wide:
        extra.extend(gzip_repeat(folder, rebuild))
    return finish_report(data, output, extra)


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
    studies = add_studies(parser)
    studies.add_argument(
        "--q8-full-stream",
        action="store_const",
        const="q8-full-stream",
        dest="focus",
        help="check the 256-block Q8 stream and rotating short controls",
    )
    studies.add_argument(
        "--q8-fifteen",
        action="store_const",
        const="q8-fifteen",
        dest="focus",
        help="check the standalone 15-block Q8 study",
    )
    studies.add_argument(
        "--q8-short-loads",
        action="store_const",
        const="q8-short-loads",
        dest="focus",
        help="check the eight-block Q8 load order and unchanged longer paths",
    )
    studies.add_argument(
        "--q8-pairs",
        action="store_const",
        const="q8-pairs",
        dest="focus",
        help="check the short Q8 streams and the unchanged full loop",
    )
    studies.add_argument(
        "--q8-throughput",
        action="store_const",
        const="q8-throughput",
        dest="focus",
        help="check the 256-block Q8 study and three-generation comparison",
    )
    studies.add_argument(
        "--q8-31",
        action="store_const",
        const="q8-31",
        dest="focus",
        help="check the 31-block Q8 study and three-generation comparison",
    )
    studies.add_argument(
        "--q8-eight",
        action="store_const",
        const="q8-eight",
        dest="focus",
        help="check the Q8 fixed-offset loads study",
    )
    studies.add_argument(
        "--q8-tail",
        action="store_const",
        const="q8-tail",
        dest="focus",
        help="check the Q8 eight- and 31-block study",
    )
    studies.add_argument(
        "--q8-middle",
        action="store_const",
        const="q8-middle",
        dest="focus",
        help="check the Q8 short input and cleanup study",
    )
    studies.add_argument(
        "--q8-ahead",
        action="store_const",
        const="q8-ahead",
        dest="focus",
        help="check the Q8 single-block and load order study",
    )
    studies.add_argument(
        "--q8-wide",
        action="store_const",
        const="q8-wide",
        dest="focus",
        help="check the 256-block Q8 study",
    )
    studies.add_argument(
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
    reports = {folder: render(folder, not args.local, args.focus)}
    integration = {
        "q8-short-loads": "apple_wide",
        "q8-fifteen": "apple_cursor",
        "q8-full-stream": "apple_spans",
    }
    if not args.local and args.focus in integration:
        reports[folder / "merged"] = integrated_report(
            folder / "merged", args.focus, integration[args.focus]
        )
    for directory, output in reports.items():
        path = directory / "results.md"
        if args.write or args.local:
            path.write_text(output)
        else:
            assert path.read_text() == output, path
