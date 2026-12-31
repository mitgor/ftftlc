#!/bin/sh
# From the FTLC root, with the study packages in the active Python environment.
set -eu
mkdir -p study/lx/results
sh study/mcu/tools.sh --xtensa-only
sh study/lx/build.sh
if [ ! -f build/codec.c ] || [ ! -f build/cases.bin ] || [ ! -f build/ir960/ports/rtems/gzip/results.json ]; then
    python3 study/prepare.py
fi
python3 study/lx/run.py
python3 study/lx/check.py >build/lx/check.txt
cp build/lx/check.txt study/lx/results/check.txt
python3 study/lx/replay.py --write
python3 study/lx/replay.py
python3 study/lx/hot.py
