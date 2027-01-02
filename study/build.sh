#!/bin/sh
# Run from the FTLC source root on Apple Silicon.
set -eu
mkdir -p build/gen
cc=build/ftlc-a64-macos
sh build.sh --bootstrap-only
flags="-std=c++23 -O3 -DFTL_ARCH_A64 -DFTL_OS_MACOS -Isrc -Ibuild/gen"
"$cc" -std=c++23 -O3 src/tools/mkembed.cpp -o build/mkembed
build/mkembed src build/gen a64-macos
"$cc" $flags src/tools/mkimage.cpp -o build/mkimage
build/mkimage build/gen/libimage.bin build/gen/libimage_embed.cpp
"$cc" $flags src/unity.cpp -o build/candidate
