"""Decode every instruction in each linked .text and replay the recorded paths."""

import csv
import json
import subprocess as sp
from collections import Counter

import capstone as cs

if __package__:
    from .measure import CPUS, LABELS, D, Machine, sha
else:
    from measure import CPUS, LABELS, D, Machine, sha


# Costs per operand form. The third term is original Pentium, before pairing.
# Dynamic control transfer, REP, address, prefix and alignment costs are
# handled separately in replay.cpp.
def cost(i):
    m = i.mnemonic
    mem = any(o.type == cs.CS_OP_MEM for o in i.operands)
    dst = bool(i.operands and i.operands[0].type == cs.CS_OP_MEM)
    if m == "mov":
        return (4 if mem and not dst else 2, 1, 1)
    if m == "movzx":
        return (6 if mem else 3, 3, 3)
    if m == "lea":
        return (2, 1, 1)
    if m == "nop":
        assert bytes(i.bytes) == b"\x90"
        return (3, 1, 1)
    if m in (
        "and",
        "or",
        "xor",
        "add",
        "adc",
        "sub",
        "sbb",
        "inc",
        "dec",
        "neg",
        "not",
    ):
        if dst:
            return (6 if m in ("inc", "dec", "neg", "not") else 7, 3, 3)
        return (6, 2, 2) if mem else (2, 1, 1)
    if m in ("test", "cmp"):
        return (5 if dst else 6, 2, 2) if mem else (2, 1, 1)
    if m == "bt":
        assert not mem
        return (3, 3, 4)
    if m in ("shl", "shr", "sar", "rol"):
        var = i.op_str.endswith(", cl")
        if dst:
            return (7, 4, 5 if var else 3)
        return (3, 3 if var else 2, 4 if var else 1)
    if m == "imul":
        # Immediate multiplier, 6 + significant bits on i386.
        assert len(i.operands) == 3 and i.operands[2].imm in (31, 251) and not mem
        return (6 + i.operands[2].imm.bit_length(), 18, 9)
    if m in ("sete", "seta", "setb", "setne"):
        return (5 if mem else 4, 4, 2 if mem else 1)
    if m == "push":
        return (5, 4, 2) if mem else (2, 1, 1)
    if m == "pop":
        return (4, 1, 1)
    if m == "leave":
        return (4, 3, 3)
    if m == "call":
        return (7, 3, 1)
    if m == "ret":
        return (10, 5, 2)
    if m == "jmp":
        return (7, 3, 1)
    if m in (
        "ja",
        "jae",
        "jb",
        "jbe",
        "je",
        "jl",
        "jne",
        "jge",
        "jg",
        "jle",
        "js",
        "jns",
    ):
        return (3, 1, 1)
    if m in ("rep stosd", "rep stosb"):
        return (5, 7, 10)
    if m == "repe cmpsb":
        return (5, 7, 8)
    if m == "rep movsb":
        return (5, 12, 12)
    if m == "rep movsd":
        assert bytes(i.bytes) == bytes.fromhex("f3a5")
        return (5, 12, 12)
    if m == "int3":
        return (0, 0, 0)  # padding, must never execute
    raise ValueError((m, i.op_str, hex(i.address)))


def regmask(i, regs):
    mask = 0
    for reg in regs:
        if not reg:
            continue
        name = i.reg_name(reg)
        if name in ("eflags", "eip", "ds", "es", "ss"):
            continue
        if name in ("al", "ah", "bl", "bh", "cl", "ch", "dl", "dh"):
            name = name[0] + "x"
        mask |= 1 << ("ax", "bx", "cx", "dx", "si", "di", "bp", "sp").index(
            name.removeprefix("e")
        )
    return mask


def describe(i):
    m = i.mnemonic
    clocks = cost(i)
    reads, writes = i.regs_access()
    r, w = regmask(i, reads), regmask(i, writes)
    addr = 0
    indexed = False
    for o in i.operands:
        if o.type == cs.CS_OP_MEM:
            addr |= regmask(i, [o.mem.base, o.mem.index])
            indexed = bool(o.mem.base and o.mem.index)
    stack = {"push": 1, "pop": 2, "call": 3, "ret": 4}.get(m, 0)
    if stack:
        addr |= 128
    control = 0
    if m.startswith("j"):
        control = 1 if m != "jmp" else 2
    if m == "call":
        control = 3
    if m == "ret":
        control = 4
    if control and control != 4:
        assert i.operands[0].type == cs.CS_OP_IMM
    u = v = False
    if (
        m
        in ("inc", "dec", "mov", "lea", "nop", "add", "sub", "cmp", "or", "xor", "and")
        or (m in ("push", "pop") and i.operands[0].type != cs.CS_OP_MEM)
        or (m == "test" and (not i.imm_size or i.opcode[0] in (0xA8, 0xA9)))
    ):
        u = v = True
    if m in ("adc", "sbb") or (
        m in ("shl", "shr", "sar") and not i.op_str.endswith(", cl")
    ):
        u = True
    if 0 < control < 4:
        v = True
    prefix = int(any(i.prefix) or (i.opcode[0] == 15 and not control))
    if prefix:
        v = False
    if i.disp_size and i.imm_size:
        u = v = False
    components = i.size - max(i.disp_size - 1, 0) - max(i.imm_size - 1, 0)
    return [
        i.address,
        i.size,
        components,
        *clocks,
        r,
        w,
        addr,
        indexed,
        stack,
        control,
        u,
        v,
        prefix,
        {
            "rep movsd": 1,
            "rep movsb": 1,
            "rep stosd": 2,
            "rep stosb": 2,
            "repe cmpsb": 3,
        }.get(m, 0),
    ]


def analyze(cpu, label):
    path = D / (cpu + "-" + label)
    machine = Machine(path)
    meta = json.loads(path.with_suffix(".json").read_text())
    assert sha(path.read_bytes()) == meta["sha"]
    instructions = list(machine.dis.disasm(machine.text, machine.start))
    assert sum(i.size for i in instructions) == len(machine.text)
    with path.with_suffix(".desc").open("w") as out:
        for i in instructions:
            print(*map(int, describe(i)), file=out)
    args = [str(v) for bounds in meta["regions"].values() for v in bounds]
    stats = sp.check_output(
        [D / "replay", path, str(CPUS.index(cpu)), *args], text=True
    )
    bycase = {}
    names = [(k, d) for k in meta["regions"] for d in ("encode", "decode")]
    for (name, d), row in zip(names, stats.splitlines(), strict=True):
        bycase.setdefault(name, {})[d] = json.loads(row)
    if cpu == "pentium":
        single = sp.check_output(
            [D / "replay", path, "2", *args, "--single"], text=True
        )
        for (name, d), row in zip(names, single.splitlines(), strict=True):
            control = json.loads(row)
            assert (
                control["instructions"] == bycase[name][d]["instructions"]
                and not control["pairs"]
            )
            bycase[name][d]["single_issue"] = control["cycles"]
    hist = Counter()
    for i, n in zip(
        instructions,
        map(int, path.with_suffix(".freq").read_text().split()),
        strict=True,
    ):
        if n:
            hist[i.mnemonic] += n
    sums = {}
    for phase in ("encode", "decode", "total"):
        count = Counter()
        for case in bycase.values():
            for d, entry in case.items():
                if phase in ("total", d):
                    count.update(entry)
        sums[phase] = dict(count)
    assert sum(hist.values()) == sums["total"]["instructions"]
    assert not hist["int3"]
    assert (
        sums["total"]["instructions"]
        + sums["total"].get("rep_hooks", sums["total"]["rep_iterations"])
        == list(meta["regions"].values())[-1][-1]
    )
    assert (
        sums["total"]["reads"] + sums["total"]["writes"]
        == path.with_suffix(".mem").stat().st_size // 8
    )
    print(
        cpu,
        label,
        *(
            sums["total"][k]
            for k in ("instructions", "cycles", "stress", "pairs", "agi", "misses")
        ),
        flush=True,
    )
    return {**meta, "cases": bycase, "mix": dict(hist.most_common()), **sums}


def main():
    if not __debug__:
        raise RuntimeError("assertions required")
    sp.run(
        [
            "c++",
            "-std=c++17",
            "-Wall",
            "-Wextra",
            "-O3",
            "study/ia32/replay.cpp",
            "-o",
            D / "replay",
        ],
        check=True,
    )
    report = {cpu: {k: analyze(cpu, k) for k in LABELS} for cpu in CPUS}
    (D / "results.json").write_text(json.dumps(report, indent=2) + "\n")
    with (D / "summary.csv").open("w", newline="") as fp:
        keys = list(
            dict.fromkeys(
                k
                for row in report.values()
                for entry in row.values()
                for k in entry["total"]
            )
        )
        writer = csv.writer(fp, lineterminator="\n")
        writer.writerow(["cpu", "build", "phase", "text", "rodata", *keys])
        for cpu, variants in report.items():
            for name, entry in variants.items():
                for phase in ("encode", "decode", "total"):
                    writer.writerow(
                        [
                            cpu,
                            name,
                            phase,
                            entry["code"],
                            entry["ro"],
                            *(entry[phase].get(k, "") for k in keys),
                        ]
                    )


if __name__ == "__main__":
    main()
