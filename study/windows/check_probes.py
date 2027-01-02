"""Check the Windows lowering and compare variant outputs with scalar Clang."""

import os
from pathlib import Path
import re
import subprocess as sp
from tempfile import TemporaryDirectory

os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
cc = "build/ftftlc.exe"
clang = "llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe"
variants = "study/apple_probe/variants.c"


def inspect(source, checks):
    ir = sp.check_output([cc, "-O3", "--emit-ir", "-Ibuild", source], text=True)
    for name, op, minimum in checks:
        body = re.search(r"^func " + name + r"\b.*?\n}", ir, re.S | re.M)
        if not body or body[0].count(op) < minimum:
            raise RuntimeError(f"Missing optimized loop in {name}")
        print("PASS", name)


inspect(
    "benchmarks/native10/worker.c",
    [
        ("decimal", "Load.i8", 11),  # ten guarded lanes and scalar tail
        ("lookup", "Load.i64", 448),  # 32 first records, 32 masked steps and 384 bounded retries
        ("lookup", ", 1023\n", 33),  # one wrap step per query plus the compact tail
        ("composite", "Load.v256", 2),
        ("composite", "Store.v256", 1),
        ("composite", "Load.v128", 2),
        ("composite", "Store.v128", 1),
    ],
)
inspect(
    variants,
    [
        *((f"base{r}", "Load.i8", 11) for r in (7, 12, 17, 36)),
        *((f"slots{n}", f", {n - 1}\n", 4) for n in (128, 256, 512)),
    ],
)

# Only the matching 32-slot hash and wrap mask should combine records.
ir = sp.check_output([cc, "-O3", "--emit-ir", "study/rpi5/kernels.c"], text=True)
for name, expected in (("full", 384), ("narrow", 0), ("sparse", 0)):
    body = re.search(r"^func " + name + r"\b.*?\n}", ir, re.S | re.M)
    if not body or body[0].count("Load.i64") != expected:
        raise RuntimeError(f"Incorrect number of paired loads in {name}")
    print("PASS record mask", name)

with TemporaryDirectory() as tmp:
    edges = Path(tmp) / "edges.exe"
    for source in ("study/apple_groups/check.c", "study/windows/query_edges.c", "study/apple_adaptive/edges.c"):
        for level in ("-O2", "-O3", "-Os"):
            sp.run([cc, level, source, "-o", edges], check=True)
            sp.run([edges], check=True, timeout=30)

    def output(compiler, level):
        exe = Path(tmp) / ("variants" + level + ".exe")
        sp.run([compiler, level, variants, "-o", exe], check=True)
        return sp.check_output([exe])

    expected = output(clang, "-O0")
    for level in ("-O2", "-O3", "-Os"):
        actual = output(cc, level)
        # The Windows CRT expands LF on stdout in text mode. FTFTLC writes raw bytes.
        if actual.replace(b"\n", b"\r\n") != expected:
            raise RuntimeError(
                f"Variant mismatch at {level}: {len(actual)} vs {len(expected)} bytes"
            )
        print("PASS", level, len(actual), "bytes")
