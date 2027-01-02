"""Run five builds on the unchanged standard workers. Invoke from the repo root."""

from concurrent.futures import ThreadPoolExecutor
import argparse
from threading import Barrier
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess as sp
import sys

sys.path.insert(0, "benchmarks")
import standard as suite
from standard import run

apple = sys.platform == "darwin"
linux = sys.platform == "linux" and platform.machine() == "x86_64"
counter_group = None
if linux:
    from linux_perf import counters as counter_group

if not __debug__ or not (run.WIN or apple or linux):
    raise RuntimeError("Run on Windows x64, Linux x64 or Apple Silicon with assertions enabled")
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--smoke", action="store_true")
args = run.args = parser.parse_args()
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
out = suite.OUT = Path("build/cpu")
out.mkdir(parents=True, exist_ok=True)
workers = suite.prepare(suite.NAMES)
run.F = out / "fixtures"
tools = suite.tools()
tools["default"] = tools["ftftlc"]
if linux:
    tools["clang"] = os.environ.get("CLANG", "clang")
tune = "-mcpu=native" if apple else "-march=native"
labels = ["default", "ftftlc", "ftlc", "clang", "gcc"]
report = dict(
    os=platform.platform(),
    smoke=args.smoke,
    workers=workers,
    sources={},
    compilers={},
    binaries={},
    results={},
)
report["profile"] = json.loads(sp.check_output([tools["ftftlc"], "--detect-cpu"]))
files = [
    *suite.SOURCES.values(),
    Path("build/codec.c"),
    Path("benchmarks/standard.py"),
    Path("benchmarks/native10/run.py"),
    Path("benchmarks/compute/worker.h"),
    Path("benchmarks/suite/kernels.c"),
    Path("benchmarks/extended/operations.c"),
    Path("benchmarks/native10/fluid.c"),
    *sorted(run.F.glob("*.bin")),
    *sorted(run.F.glob("*.ref")),
]
for file in files:
    report["sources"][file.as_posix()] = run.sha(file.read_bytes())
if apple:
    sys.path.insert(0, "benchmarks/apple")
    import batches

    for name in ("batches.py", "measure.py"):
        f = Path("benchmarks/apple") / name
        report["sources"][f.as_posix()] = run.sha(f.read_bytes())
report["sizes"] = {}
if linux:
    report["cpu"] = next(
        line.split(":", 1)[1].strip()
        for line in Path("/proc/cpuinfo").read_text().splitlines()
        if line.startswith("model name")
    )
    report["sources"]["study/cpu/linux_perf.py"] = run.sha(
        Path("study/cpu/linux_perf.py").read_bytes()
    )
else:
    command = (
        ["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_Processor).Name"]
        if run.WIN
        else ["sysctl", "-n", "machdep.cpu.brand_string"]
    )
    report["cpu"] = sp.check_output(command, text=True).strip()
for label in labels:
    cc = shutil.which(tools[label])
    flags = ["-O3"]
    if label != "default":
        flags.append("-lockcputype" if label == "ftftlc" else tune)
    version = sp.check_output([cc, "--version"], text=True).splitlines()[0]
    print(label, version, flags, flush=True)
    report["compilers"][label] = dict(
        version=version, sha256=run.sha(Path(cc).read_bytes()), flags=flags
    )
    target = []
    if linux and label in ("clang", "gcc") and os.getenv("FTFTLC_SYSROOT"):
        target = ["--sysroot=" + os.environ["FTFTLC_SYSROOT"], "-L/usr/lib/x86_64-linux-gnu"]
        report["compilers"][label]["link_flags"] = target
    bins = report["binaries"][label] = {}
    for kind, src in suite.SOURCES.items():
        dest = out / kind / (label + run.EXT)
        dest.parent.mkdir(exist_ok=True)
        include = ["-Ibuild"] if kind == "native" else []
        sp.run([cc, *flags, *target, *include, src, "-o", dest], check=True)
        bins[kind] = run.sha(dest.read_bytes())
        report["sizes"].setdefault(label, {})[kind] = dest.stat().st_size
        (dest.parent / ("job-" + label)).mkdir(exist_ok=True)
with ThreadPoolExecutor(len(labels)) as pool:
    for name, kind in workers.items():
        run.D = out / kind
        if apple and not args.smoke:
            barrier = Barrier(len(labels))
            jobs = {k: pool.submit(batches.measure, name, k, run.D, barrier) for k in labels}
            report["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
        else:
            jobs = {k: pool.submit(run.measure, name, k, counter_group) for k in labels}
            report["results"][name] = {k: job.result() for k, job in jobs.items()}
        labels = labels[1:] + labels[:1]
(out / ("smoke.json" if args.smoke else "run.json")).write_text(json.dumps(report, indent=2) + "\n")
