"""Compare the selected wide loops against Zen 5 code and forced AVX2."""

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
    sys.exit("Run on Windows x64 Zen 5 with assertions enabled")

base = Path("build/standard")
root = Path("build/zen5")
plain = json.loads((base / "run.json").read_text())
assert not plain["smoke"] and plain["flags"] == ["-O3"]
trace.F = run.F = base / "fixtures"
trace.WORK = root / "instrumented"
trace.WORK.mkdir(exist_ok=True, parents=True)
run.args = SimpleNamespace(smoke=False)
tools = {
    "fallback": Path("build/ftftlc.exe"),
    "clang": Path("llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe"),
    "gcc": Path("w64devkit/bin/gcc.exe"),
}
data = {k: plain[k] for k in ("cpu", "os", "compilers", "sources")}
data.update(
    flags=dict(ftftlc=["-O3"], fallback=["-O3", "-mno-avxvnni"], ftlc=["-O3"],
               clang=["-O3", "-march=znver5"], gcc=["-O3", "-march=znver5"]),
    workers={n: plain["workers"][n] for n in ("q8", "sobel", "nginx_escape")},
    binaries={}, results={}, totals={},
)
for path, digest in data["sources"].items():
    assert run.sha(Path(path).read_bytes()) == digest, path
for label, flags in data["flags"].items():
    data["binaries"][label] = {}
    for lang in ("c", "cpp"):
        dst = root / lang / (label + ".exe")
        dst.parent.mkdir(exist_ok=True)
        if label in tools:
            cc = tools[label]
            name = "ftftlc" if label == "fallback" else label
            assert run.sha(cc.read_bytes()) == data["compilers"][name]["sha256"]
            sp.run([cc, *flags, f"benchmarks/compute/kernels.{lang}", "-o", dst], check=True)
        else:
            shutil.copyfile(base / lang / dst.name, dst)
            assert run.sha(dst.read_bytes()) == plain["binaries"][label][lang]
        data["binaries"][label][lang] = run.sha(dst.read_bytes())

labels = list(data["flags"])
with ThreadPoolExecutor(len(labels)) as pool:
    for i, (name, lang) in enumerate(data["workers"].items()):
        run.D = root / lang
        jobs = {k: pool.submit(run.measure, name, k) for k in labels[i:] + labels[:i]}
        data["results"][name] = {k: j.result() for k, j in jobs.items()}

for name, lang in data["workers"].items():
    trace.D = root / lang
    shutil.copyfile("build/native10/count.dll", trace.D / "count.dll")
    totals = data["totals"][name] = {}
    for label in labels:
        binary = trace.D / (label + ".exe")
        assert run.sha(binary.read_bytes()) == data["binaries"][label][lang]
        totals[label] = [[trace.count(label, name, n) for n in (32, 288)] for _ in range(3)]
    print(name, "verified", flush=True)
(root / "zen5.json").write_text(json.dumps(data, indent=2) + "\n")
