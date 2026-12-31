"""Check the Windows byte passes on unmodified workers and boundary cases."""

import os
from pathlib import Path
import subprocess as sp
from tempfile import TemporaryDirectory

os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
cc = "build/ftftlc.exe"
clang = "llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe"
objdump = str(Path(clang).with_name("llvm-objdump.exe"))
suite = Path("benchmarks/compute")


def compile_one(compiler, opt, source, dest):
    sp.run([compiler, opt, source, "-o", dest], check=True)


def check_outputs(tmp, source):
    def output(compiler, opt):
        exe = tmp / ("test" + opt + ".exe")
        compile_one(compiler, opt, source, exe)
        return sp.check_output([exe], timeout=30)

    expected = output(clang, "-O0")
    for opt in ("-O2", "-O3", "-Os"):
        actual = output(cc, opt)
        # Clang links the Windows CRT which expands LF on text stdout.
        if actual.replace(b"\n", b"\r\n") != expected:
            raise RuntimeError(f"{source} mismatch at {opt}")
        print("PASS", source, opt, len(actual), "bytes")


with TemporaryDirectory() as work:
    tmp = Path(work)
    for source in (
        suite / "edges.c",
        suite / "edges.cpp",
        Path("study/windows/byte_variants.c"),
    ):
        check_outputs(tmp, source)
    exe = tmp / "reductions.exe"
    compile_one(cc, "-O3", suite / "check.c", exe)
    sp.run([exe], check=True, timeout=30)
    for lang, required in [
        ("c", ["vpsadbw", "vphaddd", "0xe1781"]),
        (
            "cpp",
            [
                "vphaddd",
                "vpmovsxbw",
                "vpmaddwd",
                "vpmovzxbw",
                "vpunpcklwd",
                "vpunpckhwd",
            ],
        ),
    ]:
        exe = tmp / (lang + ".exe")
        compile_one(cc, "-O3", suite / ("kernels." + lang), exe)
        asm = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
        for token in required:
            if token not in asm:
                raise RuntimeError(f"Missing {token} in {lang}")
        print("PASS", lang, "assembly")
