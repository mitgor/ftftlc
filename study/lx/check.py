"""Cross-check the measured objects and the additional section-GC links."""

import csv
import ctypes as ct
import random
import struct
import zlib
from pathlib import Path
from run import compile, trace, D, CPUS, PROFILES
from elftools.elf.elffile import ELFFile
from esp import execute
from test import inputs

if not __debug__:
    raise RuntimeError("enable assertions")


def padded(data):
    return data + bytes(-len(data) % 4)


def examples():
    # Build the same translation unit separately with the Mac compiler.
    lib = D / "oracle.dylib"
    compile.run("cc", "-O2", "-dynamiclib", compile.SRC, "-o", lib)
    encode = ct.CDLL(str(lib)).gz_encode
    word = ct.c_uint32
    encode.argtypes = [ct.POINTER(word), word, ct.POINTER(word), ct.POINTER(word)]
    encode.restype = word
    rng = random.Random(32768)
    tests = list(inputs()) + [rng.randbytes(n) for n in range(5, 35)]
    # Vary the mismatch lane and test termination at the length cap.
    for n in (
        1,
        2,
        3,
        7,
        8,
        15,
        16,
        31,
        32,
        63,
        64,
        127,
        128,
        255,
        256,
        257,
        258,
        259,
        260,
        261,
    ):
        prefix = rng.randbytes(n)
        tests.append(prefix + b"\x11" + prefix + b"\x22")
    blob = bytearray(struct.pack("<I", len(tests)))
    for data in tests:
        src = (word * 1024).from_buffer_copy(data.ljust(4096, b"\0"))
        pack = (word * 2048)()
        n = encode(src, len(data), pack, (word * 1024)())
        member = bytes(pack)[:n]
        assert n == len(member) and zlib.decompress(member, 31) == data
        blob.extend(struct.pack("<II", len(data), n) + padded(data) + padded(member))
    (D / "examples.bin").write_bytes(blob)
    boot = D / "check.S"
    boot.write_text(
        Path("study/mcu/boot.S")
        .read_text()
        .replace("corpus", "examples")
        .replace("build/cases.bin", "build/lx/examples.bin")
    )
    return boot, len(tests)


def link_test(cpu, label, boot, harness, gc):
    elf = D / (cpu + "-" + label + ("-gc" if gc else "-check") + ".elf")
    compile.run(
        "build/xtensa-esp-elf/bin/xtensa-" + cpu + "-elf-gcc",
        "-mabi=windowed",
        "-mtext-section-literals",
        "-O3",
        "-ffreestanding",
        "-nostdlib",
        "-T" + str(D / (cpu + ".ld")),
        "-DSTACK_TOP=" + ("0x3ffef000" if cpu == "esp32" else "0x3fcd0000"),
        *(["-Wl,--gc-sections"] if gc else []),
        boot,
        harness,
        D / (cpu + "-" + label + ".o"),
        "-o",
        elf,
    )
    with elf.open("rb") as f:
        image = ELFFile(f)
        sym = {
            s.name: s["st_value"]
            for s in image.get_section_by_name(".symtab").iter_symbols()
        }
        code = image.get_section_by_name(".codec").data_size
        size = image.get_section_by_name(".data").data_size
        end = image.get_section_by_name(".bss")
        assert end["sh_addr"] + end.data_size + 8192 < (
            0x3FFEF000 if cpu == "esp32" else 0x3FCD0000
        )
    data, _ = execute(elf, sym, cpu, D, 200, False)
    return data, code, size


boot, count = examples()
with open("study/lx/results/gc.csv", "w") as out:
    table = csv.writer(out, lineterminator="\n")
    table.writerow(["cpu", "profile", "code", "constants", "bytes"])
    for cpu in CPUS:
        for label in PROFILES:
            data, _, _ = link_test(cpu, label, boot, "study/mcu/check.c", False)
            assert data[: count * 4] == struct.pack("<I", 1) * count, (cpu, label)
            data, code, size = link_test(
                cpu, label, "study/mcu/boot.S", "study/esp.c", True
            )
            for j, k in enumerate(trace.cases):
                n, ok, member, decoded = struct.unpack_from(
                    "<II8192s4096s", data, j * 0x3008
                )
                trace.verify(k, member[:n], ok, decoded)
            ro = size - 16384
            table.writerow([cpu, label, code, ro, code + ro])
            print(
                cpu,
                label,
                count,
                "differential checks and 4 GC round trips passed",
                flush=True,
            )

for cpu in CPUS:
    ir = D / (cpu + "-probe.ll")
    with ir.open("w") as f:
        compile.run(
            D / "ftftlc-ilp32",
            "-S",
            "-O3",
            "--emit-mcu-fast=" + cpu,
            "study/xtensa/probe.c",
            stdout=f,
        )
    yes, no = ir.read_text().split("define i32 @counted")
    assert "loop $" in yes and "loop $" not in no
    compile.run(
        compile.ESP / "llc",
        "-O3",
        "-mcpu=" + cpu,
        "-relocation-model=static",
        "-function-sections",
        "-data-sections",
        "-filetype=obj",
        ir,
        "-o",
        ir.with_suffix(".o"),
    )
    data, _, _ = link_test(
        cpu, "probe", "study/mcu/boot.S", "study/xtensa/probe_main.c", False
    )
    assert struct.unpack_from("<I", data)[0] == 4 * 80 * 80
    print(cpu, "25600 prefix tests passed, including side effects")

for cpu in CPUS:
    for label in PROFILES:
        data, _, _ = link_test(
            cpu, label, "study/mcu/boot.S", "study/lx/extra.c", False
        )
        passed = struct.unpack_from("<4I", data)
        assert passed == (9216, 8192, 32768, 160), (cpu, label, passed)
        print(
            cpu,
            label,
            *passed,
            "symbol, length, distance, CRC tests passed",
            flush=True,
        )
