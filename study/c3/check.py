"""Differential validation of the measured ELF images in RV32 Unicorn."""

import random
import struct
import zlib

from measure import D, cpu

from bench import PACK, SRC, Machine
from test import check, inputs


def exercise(labels=("gcc", "clang", "legacy", "ftlc", "two", "small")):
    rng = random.Random(3107)
    samples = list(inputs()) + [rng.randbytes(n) for n in range(5, 35)]
    for n in (257, 511, 512, 1023, 2048, 4093, 4094, 4095, 4096):
        for d in (1, 2, 3, 4, 7, 31, 255):
            pattern = rng.randbytes(d)
            samples.append((pattern * 4096)[:n])
        samples.append(rng.randbytes(n))
    table = []
    for i in range(256):
        x = i
        for _ in range(8):
            x = (x >> 1) ^ ((-(x & 1)) & 0xEDB88320)
        table.append(x)
    expected = struct.pack("<256I", *table)
    reference = None
    for label in labels:
        m = Machine(cpu, D / (cpu + "-" + label + ".elf"))
        members = [check(m, sample) for sample in samples]
        if reference is None:
            reference = members
        assert reference == members, label
        # The third argument is the scratch table on direct CRC calls.
        m.symbols["gz_encode"] = m.symbols["gz_crc"]
        guard = b"\xd3" * 16
        for data in samples:
            m.cpu.mem_write(SRC, data + guard)
            m.cpu.mem_write(PACK - 16, guard * 66)
            assert m.call("encode", len(data)) == zlib.crc32(data)
            assert m.cpu.mem_read(PACK - 16, 1056) == guard + expected + guard
        print(
            label,
            len(samples),
            "round trips, checksum rejection, direct CRC and complete table checks passed",
            flush=True,
        )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    exercise()
