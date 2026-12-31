"""Input bytes and independent exact oracles for the C and C++ workers."""

from random import Random
from struct import pack, unpack
from urllib.parse import quote_from_bytes


def words(values):
    return b"".join(pack("<I", x & 0xFFFFFFFF) for x in values)


def cases():
    rng = Random(0xF7F7)
    data = rng.randbytes(16384)
    pairs = list(zip(*[unpack("<8192b", part) for part in (data[:8192], data[8192:])]))
    dots = [sum(a * b for a, b in pairs[i : i + 32]) for i in range(0, 8192, 32)]
    yield "q8", "cpp", 0, 256, data, words(dots)

    dx = (-1, 0, 1, -2, 0, 2, -1, 0, 1)
    dy = (-1, -2, -1, 0, 0, 0, 1, 2, 1)
    gradients = []
    for y in range(1, 63):
        for x in range(1, 63):
            pixels = [
                data[64 * r + c]
                for r in range(y - 1, y + 2)
                for c in range(x - 1, x + 2)
            ]
            gradients.extend(sum(a * b for a, b in zip(pixels, k)) for k in (dx, dy))
    yield "sobel", "cpp", 1, 64, data[:4096], words(gradients)

    diff = [abs(a - b) for a, b in zip(data, data[8192:])]
    sums = [sum(diff[i : i + 256]) for i in range(0, len(diff), 256)]
    yield "sad", "c", 0, 32, data, words(sums)

    names = b"""Host Content-Type Content-Length Accept-Encoding Authorization
        User-Agent X-Forwarded-For Referer Cookie Accept-Language Connection
        If-Modified-Since Sec-Fetch-Mode Upgrade-Insecure-Requests""".split()
    fields = [rng.choice(names) for _ in range(512)]
    raw = b"".join(bytes([len(s)]) + s for s in fields)
    hashes = [
        sum(c * 31**i for i, c in enumerate(reversed(s.lower()))) % (1 << 64)
        for s in fields
    ]
    yield "nginx_hash", "c", 1, len(fields), raw, pack("<512Q", *hashes)

    # Every byte value plus a mix of ordinary text, reserved bytes and UTF-8.
    chunks = [b"docs", b"/path?q=a+b&lang=", b"api-v1.2_~", b"100% ", "café".encode()]
    uri = (bytes(range(256)) + b"".join(rng.choices(chunks, k=2048)))[:8192]
    escaped = quote_from_bytes(uri, safe="").encode("ascii")
    ref = pack("<I", len(escaped)) + escaped + bytes(-len(escaped) % 4)
    yield "nginx_escape", "c", 2, len(uri), uri, ref


def fixtures():
    for name, lang, op, n, payload, expected in cases():
        assert len(payload) <= 16384 and 0 < len(expected) <= 32768
        assert len(expected) % 4 == 0
        yield name, lang, pack("<II", op, n) + payload.ljust(16384, b"\0"), expected
