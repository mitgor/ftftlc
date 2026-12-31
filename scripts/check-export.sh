#!/bin/sh
# Check the host exporter for every supported ILP32 profile.
set -eu
cd "$(dirname "$0")/.."
export FTLC_NOCACHE=1
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
echo 'int square(int x) {return x*x;}' > "$work/square.c"
for opt in ia32=i386 ia32=i486 ia32=pentium mcu-fast=esp32 mcu-fast=esp32s3 mcu-fast=rv32imc mcu=m0 mcu=m4 mcu=m33 mcu=m33net; do
    build/ftftlc-ilp32 -S -O3 "--emit-$opt" "$work/square.c" > "$work/test.ll"
    grep -q square "$work/test.ll"
    echo "PASS $opt"
done
