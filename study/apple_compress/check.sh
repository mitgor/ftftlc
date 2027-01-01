#!/bin/sh
# From the repository root after the standard smoke run.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/expand-tests
mkdir -p "$d"
python3 study/apple_release/check.py
for variant in SIMPLE COMPLEX; do
    src=study/apple_compress/expand.c
    clang -O0 "-D$variant" "$src" -o "$d/ref"
    "$d/ref" > "$d/expected"
    for opt in -O2 -Os -O3; do
        build/ftftlc "$opt" "-D$variant" "$src" -o "$d/test"
        "$d/test" > "$d/actual"
        cmp "$d/expected" "$d/actual"
        echo "PASS $variant $opt"
    done
    otool -tvV "$d/test" > "$d/$variant.s"
done
test "$(grep -c 'tbl.16b.*{ v[0-9]*, v' "$d/SIMPLE.s")" -eq 4
test "$(grep -c 'tbl.16b.*{ v[0-9]*, v' "$d/COMPLEX.s")" -eq 0
grep -q 'ubfx.*#32, #8' "$d/COMPLEX.s"
otool -tvV build/standard/cpp/ftftlc > "$d/dots.s"
grep -q 'adds.*#0x7c' "$d/dots.s"
grep -q 'tbnz.*#0x4,' "$d/dots.s"
echo "PASS two-register tables, fallback, row carry and half-loop dispatch"
