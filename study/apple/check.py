"""Cross-check every supported input length and strict recognition boundaries."""

import hashlib
import json
import os
import struct
import subprocess as sp
import zlib
from pathlib import Path

from native import CC, SRC, D, H, sha


def compile_run(k, src, tag, level="-O3"):
    exe = D / (k + "-" + tag)
    sp.run([CC[k], level, "-Ibuild", src, "-o", exe], check=True)
    return sp.check_output([exe])


def check_lengths(labels=("release", "plain", "candidate")):
    raw = compile_run("clang", "study/apple/check.c", "check")
    table = bytearray()
    for i in range(256):
        x = i
        for _ in range(8):
            x = (x >> 1) ^ ((0 - (x & 1)) & 0xEDB88320)
        table += struct.pack("<I", x)
    offset = 0
    for n in range(4097):
        size, crc, overlap = struct.unpack_from("<III", raw, offset)
        offset += 12
        data = raw[offset : offset + n]
        offset += n
        stream = raw[offset : offset + size]
        offset += size
        assert zlib.decompress(stream, 31) == data
        assert crc == zlib.crc32(data)
        assert overlap == zlib.crc32((table + data[1024:])[:n])
    assert offset == len(raw)
    print(
        "Clang, zlib, lengths 0 to 4096, SHA256",
        hashlib.sha256(raw).hexdigest(),
        flush=True,
    )
    for k in labels:
        assert compile_run(k, "study/apple/check.c", "check") == raw, k
        print(k, "all streams, lengths, CRCs, aliasing and guards passed", flush=True)


def check_patterns():
    for flag in (
        "",
        "CHANGE",
        "QUAL=volatile",
        "POLY=123",
        "BIAS=4096",
        "EXTRA=1",
        "WIDTH=25",
        "WIDTH=5",
    ):
        exe = D / "pattern"
        args = (["-D" + flag] if flag else []) + ["study/apple/patterns.c", "-o", exe]
        sp.run([CC["clang"], "-O0", *args], check=True)
        reference = sp.check_output([exe])
        sp.run([CC["candidate"], "-O3", "-g", *args], check=True)
        assert sp.check_output([exe]) == reference, flag
        asm = sp.check_output(["otool", "-tv", exe], text=True)
        crc, rest = asm.split("_checksum:")[1].split("_read_field:")
        field, pair = rest.split("_classify:")
        assert ("crc32x" in crc) == (
            flag not in ("CHANGE", "QUAL=volatile", "POLY=123")
        ), flag
        assert ("crc32b" in crc) == (flag not in ("QUAL=volatile", "POLY=123")), flag
        assert ("ldrh" in field) == (
            flag not in ("QUAL=volatile", "EXTRA=1", "WIDTH=25", "WIDTH=5")
        ), flag
        assert ("uxtw #1]" in pair.split("\tret")[0]) == (flag != "BIAS=4096"), flag
        print("assembly and output passed", flag or "normal")


def check_table(full=("candidate",)):
    # Build an independent oracle directly from RFC 1951 section 3.2.6.
    packed = bytearray(1024)
    for symbol in range(288):
        if symbol < 144:
            code, width = symbol + 48, 8
        elif symbol < 256:
            code, width = symbol + 256, 9
        elif symbol < 280:
            code, width = symbol - 256, 7
        else:
            code, width = symbol - 88, 8
        bits = int(f"{code:0{width}b}"[::-1], 2)
        for key in range(bits, 512, 1 << width):
            struct.pack_into("<H", packed, 2 * key, width << 12 | symbol)
    for label in CC:
        exe = D / (label + "-check")
        assert exe.read_bytes().count(packed) == int(label in full), label
    print("All 512 little-endian decoder entries matched RFC 1951")
    return struct.unpack("<512H", packed)


def count_fields(table):
    # Parse the fixed-code members outside the timer. Count the times the
    # original 9-bit extraction needed the second word.
    cases = Path("build/cases.bin").read_bytes()
    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())
    raw = sp.check_output([D / "candidate-run"], input=cases + bytes(8))
    counts = []
    for name, case in ref["inputs"].items():
        size = struct.unpack_from("<I", raw)[0]
        data, raw = raw[4 : 4 + size], raw[4 + size :]
        assert hashlib.sha256(data).hexdigest() == case["gzip_sha256"]
        buf = int.from_bytes(data, "little")
        p, fields, cross, literals = 83, 0, 0, 0
        while p < (size - 8) * 8:
            fields += 1
            cross += (p & 31) > 23
            row = table[buf >> p & 511]
            code = row & 4095
            p += row >> 12
            if code < 256:
                literals += 1
                continue
            if code == 256:
                break
            assert code <= 285
            if 265 <= code < 285:
                p += ((code - 257) >> 2) - 1
            dist = int(f"{buf >> p & 31:05b}"[::-1], 2)
            assert dist < 30
            p += 5 + max(0, (dist >> 1) - 1)
        assert code == 256 and (p + 7) // 8 == size - 8
        counts.append((fields, cross, literals))
        print(name, "fields, crosses, literals", *counts[-1])
    print("total fields, crosses, literals", *map(sum, zip(*counts)))


if __name__ == "__main__":
    if not __debug__ or sha(SRC) != H:
        raise RuntimeError("require unmodified codec and assertions")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    check_lengths()
    check_patterns()
    table = check_table()
    if (D / "candidate-run").exists():
        count_fields(table)
