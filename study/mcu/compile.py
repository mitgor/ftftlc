"""Cross-build the unmodified translation unit and save linked disassemblies."""

import os
import subprocess as sp
import sys
from pathlib import Path

D = Path("build/mcu")
SRC = Path("build/codec.c")
LLVM = Path(os.getenv("LLVM_BIN", "/opt/homebrew/opt/llvm/bin"))
ESP = D / "esp-clang/bin"
LLD = os.getenv(
    "LLD", "build/local-lld" if Path("build/local-lld").exists() else "ld.lld"
)
CPUS = ["esp32", "esp32s3", "rv32imc", "m0", "m4", "m33", "m33net"]


def variants(cpu):
    labels = ["gcc", "clang", "base", "packed", "tables", "byte"]
    if cpu.startswith("esp"):
        labels.extend(["slice", "half"])
    if cpu == "rv32imc":
        labels.append("slice")
    if cpu != "rv32imc":
        labels.append("hoist")
    return os.getenv("VARIANTS", " ".join(labels + ["ftlc"])).split()


def run(*cmd, stdout=None):
    sp.run(
        cmd,
        check=True,
        stdout=stdout,
        env={**os.environ, "FTLC_NOCACHE": "1", "FTLC_VERIFY_IR": "1"},
    )


def mcu_option(cpu, label):
    # Keep this archived comparison at the original level.
    if label == "ftlc" and cpu == "rv32imc":
        return "--emit-mcu-hoist=rv32imc"
    if label == "ftlc" and cpu.startswith(("esp", "m")):
        return "--emit-mcu-legacy=" + cpu
    return "--emit-mcu" + ("" if label == "ftlc" else "-" + label) + "=" + cpu


def build(
    cpu,
    variant,
    option=None,
    *,
    entry="gz_encode",
    boot="study/mcu/boot.S",
    harness="study/esp.c",
    relax=False,
):
    xt = cpu.startswith("esp")
    arm = cpu.startswith("m")
    stem = D / (cpu + "-" + variant)
    obj = stem.with_suffix(".o")
    ll = stem.with_suffix(".ll")
    elf = stem.with_suffix(".elf")
    opts = [
        "-O3",
        "-ffreestanding",
        "-fno-pic",
        "-fno-strict-aliasing",
        "-ffunction-sections",
        "-fdata-sections",
    ]
    llvm = ESP if xt else LLVM
    dis = llvm / "llvm-objdump"
    if xt:
        prefix = f"build/xtensa-esp-elf/bin/xtensa-{cpu}-elf-"
        dis = prefix + "objdump"
        gcc = prefix + "gcc"
        gf = ["-mabi=windowed", "-mtext-section-literals"]
        cf = ["--target=xtensa-esp-elf", "-mcpu=" + cpu]
        backend = cf[1:]
    elif arm:
        gcc = "study/mcu/arm.sh"
        gf = [
            "-mcpu=cortex-" + cpu.replace("m33net", "m33+nodsp"),
            "-mthumb",
            "-mfloat-abi=soft",
        ]
        cf = ["--target=arm-none-eabi", *gf]
        backend = ["-mcpu=cortex-" + cpu.removesuffix("net"), "-float-abi=soft"]
        if cpu == "m33net":
            backend.append("-mattr=-dsp")
    else:
        gcc = Path("build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc")
        gf = ["-march=rv32imc", "-mabi=ilp32", "-mstrict-align"]
        cf = ["--target=riscv32-unknown-elf", *gf]
        backend = ["-mattr=+m,+c" + (",+relax" if relax else ""), "-target-abi=ilp32"]
    if variant == "gcc":
        run(gcc, *gf, *opts, "-c", SRC, "-o", obj)
    elif variant == "clang":
        run(llvm / "clang", *cf, *opts, "-c", SRC, "-o", obj)
    else:
        with ll.open("w") as out:
            run(
                D / "ftftlc-ilp32",
                "-S",
                "-O3",
                option or mcu_option(cpu, variant),
                SRC,
                stdout=out,
            )
        run(
            llvm / "llc",
            "-O3",
            *backend,
            "-relocation-model=static",
            "-function-sections",
            "-data-sections",
            "-filetype=obj",
            ll,
            "-o",
            obj,
        )
    if xt:
        ld = Path("study/esp.ld").read_text()
        if cpu == "esp32s3":
            ld = ld.replace("0x3ffb0000", "0x3fca0000").replace("0x4008", "0x4038")
        script = D / (cpu + ".ld")
        script.write_text(ld)
        run(
            gcc,
            *gf,
            "-O3",
            "-ffreestanding",
            "-nostdlib",
            "-T" + str(script),
            "-DSTACK_TOP=" + ("0x3ffef000" if cpu == "esp32" else "0x3fcd0000"),
            boot,
            harness,
            obj,
            "-o",
            elf,
        )
    else:
        run(LLD, "--image-base=0", "-Ttext=0x10000", "-e", entry, obj, "-o", elf)
    with stem.with_suffix(".asm").open("w") as out:
        run(
            dis,
            *(["--mcpu=cortex-" + cpu.removesuffix("net")] if arm else []),
            "-d",
            elf,
            stdout=out,
        )
    print(stem, flush=True)


if __name__ == "__main__":
    for cpu in sys.argv[1:] or CPUS:
        for label in variants(cpu):
            build(cpu, label)
