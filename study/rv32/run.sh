#!/bin/sh
# Run at the FTLC source root with study/requirements.txt installed.
set -eu
export LLVM_BIN="${LLVM_BIN:-$(brew --prefix llvm)/bin}"
if [ -z "${LLD:-}" ] && ! command -v ld.lld >/dev/null && [ ! -x build/local-lld ]; then
    export LLD="$(brew --prefix lld)/bin/ld.lld"
fi
mkdir -p build/mcu study/rv32/results
if [ ! -x build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc ]; then
    (
        cd build/mcu
        curl -fL --retry 3 https://github.com/espressif/crosstool-NG/releases/download/esp-14.2.0_20241119/riscv32-esp-elf-14.2.0_20241119-aarch64-apple-darwin.tar.xz -o riscv32-esp-elf.tar.xz
        echo 'b0e54a077c8abd261a588ee96b4079a95218ad9c3124b70ef7275c5de262277d  riscv32-esp-elf.tar.xz' | shasum -a 256 -c -
        tar xf riscv32-esp-elf.tar.xz
    )
fi
if [ ! -f build/codec.c ] || [ ! -f build/cases.bin ] || [ ! -f build/ir960/ports/rtems/gzip/results.json ]; then
    python3 study/prepare.py
fi
sh study/rv32/build.sh
python3 study/rv32/benchmark.py
python3 study/rv32/validate.py > study/rv32/results/check.txt
cat study/rv32/results/check.txt
python3 study/rv32/replay.py
