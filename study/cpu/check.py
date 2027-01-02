"""Profile I/O, native dispatch and build cache regression tests."""

import json
import os
from pathlib import Path
import struct
import subprocess as sp
import sys
import tempfile

if not __debug__:
    raise RuntimeError("Enable assertions")
win = sys.platform == "win32"
mac = sys.platform == "darwin"
cc = "build/ftftlc.exe" if win else "build/ftftlc"
source = "study/windows/verify.c"
os.environ.update(FTLC_VERIFY_IR="1", FTLC_CACHE="1", FTLC_CACHE_VERIFY="full")
os.environ.pop("FTLC_NOCACHE", None)


def reject(*args):
    p = sp.run([cc, *args], capture_output=True)
    assert p.returncode == 2 and p.stderr, (args, p)


with tempfile.TemporaryDirectory() as work:
    tmp = Path(work)
    os.environ["FTLC_CACHE_DIR"] = str(tmp / "cache")
    path = tmp / "target profile.json"
    arg = "-mcpu-profile=" + str(path)
    profile = json.loads(sp.check_output([cc, "--detect-cpu", "--export-profile=" + str(path)]))
    assert json.loads(path.read_text()) == profile
    assert json.loads(sp.check_output([cc, arg, "--detect-cpu"])) == profile
    named = "-lockcputype=" + ("apple-m4" if mac else "znver5")
    assert json.loads(sp.check_output([cc, named, "--detect-cpu"]))["arch"] == profile["arch"]
    reject("-lockcputype=unknown", "--detect-cpu")
    reject("-lockcputype", "-march=native", "--detect-cpu")
    reject(named, arg, "--detect-cpu")
    reject("-mcpu-profile=", "--detect-cpu")
    for changes in (
        dict(arch=0),
        dict(line_bytes=96),
        dict(ftftlc_cpu=2),
        dict(probe_group=17),
        dict(tree_nodes=2305),
        dict(foo=0),
    ):
        path.write_text(json.dumps(dict(profile, **changes)))
        reject(arg, "--detect-cpu")
    for bad in ("{}", '{"arch":1,' + json.dumps(profile)[1:], json.dumps(profile) + "trailing"):
        path.write_text(bad)
        reject(arg, "--detect-cpu")

    binary = tmp / ("verify.exe" if win else "verify")

    def build(*flags, src=source, run=True):
        sp.run([cc, "-O3", *flags, src, "-o", binary], check=True)
        if run:
            sp.run([binary], check=True, stdout=sp.DEVNULL, timeout=60)
        return binary.read_bytes()

    # Changing the file contents must invalidate all build and code caches.
    # Run every variant through the reference sort and probe comparisons.
    def replay(data):
        path.write_text(json.dumps(data))
        return build("-lockcputype", arg)

    original = build("-lockcputype")
    assert replay(profile) == original
    small = dict(probe_group=64) if mac else dict(tree_nodes=1234)
    other = dict(profile, **small)
    assert replay(other) != original
    assert replay(profile) == original
    build("-mtune=native")
    for g in ([64, 128, 256, 512] if mac else [16, 32, 64]):
        replay(dict(profile, probe_group=g))

    bounds = "study/windows/fir/bounds.c"
    build(src=bounds)
    build("-lockcputype", src=bounds)
    if mac:
        asm = sp.check_output(["otool", "-tvV", binary], text=True)
        # Mirrored 8- and 16-tap windows have 4 * (4 + 8) vector pre-adds.
        assert asm.count("add.4s") >= 48
        for shift in (7, 14, 21, 28):
            assert any(
                "bfi" in line and f"#{shift}, #{32-shift}" in line for line in asm.splitlines()
            )
    else:
        build("-lockcputype", "-mno-avx512f", src=bounds)

        build("-lockcputype", "-mno-bmi2", src=bounds)
        if not win:
            build("-pie", src=bounds)

        def inspect_bounds(*flags):
            # Cross-compile for a known profile. CI need not support AVX-512.
            image = build("-lockcputype=znver5", *flags, src=bounds, run=False)
            if win:
                cmd = ["llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe", "-d"]
            else:
                # The Linux executable has program headers but no section table.
                entry, phoff = struct.unpack_from("<QQ", image, 24)
                offset, vaddr = struct.unpack_from("<QQ", image, phoff + 8)
                cmd = [
                    "objdump",
                    "-D",
                    "-b",
                    "binary",
                    "-m",
                    "i386:x86-64",
                    f"--start-address={entry-vaddr+offset}",
                ]
            return sp.check_output([*cmd, binary], text=True)

        def preadds(asm):
            return sum(
                "vpaddd" in line and "(" in line and "%zmm" in line for line in asm.splitlines()
            )

        wide = inspect_bounds()
        assert preadds(wide) >= 24 and "pext" in wide
        assert preadds(inspect_bounds("-mno-avx512f")) == 0
        assert "pext" not in inspect_bounds("-mno-bmi2")

    if win:
        dump = "llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe"

        def assembly(*flags, src="benchmarks/compute/kernels.c"):
            build(*flags, src=src, run=False)
            return sp.check_output([dump, "-d", "--no-show-raw-insn", binary], text=True)

        def fir_products(*flags):
            lines = assembly(*flags, src=source).splitlines()
            return sum("vpmulld" in line and "%zmm" in line for line in lines)

        # Each of the 16 coefficients drives two full-width multiplies.
        assert fir_products() >= 32
        assert fir_products("-lockcputype", "-mno-avx512f") == 0
        portable = assembly()
        locked = assembly("-lockcputype")
        assert "cpuid" in portable and "xgetbv" in portable
        assert "cpuid" not in locked and "xgetbv" not in locked
        for opt in ("avx512f", "avx512bw", "avx512vl", "avx512vnni", "avxvnni"):
            fallback = assembly("-lockcputype", "-mno-" + opt)
            assert "%zmm" not in fallback and "cpuid" not in fallback
            build("-lockcputype", "-mno-" + opt, src="study/windows/sad_bounds.c")
        for test in ("sad_bounds", "heap_bounds", "sad_offsets"):
            build("-lockcputype", src=f"study/windows/{test}.c")
    if mac:
        for name in ("heap", "sad"):
            build("-lockcputype", src=f"study/rpi5/{name}.c")
    print("PASS CPU profile validation, cache replay and locked kernels")
