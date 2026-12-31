import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mcu"))
import trace

import model
from compile import LLD, LLVM, run

D = Path("build/c3")
model.D = trace.D = D
cpu = "rv32imc"


def build(label, option="", relax=False):
    stem = D / (cpu + "-" + label)
    obj = stem.with_suffix(".o")
    ll = stem.with_suffix(".ll")
    elf = stem.with_suffix(".elf")
    src = Path("build/codec.c")
    common = [
        "-march=rv32imc",
        "-mabi=ilp32",
        "-mstrict-align",
        "-O3",
        "-ffreestanding",
        "-fno-pic",
        "-fno-strict-aliasing",
        "-ffunction-sections",
        "-fdata-sections",
    ]
    if label == "gcc":
        run(
            "build/mcu/riscv32-esp-elf/bin/riscv32-esp-elf-gcc",
            *common,
            "-c",
            src,
            "-o",
            obj,
        )
    elif label == "clang":
        run(
            LLVM / "clang",
            "--target=riscv32-unknown-elf",
            *common,
            "-c",
            src,
            "-o",
            obj,
        )
    else:
        with ll.open("w") as f:
            run(
                D / "ftftlc-ilp32",
                "-S",
                "-O3",
                "--emit-mcu" + option + "=rv32imc",
                src,
                stdout=f,
            )
        run(
            LLVM / "llc",
            "-O3",
            "-mattr=+m,+c" + (",+relax" if relax else ""),
            "-target-abi=ilp32",
            "-relocation-model=static",
            "-function-sections",
            "-data-sections",
            "-filetype=obj",
            ll,
            "-o",
            obj,
        )
    run(LLD, "--image-base=0", "-Ttext=0x10000", "-e", "gz_encode", obj, "-o", elf)
    with stem.with_suffix(".asm").open("w") as out:
        run(LLVM / "llvm-objdump", "-d", elf, stdout=out)
    trace.capture(cpu, label)
    r = model.model(cpu, label)
    print(
        label,
        r["code"],
        r["constants"],
        r["total"]["instructions"],
        r["total"]["cycles"],
        r["functions"],
        flush=True,
    )
    return r


OUT = Path("study/c3/results")
variants = {
    "gcc": "",
    "clang": "",
    "legacy": "-legacy",
    "relaxed": "-legacy",
    "share": "-share",
    "append": "-append",
    "two": "-two",
    "small": "-small",
    "unrelaxed": "",
    "ftlc": "",
}


def report():
    import csv
    import hashlib

    from elftools.elf.elffile import ELFFile

    OUT.mkdir(parents=True, exist_ok=True)
    data = {}
    with (OUT / "summary.csv").open("w") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(
            [
                "variant",
                "text",
                "rodata",
                "total_bytes",
                "encode",
                "decode",
                "instructions",
                "cycles_est",
                "elf_bytes",
                "live_text",
                "live_rodata",
                "live_bytes",
                "sha256",
            ]
        )
        for label in variants:
            r = data[label] = model.model(cpu, label)
            stem = D / (cpu + "-" + label)
            elf = stem.with_suffix(".elf")
            live = stem.with_suffix(".live")
            run(
                LLD,
                "--gc-sections",
                "--image-base=0",
                "-Ttext=0x10000",
                "-e",
                "gz_encode",
                "-u",
                "gz_decode",
                stem.with_suffix(".o"),
                "-o",
                live,
            )
            with live.open("rb") as f:
                img = ELFFile(f)
                symbols = img.get_section_by_name(".symtab")
                assert all(
                    symbols.get_symbol_by_name(s) for s in ["gz_encode", "gz_decode"]
                )
                size = img.get_section_by_name(".text").data_size
                const = sum(
                    sec.data_size
                    for sec in img.iter_sections()
                    if sec.name.startswith(".rodata")
                )
            r["gc_text"] = size
            r["gc_rodata"] = const
            r["elf_sha256"] = hashlib.sha256(elf.read_bytes()).hexdigest()
            writer.writerow(
                [
                    label,
                    r["code"],
                    r["constants"],
                    r["code"] + r["constants"],
                    r["phases"]["encode"]["instructions"],
                    r["phases"]["decode"]["instructions"],
                    r["total"]["instructions"],
                    r["total"]["cycles"],
                    elf.stat().st_size,
                    size,
                    const,
                    size + const,
                    r["elf_sha256"],
                ]
            )
    (OUT / "results.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    from prepare import REF, digest

    assert (
        digest(Path("build/codec.c").read_bytes())
        == json.loads(REF.read_text())["codec_sha256"]
    )
    for label in sys.argv[1:] or variants:
        build(label, variants[label], label not in ("legacy", "unrelaxed"))
    if not sys.argv[1:]:
        report()
