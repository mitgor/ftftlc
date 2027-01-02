"""Count the timed Windows workers using DynamoRIO basic blocks only."""

import json
from pathlib import Path
import shutil
import subprocess as sp
import sys

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows x64 with assertions enabled")
out = Path("build/cpu")
run.F = out / "fixtures"
work = out / "instrumented"
work.mkdir(exist_ok=True)
report = json.loads((out / "run.json").read_text())
assert not report["smoke"]
client = Path("build/native10/count.dll")
counts = dict(binaries=report["binaries"], client=run.sha(client.read_bytes()), totals={})
# Default trace formation broke the gzip round trip under instrumentation
# with the native GCC and Clang workers. Keep every compiler in BB mode.
flags = ["-disable_traces", "-tls_flags", "0"]
counts["flags"] = flags


def count(exe, name, n):
    log = work / "instructions.txt"
    output = work / "output.bin"
    log.unlink(missing_ok=True)
    output.unlink(missing_ok=True)
    data = sp.check_output(
        [trace.DR.resolve(), *flags, "-c", client.resolve(), "--", exe.resolve()],
        cwd=work,
        input=f"1\n{n}\n1\n0\n".encode(),
        timeout=120,
    )
    a, b, c = map(int, data.split())
    assert a == c and b == (a * n) & 0xFFFFFFFF
    run.verify(name, a, output.read_bytes())
    return int(log.read_text())


for name, kind in report["workers"].items():
    row = counts["totals"][name] = {}
    for ext in (".bin", ".ref"):
        path = run.F / (name + ext)
        assert run.sha(path.read_bytes()) == report["sources"][path.as_posix()]
    shutil.copyfile(run.F / (name + ".bin"), work / "input.bin")
    for label, binaries in report["binaries"].items():
        exe = out / kind / (label + ".exe")
        assert run.sha(exe.read_bytes()) == binaries[kind]
        row[label] = [[count(exe, name, n) for n in (32, 288)] for _ in range(3)]
    print(name, "verified", flush=True)
(out / "trace.json").write_text(json.dumps(counts, indent=2) + "\n")
