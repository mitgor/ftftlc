"""Compare the mapped PE code bytes of the two x64 server builds."""
from hashlib import sha256
import json
from pathlib import Path
from struct import unpack_from
import sys


def code(path):
    raw = Path(path).read_bytes()
    pe, = unpack_from("<I", raw, 60)
    if raw[pe:pe+6] != b"PE\0\0\x64\x86":
        raise ValueError(f"{path} is not an x86-64 PE")
    count, opts = unpack_from("<H12xH", raw, pe + 6)
    for i in range(count):
        name, size, rva, disk, pos = unpack_from("<8s4I", raw, pe + 24 + opts + 40 * i)
        if name.rstrip(b"\0") == b".text":
            if not (0 < size <= disk and pos + disk <= len(raw)):
                raise ValueError(f"Unexpected .text layout in {path}")
            text = raw[pos:pos + size]
            return text, dict(sha256=sha256(raw).hexdigest(), text_bytes=size,
                              text_rva=rva, text_sha256=sha256(text).hexdigest())
    raise ValueError(f"Missing .text in {path}")


if __name__ == "__main__":
    a, first = code(sys.argv[1])
    b, second = code(sys.argv[2])
    delta = [i for i, (x, y) in enumerate(zip(a, b, strict=True)) if x != y]
    print(json.dumps(dict(ftftlc=first, ftlc=second, different_bytes=len(delta),
                          first_offset=min(delta, default=None), last_offset=max(delta, default=None)),
                     indent=2))
