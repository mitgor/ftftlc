"""Repeat the two variable NGINX measurements on the same pair of executables."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
root = Path("build/standard")
manifest = json.loads((root / "byte-control.json").read_text())
run.args = SimpleNamespace(smoke=False)
run.F = root / "fixtures"
run.D = root / "c"
labels = ["previous", "ftftlc"]
data = dict(binaries={}, sources={}, results={})
for label in labels:
    digest = run.sha((run.D / (label + ".exe")).read_bytes())
    assert digest == manifest["binaries"][label]["c"]
    data["binaries"][label] = digest

with ThreadPoolExecutor(2) as pool:
    for name in ("nginx_hash", "nginx_escape"):
        for suffix in (".bin", ".ref"):
            path = run.F / (name + suffix)
            digest = run.sha(path.read_bytes())
            assert digest == manifest["sources"][path.as_posix()]
            data["sources"][path.as_posix()] = digest
        jobs = {k: pool.submit(run.measure, name, k) for k in labels}
        data["results"][name] = {k: job.result() for k, job in jobs.items()}
        labels.reverse()
(root / "nginx-repeat.json").write_text(json.dumps(data, indent=2) + "\n")
