#!/bin/sh
# Pinned macOS arm64 archives from ESP-IDF v5.4.2 tools/tools.json.
set -eu
mkdir -p build
cd build
fetch_tool() {
    if [ ! -f "$1.tar.xz" ]; then
        curl -fL --retry 2 "$3" -o "$1.tar.xz.part"
        mv "$1.tar.xz.part" "$1.tar.xz"
    fi
    echo "$2  $1.tar.xz" | shasum -a 256 -c -
    tar xf "$1.tar.xz"
}
fetch_tool xtensa-esp-elf b9732bb3cdcd6a50420c25eb9a8d90eb1216a0a0a274c8ffd4c2037167b5081f \
    https://github.com/espressif/crosstool-NG/releases/download/esp-14.2.0_20241119/xtensa-esp-elf-14.2.0_20241119-aarch64-apple-darwin.tar.xz
fetch_tool qemu-xtensa fb4ca6be7b1a4dbcf153879cf0582300f974371def0826c0c5b728f12812ad08 \
    https://github.com/espressif/qemu/releases/download/esp-develop-9.0.0-20240606/qemu-xtensa-softmmu-esp_develop_9.0.0_20240606-aarch64-apple-darwin.tar.xz
