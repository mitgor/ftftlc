"""Measure resident Apple Silicon processes, alternating order within each round."""

import ctypes
import hashlib
import itertools
import json
import os
import platform
import random
import statistics
import struct
import subprocess as sp
import sys
import zlib
from pathlib import Path

D = Path("build/m4")
SRC = Path("build/codec.c")
CC = {
    "release": "build/ftlc-a64-macos",
    "clang": "/usr/bin/clang",
    "plain": D / "plain",
    "candidate": D / "candidate",
}
H = "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def compile_bench(labels):
    assert sha(SRC) == H
    sp.run(
        [
            "clang",
            "-dynamiclib",
            "-O2",
            "study/apple/counters.c",
            "-o",
            D / "counters.dylib",
        ],
        check=True,
    )
    for k in labels:
        cc = CC.get(k, D / k)
        exe = D / (k + "-run")
        flags = ["-O3", "-Ibuild"]
        sp.run([cc, *flags, "study/apple/driver.c", "-o", exe], check=True)
        with (D / (k + ".asm")).open("wb") as stream:
            sp.run(["otool", "-tv", exe], stdout=stream, check=True)
    return {k: sha(D / (k + "-run")) for k in labels}


def measure(labels, rounds, calls):
    assert calls > 0 and calls % 4 == 0 and rounds >= 2
    get = ctypes.CDLL(str(D / "counters.dylib")).counters

    def read(pid):
        out = (ctypes.c_uint64 * 3)()
        if get(pid, out) or not out[0]:
            raise RuntimeError("native instruction counters unavailable")
        return tuple(out)

    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())[
        "inputs"
    ]
    cases = Path("build/cases.bin").read_bytes()
    assert len(cases) == 16384 and len(ref) == 4
    for i, case in enumerate(ref.values()):
        assert (
            hashlib.sha256(cases[i * 4096 : (i + 1) * 4096]).hexdigest()
            == case["sha256"]
        )
    workers = {}
    results = {k: {"encode": [], "decode": []} for k in labels}

    def batch(k, op, n):
        p = workers[k]
        ins, cycles, pin = read(p.pid)
        p.stdin.write(struct.pack("<II", op, n))
        p.stdin.flush()
        elapsed = struct.unpack("<Q", p.stdout.read(8))[0]
        end, cyc, pend = read(p.pid)
        return [elapsed, end - ins, cyc - cycles, pend - pin]

    try:
        table = None
        for k in labels:
            p = workers[k] = sp.Popen([D / (k + "-run")], stdin=sp.PIPE, stdout=sp.PIPE)
            p.stdin.write(cases)
            p.stdin.flush()
            for j, case in enumerate(ref.values()):
                n = struct.unpack("<I", p.stdout.read(4))[0]
                data = p.stdout.read(n)
                assert hashlib.sha256(data).hexdigest() == case["gzip_sha256"]
                assert zlib.decompress(data, 31) == cases[j * 4096 : (j + 1) * 4096]
            crc = p.stdout.read(1024)
            assert len(crc) == 1024 and (table is None or crc == table)
            table = crc
            for op in (1, 2):
                batch(k, op, calls)
        orders = list(itertools.permutations(labels))
        rng = random.Random(960)
        for i in range(rounds):
            if i % len(orders) == 0:
                rng.shuffle(orders)
            order = orders[i % len(orders)]
            for op in (1, 2) if i % 2 == 0 else (2, 1):
                for k in order if op == 1 else order[::-1]:
                    results[k][["", "encode", "decode"][op]].append(batch(k, op, calls))
        empty = {k: [batch(k, 1, 0) for _ in range(7)] for k in labels}
        for p in workers.values():
            p.stdin.write(bytes(8))
            p.stdin.flush()
            assert p.wait(timeout=5) == 0
    finally:
        for p in workers.values():
            if p.poll() is None:
                p.kill()
                p.wait()
    summary = {}
    for k, d in results.items():
        total = [
            [x + y for x, y in zip(a, b)] for a, b in zip(d["encode"], d["decode"])
        ]
        summary[k] = {}
        for phase, rows in [*d.items(), ("combined", total)]:
            ns, inst, cycles, _ = map(statistics.median, zip(*rows))
            times = [r[0] * 4 / calls for r in rows]
            summary[k][phase] = {
                "ns": ns * 4 / calls,
                "retired": inst * 4 / calls,
                "cycles": cycles * 4 / calls,
                "p_fraction": sum(r[3] for r in rows) / sum(r[1] for r in rows),
                "time_quartiles": statistics.quantiles(times, n=4, method="inclusive"),
            }
        print(k, summary[k], flush=True)
    return {
        "cpu": sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip(),
        "macos": platform.mac_ver()[0],
        "clang": sp.check_output(["clang", "--version"], text=True).splitlines()[0],
        "codec_sha256": sha(SRC),
        "crc_table_sha256": hashlib.sha256(table).hexdigest(),
        "calls_per_phase": calls,
        "rounds": rounds,
        "median_per_four_members": summary,
        "raw_columns": ["ns", "retired", "cycles", "ri_pinstructions"],
        "empty": empty,
        "samples": results,
    }


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    labels = sys.argv[1:] or list(CC)
    binaries = compile_bench(labels)
    result = measure(
        labels, int(os.getenv("ROUNDS", "24")), int(os.getenv("CALLS", "4096"))
    )
    result["binaries"] = binaries
    result["compilers"] = {k: sha(CC.get(k, D / k)) for k in labels}
    result["driver"] = sha("study/apple/driver.c")
    (D / os.getenv("RESULT", "native.json")).write_text(
        json.dumps(result, indent=2) + "\n"
    )
