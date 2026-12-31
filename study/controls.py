"""Bypass the bridge to distinguish pass effects from backend quality."""

import json
import subprocess as sp

from bench import REF, TARGETS, B, Machine, build, prepare, specialize
from esp import measure

if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("run with assertions enabled")
    cases = prepare()
    specialize()
    ref = json.loads(REF.read_text())["inputs"]
    report = {}
    for target in ["apple", *TARGETS, "lx6"]:
        report[target] = {}
        for label in ["codec", "fixed"]:
            if target == "lx6":
                result = measure(label, cases, ref)
            else:
                if target == "apple":
                    path = B / f"apple-{label}"
                    sp.run(
                        [
                            "clang",
                            "-mcpu=generic",
                            "-march=armv8-a+nosha3",
                            "-O3",
                            "-ffreestanding",
                            "-fno-builtin",
                            "-Ibuild",
                            *(["-DFIXED"] if label == "fixed" else []),
                            "study/entry.c",
                            "-o",
                            path,
                        ],
                        check=True,
                    )
                else:
                    path = build(target, label)
                result = Machine(target, path).run(cases, ref)
            print(target, label, result["encode"], result["decode"], flush=True)
            report[target][label] = result
        (B / "controls.json").write_text(json.dumps(report, indent=2) + "\n")
