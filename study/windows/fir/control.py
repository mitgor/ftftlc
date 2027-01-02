"""Recheck the previous locked worker and permute the original varint values."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess as sp
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run
import order

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
root = Path("build/cpu")
run.F = root / "fixtures"
run.D = root / "native"
old = json.loads(Path("study/cpu/raw/windows.json").read_text())
new = json.loads((root / "run.json").read_text())
assert old["sources"] == new["sources"]
sp.run(
    [
        "./before.exe",
        "-O3",
        "-lockcputype",
        "-Ibuild",
        "benchmarks/native10/worker.c",
        "-o",
        run.D / "previous.exe",
    ],
    check=True,
)
report = dict(binaries={}, inputs={}, results={})
labels = ["previous", "ftftlc", "clang", "gcc"]
for label in labels:
    digest = run.sha((run.D / (label + ".exe")).read_bytes())
    expected = old["binaries"]["ftftlc"] if label == "previous" else new["binaries"][label]
    assert digest == expected["native"], label
    report["binaries"][label] = digest


def cases():
    yield "fir", labels[:2]
    yield "varints", labels[1::-1]
    for name in order.prepare():
        if name.startswith("varints-"):
            yield name, labels


with ThreadPoolExecutor(4) as pool:
    for name, builds in cases():
        report["inputs"][name] = {
            ext: run.sha((run.F / (name + ext)).read_bytes()) for ext in (".bin", ".ref")
        }
        jobs = {k: pool.submit(run.measure, name, k) for k in builds}
        report["results"][name] = {k: job.result() for k, job in jobs.items()}
        (root / "control.json").write_text(json.dumps(report, indent=2) + "\n")
