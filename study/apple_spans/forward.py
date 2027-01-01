"""Measure the separate forward overlap case with the standard Apple sampler."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import gzip
import json
from pathlib import Path
import struct
import subprocess
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/apple")
from batches import OUT, measure, run

if not __debug__ or sys.platform != "darwin":
    sys.exit("Run on Apple Silicon with assertions enabled")
manifest = json.loads((OUT / "batches/run.json").read_text())
dest = OUT / "forward"
dest.mkdir(exist_ok=True)
src = Path("study/apple_spans/forward.c")
# Compute the scalar result in iteration order, including the feedback.
run.F = dest
fixture = (OUT / "fixtures/composite.bin").read_bytes()
assert run.sha(fixture) == manifest["sources"]["build/standard/fixtures/composite.bin"]
(dest / "composite.bin").write_bytes(fixture)
fg = struct.unpack_from("<2048I", fixture, 8)
bg = list(struct.unpack_from("<16I", fixture, 8 + 4 * len(fg)))
for i, x in enumerate(fg):
    a = x >> 24
    value = 0xff000000
    for shift in range(0, 24, 8):
        t = ((x >> shift) & 255) * a + ((bg[i] >> shift) & 255) * (255 - a)
        value |= ((t + 127) // 255) << shift
    bg.append(value)
(dest / "composite.ref").write_bytes(struct.pack("<2048I", *bg[16:]))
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
