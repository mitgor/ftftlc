"""Differential checks on the measured binaries, separate from instruction counts."""

import json
import random
import re
import subprocess as sp
import zlib

from bench import CC, DST, PACK, SCRATCH, SRC, TARGETS, B, Machine
from bridge import bridge


def reversals():
    source = """
#include <stdio.h>
#define SWAP(x,m,k) ((((x)&(m))<<(k)) | (((x)>>(k))&(m)))
#define PAIR(x) SWAP(SWAP(x,0x5555u,1),0x3333u,2)
#define BYTE(x) SWAP(PAIR(x),0x0f0fu,4)
#define WORD(x) (((BYTE(x)&255u)<<8) | (BYTE(x)>>8))
#define KEEP __attribute__((noinline))
KEEP unsigned low(unsigned x) { return BYTE(x)&255; }
KEEP unsigned full(unsigned x) { return WORD(x); }
KEEP unsigned partial(unsigned x) { return WORD(x & 511)>>7; }
KEEP unsigned high(unsigned x) { return ((PAIR(x)&0xf0f)<<4)>>15; }
KEEP unsigned other_mask(unsigned x) { return SWAP(PAIR(x),0x0f0du,4)&255; }
KEEP unsigned other_shift(unsigned x) { return SWAP(PAIR(x),0x0f0fu,3)&255; }
KEEP unsigned other_input(unsigned x) {
    return (((PAIR(x)&0xf0f)<<4) | ((PAIR(x+1)>>4)&0xf0f)) & 255;
}
int main(void) {
    unsigned v[7];
    for (unsigned i=0; i<131072; ++i) {
        unsigned x=i<65536 ? i : (i*1664525u+1013904223u);
        v[0]=low(x); v[1]=full(x); v[2]=partial(x); v[3]=high(x);
        v[4]=other_mask(x); v[5]=other_shift(x); v[6]=other_input(x);
        if (fwrite(v,4,7,stdout)!=7) return 1;
    }
    return 0;
}
"""
    src = B / "reverse.c"
    src.write_text(source)
    for cc, label, level in [
        ("cc", "oracle", "-O0"),
        (CC["base"], "original", "-O3"),
        (CC["opt"], "optimized", "-O3"),
        (CC["opt"], "o2", "-O2"),
    ]:
        exe = B / label
        sp.run([cc, level, src, "-o", exe], check=True)
        data = sp.check_output([exe])
        if label == "oracle":
            oracle = data
            assert len(oracle) == 131072 * 7 * 4
        else:
            assert data == oracle, label
    ir = sp.check_output([CC["opt"], "-O3", "-S", "--emit-ir", src], text=True)
    for fn in [
        "low",
        "full",
        "partial",
        "high",
        "other_mask",
        "other_shift",
        "other_input",
    ]:
        body = re.search(r"func " + fn + r"\(.*?\n\}", ir, re.DOTALL)[0]
        if fn.startswith("other"):
            assert "BitReverse" not in body, body
        elif fn == "high":
            assert "13107" not in body, body
        else:
            assert "BitReverse" in body, body
    try:
        bridge((B / "opt.ir").read_bytes() + b"\n")
    except ValueError:
        pass
    else:
        raise AssertionError("altered SSA was accepted")


def inputs():
    rng = random.Random(960)
    for n in (
        0,
        1,
        2,
        3,
        4,
        7,
        8,
        15,
        16,
        31,
        32,
        63,
        64,
        127,
        128,
        255,
        256,
        257,
        258,
        259,
        260,
        4095,
        4096,
    ):
        yield b"A" * n
        yield rng.randbytes(n)
    yield bytes(range(256)) * 16
    for distance in range(1, 9):
        for lane in range(4):
            for tail in range(4):
                yield b"\xfe" * lane + (bytes(range(distance)) * 270)[: 264 + tail]


def check(machine, data):
    c = machine.cpu
    guard = b"\xa5" * 16
    c.mem_write(SRC, data + guard)
    c.mem_write(PACK - 16, guard * 514)
    c.mem_write(DST - 16, guard * 258)
    c.mem_write(SCRATCH - 16, guard * 258)
    n = machine.call("encode", len(data))
    assert 20 <= n <= 8192
    member = bytes(c.mem_read(PACK, n))
    assert zlib.decompress(member, 31) == data
    assert machine.call("decode", n) == 1
    assert c.mem_read(DST, len(data)) == data
    end = (len(data) + 3) & ~3
    assert (
        c.mem_read(DST + len(data), end - len(data) + 16)
        == bytes(end - len(data)) + guard
    )
    c.mem_write(PACK + n - 8, bytes([member[-8] ^ 1]))
    assert machine.call("decode", n) == 0
    for addr, size in [(PACK, 8192), (DST, 4096), (SCRATCH, 4096)]:
        assert (
            c.mem_read(addr - 16, 16) == guard and c.mem_read(addr + size, 16) == guard
        )
    return member


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("run with assertions enabled")
    reversals()
    report = {}
    for target in ["apple", *TARGETS]:
        machines = [Machine(target, B / f"{target}-{label}") for label in CC]
        for j, data in enumerate(inputs(), 1):
            streams = [check(m, data) for m in machines]
            assert len(set(streams)) == 1, (target, j)
        report[target] = {"cases_per_variant": j, "variants": list(CC)}
        print(target, j, flush=True)
    (B / "tests.json").write_text(json.dumps(report, indent=2) + "\n")
