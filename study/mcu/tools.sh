#!/bin/sh
# Apple Silicon archives from ESP-IDF v5.4.2.
set -eu
if [ ! -x build/xtensa-esp-elf/bin/xtensa-esp32-elf-gcc ] || [ ! -x build/qemu/bin/qemu-system-xtensa ]; then
    sh study/esp-tools.sh
fi
mkdir -p build/mcu
cd build/mcu
fetch_archive() {
    if [ ! -f "$1.tar.xz" ]; then
        curl -fL --retry 3 "$3" -o "$1.tar.xz.part"
        mv "$1.tar.xz.part" "$1.tar.xz"
    fi
    echo "$2  $1.tar.xz" | shasum -a 256 -c -
    if [ ! -d "$1/bin" ]; then tar xf "$1.tar.xz"; fi
}
fetch_archive esp-clang 5d2e187ef40ecc9996630a7c6efcc19bdfd32ec4ce8cc4dd3014cd24e7016560 \
    https://github.com/espressif/llvm-project/releases/download/esp-18.1.2_20240912/clang-esp-18.1.2_20240912-aarch64-apple-darwin.tar.xz
if [ "${1:-}" = --xtensa-only ]; then exit 0; fi
fetch_archive riscv32-esp-elf b0e54a077c8abd261a588ee96b4079a95218ad9c3124b70ef7275c5de262277d \
    https://github.com/espressif/crosstool-NG/releases/download/esp-14.2.0_20241119/riscv32-esp-elf-14.2.0_20241119-aarch64-apple-darwin.tar.xz
