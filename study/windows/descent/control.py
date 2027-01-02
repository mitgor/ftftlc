"""Use the same workers for focused comparisons against 0.5.0 or the previous Windows run."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess as sp
import sys
from types import SimpleNamespace

sys.path[:0] = ["benchmarks/native10", "study/cycles"]
import run
import sensitivity

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
root = Path("build/standard")
manifest = json.loads((root / "run.json").read_text())
# "release" is the control worker key in both archives. Verify the
# compiled bytes before timing either version of the worker.
baseline = (
    "study/windows/descent/run.json" if "--leaf" in sys.argv else "study/release05/raw/windows.json"
)
old = json.loads(Path(baseline).read_text())
report = dict(binaries={}, inputs={}, results={})


def time_case(pool, task, names):
    report["inputs"][task] = {
        ext: run.sha((run.F / (task + ext)).read_bytes()) for ext in (".bin", ".ref")
    }
    jobs = {k: pool.submit(run.measure, task, k) for k in names}
    report["results"][task] = {cc: job.result() for cc, job in jobs.items()}
    (root / "control.json").write_text(json.dumps(report, indent=2) + "\n")


with ThreadPoolExecutor(4) as pool:
    for kind, task in (("c", "sad"), ("native", "heapsort")):
        run.D = root / kind
        run.F = root / "fixtures"
        dst = run.D / "release.exe"
        source = "benchmarks/compute/kernels.c" if kind == "c" else "benchmarks/native10/worker.c"
        sp.run(["./before.exe", "-O3", "-Ibuild", source, "-o", dst], check=True)
        hashes = report["binaries"][kind] = {}
        for label in ("release", "ftftlc", "gcc", "clang"):
            digest = run.sha((run.D / (label + ".exe")).read_bytes())
            expected = (
                old["binaries"]["ftftlc"] if label == "release" else manifest["binaries"][label]
            )
            assert digest == expected[kind]
            hashes[label] = digest
        time_case(pool, task, ("release", "ftftlc") if kind == "c" else ("ftftlc", "release"))
    # Reuse the repository's deterministic extra heap inputs, independently
    # from the 15-task comparison. cases() sets run.F to the extra fixtures.
    for name in sensitivity.cases():
        if name.startswith("heap-"):
            time_case(pool, name, ("ftftlc", "release", "clang", "gcc"))
