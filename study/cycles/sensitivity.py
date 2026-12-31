"""Check order and heap size effects separately from the ten standard fixtures."""

import concurrent.futures
import ctypes
import json
from pathlib import Path
import random
import struct
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run
import order


def cases():
    for key in order.prepare():
        if key.startswith("varints"):
            yield key
    if run.WIN:
        rng = random.Random(2026)
        for size in (1024, 4096):
            name = f"heap-{size}"
            values = [rng.getrandbits(32) for _ in range(size)]
            buf = struct.pack(f"<II{size}I", 3, size, *values)
            (run.F / (name + ".bin")).write_bytes(buf.ljust(8 + 16384 + 64, b"\0"))
            expected = sorted(i ^ 0x80000000 for i in values)
            (run.F / (name + ".ref")).write_bytes(struct.pack(f"<{size}I", *expected))
            yield name


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    run.args = SimpleNamespace(smoke=False)
    run.D = Path("build/cycles")
    host = "windows" if run.WIN else "apple"
    if not run.WIN:
        run.snapshot = ctypes.CDLL(str(run.D / "counters.dylib")).snapshot
    builds = json.loads((run.D / (host + ".json")).read_text())["binaries"]
    for k, digest in builds.items():
        assert run.sha((run.D / (k + run.EXT)).read_bytes()) == digest
    report = dict(binaries=builds, inputs={}, results={})
    with concurrent.futures.ThreadPoolExecutor(len(builds)) as pool:
        for name in cases():
            report["inputs"][name] = run.sha((run.F / (name + ".bin")).read_bytes())
            jobs = {k: pool.submit(run.measure, name, k) for k in builds}
            report["results"][name] = {k: v.result() for k, v in jobs.items()}
            (run.D / (host + "-extra.json")).write_text(
                json.dumps(report, indent=2) + "\n"
            )
