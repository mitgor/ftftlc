"""Re-use the original native harness with the new FTLC profiles."""

import json
import os
import sys
import subprocess as sp
from pathlib import Path

sys.path.insert(0, "study/apple")
import native as n

D = n.D = Path("build/arm64")
profiles = ("prev", "speed", "size")
cc = n.CC = {"clang": "/usr/bin/clang", **{k: D / k for k in profiles}}
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
if not __debug__ or n.sha(n.SRC) != n.H:
    raise RuntimeError("require unmodified codec and assertions")

if __name__ == "__main__":
    labels = list(cc)
    binaries = n.compile_bench(labels)
    result = n.measure(labels, 24, 4096)
    result.update(
        binaries=binaries,
        compilers={k: n.sha(v) for k, v in cc.items()},
        driver=n.sha("study/apple/driver.c"),
    )
    (D / "native.json").write_text(json.dumps(result, indent=2) + "\n")
    sp.run(
        [
            cc["clang"],
            "-O3",
            "-Ibuild",
            "-Wl,-dead_strip",
            "study/apple/driver.c",
            "-o",
            D / "stripped-run",
        ],
        check=True,
    )
