"""Measure four additional kernels on all target ISAs. No emulator wall timing."""

import itertools
import json
import os
import struct
import subprocess as sp
import sys
from hashlib import sha256
from pathlib import Path

import unicorn as uc
from cases import HERE as SOURCE
from cases import LABELS, NAMES, OUT, D, fixtures


def sha(b):
    return sha256(b).hexdigest()


sys.path.insert(0, "study")
from bench import PACK, SRC, Machine
from ia32 import measure as x86
from lx import run as lx
from lx_words.profile_xt import trace_calls

if not __debug__:
    raise RuntimeError("Enable assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
default_linker = lx.compile.LLD
names = NAMES
cases = fixtures()
OUT.mkdir(exist_ok=True)
targets = (*x86.CPUS, *lx.compile.CPUS)
cc = lx.compile
cc.SRC = x86.SRC = SOURCE / "operations.c"


def check(name, size, data):
    expected = cases[name][-1]
    assert size * 4 == len(expected) and data[: size * 4] == expected, name
    assert data[size * 4 : size * 4 + 4] == bytes(4), name


def unicorn_counts(cpu, binary):
    is_x86 = cpu in x86.CPUS
    m = x86.Machine(binary) if is_x86 else Machine(cpu.removesuffix("net"), binary)
    c = m.c if is_x86 else m.cpu
    pcs = []
    hook = c.hook_add(uc.UC_HOOK_CODE, lambda c, pc, size, d: pcs.append(pc))
    totals = {}
    for name in names:
        data, n, expected = cases[name]
        c.mem_write(SRC, data)
        c.mem_write(PACK, bytes(len(expected) + 4))
        args = [SRC, n, PACK, SRC]
        pcs.clear()
        size = m.call(name, *args) if is_x86 else m.invoke(name, args)
        check(name, size, bytes(c.mem_read(PACK, len(expected) + 4)))
        assert pcs and all(m.start <= pc < m.start + len(m.text) for pc in pcs)
        if is_x86:
            # Unicorn emits multiple hooks for a REP string operation.
            repeats = {a for a, b in itertools.pairwise(pcs) if a == b}
            for pc in repeats:
                assert next(
                    m.dis.disasm(bytes(c.mem_read(pc, 15)), pc)
                ).mnemonic.startswith("rep")
            totals[name] = sum(1 for _ in itertools.groupby(pcs))
        else:
            totals[name] = len(pcs)
    c.hook_del(hook)
    return totals


def run(cpu):
    assert cpu in targets
    d = D / cpu
    d.mkdir(exist_ok=True, parents=True)
    cc.D = x86.D = d
    cc.LLD = default_linker
    compiler = Path("build/ftftlc-ilp32")
    link = d / compiler.name
    if not link.exists():
        link.symlink_to(compiler.resolve())
    assert link.samefile(compiler)
    boot = d / "boot.S"
    if cpu in lx.CPUS:
        binary_data = d / "inputs.bin"
        binary_data.write_bytes(
            b"".join(
                struct.pack("<I", n) + data
                for data, n, _ in (cases[name] for name in names)
            )
        )
        boot.write_text(
            Path("study/mcu/boot.S")
            .read_text()
            .replace("build/cases.bin", str(binary_data))
        )
        gcc = f"build/xtensa-esp-elf/bin/xtensa-{cpu}-elf-gcc"
    elif cpu in x86.CPUS:
        gcc = x86.CC
    elif cpu == "rv32imc":
        gcc = "build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc"
    else:
        gcc = "study/mcu/arm.sh"
        core = "m33+nodsp" if cpu == "m33net" else cpu
        os.environ.update(ARM_CORE="cortex-" + core, ARM_LLD=str(default_linker))
        cc.LLD = SOURCE / "arm-link.sh"
    llvm = cc.ESP if cpu in lx.CPUS else cc.LLVM
    versions = {
        k: sp.check_output([tool, "--version"], text=True).splitlines()[0]
        for k, tool in [
            ("gcc", gcc),
            ("clang", llvm / "clang"),
            ("llc", llvm / "llc"),
            ("ftftlc", compiler),
        ]
    }
    result = {"versions": versions, "builds": {}}
    for label in LABELS:
        if cpu in x86.CPUS:
            flag = "--emit-ia32-base" if label == "ftlc" else "--emit-ia32=" + cpu
            binary = x86.build(cpu, label, option=flag, roots=names)
        else:
            profile = (
                "-base"
                if label == "ftlc"
                else "-fast"
                if cpu in (*lx.CPUS, "rv32imc")
                else ""
            )
            flag = "--emit-mcu" + profile + "=" + cpu
            cc.build(
                cpu,
                label,
                flag,
                entry=names[0],
                boot=boot,
                harness=SOURCE / "xtensa.c",
                relax=True,
            )
            binary = d / f"{cpu}-{label}.elf"
        totals = (
            {
                name: sum(v[2] for v in rows)
                for name, rows in trace_calls(
                    cpu, binary.with_suffix(""), names, cases
                )[1].items()
            }
            if cpu in lx.CPUS
            else unicorn_counts(cpu, binary)
        )
        key = "ftlc+exporter" if label == "ftlc" else label
        result["builds"][key] = {
            "instructions": totals,
            "binary_sha256": sha(binary.read_bytes()),
        }
        if label in ("ftftlc", "ftlc"):
            result["builds"][key]["option"] = flag
        print(cpu, key, totals, flush=True)
    return result


result = {
    "kernels_sha256": sha(cc.SRC.read_bytes()),
    "inputs": {name: sha(cases[name][0]) for name in names},
    "outputs": {name: sha(cases[name][-1]) for name in names},
    "targets": {},
}
for cpu in sys.argv[1:] or targets:
    result["targets"][cpu] = run(cpu)
    (D / (cpu + ".json")).write_text(
        json.dumps(result["targets"][cpu], indent=2) + "\n"
    )
if not sys.argv[1:]:
    (OUT / "guests.json").write_text(json.dumps(result, indent=2) + "\n")
