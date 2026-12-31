"""Optional FTLC-only cross-check on identical text with debug symbols."""

import json
import os
import subprocess as sp
import sys
from pathlib import Path

from native import CC, D, sha

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from bench import REF, B, Machine


def trace():
    ref = json.loads(REF.read_text())["inputs"]
    data = (B / "cases.bin").read_bytes()
    cases = {k: data[i * 4096 : i * 4096 + 4096] for i, k in enumerate(ref)}
    samples = {}
    for run in ("native", "ablation"):
        samples.update(json.loads((D / (run + ".json")).read_text())["binaries"])
    all_counts = {}
    for name in ("release", "rbit_only", "hwcrc", "carry", "plain", "candidate"):
        binary = D / (name + "-run")
        sym = D / (name + "-sym")
        assert sha(binary) == samples[name]
        sp.run(
            [
                CC.get(name, D / name),
                "-O3",
                "-g",
                "-Ibuild",
                "study/apple/driver.c",
                "-o",
                sym,
            ],
            check=True,
        )
        m = Machine("apple", sym)
        assert m.text == Machine("apple", binary).text
        a = m.run(cases, ref)
        all_counts[name] = a
        print(name, a["encode"], a["decode"], a["encode"] + a["decode"])
    (D / "trace.json").write_text(json.dumps(all_counts, indent=2) + "\n")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    trace()
