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
# Keep the timed processes separate from the compilation and emulator runs.
python3 benchmarks/suite/native_run.py
python3 benchmarks/apple.py
python3 benchmarks/cross.py
python3 benchmarks/suite/guest_run.py
python3 benchmarks/report.py --write
python3 benchmarks/report.py
python3 benchmarks/suite/report_suite.py --write
python3 benchmarks/suite/report_suite.py
