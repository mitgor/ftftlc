#!/bin/sh
# Run from the project root after installing study/requirements.txt.
set -eu
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
mkdir -p build/mcu study/nordic/results
unset CORES
sh study/nordic/build.sh
python3 study/prepare.py
python3 study/nordic/run.py
python3 study/nordic/check.py >build/nordic/check.txt
python3 study/nordic/probes.py >build/nordic/probes.txt
cp build/nordic/check.txt build/nordic/probes.txt study/nordic/results
python3 study/nordic/replay.py --write
python3 study/nordic/replay.py
