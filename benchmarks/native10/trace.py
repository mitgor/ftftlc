"""Count native x64 basic blocks on Windows independently of timed runs."""

import json
from pathlib import Path
import statistics
import subprocess as sp
from run import D, F, NAMES, sha, verify

DR = Path("DynamoRIO-Windows-11.92.20811/bin64/drrun.exe")
WORK = D / "instrumented"


def count(label, name, n):
    (WORK / "input.bin").write_bytes((F / (name + ".bin")).read_bytes())
    output = WORK / "output.bin"
    log = WORK / "instructions.txt"
    output.unlink(missing_ok=True)
    log.unlink(missing_ok=True)
    # FTLC reserves high-numbered TEB TLS slots. Allocate DR slots bottom up.
    data = sp.check_output(
        [
            DR.resolve(),
            "-tls_flags",
            "0",
            "-c",
            (D / "count.dll").resolve(),
            "--",
            (D / (label + ".exe")).resolve(),
        ],
        cwd=WORK,
        input=f"1\n{n}\n1\n0\n".encode(),
        timeout=120,
    )
    a, b, c = map(int, data.split())
    assert a == c and b == a * n & 0xFFFFFFFF
    verify(name, a, output.read_bytes())
    return int(log.read_text())


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    WORK.mkdir(exist_ok=True)
    run = json.loads((D / "windows.json").read_text())
    result = {}
    for label, digest in run["binaries"].items():
        assert sha((D / (label + ".exe")).read_bytes()) == digest
        records = {}
        for name in NAMES:
            pairs = [[count(label, name, n) for n in (32, 288)] for _ in range(3)]
            slopes = [(b - a) / 256 for a, b in pairs]
            records[name] = dict(totals=pairs, instructions=statistics.median(slopes))
            print(label, name, [round(x) for x in slopes], flush=True)
        result[label] = dict(binary=digest, results=records)
        (D / "trace.json").write_text(json.dumps(result, indent=2) + "\n")
