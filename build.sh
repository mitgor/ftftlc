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
# Only replace a cached bootstrap from the previous pinned release.
case "$host" in
  x64-linux) old=e80741b5bb7e77bcecc54f1d6fbe25e79a3f8346f81d8655707805db6c42d30d ;;
  a64-linux) old=bac7dfcc8ebd01217f8e002634db1c745b67eeeadf9df2eaa3e2cf6b6e0f0eef ;;
  a64-macos) old=71eab335ec5b3bbb4eaaf2a30d8b0dd761892a4c21e5e1df530fdffff7f7f52a ;;
esac
digest() {
    if command -v sha256sum >/dev/null; then
        sha256sum < "$1"
    else
        shasum -a 256 < "$1"
    fi | awk '{print $1}'
}
expected=$(awk -v file="ftlc-$host" '$2 == file {print $1}' checksums.txt)
test "${#expected}" -eq 64
actual=
if [ -f "$cc" ]; then actual=$(digest "$cc"); fi
if [ ! -f "$cc" ] || [ "$actual" = "$old" ]; then
    part=$(mktemp "$cc.XXXXXX")
    trap 'rm -f "$part"' EXIT
    curl -fLsS --retry 3 "https://rysana.com/ftlc/releases/0.6.2/ftlc-$host" -o "$part"
    if [ "$(digest "$part")" != "$expected" ]; then echo "Invalid bootstrap download" >&2; exit 1; fi
    mv "$part" "$cc"
elif [ "$actual" != "$expected" ]; then
    echo "$cc does not match the pinned FTLC 0.6.2 checksum" >&2
    exit 1
fi
chmod +x "$cc"
if [ "${1:-}" = --bootstrap-only ]; then exit 0; fi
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
