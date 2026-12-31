"""Recheck the five byte kernels with AVX2 and BMI2 enabled on Clang and GCC."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import shutil
import subprocess as sp
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")

original = Path("build/standard")
root = Path("build/avx2")
run.args = SimpleNamespace(smoke=False)
trace.F = run.F = original / "fixtures"
trace.WORK = root / "instrumented"
trace.WORK.mkdir(exist_ok=True, parents=True)
plain = json.loads((original / "run.json").read_text())
assert not plain["smoke"] and plain["flags"] == ["-O3"]
assert set(plain["workers"].values()) == {"c", "cpp"}
tools = {
    "clang": "llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe",
    "gcc": "w64devkit/bin/gcc.exe",
}
flags = ["-O3", "-mavx2", "-mbmi2"]
labels = list(plain["compilers"])
data = dict(
    cpu=plain["cpu"],
    os=plain["os"],
    compilers=plain["compilers"],
    sources=plain["sources"],
    workers=plain["workers"],
    flags={k: flags if k in tools else ["-O3"] for k in labels},
    binaries={},
    results={},
    totals={},
)
for file, digest in plain["sources"].items():
    assert run.sha(Path(file).read_bytes()) == digest, file
for label in labels:
    data["binaries"][label] = {}
    for lang in ("c", "cpp"):
        dst = root / lang / (label + ".exe")
        dst.parent.mkdir(exist_ok=True)
        if label in tools:
            cc = tools[label]
            assert run.sha(Path(cc).read_bytes()) == plain["compilers"][label]["sha256"]
            sp.run(
                [cc, *flags, f"benchmarks/compute/kernels.{lang}", "-o", dst],
                check=True,
            )
        else:
            shutil.copyfile(original / lang / dst.name, dst)
            assert run.sha(dst.read_bytes()) == plain["binaries"][label][lang]
        data["binaries"][label][lang] = run.sha(dst.read_bytes())

with ThreadPoolExecutor(len(labels)) as pool:
    for i, (name, lang) in enumerate(plain["workers"].items()):
        run.D = root / lang
        pos = i % len(labels)
        jobs = {
            k: pool.submit(run.measure, name, k) for k in labels[pos:] + labels[:pos]
        }
        data["results"][name] = {k: j.result() for k, j in jobs.items()}

for name, lang in plain["workers"].items():
    trace.D = root / lang
    shutil.copyfile("build/native10/count.dll", trace.D / "count.dll")
    totals = data["totals"][name] = {}
    for label in labels:
        binary = trace.D / (label + ".exe")
        assert run.sha(binary.read_bytes()) == data["binaries"][label][lang]
        totals[label] = [
            [trace.count(label, name, n) for n in (32, 288)] for _ in range(3)
        ]
    print(name, "verified", flush=True)
(root / "avx2.json").write_text(json.dumps(data, indent=2) + "\n")
