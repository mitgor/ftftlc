"""Cross-check the measured objects and the additional section-GC links."""

import csv
import ctypes as ct
import random
import zlib
from run import compile, trace, D, CPUS, PROFILES
from elftools.elf.elffile import ELFFile
from bench import Machine, STACK
from test import inputs, check
import unicorn as uc

if not __debug__:
    raise RuntimeError("enable assertions")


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
    for data in tests:
        src = (word * 1024).from_buffer_copy(data.ljust(4096, b"\0"))
        pack = (word * 2048)()
        n = encode(src, len(data), pack, (word * 1024)())
        member = bytes(pack)[:n]
        assert n == len(member) and zlib.decompress(member, 31) == data
        yield data, member


def sections(path):
    with path.open("rb") as f:
        image = ELFFile(f)
        alloc = [s for s in image.iter_sections() if s["sh_flags"] & 2 and s.data_size]
        assert all(s.name in (".text", ".rodata", ".ARM.exidx") for s in alloc)
        amounts = {s.name: s.data_size for s in alloc}
        size = sum(amounts.values())
        extent = max(s["sh_addr"] + s.data_size for s in alloc) - min(
            s["sh_addr"] for s in alloc
        )
        return [
            amounts[".text"],
            amounts.get(".rodata", 0),
            amounts.get(".ARM.exidx", 0),
            size,
            extent,
        ]


def main():
    samples = list(examples())
    with open("study/nordic/results/footprint.csv", "w") as out:
        table = csv.writer(out, lineterminator="\n")
        table.writerow(
            [
                "cpu",
                "build",
                "code",
                "constants",
                "exidx",
                "allocated",
                "gc_code",
                "gc_constants",
                "gc_exidx",
                "gc_allocated",
                "gc_span",
                "gc_stack_write_depth",
            ]
        )
        for cpu in CPUS:
            core = cpu.removesuffix("net")
            for label in PROFILES:
                stem = D / (cpu + "-" + label)
                elf = stem.with_suffix(".elf")
                full = Machine(core, elf)
                for data, expected in samples:
                    assert check(full, data) == expected, (cpu, label, len(data))
                gc = D / (cpu + "-" + label + "-gc.elf")
                compile.run(
                    compile.LLD,
                    "--gc-sections",
                    "-u",
                    "gz_decode",
                    "-e",
                    "gz_encode",
                    "--nmagic",
                    "-Ttext=0x10000",
                    stem.with_suffix(".o"),
                    "-o",
                    gc,
                )
                compact = Machine(core, gc)
                deepest = 0

                def guard(c, access, address, size, value, user):
                    nonlocal deepest
                    deepest = max(deepest, STACK - address)

                compact.cpu.hook_add(
                    uc.UC_HOOK_MEM_WRITE, guard, begin=STACK - 32768, end=STACK - 1
                )
                for key, data in trace.cases.items():
                    member = check(compact, data)
                    assert trace.digest(member) == trace.ref[key]["gzip_sha256"]
                assert 0 < deepest < 4096, (cpu, label, deepest)
                table.writerow([cpu, label, *sections(elf)[:4], *sections(gc), deepest])
                print(
                    cpu,
                    label,
                    len(samples),
                    "differential checks and 4 compact-link checks passed",
                    flush=True,
                )


if __name__ == "__main__":
    main()
