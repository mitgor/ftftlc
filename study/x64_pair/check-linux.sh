#!/bin/sh
# Exercise the shared x64 byte paths in ELF executables.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for source in study/windows/byte_variants.c study/windows/signed_dot.c \
    study/windows/packed_edges.c study/windows/wide_edges.c study/windows/panel_edges.c \
    study/apple_neon/windows.c study/apple_compress/expand.c study/apple_pair/remainders.c
do
    "${CC:-cc}" -O0 "$source" -o "$work/reference"
    "$work/reference" >"$work/expected"
    for flag in -pie -lockcputype -mno-avx512f -mno-avxvnni
    do
        build/ftftlc -O3 "$flag" "$source" -o "$work/test"
        "$work/test" >"$work/actual"
        cmp "$work/expected" "$work/actual"
    done
    echo "PASS $source"
done
for source in study/windows/dot_bounds.c study/windows/escape_bounds.c study/apple_release/windows.c
do
    for flag in -pie -lockcputype -mno-avx512f -mno-avxvnni
    do
        build/ftftlc -O3 "$flag" "$source" -o "$work/test"
        "$work/test" >/dev/null
    done
    echo "PASS $source"
done
