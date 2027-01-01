"""Continuous, unfiltered Apple Silicon controls with the standard two-second timer."""

import argparse
import ctypes
import gzip
import json
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Barrier
from types import SimpleNamespace

from batches import DEST, OUT, run
from batches import measure as batch_measure
from publish import LABELS, check_inputs
from standard import fixtures


def by_length(data):
    """Permute complete records together with their independently computed answers."""
    _, _, raw, ref = next(row for row in fixtures() if row[0] == "nginx_hash")
    for ext, blob in (".bin", raw), (".ref", ref):
        assert (
            run.sha(blob) == data["sources"]["build/standard/fixtures/nginx_hash" + ext]
        )
    records = []
    pos = 8
    for i in range(0, len(ref), 8):
        end = pos + 1 + raw[pos]
        records.append((raw[pos:end], ref[i : i + 8]))
        pos = end
    records.sort(key=lambda pair: len(pair[0]))
    fields, answers = zip(*records, strict=True)
    return {".bin": raw[:8] + b"".join(fields) + raw[pos:], ".ref": b"".join(answers)}


def measure(name):
    with ThreadPoolExecutor(len(LABELS)) as pool:
        jobs = {k: pool.submit(run.measure, name, k) for k in LABELS}
        return {k: job.result() for k, job in jobs.items()}


SCHEDULES = ("previous", "forward", "ftftlc")


def sad_schedules(forward):
    """Compare two 64-byte load orders to the previous 32-byte loop."""
    barrier = Barrier(len(SCHEDULES))
    with (
        TemporaryDirectory(dir=DEST) as tmp,
        ThreadPoolExecutor(len(SCHEDULES)) as pool,
    ):
        folder = Path(tmp)
        for k in SCHEDULES:
            shutil.copy(forward if k == "forward" else run.D / k, folder / k)
            (folder / ("job-" + k)).mkdir()
        binaries = {k: run.sha((folder / k).read_bytes()) for k in SCHEDULES}
        jobs = {
            k: pool.submit(batch_measure, "sad", k, folder, barrier) for k in SCHEDULES
        }
        results = {k: job.result()[0] for k, job in jobs.items()}
        rows = {k: job.result()[1] for k, job in jobs.items()}
    raw = gzip.compress(
        json.dumps(rows, separators=(",", ":")).encode(), compresslevel=5, mtime=0
    )
    (DEST / "schedule.json.gz").write_bytes(raw)
    return {
        "binaries": binaries,
        "results": {"schedule": results},
        "batches": {"schedule": run.sha(raw)},
    }


def add_studies(parser):
    study = parser.add_mutually_exclusive_group()
    parser.set_defaults(focus="q8")
    study.add_argument(
        "--hash",
        action="store_const",
        const="nginx_hash",
        dest="focus",
        help="use NGINX hash instead of Q8",
    )
    study.add_argument(
        "--sobel",
        action="store_const",
        const="sobel",
        dest="focus",
        help="use OpenCV Sobel instead of Q8",
    )
    study.add_argument(
        "--sad",
        action="store_const",
        const="sad",
        dest="focus",
        help="use FFmpeg SAD instead of Q8",
    )
    return study


def main():
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    add_studies(parser)
    parser.add_argument(
        "--forward",
        type=Path,
        help="include a forward-order SAD worker in an extra scheduling comparison",
    )
    args = parser.parse_args()
    focus = args.focus
    if args.forward and (focus != "sad" or not args.forward.is_file()):
        parser.error(
            "--forward requires --sad and a path to the forward-order executable"
        )
    data = json.loads((DEST / "run.json").read_text())
    check_inputs(data, archived=False, focus=focus)
    run.F = OUT / "fixtures"
    worker = data["workers"][focus]
    run.D = OUT / worker
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    for ext in (".bin", ".ref"):
        path = run.F / (focus + ext)
        assert run.sha(path.read_bytes()) == data["sources"][str(path)]
    binaries = {k: run.sha((run.D / k).read_bytes()) for k in LABELS}
    assert all(v == data["binaries"][k][worker] for k, v in binaries.items())
    control = {"binaries": binaries, "results": {focus: measure(focus)}}
    if focus == "nginx_hash":
        # Separate supplemental input. Never touch the standard fixture directory.
        ordered = by_length(data)
        run.F = DEST / "order"
        run.F.mkdir(exist_ok=True)
        for ext, blob in ordered.items():
            (run.F / ("sorted_hash" + ext)).write_bytes(blob)
        control["sorted_hash"] = {ext: run.sha(blob) for ext, blob in ordered.items()}
        control["results"]["sorted_hash"] = measure("sorted_hash")
    if args.forward:
        control["schedule"] = sad_schedules(args.forward)
    (DEST / "control.json").write_text(json.dumps(control, indent=2) + "\n")


if __name__ == "__main__":
    main()
