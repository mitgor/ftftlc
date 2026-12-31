#!/bin/sh
# Use a local cross-GCC, otherwise unpack Homebrew bottles privately.
set -eu
if command -v i686-elf-gcc >/dev/null; then exec i686-elf-gcc "$@"; fi
d=build/ia
if [ ! -d "$d/i686-elf-gcc" ]; then
    export HOMEBREW_NO_AUTO_UPDATE=1
    brew fetch --force-bottle i686-elf-gcc >&2
    tar xf "$(brew --cache --force-bottle i686-elf-gcc)" -C "$d"
fi
h=$(brew --prefix)
export DYLD_LIBRARY_PATH="$h/lib:$h/opt/libmpc/lib:$h/opt/mpfr/lib:$h/opt/gmp/lib:$h/opt/zstd/lib"
exec "$d"/i686-elf-gcc/*/bin/i686-elf-gcc "$@"
