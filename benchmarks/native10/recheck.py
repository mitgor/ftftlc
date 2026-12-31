"""Repeat the mixed-core FIR run and measure one worker at a time on Apple."""

import concurrent.futures
import ctypes
import json
from types import SimpleNamespace
import run


def repeat():
    original = json.loads((run.D / "apple.json").read_text())
    assert len(original["results"]) == 10
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL(str(run.D / "counters.dylib")).snapshot
    labels = original["binaries"]
    for k in labels:
        assert run.sha((run.D / k).read_bytes()) == labels[k]
    record = dict(binaries=labels, results={})
    with concurrent.futures.ThreadPoolExecutor(5) as pool:
        jobs = {k: pool.submit(run.measure, "fir", k) for k in labels}
        record["results"]["fir"] = {k: v.result() for k, v in jobs.items()}
    for name in ("composite", "structural", "varints"):
        record["results"][name] = {"ftftlc": run.measure(name, "ftftlc")}
        (run.D / "apple-recheck.json").write_text(json.dumps(record, indent=2) + "\n")


if __name__ == "__main__":
    if not __debug__ or run.WIN:
        raise RuntimeError("Run on Apple with assertions")
    repeat()
