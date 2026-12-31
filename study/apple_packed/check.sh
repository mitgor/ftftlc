#!/bin/sh
# Run after sh build-macos.sh on Apple Silicon.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/packed-check
mkdir -p "$d"
for src in study/apple_packed/edges.c study/apple_packed/short.c study/windows/signed_dot.c; do
    clang -O0 "$src" -o "$d/ref"
    echo 1 | "$d/ref" >"$d/expected"
    for opt in -O2 -O3 -Os; do
        build/ftftlc "$opt" "$src" -o "$d/test"
        echo 1 | "$d/test" >"$d/actual"
        cmp "$d/expected" "$d/actual"
        echo "PASS $src $opt"
    done
done
build/ftftlc -O3 --emit-ir study/apple_packed/short.c >"$d/short.ir"
grep -Eq ' = And .*, -4$' "$d/short.ir"
build/ftftlc -O3 study/apple_packed/edges.c -o "$d/escape"
otool -tvV "$d/escape" >"$d/escape.s"
# One seven-bit alphabet (eight shifted adds) and two full-byte
# alphabets (four shifted adds apiece).
test "$(grep -Ec 'add[[:space:]].*lsr #24$' "$d/escape.s")" -eq 16
build/ftftlc -O3 benchmarks/compute/kernels.cpp -o "$d/cpp"
otool -tvV "$d/cpp" >"$d/cpp.s"
grep -q 'mla.8h' "$d/cpp.s"
awk '
    $2 == "sdot.4s" { dots++ }
    dots && $2 == "addp.4s" { exit dots != 6 }
    END { if (!dots) exit 1 }
' "$d/cpp.s"
