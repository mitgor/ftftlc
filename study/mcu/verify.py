"""Cross-check compiler identity, PC counts, hashes and the measured linked binaries."""

import csv
import hashlib
import json
import sys
from pathlib import Path

from compile import CPUS, D, mcu_option, run, variants

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from prepare import REF


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


if not __debug__:
    raise RuntimeError("enable assertions")
assert sha(Path("build/codec.c")) == json.loads(REF.read_text())["codec_sha256"]
out = Path("study/mcu/results")
data = json.loads((out / "results.json").read_text())
with (out / "artifacts.csv").open("w") as f:
    rows = csv.writer(f, lineterminator="\n")
    rows.writerow(
        [
            "target",
            "variant",
            "ELF_sha256",
            "object_sha256",
            "assembly_sha256",
            "edge_file_sha256",
        ]
    )
    for cpu in CPUS:
        for label in variants(cpu):
            stem = D / (cpu + "-" + label)
            if label not in ("gcc", "clang"):
                opt = mcu_option(cpu, label)
                with (D / "verify.ll").open("w") as tmp:
                    run(D / "ftftlc-ilp32", "-S", "-O3", opt, "build/codec.c", stdout=tmp)
                assert (D / "verify.ll").read_bytes() == stem.with_suffix(
                    ".ll"
                ).read_bytes(), stem
            traces = json.loads(stem.with_suffix(".edges").read_text())
            assert len(traces) == 8
            for key, edges in traces.items():
                assert (
                    sum(n for _, _, n in edges)
                    == data[cpu][label]["cases"][key]["instructions"]
                )
            rows.writerow(
                [
                    cpu,
                    label,
                    *[
                        sha(stem.with_suffix("." + ext))
                        for ext in ["elf", "o", "asm", "edges"]
                    ],
                ]
            )
        print(cpu, len(variants(cpu)), "verified")
