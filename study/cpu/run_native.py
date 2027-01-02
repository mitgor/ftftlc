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

if not __debug__ or not (run.WIN or sys.platform == "darwin"):
    raise RuntimeError("Run on Windows x64 or Apple Silicon with assertions enabled")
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
tune = "-march=native" if run.WIN else "-mcpu=native"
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
if not run.WIN:
    sys.path.insert(0, "benchmarks/apple")
    import batches

    for name in ("batches.py", "measure.py"):
        f = Path("benchmarks/apple") / name
        report["sources"][f.as_posix()] = run.sha(f.read_bytes())
report["sizes"] = {}
report["cpu"] = (
    sp.check_output(
        ["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_Processor).Name"],
        text=True,
    ).strip()
    if run.WIN
    else sp.check_output(["sysctl", "-n", "machdep.cpu.brand_string"], text=True).strip()
)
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
    bins = report["binaries"][label] = {}
    for kind, src in suite.SOURCES.items():
        dest = out / kind / (label + run.EXT)
        dest.parent.mkdir(exist_ok=True)
        include = ["-Ibuild"] if kind == "native" else []
        sp.run([cc, *flags, *include, src, "-o", dest], check=True)
        bins[kind] = run.sha(dest.read_bytes())
        report["sizes"].setdefault(label, {})[kind] = dest.stat().st_size
        (dest.parent / ("job-" + label)).mkdir(exist_ok=True)
with ThreadPoolExecutor(len(labels)) as pool:
    for name, kind in workers.items():
        run.D = out / kind
        if not run.WIN and not args.smoke:
            barrier = Barrier(len(labels))
            jobs = {k: pool.submit(batches.measure, name, k, run.D, barrier) for k in labels}
            report["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
        else:
            jobs = {k: pool.submit(run.measure, name, k) for k in labels}
            report["results"][name] = {k: job.result() for k, job in jobs.items()}
        labels = labels[1:] + labels[:1]
(out / ("smoke.json" if args.smoke else "run.json")).write_text(json.dumps(report, indent=2) + "\n")
