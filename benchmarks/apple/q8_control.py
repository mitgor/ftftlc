"""One continuous, unfiltered Q8 round with the standard two-second timer."""

import ctypes
import json
import sys
from concurrent.futures import ThreadPoolExecutor
from types import SimpleNamespace

from batches import DEST, OUT, run
from publish import LABELS, check_inputs


def main():
    if not __debug__ or sys.platform != "darwin":
        sys.exit("Run on Apple Silicon with assertions enabled")
    data = json.loads((DEST / "run.json").read_text())
    check_inputs(data, archived=False, grouped=True)
    run.F = OUT / "fixtures"
    run.D = OUT / "cpp"
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    for ext in (".bin", ".ref"):
        path = run.F / ("q8" + ext)
        assert run.sha(path.read_bytes()) == data["sources"][str(path)]
    binaries = {k: run.sha((run.D / k).read_bytes()) for k in LABELS}
    assert all(v == data["binaries"][k]["cpp"] for k, v in binaries.items())
    with ThreadPoolExecutor(len(LABELS)) as pool:
        jobs = {k: pool.submit(run.measure, "q8", k) for k in LABELS}
        results = {k: job.result() for k, job in jobs.items()}
    control = {"binaries": binaries, "results": {"q8": results}}
    (DEST / "control.json").write_text(json.dumps(control, indent=2) + "\n")


if __name__ == "__main__":
    main()
