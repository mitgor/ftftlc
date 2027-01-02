"""Repeat the full x64 timing pass on the same executables and fixtures."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import sys
from types import SimpleNamespace

sys.path[:0] = ["benchmarks/native10", "study/cpu"]
import run

if not __debug__ or not (run.WIN or sys.platform == "linux"):
    raise RuntimeError("Run on Windows or Linux x64 with assertions enabled")
counter_group = None
if not run.WIN:
    from linux_perf import counters as counter_group
run.args = SimpleNamespace(smoke=False)
root = Path("build/cpu")
run.F = root / "fixtures"
report = json.loads((root / "run.json").read_text())
assert not report["smoke"]
for source, digest in report["sources"].items():
    assert run.sha(Path(source).read_bytes()) == digest, source
labels = list(report["binaries"])
with ThreadPoolExecutor(len(labels)) as pool:
    for name, kind in report["workers"].items():
        run.D = root / kind
        for label in labels:
            exe = run.D / (label + run.EXT)
            assert run.sha(exe.read_bytes()) == report["binaries"][label][kind]
        jobs = {k: pool.submit(run.measure, name, k, counter_group) for k in labels}
        report["results"][name] = {k: job.result() for k, job in jobs.items()}
        labels = labels[1:] + labels[:1]
(root / "repeat.json").write_text(json.dumps(report, indent=2) + "\n")
