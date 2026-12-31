"""Generate, link and trace each processor-specific binary directly from codec.c."""

import hashlib
import json
import os
import struct
import subprocess as sp
import sys
import zlib
from array import array
from pathlib import Path

import capstone as cs
import unicorn as uc
from elftools.elf.elffile import ELFFile
from unicorn import x86_const as x

D = Path("build/ia")
SRC = Path("build/codec.c")
SHA = "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"
LLVM = Path(os.getenv("LLVM_BIN", "/opt/homebrew/opt/llvm/bin"))
LD = os.getenv(
    "LLD", "build/local-lld" if Path("build/local-lld").exists() else "ld.lld"
)
CC = Path("study/ia32/gcc.sh")
CPUS = ("i386", "i486", "pentium")
LABELS = (
    "gcc",
    "clang",
    "base",
    "packed",
    "tables",
    "init",
    "byte",
    "lea",
    "mix",
    "narrow",
    "split",
    "all-split",
    "ftlc",
)
SRC_ADDR, PACK, OUT, SCRATCH, STACK, END = (0x200000 + 0x10000 * k for k in range(6))


def sha(b):
    return hashlib.sha256(b).hexdigest()


def run(*a, stdout=None):
    sp.run(a, check=True, stdout=stdout)


def build(cpu, k, option=None, *, roots=("gz_encode", "gz_decode")):
    path = D / (cpu + "-" + k)
    obj = path.with_suffix(".o")
    asm = path.with_suffix(".s")
    target = ["-target", "i386-unknown-none-elf", "-march=" + cpu]
    flags = [
        "-mtune=" + cpu,
        "-ffreestanding",
        "-fno-pic",
        "-ffunction-sections",
        "-fdata-sections",
        "-O3",
    ]
    if k == "gcc":
        run(CC, "-march=" + cpu, *flags, "-S", SRC, "-o", asm)
        run(LLVM / "clang", *target, "-c", asm, "-o", obj)
    elif k == "clang":
        run(LLVM / "clang", *target, *flags, "-c", SRC, "-o", obj)
    else:
        ir = path.with_suffix(".ll")
        option = option or "--emit-ia32" + (
            "-" + k if k != "ftlc" else "-legacy=" + cpu
        )
        with ir.open("wb") as fd:
            run(D / "ftftlc-ilp32", "-S", "-O3", option, SRC, stdout=fd)
        run(
            LLVM / "llc",
            "-O3",
            "-mcpu=" + cpu,
            "-relocation-model=static",
            "-function-sections",
            "-data-sections",
            "-filetype=obj",
            ir,
            "-o",
            obj,
        )
    run(
        LD,
        "--gc-sections",
        *(arg for symbol in roots[1:] for arg in ("-u", symbol)),
        "--image-base=0",
        "-Ttext=0x10000",
        "-e",
        roots[0],
        obj,
        "-o",
        path,
    )
    with path.with_suffix(".asm").open("wb") as fd:
        run(LLVM / "llvm-objdump", "-d", "-Mintel", path, stdout=fd)
    return path


class Machine:
    def __init__(self, path):
        self.c = c = uc.Uc(uc.UC_ARCH_X86, uc.UC_MODE_32)
        c.mem_map(0x10000, 0x100000)
        c.mem_map(SRC_ADDR, 0x60000)
        self.ro = 0
        with path.open("rb") as fd:
            elf = ELFFile(fd)
            assert elf["e_machine"] == "EM_386"
            self.syms = {
                s.name: s["st_value"]
                for s in elf.get_section_by_name(".symtab").iter_symbols()
                if s.name
            }
            for sec in elf.iter_sections():
                if sec["sh_flags"] & 2:
                    c.mem_write(sec["sh_addr"], sec.data())
                    if sec.name == ".text":
                        self.start = sec["sh_addr"]
                        self.text = sec.data()
                    if sec.name.startswith(".rodata"):
                        self.ro += sec["sh_size"]
        self.dis = cs.Cs(cs.CS_ARCH_X86, cs.CS_MODE_32)
        self.dis.detail = True

    def call(self, op, *args):
        c = self.c
        for reg in (
            x.UC_X86_REG_EBX,
            x.UC_X86_REG_ESI,
            x.UC_X86_REG_EDI,
            x.UC_X86_REG_EBP,
        ):
            c.reg_write(reg, reg * 0x7676)
        sptr = STACK - 20
        c.reg_write(x.UC_X86_REG_ESP, sptr)
        c.mem_write(sptr, struct.pack("<I" + "I" * len(args), END, *args))
        c.emu_start(self.syms[op], END, timeout=15000000)
        assert c.reg_read(x.UC_X86_REG_EIP) == END
        assert c.reg_read(x.UC_X86_REG_ESP) == sptr + 4
        for reg in (
            x.UC_X86_REG_EBX,
            x.UC_X86_REG_ESI,
            x.UC_X86_REG_EDI,
            x.UC_X86_REG_EBP,
        ):
            assert c.reg_read(reg) == reg * 0x7676
        return c.reg_read(x.UC_X86_REG_EAX)

    def trace(self, path, cases, ref):
        c = self.c
        pc = array("I")
        mem = array("I")

        def code(cpu, addr, size, _):
            pc.append(addr)

        def access(cpu, mode, addr, size, value, _):
            mem.append(len(pc) - 1)
            mem.append(addr | (size << 24) | ((mode == uc.UC_MEM_WRITE) << 31))

        c.hook_add(uc.UC_HOOK_CODE, code)
        c.hook_add(uc.UC_HOOK_MEM_READ | uc.UC_HOOK_MEM_WRITE, access)
        boundaries = {}
        for name, data in cases.items():
            c.mem_write(SRC_ADDR, data)
            start = len(pc)
            n = self.call("gz_encode", SRC_ADDR, len(data), PACK, SCRATCH)
            member = bytes(c.mem_read(PACK, n))
            assert (
                sha(member) == ref[name]["gzip_sha256"]
                and zlib.decompress(member, 31) == data
            )
            middle = len(pc)
            assert self.call("gz_decode", PACK, n, OUT, SCRATCH) == 1
            assert bytes(c.mem_read(OUT, len(data))) == data
            boundaries[name] = [start, middle, len(pc)]
        assert set(pc) <= set(range(self.start, self.start + len(self.text)))
        for ext, raw in [(".pc", pc), (".mem", mem)]:
            with path.with_suffix(ext).open("wb") as fd:
                raw.tofile(fd)
        meta = {
            "sha": sha(path.read_bytes()),
            "code": len(self.text),
            "ro": self.ro,
            "regions": boundaries,
        }
        path.with_suffix(".json").write_text(json.dumps(meta))
        print(path, len(pc), len(mem) // 2, len(self.text), self.ro, flush=True)


if __name__ == "__main__":
    assert sha(SRC.read_bytes()) == SHA
    if not __debug__:
        raise RuntimeError("assertions required")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())[
        "inputs"
    ]
    raw = Path("build/cases.bin").read_bytes()
    cases = {k: raw[i * 4096 : i * 4096 + 4096] for i, k in enumerate(ref)}
    assert all(sha(data) == ref[k]["sha256"] for k, data in cases.items())
    for cpu in CPUS:
        for label in sys.argv[1:] or LABELS:
            path = build(cpu, label)
            Machine(path).trace(path, cases, ref)
