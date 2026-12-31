"""Recheck the codec, replicated assembly paths and scalar near misses."""

import hashlib
import json
import os
import random
import struct
from pathlib import Path

from measure import D, LABELS, bench as b
from ia32 import check


def differential():
    machines = {}
    for cpu in b.CPUS:
        for label in LABELS:
            path = D / (cpu + "-" + label)
            assert (
                b.sha(path.read_bytes())
                == json.loads(path.with_suffix(".json").read_text())["sha"]
            )
            m = b.Machine(path)
            assert m.call("gz_encode", b.SRC_ADDR, 4097, b.PACK, b.SCRATCH) == 0
            assert m.call("gz_decode", b.PACK, 8193, b.OUT, b.SCRATCH) == 0
            machines[cpu, label] = m
    rng = random.Random(960)
    for j in range(128):
        d = j // 16 + 1
        data = b"\xfe" * ((j // 4) % 4) + (bytes(range(d)) * 270)[: 264 + j % 4]
        assert len({check.test(m, data) for m in machines.values()}) == 1
    print(
        "128 overlap and alignment cases on all",
        len(machines),
        "binaries passed",
        flush=True,
    )
    stream = hashlib.sha256()
    full = [
        m
        for (cpu, label), m in machines.items()
        if label in ("ftlc", "tiny", "small")
        or (cpu == "i386" and label in ("gcc", "clang"))
    ]
    for n in range(4097):
        d = (n // 3) % 16 + 1
        data = rng.randbytes(n) if n % 3 == 0 else (rng.randbytes(d) * (n // d + 1))[:n]
        if n % 3 == 1:
            tmp = bytearray(data)
            tmp[::37] = rng.randbytes(len(tmp[::37]))
            data = bytes(tmp)
        members = {check.test(m, data) for m in full}
        assert len(members) == 1, n
        stream.update(members.pop())
    assert (
        stream.hexdigest()
        == "b0d3b86b3a2fbf9c1ac174956b84707dbc91d2bf5df3bcae5eae8597670d383b"
    )
    print(
        "All 4097 lengths on",
        len(full),
        "images, guards, corrupt CRC, cdecl and zlib passed",
        stream.hexdigest(),
        flush=True,
    )


def loops(cpu):
    src = D / "loops.c"
    src.write_text(
        "\n".join(
            Path(p).read_text()
            for p in (
                "study/xtensa/probe.c",
                "study/nordic/clear.c",
                "study/x86/loops.c",
            )
        )
    )
    stem = D / (cpu + "-loops")
    ir = stem.with_suffix(".ll")
    with ir.open("wb") as out:
        b.run(D / "ftftlc-ilp32", "-S", "-O3", "--emit-ia32=" + cpu, src, stdout=out)
    text = ir.read_text()
    for pat in ("repe cmpsb", "rep stosl", "1: incl"):
        assert text.count(pat) == 1, (pat, text.count(pat))
    obj = stem.with_suffix(".o")
    b.run(b.LLVM / "llc", "-O3", "-mcpu=" + cpu, "-filetype=obj", ir, "-o", obj)
    b.run(b.LD, "--image-base=0", "-Ttext=0x10000", "-e", "span", obj, "-o", stem)
    m = b.Machine(stem)
    c = m.c
    start = b.OUT
    for i in range(4):
        for limit in (0, 1, 2, 3, 4, 5, 7, 31, 72, 73, 74, 96):
            for mismatch in range(76):
                payload = bytearray(b"X" * 512)
                payload[128 + i + mismatch] = 89
                c.mem_write(start, bytes(payload))
                c.mem_write(start + 800, bytes(4))
                equal = min(mismatch, 73, limit)
                for fn in ("span", "counted"):
                    assert m.call(fn, start, i, 128 + i, i + limit) == (
                        1 if equal < 4 else equal + 5
                    )
                assert int.from_bytes(c.mem_read(start + 800, 4), "little") == min(
                    limit, 73, mismatch + 1
                )
    rng = random.Random(960)
    for x in (
        [0, 0xFFFFFFFF]
        + [(1 << k) + j for k in range(32) for j in (-1, 0, 1)]
        + [rng.getrandbits(32) for _ in range(256)]
    ):
        expected = max(1, x.bit_length() - 4)
        assert m.call("width", x) == expected
        c.mem_write(start, bytes(4))
        assert m.call("count_width", x, start) == expected
        assert int.from_bytes(c.mem_read(start, 4), "little") == expected - 1
    for offset in range(4):
        for fn, v in [("blanks", 0), ("ones", 1)]:
            guard = b"\xa5" * 16
            ptr = start + offset
            c.mem_write(ptr - 16, guard * 66)
            assert m.call(fn, ptr) == v
            assert (
                c.mem_read(ptr - 16, 1056) == guard + struct.pack("<I", v) * 256 + guard
            )
    print(
        cpu,
        "3648 paired prefix cases, 354 paired shift cases and 8 guarded fills passed",
        flush=True,
    )


if __name__ == "__main__":
    if not __debug__ or b.sha(b.SRC.read_bytes()) != b.SHA:
        raise RuntimeError("require assertions and original codec.c")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    differential()
    for cpu in b.CPUS:
        check.probes(cpu, "--emit-ia32=")
        loops(cpu)
