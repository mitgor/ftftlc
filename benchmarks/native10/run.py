"""Run from the root of the checkout, after fixtures.py. Python >= 3.10."""

import argparse
import concurrent.futures
from contextlib import nullcontext
import ctypes as ct
import hashlib
import json
import math
import os
from pathlib import Path
import platform
import shutil
import statistics
import struct
import subprocess as sp
import time
import zlib

D = Path("build/native10")
F = D / "fixtures"
SRC = Path("benchmarks/native10")
NAMES = "decimal histogram fir heapsort gzip composite structural varints lookup fluid".split()
WIN = os.name == "nt"
EXT = ".exe" if WIN else ""


def sha(data):
    return hashlib.sha256(data).hexdigest()


def verify(name, value, buf):
    expected = (F / (name + ".ref")).read_bytes()
    if name == "fluid":
        diff = [
            abs(a - b)
            for a, b in zip(
                struct.unpack("<2304f", expected),
                struct.unpack("<2304f", buf[: len(expected)]),
            )
        ]
        assert all(math.isfinite(x) and x <= 1e-6 for x in diff), max(diff)
        assert abs(sum(struct.unpack("<2304f", buf[: len(expected)])) - 256) < 0.001
        assert value == 2304
        return max(diff)
    assert buf[: len(expected)] == expected, name
    if name == "gzip":
        members = json.loads((F / "members.json").read_text())
        assert value == sum(m["gzip_bytes"] for m in members)
        for i, m in enumerate(members):
            pos = 32768 + i * 8192
            data = buf[pos : pos + m["gzip_bytes"]]
            assert (
                sha(data) == m["gzip_sha256"]
                and zlib.decompress(data, 31) == expected[i * 4096 : i * 4096 + 4096]
            )
    else:
        assert value == len(expected) // 4
    return 0


def counters(p):
    data = (ct.c_uint64 * 4)()
    if WIN:
        h = ct.c_void_p(int(p._handle))
        ptrs = [ct.byref(data, 8 * i) for i in range(4)]
        if not ct.windll.kernel32.GetProcessTimes(
            h, *ptrs
        ) or not ct.windll.kernel32.QueryProcessCycleTime(h, ptrs[0]):
            raise ct.WinError()
        return ((data[2] + data[3]) * 100, 0, data[0], 0, time.perf_counter_ns())
    assert snapshot(p.pid, data) == 0
    return (*data, time.perf_counter_ns())


def measure(name, label, counter_group=None):
    cwd = D / ("job-" + label)
    cwd.mkdir(exist_ok=True)
    (cwd / "input.bin").write_bytes((F / (name + ".bin")).read_bytes())
    with sp.Popen(
        [(D / (label + EXT)).resolve()], cwd=cwd, stdin=sp.PIPE, stdout=sp.PIPE
    ) as p:

        def batch(r):
            p.stdin.write(f"{r}\n".encode())
            p.stdin.flush()
            return int(p.stdout.readline())

        try:

            def check():
                (cwd / "output.bin").unlink(missing_ok=True)
                total = batch(1)
                return total, verify(name, total, (cwd / "output.bin").read_bytes())

            total, error = check()

            def interval(seconds):
                nonlocal repeats
                start = read()
                count = 0
                while True:
                    assert batch(repeats) == (total * repeats) & 0xFFFFFFFF
                    count += repeats
                    cpu, inst, cycles, perf, wall = [
                        x - y for x, y in zip(read(), start)
                    ]
                    repeats = max(
                        2,
                        min(
                            repeats * 4,
                            int(count * min(1e8, seconds * 1e9 - cpu) / max(cpu, 1)),
                        ),
                    )
                    if cpu >= seconds * 1e9:
                        repeats = max(2, int(count * 1e8 / cpu))
                        return dict(
                            repeats=count,
                            cpu_ns=cpu,
                            instructions=inst,
                            cycles=cycles,
                            p_instructions=perf,
                            wall_ns=wall,
                        )

            group = counter_group(p.pid) if counter_group else nullcontext(lambda: counters(p))
            with group as read:
                repeats = 16
                interval(0.03 if args.smoke else 3)
                rows = [
                    interval(0.04 if args.smoke else 2)
                    for _ in range(1 if args.smoke else 10)
                ]
            assert check() == (total, error)
            p.stdin.write(b"0\n")
            p.stdin.flush()
            assert p.wait(timeout=10) == 0
            print(
                name,
                label,
                round(statistics.median(r["cpu_ns"] / r["repeats"] for r in rows), 1),
                round(
                    statistics.median(r["instructions"] / r["repeats"] for r in rows)
                ),
                flush=True,
            )
            return dict(max_error=error, samples=rows)
        finally:
            if p.poll() is None:
                p.kill()


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser()
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument(
        "--labels", nargs="+", default=["ftftlc", "ftlc", "clang", "gcc", "previous"]
    )
    parser.add_argument("--names", nargs="+", default=NAMES)
    parser.add_argument("--serial", action="store_true")
    parser.add_argument("--output", default="run.json")
    args = parser.parse_args()
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    if WIN:
        compilers = dict(
            ftftlc="./ftftlc.exe",
            ftlc="./ftlc.exe",
            previous="./before.exe",
            gcc="w64devkit/bin/gcc.exe",
            clang="llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe",
        )
        cpu = sp.check_output(
            [
                "powershell",
                "-NoProfile",
                "-Command",
                "(Get-CimInstance Win32_Processor).Name",
            ],
            text=True,
        ).strip()
    else:
        compilers = dict(
            ftftlc="build/ftftlc",
            ftlc="build/ftlc-a64-macos",
            previous="build/native10/before",
            gcc=shutil.which(os.getenv("GCC", "gcc-16")),
            clang="/usr/bin/clang",
        )
        cpu = sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip()
        sp.run(
            [
                "clang",
                "-O2",
                "-dynamiclib",
                "benchmarks/suite/counters.c",
                "-o",
                D / "counters.dylib",
            ],
            check=True,
        )
        snapshot = ct.CDLL(str(D / "counters.dylib")).snapshot
    run = dict(
        cpu=cpu,
        os=platform.version() if WIN else platform.mac_ver()[0],
        serial=args.serial,
        smoke=args.smoke,
        versions={},
        binaries={},
        sources={},
        results={},
    )
    for path in [
        SRC / "worker.c",
        SRC / "fluid.c",
        SRC / "run.py",
        Path("benchmarks/suite/kernels.c"),
        Path("benchmarks/extended/operations.c"),
        Path("build/codec.c"),
        *sorted(F.iterdir()),
    ]:
        run["sources"][path.name] = sha(path.read_bytes())
    for label in args.labels:
        cc = compilers[label]
        dst = D / (label + EXT)
        run["versions"][label] = sp.check_output(
            [cc, "--version"], text=True
        ).splitlines()[0]
        sp.run([cc, "-O3", "-Ibuild", SRC / "worker.c", "-o", dst], check=True)
        run["binaries"][label] = sha(dst.read_bytes())
    with concurrent.futures.ThreadPoolExecutor(
        1 if args.serial else len(args.labels)
    ) as pool:
        for i, name in enumerate(args.names):
            labels = (
                args.labels[i % len(args.labels) :]
                + args.labels[: i % len(args.labels)]
            )
            pending = {label: pool.submit(measure, name, label) for label in labels}
            run["results"][name] = {k: v.result() for k, v in pending.items()}
            (D / args.output).write_text(json.dumps(run, indent=2) + "\n")
