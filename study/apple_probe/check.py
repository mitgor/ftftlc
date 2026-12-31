"""Check the optimized IR of the unchanged native worker separately from timing."""

import os
import re
import subprocess as sp

os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
ir = sp.check_output(
    ["build/ftftlc", "-O3", "--emit-ir", "-Ibuild", "benchmarks/native10/worker.c"],
    text=True,
)
for name, op, minimum in [
    ("varints", "Load.i8", 6),  # five guarded lanes plus the scalar tail
    ("decimal", "Load.i8", 11),  # ten lanes plus the scalar tail
    ("lookup", ", 8184\n", 5),  # five masks on scaled byte offsets
]:
    body = re.search(r"^func " + name + r"\b.*?\n}", ir, re.S | re.M)
    if not body or body[0].count(op) < minimum:
        raise RuntimeError(f"Missing optimized loop in {name}")
    print("PASS", name)
