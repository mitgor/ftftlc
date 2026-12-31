#!/bin/sh
# Use a local cross-GCC, otherwise unpack Homebrew bottles privately.
set -eu
if command -v arm-none-eabi-gcc >/dev/null; then exec arm-none-eabi-gcc "$@"; fi
d=build/mcu
for pkg in arm-none-eabi-gcc arm-none-eabi-binutils; do
if [ ! -d "$d/$pkg" ]; then
    export HOMEBREW_NO_AUTO_UPDATE=1
    brew fetch --force-bottle "$pkg" >&2
    tar xf "$(brew --cache --force-bottle "$pkg")" -C "$d"
fi
done
h=$(brew --prefix)
export DYLD_LIBRARY_PATH="$h/lib:$h/opt/libmpc/lib:$h/opt/isl/lib:$h/opt/mpfr/lib:$h/opt/gmp/lib:$h/opt/zstd/lib"
for bin in "$d"/arm-none-eabi-binutils/*/arm-none-eabi/bin; do export PATH="$PWD/$bin:$PATH"; done
exec "$d"/arm-none-eabi-gcc/*/bin/arm-none-eabi-gcc "$@"
