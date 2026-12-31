"""Rebuild and trace the previous FTLC profiles, direct controls and new builds."""

import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, "study/mcu")
import compile
import trace
import model
from prepare import digest

D = compile.D = trace.D = model.D = Path("build/lx")
CPUS = ("esp32", "esp32s3")
OPTIONS = {
    "gcc": "",
    "clang": "",
    "previous": "",
    "oldsmall": "-small",
    "oldtiny": "-tiny",
    "fast": "-fast",
    "compact": "-compact",
    "size": "-size",
}
PROFILES = tuple(OPTIONS)
if (
    not __debug__
    or digest(compile.SRC.read_bytes())
    != "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"
):
    raise RuntimeError("require original codec and Python assertions")


def align_listing(cpu, label):
    # A one-byte alignment gap after J can fool linear disassembly into
    # decoding a spurious 3-byte instruction across the branch target.
    # Ask objdump to start again at each missing executed address.
    stem = D / (cpu + "-" + label)
    path = stem.with_suffix(".asm")
    ins = model.parse(path)
    pcs = {
        pc
        for edges in json.loads(stem.with_suffix(".edges").read_text()).values()
        for pc, _, _ in edges
    }
    lines = path.read_text().splitlines()
    for pc in sorted(pcs - ins.keys()):
        out = subprocess.check_output(
            [
                f"build/xtensa-esp-elf/bin/xtensa-{cpu}-elf-objdump",
                "-d",
                f"--start-address={pc}",
                f"--stop-address={pc + 3}",
                stem.with_suffix(".elf"),
            ],
            text=True,
        )
        line = next(x for x in out.splitlines() if x.startswith(f"{pc:x}:"))
        prior = max(x for x in ins if x < pc)
        assert any(
            p in pcs
            and ins[p][0] + p <= pc
            and ins[p][1] == "j"
            and ins[p][2].split()[0] == f"{pc:x}"
            for p in range(pc - 6, pc)
        )
        i = next(i for i, x in enumerate(lines) if x.startswith(f"{prior:x}:"))
        if prior + ins[prior][0] > pc:
            assert prior not in pcs
            lines[i] = line
        else:
            lines.insert(i + 1, line)
    path.write_text("\n".join(lines) + "\n")
    assert pcs <= model.parse(path).keys()


def measure(cpu, label, option):
    compile.build(cpu, label, "--emit-mcu" + option + "=" + cpu)
    trace.capture(cpu, label)
    align_listing(cpu, label)
    if label in PROFILES:
        listings = Path("study/lx/results/asm")
        listings.mkdir(parents=True, exist_ok=True)
        asm = D / f"{cpu}-{label}.asm"
        (listings / asm.name).write_bytes(asm.read_bytes())
    r = model.model(cpu, label)
    print(
        cpu,
        label,
        r["code"],
        r["constants"],
        r["total"]["instructions"],
        r["total"]["cycles"],
        r["functions"],
        flush=True,
    )


if __name__ == "__main__":
    for k in sys.argv[1:] or PROFILES:
        for cpu in CPUS:
            measure(cpu, k, OPTIONS[k])
