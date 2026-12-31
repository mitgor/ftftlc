"""Generate once on the Mac and transfer identical binary fixtures to Windows."""

import json
import math
import struct
import sys
from pathlib import Path

sys.path[:0] = ["benchmarks/suite", "benchmarks/extended"]
import cases
import inputs


def channel():
    # Independent double-precision reference, pull streaming after collision.
    directions = [
        (0, 0),
        (1, 0),
        (0, 1),
        (1, 1),
        (-1, 1),
        (-1, 0),
        (0, -1),
        (-1, -1),
        (1, -1),
    ]

    def equilibrium(rho, u, v):
        for a, b in directions:
            w = (4 / 9, 1 / 9, 1 / 36)[a * a + b * b]
            d = a * u + b * v
            yield w * rho * (1 + 3 * d + 4.5 * d * d - 1.5 * (u * u + v * v))

    seed = [
        p
        for y in range(16)
        for x in range(16)
        for p in equilibrium(
            1 + 0.001 * math.sin(math.pi * x / 8),
            0.04,
            0.01 * math.cos(math.pi * x / 8),
        )
    ]
    raw = struct.pack("<2304f", *seed)
    data = struct.unpack("<2304f", raw)
    for _ in range(8):
        post = []
        for i in range(0, len(data), 9):
            f = data[i : i + 9]
            rho = sum(f)
            u, v = [sum(x * d[k] for x, d in zip(f, directions)) / rho for k in (0, 1)]
            err = [x - e for x, e in zip(f, equilibrium(rho, u, v))]
            post.append(
                [
                    x
                    - (1.25 + 8 / 9) * err[j] / 2
                    - (1.25 - 8 / 9) * err[(j + 3) % 8 + 1 if j else 0] / 2
                    for j, x in enumerate(f)
                ]
            )
        data = []
        for y in range(16):
            for x in range(16):
                for j, (a, b) in enumerate(directions):
                    if 0 <= y - b < 16:
                        data.append(post[16 * (y - b) + (x - a) % 16][j])
                    else:
                        data.append(post[16 * y + x][(j + 3) % 8 + 1])
    assert abs(sum(data) - sum(seed)) < 0.0001
    return raw.ljust(16384, b"\0"), 8, bytes(64), struct.pack("<2304f", *data)


if __name__ == "__main__":
    d = Path("build/native10/fixtures")
    d.mkdir(exist_ok=True, parents=True)
    jobs, members = inputs.fixtures()
    jobs.update({k: (a, n, bytes(64), e) for k, (a, n, e) in cases.fixtures().items()})
    jobs["fluid"] = channel()
    for i, (name, (data, n, coeff, expected)) in enumerate(jobs.items()):
        (d / (name + ".bin")).write_bytes(
            struct.pack("<II", i + (i > 4), n) + data + coeff
        )
        (d / (name + ".ref")).write_bytes(expected)
    (d / "members.json").write_text(json.dumps(members))
