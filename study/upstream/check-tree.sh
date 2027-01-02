#!/bin/sh
# The upstream prefetch hints must not suppress x64's small-tree path.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
build/ftftlc -O3 --emit-ir study/windows/verify.c > build/tree.ir
sed -n '/^func heapsort[.(]/,/^}/p' build/tree.ir > build/descent.ir
grep -Eq 'Ugt .*, 2304$' build/descent.ir
grep -q 'VMem ' build/descent.ir
echo "PASS bounded x64 descent with large-tree prefetch"
