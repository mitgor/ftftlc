"""Test transformations independently on alternate loops and negative cases."""

import random
import struct
from run import compile, CPUS, D
from bench import Machine, SRC, PACK

if not __debug__:
    raise RuntimeError("enable assertions")


def build(cpu):
    core = cpu.removesuffix("net")
    objs = []
    for src in ["study/mcu/kernels.c", "study/xtensa/probe.c", "study/nordic/clear.c"]:
        stem = D / (cpu + "-" + src.split("/")[-1][:-2])
        ir = stem.with_suffix(".ll")
        with ir.open("w") as stream:
            compile.run(
                D / "ftftlc-ilp32", "-S", "-O3", "--emit-mcu=" + cpu, src, stdout=stream
            )
        text = ir.read_text()
        if "kernels" in src:
            assert text.count("\n@.slice.") == 3 and "@.slice.linear_map.3" in text
            assert (
                "ldmia" in text
                and "ldmia" not in text.split("define i32 @non_linear")[1]
            )
        if "probe" in src:
            yes, no = text.split("define i32 @counted")
            assert "scan_pair:" in yes and "scan_pair:" not in no
        if "clear" in src:
            yes, no = text.split("define i32 @ones")
            assert "stmia" in yes and "stmia" not in no
        obj = stem.with_suffix(".o")
        compile.run(
            compile.LLVM / "llc",
            "-O3",
            "-mcpu=cortex-" + core,
            "-float-abi=soft",
            *(["-mattr=-dsp"] if cpu == "m33net" else []),
            "-filetype=obj",
            ir,
            "-o",
            obj,
        )
        objs.append(obj)
    harness = D / (cpu + "-main.o")
    compile.run(
        "study/mcu/arm.sh",
        "-mcpu=cortex-" + cpu.replace("m33net", "m33+nodsp"),
        "-mthumb",
        "-mfloat-abi=soft",
        "-ffreestanding",
        "-O3",
        "-c",
        "study/xtensa/probe_main.c",
        "-o",
        harness,
    )
    elf = D / (cpu + "-probes.elf")
    compile.run(
        compile.LLD,
        "--image-base=0",
        "-Ttext=0x10000",
        "-e",
        "run",
        *objs,
        harness,
        "-o",
        elf,
    )
    return Machine(core, elf)


for cpu in CPUS:
    m = build(cpu)
    m.cpu.mem_map(SRC - 4096, 4096)
    m.symbols["gz_encode"] = m.symbols["run"]
    m.call("encode", 0)
    assert struct.unpack("<I", m.cpu.mem_read(m.symbols["output"], 4))[0] == 25600
    print(cpu, "25600 prefix tests passed, including side effects")
    for value, name in enumerate(("blanks", "ones")):
        m.symbols["gz_encode"] = m.symbols[name]
        m.cpu.mem_write(SRC - 4, b"\xa5" * 1032)
        assert m.call("encode", 0) == value
        assert (
            m.cpu.mem_read(SRC - 4, 1032)
            == b"\xa5" * 4 + struct.pack("<I", value) * 256 + b"\xa5" * 4
        )
    print(cpu, "zero and nonzero fills with guards passed")
    rng = random.Random(960)
    for symbol in ["linear_map", "non_linear", "modified_map"]:
        m.symbols["gz_encode"] = m.symbols[symbol]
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
            m.cpu.mem_write(SRC, data + bytes(4))
            m.cpu.mem_write(PACK - 4, b"\xa5" * 1032)
            assert m.call("encode", n) == state
            assert (
                m.cpu.mem_read(PACK - 4, 1032)
                == b"\xa5" * 4 + struct.pack("<256I", *table) + b"\xa5" * 4
            )
        print(cpu, symbol, "36 return values and complete tables passed")
