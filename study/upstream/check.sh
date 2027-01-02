#!/bin/sh
# Run from the checkout root after the native build.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
cc=build/ftftlc
"$cc" -std=c++23 -O3 study/upstream/release.cpp -o build/release-check
build/release-check
for opt in -O2 -Os -O3; do
    "$cc" "$opt" study/upstream/lanes.c -o build/lane-check
    build/lane-check
done
if [ "$(uname -s)-$(uname -m)" = Darwin-arm64 ]; then
    otool -tvV build/lane-check > build/lanes.s
    for op in udot fcvtl fcvtl2 fcvtn fcvtn2; do
        grep -Eq "[[:space:]]$op[.[:space:]]" build/lanes.s
    done
    "$cc" -O3 -march=armv8-a+nodotprod study/upstream/lanes.c -o build/lane-check
    build/lane-check
fi
echo "PASS C++ copy construction, JSON, compression, reductions and vector conversions"
