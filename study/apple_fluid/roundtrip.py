"""Cross-check the timed SDK workers on three additional untimed inputs."""

import json
import lzma
from hashlib import sha256
from pathlib import Path
import random
from subprocess import check_output
from tempfile import TemporaryDirectory

if not __debug__:
    raise RuntimeError("Enable assertions")
out = Path("build/7z")
config = json.loads((out / "build.json").read_text())
size = config["inputs"]["plain"]["bytes"]
rng = random.Random(705)
page = rng.randbytes(4096)
cases = {
    "periodic": (b"abcde" * (size // 5 + 1))[:size],
    "window": page + rng.randbytes((1 << 20) - len(page)) + page * 16,
    "random": rng.randbytes(size),
}


def call(label, op, buf):
    binary = out / label
    assert sha256(binary.read_bytes()).hexdigest() == config["workers"][label]
    with TemporaryDirectory() as tmp:
        job = Path(tmp)
        (job / "input.bin").write_bytes(bytes([op]) + buf)
        n = check_output([binary.resolve()], input=b"1\n0\n", cwd=job, timeout=120)
        output = (job / "output.bin").read_bytes()
        assert len(output) == int(n)
        return output


for name, data in cases.items():
    assert len(data) == size
    reference = call("clang", 0, data)
    header = reference[:5] + size.to_bytes(8, "little")
    assert lzma.decompress(header + reference[5:], format=lzma.FORMAT_ALONE) == data
    for worker in config["workers"]:
        assert call(worker, 0, data) == reference, (name, worker)
        assert call(worker, 1, reference) == data, (name, worker)
    print("PASS", name, len(reference), sha256(reference).hexdigest())
