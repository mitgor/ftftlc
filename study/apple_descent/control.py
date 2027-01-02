"""Measure the 0.5.0 and current Apple builds with the standard batch rules."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import gzip
import json
import os
from pathlib import Path
import random
import shutil
import struct
import subprocess as sp
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import FIELDS, OUT, measure, run

DEST = OUT / "control"
SOURCES = {"native": "benchmarks/native10/worker.c", "c": "benchmarks/compute/kernels.c"}


def inputs():
    # Keep both primary inputs byte-identical to the four-worker run.
    for name in ("heapsort", "sad"):
        for ext in (".bin", ".ref"):
            path = OUT / "fixtures" / (name + ext)
            shutil.copyfile(path, run.F / path.name)
    # Match the 4,096-key sample in study/cycles/sensitivity.py.
    rng = random.Random(2026)
    for n in (1024, 4096):
        keys = [rng.getrandbits(32) for _ in range(n)]
    data = struct.pack("<II4096I", 3, n, *keys) + bytes(64)
    (run.F / "heap-4096.bin").write_bytes(data)
    expected = sorted(i ^ 0x80000000 for i in keys)
    (run.F / "heap-4096.ref").write_bytes(struct.pack("<4096I", *expected))
    # One full group, then several groups with the longest tail.
    for n in (4, 31):
        data = (run.F / "sad.bin").read_bytes()
        (run.F / f"sad-{n}.bin").write_bytes(struct.pack("<II", 0, n) + data[8:])
        ref = (run.F / "sad.ref").read_bytes()
        (run.F / f"sad-{n}.ref").write_bytes(ref[: 4 * n])


def main():
    if not __debug__ or sys.platform != "darwin":
        raise RuntimeError("Run on Apple Silicon with assertions enabled")
    run.F = DEST / "fixtures"
    run.F.mkdir(parents=True, exist_ok=True)
    inputs()
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    manifests = {
        "release": json.loads(Path("study/release05/raw/apple.json").read_text()),
        "ftftlc": json.loads((OUT / "batches/run.json").read_text()),
    }
    data = dict(fields=FIELDS, binaries={}, inputs={}, results={}, batches={})
    for kind, source in SOURCES.items():
        folder = DEST / kind
        folder.mkdir(exist_ok=True)
        args = ["-Ibuild"] if kind == "native" else []
        # The Mach-O signature includes the original executable name.
        binary = folder / "ftftlc"
        sp.run(
            ["build/release", "-O3", *args, source, "-o", binary],
            check=True,
            env=dict(os.environ, FTLC_NOCACHE="1", FTLC_VERIFY_IR="1"),
        )
        binary.replace(folder / "release")
        shutil.copy2(OUT / kind / "ftftlc", binary)
        data["binaries"][kind] = {}
        for label, manifest in manifests.items():
            (folder / ("job-" + label)).mkdir(exist_ok=True)
            digest = run.sha((folder / label).read_bytes())
            assert digest == manifest["binaries"]["ftftlc"][kind]
            data["binaries"][kind][label] = digest

    with ThreadPoolExecutor(2) as pool:
        for i, task in enumerate(("heapsort", "sad", "heap-4096", "sad-4", "sad-31")):
            folder = DEST / ("native" if task.startswith("heap") else "c")
            data["inputs"][task] = {
                ext: run.sha((run.F / (task + ext)).read_bytes()) for ext in (".bin", ".ref")
            }
            barrier = Barrier(2)
            labels = list(manifests)
            if i % 2:
                labels.reverse()
            jobs = {k: pool.submit(measure, task, k, folder, barrier) for k in labels}
            data["results"][task] = {k: job.result()[0] for k, job in jobs.items()}
            rows = {k: job.result()[1] for k, job in jobs.items()}
            raw = gzip.compress(json.dumps(rows, separators=(",", ":")).encode(), mtime=0)
            (DEST / (task + ".json.gz")).write_bytes(raw)
            data["batches"][task] = run.sha(raw)
            (DEST / "run.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
