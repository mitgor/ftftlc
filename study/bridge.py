"""Experimental, digest-locked FTLC SSA -> freestanding ILP32 C bridge.

Only the reviewed codec is supported. In these dumps i64 computations are
addresses or bounded scratch indices. Split merged stores for 4-byte alignment.
Never treat this as a general parser of FTLC's lossy diagnostic format.
"""

import re

from prepare import digest
from specialize import tables

REVIEWED = {
    "7db94a29c0b4fd74dd45f7f1c072f39d402f2dc1dc6abf41089b2fe1d98f0b49",
    "ce07470c3d873186563085a5e843415b55f7a8686017f42ff4e994874fcc47c3",
    "b6404f09efc5cafe26f9d70e3bd285c16b7b99487e7075523d20957adbba9409",
}
BIN = {
    "Add": "+",
    "Sub": "-",
    "Mul": "*",
    "Shr": ">>",
    "Shl": "<<",
    "And": "&",
    "Or": "|",
    "Xor": "^",
    "Uge": ">=",
    "Ugt": ">",
    "Ult": "<",
    "Ule": "<=",
    "Eq": "==",
    "Ne": "!=",
}


def value(s):
    if s.startswith("%"):
        return "v" + s[1:]
    return str(int(s) & 0xFFFFFFFF) + "u"


def lower(name, params, body):
    args = ", ".join(f"U a{i}" for i, _ in enumerate(params.split(", ")))
    out = [f"U {name}({args}) {{"]
    phis = {}
    splats = set()
    for line in body.splitlines():
        if line.startswith("b"):
            block = line.split(":")[0]
        elif " = " in line:
            dst = value(line.strip().split(":")[0])
            if " = Splat 0" in line:
                splats.add(dst)
                continue
            out.append(f"U {dst};")
            if " = Phi " in line:
                for pred, src in re.findall(r"\[(b\d+): ([^\]]+)\]", line):
                    phis.setdefault((pred, block), []).append((dst, value(src)))

    def edge(target):
        copies = phis.get((block, target), [])
        out.append("{")
        for d, s in copies:
            out.append(f"U t{d} = {s};")
        for d, _ in copies:
            out.append(f"{d} = t{d};")
        out.append(f"goto {target}; }}")

    for line in body.splitlines():
        if line.startswith("b"):
            block = line.split(":")[0]
            out.append(block + ": ;")
            continue
        if " = " in line:
            lhs, line = line.strip().split(" = ")
            dst = value(lhs.split(":")[0])
        op, rest = line.strip().split(" ", 1)
        op = op.split("!")[0]
        a = rest.split(", ")
        if op in ("Phi", "Splat"):
            continue
        if op == "Br":
            edge(rest)
            continue
        if op == "CondBr":
            out.append(f"if ({value(a[0])})")
            edge(a[1])
            edge(a[2])
            continue
        if op == "Ret":
            out.append("return " + value(rest) + ";")
            continue
        if op == "Call":
            fn, inputs = rest.split(" ", 1)
            expr = fn[1:] + "(" + ",".join(map(value, inputs.split(", "))) + ")"
        elif op == "GlobalAddr":
            expr = (
                "(U)"
                + {"#11": "crc32_tab", "#12": "encode_tab", "#13": "decode_tab"}[rest]
            )
        elif op == "Arg":
            expr = "a" + rest[1:]
        else:
            x, *tail = map(value, a)
            if op in BIN:
                expr = f"{x} {BIN[op]} {tail[0]}"
            elif op == "Slt":
                expr = f"(int){x} < (int){tail[0]}"
            elif op == "Select":
                expr = f"{x} ? {tail[0]} : {tail[1]}"
            elif op == "Not":
                expr = "~" + x
            elif op == "ZExt":
                expr = x
            elif op == "BitReverse":
                expr = f"reverse32({x})"
            elif op == "Load.i8":
                expr = f"*(unsigned char*){x}"
            elif op == "Load.i16":
                expr = f"*(unsigned short*){x}"
            elif op == "Store.i8":
                out.append(f"*(unsigned char*){x} = {tail[0]};")
                continue
            elif op == "Load.i32":
                expr = f"*(U*){x}"
            elif op == "Store.i32":
                out.append(f"*(U*){x} = {tail[0]};")
                continue
            elif op == "Store.i64" and a[1] == "559903":
                out.append(f"((U*){x})[0] = 559903; ((U*){x})[1] = 0;")
                continue
            elif op == "Store.v128" and tail[0] in splats:
                out.extend(f"((U*){x})[{j}] = 0;" for j in range(4))
                continue
            else:
                raise ValueError(line)
        out.append(f"{dst} = {expr};")
    return "\n".join(out) + "\n}\n"


def bridge(ir):
    if digest(ir) not in REVIEWED:
        raise ValueError("unreviewed SSA " + digest(ir))
    table = ",".join(str(int(f"{i:08b}"[::-1], 2)) for i in range(256))
    code = (
        """typedef unsigned U;
_Static_assert(sizeof(void*) == 4 && sizeof(U) == 4, "ILP32 required");
#ifdef RBIT
#define reverse32 __builtin_bitreverse32
#else
static const unsigned char lut[256] = {"""
        + table
        + """};
static inline __attribute__((always_inline)) U reverse32(U x) {
    return ((U)lut[x & 255] << 24) | ((U)lut[(x >> 8) & 255] << 16)
         | ((U)lut[(x >> 16) & 255] << 8) | lut[x >> 24];
}
#endif
"""
    )
    funcs = re.findall(
        r"^func (gz_\w+)\((.*?)\) -> i32 \{\n(.*?)^\}",
        ir.decode(),
        re.MULTILINE | re.DOTALL,
    )
    assert len(funcs) == 14
    return (
        code
        + (tables() if b"Load.i16!" in ir else "")
        + "".join(lower(*fn) for fn in funcs)
    )
