#!/bin/sh
# Run from the FTLC root.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/arm64
mkdir -p "$d"
sh study/build.sh
flags="-std=c++23 -O3 -DFTL_ARCH_A64 -DFTL_OS_MACOS -DFTL_A64_SELECT_TABLES -Isrc -Ibuild/gen"
packed="-DFTL_A64_PACKED -DFTL_A64_SHARE"
cc=build/ftlc-a64-macos
"$cc" $flags src/unity.cpp -o "$d/prev"
"$cc" $flags $packed -DFTL_A64_UNROLL src/unity.cpp -o "$d/speed"
"$cc" $flags $packed -DFTL_A64_TINY src/unity.cpp -o "$d/size"
"$d/speed" $flags $packed -DFTL_A64_UNROLL src/unity.cpp -o "$d/repro"
mkdir -p "$d/selfhost"
"$d/speed" -O3 -Ibuild study/apple/driver.c -o "$d/speed-run"
"$d/repro" -O3 -Ibuild study/apple/driver.c -o "$d/selfhost/speed-run"
cmp "$d/speed-run" "$d/selfhost/speed-run"
echo 'Self-hosted compiler reproduced speed executable'
