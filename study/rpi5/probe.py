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
import random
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


OCCUPANCIES = (768, 800, 832, 864, 896, 928, 960, 992)


def fill_table(data, occupied):
    # The standard keys and queries are below 2^30. Inserting unrelated
    # keys preserves every hit and miss, including the zero miss payload.
    table = list(struct.unpack_from("<2048I", data, 8))
    queries = struct.unpack_from("<2048I", data, 8 + 8192)
    if max(queries) >= 1 << 30 or max(table[::2]) >= 1 << 30 or table[::2].count(0) != 256:
        raise ValueError("Unexpected lookup fixture")
    rng = random.Random(76)
    for key in rng.sample(range(1 << 30, 1 << 31), occupied - 768):
        slot = (key * 2654435761 & 0xFFFFFFFF) >> 22
        while table[slot * 2]:
            slot = (slot + 1) & 1023
        table[slot * 2 : slot * 2 + 2] = [key, key]
    return data[:8] + struct.pack("<2048I", *table) + data[8 + 8192:]


def trial(name, bins=None, blocks=None, original=None, extended=False, pinned=False,
          words=None, occupied=None):
    data = (ROOT / "fixtures" / (name + ".bin")).read_bytes()
    expected = (ROOT / "fixtures" / (name + ".ref")).read_bytes()
    if occupied is not None:
        if name != "lookup" or occupied not in OCCUPANCIES:
            raise ValueError(f"Invalid lookup occupancy {occupied}")
        data = fill_table(data, occupied)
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
        if words is not None:
            if name != "histogram" or not 1 <= words <= len(body) // 4:
                raise ValueError(f"Invalid histogram length {words}")
            data = data[:4] + struct.pack("<I", words) + data[8:]
            body = body[: 4 * words]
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
Q8_BOUNDARIES = (*range(1, 34), 255, 256)
PINNED = (2, 3, 4, 5, 6, 7, 8, 10, 14, *range(16, 33), 255, 256)
Q8_REPEAT = (1, 2, 3, 5, 6, 8, 9, 10, 14, 18, 23, 27, 28, 29, 255)
SAD_PINNED = (1, 2, 3, 4, 5, 6, 7, 8, 9, 17, 24, 26, 27, 28, 29, 32)
SAD_CHECKS = (1, 2, 3, 4, 5, 6, 7, 8, 13, 16, 17, 18, 24, 26, 27, 28, 29, 32)
SHORT_HISTOGRAMS = (
    (31, 16), (31, 256), (32, 2), (32, 4), (32, 8), (32, 16), (96, 1),
    (96, 4), (96, 8), (128, 2), (191, 4), (191, 8), (256, 8), (511, 4),
)
HISTOGRAM_REPEAT = (
    (31, 16), (32, 2), (32, 4), (32, 8), (32, 16), (96, 1), (96, 4),
    (128, 2), (191, 4), (511, 4), (None, 4), (64, 1), (64, 4), (128, 1),
)
DENSE_LOOKUP = (896, 928, 960, 992)
HISTOGRAM_WORDS = (31, 32, 64, 96, 127, 128, 191, 256, 384, 511, 512)


def control_hashes():
    path = Path(__file__).parent / "results/fourbins/control.json"
    hashes = json.loads(path.read_text())["binaries"]
    return {"b7dc178": hashes["previous"], "e3d178b": hashes["ftftlc"]}


def extended_trials(path, original):
    revision = "b7dc178"
    hashes = control_hashes()
    for folder, label, name in (
        (original, revision, revision),
        (ROOT, "previous", "e3d178b"),
    ):
        for lang in ("c", "cpp", "native"):
            worker = folder / lang / label
            if hashlib.sha256(worker.read_bytes()).hexdigest() != hashes[name][lang]:
                raise ValueError(f"{worker} does not match the saved control")
    earlier = (revision, original, revision)
    sweep(path, [({"q8": Q8_BOUNDARIES}, earlier)], extended=True)
    with path.with_name("regressions.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["case", "compiler", "sample", "cpu_ns", *EVENTS])
        for n in SAD_CHECKS:
            for row in trial("sad", blocks=n, original=earlier, extended=True):
                writer.writerow([f"sad-{n}", *row[1:]])
        for bins in (1, 2, 4, 8, 16):
            writer.writerows(trial("histogram", bins=bins, original=earlier, extended=True))
        for words, bins in SHORT_HISTOGRAMS:
            for row in trial("histogram", bins=bins, words=words, original=earlier, extended=True):
                writer.writerow([f"histogram-{words}-{bins}", *row[1:]])
        for n in OCCUPANCIES:
            for row in trial("lookup", occupied=n, original=earlier, extended=True):
                writer.writerow([f"lookup-{n}", *row[1:]])


def pinned_trials(path, original, name, lengths):
    # All three workers inherit the same affinity from the runner.
    # Rotate first position equally often within each core.
    allowed = os.sched_getaffinity(0)
    earlier = ("b7dc178", original, "b7dc178")
    try:
        with path.open("w") as stream:
            writer = csv.writer(stream, lineterminator="\n")
            size = {"histogram": "words_bins", "lookup": "occupied"}.get(name, "blocks")
            writer.writerow(["core", size, "workload", "compiler", "sample", "cpu_ns", *EVENTS])
            for core in sorted(allowed):
                os.sched_setaffinity(0, {core})
                for n in lengths:
                    if name == "histogram":
                        words, bins = n
                        size = f"{words or 'full'}/{bins}"
                        args = dict(words=words, bins=bins)
                    elif name == "lookup":
                        size, args = n, dict(occupied=n)
                    else:
                        size, args = n, dict(blocks=n)
                    for row in trial(name, original=earlier, extended=True, pinned=True, **args):
                        writer.writerow([core, size, name, *row[1:]])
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


def retry_trials(path, control):
    # Compare the push and the updated main with the tuned merge.
    hashes = control_hashes()
    for binary, label in ((control, "b7dc178"), (ROOT / "native/previous", "e3d178b")):
        if hashlib.sha256(binary.read_bytes()).hexdigest() != hashes[label]["native"]:
            raise ValueError(f"{binary} does not match the saved control")
    data = (ROOT / "fixtures/lookup.bin").read_bytes()
    expected = (ROOT / "fixtures/lookup.ref").read_bytes()
    paths = {"previous": ROOT / "native/previous", "b7dc178": control, "ftftlc": ROOT / "native/ftftlc"}
    allowed = os.sched_getaffinity(0)
    try:
        with path.open("w") as stream:
            writer = csv.writer(stream, lineterminator="\n")
            writer.writerow(["core", "workload", "compiler", "sample", "cpu_ns", *EVENTS])
            for core in sorted(allowed):
                os.sched_setaffinity(0, {core})
                with ExitStack() as stack:
                    measure = {
                        k: stack.enter_context(worker(p, data, expected, 320_000_000))
                        for k, p in paths.items()
                    }
                    # Each permutation occurs three times per core.
                    for i in range(18):
                        order = list(paths)
                        if i % 2:
                            order.reverse()
                        for label in order[i % 3:] + order[:i % 3]:
                            values = (f"{v:.6f}" for v in measure[label]())
                            writer.writerow([core, "lookup", label, i + 1, *values])
    finally:
        os.sched_setaffinity(0, allowed)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--original",
        type=Path,
        help="directory with the historical workers including c, cpp and native workers named b7dc178",
    )
    parser.add_argument("--retry-control", type=Path, help="run only the three-worker lookup test with the native worker from b7dc178")
    args = parser.parse_args()
    if sys.platform != "linux" or platform.machine() != "aarch64":
        raise SystemExit("Run on 64-bit ARM Linux")
    dest = Path("build/rpi5-probes")
    dest.mkdir(exist_ok=True)
    if args.retry_control:
        retry_trials(dest / "lookup-verify.csv", args.retry_control)
        return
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
        pinned_trials(dest / "cores.csv", args.original, "q8", PINNED)
        pinned_trials(dest / "sad-cores.csv", args.original, "sad", SAD_PINNED)
        retry_trials(dest / "lookup-verify.csv", args.original / "native/b7dc178")
    lookup_trials(dest / "lookup-cores.csv")
    with (dest / "lookup-density.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["occupied", "workload", "compiler", "sample", "cpu_ns", *EVENTS])
        for occupied in OCCUPANCIES:
            for row in trial("lookup", occupied=occupied):
                writer.writerow([occupied, *row])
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
    with (dest / "histogram-lengths.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["words", "active_bins", "schedule", "sample", "cpu_ns", *EVENTS])
        for words in HISTOGRAM_WORDS:
            for bins in (256, 16, 8, 4, 2, 1):
                for row in trial("histogram", bins=bins, words=words):
                    writer.writerow([words, *row])
    sweep(dest / "lengths.csv", [(SWEEP, None)])
    with (dest / "extended.csv").open("w") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["workload", "compiler", "sample", "cpu_ns", *EVENTS])
        for name in ("lookup", "histogram", "sad", "q8"):
            writer.writerows(trial(name, extended=True))
    if args.original:
        pinned_trials(dest / "repeat.csv", args.original, "q8", Q8_REPEAT)
        pinned_trials(dest / "histogram-repeat.csv", args.original, "histogram", HISTOGRAM_REPEAT)
        pinned_trials(dest / "dense-cores.csv", args.original, "lookup", DENSE_LOOKUP)


if __name__ == "__main__":
    main()
