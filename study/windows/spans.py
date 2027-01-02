"""Measure short spans using the same two native workers as the 15-task comparison."""
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import struct
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run


def prefix(source, reference, n):
    assert struct.unpack_from("<II", source) == (6, 2048)
    data = struct.pack("<II", 6, n)
    for start in (8, 8 + 4 * 2048):
        data += source[start:start + 4 * n]
    return data.ljust(len(source), b"\0"), reference[:4 * n]


if __name__ == "__main__":
    if not __debug__ or not run.WIN:
        raise SystemExit("Run on Windows with assertions enabled")
    run.D = Path("build/cycles")
    run.args = SimpleNamespace(smoke=False)
    control = json.loads((run.D / "blend-control.json").read_text())
    for label, digest in control["binaries"].items():
        assert run.sha((run.D / (label + ".exe")).read_bytes()) == digest
    source, ref = [(run.F / ("composite." + suffix)).read_bytes() for suffix in ("bin", "ref")]
    assert run.sha(source) == control["sources"]["composite.bin"]
    assert run.sha(ref) == control["sources"]["composite.ref"]
    run.F = run.D / "spans"
    run.F.mkdir(exist_ok=True)
    data = dict(binaries=control["binaries"], results={}, sources={})
    with ThreadPoolExecutor(2) as pool:
        for i, n in enumerate((4, 12, 28, 48, 60, 64, 68, 112)):
            name = f"composite-{n}"
            for suffix, buf in zip(("bin", "ref"), prefix(source, ref, n)):
                path = run.F / f"{name}.{suffix}"
                path.write_bytes(buf)
                data["sources"][path.name] = run.sha(buf)
            labels = list(control["binaries"])
            jobs = {k: pool.submit(run.measure, name, k) for k in (labels[::-1] if i % 2 else labels)}
            data["results"][name] = {k: job.result() for k, job in jobs.items()}
    (run.D / "spans.json").write_text(json.dumps(data, indent=2) + "\n")
