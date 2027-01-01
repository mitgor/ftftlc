"""Render the four extended workloads from the same run as the 15-task chart."""

import json
from pathlib import Path
from statistics import quantiles
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "benchmarks/extended"))
from summary import DETAILS, LABELS, core


def chart(run, revision):
    rows = {}
    for name in DETAILS:
        rows[name] = []
        for label in LABELS:
            samples = run["results"][name][label]["samples"]
            times = [s["cpu_ns"] / s["repeats"] / 1000 for s in samples]
            q1, med, q3 = quantiles(times, n=4, method="inclusive")
            rows[name].append(dict(cpu_us=med, cpu_us_q1=q1, cpu_us_q3=q3))
    core.WORK = DETAILS
    svg = core.svg(run["cpu"] + " · ARM64 · FTFTLC " + revision, rows)
    # Match the four-row layout used in benchmarks/extended/summary.py.
    return (
        svg.replace('height="636"', 'height="552"')
        .replace("1120 636", "1120 552")
        .replace("M32 564h", "M32 480h")
        .replace('y="605"', 'y="521"')
    )


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    grouped = "--groups" in sys.argv
    wide = "--wide" in sys.argv
    cursor = "--cursor" in sys.argv
    if cursor:
        HERE = HERE.parent / "apple_cursor"
    elif wide:
        HERE = HERE.parent / "apple_wide"
    elif grouped:
        HERE = HERE.parent / "apple_groups"
    output = chart(json.loads((HERE / "run.json").read_text()), "aaa0db6" if cursor else "ebb4856" if wide else "5c5f9e6" if grouped else "2dedd62")
    path = HERE / "cpu.svg"
    if "--write" in sys.argv:
        path.write_text(output)
    else:
        assert path.read_text() == output
