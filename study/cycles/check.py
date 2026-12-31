"""Compare complete float output with the previous driver and scalar Clang."""

import os
from pathlib import Path
import subprocess as sp
import hashlib

d = Path("build/cycles")
win = os.name == "nt"
ext = ".exe" if win else ""
compilers = [
    [
        "llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe" if win else "/usr/bin/clang",
        "-O0",
        "-ffp-contract=off",
    ],
    [str(d / ("before" + ext)), "-O3"],
    ["./ftftlc.exe" if win else "build/ftftlc", "-O3"],
]
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
reference = None
for i, cc in enumerate(compilers):
    binary = d / (f"regress-{i}" + ext)
    sp.run([*cc, "study/cycles/regress.c", "-o", binary], check=True)
    sp.run([binary.resolve()], cwd=d, check=True)
    buf = (d / "flow.bin").read_bytes()
    if reference is None:
        reference = buf
    if len(buf) != 18 * 2304 * 4 or buf != reference:
        raise ValueError(f"{cc}: different lattice populations")
    print(hashlib.sha256(buf).hexdigest())
