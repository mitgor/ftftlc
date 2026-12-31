"""Measure two saved native workers together, or audit the committed comparison."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
from pathlib import Path
import shutil
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import report
import run

BASE = "0c2838f831a0bff57dc4a9e226bfb4499f529482ae90e9764a265e488dba095f"
TASKS = ("heapsort", "structural", "gzip")
LABELS = ("baseline", "current")
D = Path("build/apple-next")


def measure():
    D.mkdir(parents=True, exist_ok=True)
    shutil.copy2("build/cycles/ftftlc", D / "current")
    run.D = D
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL("build/cycles/counters.dylib").snapshot
    paired = dict(
        binaries={k: run.sha((D / k).read_bytes()) for k in LABELS},
        results={},
    )
    with ThreadPoolExecutor(2) as pool:
        for i, name in enumerate(TASKS):
            labels = LABELS if i % 2 == 0 else reversed(LABELS)
            jobs = {k: pool.submit(run.measure, name, k) for k in labels}
            paired["results"][name] = {k: v.result() for k, v in jobs.items()}
            (D / "paired.json").write_text(json.dumps(paired, indent=2) + "\n")
    return paired


def audit(paired):
    # Pin the tested worker from PR #3 as the live four-compiler report moves on.
    assert paired["binaries"] == dict(
        baseline=BASE,
        current="5c2811006169acca4b91e939f956dd70d1f85c054aeb079f22e5c2aa1393551d",
    )
    assert set(paired["results"]) == set(TASKS)
    for name in TASKS:
        assert set(paired["results"][name]) == set(LABELS)
        summarize(name, paired)


def summarize(name, paired):
    a, b = [report.summarize(paired, name, k) for k in LABELS]
    for key in (
        "cpu_us",
        "cycles",
        "instructions",
        "scheduled_pct",
        "p_instructions_pct",
    ):
        print(
            f"{name} {key} {a[key]:,.3f} → {b[key]:,.3f} ({100*(b[key]/a[key]-1):+.2f}%)"
        )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    if sys.argv[1:] == ["--run"]:
        paired = measure()
        for name in TASKS:
            summarize(name, paired)
    elif len(sys.argv) == 1:
        audit(json.loads(Path(__file__).with_name("paired.json").read_text()))
    else:
        sys.exit("Usage: python3 study/apple_scan/compare.py [--run]")
