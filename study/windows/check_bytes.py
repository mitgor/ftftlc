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
        Path("study/windows/wide_edges.c"),
        Path("study/windows/panel_edges.c"),
        Path("study/apple_compress/expand.c"),
        Path("study/apple_pair/remainders.c"),
    ):
        check_outputs(tmp, source)
    for name, token in [
        ("signed_dot", "vpmaddubsw"),
        ("dot_bounds", "vpdpbusd"),
        ("escape_bounds", "0x55555555"),
    ]:
        exe = tmp / (name + ".exe")
        compile_one(cc, "-O3", f"study/windows/{name}.c", exe)
        sp.run([exe], check=True, timeout=30, stdout=sp.DEVNULL)
        dis = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
        if token not in dis:
            raise RuntimeError(f"{name} missed the optimized path")
        if name in ("signed_dot", "dot_bounds"):
            assert "vpdpbusd" in dis and "cpuid" in dis
            assert "xgetbv" in dis and "%zmm" in dis
            for opt in (
                "-mno-avx512f", "-mno-avx512vnni", "-mno-avx512vl", "-mno-avx512bw"
            ):
                vex = tmp / "vex.exe"
                sp.run([cc, "-O3", opt, f"study/windows/{name}.c", "-o", vex], check=True)
                asm = sp.check_output([objdump, "-d", "--no-show-raw-insn", vex], text=True)
                assert "vpdpbusd" in asm and "%zmm" not in asm
                assert sp.check_output([vex], timeout=30) == sp.check_output([exe], timeout=30)
            fallback = tmp / "avx2.exe"
            sp.run(
                [
                    cc,
                    "-O3",
                    "-mno-avxvnni",
                    f"study/windows/{name}.c",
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
    exe = tmp / "heap-bounds.exe"
    compile_one(cc, "-O3", "study/windows/heap_bounds.c", exe)
    sp.run([exe], check=True, timeout=30)
    print("PASS 46,234 guarded small heaps")
    # For 256-byte rows, gaps of 113 and 240 cache lines need the
    # shifted cursor. 112, 241 and non-integral distances must not shift.
    exe = tmp / "sad-offsets.exe"
    compile_one(cc, "-O3", "study/windows/sad_offsets.c", exe)
    sp.run([exe], check=True, timeout=30)
    asm = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
    loads = [
        line for line in asm.splitlines()
        if "vmovdqu64" in line and "%zmm" in line and "-0x" in line
    ]
    assert len(loads) == 32
    assert any("-0x1c40(" in line for line in loads)
    assert any("-0x2000(" in line for line in loads)
    print("PASS SAD displacement boundaries")
    # Force both the wide and AVX2 routes on the same guarded inputs.
    for feature in (None, "avx512f", "avx512bw", "avx512vl", "avx512vnni", "avxvnni"):
        opts = ["-mno-" + feature] if feature else []
        exe = tmp / "sad-bounds.exe"
        sp.run([cc, "-O3", *opts, "study/windows/sad_bounds.c", "-o", exe], check=True)
        sp.run([exe], check=True, timeout=30)
        asm = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
        sums = [line for line in asm.splitlines() if "vpsadbw" in line]
        assert any("%ymm" in line for line in sums)
        expected = 4 * (1 + 2 + 4) if feature is None else 0
        assert sum("%zmm" in line for line in sums) == expected, feature
    print("PASS guarded SAD ranges with default and disabled features")
    for source, token, disabled in [
        ("study/apple_extended/rgba.c", "vpmaddubsw %zmm", ("avx512bw", "avx512vl")),
        ("study/windows/escape_bounds.c", "vpcompressb", ("avx512vbmi", "avx512vbmi2", "popcnt")),
        ("study/apple_release/windows.c", "vpermi2w", ()),
        ("study/windows/wide_edges.c", "vpermi2w", ()),
    ]:
        exe = tmp / "wide.exe"
        for feature in (None, "avx512f", "avxvnni", *disabled):
            opts = ["-mno-" + feature] if feature else []
            sp.run([cc, "-O3", *opts, source, "-o", exe], check=True)
            asm = sp.check_output([objdump, "-d", "--no-show-raw-insn", exe], text=True)
            if source.endswith("/rgba.c"):
                for width in ("ymm", "xmm"):
                    assert f"vpmaddubsw %{width}" in " ".join(asm.split())
            assert (" ".join(token.split()) in " ".join(asm.split())) == (feature is None), (source, feature)
            actual = sp.check_output([exe], timeout=30)
            if feature is None:
                expected = actual
            assert actual == expected, (source, feature)
        print("PASS", source, "wide and fallback paths")
    # Use the same source revision as the checked-out tests. This also
    # covers all 256^3 combinations of alpha and two channel values.
    exe = tmp / "all-channels.exe"
    src = "study/rpi5/kernels.c"
    sp.run([clang, "-O0", "-ffp-contract=off", src, "-o", exe], check=True)
    reference = sp.check_output([exe], timeout=30)
    for opts in ([], ["-mno-avx512f"]):
        sp.run([cc, "-O3", *opts, src, "-o", exe], check=True)
        actual = sp.check_output([exe], timeout=30)
        if actual.replace(b"\n", b"\r\n") != reference:
            raise RuntimeError(f"Kernel differential failed with {opts}")
    print("PASS exhaustive channel triples with default dispatch and AVX2 only")
    exe = tmp / "reductions.exe"
    compile_one(cc, "-O3", suite / "check.c", exe)
    sp.run([exe], check=True, timeout=30)
    for lang, required in [
        ("c", ["vpsadbw", "vphaddd", "0xe1781", "0x55555555", "vpcompressb", "vpermi2b"]),
        (
            "cpp",
            [
                "vphaddd",
                "vpmaddubsw",
                "vpsubd",
                "vpdpbusd",
                "vpermd",
                "vpermi2w",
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
        if lang == "c":
            assert sum("vpsadbw" in line and "%zmm" in line for line in asm.splitlines()) == 16
        if lang == "cpp":
            lines = asm.splitlines()
            dots = [j for j, line in enumerate(lines) if "vpdpbusd" in line]
            assert len(dots) == 8
            assert sum("%zmm" in lines[j] for j in dots) == 4
            assert sum("%ymm" in lines[j] for j in dots) == 4
            for j in dots:
                # The correction must feed the destructive dot product
                # directly, without a move through a temporary register.
                assert "vpmaddwd" in lines[j - 1]
                assert lines[j - 1].split()[-1] == lines[j].split()[-1]
        # The setup instructions must precede the back-edge target.
        wide = "vpcompressb" if lang == "c" else "vpdpbusd"
        lines = asm.splitlines()
        first = next(j for j, line in enumerate(lines) if wide in line and "%zmm" in line)
        branch = next(j for j in range(first, len(lines)) if "jne" in lines[j])
        target = lines[branch].split()[2].removeprefix("0x") + ":"
        start = next(j for j, line in enumerate(lines) if line.lstrip().startswith(target))
        assert start < first
        body = "\n".join(lines[start:branch])
        assert body.count(wide) == (3 if lang == "c" else 4)
        assert "(%rip)" not in body and "vpbroadcastd" not in body and "vpternlogd" not in body
        if lang == "c":
            assert body.count("vpmovb2m") == 3 and body.count("vpermi2b") == 3
        else:
            # Load the interleave vectors with RIP-relative addressing.
            for j, line in enumerate(lines):
                if "vpermi2w" in line:
                    assert "vmovdqu64" in lines[j - 1] and "(%rip)" in lines[j - 1]
        print("PASS", lang, "assembly")
