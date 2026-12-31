"""Espressif QEMU, one Xtensa instruction per traced translation block."""

import collections
import json
import os
import re
import struct
import subprocess as sp
import time
import zlib

from elftools.elf.elffile import ELFFile
from prepare import REF, B, digest, prepare

PREFIX = os.environ.get("XTENSA_PREFIX", "build/xtensa-esp-elf/bin/xtensa-esp32-elf-")
QEMU = os.environ.get("ESP_QEMU", "build/qemu/bin/qemu-system-xtensa")


def execute(elf, sym, machine="esp32", directory=B, attempts=1200, tracing=True):
    trace = directory / "trace.log"
    cmd = [
        QEMU,
        "-M",
        machine,
        "-kernel",
        elf,
        "-display",
        "none",
        "-serial",
        "none",
        "-monitor",
        "none",
        "-qmp",
        "stdio",
        "-accel",
        "tcg,one-insn-per-tb=on",
        "-d",
        "exec,nochain",
        "-D",
        trace,
        "-dfilter",
        "0x40380000..0x4038ffff" if machine == "esp32s3" else "0x40080000..0x4008ffff",
    ]
    if not tracing:
        cmd = cmd[:cmd.index("-accel")]
    with sp.Popen(cmd, stdin=sp.PIPE, stdout=sp.PIPE, text=True) as proc:

        def request(action, **args):
            print(
                json.dumps({"execute": action, "arguments": args}),
                file=proc.stdin,
                flush=True,
            )
            while line := proc.stdout.readline():
                reply = json.loads(line)
                if "return" in reply:
                    return
                if "error" in reply:
                    raise RuntimeError(reply)
            raise RuntimeError("QEMU exited early")

        def save(key, size):
            path = directory / (key + ".bin")
            request("pmemsave", val=sym[key], size=size, filename=str(path))
            return path.read_bytes()

        try:
            request("qmp_capabilities")
            for _ in range(attempts):
                time.sleep(0.1)
                if save("finished", 4) == struct.pack("<I", 0x1234):
                    break
            else:
                raise TimeoutError(elf)
            data = save("output", 4 * 0x3008)
            request("quit")
            proc.wait(timeout=5)
        finally:
            if proc.poll() is None:
                proc.kill()
    return data, trace


def measure(label, cases, ref):
    elf = B / f"esp-{label}.elf"
    obj = elf.with_suffix(".o")
    flags = [
        PREFIX + "gcc",
        "-O3",
        "-mabi=call0",
        "-ffreestanding",
        "-fno-strict-aliasing",
        "-mtext-section-literals",
    ]
    sp.run(
        [*flags, "-ffunction-sections", "-c", B / f"{label}.c", "-o", obj], check=True
    )
    sp.run(
        [
            *flags,
            "-nostdlib",
            "-Tstudy/esp.ld",
            "study/esp.S",
            "study/esp.c",
            obj,
            "-o",
            elf,
        ],
        check=True,
    )
    asm = sp.check_output([PREFIX + "objdump", "-d", elf], text=True)
    elf.with_suffix(".asm").write_text(asm)
    ins = {
        int(pc, 16): (op, len(bits) // 2)
        for pc, bits, op in re.findall(
            r"^([0-9a-f]+):\s*([0-9a-f]{4,6})[ \t]+([a-z0-9.]+)", asm, re.MULTILINE
        )
    }
    with elf.open("rb") as f:
        image = ELFFile(f)
        sym = {
            s.name: s["st_value"]
            for s in image.get_section_by_name(".symtab").iter_symbols()
        }
        text = image.get_section_by_name(".codec").data()
        ro = image.get_section_by_name(".data").data_size - 16384
    data, trace = execute(elf, sym)
    rows = {}
    for j, (k, raw) in enumerate(cases.items()):
        n, ok, member, decoded = struct.unpack_from("<II8192s4096s", data, j * 0x3008)
        assert ok == 1 and decoded == raw and zlib.decompress(member[:n], 31) == raw
        assert digest(member[:n]) == ref[k]["gzip_sha256"]
        rows[k] = {}
    hist = {op: collections.Counter() for op in ("encode", "decode")}
    calls = [(k, op) for k in cases for op in hist]
    active = None
    with trace.open("rb") as log:
        for line in log:
            if not line.startswith(b"Trace "):
                continue
            pc = int(line.split(b"/", 2)[1], 16)
            if pc < 0x40081000:
                active = None
                continue
            if not active:
                k, active = calls.pop(0)
                assert pc == sym["gz_" + active]
                rows[k][active] = 0
            rows[k][active] += 1
            hist[active][pc] += 1
    assert not calls and not active
    results = {
        "text": len(text),
        "text_sha256": digest(text),
        "rodata": ro,
        "cases": rows,
    }
    for op, pcs in hist.items():
        mix = collections.Counter()
        for pc, n in pcs.items():
            mix[ins[pc][0]] += n
        results[op] = sum(mix.values())
        results[op + "_mix"] = dict(mix.most_common())
    results["executed_bytes"] = sum(ins[pc][1] for pc in set().union(*hist.values()))
    trace.unlink()
    return results


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("run with assertions enabled")
    cases = prepare()
    ref = json.loads(REF.read_text())["inputs"]
    out = {}
    for variant in ["base", "opt", "tuned"]:
        result = out[variant] = measure(variant, cases, ref)
        print(variant, result["encode"], result["decode"], flush=True)
    (B / "esp.json").write_text(json.dumps(out, indent=2) + "\n")
