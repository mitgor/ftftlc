"""Measure four additional kernels on all target ISAs. No emulator wall timing."""

import json
import os
import struct
import sys
import subprocess as sp
import itertools
from pathlib import Path
import unicorn as uc
from elftools.elf.elffile import ELFFile
from inputs import D, OUT, SOURCE, NAMES, LABELS, fixtures, sha

sys.path.insert(0, "study")
from ia32 import measure as x86
from lx import run as lx
from bench import Machine, SRC, PACK, SCRATCH
from esp import execute

if not __debug__:
    raise RuntimeError("Enable assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
names = NAMES[:-1]
cases, _ = fixtures()
targets = (*x86.CPUS, *lx.compile.CPUS)
cc = lx.compile
cc.SRC = x86.SRC = SOURCE / "kernels.c"


def check(name, size, data):
    expected = cases[name][3]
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
        data, n, coeff, expected = cases[name]
        c.mem_write(SRC, data)
        c.mem_write(SCRATCH, coeff)
        c.mem_write(PACK, bytes(len(expected) + 4))
        args = [SRC, n, PACK, SCRATCH]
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


def xtensa_counts(cpu, binary, d):
    with binary.open("rb") as f:
        elf = ELFFile(f)
        symbols = {
            s.name: s["st_value"]
            for s in elf.get_section_by_name(".symtab").iter_symbols()
        }
        codec = elf.get_section_by_name(".codec")
        lo = codec["sh_addr"]
        hi = lo + codec.data_size
    data, trace = execute(binary, symbols, cpu, d)
    offset = 0
    for name in names:
        size = struct.unpack_from("<I", data, offset)[0]
        check(name, size, data[offset + 4 :])
        offset += 4 * (size + 2)
    calls = []
    inside = False
    with trace.open("rb") as f:
        for line in f:
            if not line.startswith(b"Trace "):
                continue
            pc = int(line.split(b"/", 2)[1], 16)
            if lo <= pc < hi:
                if not inside:
                    assert pc == symbols[names[len(calls)]]
                    calls.append(0)
                calls[-1] += 1
                inside = True
            else:
                inside = False
    assert len(calls) == len(names) and not inside
    trace.unlink()
    return dict(zip(names, calls, strict=True))


def run(cpu):
    assert cpu in targets
    d = D / cpu
    d.mkdir(exist_ok=True, parents=True)
    cc.D = x86.D = d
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
                struct.pack("<I", n) + data + coeff
                for data, n, coeff, _ in (cases[name] for name in names)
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
            xtensa_counts(cpu, binary, d)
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
    "inputs": {name: sha(cases[name][0] + cases[name][2]) for name in names},
    "outputs": {name: sha(cases[name][3]) for name in names},
    "targets": {},
}
for cpu in sys.argv[1:] or targets:
    result["targets"][cpu] = run(cpu)
    (D / (cpu + ".json")).write_text(
        json.dumps(result["targets"][cpu], indent=2) + "\n"
    )
if not sys.argv[1:]:
    (OUT / "kernels.json").write_text(json.dumps(result, indent=2) + "\n")
