"""Annotate every executed instruction, keeping each fixture separate."""

import csv
import json
import re
from collections import Counter
from replay import D, OUT

if not __debug__:
    raise RuntimeError("enable assertions")


def annotate(cpu, label, saved, table):
    stem = D / (cpu + "-" + label)
    asm = stem.with_suffix(".asm").read_text().splitlines()
    by_case = json.loads(stem.with_suffix(".edges").read_text())
    counts = {}
    total = Counter()
    for name, edges in by_case.items():
        counts[name] = Counter()
        for pc, _, n in edges:
            counts[name][pc] += n
            total[pc] += n
        assert counts[name].total() == saved["cases"][name]["instructions"]
    assert total.total() == saved["total"]["instructions"]
    function = ""
    for line in asm:
        if m := re.match(r"^([0-9a-f]+) <([^>]+)>:", line):
            function = m[2]
            start = int(m[1], 16)
        if not (m := re.match(r"^([0-9a-f]+):\s+([0-9a-f]+)\s+(.+)", line)):
            continue
        pc = int(m[1], 16)
        if pc not in total:
            continue
        table.writerow(
            [
                cpu,
                label,
                function,
                hex(pc - start),
                hex(pc),
                len(m[2]) // 2,
                " ".join(m[3].split()),
                total.pop(pc),
                *[c[pc] for c in counts.values()],
            ]
        )
    assert not total, total


report = json.loads((OUT / "results.json").read_text())
keys = list(report["esp32"]["fast"]["cases"])
with (OUT / "instructions.csv").open("w") as f:
    table = csv.writer(f, lineterminator="\n")
    table.writerow(
        ["cpu", "build", "function", "offset", "pc", "bytes", "assembly", "hits", *keys]
    )
    for cpu, variants in report.items():
        for label, saved in variants.items():
            assert list(saved["cases"]) == keys
            annotate(cpu, label, saved, table)
