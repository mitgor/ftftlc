#!/bin/sh
# Build the native driver and the independent ILP32 exporter from this checkout.
# --rpi5 builds just the board-specific ARM64 Linux driver on any host below.
set -eu
cd "$(dirname "$0")"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) host="a64-macos" ;;
  Linux-aarch64) host="a64-linux" ;;
  Linux-x86_64) host="x64-linux" ;;
  *) echo "See docs/build.md for other bootstrap hosts" >&2; exit 1 ;;
esac
mkdir -p build
cc=build/ftlc-$host
if [ ! -f "$cc" ]; then
    curl -fLsS --retry 3 "https://rysana.com/ftlc/releases/0.5.9/ftlc-$host" -o "$cc.part"
    mv "$cc.part" "$cc"
fi
(
    cd build
    if command -v sha256sum >/dev/null; then
        grep " ftlc-$host$" ../checksums.txt | sha256sum -c -
    else
        grep " ftlc-$host$" ../checksums.txt | shasum -a 256 -c -
    fi
)
chmod +x "$cc"
export FTLC_NOCACHE=1
bootstrap_compile() {
    if [ "$host" = a64-linux ]; then set -- -fsigned-char "$@"; fi
    "$cc" -std=c++23 -O3 "$@"
}
bootstrap_compile src/tools/mkembed.cpp -o build/ftftlc-mkembed
build_driver() {
    target=$1
    output=$2
    shift 2
    gen=build/$output-gen
    mkdir -p "$gen"
    case "$target" in
      a64-macos) set -- -DFTL_ARCH_A64 -DFTL_OS_MACOS "$@" ;;
      a64-linux) set -- -DFTL_ARCH_A64 -DFTL_OS_LINUX "$@" ;;
      x64-linux) set -- -DFTL_ARCH_X64 -DFTL_OS_LINUX "$@" ;;
      wasm32-wasi) set -- -DFTL_ARCH_WASM32 -DFTL_OS_WASI -DFTL_IA32_EXPORT "$@" ;;
    esac
    case "$target" in
      a64-*) set -- "$@" -DFTL_A64_SELECT_TABLES -DFTL_A64_PACKED -DFTL_A64_SHARE -DFTL_A64_UNROLL ;;
    esac
    build/ftftlc-mkembed src "$gen" "$target"
    bootstrap_compile "$@" -Isrc -I"$gen" src/tools/mkimage.cpp -o "$gen/mkimage"
    "$gen/mkimage" "$gen/libimage.bin" "$gen/libimage_embed.cpp"
    bootstrap_compile "$@" -Isrc -I"$gen" src/unity.cpp -o "build/$output"
    "build/$output" --version
}
if [ "${1:-}" = --rpi5 ]; then
    build_driver a64-linux ftftlc-rpi5 -DFTL_A64_RPI5
else
    build_driver "$host" ftftlc
    build_driver wasm32-wasi ftftlc-ilp32
fi
