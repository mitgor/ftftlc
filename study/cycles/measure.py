"""Rerun the unmodified ten-task suite against the immediately preceding fork."""

import concurrent.futures
import ctypes
import json
from pathlib import Path
import platform
import shutil
import subprocess as sp
import sys
import os

sys.path.insert(0, "benchmarks/native10")
import run
import argparse

parser = argparse.ArgumentParser()
parser.add_argument("--probe", action="store_true")
parser.add_argument("--names", nargs="+", default=run.NAMES)
parser.add_argument(
    "--labels", nargs="+", default=["ftftlc", "ftlc", "clang", "gcc", "previous"]
)
parser.add_argument("--out", default="windows" if run.WIN else "apple")
args = parser.parse_args()
args.smoke = args.probe
run.args = args
if not __debug__:
    raise RuntimeError("Enable assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
D = Path("build/cycles")
run.D = D
D.mkdir(exist_ok=True, parents=True)
if run.WIN:
    tools = dict(
        ftftlc="./ftftlc.exe",
        ftlc="./ftlc.exe",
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
    tools = dict(
        ftftlc="build/ftftlc",
        ftlc="build/ftlc-a64-macos",
        gcc=shutil.which("gcc-16"),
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
    run.snapshot = ctypes.CDLL(str(D / "counters.dylib")).snapshot
tools["previous"] = str(D / ("before" + run.EXT))
data = dict(
    cpu=cpu,
    os=platform.version() if run.WIN else platform.mac_ver()[0],
    sources={},
    smoke=args.probe,
    serial=False,
    versions={},
    binaries={},
    results={},
)
for file in [
    run.SRC / "worker.c",
    run.SRC / "fluid.c",
    run.SRC / "run.py",
    Path("benchmarks/suite/kernels.c"),
    Path("benchmarks/extended/operations.c"),
    Path("build/codec.c"),
    *sorted(run.F.iterdir()),
]:
    data["sources"][file.name] = run.sha(file.read_bytes())
for label in args.labels:
    cc = tools[label]
    dst = D / (label + run.EXT)
    data["versions"][label] = sp.check_output(
        [cc, "--version"], text=True
    ).splitlines()[0]
    sp.run([cc, "-O3", "-Ibuild", run.SRC / "worker.c", "-o", dst], check=True)
    data["binaries"][label] = run.sha(dst.read_bytes())
with concurrent.futures.ThreadPoolExecutor(len(args.labels)) as pool:
    for i, name in enumerate(args.names):
        shift = i % len(args.labels)
        pending = {
            k: pool.submit(run.measure, name, k)
            for k in args.labels[shift:] + args.labels[:shift]
        }
        data["results"][name] = {k: v.result() for k, v in pending.items()}
        (D / (args.out + ".json")).write_text(json.dumps(data, indent=2) + "\n")
