"""Generate a CPU tuning profile with independent heap and lookup inputs."""

import argparse
import json
from pathlib import Path
import statistics
import subprocess as sp
import sys
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--output", type=Path, required=True)
parser.add_argument(
    "--compiler", default="build/ftftlc.exe" if sys.platform == "win32" else "build/ftftlc"
)
args = parser.parse_args()
cc = args.compiler
profile = json.loads(sp.check_output([cc, "--detect-cpu"]))
windows = sys.platform == "win32"
if not (windows or sys.platform == "darwin") or profile["line_bytes"] not in (32, 64, 128):
    parser.error("requires native cache detection on Apple Silicon or Windows x64")
measurements = {"detected": profile.copy(), "working_sets": [], "search": {}}
with tempfile.TemporaryDirectory() as work:
    folder = Path(work)

    def build(label, settings):
        path = folder / (label + ".json")
        path.write_text(json.dumps(settings))
        binary = folder / (label + (".exe" if windows else ""))
        sp.run(
            [
                cc,
                "-O3",
                "-lockcputype",
                "-mcpu-profile=" + str(path),
                "study/cpu/calibration.c",
                "-o",
                binary,
            ],
            check=True,
        )
        return binary

    base = build("base", profile)
    for _ in range(3):
        data = sp.check_output([base, "2", str(profile["line_bytes"])], text=True)
        rows = [list(map(int, line.split())) for line in data.splitlines()]
        if [r[0] for r in rows] != [2**k for k in range(2, 19)] or not all(
            min(r) > 0 for r in rows
        ):
            raise RuntimeError("invalid calibration run")
        measurements["working_sets"].append(rows)

    def choose(key, choices, kind, lengths):
        binaries = {0: base}
        for v in choices:
            binaries[v] = build(key + str(v), dict(profile, **{key: v}))
        trials = {v: {n: [] for n in lengths} for v in binaries}
        for i in range(5):
            for n in lengths:
                order = list(binaries)
                order = order[i % len(order) :] + order[: i % len(order)]
                for v in order:
                    calls, ns = map(int, sp.check_output([binaries[v], str(kind), str(n)]).split())
                    if calls <= 0 or ns < 60000000:
                        raise RuntimeError("invalid timing")
                    trials[v][n].append(ns / calls)
        scores = {
            v: statistics.geometric_mean(
                statistics.median(t[n]) / statistics.median(trials[0][n]) for n in lengths
            )
            for v, t in trials.items()
        }
        best = min(scores, key=scores.get)
        # Keep the native heuristic when the measured difference is small.
        profile[key] = best if scores[best] < 0.97 else 0
        measurements["search"][key] = dict(ns=trials, relative_time=scores, selected=profile[key])
        print(key, scores, "selected", profile[key], flush=True)

    choose("probe_group", [16, 64] if windows else [64, 128, 256], 1, [768, 2048, 3584])
    if windows:
        base = build("lookup", profile)
        choose("tree_nodes", [1024, 1536, 2048], 0, [1537, 2112, 3584])
args.output.write_text(json.dumps(profile, indent=2) + "\n")
Path(str(args.output) + ".samples.json").write_text(json.dumps(measurements, indent=2) + "\n")
