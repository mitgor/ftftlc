#!/bin/sh
# From the repository root, with the Python environment activated.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
sh study/build.sh
python study/bench.py
python study/test.py
python study/esp.py
python study/controls.py
python study/summary.py
