#!/bin/sh
# Run from this directory. The DSP checkout supplies the frozen C file,
# prepared taps and its own GNU vector emulation of a few NEON intrinsics.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
before=$1
after=$2
dsp=$3
exp=$dsp/experiments/ftftlc-pi5
out=.work/replay
mkdir -p "$out/shim"
cp "$exp/vector.h" "$out/shim/arm_neon.h"
cp "$exp/.work/params.h" "$dsp/src/rescue/fir_cached.c" "$out/"
cp runner.c edges.c check.c "$out/"
build() {
    "$1" -mcpu=rpi5 -O3 -I"$out/shim" -I"$out" "$2" "$out/fir_cached.c" "$out/$3.c" -o "$out/$4"
}
build "$before" -U__ARM_NEON runner portable.before
build "$before" -D__ARM_NEON=1 runner vector.before
build "$after" -U__ARM_NEON runner portable.after
build "$after" -D__ARM_NEON=1 runner vector.after
build "$after" -U__ARM_NEON edges portable.edges
build "$after" -D__ARM_NEON=1 edges vector.edges
"$after" -mcpu=rpi5 -O3 "$out/check.c" -o "$out/check"
cp verify.sh "$out/"
