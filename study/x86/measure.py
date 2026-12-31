"""Rebuild the direct controls and each x86 optimizer configuration."""

import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import ia32.measure as bench

D = bench.D = Path("build/x86")
LABELS = ("gcc", "clang", "legacy", "portable", "two", "ftlc", "small", "tiny")


def build(cpu, label):
    return bench.build(
        cpu,
        label,
        option="--emit-ia32" + ("" if label == "ftlc" else "-" + label) + "=" + cpu,
    )


if __name__ == "__main__":
    if not __debug__ or bench.sha(bench.SRC.read_bytes()) != bench.SHA:
        raise RuntimeError("require assertions and original codec.c")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())[
        "inputs"
    ]
    raw = Path("build/cases.bin").read_bytes()
    cases = {k: raw[i * 4096 : i * 4096 + 4096] for i, k in enumerate(ref)}
    assert all(bench.sha(data) == ref[k]["sha256"] for k, data in cases.items())
    replay = sys.argv[1:] == ["--replay"]
    for cpu in os.getenv("CPUS", " ".join(bench.CPUS)).split():
        for label in LABELS if replay else sys.argv[1:] or LABELS:
            path = D / (cpu + "-" + label) if replay else build(cpu, label)
            bench.Machine(path).trace(path, cases, ref)
