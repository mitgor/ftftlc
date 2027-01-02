"""Measure controls on Apple Silicon after study/cpu/run_native.py."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
from pathlib import Path
import shutil
import struct
import subprocess as sp
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import measure, run
import order

if not __debug__ or sys.platform != "darwin":
    raise RuntimeError("Run on Apple Silicon with assertions enabled")

root = Path("build/cpu")
run.F = root / "fixtures"
run.D = root / "native"
run.snapshot = ctypes.CDLL(str(root / "counters.dylib")).snapshot
old = json.loads(Path("study/cpu/raw/apple.json").read_text())
new = json.loads((root / "run.json").read_text())
assert not new["smoke"] and old["sources"] == new["sources"]
# Mach-O ad hoc signatures incorporate the output filename.
before = root / "before/ftftlc"
before.parent.mkdir(exist_ok=True)
sp.run(
    [
        "build/before",
        "-O3",
        "-lockcputype",
        "-Ibuild",
        "benchmarks/native10/worker.c",
        "-o",
        before,
    ],
    check=True,
)
shutil.copy2(before, run.D / "previous")
report = dict(binaries={}, inputs={}, results={})
labels = ["previous", "ftftlc", "clang", "gcc"]
for label in labels:
    (run.D / ("job-" + label)).mkdir(exist_ok=True)
    digest = run.sha((run.D / label).read_bytes())
    expected = old["binaries"]["ftftlc"] if label == "previous" else new["binaries"][label]
    assert digest == expected["native"], label
    report["binaries"][label] = digest


def cases():
    yield "fir", labels[:2]
    yield "varints", labels[1::-1]
    # Break just the innermost pair. Use the same samples and compute the
    # scalar answers independently, including 32-bit wraparound.
    fixture = bytearray((run.F / "fir.bin").read_bytes())
    op, n = struct.unpack_from("<II", fixture)
    assert op == 2 and n + 15 <= 4096
    samples = struct.unpack_from("<4096I", fixture, 8)
    fixture[-32] ^= 1
    weights = struct.unpack_from("<16I", fixture, len(fixture) - 64)
    assert weights[7] != weights[8]
    expected = [
        ((128 + sum(x * w for x, w in zip(samples[j : j + 16], weights, strict=True))) & 0xFFFFFFFF)
        >> 8
        for j in range(n)
    ]
    for name in order.prepare():
        if name.startswith("varints-"):
            yield name, labels
    (run.F / "fir-asymmetric.bin").write_bytes(fixture)
    (run.F / "fir-asymmetric.ref").write_bytes(struct.pack(f"<{n}I", *expected))
    yield "fir-asymmetric", labels[:2]


with ThreadPoolExecutor(4) as pool:
    for name, builds in cases():
        report["inputs"][name] = {
            ext: run.sha((run.F / (name + ext)).read_bytes()) for ext in (".bin", ".ref")
        }
        barrier = Barrier(len(builds))
        jobs = {k: pool.submit(measure, name, k, run.D, barrier) for k in builds}
        report["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
        (root / "control.json").write_text(json.dumps(report, indent=2) + "\n")
