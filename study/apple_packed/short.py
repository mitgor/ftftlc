"""Measure the separate 1–15 block regression test on two Apple drivers."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
import os
from pathlib import Path
import subprocess as sp
import sys
from threading import Barrier

sys.path.insert(0, "benchmarks/native10")
import run

source = Path("study/apple_packed/short.c")
out = Path("build/short-dots")
sync = Barrier(2)


def measure(exe):
    with sp.Popen([exe], stdin=sp.PIPE, stdout=sp.PIPE) as p:
        try:

            def interval(seconds):
                sync.wait(timeout=600)
                repeats = 0
                start = run.counters(p)
                while True:
                    p.stdin.write(b"20000\n")
                    p.stdin.flush()
                    assert int(p.stdout.readline()) == 120 * 20000
                    repeats += 20000
                    cpu, inst, cycles, perf, wall = [
                        x - y for x, y in zip(run.counters(p), start)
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

            interval(3)
            rows = [interval(2) for _ in range(10)]
            p.stdin.write(b"0\n")
            p.stdin.flush()
            assert p.wait(timeout=10) == 0
            return rows
        except BaseException:
            sync.abort()
            p.kill()
            raise


if __name__ == "__main__":
    if not __debug__ or sys.platform != "darwin" or len(sys.argv) != 3:
        sys.exit("Run on Apple Silicon with previous and new compiler paths")
    out.mkdir(exist_ok=True, parents=True)
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    run.snapshot = ctypes.CDLL("build/standard/counters.dylib").snapshot
    data = dict(
        source=run.sha(source.read_bytes()), drivers={}, binaries={}, results={}
    )
    for label, driver in zip(("previous", "ftftlc"), sys.argv[1:]):
        exe = out / label
        sp.run([driver, "-O3", source, "-o", exe], check=True)
        data["drivers"][label] = run.sha(Path(driver).read_bytes())
        data["binaries"][label] = run.sha(exe.read_bytes())
    with ThreadPoolExecutor(2) as pool:
        jobs = {k: pool.submit(measure, out / k) for k in data["drivers"]}
        data["results"] = {k: j.result() for k, j in jobs.items()}
    (out / "short.json").write_text(json.dumps(data, indent=2) + "\n")
