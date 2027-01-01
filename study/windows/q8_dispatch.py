"""Measure AVX2 fallback and both widths of VNNI on the unchanged Q8 worker."""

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
    sys.exit("Run on Windows x64 with AVX-VNNI, AVX-512 VNNI and assertions enabled")

base = Path("build/standard")
root = Path("build/q8-dispatch")
plain = json.loads((base / "run.json").read_text())
assert not plain["smoke"] and plain["flags"] == ["-O3"]
trace.F = run.F = base / "fixtures"
trace.D = run.D = root
trace.WORK = root / "instrumented"
trace.WORK.mkdir(exist_ok=True, parents=True)
run.args = SimpleNamespace(smoke=False)
flags = [
    "-O3", "-mavx2", "-mbmi2", "-mavxvnni",
    "-mavx512f", "-mavx512bw", "-mavx512vl", "-mavx512vnni",
]
tools = {
    "vex": Path("build/ftftlc.exe"),
    "fallback": Path("build/ftftlc.exe"),
    "clang": Path("llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe"),
    "gcc": Path("w64devkit/bin/gcc.exe"),
}
data = dict(
    cpu=plain["cpu"],
    os=plain["os"],
    sources=plain["sources"],
    compilers=plain["compilers"],
    flags=dict(
        ftftlc=["-O3"],
        vex=["-O3", "-mno-avx512f"],
        fallback=["-O3", "-mno-avxvnni"],
        clang=flags,
        gcc=flags,
    ),
    binaries={},
    results={},
    totals={},
)
for path, digest in data["sources"].items():
    assert run.sha(Path(path).read_bytes()) == digest, path
for label, opts in data["flags"].items():
    dst = root / (label + ".exe")
    if label == "ftftlc":
        shutil.copyfile(base / "cpp" / dst.name, dst)
        assert run.sha(dst.read_bytes()) == plain["binaries"][label]["cpp"]
    else:
        cc = tools[label]
        key = "ftftlc" if label in ("vex", "fallback") else label
        assert run.sha(cc.read_bytes()) == plain["compilers"][key]["sha256"]
        sp.run([cc, *opts, "benchmarks/compute/kernels.cpp", "-o", dst], check=True)
    data["binaries"][label] = run.sha(dst.read_bytes())

with ThreadPoolExecutor(len(data["flags"])) as pool:
    jobs = {k: pool.submit(run.measure, "q8", k) for k in data["flags"]}
    data["results"]["q8"] = {k: j.result() for k, j in jobs.items()}
shutil.copyfile("build/native10/count.dll", root / "count.dll")
for k, digest in data["binaries"].items():
    assert run.sha((root / (k + ".exe")).read_bytes()) == digest
    data["totals"][k] = [[trace.count(k, "q8", n) for n in (32, 288)] for _ in range(3)]
(root / "q8-dispatch.json").write_text(json.dumps(data, indent=2) + "\n")
