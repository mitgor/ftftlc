"""Recheck heapsort on the same binaries after the noisy four-way repeat."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run

if not __debug__ or not run.WIN:
    sys.exit("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
run.D = Path("build/cycles")
manifest = json.loads((run.D / "windows.json").read_text())
for label, digest in manifest["binaries"].items():
    assert run.sha((run.D / (label + run.EXT)).read_bytes()) == digest
for filename in ("heapsort.bin", "heapsort.ref"):
    assert run.sha((run.F / filename).read_bytes()) == manifest["sources"][filename]
with ThreadPoolExecutor(4) as pool:
    jobs = {cc: pool.submit(run.measure, "heapsort", cc) for cc in manifest["results"]["heapsort"]}
    results = {cc: job.result() for cc, job in jobs.items()}
data = dict(binaries=manifest["binaries"], results={"heapsort": results})
(run.D / "heapsort-check.json").write_text(json.dumps(data, indent=2) + "\n")
