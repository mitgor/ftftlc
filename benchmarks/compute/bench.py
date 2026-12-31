"""Use the native10 controller without changing the historical ten-task suite."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess as sp
import sys
import time

from fixtures import fixtures

HERE = Path(__file__).parent
D = Path("build/compute")
libc = ctypes.CDLL(None)
sys.path.insert(0, str(HERE.parent / "native10"))
import run


def linux_snapshot(pid, data):
    clock = ctypes.c_int()
    err = libc.clock_getcpuclockid(pid, ctypes.byref(clock))
    if err:
        raise OSError(err, os.strerror(err))
    data[0] = time.clock_gettime_ns(clock.value)
    return 0  # Hardware counters unavailable. Never report these as measurements.


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument("--previous", type=Path, help="compiler for the prior fork")
    parser.add_argument(
        "--labels",
        nargs="+",
        choices=["ftftlc", "ftlc", "clang", "gcc"],
        default=["ftftlc", "ftlc", "clang", "gcc"],
    )
    parser.add_argument(
        "--dotprod", action="store_true", help="target Linux ARM64 with ASIMDDP"
    )
    args = parser.parse_args()
    if (
        not __debug__
        or sys.byteorder != "little"
        or sys.platform not in ("darwin", "linux")
    ):
        parser.error("Use little-endian macOS or Linux with Python assertions enabled")
    apple = sys.platform == "darwin"
    machine = platform.machine()
    if args.dotprod and (
        apple or machine != "aarch64" or not libc.getauxval(16) & (1 << 20)
    ):
        parser.error("--dotprod requires Linux ARM64 with HWCAP_ASIMDDP")
    arch = "a64" if machine in ("arm64", "aarch64") else "x64"
    target = arch + ("-macos" if apple else "-linux")
    compilers = dict(
        ftftlc="build/ftftlc",
        ftlc="build/ftlc-" + target,
        gcc=os.getenv("GCC", "gcc-16" if apple else "gcc"),
        clang="clang",
    )
    labels = args.labels
    if args.previous:
        compilers["previous"] = str(args.previous)
        labels.append("previous")
    if len(set(labels)) != len(labels):
        parser.error("Use unique labels")
    run.args = args
    run.F = D / "fixtures"
    run.F.mkdir(parents=True, exist_ok=True)
    if apple:
        sp.run(
            [
                "clang",
                "-O2",
                "-dynamiclib",
                HERE.parent / "suite/counters.c",
                "-o",
                D / "counters.dylib",
            ],
            check=True,
        )
        run.snapshot = ctypes.CDLL(str(D / "counters.dylib")).snapshot
        cpu = sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip()
    else:
        run.snapshot = linux_snapshot
        cpu = platform.processor() or machine
    flags = ["-O3"] + (["-march=armv8-a+dotprod"] if args.dotprod else [])
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    result = dict(
        cpu=cpu,
        os=platform.platform(),
        flags=flags,
        smoke=args.smoke,
        hardware_counters=apple,
        compilers={},
        sources={},
        binaries={},
        results={},
    )
    for path in [
        HERE / name
        for name in ("kernels.c", "kernels.cpp", "worker.h", "fixtures.py", "bench.py")
    ] + [HERE.parent / "native10/run.py", HERE.parent / "suite/counters.c"]:
        result["sources"][path.name] = run.sha(path.read_bytes())
    for label in labels:
        cc = shutil.which(compilers[label])
        if not cc:
            parser.error("Cannot find " + compilers[label])
        version = sp.check_output([cc, "--version"], text=True).splitlines()[0]
        result["compilers"][label] = dict(
            version=version, sha256=run.sha(Path(cc).read_bytes())
        )
        result["binaries"][label] = {}
        for lang in ("c", "cpp"):
            directory = D / lang
            directory.mkdir(exist_ok=True)
            dst = directory / label
            sp.run([cc, *flags, HERE / ("kernels." + lang), "-o", dst], check=True)
            result["binaries"][label][lang] = run.sha(dst.read_bytes())
    with ThreadPoolExecutor(len(labels)) as pool:
        for i, (name, lang, data, ref) in enumerate(fixtures()):
            run.D = D / lang
            for suffix, blob in [(".bin", data), (".ref", ref)]:
                (run.F / (name + suffix)).write_bytes(blob)
                result["sources"][name + suffix] = run.sha(blob)
            start = i % len(labels)
            jobs = {
                k: pool.submit(run.measure, name, k)
                for k in labels[start:] + labels[:start]
            }
            result["results"][name] = {k: job.result() for k, job in jobs.items()}
            path = D / ("smoke.json" if args.smoke else "run.json")
            path.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
