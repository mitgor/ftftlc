#!/bin/sh
# Run from the repository root after sh build-macos.sh.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/apple-neon-check
mkdir -p "$d"
for src in study/apple_neon/windows.c study/windows/byte_variants.c benchmarks/compute/edges.c benchmarks/compute/edges.cpp; do
    clang -O0 "$src" -o "$d/ref"
    "$d/ref" > "$d/expected"
    for opt in -O2 -O3 -Os; do
        build/ftftlc "$opt" "$src" -o "$d/test"
        "$d/test" > "$d/actual"
        cmp "$d/expected" "$d/actual"
        echo "PASS $src $opt"
    done
done
for lang in c cpp; do
    build/ftftlc -O3 "benchmarks/compute/kernels.$lang" -o "$d/$lang"
    otool -tvV "$d/$lang" > "$d/$lang.s"
done
grep -q 'usubl2.8h' "$d/cpp.s"
grep -q 'sshll2.4s' "$d/cpp.s"
grep -q '#0x1781' "$d/c.s"
grep -Eq 'madd[[:space:]]+x' "$d/c.s"
awk '
    $2 == "sdot.4s" { dots++ }
    dots && $2 == "addp.4s" { pairs++ }
    dots && $2 == "st1.16b" && $NF == "#64" {
        if (dots != 32 || pairs != 12) exit 1
        dots = pairs = 0
        if (++groups == 2) exit
    }
    END { if (groups != 2) exit 1 }
' "$d/cpp.s"
echo "PASS NEON and polynomial assembly"
