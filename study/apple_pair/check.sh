#!/bin/sh
# From the repository root, after build-macos.sh.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/pair-tests
mkdir -p "$d"
for src in study/windows/packed_edges.c study/apple_pair/remainders.c; do
    clang -O0 "$src" -o "$d/ref"
    "$d/ref" > "$d/expected"
    for opt in -O2 -Os -O3 -march=armv8-a+nodotprod; do
        build/ftftlc -O3 "$opt" "$src" -o "$d/test"
        "$d/test" > "$d/actual"
        cmp "$d/expected" "$d/actual"
        echo "PASS $src $opt"
    done
done
build/ftftlc -O3 study/apple_pair/remainders.c -o "$d/dots"
otool -tvV "$d/dots" > "$d/dots.s"
for op in sdot udot; do
    # Two dots for each of 32 + 15 + (8+4+2+1) + (2+1) blocks.
    test "$(grep -c "[[:space:]]$op[.]4s" "$d/dots.s")" -ge 130
done
# Two full loops, one for each signedness. Each consumes 2 KiB
# and writes 128 bytes per trip. Each odd entry has one extra LD1.
# Each eight adds four reads and the longest remainder adds 14.
# With global arrays both standalone preload pairs can use LD1.
test "$(grep -c '[[:space:]]ld1[.]16b.*#64$' "$d/dots.s")" -eq 106
test "$(grep -c '[[:space:]]st1[.]16b.*#64$' "$d/dots.s")" -eq 4
clang -O0 study/apple_pair/tagged.cpp -o "$d/ref"
"$d/ref" > "$d/expected"
build/ftftlc -O3 -DTAG_INPUT study/apple_pair/tagged.cpp -o "$d/test"
"$d/test" > "$d/actual"
cmp "$d/expected" "$d/actual"
otool -tvV "$d/test" > "$d/tagged.s"
grep -q 'usubl2.8h' "$d/tagged.s"
grep -q "#0x1ef" "$d/tagged.s"
grep -q "#0x22f" "$d/tagged.s"
echo "PASS tagged Sobel aliases"

# The macOS runtime fills the local without retaining its address. Check
# that other escapes and a replacement function can still modify it.
for mode in -DNORMAL -DREPLACE; do
    build/ftftlc -O3 "$mode" study/apple_pair/fread.c -o "$d/reader"
    printf '\052\000\000\000\012\000\000\000' | "$d/reader"
done
echo "PASS runtime and replacement fread"
