#!/bin/sh
# From the repository root after building and preparing the standard workers.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/apple-extended
mkdir -p "$d"
for opt in -O2 -O3 -Os; do
    build/ftftlc "$opt" study/apple_extended/rgba.c -o "$d/rgba"
    "$d/rgba"
done
"${GCC:-gcc-16}" -O0 -ffp-contract=off study/rpi5/kernels.c -o "$d/reference"
build/ftftlc -O3 study/rpi5/kernels.c -o "$d/check"
"$d/reference" >"$d/ref.out"
"$d/check" >"$d/result.out"
cmp "$d/ref.out" "$d/result.out"
echo 'PASS exhaustive channel triples and differential tests'
python3 study/apple_probe/check.py
build/ftftlc -O3 study/apple_probe/check.c -o "$d/probe"
"$d/probe"
