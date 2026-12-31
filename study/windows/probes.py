"""Extra Windows workloads. Use exactly the executables from the timed run."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import random
import struct
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import order
import run


def inputs():
    rng = random.Random(927)
    for name in order.prepare():
        if name.startswith("structural-"):
            yield name

    def write(name, op, n, source, expected):
        header = struct.pack("<II", op, n)
        buf = struct.pack(f"<{len(source)}I", *source)
        assert len(buf) <= 16384
        (run.F / (name + ".bin")).write_bytes(
            header + buf.ljust(16384, b"\0") + bytes(64)
        )
        (run.F / (name + ".ref")).write_bytes(
            struct.pack(f"<{len(expected)}I", *expected)
        )
        return name

    for used in (256, 896):
        keys = rng.sample(range(1, 1 << 30), used + 1024)
        values = {key: rng.getrandbits(32) for key in keys[:used]}
        table = [0] * 2048
        for key, value in values.items():
            pos = ((key * 2654435761) & 0xFFFFFFFF) >> 22
            while table[2 * pos]:
                pos = (pos + 1) % 1024
            table[2 * pos : 2 * pos + 2] = [key, value]
        queries = [rng.choice(keys[:used]) for _ in range(1024)] + keys[used:]
        rng.shuffle(queries)
        yield write(
            f"lookup-{used}",
            9,
            len(queries),
            table + queries,
            [values.get(q, 0) for q in queries],
        )

    values = [rng.getrandbits(32) for _ in range(2817)]
    for n in (1536, 1537, 2816, 2817):
        yield write(
            f"heap-{n}", 3, n, values[:n], sorted(x ^ 0x80000000 for x in values[:n])
        )


if __name__ == "__main__":
    if not __debug__ or not run.WIN:
        raise RuntimeError("Run on Windows with assertions enabled")
    run.args = SimpleNamespace(smoke=False)
    run.D = Path("build/cycles")
    builds = json.loads((run.D / "windows.json").read_text())["binaries"]
    for k, digest in builds.items():
        assert run.sha((run.D / (k + ".exe")).read_bytes()) == digest
    data = dict(binaries=builds, inputs={}, results={})
    with ThreadPoolExecutor(len(builds)) as pool:
        for name in inputs():
            data["inputs"][name] = run.sha((run.F / (name + ".bin")).read_bytes())
            jobs = {k: pool.submit(run.measure, name, k) for k in builds}
            data["results"][name] = {k: v.result() for k, v in jobs.items()}
            (run.D / "probes.json").write_text(json.dumps(data, indent=2) + "\n")
