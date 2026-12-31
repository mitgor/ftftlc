"""Measure instructions on the existing heap sensitivity inputs after timing."""

import json
from pathlib import Path
import sys

sys.path.insert(0, "benchmarks/native10")
import run
import trace


def main():
    if not __debug__ or not run.WIN:
        raise RuntimeError("Run on Windows with assertions enabled")
    d = Path("build/cycles")
    trace.D = d
    run.F = trace.F = d / "order"
    trace.WORK = d / "instrumented"
    trace.WORK.mkdir(exist_ok=True)
    records = {}
    manifest = json.loads((d / "windows.json").read_text())
    for label, digest in manifest["binaries"].items():
        assert run.sha((d / (label + ".exe")).read_bytes()) == digest
    for report in ("windows-extra", "probes"):
        timing = json.loads((d / (report + ".json")).read_text())
        assert timing["binaries"] == manifest["binaries"]
        for name, digest in timing["inputs"].items():
            if not name.startswith("heap-"):
                continue
            assert run.sha((run.F / (name + ".bin")).read_bytes()) == digest
            records[name] = {
                label: [
                    [trace.count(label, name, n) for n in (32, 288)] for _ in range(3)
                ]
                for label in timing["binaries"]
            }
            print(name, "verified", flush=True)
    evidence = dict(binaries=manifest["binaries"], totals=records)
    (d / "heap-trace.json").write_text(json.dumps(evidence, indent=2) + "\n")


if __name__ == "__main__":
    main()
