"""Input-order sensitivity diagnostic. Reuse the measured Windows executables."""

import concurrent.futures
import json
import random
import re
import struct
from types import SimpleNamespace
import run


def prepare():
    rng = random.Random(42)
    strings = ["x" * i + '\\"' for i in range(32)] * 18
    values = list(struct.unpack("<3072I", (run.F / "varints.ref").read_bytes()))
    rng.shuffle(strings)
    rng.shuffle(values)
    run.F = run.D / "order"
    run.F.mkdir(exist_ok=True)
    for order in ["shuffled", "grouped"]:
        if order == "grouped":
            strings.sort(key=len)
            values.sort(key=lambda i: max(1, (i.bit_length() + 6) // 7))
        text = json.dumps(strings, separators=(",", ":")).encode()
        offsets = [
            m.start()
            for m in re.finditer(rb'"(?:[^"\\]|\\.)*"|[][{},:]', text)
            if m[0][:1] != b'"'
        ]
        stream = bytearray()
        for v in values:
            while v >= 128:
                stream.append(128 + (v & 127))
                v >>= 7
            stream.append(v)
        for tag, op, data, expected in [
            ("structural", 7, text, offsets),
            ("varints", 8, stream, values),
        ]:
            assert len(data) <= 16384
            key = tag + "-" + order
            fixture = (
                struct.pack("<II", op, len(data)) + data.ljust(16384, b"\0") + bytes(64)
            )
            (run.F / (key + ".bin")).write_bytes(fixture)
            (run.F / (key + ".ref")).write_bytes(
                struct.pack(f"<{len(expected)}I", *expected)
            )
            yield key


if __name__ == "__main__":
    if not __debug__ or not run.WIN:
        raise RuntimeError("Run on Windows with assertions")
    run.args = SimpleNamespace(smoke=False)
    labels = ["ftftlc", "ftlc", "clang", "gcc", "previous"]
    expected = json.loads((run.D / "windows.json").read_text())["binaries"]
    for k in labels:
        assert run.sha((run.D / (k + ".exe")).read_bytes()) == expected[k]
    report = dict(binaries=expected, results={})
    with concurrent.futures.ThreadPoolExecutor(5) as pool:
        for name in prepare():
            jobs = {k: pool.submit(run.measure, name, k) for k in labels}
            report["results"][name] = {k: v.result() for k, v in jobs.items()}
            (run.D / "order.json").write_text(json.dumps(report, indent=2) + "\n")
