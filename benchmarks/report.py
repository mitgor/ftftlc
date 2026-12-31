"""Recompute the public tables directly from checked-in raw observations."""

import argparse
import csv
import hashlib
import io
import json
from pathlib import Path
import statistics

RESULTS = Path("benchmarks/results")
CODEC = "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"
PLATFORMS = {
    "apple": "Apple M4 Max · ARM64",
    "i386": "Intel 80386",
    "i486": "Intel 80486",
    "pentium": "Intel Pentium P5",
    "esp32": "ESP32 · Xtensa LX6",
    "esp32s3": "ESP32-S3 · Xtensa LX7",
    "rv32imc": "ESP32-C3 · RV32IMC",
    "m0": "Nordic nRF51 · Cortex-M0",
    "m4": "Nordic nRF52 · Cortex-M4",
    "m33": "nRF5340 application / nRF54L15 · M33 DSP",
    "m33net": "nRF5340 network · M33 no DSP",
}
LABELS = ("ftftlc", "ftlc", "clang", "gcc")
START, END = "<!-- benchmark:start -->", "<!-- benchmark:end -->"


def apple(data, label):
    samples = data["samples"][label]
    assert data["rounds"] == 24 and data["calls_per_phase"] == 4096
    assert data["cpu"].startswith("Apple ")
    assert (
        data["driver"]
        == hashlib.sha256(Path("study/apple/driver.c").read_bytes()).hexdigest()
    )
    a, b = ([row[1] for row in samples[p]] for p in ("encode", "decode"))
    assert len(a) == len(b) == data["rounds"]
    paired = [x + y for x, y in zip(a, b, strict=True)]
    values = []
    for phase, series in zip(
        ("encode", "decode", "combined"), (a, b, paired), strict=True
    ):
        median = statistics.median(series) * 4 / data["calls_per_phase"]
        assert median == data["median_per_four_members"][label][phase]["retired"]
        values.append(round(median))
    return values


def cross(data, label):
    row = data["builds"]["base" if label == "ftlc" else label]
    cases = row["cases"]
    assert len(cases) == 8 and all(isinstance(v, int) and v > 0 for v in cases.values())
    enc, dec = (
        sum(cases[k + "-" + op] for k in ("repeat", "source", "binary", "noise"))
        for op in ("encode", "decode")
    )
    assert enc + dec == row["instructions"]
    if label == "ftlc":
        assert "-base" in row["option"]
    elif label == "ftftlc":
        assert "-base" not in row["option"]
    return enc, dec, enc + dec


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    lines = ["| Platform | FTFTLC | FTLC¹ | Clang | GCC |", "|---|---:|---:|---:|---:|"]
    buf = io.StringIO()
    table = csv.writer(buf, lineterminator="\n")
    table.writerow(
        [
            "cpu",
            "compiler",
            "method",
            "encode",
            "decode",
            "round_trip",
            "ftftlc_reduction_pct",
        ]
    )
    for cpu, title in PLATFORMS.items():
        data = json.loads((RESULTS / (cpu + ".json")).read_text())
        assert data["codec_sha256"] == CODEC
        if cpu == "apple":
            title = data["cpu"] + " · ARM64"
        else:
            assert data["cpu"] == cpu
        totals = []
        for label in LABELS:
            if cpu == "apple":
                enc, dec, n = apple(data, label)
                method = "hardware"
            else:
                enc, dec, n = cross(data, label)
                method = "qemu" if cpu.startswith("esp") else "unicorn"
            totals.append(n)
            name = "ftlc+exporter" if cpu != "apple" and label == "ftlc" else label
            table.writerow(
                [cpu, name, method, enc, dec, n, f"{100 * (1 - totals[0] / n):.2f}"]
            )
        lines.append("| " + title + " | " + " | ".join(f"{n:,}" for n in totals) + " |")
    md = Path("readme.md")
    text = md.read_text()
    before, rest = text.split(START)
    _, after = rest.split(END)
    updated = before + START + "\n" + "\n".join(lines) + "\n" + END + after
    for path, content in [
        (md, updated),
        (RESULTS / "instructions.csv", buf.getvalue()),
    ]:
        if args.write:
            path.write_text(content)
        elif path.read_text() != content:
            raise SystemExit(
                f"{path} differs from raw data. Run python3 benchmarks/report.py --write"
            )
    print(
        f"Verified {len(PLATFORMS)} configurations and {len(PLATFORMS) * len(LABELS)} totals"
    )


if __name__ == "__main__":
    main()
