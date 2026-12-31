#!/bin/sh
set -eu
python3 study/x86/measure.py --replay
python3 study/x86/model.py
cmp build/x86/results.json study/x86/results/results.json
cmp build/x86/summary.csv study/x86/results/summary.csv
echo "All 24 reference traces and cycle estimates reproduced"
