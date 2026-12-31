"""Extract and check linked ARM64 loops from an existing sustained run."""

import hashlib
import json
import os
import re
import subprocess as sp
import sys
from pathlib import Path

import lief

OUT = Path("benchmarks/results")
BIN = Path("build/suite")
WORK = Path("build/word_loops")


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def code(path):
    binary = lief.parse(str(path))
    text = binary.get_section("__text")
    return text.virtual_address, bytes(text.content)


def functions(image):
    asm = sp.check_output(["otool", "-tvV", image], text=True)
    sections = re.split(r"(?m)(?=^_[^\n]+:$)", asm)
    return {s.split(":")[0].split(".")[0][1:]: s.strip() + "\n" for s in sections[1:]}


def inspect(write):
    run = json.loads((OUT / "sustained.json").read_text())
    WORK.mkdir(parents=True, exist_ok=True)
    for name in ("ftftlc", "ftlc", "clang", "gcc"):
        exe = BIN / name
        assert sha(exe) == run["binaries"][name], name
        if name in ("ftftlc", "ftlc"):
            compiler = Path("build") / (
                "ftftlc" if name == "ftftlc" else "ftlc-a64-macos"
            )
            debug = WORK / (name + "-symbols")
            sp.run(
                [
                    compiler,
                    "-O3",
                    "-g",
                    "-Ibuild",
                    "benchmarks/suite/worker.c",
                    "-o",
                    debug,
                ],
                env={**os.environ, "FTLC_NOCACHE": "1", "FTLC_VERIFY_IR": "1"},
                check=True,
            )
            assert code(exe) == code(debug), name
            exe = debug
        listings = functions(exe)
        for task in ("fir", "histogram"):
            listing = listings[task]
            path = OUT / "asm" / f"{name}-{task}.asm"
            if write:
                path.write_text(listing)
            assert path.read_text() == listing, path
            ops = [line.split()[1] for line in listing.splitlines()[1:]]
            size = len(ops)
            while ops[size - 1] == "nop":
                size -= 1
            print(name, task, 4 * size, "bytes before trailing alignment")
            if name == "ftftlc" and task == "fir":
                assert ops.count("mla.4s") == 60 and ops.count("mul.4s") == 4
                assert not any("[sp" in line for line in listing.splitlines())
            if name == "ftftlc" and task == "histogram":
                assert ops.count("add.4s") >= 3 and "#0xc00" in listing


if __name__ == "__main__":
    if not __debug__ or sys.argv[1:] not in ([], ["--write"]):
        raise SystemExit("usage: python3 study/word_loops/inspect_code.py [--write]")
    inspect(bool(sys.argv[1:]))
