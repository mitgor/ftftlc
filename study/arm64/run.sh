#!/bin/sh
# From the repository root on Apple Silicon. See README for the Python dependencies.
set -eu
py=${PYTHON:-build/venv/bin/python}
if [ ! -f build/codec.c ] || [ ! -f build/cases.bin ] || [ ! -f build/ir960/ports/rtems/gzip/results.json ]; then
    "$py" study/prepare.py
fi
sh study/arm64/build.sh
"$py" study/arm64/measure.py
"$py" study/arm64/analyze.py
"$py" study/arm64/validate.py > build/arm64/check.txt
cat build/arm64/check.txt
