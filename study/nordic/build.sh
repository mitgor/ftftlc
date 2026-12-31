#!/bin/sh
set -eu
d=build/nordic
mkdir -p "$d/gen"
cc=build/ftlc-a64-macos
if [ ! -f "$cc" ]; then
    curl -fsSL https://rysana.com/ftlc/releases/0.5.9/ftlc-a64-macos -o "$cc"
fi
(cd build && grep ' ftlc-a64-macos$' ../checksums.txt | shasum -a 256 -c -)
chmod +x "$cc"
export FTLC_NOCACHE=1
flags="-std=c++23 -O3 -DFTL_ARCH_WASM32 -DFTL_OS_WASI -DFTL_IA32_EXPORT -Isrc -I$d/gen"
if [ ! -f "$d/gen/libimage_embed.cpp" ]; then
    "$cc" -std=c++23 -O3 src/tools/mkembed.cpp -o "$d/mkembed"
    "$d/mkembed" src "$d/gen" wasm32-wasi
    "$cc" $flags src/tools/mkimage.cpp -o "$d/mkimage"
    "$d/mkimage" "$d/gen/libimage.bin" "$d/gen/libimage_embed.cpp"
fi
"$cc" $flags src/unity.cpp -o "$d/ftftlc-ilp32"
