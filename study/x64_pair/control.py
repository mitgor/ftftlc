"""Remeasure the preceding locked compiler and check input sensitivity on x64."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import struct
import subprocess as sp
import sys
from types import SimpleNamespace

sys.path[:0] = ["benchmarks/native10", "study/cpu"]
import run
import order

if not __debug__ or not (run.WIN or sys.platform == "linux"):
    raise RuntimeError("Run on Windows or Linux x64 with assertions enabled")
counter_group = None
if not run.WIN:
    from linux_perf import counters as counter_group

run.args = SimpleNamespace(smoke=False)
root = Path("build/cpu")
run.F = root / "fixtures"
run.D = root / "native"
new = json.loads((root / "run.json").read_text())
assert not new["smoke"]
before = "./before.exe" if run.WIN else "build/before"
sp.run(
    [
        before,
        "-O3",
        "-lockcputype",
        "-Ibuild",
        "benchmarks/native10/worker.c",
        "-o",
        run.D / ("previous" + run.EXT),
    ],
    check=True,
)
report = dict(
    previous_compiler=run.sha(Path(before).read_bytes()), binaries={}, inputs={}, results={}
)
labels = ["previous", "ftftlc", "clang", "gcc"]
for label in labels:
    (run.D / ("job-" + label)).mkdir(exist_ok=True)
    digest = run.sha((run.D / (label + run.EXT)).read_bytes())
    if label != "previous":
        assert digest == new["binaries"][label]["native"], label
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
        jobs = {k: pool.submit(run.measure, name, k, counter_group) for k in builds}
        report["results"][name] = {k: job.result() for k, job in jobs.items()}
        (root / "control.json").write_text(json.dumps(report, indent=2) + "\n")
