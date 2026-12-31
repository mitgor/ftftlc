"""Count dynamic guest instructions between entry and a return sentinel."""

import collections
import json
import os
import platform
import re
import statistics
import struct
import subprocess as sp
import sys
import zlib

import capstone as cs
import lief
import unicorn as uc
from bridge import bridge
from elftools.elf.elffile import ELFFile
from prepare import REF, B, digest, prepare
from specialize import specialize
from unicorn import arm64_const as a64
from unicorn import arm_const as arm
from unicorn import riscv_const as rv
from unicorn import x86_const as x86

LLVM = os.getenv("LLVM_BIN", "/opt/homebrew/opt/llvm/bin")
LLD = os.getenv("LLD", "ld.lld")
CC = {"base": B / "ftlc-a64-macos", "opt": B / "candidate", "tuned": B / "candidate"}
TARGETS = {
    "i386": ["--target=i386-unknown-none-elf", "-march=i386"],
    "i486": ["--target=i386-unknown-none-elf", "-march=i486"],
    "pentium": ["--target=i386-unknown-none-elf", "-march=pentium"],
    "m0": ["--target=arm-none-eabi", "-mcpu=cortex-m0", "-mthumb"],
    "m4": ["--target=arm-none-eabi", "-mcpu=cortex-m4", "-mthumb", "-DRBIT"],
    "m33": ["--target=arm-none-eabi", "-mcpu=cortex-m33", "-mthumb", "-DRBIT"],
    "rv32imc": ["--target=riscv32-none-elf", "-march=rv32imc", "-mabi=ilp32"],
}
SRC, PACK, DST, SCRATCH, STACK, END = (0x200000 + i * 0x10000 for i in range(6))
MODES = {
    "apple": (uc.UC_ARCH_ARM64, uc.UC_MODE_ARM, cs.CS_ARCH_ARM64, 0),
    "x86": (uc.UC_ARCH_X86, uc.UC_MODE_32, cs.CS_ARCH_X86, cs.CS_MODE_32),
    "thumb": (
        uc.UC_ARCH_ARM,
        uc.UC_MODE_THUMB | uc.UC_MODE_MCLASS,
        cs.CS_ARCH_ARM,
        cs.CS_MODE_THUMB | cs.CS_MODE_MCLASS,
    ),
    "rv32imc": (
        uc.UC_ARCH_RISCV,
        uc.UC_MODE_RISCV32,
        cs.CS_ARCH_RISCV,
        cs.CS_MODE_RISCV32 | cs.CS_MODE_RISCVC,
    ),
}


def compile_ir(label):
    src = "fixed.c" if label == "tuned" else "codec.c"
    ir = sp.check_output([CC[label], "-S", "-O3", "--emit-ir", B / src])
    (B / f"{label}.ir").write_bytes(ir)
    (B / f"{label}.c").write_text(bridge(ir))


def build(target, label):
    path = B / f"{target}-{label}"
    if target == "apple":
        sp.run(
            [
                CC[label],
                "-g",
                "-O3",
                "-Ibuild",
                *(["-DFIXED"] if label == "tuned" else []),
                "study/entry.c",
                "-o",
                path,
            ],
            check=True,
        )
    else:
        obj = path.with_suffix(".o")
        sp.run(
            [
                LLVM + "/clang",
                *TARGETS[target],
                "-ffreestanding",
                "-fno-pic",
                "-fno-strict-aliasing",
                "-O3",
                "-c",
                B / f"{label}.c",
                "-o",
                obj,
            ],
            check=True,
        )
        sp.run(
            [
                LLD,
                "--image-base=0",
                "-Ttext=0x10000",
                "-e",
                "gz_encode",
                obj,
                "-o",
                path,
            ],
            check=True,
        )
    with path.with_suffix(".asm").open("w") as out:
        sp.run([LLVM + "/llvm-objdump", "-d", path], stdout=out, check=True)
    return path


class Machine:
    def __init__(self, target, path):
        self.target = target
        self.mode = (
            "thumb" if target.startswith("m") else target if target in MODES else "x86"
        )
        ua, um, ca, cm = MODES[self.mode]
        self.cpu = c = uc.Uc(ua, um)
        if self.mode == "thumb":
            c.ctl_set_cpu_model(getattr(arm, "UC_CPU_ARM_CORTEX_" + target.upper()))
        self.dis = cs.Cs(ca, cm)
        c.mem_map(SRC, 0x60000)
        if self.mode == "apple":
            binary = lief.parse(str(path))
            self.symbols = {s.name[1:]: s.value for s in binary.symbols if s.value}
            for seg in binary.segments:
                if seg.virtual_size and seg.name != "__PAGEZERO":
                    c.mem_map(seg.virtual_address, seg.virtual_size)
                    c.mem_write(seg.virtual_address, bytes(seg.content))
            sec = binary.get_section("__text")
            self.text = bytes(sec.content)
            self.start = sec.virtual_address
            self.ro = binary.get_section("__const").size
        else:
            c.mem_map(0x10000, 0x100000)
            self.ro = 0
            with path.open("rb") as f:
                elf = ELFFile(f)
                self.symbols = {
                    s.name: s["st_value"]
                    for s in elf.get_section_by_name(".symtab").iter_symbols()
                }
                for s in elf.iter_sections():
                    if s["sh_flags"] & 2:
                        c.mem_write(s["sh_addr"], s.data())
                        if s.name == ".text":
                            self.start = s["sh_addr"]
                            self.text = s.data()
                        if s.name.startswith(".rodata"):
                            self.ro += s["sh_size"]
        self.pcs = collections.Counter()
        self.sizes = {}

    def record(self, cpu, pc, size, data):
        self.pcs[pc] += 1
        self.sizes[pc] = size

    def call(self, op, n):
        args = [SRC, n, PACK, SCRATCH] if op == "encode" else [PACK, n, DST, SCRATCH]
        return self.invoke("gz_" + op, args)

    def invoke(self, op, args):
        c = self.cpu
        entry = self.symbols[op]
        if self.mode == "x86":
            sptr = STACK - 20
            c.mem_write(sptr, struct.pack("<5I", END, *args))
            c.reg_write(x86.UC_X86_REG_ESP, sptr)
            ret, pc = x86.UC_X86_REG_EAX, x86.UC_X86_REG_EIP
        else:
            ret, pc, spreg, link = {
                "thumb": (
                    arm.UC_ARM_REG_R0,
                    arm.UC_ARM_REG_PC,
                    arm.UC_ARM_REG_SP,
                    arm.UC_ARM_REG_LR,
                ),
                "apple": (
                    a64.UC_ARM64_REG_X0,
                    a64.UC_ARM64_REG_PC,
                    a64.UC_ARM64_REG_SP,
                    a64.UC_ARM64_REG_LR,
                ),
                "rv32imc": (
                    rv.UC_RISCV_REG_A0,
                    rv.UC_RISCV_REG_PC,
                    rv.UC_RISCV_REG_SP,
                    rv.UC_RISCV_REG_RA,
                ),
            }[self.mode]
            c.reg_write(spreg, STACK)
            c.reg_write(link, END | (self.mode == "thumb"))
            for k, arg in enumerate(args):
                c.reg_write(ret + k, arg)
        try:
            c.emu_start(entry, END, timeout=5000000)
        except uc.UcError:
            print(self.target, op, hex(c.reg_read(pc)), file=sys.stderr)
            raise
        assert c.reg_read(pc) == END
        return c.reg_read(ret) & 0xFFFFFFFF

    def run(self, cases, ref):
        c = self.cpu
        hook = c.hook_add(uc.UC_HOOK_CODE, self.record)
        results = {
            "text": len(self.text),
            "text_sha256": digest(self.text),
            "rodata": self.ro,
            "cases": {},
        }
        counts = {op: collections.Counter() for op in ("encode", "decode")}
        for case, data in cases.items():
            c.mem_write(SRC, data)
            row = results["cases"][case] = {}
            n = len(data)
            for op, hist in counts.items():
                self.pcs.clear()
                n = self.call(op, n)
                row[op] = sum(self.pcs.values())
                hist.update(self.pcs)
                if op == "encode":
                    member = bytes(c.mem_read(PACK, n))
                    assert (
                        digest(member) == ref[case]["gzip_sha256"]
                        and zlib.decompress(member, 31) == data
                    )
                    assert sp.check_output(["gzip", "-dc"], input=member) == data
                else:
                    assert n == 1 and bytes(c.mem_read(DST, 4096)) == data
        c.hook_del(hook)
        for op, hist in counts.items():
            mix = collections.Counter()
            for pc, freq in hist.items():
                off = pc - self.start
                assert 0 <= off < len(self.text)
                ins = next(self.dis.disasm(self.text[off : off + self.sizes[pc]], pc))
                mix[ins.mnemonic] += freq
            results[op] = sum(hist.values())
            results[op + "_mix"] = dict(mix.most_common())
        results["executed_bytes"] = sum(self.sizes.values())
        return results


def native(rounds=15):
    samples = {label: [] for label in CC}
    for r in range(rounds + 1):
        labels = list(CC)
        first = r % len(labels)
        for label in labels[first:] + labels[:first]:
            run = sp.run(
                ["/usr/bin/time", "-l", B / f"apple-{label}"],
                input=(B / "cases.bin").read_bytes(),
                capture_output=True,
                check=True,
            )
            row = list(map(int, run.stdout.split()))
            row.append(int(re.search(rb"(\d+)\s+instructions retired", run.stderr)[1]))
            if r:
                samples[label].append(row)
    medians = {k: list(map(statistics.median, zip(*v))) for k, v in samples.items()}
    return {
        "cpu": sp.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip(),
        "macos": platform.mac_ver()[0],
        "columns": ["encode_ns", "decode_ns", "process_retired"],
        "calls_each": 2048,
        "medians": medians,
        "samples": samples,
    }


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("run with assertions enabled")
    cases = prepare()
    specialize()
    ref = json.loads(REF.read_text())["inputs"]
    for label in CC:
        compile_ir(label)
    targets = sys.argv[1:] or ["apple", *TARGETS]
    results = {}
    for target in targets:
        row = results[target] = {}
        for label in CC:
            path = build(target, label)
            result = row[label] = Machine(target, path).run(cases, ref)
            print(
                target,
                label,
                result["encode"],
                result["decode"],
                result["text"],
                flush=True,
            )
        (B / "counts.json").write_text(json.dumps(results, indent=2) + "\n")
    if "apple" in targets:
        (B / "native.json").write_text(json.dumps(native(), indent=2) + "\n")
