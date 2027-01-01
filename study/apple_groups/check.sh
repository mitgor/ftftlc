#!/bin/sh
# From the repository root, after the standard smoke build.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
for opt in -O2 -O3 -Os; do
    build/ftftlc "$opt" study/apple_groups/check.c -o build/group-check
    ./build/group-check
done
build/ftftlc -O3 -Ibuild --emit-ir benchmarks/native10/worker.c >build/group-worker.ir
python3 - <<'PY'
from pathlib import Path
import re

ir = Path("build/group-worker.ir").read_text()
for name, op, minimum in (
    ("lookup", "Load.i64", 48),  # sixteen first probes and two retries per query
    ("lookup", ", 8184\n", 2),  # compact word-load cleanup
    ("composite", "Load.v128", 10),  # four vector pairs plus one cleanup pair
    ("composite", "Store.v128", 5),
):
    body = re.search(r"^func " + name + r"\b.*?\n}", ir, re.S | re.M)
    if not body or body[0].count(op) < minimum:
        raise RuntimeError(f"Missing grouped loop or cleanup in {name}")
print("PASS grouped lookup and compositing IR")
PY
