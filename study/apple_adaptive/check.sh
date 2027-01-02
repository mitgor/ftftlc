#!/bin/sh
# Run after the standard Apple smoke build.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
python3 study/apple_adaptive/check.py
for opt in -O2 -O3 -Os; do
    for src in study/apple_adaptive/edges.c study/windows/blend_edges.c; do
        build/ftftlc "$opt" "$src" -o build/adaptive-edges
        build/adaptive-edges
    done
done
