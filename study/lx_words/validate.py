"""Relink unchanged kernel objects with independent full-buffer reference checks."""

import os
import struct
import sys
from pathlib import Path

from elftools.elf.elffile import ELFFile

sys.path.insert(0, "study")
from esp import execute
from lx import run as lx

if not __debug__:
    raise RuntimeError("Enable assertions")
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
cc = lx.compile
cc.SRC = Path("study/lx_words/probes.c")
for cpu in lx.CPUS:
    d = cc.D = Path("build/lx-check") / cpu
    d.mkdir(parents=True, exist_ok=True)
    driver = Path("build/ftftlc-ilp32").resolve()
    link = d / driver.name
    if not link.exists():
        link.symlink_to(driver)
    assert link.samefile(driver)
    stub = d / "stub.c"
    stub.write_text("void run(void) {}\n")
    cc.build(cpu, "probe", "--emit-mcu-fast=" + cpu, harness=stub)
    ll = (d / (cpu + "-probe.ll")).read_text()
    assert ll.count("mull $13,") == 32, ll.count("mull $13,")
    assert ll.count("l8ui $3, $0, 0") == 1
    binary = d / "check.elf"
    cc.run(
        f"build/xtensa-esp-elf/bin/xtensa-{cpu}-elf-gcc",
        "-mabi=windowed",
        "-mtext-section-literals",
        "-O2",
        "-ffreestanding",
        "-nostdlib",
        "-T" + str(d / (cpu + ".ld")),
        "-DSTACK_TOP=" + ("0x3ffef000" if cpu == "esp32" else "0x3fcd0000"),
        "study/mcu/boot.S",
        "study/lx_words/check.c",
        d / (cpu + "-probe.o"),
        Path("build/suite") / cpu / (cpu + "-ftftlc.o"),
        "-o",
        binary,
    )
    with binary.open("rb") as f:
        sym = {
            s.name: s["st_value"]
            for s in ELFFile(f).get_section_by_name(".symtab").iter_symbols()
        }
    data, _ = execute(binary, sym, cpu, d, attempts=240, tracing=False)
    report = struct.unpack_from("<7I", data)
    assert report[0] == 66 * (6 * 9 + 2 * 24 + 4), report
    print(cpu, report[0], "complete memory checks passed")
