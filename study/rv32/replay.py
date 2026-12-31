"""Recompute the trace-derived report from the saved PC edges and linked images."""

import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mcu"))
import model

if not __debug__:
    raise RuntimeError("enable assertions")
model.D = Path("build/rv32")
report = json.loads(Path("study/rv32/results/results.json").read_text())
for label, saved in report.items():
    path = model.D / f"rv32imc-{label}.elf"
    assert hashlib.sha256(path.read_bytes()).hexdigest() == saved["elf_sha256"]
    result = model.model("rv32imc", label)
    for k, value in json.loads(json.dumps(result)).items():
        assert value == saved[k], (label, k)
    print(label, saved["total"]["instructions"], saved["total"]["cycles"], "verified")
