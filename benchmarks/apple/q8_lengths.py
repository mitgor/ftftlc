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
GENERATIONS = (8, 31, 256)
PAIRS = (8, 31)
SHORT_STREAMS = (8, 15, 31)


def prefixes(data):
    _, _, raw, ref = next(row for row in fixtures() if row[0] == "q8")
    for ext, blob in ((".bin", raw), (".ref", ref)):
        assert run.sha(blob) == data["sources"]["build/standard/fixtures/q8" + ext]
    assert struct.unpack_from("<II", raw) == (0, 256)
    for n in range(1, 257):
        yield n, raw[:4] + struct.pack("<I", n) + raw[8:], ref[: 4 * n]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--cleanup", action="store_true", help="measure 4, 8, 12 and 15 blocks separately"
    )
    mode.add_argument(
        "--before",
        type=Path,
        help="include an older C++ worker for a separate 8, 31 and 256 comparison",
    )
    mode.add_argument(
        "--pairs", action="store_true", help="repeat 8 and 31 blocks with four worker orders"
    )
    parser.add_argument(
        "--include-fifteen", action="store_true",
        help="also measure 15 blocks with --pairs or --before",
    )
    parser.add_argument(
        "--include-full", action="store_true", help="also rotate the full 256 blocks with --pairs",
    )
    args = parser.parse_args()
    if args.include_full and not args.pairs:
        parser.error("--include-full requires --pairs")
    if args.include_fifteen and not (args.pairs or args.before):
        parser.error("--include-fifteen requires --pairs or --before")
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    lengths = CLEANUP if args.cleanup else LENGTHS
    output_name = "cleanup.json" if args.cleanup else "lengths.json"
    dest = DEST
    if args.pairs:
        lengths = SHORT_STREAMS if args.include_fifteen else PAIRS
        if args.include_full:
            lengths = (*lengths, 256)
        dest = DEST / "pairs"
        dest.mkdir(exist_ok=True)
        output_name = "run.json"
    if args.before:
        lengths = (*SHORT_STREAMS, 256) if args.include_fifteen else GENERATIONS
        dest = DEST / "generations"
        dest.mkdir(exist_ok=True)
        output_name = "run.json"
    data = json.loads((DEST / "run.json").read_text())
    check_inputs(data, archived=False, focus="q8")
    workers = OUT / "cpp"
    binaries = {k: run.sha((workers / k).read_bytes()) for k in COMPILERS}
    assert binaries == {k: data["binaries"][k]["cpp"] for k in COMPILERS}
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    with TemporaryDirectory(dir=DEST) as tmp:
        run.F = Path(tmp)
        if args.before:
            # Keep the regular workers and their job directories untouched.
            paths = {k: workers / k for k in COMPILERS}
            paths["before"] = args.before
            binaries["before"] = run.sha(args.before.read_bytes())
            workers = run.F / "workers"
            workers.mkdir()
            for k, path in paths.items():
                (workers / k).symlink_to(path.resolve())
                (workers / ("job-" + k)).mkdir()
        extra = {"binaries": binaries, "inputs": {}, "results": {}, "batches": {}}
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
        with ThreadPoolExecutor(len(binaries)) as pool:
            orders = len(binaries) if args.pairs else 1
            labels = list(binaries)
            for i in range(orders):
                # Rotate submission order. macOS still decides core placement.
                order = labels[i:] + labels[:i]
                for name in extra["inputs"]:
                    key = f"{name}_{i}" if args.pairs else name
                    barrier = Barrier(len(binaries))
                    jobs = {
                        k: pool.submit(measure, name, k, workers, barrier) for k in order
                    }
                    extra["results"][key] = {k: job.result()[0] for k, job in jobs.items()}
                    rows = {k: job.result()[1] for k, job in jobs.items()}
                    compressed = gzip.compress(
                        json.dumps(rows, separators=(",", ":")).encode(),
                        compresslevel=5,
                        mtime=0,
                    )
                    (dest / (key + ".json.gz")).write_bytes(compressed)
                    extra["batches"][key] = run.sha(compressed)
    (dest / output_name).write_text(json.dumps(extra, indent=2) + "\n")


if __name__ == "__main__":
    main()
