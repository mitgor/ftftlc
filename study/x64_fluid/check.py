"""Differential checks on the existing channel and range decision probes."""

import os
from pathlib import Path
import subprocess as sp
import sys
import tempfile

win = sys.platform == "win32"
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
cc = "build/ftftlc.exe" if win else "build/ftftlc"
clang = "llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe" if win else os.getenv("CLANG", "clang")
link = []
if not win and os.getenv("FTFTLC_SYSROOT"):
    link = ["--sysroot=" + os.environ["FTFTLC_SYSROOT"], "-L/usr/lib/x86_64-linux-gnu"]
with tempfile.TemporaryDirectory() as work:
    exe = Path(work) / ("probe.exe" if win else "probe")
    for src in ("study/apple_fluid/channel.c", "study/apple_neon/weight_update.c"):
        sp.run([clang, *link, "-O0", "-ffp-contract=off", src, "-o", exe], check=True)
        reference = sp.check_output([exe])
        for flags in (["-Os"], ["-O3"], ["-O3", "-lockcputype"], ["-O3", "-mno-avx512f"]):
            sp.run([cc, *flags, src, "-o", exe], check=True)
            data = sp.check_output([exe])
            # The Windows reference CRT expands LF bytes on text stdout.
            if win and data != reference:
                data = data.replace(b"\n", b"\r\n")
            if not data or data != reference:
                raise RuntimeError((src, flags, len(data), len(reference)))
            print("PASS", src, *flags)
