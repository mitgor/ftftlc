"""Short alternating PMU trials. Run after the paired comparison in README.md."""

import argparse
from contextlib import ExitStack, contextmanager
import csv
import ctypes
import hashlib
import json
import os
from pathlib import Path
import platform
import struct
import subprocess
import sys
import tempfile
import time

ROOT = Path("build/standard")
LABELS = ("previous", "ftftlc")
EVENTS = ("cycles", "instructions", "branch_misses", "cache_misses")


@contextmanager
def counters(pid):
    # ARM64 Linux perf_event_open. Read all four user events in one group.
    libc = ctypes.CDLL(None, use_errno=True)
    clock = ctypes.c_int()
    err = libc.clock_getcpuclockid(pid, ctypes.byref(clock))
    if err:
        raise OSError(err, os.strerror(err))
    leader = -1
    with ExitStack() as stack:
        for event in (0, 1, 5, 3):
            fmt = 8 | 1 | 2  # PERF_FORMAT_GROUP, time enabled and running
            flags = (1 << 5) | (1 << 6)  # exclude kernel and hypervisor
            attr = struct.pack("<II5Q16x", 0, 64, event, 0, 0, fmt, flags)
            fd = libc.syscall(241, attr, pid, -1, leader, 8)
            if fd < 0:
                err = ctypes.get_errno()
                raise OSError(err, "perf_event_open: " + os.strerror(err))
            stack.callback(os.close, fd)
            if leader == -1:
                leader = fd

        def read():
            size, enabled, running, *values = struct.unpack("<7Q", os.read(leader, 56))
            if size != len(EVENTS) or enabled != running:
                raise RuntimeError("Incomplete or multiplexed PMU group")
            return (time.clock_gettime_ns(clock.value), *values)

        yield read


@contextmanager
def worker(path, data, expected, sample_ns=40_000_000):
    with tempfile.TemporaryDirectory(dir=ROOT) as folder:
        out = Path(folder) / "output.bin"
        (Path(folder) / "input.bin").write_bytes(data)
        with subprocess.Popen(
            [path.resolve()], cwd=folder, stdin=subprocess.PIPE, stdout=subprocess.PIPE
        ) as proc:
            count = len(expected) // 4

            def batch(n):
                proc.stdin.write(f"{n}\n".encode())
                proc.stdin.flush()
                if int(proc.stdout.readline()) != (n * count) & 0xFFFFFFFF:
                    raise ValueError(f"{path} returned the wrong sum")

            def verify():
                out.unlink(missing_ok=True)
                batch(1)
                if out.read_bytes()[: len(expected)] != expected:
                    raise ValueError(f"{path} produced incorrect output")

            verify()
            with counters(proc.pid) as read:

                def interval(n):
                    before = read()
                    batch(n)
                    return [(v - u) / n for u, v in zip(before, read())]

                repeats = max(2, round(sample_ns / interval(2048)[0]))

                def measure():
                    interval(max(10, repeats // 10))
                    return interval(repeats)

                yield measure
            verify()
            proc.stdin.close()
            if proc.wait():
                raise RuntimeError(f"{path} exited with an error")


def trial(name, bins=None, blocks=None, original=None, extended=False, pinned=False):
    data = (ROOT / "fixtures" / (name + ".bin")).read_bytes()
    expected = (ROOT / "fixtures" / (name + ".ref")).read_bytes()
    if blocks is not None:
        # Keep both complete input planes, changing only the requested
        # prefix of independent results and the matching reference.
        if name not in ("sad", "q8") or not 1 <= blocks <= len(expected) // 4:
            raise ValueError(f"Invalid block count {blocks} for {name}")
        data = data[:4] + struct.pack("<I", blocks) + data[8:]
        expected = expected[: 4 * blocks]
    if bins is not None:
        # Keep the header and 16 coefficient words, change only the input.
        body = bytes(x % bins for x in data[8:-64])
        data = data[:8] + body + data[-64:]
        expected = struct.pack("<256I", *(body.count(i) for i in range(256)))
    folder = ROOT / {"q8": "cpp", "sad": "c"}.get(name, "native")
    paths = {label: folder / label for label in LABELS}
    if original is not None:
        revision, root, label = original
        earlier = root / folder.name / label
        if extended:
            paths[revision] = earlier
        else:
            paths = {revision: earlier, "ftftlc": paths["ftftlc"]}
    rows = {label: [] for label in paths}
    with ExitStack() as stack:
        duration = 100_000_000 if pinned else 400_000_000 if extended else 40_000_000
        if original and extended and not pinned:
            duration = 180_000_000
        measure = {
            label: stack.enter_context(worker(path, data, expected, duration))
            for label, path in paths.items()
        }
        order = tuple(paths)
        rounds = 15 if extended else 8
        if pinned:
            rounds = 9 if original else 10
        for i in range(rounds):
            start = i % len(order)
            for label in order[start:] + order[:start]:
                rows[label].append(measure[label]())
    for label, samples in rows.items():
        for i, sample in enumerate(samples, 1):
            yield [bins or name, label, i, *(f"{v:.6f}" for v in sample)]


LENGTHS = {
    "sad": (1, 3, 4, 7, 8, 12, 15, 16, 17, 24, 31, 32),
    "q8": (1, 2, 3, 4, 8, 15, 16, 17, 31, 32, 33, 64, 128, 255, 256),
}

# Exercise every short input and the first two wide-loop boundaries.
SWEEP = {
    "sad": tuple(range(1, 33)),
    "q8": (*range(1, 34), 47, 63, 64, 128, 255, 256),
}

# All positive cycle deltas in results/blocks/summary.md.
REGRESSIONS = {"sad": (1, 3, 8), "q8": (1, 16, 17, 33)}
# All positive cycle deltas in results/short/summary.md.
SHORT = {"sad": (4, 16), "q8": (2, 3, 4, 8, 15)}


def sweep(path, trials, extended=False):
    with path.open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["blocks", "workload", "compiler", "sample", "cpu_ns", *EVENTS])
        for lengths, original in trials:
            for name, sizes in lengths.items():
                for n in sizes:
                    for row in trial(name, blocks=n, original=original, extended=extended):
                        writer.writerow([n, *row])


# Compare every affected length with the worker before the regression.
Q8_BOUNDARIES = (16, 17, *range(20, 32), 33, 255)
PINNED = (20, 23, 26, 29, 30)


def extended_trials(path, original):
    revision = "cab48ef"
    source = Path(__file__).parent / "results/tails/control.json"
    hashes = json.loads(source.read_text())["binaries"]
    for folder, label, name in (
        (original, revision, "previous"),
        (ROOT, "previous", "ftftlc"),
    ):
        worker = folder / "cpp" / label
        if hashlib.sha256(worker.read_bytes()).hexdigest() != hashes[name]["cpp"]:
            raise ValueError(f"{worker} does not match {source}")
    earlier = (revision, original, revision)
    sweep(path, [({"q8": Q8_BOUNDARIES}, earlier)], extended=True)


def pinned_trials(path, original):
    # All three workers inherit the same affinity from the runner.
    # Rotate first position equally often within each core.
    allowed = os.sched_getaffinity(0)
    earlier = ("cab48ef", original, "cab48ef")
    try:
        with path.open("w") as stream:
            writer = csv.writer(stream, lineterminator="\n")
            writer.writerow(["core", "blocks", "workload", "compiler", "sample", "cpu_ns", *EVENTS])
            for core in sorted(allowed):
                os.sched_setaffinity(0, {core})
                for n in PINNED:
                    for row in trial("q8", blocks=n, original=earlier, extended=True, pinned=True):
                        writer.writerow([core, n, *row])
    finally:
        os.sched_setaffinity(0, allowed)


def lookup_trials(path):
    # Compare branch misses on the same core with five starts per worker.
    allowed = os.sched_getaffinity(0)
    try:
        with path.open("w") as stream:
            writer = csv.writer(stream, lineterminator="\n")
            writer.writerow(["core", "workload", "compiler", "sample", "cpu_ns", *EVENTS])
            for core in sorted(allowed):
                os.sched_setaffinity(0, {core})
                for row in trial("lookup", pinned=True):
                    writer.writerow([core, *row])
    finally:
        os.sched_setaffinity(0, allowed)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--original",
        type=Path,
        help="directory with the historical workers including cpp/cab48ef",
    )
    args = parser.parse_args()
    if sys.platform != "linux" or platform.machine() != "aarch64":
        raise SystemExit("Run on 64-bit ARM Linux")
    dest = Path("build/rpi5-probes")
    dest.mkdir(exist_ok=True)
    if args.original:
        control = Path(__file__).parent / "results/blocks/control.json"
        hashes = json.loads(control.read_text())["binaries"]
        trials = []
        for revision, label, sizes in (
            ("7744d4a", "previous", REGRESSIONS),
            ("6af77b5", "ftftlc", SHORT),
        ):
            for lang in ("c", "cpp"):
                path = args.original / lang / label
                if hashlib.sha256(path.read_bytes()).hexdigest() != hashes[label][lang]:
                    raise ValueError(f"{path} does not match {revision}")
            trials.append((sizes, (revision, args.original, label)))
        sweep(dest / "recovery.csv", trials)
        extended_trials(dest / "boundaries.csv", args.original)
        pinned_trials(dest / "cores.csv", args.original)
    lookup_trials(dest / "lookup-cores.csv")
    with (dest / "probes.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["workload", "compiler", "sample", "cpu_ns", *EVENTS])
        for name in ("varints", "lookup", "histogram", "sad", "q8"):
            writer.writerows(trial(name))
    with (dest / "histogram.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["active_bins", "schedule", "sample", "cpu_ns", *EVENTS])
        for bins in (256, 128, 64, 32, 16, 8, 4, 2, 1):
            writer.writerows(trial("histogram", bins))
    sweep(dest / "lengths.csv", [(SWEEP, None)])
    with (dest / "extended.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["workload", "compiler", "sample", "cpu_ns", *EVENTS])
        for name in ("lookup", "histogram", "sad", "q8"):
            writer.writerows(trial(name, extended=True))


if __name__ == "__main__":
    main()
