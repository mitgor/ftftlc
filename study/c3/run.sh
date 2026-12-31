#!/bin/sh
# Run at the FTLC source root with study/requirements.txt installed.
set -eu
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
mkdir -p build/mcu study/c3/results
if [ ! -x build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc ]; then
    (
        cd build/mcu
        curl -fL --retry 3 https://github.com/espressif/crosstool-NG/releases/download/esp-14.2.0_20241119/riscv32-esp-elf-14.2.0_20241119-aarch64-apple-darwin.tar.xz -o riscv32-esp-elf.tar.xz
        echo 'b0e54a077c8abd261a588ee96b4079a95218ad9c3124b70ef7275c5de262277d  riscv32-esp-elf.tar.xz' | shasum -a 256 -c -
        tar xf riscv32-esp-elf.tar.xz
    )
fi
sh study/c3/build.sh
python3 study/prepare.py
python3 study/c3/measure.py
python3 study/c3/check.py > study/c3/results/check.txt
python3 study/c3/probes.py > study/c3/results/probes.txt
