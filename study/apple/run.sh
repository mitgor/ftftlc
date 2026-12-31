#!/bin/sh
# From the FTLC root, with the compiler patch applied.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
sh study/apple/build.sh
python3 study/apple/native.py
python3 study/apple/check.py
mkdir -p build/m4/repro
build/m4/candidate -std=c++23 -O3 -DFTL_ARCH_A64 -DFTL_OS_MACOS \
    -DFTL_A64_SELECT_TABLES -Isrc -Ibuild/gen src/unity.cpp -o build/m4/repro/candidate
build/m4/repro/candidate -O3 -Ibuild study/apple/driver.c -o build/m4/repro/candidate-run
cmp build/m4/candidate-run build/m4/repro/candidate-run
echo "Self-hosted compiler reproduced the benchmark executable."
