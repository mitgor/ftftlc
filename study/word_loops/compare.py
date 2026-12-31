"""Recompute the before/after comparison from native samples in this checkout."""

import json
import statistics
import subprocess as sp
from pathlib import Path

BASE = "bf81ac3be7784bd690fc9f0343fb825fc3327c21"
RAW = Path("benchmarks/results/sustained.json")
WORK = {
    "fir": "16-tap FIR",
    "histogram": "Byte histogram",
    "decimal": "Decimal parsing",
    "heapsort": "Heapsort",
    "gzip": "Gzip round trip",
}


def median(data, task, name, key):
    rows = data["results"][task][name]["samples"]
    assert len(rows) == 10 and all(r["cpu_ns"] >= 2_000_000_000 for r in rows)
    return statistics.median(r[key] / r["iterations"] for r in rows)


def compare():
    old = json.loads(sp.check_output(["git", "show", f"{BASE}:{RAW}"]))
    new = json.loads(RAW.read_bytes())
    for key in ("cpu", "macos", "versions", "sources"):
        assert old[key] == new[key], key
    for label in ("ftlc", "clang", "gcc"):
        assert old["binaries"][label] == new["binaries"][label], label
    for task in WORK:
        for label in new["binaries"]:
            for key in ("input_sha256", "output_sha256"):
                assert (
                    old["results"][task][label][key] == new["results"][task][label][key]
                )
    print(
        "| Task | Previous instructions | New instructions | Previous µs | New µs | Previous / new CPU time |"
    )
    print("|---|---:|---:|---:|---:|---:|")
    for task, title in WORK.items():
        a, b = [median(r, task, "ftftlc", "instructions") for r in (old, new)]
        x, y = [median(r, task, "ftftlc", "cpu_ns") / 1000 for r in (old, new)]
        print(f"| {title} | {a:,.0f} | {b:,.0f} | {x:.3f} | {y:.3f} | {x / y:.2f}× |")
    for key, unit in (
        ("instructions", "retired instructions"),
        ("cpu_ns", "CPU µs"),
        ("wall_ns", "elapsed µs"),
        ("cycles", "cycles"),
    ):
        print()
        print(f"| Task · {unit} | FTFTLC | FTLC | Clang | GCC |")
        print("|---|---:|---:|---:|---:|")
        for task, title in WORK.items():
            values = [
                median(new, task, k, key) for k in ("ftftlc", "ftlc", "clang", "gcc")
            ]
            row = [
                f"{v / 1000:.3f}" if key.endswith("_ns") else f"{v:,.0f}"
                for v in values
            ]
            print("| " + title + " | " + " | ".join(row) + " |")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    compare()
