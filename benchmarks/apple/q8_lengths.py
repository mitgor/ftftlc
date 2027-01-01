"""Check every legal Q8 prefix and measure the cleanup paths on Apple Silicon."""

import argparse
import ctypes
import gzip
import json
import struct
import subprocess as sp
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Barrier

from batches import DEST, OUT, measure, run
from publish import check_inputs
from standard import fixtures

COMPILERS = ("ftftlc", "previous", "clang", "gcc")
LENGTHS = (1, 2, 3, 31, 255, 256)
CLEANUP = (4, 8, 12, 15)


def prefixes(data):
    _, _, raw, ref = next(row for row in fixtures() if row[0] == "q8")
    for ext, blob in ((".bin", raw), (".ref", ref)):
        assert run.sha(blob) == data["sources"]["build/standard/fixtures/q8" + ext]
    assert struct.unpack_from("<II", raw) == (0, 256)
    for n in range(1, 257):
        yield n, raw[:4] + struct.pack("<I", n) + raw[8:], ref[: 4 * n]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--cleanup", action="store_true", help="measure 4, 8, 12 and 15 blocks separately"
    )
    cleanup = parser.parse_args().cleanup
    lengths = CLEANUP if cleanup else LENGTHS
    output_name = "cleanup.json" if cleanup else "lengths.json"
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    data = json.loads((DEST / "run.json").read_text())
    check_inputs(data, archived=False, focus="q8")
    workers = OUT / "cpp"
    binaries = {k: run.sha((workers / k).read_bytes()) for k in COMPILERS}
    assert binaries == {k: data["binaries"][k]["cpp"] for k in COMPILERS}
    extra = {"binaries": binaries, "inputs": {}, "results": {}, "batches": {}}
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    with TemporaryDirectory(dir=DEST) as tmp:
        run.F = Path(tmp)
        for n, raw, expected in prefixes(data):
            (run.F / "input.bin").write_bytes(raw)
            output = run.F / "output.bin"
            output.unlink(missing_ok=True)
            count = sp.check_output(
                [(workers / "ftftlc").resolve()], cwd=tmp, input=b"1\n0\n"
            )
            assert int(count) == n and output.read_bytes() == expected, n
            if n in lengths:
                name = f"q8_{n}"
                (run.F / (name + ".bin")).write_bytes(raw)
                (run.F / (name + ".ref")).write_bytes(expected)
                extra["inputs"][name] = [run.sha(raw), run.sha(expected)]
        print("Verified 256 Q8 lengths", flush=True)
        with ThreadPoolExecutor(len(COMPILERS)) as pool:
            for name in extra["inputs"]:
                barrier = Barrier(len(COMPILERS))
                jobs = {
                    k: pool.submit(measure, name, k, workers, barrier)
                    for k in COMPILERS
                }
                extra["results"][name] = {k: job.result()[0] for k, job in jobs.items()}
                rows = {k: job.result()[1] for k, job in jobs.items()}
                compressed = gzip.compress(
                    json.dumps(rows, separators=(",", ":")).encode(),
                    compresslevel=5,
                    mtime=0,
                )
                (DEST / (name + ".json.gz")).write_bytes(compressed)
                extra["batches"][name] = run.sha(compressed)
    (DEST / output_name).write_text(json.dumps(extra, indent=2) + "\n")


if __name__ == "__main__":
    main()
