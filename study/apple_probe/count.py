"""Count lookup edges for the ARM64 disassembly comparison in the study."""

import json
from pathlib import Path
import struct
import sys

sys.path.insert(0, "benchmarks/native10")
import run

buf = (run.F / "lookup.bin").read_bytes()
expected = json.loads(Path("study/windows/results/apple.json").read_text())
if run.sha(buf) != expected["sources"]["lookup.bin"]:
    raise ValueError("Unexpected lookup input")
_, n = struct.unpack_from("<II", buf)
words = struct.unpack_from("<4096I", buf, 8)
steps = []
misses = 0
for key in words[2048 : 2048 + n]:
    start = ((key * 2654435761) & 0xFFFFFFFF) >> 22
    for retries in range(1024):
        found = words[2 * ((start + retries) & 1023)]
        if not found or found == key:
            misses += int(not found)
            steps.append(retries)
            break
    else:
        raise ValueError("Probe did not terminate")

last_lane = sum(r > 0 and r % 5 == 0 for r in steps)
print(n, "queries,", steps.count(0), "immediate exits,", misses, "misses")
print(sum(steps), "retries,", last_lane, "exits on the fifth retry lane")
print(sum(steps) + 2 * n - 2 * misses - 1 - last_lane, "predicted instructions saved")
