"""Recheck variable Windows timings on the original executables and fixtures."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
from statistics import median
import sys
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run


def variable(results):
    for item in results.values():
        times = [s["cpu_ns"] / s["repeats"] for s in item["samples"]]
        center = median(times)
        if median(abs(t - center) for t in times) > 0.05 * center:
            return True
    return False


if not __debug__ or not run.WIN:
    raise RuntimeError("Run on Windows with assertions enabled")
run.args = SimpleNamespace(smoke=False)
cycles = Path("build/cycles")
standard = Path("build/standard")
out = {}
with ThreadPoolExecutor(4) as pool:
    for source in (cycles / "windows.json", standard / "run.json"):
        data = json.loads(source.read_text())
        for name, results in data["results"].items():
            if not variable(results):
                continue
            worker = data.get("workers", {}).get(name)
            run.D = standard / worker if worker else cycles
            run.F = (standard if worker else Path("build/native10")) / "fixtures"
            for ext in (".bin", ".ref"):
                path = run.F / (name + ext)
                assert run.sha(path.read_bytes()) == data["sources"][path.as_posix() if worker else path.name]
            hashes = {}
            for cc in results:
                hashes[cc] = run.sha((run.D / (cc + run.EXT)).read_bytes())
                original = data["binaries"][cc]
                assert hashes[cc] == (original[worker] if worker else original)
            jobs = {cc: pool.submit(run.measure, name, cc) for cc in results}
            out[name] = dict(binaries=hashes, results={cc: job.result() for cc, job in jobs.items()})
            (cycles / "repeat.json").write_text(json.dumps(out, indent=2) + "\n")
