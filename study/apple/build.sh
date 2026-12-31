#!/bin/sh
# From the FTLC root, use the same release bootstrap for both builds.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build/m4
sh study/build.sh
cp build/candidate build/m4/plain
build/ftlc-a64-macos -std=c++23 -O3 -DFTL_ARCH_A64 -DFTL_OS_MACOS \
    -DFTL_A64_SELECT_TABLES -Isrc -Ibuild/gen src/unity.cpp -o build/m4/candidate
python3 study/prepare.py
