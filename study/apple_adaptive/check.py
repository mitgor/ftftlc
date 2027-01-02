"""Exercise both sides of the ARM64 probe guard using the actual smoke worker."""

import hashlib
import json
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory

if not __debug__:
    raise SystemExit("Enable assertions")
root = Path("build/standard")
worker = (root / "native/ftftlc").resolve()
manifest = json.loads((root / "smoke.json").read_text())
assert hashlib.sha256(worker.read_bytes()).hexdigest() == manifest["binaries"]["ftftlc"]["native"]

# Slots 1007 and 1008 straddle the last legal start of a 16-slot run.
# Include a full traversal ending at the only empty record. Give empty
# slots nonzero payloads so a mistaken zero-on-miss is visible.
cases = 0
with TemporaryDirectory() as work:
    folder = Path(work)
    for start in (0, 1007, 1008, 1023):
        key = next(x for x in range(1, 100000) if (x * 2654435761 & 0xFFFFFFFF) >> 22 == start)
        for retries in (0, 1, 15, 16, 17, 32, 33, 1023):
            last = (start + retries) % 1024
            for hit in (False, True):
                table = [0] * 2048
                for j in range(1024):
                    table[2 * j] = key + 1 if (j - start) % 1024 < retries else 0
                    table[2 * j + 1] = 0xABC00000 + j
                if hit:
                    table[2 * last] = key
                for count in (63, 64, 65, 127, 128, 129, 255, 256, 257, 511, 512, 513):
                    source = struct.pack("<II2048I", 9, count, *table) + struct.pack("<I", key) * count
                    (folder / "input.bin").write_bytes(source.ljust(8 + 16384 + 64, b"\0"))
                    out = folder / "output.bin"
                    out.unlink(missing_ok=True)
                    total = subprocess.check_output([worker], input=b"1\n0\n", cwd=folder)
                    expected = struct.pack("<I", table[2 * last + 1]) * count
                    assert int(total) == count and out.read_bytes() == expected.ljust(32768, b"\0"), (
                        start, retries, hit, count
                    )
                    cases += 1
print(f"PASS {cases} probe guard, long chain and query boundary cases")
