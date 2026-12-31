"""Rebuild IR960's binary fixture with a host compiler, without RTEMS."""

import hashlib
import json
import subprocess as sp
from pathlib import Path

B = Path("build")
IR = B / "ir960"
PIN = "34ad6790870142b133899958ed8d2f70cf93d54b"
PORT = IR / "ports/rtems"
REF = PORT / "gzip/results.json"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def prepare():
    if not IR.exists():
        sp.run(
            ["git", "clone", "--no-checkout", "https://github.com/mitgor/ir960", IR],
            check=True,
        )
        sp.run(["git", "-C", IR, "checkout", "--detach", PIN], check=True)
    assert (
        sp.check_output(["git", "-C", IR, "rev-parse", "HEAD"], text=True).strip()
        == PIN
    )
    ref = json.loads(REF.read_text())
    codec = (PORT / "gzip/codec.c").read_bytes()
    assert digest(codec) == ref["codec_sha256"]
    (B / "codec.c").write_bytes(codec)
    source = (PORT / "selfhost/compiler.c").read_bytes()
    seed = (PORT / "native/encode.c").read_bytes() + source
    (B / "fixture.c").write_bytes(
        seed
        + b"""
#include <stdio.h>
static unsigned arena[36000];
int main(void) {
    int c;
    unsigned i = 2048;
    while ((c = getchar()) != EOF) arena[i++] = c;
    unsigned n = ir960_compile_c(arena);
    if (!n || n > 12000) return 1;
    return fwrite(arena+24000, 4, n, stdout) != n;
}
"""
    )
    sp.run(["cc", "-O2", B / "fixture.c", "-o", B / "fixture"], check=True)
    binary = sp.check_output([B / "fixture"], input=seed)
    assert (
        digest(binary)
        == json.loads((PORT / "selfhost/resident.json").read_text())[
            "generation_sha256"
        ][0]
    )
    state = 960
    noise = bytearray()
    for _ in range(4096):
        state = (1664525 * state + 1013904223) & 0xFFFFFFFF
        noise.append(state >> 24)
    cases = {
        "repeat": b"IR960 RTEMS gzip" * 256,
        "source": source[:4096],
        "binary": binary[:4096],
        "noise": bytes(noise),
    }
    for k, data in cases.items():
        assert digest(data) == ref["inputs"][k]["sha256"]
    (B / "cases.bin").write_bytes(b"".join(cases.values()))
    return cases


if __name__ == "__main__":
    prepare()
