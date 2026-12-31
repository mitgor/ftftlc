#!/bin/sh
# Run from the FTLC source root on Apple Silicon.
set -eu
mkdir -p build/gen
cc=build/ftlc-a64-macos
if [ ! -f "$cc" ]; then
    curl -fsSL https://rysana.com/ftlc/releases/0.5.9/ftlc-a64-macos -o "$cc"
fi
(cd build && grep ' ftlc-a64-macos$' ../checksums.txt | shasum -a 256 -c -)
chmod +x "$cc"
flags="-std=c++23 -O3 -DFTL_ARCH_A64 -DFTL_OS_MACOS -Isrc -Ibuild/gen"
"$cc" -std=c++23 -O3 src/tools/mkembed.cpp -o build/mkembed
build/mkembed src build/gen a64-macos
"$cc" $flags src/tools/mkimage.cpp -o build/mkimage
build/mkimage build/gen/libimage.bin build/gen/libimage_embed.cpp
"$cc" $flags src/unity.cpp -o build/candidate
