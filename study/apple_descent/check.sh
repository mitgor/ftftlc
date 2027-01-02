#!/bin/sh
# Run after the Apple standard smoke build.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/apple-descent
mkdir -p "$d"
clang -O0 study/rpi5/sad.c -o "$d/reference"
"$d/reference" > "$d/expected"
for opt in -O2 -O3 -Os -march=armv8-a+nodotprod; do
    build/ftftlc -O3 "$opt" study/rpi5/heap.c -o "$d/heap"
    "$d/heap"
    build/ftftlc -O3 "$opt" study/rpi5/sad.c -o "$d/sad"
    "$d/sad" > "$d/actual"
    cmp "$d/expected" "$d/actual"
    echo "PASS guarded heap lengths and SAD tails $opt"
done

# One comparison feeds three selections in the paired descent.
otool -tvV build/standard/native/ftftlc > "$d/native.s"
awk '
    $2 == "cinc" && $NF == "lo" { index_select = NR }
    $2 == "csinc" && NR == index_select + 1 && $NF == "lo" { next_select = NR }
    $2 == "csel" && NR == next_select + 1 && $NF == "lo" { found = 1 }
    END { if (!found) exit 1 }
' "$d/native.s"

# Each quartet streams 16 cache-line-sized groups from one plane.
# Check the other plane stays on paired loads and both chains use UDOT.
otool -tvV build/standard/c/ftftlc > "$d/c.s"
awk '
    $2 == "ld1.16b" && $NF == "#64" { groups++ }
    groups && $2 == "ldp" && $3 ~ /^q/ { pairs++ }
    groups && $2 == "uabd.16b" { differences++ }
    groups && $2 == "udot.4s" { dots++ }
    groups && $2 == "str" && $3 ~ /^q/ { exit }
    END { if (groups != 16 || pairs != 32 || differences != 64 || dots != 64) exit 1 }
' "$d/c.s"
