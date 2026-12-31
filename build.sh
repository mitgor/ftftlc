#!/bin/sh
# Build the native driver and the independent ILP32 exporter from this checkout.
set -eu
cd "$(dirname "$0")"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) host=a64-macos; native="-DFTL_ARCH_A64 -DFTL_OS_MACOS" ;;
  Linux-aarch64) host=a64-linux; native="-DFTL_ARCH_A64 -DFTL_OS_LINUX" ;;
  Linux-x86_64) host=x64-linux; native="-DFTL_ARCH_X64 -DFTL_OS_LINUX" ;;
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
common="-std=c++23 -O3"
if [ "$host" = a64-linux ]; then common="$common -fsigned-char"; fi
"$cc" $common src/tools/mkembed.cpp -o build/ftftlc-mkembed
build_driver() {
    target=$1
    output=$2
    gen=build/$output-gen
    mkdir -p "$gen"
    flags="$common $3 -Isrc -I$gen"
    build/ftftlc-mkembed src "$gen" "$target"
    "$cc" $flags src/tools/mkimage.cpp -o "$gen/mkimage"
    "$gen/mkimage" "$gen/libimage.bin" "$gen/libimage_embed.cpp"
    "$cc" $flags src/unity.cpp -o "build/$output"
    "build/$output" --version
}
if [ "$host" = a64-macos ]; then
    native="$native -DFTL_A64_SELECT_TABLES -DFTL_A64_PACKED -DFTL_A64_SHARE -DFTL_A64_UNROLL"
fi
build_driver "$host" ftftlc "$native"
build_driver wasm32-wasi ftftlc-ilp32 "-DFTL_ARCH_WASM32 -DFTL_OS_WASI -DFTL_IA32_EXPORT"
