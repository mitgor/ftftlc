"""Recheck scheduling sensitivity and two additional table densities on the timed workers."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import gzip
import json
from pathlib import Path
import sys
from threading import Barrier

sys.path[:0] = ["benchmarks/apple", "study/windows"]
from batches import OUT, measure, run
import probes

if not __debug__ or sys.platform != "darwin":
    raise RuntimeError("Run on Apple Silicon with assertions enabled")
manifest = json.loads((OUT / "batches/run.json").read_text())
dest = OUT / "repeat"
dest.mkdir(exist_ok=True)
directory = OUT / "native"
builds = {k: v["native"] for k, v in manifest["binaries"].items()}
for label, digest in builds.items():
    assert run.sha((directory / label).read_bytes()) == digest
data = dict(binaries=builds, sources={}, batches={}, results={})
labels = list(builds)
run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
run.D = dest
standard = run.F = OUT / "fixtures"
extra = list(probes.inputs())
other = run.F
control = json.loads(Path("study/windows/results/blend-control.json").read_text())
with ThreadPoolExecutor(len(labels)) as pool:
    for i, name in enumerate(("lookup", "composite", "lookup-256", "lookup-896")):
        print("Starting", name, flush=True)
        run.F = other if name in extra else standard
        for ext in (".bin", ".ref"):
            filename = name + ext
            digest = run.sha((run.F / filename).read_bytes())
            assert digest == control["sources"][filename]
            data["sources"][filename] = digest
        barrier = Barrier(len(labels))
        order = labels[i:] + labels[:i]
        jobs = {k: pool.submit(measure, name, k, directory, barrier) for k in order}
        data["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
        rows = {k: job.result()[1] for k, job in jobs.items()}
        raw = gzip.compress(json.dumps(rows, separators=(",", ":")).encode(), mtime=0)
        (dest / (name + ".json.gz")).write_bytes(raw)
        data["batches"][name] = run.sha(raw)
        (dest / "run.json").write_text(json.dumps(data, indent=2) + "\n")
