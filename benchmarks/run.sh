#!/bin/sh
# Apple Silicon, Python environment from study/requirements.txt.
set -eu
cd "$(dirname "$0")/.."
sh build.sh
python3 study/prepare.py
mkdir -p build/ia
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
sh study/mcu/tools.sh
python3 benchmarks/apple.py
python3 benchmarks/cross.py
python3 benchmarks/report.py --write
python3 benchmarks/report.py
