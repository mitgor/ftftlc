"""Measure the separate foreground-alias case with the standard Apple sampler."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import gzip
import json
from pathlib import Path
import subprocess
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import OUT, measure, run

if not __debug__ or sys.platform != "darwin":
    sys.exit("Run on Apple Silicon with assertions enabled")
manifest = json.loads((OUT / "batches/run.json").read_text())
dest = OUT / "alias"
dest.mkdir(exist_ok=True)
src = Path("study/apple_cursor/inplace.c")
run.F = OUT / "fixtures"
run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
compilers = {"previous": "build/control", "ftftlc": "build/ftftlc"}
data = dict(binaries={}, sources={}, batches={}, results={})
for label, cc in compilers.items():
    assert run.sha(Path(cc).read_bytes()) == manifest["compilers"][label]["sha256"]
    exe = dest / label
    subprocess.run([cc, "-O3", src, "-o", exe], check=True)
    (dest / ("job-" + label)).mkdir(exist_ok=True)
    data["binaries"][label] = run.sha(exe.read_bytes())
for path in [src, Path(__file__).relative_to(Path.cwd()), run.F / "composite.bin", run.F / "composite.ref"]:
    data["sources"][str(path)] = run.sha(path.read_bytes())
barrier = Barrier(len(compilers))
with ThreadPoolExecutor(len(compilers)) as pool:
    jobs = {k: pool.submit(measure, "composite", k, dest, barrier) for k in compilers}
    data["results"]["composite"] = {k: job.result()[0] for k, job in jobs.items()}
    rows = {k: job.result()[1] for k, job in jobs.items()}
raw = gzip.compress(json.dumps(rows, separators=(",", ":")).encode(), mtime=0)
data["batches"]["composite"] = run.sha(raw)
(dest / "composite.json.gz").write_bytes(raw)
(dest / "run.json").write_text(json.dumps(data, indent=2) + "\n")
