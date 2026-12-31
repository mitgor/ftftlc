"""Produce a flat results file, validating instruction totals against both breakdowns."""

import csv
import json
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else "build")


def load(name):
    return json.loads((root / (name + ".json")).read_text())


runs = load("counts")
runs["lx6"] = load("esp")
controls = load("controls")
with (root / "summary.csv").open("w", newline="") as stream:
    writer = csv.writer(stream, lineterminator="\n")
    writer.writerow(
        [
            "target",
            "variant",
            "encode",
            "decode",
            "total",
            "reduction_vs_base_pct",
            "text_bytes",
            "rodata_bytes",
            "executed_bytes",
            "text_sha256",
        ]
    )
    for target, group in runs.items():
        base = sum(group["base"][d] for d in ("encode", "decode"))
        for label, row in (group | controls[target]).items():
            for d in ("encode", "decode"):
                assert (
                    row[d]
                    == sum(row[d + "_mix"].values())
                    == sum(v[d] for v in row["cases"].values())
                )
            n = row["encode"] + row["decode"]
            writer.writerow(
                [
                    target,
                    label,
                    row["encode"],
                    row["decode"],
                    n,
                    f"{100 * (1 - n / base):.2f}",
                    row["text"],
                    row["rodata"],
                    row["executed_bytes"],
                    row["text_sha256"],
                ]
            )
