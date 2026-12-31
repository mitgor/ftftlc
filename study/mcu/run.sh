#!/bin/sh
# Run from the FTLC root, with the study requirements installed.
set -eu
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
unset VARIANTS
sh study/mcu/tools.sh
sh study/mcu/build.sh
python3 study/prepare.py
python3 study/mcu/compile.py
python3 study/mcu/check.py >build/mcu/check.log
python3 study/mcu/trace.py
python3 study/mcu/model.py
python3 study/mcu/verify.py
cp build/mcu/check.log study/mcu/results/check.txt
