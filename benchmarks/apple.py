"""Measure four independent C compilers with the same native worker."""

import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import sys

sys.path.insert(0, "study/apple")
import native

if not __debug__:
    raise RuntimeError("Enable Python assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
native.D = Path("build/compare/apple")
native.D.mkdir(exist_ok=True, parents=True)
gcc = shutil.which(os.environ.get("GCC", "gcc-16"))
if not gcc or "clang" in sp.check_output([gcc, "--version"], text=True).lower():
    raise RuntimeError("Set GCC to a GNU GCC executable")
native.CC = {
    "ftftlc": "build/ftftlc",
    "ftlc": "build/ftlc-a64-macos",
    "clang": "/usr/bin/clang",
    "gcc": gcc,
}
labels = list(native.CC)
bins = native.compile_bench(labels)
data = native.measure(labels, 24, 4096)
data.update(
    binaries=bins,
    driver=native.sha("study/apple/driver.c"),
    compilers={k: native.sha(cc) for k, cc in native.CC.items()},
    versions={
        k: sp.check_output([cc, "--version"], text=True).splitlines()[0]
        for k, cc in native.CC.items()
    },
)
Path("benchmarks/results/apple.json").write_text(json.dumps(data, indent=2) + "\n")
