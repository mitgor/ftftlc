"""Rebuild one ILP32 target at a time, keeping profiles and traces isolated."""

import json
import os
from pathlib import Path
import subprocess as sp
import sys

sys.path.insert(0, "study")
from ia32 import measure as x86, model as x86model
from lx import run as lx
from c3 import measure as rv
from prepare import digest

if not __debug__:
    raise RuntimeError("Enable Python assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
targets = (*x86.CPUS, *lx.compile.CPUS)
profiles = ("ftftlc", "base", "clang", "gcc")


def version(*args):
    return sp.check_output([*args, "--version"], text=True).splitlines()[0]


def measure(cpu):
    assert cpu in targets
    d = Path("build/compare") / cpu
    d.mkdir(exist_ok=True, parents=True)
    compiler = Path("build/ftftlc-ilp32")
    link = d / compiler.name
    if not link.exists():
        link.symlink_to(compiler.resolve())
    assert link.samefile(compiler)
    lx.D = lx.compile.D = lx.trace.D = lx.model.D = rv.D = x86.D = x86model.D = d
    if cpu in x86.CPUS:
        sp.run(
            ["c++", "-std=c++17", "-O3", "study/ia32/replay.cpp", "-o", d / "replay"],
            check=True,
        )
        gcc = x86.CC
    elif cpu in lx.CPUS:
        gcc = f"build/xtensa-esp-elf/bin/xtensa-{cpu}-elf-gcc"
    elif cpu == "rv32imc":
        gcc = "build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc"
    else:
        gcc = "study/mcu/arm.sh"
    llvm = lx.compile.ESP if cpu in lx.CPUS else lx.compile.LLVM
    info = {
        "cpu": cpu,
        "codec_sha256": digest(lx.compile.SRC.read_bytes()),
        "versions": {
            "gcc": version(gcc),
            "clang": version(llvm / "clang"),
            "llc": version(llvm / "llc"),
            "ftftlc": version(compiler),
        },
        "builds": {},
    }
    for label in profiles:
        stem = d / (cpu + "-" + label)
        option = (
            "-base"
            if label == "base"
            else "-fast"
            if cpu in (*lx.CPUS, "rv32imc")
            else ""
        )
        if cpu in x86.CPUS:
            flag = "--emit-ia32-base" if label == "base" else "--emit-ia32=" + cpu
            binary = x86.build(cpu, label, option=flag)
            x86.Machine(binary).trace(binary, lx.trace.cases, lx.trace.ref)
            data = x86model.analyze(cpu, label)
            cases = {
                k + "-" + op: v[op]["instructions"]
                for k, v in data["cases"].items()
                for op in ("encode", "decode")
            }
        else:
            flag = "--emit-mcu" + option + "=" + cpu
            if cpu == "rv32imc":
                data = rv.build(label, option, True)
            else:
                lx.compile.build(cpu, label, flag)
                lx.trace.capture(cpu, label)
                if cpu in lx.CPUS:
                    lx.align_listing(cpu, label)
                data = lx.model.model(cpu, label)
            binary = stem.with_suffix(".elf")
            cases = {k: v["instructions"] for k, v in data["cases"].items()}
        assert len(cases) == 8 and sum(cases.values()) == data["total"]["instructions"]
        row = {
            "binary_sha256": digest(binary.read_bytes()),
            "cases": cases,
            "instructions": sum(cases.values()),
        }
        if label in ("ftftlc", "base"):
            row.update(
                option=flag, ir_sha256=digest(stem.with_suffix(".ll").read_bytes())
            )
        info["builds"][label] = row
        print(cpu, label, row["instructions"], flush=True)
    Path(f"benchmarks/results/{cpu}.json").write_text(json.dumps(info, indent=2) + "\n")


if __name__ == "__main__":
    for cpu in sys.argv[1:] or targets:
        measure(cpu)
