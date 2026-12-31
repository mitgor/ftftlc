"""Continuous, unfiltered Q8 or NGINX hash controls with the standard two-second timer."""

import argparse
import ctypes
import json
import sys
from concurrent.futures import ThreadPoolExecutor
from types import SimpleNamespace

from batches import DEST, OUT, run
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


def main():
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--hash", action="store_true", help="measure NGINX hash instead of Q8"
    )
    focus = "nginx_hash" if parser.parse_args().hash else "q8"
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
    (DEST / "control.json").write_text(json.dumps(control, indent=2) + "\n")


if __name__ == "__main__":
    main()
