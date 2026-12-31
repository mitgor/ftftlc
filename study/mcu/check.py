import random
import struct
import sys
from pathlib import Path

from compile import D, run

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from bench import Machine
from elftools.elf.elffile import ELFFile
from esp import execute
from test import check, inputs

assert __debug__
if not __debug__:
    raise RuntimeError("enable assertions")
rng = random.Random(32768)
samples = list(inputs()) + [rng.randbytes(n) for n in range(5, 35)]


def padded(v):
    return v + bytes((-len(v)) % 4)


oracle = None
for cpu in ["m0", "m4", "m33", "m33net", "rv32imc"]:
    for variant in ["gcc", "clang", "base", "byte", "ftlc"]:
        m = Machine(cpu.removesuffix("net"), D / (cpu + "-" + variant + ".elf"))
        streams = [check(m, sample) for sample in samples]
        if oracle is None:
            oracle = streams
        assert streams == oracle, (cpu, variant)
        print(cpu, variant, len(streams), "passed", flush=True)
blob = struct.pack("<I", len(samples))
for data, member in zip(samples, oracle):
    blob += struct.pack("<II", len(data), len(member)) + padded(data) + padded(member)
(D / "examples.bin").write_bytes(blob)
boot = D / "check.S"
boot.write_text(
    Path("study/mcu/boot.S")
    .read_text()
    .replace("corpus", "examples")
    .replace("build/cases.bin", "build/mcu/examples.bin")
)
for cpu in ["esp32", "esp32s3"]:
    for variant in ["gcc", "clang", "base", "byte", "ftlc"]:
        elf = D / (cpu + "-check.elf")
        run(
            "build/xtensa-esp-elf/bin/xtensa-" + cpu + "-elf-gcc",
            "-mabi=windowed",
            "-mtext-section-literals",
            "-O3",
            "-ffreestanding",
            "-nostdlib",
            "-T" + str(D / (cpu + ".ld")),
            "-DSTACK_TOP=" + ("0x3ffef000" if cpu == "esp32" else "0x3fce8000"),
            boot,
            "study/mcu/check.c",
            D / (cpu + "-" + variant + ".o"),
            "-o",
            elf,
        )
        with elf.open("rb") as f:
            sym = {
                s.name: s["st_value"]
                for s in ELFFile(f).get_section_by_name(".symtab").iter_symbols()
            }
        result, _ = execute(elf, sym, cpu, D, 200, False)
        assert result[: 4 * len(samples)] == struct.pack("<I", 1) * len(samples), (
            cpu,
            variant,
        )
        print(cpu, variant, len(samples), "passed", flush=True)


# Compare a different linear table and two near misses to an independent oracle.
def verify_slicing():
    from bench import PACK, SRC
    from compile import LLD, LLVM

    ir = D / "kernels.ll"
    with ir.open("w") as out:
        run(D / "ftftlc-ilp32", "-S", "-O3", "--emit-mcu=m0", "study/mcu/kernels.c", stdout=out)
    text = ir.read_text()
    assert text.count("\n@.slice.") == 3 and "@.slice.linear_map.3" in text
    assert "@.slice." not in text.split("define i32 @non_linear")[1]
    obj = D / "kernels.o"
    elf = D / "kernels.elf"
    run(LLVM / "llc", "-O3", "-mcpu=cortex-m0", "-filetype=obj", ir, "-o", obj)
    run(LLD, "--image-base=0", "-Ttext=0x10000", "-e", "linear_map", obj, "-o", elf)
    machine = Machine("m0", elf)
    for symbol in ["linear_map", "non_linear", "modified_map"]:
        machine.symbols["gz_encode"] = machine.symbols[symbol]
        for n in [*range(33), 127, 1025, 4096]:
            data = rng.randbytes(n)
            table = []
            for j in range(256):
                t = j
                for _ in range(8):
                    t = (t >> 1) ^ ((-(t & 1)) & 0x82F63B78)
                table.append(t ^ (int(j % 4 == 3) if symbol == "non_linear" else 0))
            if symbol == "modified_map":
                table[120] ^= n
            state = 0x12345678
            for b in data:
                state = table[(state ^ b) & 255] ^ (state >> 8)
            machine.cpu.mem_write(SRC, data + bytes(4))
            machine.cpu.mem_write(PACK, bytes(1024))
            assert machine.call("encode", n) == state
            assert machine.cpu.mem_read(PACK, 1024) == struct.pack("<256I", *table)
        print(symbol, "36 return values and complete tables passed")


verify_slicing()
