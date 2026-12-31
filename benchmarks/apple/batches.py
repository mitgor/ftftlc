"""Measure standard Apple workers, checking P-core residency at batch boundaries."""

import ctypes
import gzip
import json
import platform
import subprocess as sp
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Barrier

from measure import NAMES, OUT, run

DEST = OUT / "batches"
FIELDS = ("repeats", "cpu_ns", "instructions", "cycles", "p_instructions", "wall_ns")
TARGET_NS = 5_000_000
SAMPLE_NS = 2_000_000_000


def on_performance_cores(row):
    return 100 * row[4] >= 99 * row[2]


def combine(rows):
    accepted = [r for r in rows if on_performance_cores(r)]
    assert accepted and accepted[-1] is rows[-1]
    totals = dict(zip(FIELDS, map(sum, zip(*accepted, strict=True)), strict=True))
    assert SAMPLE_NS <= totals["cpu_ns"] < SAMPLE_NS + rows[-1][1]
    return dict(**totals, accepted=len(accepted), attempted=len(rows))


def measure(name, label, directory, barrier):
    cwd = directory / ("job-" + label)
    (cwd / "input.bin").write_bytes((run.F / (name + ".bin")).read_bytes())
    with sp.Popen(
        [(directory / label).resolve()], cwd=cwd, stdin=sp.PIPE, stdout=sp.PIPE
    ) as p:

        def batch(n):
            p.stdin.write(f"{n}\n".encode())
            p.stdin.flush()
            return int(p.stdout.readline())

        def check():
            path = cwd / "output.bin"
            path.unlink(missing_ok=True)
            total = batch(1)
            return total, run.verify(name, total, path.read_bytes())

        try:
            total, error = check()
            repeats = 16
            rows = []
            for interval in range(11):
                # Align the start of each sample across compilers, excluding
                # synchronization and output verification from the counters.
                barrier.wait(timeout=600)
                prev = run.counters(p)
                elapsed = 0
                sample = []
                while elapsed < (SAMPLE_NS if interval else 3_000_000_000):
                    assert batch(repeats) == (total * repeats) & 0xFFFFFFFF
                    now = run.counters(p)
                    row = [repeats, *(a - b for a, b in zip(now, prev, strict=True))]
                    prev = now
                    cpu = row[1]
                    if interval:
                        sample.append(row)
                    if not interval or on_performance_cores(row):
                        elapsed += cpu
                    repeats = max(
                        2, min(repeats * 4, repeats * TARGET_NS // max(1, cpu))
                    )
                if interval:
                    rows.append(sample)
            assert check() == (total, error)
            p.stdin.write(b"0\n")
            p.stdin.flush()
            assert p.wait(timeout=30) == 0
            samples = [combine(s) for s in rows]
            print(
                name,
                label,
                sum(s["accepted"] for s in samples),
                "of",
                sum(map(len, rows)),
                "batches",
                flush=True,
            )
            return {"max_error": error, "samples": samples}, rows
        except BaseException:
            barrier.abort()
            raise
        finally:
            if p.poll() is None:
                p.kill()


def main():
    if not __debug__ or sys.platform != "darwin" or platform.machine() != "arm64":
        sys.exit("Run on Apple Silicon with assertions enabled")
    data = json.loads((OUT / "smoke.json").read_text())
    assert data["smoke"] and data["os"] == platform.platform()
    assert (
        data["cpu"]
        == sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip()
    )
    assert list(data["workers"]) == list(NAMES)
    for path, digest in data["sources"].items():
        assert run.sha(Path(path).read_bytes()) == digest, path
    labels = list(data["compilers"])
    for label in labels:
        for worker in set(data["workers"].values()):
            path = OUT / worker / label
            assert run.sha(path.read_bytes()) == data["binaries"][label][worker], path
    for script in ("measure.py", "batches.py"):
        path = Path("benchmarks/apple") / script
        data["sources"][str(path)] = run.sha(path.read_bytes())
    data.update(smoke=False, results={}, batches={}, fields=FIELDS)
    run.F = OUT / "fixtures"
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    DEST.mkdir(exist_ok=True)
    names = ["q8", *(n for n in NAMES if n != "q8")]
    with ThreadPoolExecutor(len(labels)) as pool:
        for i, name in enumerate(names):
            directory = OUT / data["workers"][name]
            start = i % len(labels)
            order = labels[start:] + labels[:start]
            barrier = Barrier(len(labels))
            print("Starting", name, flush=True)
            jobs = {k: pool.submit(measure, name, k, directory, barrier) for k in order}
            data["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
            rows = {k: job.result()[1] for k, job in jobs.items()}
            raw = gzip.compress(
                json.dumps(rows, separators=(",", ":")).encode(),
                compresslevel=5,
                mtime=0,
            )
            (DEST / (name + ".json.gz")).write_bytes(raw)
            data["batches"][name] = run.sha(raw)
            (DEST / "run.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
