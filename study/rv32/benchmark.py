"""Rebuild the direct controls and prior and new FTLC RV32IMC profiles."""

import hashlib
import json
from pathlib import Path
import subprocess as sp
import sys
import shutil

sys.path.insert(0, "study/c3")
import measure as m
from prepare import REF, PIN, digest

D = m.D = m.trace.D = m.model.D = Path("build/rv32")
OUT = m.OUT = Path("study/rv32/results")
options = m.variants = {
    "gcc": "",
    "clang": "",
    "previous": "",
    "oldsmall": "-small",
    "fast": "-fast",
    "compact": "-compact",
    "tiny": "-tiny",
}
profiles = ("fast", "compact", "tiny")
source = Path("build/codec.c")
if (
    not __debug__
    or digest(source.read_bytes()) != json.loads(REF.read_text())["codec_sha256"]
):
    raise RuntimeError("expected unchanged pinned codec and Python assertions")

if __name__ == "__main__":
    tools = {
        "gcc": "build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc",
        "clang": m.LLVM / "clang",
        "llc": m.LLVM / "llc",
        "lld": m.LLD,
    }
    versions = {
        k: sp.check_output([p, "--version"], text=True).splitlines()[0]
        for k, p in tools.items()
    }
    for k, opt in options.items():
        m.build(k, opt, True)
    m.report()
    versions.update(
        ir960=PIN,
        codec_sha256=digest(source.read_bytes()),
        ftlc_sha256=hashlib.sha256((D / "ftftlc-ilp32").read_bytes()).hexdigest(),
    )
    (OUT / "versions.json").write_text(json.dumps(versions, indent=2) + "\n")
    (OUT / "asm").mkdir(exist_ok=True)
    for k in options:
        shutil.copyfile(D / f"rv32imc-{k}.asm", OUT / "asm" / (k + ".asm"))
