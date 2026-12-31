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
        Path("study/apple_neon/windows.c"),
        Path("study/windows/signed_dot.c"),
        Path("study/windows/packed_edges.c"),
    ):
        check_outputs(tmp, source)
    for name, token in [("signed_dot", "vpmaddubsw"), ("escape_bounds", "0x55555555")]:
        exe = tmp / (name + ".exe")
        compile_one(cc, "-O3", f"study/windows/{name}.c", exe)
        sp.run([exe], check=True, timeout=30, stdout=sp.DEVNULL)
        dis = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
        if token not in dis:
            raise RuntimeError(f"{name} missed the optimized path")
        if name == "signed_dot":
            assert "vpdpbusd" in dis and "cpuid" in dis
            fallback = tmp / "avx2.exe"
            sp.run(
                [
                    cc,
                    "-O3",
                    "-mno-avxvnni",
                    "study/windows/signed_dot.c",
                    "-o",
                    fallback,
                ],
                check=True,
            )
            base = sp.check_output(
                [objdump, "-d", "--no-show-raw-insn", fallback], text=True
            )
            assert "vpdpbusd" not in base and "vpmaddubsw" in base
            assert sp.check_output([exe], timeout=30) == sp.check_output(
                [fallback], timeout=30
            )
        print("PASS", name, "optimized path")
    exe = tmp / "reductions.exe"
    compile_one(cc, "-O3", suite / "check.c", exe)
    sp.run([exe], check=True, timeout=30)
    for lang, required in [
        ("c", ["vpsadbw", "vphaddd", "0xe1781", "0x55555555"]),
        (
            "cpp",
            [
                "vphaddd",
                "vpmaddubsw",
                "vpsubd",
                "vpdpbusd",
                "vpunpcklbw",
                "vpunpckhbw",
                "vpmaddwd",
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
        if lang == "cpp":
            lines = asm.splitlines()
            dots = [j for j, line in enumerate(lines) if "vpdpbusd" in line]
            assert len(dots) == 4
            for j in dots:
                # The correction must feed the destructive dot product
                # directly, without a move through a temporary YMM.
                assert "vpmaddwd" in lines[j - 1]
                assert lines[j - 1].split()[-1] == lines[j].split()[-1]
        print("PASS", lang, "assembly")
