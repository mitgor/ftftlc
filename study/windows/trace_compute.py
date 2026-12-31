"""Count the five additional Windows workloads on the timed C and C++ workers."""

import json
from pathlib import Path
import sys

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
root = Path("build/standard")
manifest = json.loads((root / "run.json").read_text())
assert not manifest["smoke"]
trace.F = run.F = root / "fixtures"
trace.WORK = root / "instrumented"
trace.WORK.mkdir(exist_ok=True)
data = dict(binaries=manifest["binaries"], totals={})
for name, worker in manifest["workers"].items():
    trace.D = root / worker
    (trace.D / "count.dll").write_bytes(Path("build/native10/count.dll").read_bytes())
    for suffix in (".bin", ".ref"):
        path = trace.F / (name + suffix)
        assert run.sha(path.read_bytes()) == manifest["sources"][path.as_posix()]
    totals = data["totals"][name] = {}
    for label, digest in manifest["binaries"].items():
        assert run.sha((trace.D / (label + ".exe")).read_bytes()) == digest[worker]
        totals[label] = [
            [trace.count(label, name, n) for n in (32, 288)] for _ in range(3)
        ]
    print(name, "verified", flush=True)
(root / "compute-trace.json").write_text(json.dumps(data, indent=2) + "\n")
