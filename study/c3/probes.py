"""Validate the new IR proofs on independent kernels and near misses."""

import random
from measure import D, LLVM, LLD, run, cpu

from bench import Machine, SRC, PACK


def main(option=""):
    if not __debug__:
        raise RuntimeError("enable assertions")
    ir = D / "probes.ll"
    with ir.open("w") as out:
        run(
            D / "ftftlc-ilp32",
            "-S",
            "-O3",
            "--emit-mcu" + option + "=rv32imc",
            "study/c3/probes.c",
            stdout=out,
        )
    obj = D / "probes.o"
    elf = D / "probes.elf"
    run(
        LLVM / "llc",
        "-O3",
        "-mattr=+m,+c,+relax",
        "-target-abi=ilp32",
        "-filetype=obj",
        ir,
        "-o",
        obj,
    )
    run(LLD, "--image-base=0", "-Ttext=0x10000", "-e", "all_lanes", obj, "-o", elf)
    m = Machine(cpu, elf)
    rng = random.Random(3107)
    for name in (
        "all_lanes",
        "skip_first",
        "missing_clear",
        "holes",
        "interference",
        "near_page",
        "within_page",
    ):
        m.symbols["gz_encode"] = m.symbols[name]
        for n in range(260):
            data = rng.randbytes(264)
            dst = bytearray(rng.randbytes(264))
            m.cpu.mem_write(SRC, data)
            m.cpu.mem_write(PACK, bytes(dst))
            if name == "near_page":
                i = (n + 255) >> 8 if n < 258 else n
            elif name == "within_page":
                i = 1 if n < 256 else n
            else:
                i = int(name in ("skip_first", "holes"))
                while i < n:
                    if i % 4 == 0 and name != "missing_clear":
                        dst[i : i + 4] = bytes(4)
                    dst[i] |= data[i]
                    if name == "interference":
                        for j in range(i & ~3, (i & ~3) + 4):
                            dst[j] |= 128
                    i += 2 if name == "holes" else 1
            assert m.call("encode", n) == i and m.cpu.mem_read(PACK, 264) == dst, (
                name,
                n,
            )
        print(name, 260, "passed")


if __name__ == "__main__":
    main()
