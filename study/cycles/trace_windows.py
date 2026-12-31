"""Reuse the unchanged DynamoRIO counter and worker checks with this run's binaries."""

import sys
import json
from pathlib import Path
from statistics import median

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if __name__ == "__main__":
    if not __debug__ or not run.WIN:
        raise RuntimeError("Run on Windows with assertions")
    d = Path("build/cycles")
    # count.dll stays in the original suite's working directory.
    original_count = run.D / "count.dll"
    (d / "count.dll").write_bytes(original_count.read_bytes())
    trace.D = d
    trace.WORK = d / "instrumented"
    trace.WORK.mkdir(exist_ok=True)
    evidence = {}
    manifest = json.loads((d / "windows.json").read_text())
    for label, digest in manifest["binaries"].items():
        assert run.sha((d / (label + ".exe")).read_bytes()) == digest
        records = {}
        for name in run.NAMES:
            pairs = [[trace.count(label, name, n) for n in (32, 288)] for _ in range(3)]
            records[name] = dict(
                totals=pairs, instructions=median((b - a) / 256 for a, b in pairs)
            )
        evidence[label] = dict(binary=digest, results=records)
        (d / "trace.json").write_text(json.dumps(evidence, indent=2) + "\n")
        print(label, "verified", flush=True)
