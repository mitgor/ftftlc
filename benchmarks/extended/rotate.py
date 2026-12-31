"""Interleave server workload samples across compilers to limit frequency drift."""

import ctypes as ct
import hashlib
import json
import struct
import subprocess as sp
import time
from cases import D, OUT, LABELS, NAMES, fixtures

if not __debug__:
    raise RuntimeError("Enable assertions")


def sha(data):
    return hashlib.sha256(data).hexdigest()


cases = fixtures()
run = json.loads((OUT / "sustained.json").read_text())
for label in LABELS:
    assert run["binaries"][label] == sha((D / label).read_bytes())
snapshot = ct.CDLL(str(D / "counters.dylib")).snapshot


def counters(pid):
    a = (ct.c_uint64 * 4)()
    assert snapshot(pid, a) == 0 and a[1]
    return tuple(a)


def measure(name, label):
    data, n, expected = cases[name]
    total = len(expected) // 4
    with sp.Popen([D / label], stdin=sp.PIPE, stdout=sp.PIPE) as p:

        def batch(repeats):
            p.stdin.write(struct.pack("<I", repeats))
            p.stdin.flush()
            assert (
                struct.unpack("<I", p.stdout.read(4))[0]
                == (repeats * total) & 0xFFFFFFFF
            )

        def verify():
            batch(1)
            assert p.stdout.read(32768) == expected.ljust(32768, b"\0"), (name, label)

        try:
            p.stdin.write(struct.pack("<II", NAMES.index(name), n) + data)
            verify()

            def sample(seconds, estimate):
                start = counters(p.pid)
                t0 = time.monotonic_ns()
                used = iterations = 0
                while used < seconds * 1e9:
                    chunk = max(
                        2,
                        min(1_000_000, int(min(2e8, seconds * 1e9 - used) / estimate)),
                    )
                    batch(chunk)
                    iterations += chunk
                    end = counters(p.pid)
                    used = end[0] - start[0]
                    if used > 0:
                        estimate = used / iterations
                wall = time.monotonic_ns() - t0
                cpu, ins, cycles, p_ins = [b - a for a, b in zip(start, end)]
                assert 0 < cpu <= wall * 1.03 and ins > 0 and cycles > 0
                return dict(
                    iterations=iterations,
                    cpu_ns=cpu,
                    wall_ns=wall,
                    instructions=ins,
                    cycles=cycles,
                    p_instructions=p_ins,
                )

            prev = sample(3, 100000)
            yield prev
            for _ in range(10):
                prev = sample(2, prev["cpu_ns"] / prev["iterations"])
                yield prev
            verify()
            p.stdin.write(bytes(4))
            p.stdin.flush()
            assert p.wait(timeout=5) == 0
        finally:
            if p.poll() is None:
                p.kill()


result = {"binaries": run["binaries"], "results": {}}
for name in ("varints", "lookup"):
    data, n, expected = cases[name]
    rows = result["results"][name] = {}
    workers = [measure(name, label) for label in LABELS]
    try:
        for i, label in enumerate(LABELS):
            rows[label] = {
                "warmup": next(workers[i]),
                "samples": [],
                "input_sha256": sha(data),
                "output_sha256": sha(expected),
            }
        for round_id in range(10):
            # One running worker. Rotate first position and balance neighbours.
            for index in ("0132", "1203", "2310", "3021")[round_id % 4]:
                i = int(index)
                rows[LABELS[i]]["samples"].append(next(workers[i]))
            print(name, round_id + 1, flush=True)
        for worker in workers:
            assert next(worker, None) is None
    finally:
        for worker in workers:
            worker.close()
    (D / "rotating.json").write_text(json.dumps(result, indent=2) + "\n")
(OUT / "rotating.json").write_text(json.dumps(result, indent=2) + "\n")
