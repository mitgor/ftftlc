"""Disable individual passes in disposable compiler trees, leaving the working tree alone."""

import os
import shutil
import subprocess as sp
import sys
import tempfile
from pathlib import Path

from native import CC, D


def compiler(label):
    with tempfile.TemporaryDirectory(dir=D) as tmp:
        src = Path(tmp) / "src"
        shutil.copytree("src", src)
        arch = src / "arch/a64"

        def remove(name, line):
            path = arch / name
            s = path.read_text()
            if s.count(line) != 1:
                raise RuntimeError(f"unexpected {name} version")
            path.write_text(s.replace(line, ""))

        if label == "rbit_only":
            remove("codegen.cpp", "IeeeCrc::lower(*f);")
        if label == "carry":
            remove(
                "bit_window.h",
                """        if (narrow(f, block, uses)) {
            uses.clear();
            changed = true;
            continue;
        }
""",
            )
        else:
            remove("codegen.cpp", "BitWindow::lower(*f);")
        sp.run(
            [
                CC["release"],
                "-std=c++23",
                "-O3",
                "-DFTL_ARCH_A64",
                "-DFTL_OS_MACOS",
                "-I" + str(src),
                "-Ibuild/gen",
                src / "unity.cpp",
                "-o",
                D / label,
            ],
            check=True,
        )


if __name__ == "__main__":
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1", RESULT="ablation.json")
    labels = ["rbit_only", "hwcrc", "carry"]
    for k in labels:
        compiler(k)
    sp.run([sys.executable, "study/apple/native.py", *labels, "plain"], check=True)
