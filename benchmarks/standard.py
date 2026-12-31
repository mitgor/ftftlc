"""Run the standard native workloads with the existing verified batch protocol."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
import os
from pathlib import Path
import platform
import shutil
from statistics import median
import subprocess as sp
import sys

# The standalone compute runner also imports native10/run.py and its verifier.
sys.path.insert(0, str(Path(__file__).parent / "compute"))
from fixtures import fixtures
from summary import NAMES as COMPUTE
from report import TITLES
import run

ROOT = Path("benchmarks")
OUT = Path("build/standard")
NAMES = dict(zip(run.NAMES, TITLES, strict=True)) | COMPUTE
SOURCES = {
    "native": ROOT / "native10/worker.c",
    "c": ROOT / "compute/kernels.c",
    "cpp": ROOT / "compute/kernels.cpp",
}


def prepare(names):
    workers = {}
    original = run.F
    run.F = OUT / "fixtures"
    run.F.mkdir(parents=True, exist_ok=True)
    if set(names).intersection(run.NAMES):
        if not run.WIN:
            sp.run([sys.executable, ROOT / "native10/fixtures.py"], check=True)
        for file in [
            "members.json",
            *(n + ext for n in run.NAMES for ext in (".bin", ".ref")),
        ]:
            shutil.copyfile(original / file, run.F / file)
        workers.update(dict.fromkeys(run.NAMES, "native"))
    if set(names).intersection(COMPUTE):
        for name, lang, data, ref in fixtures():
            for suffix, blob in [(".bin", data), (".ref", ref)]:
                (run.F / (name + suffix)).write_bytes(blob)
            workers[name] = lang
    return {name: workers[name] for name in names}


def tools():
    if run.WIN:
        return dict(
            ftftlc="build/ftftlc.exe",
            ftlc="./ftlc.exe",
            clang="llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe",
            gcc="w64devkit/bin/gcc.exe",
        )
    apple = sys.platform == "darwin"
    if apple:
        lib = OUT / "counters.dylib"
        sp.run(
            ["clang", "-O2", "-dynamiclib", ROOT / "suite/counters.c", "-o", lib],
            check=True,
        )
        run.snapshot = ctypes.CDLL(str(lib)).snapshot
    else:
        from bench import linux_snapshot

        run.snapshot = linux_snapshot
    arch = "a64" if platform.machine() in ("arm64", "aarch64") else "x64"
    return dict(
        ftftlc="build/ftftlc",
        ftlc=f"build/ftlc-{arch}-" + ("macos" if apple else "linux"),
        clang="clang",
        gcc=os.getenv("GCC", "gcc-16" if apple else "gcc"),
    )


def table(data):
    labels = list(data["compilers"])
    rows = [
        "# Standard native benchmarks",
        "",
        "Median process CPU time per call in µs at `-O3`.",
        "",
        "| Workload | " + " | ".join(labels) + " |",
        "|---|" + "---:|" * len(labels),
    ]
    for name, items in data["results"].items():
        values = []
        for label in labels:
            samples = items[label]["samples"]
            assert len(samples) == 10 and all(s["cpu_ns"] >= 2e9 for s in samples)
            values.append(median(s["cpu_ns"] / s["repeats"] for s in samples) / 1000)
        rows.append(
            "| " + NAMES[name] + " | " + " | ".join(f"{v:.4f}" for v in values) + " |"
        )
    return "\n".join(rows) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument("--names", nargs="+", choices=NAMES, default=list(NAMES))
    labels = ["ftftlc", "ftlc", "clang", "gcc"]
    parser.add_argument("--labels", nargs="+", choices=labels, default=labels)
    parser.add_argument("--previous", type=Path)
    args = parser.parse_args()
    if not __debug__ or sys.byteorder != "little":
        parser.error("Use little-endian Python with assertions enabled")
    if len(set(args.names)) != len(args.names) or len(set(args.labels)) != len(
        args.labels
    ):
        parser.error("Use unique names and labels")
    OUT.mkdir(parents=True, exist_ok=True)
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    run.args = args
    workers = prepare(args.names)
    compilers = tools()
    if args.previous:
        compilers["previous"] = str(args.previous)
        args.labels.append("previous")
    cpu = platform.processor()
    if sys.platform == "darwin":
        cpu = sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip()
    data = dict(
        cpu=cpu,
        os=platform.platform(),
        flags=["-O3"],
        smoke=args.smoke,
        workers=workers,
        compilers={},
        binaries={},
        sources={},
        results={},
    )
    files = [
        ROOT / "standard.py",
        ROOT / "native10/run.py",
        ROOT / "suite/counters.c",
        ROOT / "compute/bench.py",
    ]
    if "native" in workers.values():
        files.extend(
            [
                ROOT / "native10/fixtures.py",
                ROOT / "native10/fluid.c",
                ROOT / "suite/kernels.c",
                ROOT / "extended/operations.c",
                Path("build/codec.c"),
                run.F / "members.json",
            ]
        )
    if set(workers.values()) - {"native"}:
        files.extend([ROOT / "compute/worker.h", ROOT / "compute/fixtures.py"])
    files.extend(SOURCES[w] for w in set(workers.values()))
    files.extend(run.F / (name + ext) for name in workers for ext in (".bin", ".ref"))
    data["sources"] = {p.as_posix(): run.sha(p.read_bytes()) for p in sorted(files)}
    for label in args.labels:
        cc = shutil.which(compilers[label])
        if not cc:
            parser.error("Cannot find " + compilers[label])
        version = sp.check_output([cc, "--version"], text=True).splitlines()[0]
        if label == "gcc" and "clang" in version.lower():
            parser.error("Set GCC to a GNU compiler")
        data["compilers"][label] = dict(
            version=version, sha256=run.sha(Path(cc).read_bytes())
        )
        data["binaries"][label] = {}
        for worker in sorted(set(workers.values())):
            dst = OUT / worker / (label + run.EXT)
            dst.parent.mkdir(exist_ok=True)
            flags = ["-Ibuild"] if worker == "native" else []
            sp.run([cc, "-O3", *flags, SOURCES[worker], "-o", dst], check=True)
            data["binaries"][label][worker] = run.sha(dst.read_bytes())
    with ThreadPoolExecutor(len(args.labels)) as pool:
        for i, (name, worker) in enumerate(workers.items()):
            run.D = OUT / worker
            start = i % len(args.labels)
            order = args.labels[start:] + args.labels[:start]
            jobs = {k: pool.submit(run.measure, name, k) for k in order}
            data["results"][name] = {k: job.result() for k, job in jobs.items()}
    path = OUT / ("smoke.json" if args.smoke else "run.json")
    path.write_text(json.dumps(data, indent=2) + "\n")
    if not args.smoke:
        report = table(data)
        (OUT / "summary.md").write_text(report)
        print(report)


if __name__ == "__main__":
    main()
