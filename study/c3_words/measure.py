"""Reconcile the C3 binaries with the suite and price their instruction traces."""

import argparse
import csv
import io
import json
import sys
from collections import Counter
from pathlib import Path

import unicorn as uc
from elftools.elf.elffile import ELFFile

sys.path[:0] = ["study", "study/mcu", "benchmarks/suite"]
import model
from bench import END, PACK, SCRATCH, SRC, Machine
from inputs import LABELS, fixtures, sha

CPU = "rv32imc"
HERE = Path(__file__).parent
KEYS = (
    "instructions",
    "cycles",
    "loads",
    "stores",
    "multiply",
    "taken",
    "load_use",
    "instruction_bytes",
)


def kernels(stem, cases):
    binary = stem.with_suffix(".elf")
    with binary.open("rb") as f:
        symtab = ELFFile(f).get_section_by_name(".symtab")
        sizes = {s.name: s["st_size"] for s in symtab.iter_symbols()}
    ins = model.parse(stem.with_suffix(".asm"))
    m = Machine(CPU, binary)
    pcs = []
    m.cpu.hook_add(uc.UC_HOOK_CODE, lambda c, pc, size, d: pcs.append(pc))
    for name in ("decimal", "histogram", "fir", "heapsort"):
        data, n, coeff, expected = cases[name]
        m.cpu.mem_write(SRC, data)
        m.cpu.mem_write(SCRATCH, coeff)
        m.cpu.mem_write(PACK, bytes(len(expected) + 4))
        pcs.clear()
        size = m.invoke(name, [SRC, n, PACK, SCRATCH])
        assert size * 4 == len(expected)
        assert m.cpu.mem_read(PACK, size * 4 + 4) == expected + bytes(4)
        edges = Counter(zip(pcs, pcs[1:] + [END], strict=True))
        totals, _, _ = model.assess(
            CPU, ins, [(a, b, n) for (a, b), n in edges.items()]
        )
        assert len(pcs) == totals["instructions"]
        yield name, sizes[name], totals


def collect(root, labels):
    cases, _ = fixtures()
    suite = root / "build/suite" / CPU
    model.D = root / "build/compare" / CPU
    builds = json.loads((root / "build/suite/rv32imc.json").read_text())["builds"]
    gz = json.loads((root / "benchmarks/results/rv32imc.json").read_text())["builds"]
    if root == Path("."):
        published = json.loads(Path("benchmarks/results/kernels.json").read_text())
        assert builds == published["targets"][CPU]["builds"]
    for label in labels:
        key = label if label != "ftlc" else "ftlc+exporter"
        tag = label if label != "ftlc" else "base"
        stem = suite / f"{CPU}-{label}"
        codec = model.D / f"{CPU}-{tag}"
        assert (
            sha(stem.with_suffix(".elf").read_bytes()) == builds[key]["binary_sha256"]
        )
        assert sha(codec.with_suffix(".elf").read_bytes()) == gz[tag]["binary_sha256"]
        for name, size, totals in kernels(stem, cases):
            assert totals["instructions"] == builds[key]["instructions"][name]
            yield name, key, size, 0, totals
        report = model.model(CPU, tag)
        assert {k: v["instructions"] for k, v in report["cases"].items()} == gz[tag][
            "cases"
        ]
        yield "gzip", key, report["code"], report["constants"], report["total"]


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--write", action="store_true", help="replace published CSV and kernel listings"
    )
    parser.add_argument(
        "--previous",
        type=Path,
        help="print FTFTLC data from a second checkout after running both suites there",
    )
    args = parser.parse_args()
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["workload", "compiler", "text_bytes", "constant_bytes", *KEYS])
    for name, label, size, ro, total in collect(
        args.previous or Path("."), ["ftftlc"] if args.previous else LABELS
    ):
        writer.writerow([name, label, size, ro, *[total[k] for k in KEYS]])
    print(buf.getvalue(), end="")
    if args.previous:
        assert buf.getvalue() == (HERE / "previous.csv").read_text()
        return
    files = {HERE / "results.csv": buf.getvalue()}
    for label in LABELS:
        path = Path(f"build/suite/{CPU}/{CPU}-{label}.asm")
        files[HERE / "asm" / (label + ".asm")] = (
            "\n".join(line.rstrip() for line in path.read_text().strip().splitlines())
            + "\n"
        )
    for path, text in files.items():
        if args.write:
            path.parent.mkdir(exist_ok=True)
            path.write_text(text)
        else:
            assert path.read_text() == text, path


if __name__ == "__main__":
    main()
