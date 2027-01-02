"""Measure small instruction changes separately from the standard traces."""

import json
from pathlib import Path
import sys

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
root = Path("build/standard")
control = json.loads((root / "control.json").read_text())
trace.F = run.F = root / "fixtures"
trace.WORK = root / "long-trace"
trace.WORK.mkdir(exist_ok=True)
data = {}
# Keep the digit count fixed and amortize process startup across more calls.
for task, kind, low, high in [
    ("sad", "c", 10000, 75536),
    ("heapsort", "native", 1000, 3048),
]:
    trace.D = root / kind
    for ext in (".bin", ".ref"):
        assert run.sha((trace.F / (task + ext)).read_bytes()) == control["inputs"][task][ext]
    entry = data[task] = dict(calls=[low, high], binaries={}, totals={})
    labels = ["release", "ftftlc"]
    for label in labels:
        digest = run.sha((trace.D / (label + ".exe")).read_bytes())
        assert digest == control["binaries"][kind][label]
        entry["binaries"][label] = digest
        entry["totals"][label] = []
    for _ in range(5):
        for label in labels:
            pair = [trace.count(label, task, n) for n in (low, high)]
            entry["totals"][label].append(pair)
            print(task, label, (pair[1] - pair[0]) / (high - low), flush=True)
        labels.reverse()
(root / "long-trace.json").write_text(json.dumps(data, indent=2) + "\n")
