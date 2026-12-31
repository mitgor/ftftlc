"""Time the previous and current Windows workers together on identical inputs."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
run.D = Path("build/cycles")
manifest = json.loads((run.D / "windows.json").read_text())
binaries = {
    label: run.sha((run.D / (label + ".exe")).read_bytes())
    for label in ("ftftlc", "baseline")
}
assert binaries["ftftlc"] == manifest["binaries"]["ftftlc"]
assert (
    binaries["baseline"]
    == "968d23c3879286ae6286ebbdaffe48fd4162c31739e59faf3d4abfc1b15be3dc"
)
data = dict(binaries=binaries, inputs={}, results={})
with ThreadPoolExecutor(2) as pool:
    for i, name in enumerate(("lookup", "decimal")):
        filename = name + ".bin"
        digest = run.sha((run.F / filename).read_bytes())
        assert digest == manifest["sources"][filename]
        data["inputs"][name] = digest
        labels = reversed(binaries) if i else binaries
        jobs = {k: pool.submit(run.measure, name, k) for k in labels}
        data["results"][name] = {k: job.result() for k, job in jobs.items()}
        print(name, "verified", flush=True)
(run.D / "control.json").write_text(json.dumps(data, indent=2) + "\n")
