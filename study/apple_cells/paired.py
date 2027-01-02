"""Repeat the SDK controls with two locked builds and Apple P-core filtering."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
from pathlib import Path
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import measure, run

if not __debug__ or sys.platform != "darwin":
    raise RuntimeError("Run on Apple Silicon with assertions enabled")

out = Path("build/7z")
control = json.loads((out / "control.json").read_text())
run.F = out
run.snapshot = ctypes.CDLL("build/cpu/counters.dylib").snapshot
labels = ["previous", "ftftlc"]
results = {}
workers = {c: run.sha((out / c).read_bytes()) for c in labels}
for c in labels:
    assert workers[c] == control["workers"][c]
inputs = {}
for task, name, tag in [("encode", "plain", 0), ("decode", "packed", 1)]:
    buf = (out / (task + ".bin")).read_bytes()
    assert buf[0] == tag and run.sha(buf[1:]) == control["inputs"][name]["sha256"]
    inputs[task] = buf[1:]


def verify(task, total, buf):
    assert total == len(buf) and buf == inputs["decode" if task == "encode" else "encode"]
    return 0


run.verify = verify
with ThreadPoolExecutor(len(labels)) as pool:
    for task in ("encode", "decode"):
        barrier = Barrier(len(labels))
        jobs = {c: pool.submit(measure, task, c, out, barrier) for c in labels}
        results[task] = {c: j.result()[0] for c, j in jobs.items()}
        labels.reverse()
data = dict(workers=workers, inputs=control["inputs"], results=results)
(out / "paired.json").write_text(json.dumps(data, indent=2) + "\n")
