"""Compare the merged PR #25 worker with the timed worker on Windows."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
from statistics import median
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import probes
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
trace.D = run.D = Path("build/cycles")
trace.WORK = run.D / "instrumented"
trace.WORK.mkdir(exist_ok=True)
manifest = json.loads((run.D / "windows.json").read_text())
binaries = {
    label: run.sha((run.D / (label + ".exe")).read_bytes())
    for label in ("ftftlc", "baseline")
}
assert binaries["ftftlc"] == manifest["binaries"]["ftftlc"]
assert (
    binaries["baseline"]
    == "52a5ad82ce231989d30173af4806f220c81ddd5a20172e93ad6562cf5db0b9a6"
)
standard = run.F
extra_names = list(probes.inputs())
extra = run.F
data = dict(binaries=binaries, sources={}, results={}, trace={})
with ThreadPoolExecutor(2) as pool:
    for i, name in enumerate(("composite", "lookup", "lookup-256", "lookup-896")):
        run.F = extra if name in extra_names else standard
        for ext in (".bin", ".ref"):
            filename = name + ext
            digest = run.sha((run.F / filename).read_bytes())
            if run.F == standard:
                assert digest == manifest["sources"][filename]
            data["sources"][filename] = digest
        labels = reversed(binaries) if i % 2 else binaries
        jobs = {k: pool.submit(run.measure, name, k) for k in labels}
        data["results"][name] = {k: job.result() for k, job in jobs.items()}
        print(name, "verified", flush=True)

for label, digest in binaries.items():
    records = {}
    for name in data["results"]:
        trace.F = run.F = extra if name in extra_names else standard
        pairs = [[trace.count(label, name, n) for n in (32, 288)] for _ in range(3)]
        records[name] = dict(
            totals=pairs, instructions=median((b - a) / 256 for a, b in pairs)
        )
    data["trace"][label] = dict(binary=digest, results=records)
    print(label, "counts verified", flush=True)
(run.D / "blend-control.json").write_text(json.dumps(data, indent=2) + "\n")
