"""Differential validation of the measured images and independent kernels."""

from benchmark import D, options, profiles
import sys

sys.path.insert(0, "study/c3")
import check
import probes

from bench import Machine, SRC, STACK, END, rv
from benchmark import m
import struct
import zlib
import unicorn as uc


def invoke(machine, name, *args):
    c = machine.cpu
    for j, value in enumerate(args):
        c.reg_write(rv.UC_RISCV_REG_A0 + j, value)
    c.reg_write(rv.UC_RISCV_REG_SP, STACK)
    c.reg_write(rv.UC_RISCV_REG_RA, END)
    c.emu_start(machine.symbols[name], END, count=2000000)
    assert c.reg_read(rv.UC_RISCV_REG_PC) == END
    return c.reg_read(rv.UC_RISCV_REG_A0)


def alignment(cpu, access, addr, size, value, state):
    assert size in (1, 2, 4) and addr % size == 0, (hex(addr), size)
    state[0] += 1


def checks(k):
    prefix = "rv32imc-" + k
    elf = Machine("rv32imc", D / (prefix + ".elf"))
    live = Machine("rv32imc", D / (prefix + ".live"))
    events = [0]
    for machine in (elf, live):
        c = machine.cpu
        hook = c.hook_add(uc.UC_HOOK_MEM_READ | uc.UC_HOOK_MEM_WRITE, alignment, events)
        for name, data in m.trace.cases.items():
            member = check.check(machine, data)
            assert m.trace.digest(member) == m.trace.ref[name]["gzip_sha256"]
        c.hook_del(hook)
    assert events[0]
    print(k, "full and live corpus checks, naturally aligned accesses", events[0])
    if k not in profiles:
        return
    c = elf.cpu
    for sym in range(288):
        if sym < 144:
            w, v = 8, sym + 48
        elif sym < 256:
            w, v = 9, sym + 256
        elif sym < 280:
            w, v = 7, sym - 256
        else:
            w, v = 8, sym - 88
        bits = int(f"{v:0{w}b}"[::-1], 2)
        for pos in range(32):
            c.mem_write(SRC, struct.pack("<III", 0x55555555, 0xAAAAAAAA, 0xDEADBEEF))
            got = invoke(elf, "gz_symbol", SRC, pos, sym)
            value = ((0x55555555 if pos else 0) | (bits << pos)) & 0xFFFFFFFF
            high = bits >> (32 - pos) if pos + w > 32 else 0xAAAAAAAA
            assert got == pos + w and c.mem_read(SRC, 12) == struct.pack(
                "<III", value, high, 0xDEADBEEF
            )
    table = bytearray()
    for i in range(256):
        x = i
        for _ in range(8):
            x = (x >> 1) ^ ((-(x & 1)) & 0xEDB88320)
        table += struct.pack("<I", x)
    data = bytes(range(256)) * 16
    for n in [*range(40), 1023, 1024, 1025, 4096]:
        c.mem_write(SRC, data)
        assert invoke(elf, "gz_crc", SRC, n, SRC) == zlib.crc32(
            (table + data[1024:])[:n]
        )
        assert c.mem_read(SRC, 4096) == table + data[1024:]
    print(k, "9,216 symbol lanes and 44 aliased CRC cases passed")

    ll = D / "extra.ll"
    with ll.open("w") as out:
        m.run(
            D / "ftftlc-ilp32",
            "-S",
            "-O3",
            "--emit-mcu" + options[k] + "=rv32imc",
            "study/rv32/extra.c",
            stdout=out,
        )
    m.run(
        m.LLVM / "llc",
        "-O3",
        "-mattr=+m,+c,+relax",
        "-target-abi=ilp32",
        "-filetype=obj",
        ll,
        "-o",
        D / "extra.o",
    )
    m.run(
        m.LLD,
        "--image-base=0",
        "-Ttext=0x10000",
        "-e",
        "span",
        D / "extra.o",
        "-o",
        D / "extra.elf",
    )
    emitted = ll.read_text()
    assert "lbu $3, 1($0)" in emitted and "sw zero, 0($0)" in emitted
    test = Machine("rv32imc", D / "extra.elf")
    c = test.cpu
    for func, value in (("blanks", 0), ("ones", 1)):
        c.mem_write(SRC, b"\xa5" * 1032)
        assert invoke(test, func, SRC + 4) == value
        assert (
            c.mem_read(SRC, 1032)
            == b"\xa5" * 4 + struct.pack("<I", value) * 256 + b"\xa5" * 4
        )

    # Match the exact last byte that the original prefix search may read.
    def reads(cpu, access, addr, size, value, bounds):
        i, j, limit = bounds
        if SRC <= addr < SRC + 256:
            off = addr - SRC
            assert (
                i <= off
                and off + size <= i + limit
                or j <= off
                and off + size <= j + limit
            )

    bounds = []
    hook = c.hook_add(uc.UC_HOOK_MEM_READ, reads, bounds)
    for lane in range(4):
        a, b = 128 + lane, 3 - lane
        for mismatch in [0, 1, 2, 3, 4, 5, 7, 8, 9, 16, 31, 68, 71, 72, 73, 74]:
            data = bytearray(804)
            data[b + mismatch] = 1
            for n in range(76):
                c.mem_write(SRC, bytes(data))
                length = min(n, 73, mismatch)
                answer = 1 if length < 4 else length + 5
                read_count = length + (mismatch < min(n, 73))

                bounds[:] = a, b, read_count
                assert invoke(test, "span", SRC, a, b, a + n) == answer
                bounds[:] = (0, 0, 256)
                assert invoke(test, "counted", SRC, a, b, a + n) == answer
                assert int.from_bytes(c.mem_read(SRC + 800, 4), "little") == read_count
    c.hook_del(hook)
    print(k, "4,864 bounded scans, side effects, clear and nonzero fill passed")


check.D = probes.D = D
check.exercise(options)
for k in profiles:
    print(k, flush=True)
    probes.main(options[k])

for label in options:
    checks(label)
