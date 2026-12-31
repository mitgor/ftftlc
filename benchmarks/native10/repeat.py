"""Repeat the two other tasks affected by extended E-core scheduling."""

import concurrent.futures
import ctypes
import json
from types import SimpleNamespace
import run

if __name__ == "__main__":
    if not __debug__ or run.WIN:
        raise RuntimeError("Run on Apple with assertions")
    run.args = SimpleNamespace(smoke=False)
    run.snapshot = ctypes.CDLL(str(run.D / "counters.dylib")).snapshot
    labels = json.loads((run.D / "apple.json").read_text())["binaries"]
    for k in labels:
        assert run.sha((run.D / k).read_bytes()) == labels[k]
    record = dict(binaries=labels, results={})
    with concurrent.futures.ThreadPoolExecutor(5) as pool:
        for name in ("composite", "gzip"):
            jobs = {k: pool.submit(run.measure, name, k) for k in labels}
            record["results"][name] = {k: v.result() for k, v in jobs.items()}
            (run.D / "apple-repeat.json").write_text(
                json.dumps(record, indent=2) + "\n"
            )
