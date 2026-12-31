"""Reprice per-call PC edges. See README for the assumptions and omissions."""

import csv
import json
import re
from collections import Counter
from pathlib import Path

from compile import CPUS, D, variants
from elftools.elf.elffile import ELFFile

OUT = Path("study/mcu/results")
OUT.mkdir(exist_ok=True)


def parse(path):
    ins = {}
    for line in path.read_text().splitlines():
        m = re.match(
            r"^\s*([0-9a-f]+):[ \t]+([a-f0-9]{4,8}(?: [0-9a-f]{4})?)[ \t]+([a-z][a-z0-9.]*)(?:[ \t]+(.*))?$",
            line,
        )
        if not m:
            continue
        pc, bits, op, args = m.groups()
        ins[int(pc, 16)] = (
            len(bits.replace(" ", "")) // 2,
            op.removesuffix(".w").removesuffix(".n"),
            (args or "").split("<")[0].split("@")[0],
        )
    return ins


def regs(cpu, args):
    pattern = (
        r"a\d+"
        if cpu.startswith("esp")
        else r"(?:[ats]\d+|sp|ra|zero)"
        if cpu == "rv32imc"
        else r"(?:r\d+|sp|lr|pc)"
    )
    return re.findall(r"\b" + pattern + r"\b", args)


def source(cpu, op, args):
    r = regs(cpu, args)
    if cpu.startswith("esp"):
        return (
            r
            if op.startswith(
                ("b", "s8", "s16", "s32", "ss", "call", "loop", "movnez", "moveqz")
            )
            else r[1:]
        )
    if cpu == "rv32imc":
        return r if op.startswith("b") or op in ["sb", "sh", "sw", "jalr"] else r[1:]
    if op.startswith(
        ("cmp", "tst", "str", "push", "stm", "cb", "bx", "blx", "bfi", "bfc")
    ):
        return r
    if op.startswith("ldrd"):
        return r[2:]
    if op.startswith("ldr"):
        return r[1:]
    if op.startswith(("mov", "mvn", "uxt", "sxt", "clz", "rev", "rbit", "rsb")):
        return r[1:]
    return r if args.count(",") < 2 else r[1:]


def assess(cpu, ins, edges):
    arm = cpu.startswith("m")
    xt = cpu.startswith("esp")
    counts = Counter()
    mix = Counter()
    hot = Counter()
    # The Unicorn hook omits predicated-off Thumb slots. Count their
    # issue cost separately and verify every skipped PC belongs to an IT.
    slots = set()
    for a, (w, op, args) in ins.items():
        if op.startswith("it"):
            addr = a + w
            for _ in op[1:]:
                slots.add(addr)
                addr += ins[addr][0]
    for pc, nxt, n in edges:
        w, op, args = ins[pc]
        mix[op] += n
        hot[pc] += n
        counts["instructions"] += n
        counts["instruction_bytes"] += n * w
        rr = regs(cpu, args)
        size2, op2, args2 = ins.get(nxt, (0, "", ""))
        flow = nxt != pc + w
        extra = 0
        if arm:
            ld = op.startswith(("ldr", "ldm", "pop"))
            st = op.startswith(("str", "stm", "push"))
            branch = (
                (op.startswith("b") and not op.startswith(("bic", "bf")))
                or op in ("cbnz", "cbz")
                or ld
                and "pc" in rr
            )
            if op.startswith(("pop", "push")):
                extra = len(rr)
            elif op.startswith(("stm", "ldm")):
                extra = len(rr) - 1
            elif op in ("strd", "ldrd"):
                extra = 2
            if flow and not branch:
                p = pc + w
                while p < nxt:
                    assert p in slots, (hex(pc), op, hex(nxt), hex(p))
                    counts["skipped_slots"] += n
                    p += ins[p][0]
                assert p == nxt
            if cpu == "m0" and op == "bl":
                counts["bl_extra"] += n
        elif xt:
            ld = op.startswith(("l8", "l16", "l32"))
            st = op.startswith(("s8", "s16", "s32"))
            branch = op.startswith(("b", "j", "call", "ret", "loop"))
            if flow and not branch:
                assert nxt < pc and any(
                    addr + size == nxt and mn.startswith("loop")
                    for addr, (size, mn, _) in ins.items()
                ), (hex(pc), op, hex(nxt))
                counts["hardware_loop_back"] += n
        else:
            ld = op in ["lw", "lh", "lhu", "lbu", "lb"]
            st = op in ["sw", "sh", "sb"]
            branch = op.startswith(("b", "j", "ret"))
            assert not flow or branch, (hex(pc), op, hex(nxt))
        if ld or st:
            counts["loads" if ld else "stores"] += n
            counts["memory_beats"] += n * max(1, extra)
            if extra:
                counts["multi_extra"] += n * extra
            elif cpu == "m0":
                counts["single_memory"] += n
            elif ld and not flow and rr and rr[0] in source(cpu, op2, args2):
                counts["load_use"] += n
        if branch and flow:
            counts["taken"] += n
            if xt and nxt % 4 + size2 > 4:
                counts["split_target"] += n
        if op.startswith(("mul", "sml")):
            counts["multiply"] += n
    refill = 3 if cpu == "esp32" else 2
    delay = 2 if cpu == "esp32" else 1
    base = (
        counts["instructions"]
        + counts["skipped_slots"]
        + counts["multi_extra"]
        + counts["single_memory"]
        + counts["bl_extra"]
    )
    counts["cycles"] = (
        base
        + refill * counts["taken"]
        + counts["split_target"]
        + delay * counts["load_use"]
    )
    counts["light"] = base + (refill - 1) * counts["taken"]
    counts["stressed"] = counts["cycles"] + counts["taken"] + counts["memory_beats"]
    return counts, mix, hot


def model(cpu, label):
    stem = D / (cpu + "-" + label)
    ins = parse(stem.with_suffix(".asm"))
    with stem.with_suffix(".elf").open("rb") as f:
        image = ELFFile(f)
        if cpu.startswith("esp"):
            code = image.get_section_by_name(".codec").data_size
            ro = image.get_section_by_name(".data").data_size - 16384
        else:
            code = image.get_section_by_name(".text").data_size
            ro = sum(
                s.data_size
                for s in image.iter_sections()
                if s.name.startswith(".rodata")
            )
        funcs = sorted(
            (s["st_value"] & (~1 if cpu.startswith("m") else -1), s.name)
            for s in image.get_section_by_name(".symtab").iter_symbols()
            if s.name.startswith(("gz_", "OUTLINED_FUNCTION_"))
        )
    cases = {}
    phases = {"encode": Counter(), "decode": Counter()}
    mix = Counter()
    freq = Counter()
    for k, edges in json.loads(stem.with_suffix(".edges").read_text()).items():
        c, m, h = assess(cpu, ins, edges)
        cases[k] = c
        phases[k.split("-")[1]].update(c)
        mix.update(m)
        freq.update(h)
    total = phases["encode"] + phases["decode"]
    assert sum(mix.values()) == total["instructions"]
    functions = Counter()
    for pc, n in freq.items():
        name = max(item for item in funcs if item[0] <= pc)[1]
        functions[name] += n
    return {
        "code": code,
        "constants": ro,
        "executed_bytes": sum(ins[pc][0] for pc in freq),
        "total": total,
        "phases": phases,
        "cases": cases,
        "functions": functions,
        "mix": dict(mix.most_common()),
        "hot": [(hex(pc), n, *ins[pc]) for pc, n in freq.most_common(24)],
    }


def main():
    report = {}
    with (OUT / "summary.csv").open("w") as f:
        csvout = csv.writer(f, lineterminator="\n")
        csvout.writerow(
            [
                "core",
                "build",
                "code",
                "constants",
                "encode_ins",
                "decode_ins",
                "instructions",
                "encode_cycles",
                "decode_cycles",
                "cycles",
                "light",
                "stressed",
            ]
        )
        for cpu in CPUS:
            report[cpu] = {}
            for label in variants(cpu):
                r = report[cpu][label] = model(cpu, label)
                row = [cpu, label, r["code"], r["constants"]]
                for field in ["instructions", "cycles"]:
                    row.extend(
                        [r["phases"][op][field] for op in ("encode", "decode")]
                        + [r["total"][field]]
                    )
                row.extend([r["total"]["light"], r["total"]["stressed"]])
                csvout.writerow(row)
                print(*row)
    (OUT / "results.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    main()
