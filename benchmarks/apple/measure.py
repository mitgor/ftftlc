"""Time the freshly smoke-tested standard workers on Apple performance cores."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
from pathlib import Path
import platform
import subprocess
import sys
from types import SimpleNamespace

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from standard import NAMES, OUT, run


def qualified(rounds, label):
    return [
        s
        for group in rounds
        for s in group[label]["samples"]
        if 0 < 99 * s["instructions"] <= 100 * s["p_instructions"] <= 100 * s["instructions"]
    ]


def main():
    if not __debug__ or sys.platform != "darwin" or platform.machine() != "arm64":
        sys.exit("Run on Apple Silicon with assertions enabled")
    data = json.loads((OUT / "smoke.json").read_text())
    assert data["smoke"] and data["os"] == platform.platform()
    assert data["cpu"] == subprocess.check_output(
        ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
    ).strip()
    assert list(data["workers"]) == list(NAMES)
    for path, digest in data["sources"].items():
        assert run.sha(Path(path).read_bytes()) == digest, path
    labels = list(data["compilers"])
    for label in labels:
        for worker in set(data["workers"].values()):
            path = OUT / worker / label
            assert run.sha(path.read_bytes()) == data["binaries"][label][worker], path
    data["sources"]["benchmarks/apple/measure.py"] = run.sha(Path(__file__).read_bytes())
    del data["results"]
    data.update(smoke=False, rounds={})
    run.args = SimpleNamespace(smoke=False)
    run.F = OUT / "fixtures"
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    path = OUT / "performance.json"
    with ThreadPoolExecutor(len(labels)) as pool:
        for i, (name, worker) in enumerate(data["workers"].items()):
            run.D = OUT / worker
            rounds = data["rounds"][name] = []
            # Repeat all compilers under concurrent load. Never select by time.
            for attempt in range(10):
                start = (i + attempt) % len(labels)
                order = labels[start:] + labels[:start]
                jobs = {k: pool.submit(run.measure, name, k) for k in order}
                rounds.append({k: job.result() for k, job in jobs.items()})
                path.write_text(json.dumps(data, indent=2) + "\n")
                counts = [len(qualified(rounds, k)) for k in labels]
                print(name, "qualifying intervals", counts, flush=True)
                if min(counts) >= 10:
                    break
            else:
                sys.exit("Insufficient P-core residency for " + name)


if __name__ == "__main__":
    main()
