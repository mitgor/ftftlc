"""Check all signed dot prefixes against the standard reference and inspect the workers."""

import json
import os
import subprocess as sp
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

sys.path.insert(0, "benchmarks/apple")
from q8_lengths import OUT, prefixes, run


def inspect(data, lang):
    path = OUT / lang / "ftftlc"
    assert run.sha(path.read_bytes()) == data["binaries"]["ftftlc"][lang]
    return sp.check_output(["otool", "-tvV", path], text=True)


if not __debug__ or sys.platform != "darwin":
    sys.exit("Run on Apple Silicon with assertions enabled")
data = json.loads((OUT / "smoke.json").read_text())
asm = inspect(data, "cpp")
# 32 reads in the loop, one alternate entry, four in the eight, 14 in the
# longest remainder and one extra LD1 at the standalone fifteen entry.
assert sum("ld1.16b" in s and s.endswith("#64") for s in asm.splitlines()) == 52
assert sum("st1.16b" in s and s.endswith("#64") for s in asm.splitlines()) == 2
# Two dots per block in the main loop, 15-block stream, 8+4+2+1 cleanup and direct pair and single.
assert asm.count("sdot.4s") == 130
assert asm.count("addv.4s") == 3
# All bytes above the low word are extracted from the original 64-bit load.
c = inspect(data, "c")
for offset in (32, 40, 48):
    assert any("\tubfx\tx" in s and s.endswith(f"#{offset}, #8") for s in c.splitlines())
with TemporaryDirectory(dir=OUT) as tmp:
    for n, raw, expected in prefixes(data):
        (Path(tmp) / "input.bin").write_bytes(raw)
        output = Path(tmp) / "output.bin"
        output.unlink(missing_ok=True)
        answer = sp.check_output(
            [(OUT / "cpp/ftftlc").resolve()], cwd=tmp, input=b"1\n0\n", timeout=30
        )
        assert int(answer) == n and output.read_bytes() == expected, n
# Thirteen row widths cover both sides of the 16-pixel boundaries.
with TemporaryDirectory(dir=OUT) as tmp:
    exe = Path(tmp) / "edges"
    for cc, opt in [("clang", "-O0"), ("build/ftftlc", "-O3")]:
        sp.run(
            [cc, opt, "study/apple_release/windows.c", "-o", exe],
            check=True,
            env=dict(os.environ, FTLC_NOCACHE="1", FTLC_VERIFY_IR="1"),
        )
        sp.run([exe], check=True, timeout=30)
    dis = sp.check_output(["otool", "-tvV", exe], text=True)
    assert "mla.8h" in dis and "zip1.8h" in dis
print("PASS 256 Q8 lengths, 13 guarded window widths and ARM64 assembly checks")
