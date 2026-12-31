"""Portable, deterministic inputs with independent complete-output references."""

import json
import random
import re
import struct
from pathlib import Path

HERE = Path(__file__).parent
D = Path("build/extended")
OUT = HERE / "results"
LABELS = ("ftftlc", "ftlc", "clang", "gcc")
NAMES = ("composite", "structural", "varints", "lookup")


def words(v):
    return struct.pack(f"<{len(v)}I", *v)


def fixtures():
    rng = random.Random(960)
    a = [rng.getrandbits(32) for i in range(2048)]
    b = [rng.getrandbits(24) | 0xFF000000 for i in a]
    colors = []
    for x, y in zip(a, b):
        alpha = x >> 24
        colors.append(
            0xFF000000
            + sum(
                round(
                    (((x >> k) & 255) * alpha + ((y >> k) & 255) * (255 - alpha)) / 255
                )
                << k
                for k in (0, 8, 16)
            )
        )
    rows = [
        {
            "id": i,
            "title": 'News: "a,b" [x] {z} \\ café ' + str(rng.getrandbits(19)),
            "live": bool(i % 2),
            "tags": [i % 7, i % 31],
        }
        for i in range(160)
    ]
    raw = json.dumps(rows, ensure_ascii=False, separators=(",", ":")).encode()
    assert json.loads(raw) == rows
    offsets = [
        m.start()
        for m in re.finditer(rb'"(?:[^"\\]|\\.)*"|[][{},:]', raw)
        if m[0][:1] != b'"'
    ]
    values = [
        rng.getrandbits((7, 14, 7, 21, 28, 7, 14, 32)[i % 8]) for i in range(3072)
    ]
    stream = bytearray()
    for v in values:
        while v >= 128:
            stream.append(128 + (v % 128))
            v //= 128
        stream.append(v)
    keys = rng.sample(range(1, 1 << 30), 1280)
    items = {key: rng.getrandbits(32) or 1 for key in keys[:768]}
    table = [0] * 2048
    for key, value in items.items():
        slot = ((key * 2654435761) & 0xFFFFFFFF) >> 22
        while table[slot * 2]:
            slot = (slot + 1) % 1024
        table[2 * slot : 2 * slot + 2] = [key, value]
    queries = [
        rng.choice(keys[:32] if i % 4 == 0 else keys[:768]) for i in range(1536)
    ] + keys[768:]
    rng.shuffle(queries)
    cases = [
        (words(a + b), len(a), words(colors)),
        (raw, len(raw), words(offsets)),
        (bytes(stream), len(stream), words(values)),
        (
            words(table + queries),
            len(queries),
            words([items.get(q, 0) for q in queries]),
        ),
    ]
    assert all(len(data) <= 16384 for data, n, expected in cases)
    assert sum(len(expected) + 8 for _, _, expected in cases) <= 0x3008 * 4
    return {
        name: (data.ljust(16384, b"\0"), n, expected)
        for name, (data, n, expected) in zip(NAMES, cases, strict=True)
    }
