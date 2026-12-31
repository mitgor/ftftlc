"""Fixed-size inputs and independent full-output oracles for the native and guest runs."""

from pathlib import Path
import hashlib
import json
import struct
from collections import Counter

NAMES = ("decimal", "histogram", "fir", "heapsort", "gzip")
LABELS = ("ftftlc", "ftlc", "clang", "gcc")
D = Path("build/suite")
OUT = Path("benchmarks/results")
SOURCE = Path("benchmarks/suite")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def words(values):
    return struct.pack(f"<{len(values)}I", *values)


def fixtures():
    seed = 960
    nums = []
    for _ in range(4096):
        seed = (1664525 * seed + 1013904223) & 0xFFFFFFFF
        nums.append(seed)
    coeff = list(range(1, 16, 2)) + list(range(15, 0, -2))
    coeff = [x * 2 for x in coeff]
    assert sum(coeff) == 256
    fields = [x % 10 ** (i % 8 + 1) for i, x in enumerate(nums[:2048])]
    text = "".join(str(v) + "," for v in fields).encode("ascii")
    raw = words(nums)
    count = Counter(raw)
    samples = [v >> 16 for v in nums]
    filtered = [
        (128 + sum(a * b for a, b in zip(samples[i : i + 16], coeff))) >> 8
        for i in range(4080)
    ]
    keys = sorted(x ^ 0x80000000 for x in nums[:1024])
    corpus = Path("build/cases.bin").read_bytes()
    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())
    assert (
        sha(Path("build/codec.c").read_bytes())
        == ref["codec_sha256"]
        == "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"
    )
    members = list(ref["inputs"].values())
    assert len(corpus) == 16384 and len(members) == 4
    for i, member in enumerate(members):
        assert sha(corpus[4096 * i : 4096 * (i + 1)]) == member["sha256"]
    cases = [
        (text, len(text), words(fields)),
        (raw, 4096, words([count[i] for i in range(256)])),
        (words(samples), 4080, words(filtered)),
        (raw, 1024, words(keys)),
        (corpus, 4096, corpus),
    ]
    return {
        name: (data.ljust(16384, b"\0"), n, words(coeff), expected)
        for name, (data, n, expected) in zip(NAMES, cases, strict=True)
    }, members
