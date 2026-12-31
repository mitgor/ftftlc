#!/bin/sh
# From the FTLC root, with the study packages in the active Python environment.
set -eu
mkdir -p study/xtensa/results
sh study/mcu/tools.sh --xtensa-only
sh study/xtensa/build.sh
python3 study/prepare.py
python3 study/xtensa/run.py
python3 study/xtensa/check.py >build/xt/check.txt
cp build/xt/check.txt study/xtensa/results/check.txt
python3 study/xtensa/replay.py --write
python3 study/xtensa/replay.py
