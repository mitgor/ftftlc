"""Measure both Xtensa targets. Run after the core and extension guest runners."""

import argparse
import csv
import io
import json
import sys
from pathlib import Path

from elftools.elf.elffile import ELFFile
from profile_xt import trace_calls

sys.path[:0] = ["benchmarks/extended", "benchmarks/suite", "study"]
import cases as extra
from inputs import LABELS, NAMES, fixtures, sha
from lx import run as lx

HERE = Path(__file__).parent
KEYS = (
    "instructions",
    "cycles",
    "loads",
    "stores",
    "multiply",
    "load_use",
    "taken",
    "hardware_loop_back",
    "split_target",
    "instruction_bytes",
)


def kernels(cpu, label, d, ref, inputs, names, reuse):
    lx.D = d
    stem = d / f"{cpu}-{label}"
    elf = stem.with_suffix(".elf")
    assert sha(elf.read_bytes()) == ref["binary_sha256"], elf
    if reuse:
        edges = json.loads(stem.with_suffix(".edges").read_text())
        with elf.open("rb") as f:
            sizes = {
                s.name: s["st_size"]
                for s in ELFFile(f).get_section_by_name(".symtab").iter_symbols()
            }
    else:
        sizes, edges = trace_calls(cpu, stem, names, inputs)
    lx.align_listing(cpu, label)
    ins = lx.model.parse(stem.with_suffix(".asm"))
    for name in names:
        totals, _, _ = lx.model.assess(cpu, ins, edges[name])
        assert totals["instructions"] == ref["instructions"][name], (cpu, label, name)
        yield name, sizes[name], 0, totals


def collect(root, previous, reuse, files):
    inputs, _ = fixtures()
    for cpu in lx.CPUS:
        raw = root / "benchmarks/results"
        suite = root / "build/suite" / cpu
        refs = json.loads((root / f"build/suite/{cpu}.json").read_text())["builds"]
        gz = json.loads((raw / (cpu + ".json")).read_text())["builds"]
        if not previous:
            extra_refs = json.loads((extra.OUT / "guests.json").read_text())["targets"][
                cpu
            ]["builds"]
            assert (
                refs
                == json.loads((raw / "kernels.json").read_text())["targets"][cpu][
                    "builds"
                ]
            )
        for label in ["ftftlc"] if previous else LABELS:
            key = "ftlc+exporter" if label == "ftlc" else label
            tag = "base" if label == "ftlc" else label
            records = list(
                kernels(cpu, label, suite, refs[key], inputs, NAMES[:4], reuse)
            )
            lx.model.D = root / "build/compare" / cpu
            binary = lx.model.D / f"{cpu}-{tag}.elf"
            assert sha(binary.read_bytes()) == gz[tag]["binary_sha256"]
            report = lx.model.model(cpu, tag)
            assert {k: v["instructions"] for k, v in report["cases"].items()} == gz[
                tag
            ]["cases"]
            records.append(
                ("gzip", report["code"], report["constants"], report["total"])
            )
            if not previous:
                records.extend(
                    kernels(
                        cpu,
                        label,
                        extra.D / cpu,
                        extra_refs[key],
                        extra.fixtures(),
                        extra.NAMES,
                        True,
                    )
                )
                if cpu == "esp32" or label == "ftftlc":
                    listing = (
                        (suite / f"{cpu}-{label}.asm")
                        .read_text()
                        .split("Disassembly of section .codec:")[1]
                    )
                    files[HERE / "asm" / f"{cpu}-{label}.asm"] = (
                        "\n".join(
                            line.rstrip() for line in listing.strip().splitlines()
                        )
                        + "\n"
                    )
            for name, size, constants, totals in records:
                yield [cpu, name, key, size, constants, *[totals[k] for k in KEYS]]
            print(cpu, key, "validated", flush=True, file=sys.stderr)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--previous", type=Path, help="second checkout with original five runs"
    )
    parser.add_argument("--write", action="store_true")
    parser.add_argument(
        "--reuse",
        action="store_true",
        help="use existing QEMU edges for the four core kernels",
    )
    args = parser.parse_args()
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(
        ["target", "workload", "compiler", "text_bytes", "constant_bytes", *KEYS]
    )
    files = {}
    writer.writerows(
        collect(args.previous or Path("."), bool(args.previous), args.reuse, files)
    )
    files[HERE / ("previous.csv" if args.previous else "results.csv")] = buf.getvalue()
    for path, text in files.items():
        if args.write:
            path.parent.mkdir(exist_ok=True)
            path.write_text(text)
        else:
            assert path.read_text() == text, path


if __name__ == "__main__":
    main()
