#!/bin/sh
# Run from the FTLC root.
set -eu
mkdir -p build/ia
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
sh study/ia32/build.sh
python3 study/prepare.py
python3 study/ia32/measure.py
python3 study/ia32/model.py
python3 study/ia32/check.py
