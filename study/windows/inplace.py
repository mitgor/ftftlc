"""Measure the unchanged Apple foreground-alias check on Windows."""

from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
from statistics import median
import subprocess as sp
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    sys.exit("Run on Windows with assertions enabled")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
run.args = SimpleNamespace(smoke=False)
trace.D = run.D = Path("build/cycles")
trace.WORK = run.D / "instrumented"
src = Path("study/apple_cursor/inplace.c")
control = json.loads((run.D / "blend-control.json").read_text())
compilers = {"baseline": "build/before25.exe", "ftftlc": "build/ftftlc.exe"}
data = dict(binaries={}, sources={}, results={}, trace={})
for path in [src, run.F / "composite.bin", run.F / "composite.ref"]:
    data["sources"][path.name] = run.sha(path.read_bytes())
for label, cc in compilers.items():
    # Confirm the compiler reproduces the worker used for its paired run.
    check = run.D / "alias-check.exe"
    sp.run([cc, "-O3", "-Ibuild", "benchmarks/native10/worker.c", "-o", check], check=True)
    assert run.sha(check.read_bytes()) == control["binaries"][label]
    exe = run.D / ("alias-" + label + ".exe")
    sp.run([cc, "-O3", src, "-o", exe], check=True)
    data["binaries"][label] = run.sha(exe.read_bytes())
with ThreadPoolExecutor(2) as pool:
    jobs = {k: pool.submit(run.measure, "composite", "alias-" + k) for k in compilers}
    data["results"]["composite"] = {k: job.result() for k, job in jobs.items()}
for label, digest in data["binaries"].items():
    pairs = [[trace.count("alias-" + label, "composite", n) for n in (32, 288)] for _ in range(3)]
    result = dict(totals=pairs, instructions=median((b - a) / 256 for a, b in pairs))
    data["trace"][label] = dict(binary=digest, results=dict(composite=result))
(run.D / "inplace.json").write_text(json.dumps(data, indent=2) + "\n")
