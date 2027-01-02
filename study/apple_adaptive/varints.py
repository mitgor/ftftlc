"""Recheck the change in varint timing with the same five executables."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import gzip
import json
from pathlib import Path
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import OUT, measure, run

if not __debug__ or sys.platform != "darwin":
    sys.exit("Run on Apple Silicon with assertions enabled")
manifest = json.loads((OUT / "batches/run.json").read_text())
dest = OUT / "varints"
dest.mkdir(exist_ok=True)
directory = OUT / "native"
builds = {label: row["native"] for label, row in manifest["binaries"].items()}
for label, digest in builds.items():
    assert run.sha((directory / label).read_bytes()) == digest
run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
run.F = OUT / "fixtures"
data = dict(binaries=builds, sources={}, batches={}, results={})
for ext in ("bin", "ref"):
    path = run.F / ("varints." + ext)
    digest = run.sha(path.read_bytes())
    assert digest == manifest["sources"][str(path)]
    data["sources"][str(path)] = digest
barrier = Barrier(len(builds))
with ThreadPoolExecutor(len(builds)) as pool:
    jobs = {k: pool.submit(measure, "varints", k, directory, barrier) for k in builds}
    data["results"]["varints"] = {k: job.result()[0] for k, job in jobs.items()}
    rows = {k: job.result()[1] for k, job in jobs.items()}
raw = gzip.compress(json.dumps(rows, separators=(",", ":")).encode(), mtime=0)
data["batches"]["varints"] = run.sha(raw)
(dest / "varints.json.gz").write_bytes(raw)
(dest / "run.json").write_text(json.dumps(data, indent=2) + "\n")
