"""Relink with no page gap. Validate the actual flat bytes at the link address."""

import csv
import json
from pathlib import Path

from elftools.elf.elffile import ELFFile
from measure import D, LABELS, bench as b
from ia32.check import test


def measure(cpu, label):
    path = D / (cpu + "-" + label)
    elf = path.with_suffix(".compact")
    b.run(
        b.LD,
        "--gc-sections",
        "-u",
        "gz_decode",
        "-T",
        "study/x86/compact.ld",
        path.with_suffix(".o"),
        "-o",
        elf,
    )
    binary = path.with_suffix(".bin")
    b.run(b.LLVM / "llvm-objcopy", "-O", "binary", elf, binary)
    flat = binary.read_bytes()
    m = b.Machine(elf)
    assert m.start == 0x10000
    with elf.open("rb") as f:
        sections = [s for s in ELFFile(f).iter_sections() if s["sh_flags"] & 2]
        assert all(s.name in (".text", ".rodata") for s in sections)
        assert len(flat) == max(s["sh_addr"] + s["sh_size"] for s in sections) - m.start
    assert flat == m.c.mem_read(m.start, len(flat))
    m.c.mem_write(m.start, flat)
    ref = json.loads(Path("build/ir960/ports/rtems/gzip/results.json").read_text())[
        "inputs"
    ]
    buf = Path("build/cases.bin").read_bytes()
    for i, case in enumerate(ref.values()):
        data = buf[i * 4096 : i * 4096 + 4096]
        assert b.sha(data) == case["sha256"]
        assert b.sha(test(m, data)) == case["gzip_sha256"]
    with path.open("rb") as f:
        image = ELFFile(f)
        unwind = image.get_section_by_name(".eh_frame")
        text = image.get_section_by_name(".text")["sh_size"]
        ro = image.get_section_by_name(".rodata")
        ro = ro["sh_size"] if ro else 0
        assert (text, ro) == (len(m.text), m.ro)
        return [
            cpu,
            label,
            text,
            ro,
            text + ro,
            unwind["sh_size"] if unwind else 0,
            path.stat().st_size,
            len(flat) - text - ro,
            len(flat),
            hex(m.syms["gz_encode"]),
            hex(m.syms["gz_decode"]),
            b.sha(flat),
        ]


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("require assertions")
    with (D / "footprint.csv").open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(
            [
                "cpu",
                "build",
                "text",
                "rodata",
                "payload",
                "eh_frame",
                "original_elf_file",
                "flat_padding",
                "flat_bytes",
                "gz_encode",
                "gz_decode",
                "flat_sha256",
            ]
        )
        for cpu in b.CPUS:
            for k in LABELS:
                writer.writerow(measure(cpu, k))
    print(
        "All compact images passed four round trips, gzip hashes, CRC rejection, guard and cdecl checks"
    )
