"""Check the optimized IR and compare variant outputs separately from timing."""

import os
from pathlib import Path
import re
import subprocess as sp
from tempfile import TemporaryDirectory

os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
compiler = "build/ftftlc"
variants = "study/apple_probe/variants.c"


def inspect(source, checks):
    ir = sp.check_output([compiler, "-O3", "--emit-ir", "-Ibuild", source], text=True)
    for name, op, minimum in checks:
        body = re.search(r"^func " + name + r"\b.*?\n}", ir, re.S | re.M)
        if not body or body[0].count(op) < minimum:
            raise RuntimeError(f"Missing optimized loop in {name}")
        print("PASS", name)


inspect(
    "benchmarks/native10/worker.c",
    [
        ("varints", "Load.i8", 6),  # five guarded lanes plus the scalar tail
        ("decimal", "Load.i8", 11),  # ten lanes plus the scalar tail
        ("lookup", ", 8184\n", 5),  # five masks on scaled byte offsets
    ],
)
inspect(
    variants,
    [(f"base{r}", "Load.i8", 11) for r in (7, 12, 17, 36)]
    + [(f"slots{n}", f", {(n-1)*8}\n", 5) for n in (128, 256, 512)],
)

with TemporaryDirectory() as tmp:

    def output(cc, level):
        exe = Path(tmp) / ("variants" + level)
        sp.run([cc, level, variants, "-o", exe], check=True)
        return sp.check_output([exe])

    expected = output("/usr/bin/clang", "-O0")
    for level in ("-O2", "-O3", "-Os"):
        if output(compiler, level) != expected:
            raise RuntimeError(f"Variant mismatch at {level}")
        print("PASS 2688 inputs at", level)
