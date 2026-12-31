"""Sustained, single-worker benchmark on Apple Silicon. Run from repository root."""

from pathlib import Path
import ctypes as ct
import json
import os
import platform
import shutil
import statistics
import struct
import subprocess as sp
import time
import zlib
import sys
from inputs import D, OUT, SOURCE, LABELS, NAMES, fixtures, sha

if not __debug__:
    raise RuntimeError("Enable assertions")
smoke = sys.argv[1:] == ["--smoke"]
if sys.argv[1:] and not smoke:
    raise SystemExit("usage: native_run.py [--smoke]")
D.mkdir(parents=True, exist_ok=True)
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
compilers = dict(
    zip(
        LABELS,
        [
            "build/ftftlc",
            "build/ftlc-a64-macos",
            "/usr/bin/clang",
            shutil.which(os.getenv("GCC", "gcc-16")),
        ],
        strict=True,
    )
)
if (
    not compilers["gcc"]
    or "clang" in sp.check_output([compilers["gcc"], "--version"], text=True).lower()
):
    raise RuntimeError("Set GCC to a GNU compiler")
cases, members = fixtures()
run = {
    "cpu": sp.check_output(
        ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
    ).strip(),
    "macos": platform.mac_ver()[0],
    "sources": {},
    "versions": {},
    "binaries": {},
    "results": {},
}
for file in [
    SOURCE / name for name in ("worker.c", "kernels.c", "counters.c", "inputs.py")
] + [SOURCE / "native_run.py", Path("build/codec.c")]:
    run["sources"][file.name] = sha(file.read_bytes())
for label, cc in compilers.items():
    run["versions"][label] = sp.check_output([cc, "--version"], text=True).splitlines()[
        0
    ]
    sp.run([cc, "-O3", "-Ibuild", SOURCE / "worker.c", "-o", D / label], check=True)
    run["binaries"][label] = sha((D / label).read_bytes())
sp.run(
    [
        "/usr/bin/clang",
        "-O2",
        "-dynamiclib",
        SOURCE / "counters.c",
        "-o",
        D / "counters.dylib",
    ],
    check=True,
)
snapshot = ct.CDLL(str(D / "counters.dylib")).snapshot


def counters(pid):
    a = (ct.c_uint64 * 4)()
    assert snapshot(pid, a) == 0 and a[1]
    return tuple(a)


def measure(name, label):
    data, n, coeff, expected = cases[name]
    total = (
        sum(v["gzip_bytes"] for v in members) if name == "gzip" else len(expected) // 4
    )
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
            assert p.stdout.read(32768)[: len(expected)] == expected, (name, label)
            if name == "gzip":
                for i, member in enumerate(members):
                    payload = p.stdout.read(8192)[: member["gzip_bytes"]]
                    assert (
                        sha(payload) == member["gzip_sha256"]
                        and zlib.decompress(payload, 31)
                        == data[4096 * i : 4096 * (i + 1)]
                    )

        try:
            p.stdin.write(struct.pack("<II", NAMES.index(name), n) + data + coeff)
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

            warm = sample(0.02 if smoke else 3, 100000)
            samples = []
            prev = warm
            for _ in range(1 if smoke else 10):
                prev = sample(0.02 if smoke else 2, prev["cpu_ns"] / prev["iterations"])
                samples.append(prev)
            verify()
            p.stdin.write(bytes(4))
            p.stdin.flush()
            assert p.wait(timeout=5) == 0
        finally:
            if p.poll() is None:
                p.kill()
    print(
        name,
        label,
        round(statistics.median(r["cpu_ns"] / r["iterations"] for r in samples), 2),
        "ns/work unit",
        flush=True,
    )
    return dict(
        warmup=warm,
        samples=samples,
        input_sha256=sha(data + coeff),
        output_sha256=sha(expected),
    )


# Balanced order over the four new workloads. Only one measured process runs at a time.
for name, order in zip(NAMES, ("0132", "1203", "2310", "3021", "2031"), strict=True):
    run["results"][name] = {}
    for idx in order:
        label = LABELS[int(idx)]
        run["results"][name][label] = measure(name, label)
        (D / "progress.json").write_text(json.dumps(run, indent=2) + "\n")
if not smoke:
    shutil.copyfile(D / "progress.json", OUT / "sustained.json")
