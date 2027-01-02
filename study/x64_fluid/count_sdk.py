"""Check whether DynamoRIO preserves the native Windows LZMA results before counting."""

import json
from pathlib import Path
import subprocess as sp
import sys

sys.path.insert(0, "benchmarks/native10")
import run
import trace

if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows x64 with assertions enabled")
out = Path("build/7z")
work = out / "instrumented"
work.mkdir(exist_ok=True)
report = json.loads((out / "control.json").read_text())
client = Path("build/native10/count.dll")
counts = dict(workers=report["workers"], client=run.sha(client.read_bytes()), checks={})
flags = ["-disable_traces", "-tls_flags", "0"]
counts["flags"] = flags


def probe(exe, use_client):
    output = work / "output.bin"
    output.unlink(missing_ok=True)
    opt = ["-c", client.resolve()] if use_client else []
    p = sp.run(
        [trace.DR.resolve(), *flags, *opt, "--", exe.resolve()],
        cwd=work,
        input=b"1\n0\n",
        capture_output=True,
        timeout=120,
    )
    buf = output.read_bytes() if output.exists() else b""
    return dict(
        exit=p.returncode,
        bytes=len(buf),
        sha256=run.sha(buf) if buf else None,
        verified=p.returncode == 0
        and p.stdout.strip() == str(len(reference)).encode()
        and buf == reference,
    )


for name, source, target in (("encode", "plain", "packed"), ("decode", "packed", "plain")):
    row = counts["checks"][name] = {}
    reference = (out / (target + ".bin")).read_bytes()
    assert run.sha(reference) == report["inputs"][target]["sha256"]
    buf = (out / (name + ".bin")).read_bytes()
    assert (
        buf[0] == int(name == "decode") and run.sha(buf[1:]) == report["inputs"][source]["sha256"]
    )
    (work / "input.bin").write_bytes(buf)
    for label, digest in report["workers"].items():
        exe = out / (label + ".exe")
        assert run.sha(exe.read_bytes()) == digest
        row[label] = {mode: probe(exe, mode == "counter") for mode in ("plain_dr", "counter")}
        print(name, label, row[label]["counter"]["verified"], flush=True)
(out / "trace.json").write_text(json.dumps(counts, indent=2) + "\n")
