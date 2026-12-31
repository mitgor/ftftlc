"""Rebuild one profile at a time and verify every traced member."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mcu"))
import compile, trace

D = Path("build/xt")
compile.D = trace.D = D
CPUS = ("esp32", "esp32s3")
PROFILES = (
    "gcc",
    "clang",
    "legacy",
    "share",
    "append",
    "portable",
    "ftlc",
    "two",
    "small",
    "tiny",
)

if __name__ == "__main__":
    for label in sys.argv[1:] or PROFILES:
        for cpu in CPUS:
            compile.build(cpu, label, "--emit-mcu=" + cpu if label == "ftlc" else None)
            trace.capture(cpu, label)
