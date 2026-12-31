"""Differential checks outside the timing model, including cdecl register checks."""

import hashlib
import json
import os
import random
import struct
import zlib

if __package__:
    from .measure import (
        CPUS,
        LD,
        LLVM,
        OUT,
        PACK,
        SCRATCH,
        SHA,
        SRC,
        SRC_ADDR,
        D,
        Machine,
        run,
        sha,
    )
else:
    from measure import (
        CPUS,
        LD,
        LLVM,
        OUT,
        PACK,
        SCRATCH,
        SHA,
        SRC,
        SRC_ADDR,
        D,
        Machine,
        run,
        sha,
    )


def test(m, data):
    c = m.c
    guard = b"\xa5" * 16
    c.mem_write(SRC_ADDR, data + guard)
    for a, n in ((PACK, 8192), (OUT, 4096), (SCRATCH, 4096)):
        c.mem_write(a - 16, guard * (2 + n // 16))
    n = m.call("gz_encode", SRC_ADDR, len(data), PACK, SCRATCH)
    assert 20 <= n <= 8192
    member = bytes(c.mem_read(PACK, n))
    assert zlib.decompress(member, 31) == data
    assert m.call("gz_decode", PACK, n, OUT, SCRATCH) == 1
    assert c.mem_read(OUT, len(data)) == data
    pad = (-len(data)) % 4
    assert c.mem_read(OUT + len(data), pad + 16) == bytes(pad) + guard
    assert c.mem_read(SRC_ADDR, len(data) + 16) == data + guard
    c.mem_write(PACK + n - 8, bytes([member[-8] ^ 1]))
    assert m.call("gz_decode", PACK, n, OUT, SCRATCH) == 0
    for a, n in ((PACK, 8192), (OUT, 4096), (SCRATCH, 4096)):
        assert c.mem_read(a - 16, 16) == guard and c.mem_read(a + n, 16) == guard
    return member


def table(poly):
    buf = bytearray()
    for j in range(256):
        x = j
        for _ in range(8):
            x = (x >> 1) ^ ((0 - (x & 1)) & poly)
        buf += struct.pack("<I", x)
    return bytes(buf)


def probes(cpu, option="--emit-ia32-legacy="):
    src = "study/ia32/probes.c"
    ir = D / "probes.ll"
    exe = D / "probes"
    with ir.open("wb") as fd:
        run(D / "ftftlc-ilp32", "-S", "-O3", option + cpu, src, stdout=fd)
    text = ir.read_text()
    assert text.count("rep movsl") == 1
    name = "@.reg.fill(" if "@.reg.fill(" in text else "@fill("
    assert "rep movsl" in text.rsplit(name, 1)[1].split("\n}")[0]
    assert "orb " not in text.split("@wide(")[1].split("\n}")[0]
    run(LLVM / "llc", "-O3", "-mcpu=" + cpu, "-filetype=obj", ir, "-o", D / "probes.o")
    run(LD, "--image-base=0", "-Ttext=0x10000", "-e", "fill", D / "probes.o", "-o", exe)
    m = Machine(exe)
    rng = random.Random(960)
    for j in range(400):
        seed = rng.getrandbits(32)
        v = rng.getrandbits(32)
        i = rng.randrange(256) | (rng.randrange(8) << 29)
        addr = OUT + ((i & 255) // 4) * 4
        for fn, mask, mul in [("wide", 511, 253), ("update", 255, 247)]:
            m.c.mem_write(addr, struct.pack("<I", seed))
            r = m.call(fn, OUT, i, v, seed)
            expected = (seed | ((v & mask) << ((i & 3) * 8))) & 0xFFFFFFFF
            assert m.c.mem_read(addr, 4) == struct.pack("<I", expected)
            assert r == expected ^ ((seed * mul) & 0xFFFFFFFF)
        if j < 64:
            for fn in ("fill", "changing"):
                r = m.call(fn, OUT, j, seed)
                x = j if fn == "fill" else j ^ seed
                for _ in range(8):
                    x = (x >> 1) ^ ((0 - (x & 1)) & 0x82F63B78)
                assert r == x ^ seed
                if fn == "fill":
                    assert m.c.mem_read(OUT, 1024) == table(0x82F63B78)
    # Test the original CRC in isolation with input and scratch overlapping.
    run(
        LD,
        "--gc-sections",
        "--image-base=0",
        "-Ttext=0x10000",
        "-e",
        "gz_crc",
        D / (cpu + "-ftlc.o"),
        "-o",
        exe,
    )
    m = Machine(exe)
    init = table(0xEDB88320)
    for n in (0, 1, 2, 3, 7, 8, 255, 256, 1023, 1024, 1025, 4095, 4096):
        data = rng.randbytes(4096)
        m.c.mem_write(OUT, data)
        assert m.call("gz_crc", OUT, n, OUT) == zlib.crc32((init + data[1024:])[:n])
        assert m.c.mem_read(OUT, 1024) == init
    print(
        cpu,
        "width, overflow, alternate polynomial, varying seed and overlapping CRC passed",
        flush=True,
    )


if __name__ == "__main__":
    if not __debug__ or sha(SRC.read_bytes()) != SHA:
        raise RuntimeError("require assertions and original codec.c")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    machines = {}
    for cpu in CPUS:
        probes(cpu)
        for k in ("gcc", "clang", "base", "ftlc"):
            p = D / (cpu + "-" + k)
            assert json.loads(p.with_suffix(".json").read_text())["sha"] == sha(
                p.read_bytes()
            )
            m = Machine(p)
            assert m.call("gz_encode", SRC_ADDR, 4097, PACK, SCRATCH) == 0
            assert m.call("gz_decode", PACK, 8193, OUT, SCRATCH) == 0
            machines[cpu + "-" + k] = m
    rng = random.Random(960)
    for j in range(128):
        d = j // 16 + 1
        data = b"\xfe" * ((j // 4) % 4) + (bytes(range(d)) * 270)[: 264 + j % 4]
        assert len({test(m, data) for m in machines.values()}) == 1
    print(
        "128 overlap and alignment cases on each of 12 linked binaries passed",
        flush=True,
    )
    stream = hashlib.sha256()
    for n in range(4097):
        d = (n // 3) % 16 + 1
        data = rng.randbytes(n) if n % 3 == 0 else (rng.randbytes(d) * (n // d + 1))[:n]
        if n % 3 == 1:
            tmp = bytearray(data)
            tmp[::37] = rng.randbytes(len(tmp[::37]))
            data = bytes(tmp)
        members = {
            test(machines[k], data)
            for k in (
                "i386-ftlc",
                "i486-ftlc",
                "pentium-ftlc",
                "i386-gcc",
                "i386-clang",
            )
        }
        assert len(members) == 1, n
        stream.update(members.pop())
    print(
        "All 4097 lengths, zlib, corrupt trailers, guard words and cdecl passed",
        stream.hexdigest(),
    )
