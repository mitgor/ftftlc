#!/bin/sh
set -eu
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
sh study/x86/build.sh
if [ ! -f build/ir960/ports/rtems/gzip/results.json ] || [ ! -f build/cases.bin ] || [ ! -f build/codec.c ]; then
    python3 study/prepare.py
fi
python3 study/x86/measure.py
python3 study/x86/model.py
python3 study/x86/check.py >build/x86/check.txt
python3 study/x86/size.py >>build/x86/check.txt
cat build/x86/check.txt
