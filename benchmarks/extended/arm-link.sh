#!/bin/sh
# Use only the logical shift helper. Pulling in the full ARM archive
# would also select a hosted exception unwinder for .ARM.exidx.
set -eu
runtime=$(study/mcu/arm.sh -mcpu="$ARM_CORE" -mthumb -mfloat-abi=soft -print-libgcc-file-name)
tmp=$(mktemp -d)
trap 'rm -f "$tmp/shift.o"; rmdir "$tmp"' EXIT
"${LLVM_BIN:-/opt/homebrew/opt/llvm/bin}/llvm-ar" p "$runtime" _lshrdi3.o > "$tmp/shift.o"
"$ARM_LLD" "$@" "$tmp/shift.o"
