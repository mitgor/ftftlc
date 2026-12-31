"""Recheck the standard tasks and two table densities with the same binaries."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
from pathlib import Path
import sys
from types import SimpleNamespace

sys.path[:0] = ["benchmarks/native10", "study/windows"]
import probes
import report
import run

BASE = "5c2811006169acca4b91e939f956dd70d1f85c054aeb079f22e5c2aa1393551d"
NAMES = ["lookup", "decimal", "lookup-256", "lookup-896"]
LABELS = ["baseline", "ftftlc", "clang"]
D = Path("build/cycles")
RESULTS = Path("study/windows/results")


def read(path):
    return json.loads(path.read_text())


def input_hashes(apple):
    extra = read(RESULTS / "probes.json")["inputs"]
    return {
        name: extra[name] if name in extra else apple["sources"][name + ".bin"]
        for name in NAMES
    }


def workers(apple):
    builds = apple["binaries"]
    return dict(baseline=BASE, ftftlc=builds["ftftlc"], clang=builds["clang"])


def measure():
    apple = read(D / "apple-probe.json")
    assert len(apple["results"]) == 10 and not apple["smoke"]
    hashes = input_hashes(apple)
    run.D = D
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL(str(D / "counters.dylib")).snapshot
    builds = {k: run.sha((D / k).read_bytes()) for k in LABELS}
    assert builds == workers(apple)
    data = dict(binaries=builds, inputs={}, results={})
    with ThreadPoolExecutor(len(LABELS)) as pool:
        for i, name in enumerate(NAMES):
            if i == 2:
                # The Windows generator switches run.F to the separate order directory.
                list(probes.inputs())
            actual = run.sha((run.F / (name + ".bin")).read_bytes())
            assert actual == hashes[name]
            data["inputs"][name] = actual
            start = i % len(LABELS)
            labels = LABELS[start:] + LABELS[:start]
            jobs = {k: pool.submit(run.measure, name, k) for k in labels}
            data["results"][name] = {k: v.result() for k, v in jobs.items()}
            (D / "control.json").write_text(json.dumps(data, indent=2) + "\n")


def audit():
    apple = read(RESULTS / "apple.json")
    data = read(Path(__file__).with_name("control.json"))
    assert data["binaries"] == workers(apple)
    assert data["inputs"] == input_hashes(apple)
    assert set(data["results"]) == set(NAMES)
    for name in NAMES:
        assert set(data["results"][name]) == set(LABELS)
        metrics = [report.summarize(data, name, k) for k in LABELS]
        for key in ("cpu_us", "cycles", "instructions"):
            base, new, clang = [r[key] for r in metrics]
            print(
                f"{name} {key} {base:,.3f} → {new:,.3f} ({100*(new/base-1):+.2f}%), "
                f"Clang {clang:,.3f} ({100*(new/clang-1):+.2f}% vs Clang)"
            )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    if sys.argv[1:] == ["--run"]:
        measure()
    elif len(sys.argv) == 1:
        audit()
    else:
        sys.exit("Usage: python3 study/apple_probe/compare.py [--run]")
