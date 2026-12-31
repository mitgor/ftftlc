"""Differential and guard-page checks for the macOS ARM64 word-loop passes."""

import filecmp
import os
import random
import struct
import subprocess as sp
import sys
from collections import Counter

from inspect_code import WORK, functions, inspect

sys.path.insert(0, "study")
from bench import PACK, SCRATCH, SRC, STACK, Machine, a64


def differential():
    src = "study/word_loops/probes.c"
    for name, cc, level in (
        ("oracle", "/usr/bin/clang", "-O0"),
        ("optimized", "build/ftftlc", "-O3"),
    ):
        exe = WORK / name
        sp.run([cc, level, "-g", src, "-o", exe], check=True)
        with exe.with_suffix(".bin").open("wb") as stream:
            sp.run([exe], stdout=stream, check=True)
    ref, got = WORK / "oracle.bin", WORK / "optimized.bin"
    size = 4 * (1536 + 1)
    assert ref.stat().st_size == 13 * 32 * 10 * size
    if not filecmp.cmp(ref, got, shallow=False):
        with ref.open("rb") as a, got.open("rb") as b:
            for case in range(13 * 32 * 10):
                if a.read(size) != b.read(size):
                    raise AssertionError(
                        (
                            "op, length index, mode",
                            case // 320,
                            case // 10 % 32,
                            case % 10,
                        )
                    )
        raise AssertionError("extra output")
    print("4,160 complete native memory images matched Apple Clang -O0")
    asm = functions(WORK / "optimized")
    wide = [
        s
        for s in ("pair_sum", "triple", "five", "eight", "thirteen", "fir")
        if "mla.4s" in asm[s]
    ]
    assert "fir" in wide and len(wide) > 1, wide
    print("Vector multiply-accumulates in", *wide)
    assert "add.4s" in asm["distribution"]
    for s in ("partial", "weighted", "observable"):
        assert "#0xc00" not in asm[s], s
    for s in ("reversed", "side_effect"):
        assert "mla.4s" not in asm[s], s
    print(
        "Partial clear, weighted bins, volatile updates, reversed weights and extra stores excluded"
    )


def words(data):
    return struct.pack(f"<{len(data)}I", *data)


def boundaries():
    # Run the verified __text from the actual worker. A read or write even
    # one byte past any legal buffer faults. Also check the preceding guard.
    m = Machine("apple", WORK / "ftftlc-symbols")
    rng = random.Random(971)
    for edge in (SRC, PACK, SCRATCH):
        m.cpu.mem_unmap(edge + 0x8000, 0x1000)

    count = 0
    for name in ("fir", "histogram"):
        (symbol,) = [s for s in m.symbols if s.split(".")[0] == name]
        is_filter = name == "fir"
        for n in [*range(66), *range(509, 530), 1023, 1024, 1025, 4079, 4080, 4096]:
            samples = [
                rng.getrandbits(32) for _ in range(n + 15 if is_filter and n else n)
            ]
            weights = [rng.getrandbits(32) for _ in range(16 if is_filter and n else 0)]
            raw, coeff = words(samples), words(weights)
            if is_filter:
                expected = words(
                    [
                        (
                            (
                                128
                                + sum(samples[i + k] * w for k, w in enumerate(weights))
                            )
                            & 0xFFFFFFFF
                        )
                        >> 8
                        for i in range(n)
                    ]
                )
            else:
                bins = Counter(raw)
                expected = words([bins[i] for i in range(256)])
            x = SRC + 0x8000 - len(raw)
            w = SCRATCH + 0x8000 - len(coeff)
            y = PACK + 0x8000 - len(expected)
            guard = b"\x97" * 64
            for addr, data in ((x, raw), (w, coeff), (y, bytes(len(expected)))):
                m.cpu.mem_write(addr - 64, guard + data)
            value = m.invoke(symbol, [x, n, y, w])
            assert value == (n if is_filter else 256), (symbol, n)
            assert m.cpu.reg_read(a64.UC_ARM64_REG_SP) == STACK
            for addr, data in ((x, raw), (w, coeff), (y, expected)):
                assert m.cpu.mem_read(addr - 64, 64 + len(data)) == guard + data, (
                    symbol,
                    n,
                )
            count += 1
    print(
        count,
        "guarded ARM64 replays matched independent integer and byte-count oracles",
    )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    inspect(False)
    differential()
    boundaries()
