"""Alternate the old and new Q8 executables in ten paired CPU-time intervals."""

import ctypes
import json
from pathlib import Path
import subprocess as sp
import sys
from contextlib import ExitStack

sys.path.insert(0, "benchmarks/native10")
import run

ROOT = Path("build/standard")
LABELS = ["ftftlc", "previous"]


def interval(proc, seconds):
    start = run.counters(proc)
    repeats = 0
    while True:
        send(proc, 50000)
        repeats += 50000
        cpu, inst, cycles, perf, wall = [
            x - y for x, y in zip(run.counters(proc), start)
        ]
        if cpu >= seconds * 10**9:
            return dict(
                repeats=repeats,
                cpu_ns=cpu,
                instructions=inst,
                cycles=cycles,
                p_instructions=perf,
                wall_ns=wall,
            )


def send(proc, n):
    proc.stdin.write(f"{n}\n".encode())
    proc.stdin.flush()
    if int(proc.stdout.readline()) != 256 * n:
        raise RuntimeError("Unexpected Q8 result count")


def check(proc, wd):
    output = wd / "output.bin"
    output.unlink(missing_ok=True)
    send(proc, 1)
    run.verify("q8", 256, output.read_bytes())


def main():
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    manifest = json.loads((ROOT / "run.json").read_text())
    run.snapshot = ctypes.CDLL(str(ROOT / "counters.dylib")).snapshot
    run.F = ROOT / "fixtures"
    data = dict(binaries={}, sources={}, pairs=[])
    for ext in (".bin", ".ref"):
        path = run.F / ("q8" + ext)
        digest = run.sha(path.read_bytes())
        assert digest == manifest["sources"][path.as_posix()]
        data["sources"][path.as_posix()] = digest
    with ExitStack() as stack:
        jobs = {}
        for label in LABELS:
            binary = ROOT / "cpp" / label
            digest = run.sha(binary.read_bytes())
            assert digest == manifest["binaries"][label]["cpp"]
            data["binaries"][label] = digest
            wd = ROOT / ("paired-" + label)
            wd.mkdir(exist_ok=True)
            (wd / "input.bin").write_bytes((run.F / "q8.bin").read_bytes())
            p = stack.enter_context(
                sp.Popen([binary.resolve()], stdin=sp.PIPE, stdout=sp.PIPE, cwd=wd)
            )
            stack.callback(p.kill)
            jobs[label] = p, wd
            check(p, wd)
            interval(p, 3)
        for i in range(10):
            order = LABELS[::-1] if i % 2 else LABELS
            data["pairs"].append({k: interval(jobs[k][0], 2) for k in order})
        for p, wd in jobs.values():
            check(p, wd)
            p.stdin.write(b"0\n")
            p.stdin.flush()
            assert p.wait(timeout=10) == 0
    (ROOT / "pairs.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
