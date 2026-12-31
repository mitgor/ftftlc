"""Adversarial RV32IMC checks outside the timed and counted fixtures."""

import os
import random
import sys
from pathlib import Path

sys.path[:0] = ["study", "study/mcu", "benchmarks/suite"]
import compile as cc
from bench import PACK, SCRATCH, SRC, Machine
from inputs import words

CPU = "rv32imc"
MASK = 0xFFFFFFFF
R = random.Random(960)
counts = {}
variants = [(4, 0, 0), (8, 1, 3), (12, 0xFFFFFFFF, 31), (16, 0x80000000, 13)]


def probes():
    cc.D = Path("build/c3-probes")
    cc.D.mkdir(exist_ok=True)
    cc.SRC = cc.D / "probe.c"
    driver = Path("build/ftftlc-ilp32").resolve()
    link = cc.D / driver.name
    if not link.exists():
        link.symlink_to(driver)
    assert link.samefile(driver)
    source = "typedef unsigned U;\n"
    for k, bias, shift in variants:
        terms = "".join(f"+ x[i+{j}] * w[{j}]" for j in range(k))
        source += f"""U dot{k}(U *x, U n, U *y, U *w) {{
            for(U i=0; i<n; i++) y[i]=({bias}u {terms}) >> {shift};
            return n;
        }}\n"""
    source += """U bins(U *x, U n, U *y, U *w) {
        for(U i=0; i<n; i++){
            U v=x[i];
            y[v&255]++; y[(v>>8)&255]++; y[(v>>16)&255]++; y[v>>24]++;
        }
        return n;
    }\n"""
    for n in range(256, 280, 4):
        source += f"""U clear{n}(U*x,U n,U*y,U*w) {{
            for(U i=0;i<{n};i++) y[i]=0;
            return {n};
        }}\n"""
    # Near misses must keep ordinary lowering, including the intervening
    # store that invalidates a selected-value reload.
    source += """U weighted(U*x,U n,U*y,U*w) {
        for(U i=0;i<n;++i){
            U v=x[i];
            y[v&255]++; y[(v>>8)&255]+=2; y[(v>>16)&255]++; y[v>>24]++;
        }
        return n;
    }
    U reversed(U*x,U n,U*y,U*w) {
        for(U i=0;i<n;++i)
            y[i]=x[i]*w[3]+x[i+1]*w[2]+x[i+2]*w[1]+x[i+3]*w[0];
        return n;
    }
    U intervening(U*x,U n,U*y,U*w) {
        U index=n;
        if(n+1 < w[0] && x[n] < x[n+1]) ++index;
        *y=42;
        return x[index];
    }
    """
    cc.SRC.write_text(source)
    cc.build(CPU, "probe", "--emit-mcu-fast=rv32imc", entry="dot4", relax=True)
    stem = cc.D / "rv32imc-probe"
    ll = stem.with_suffix(".ll").read_text()
    assert ll.count("mul t6,") == len(variants) * 17
    assert ll.count("lbu a3, 0(") == 1
    assert ll.count("li a5, 0;") == 6
    machine = Machine(CPU, stem.with_suffix(".elf"))
    machine.cpu.mem_write(SRC, words([0, 1, 2]))
    machine.cpu.mem_write(SCRATCH, words([3]))
    assert machine.invoke("intervening", [SRC, 1, SRC + 8, SCRATCH]) == 42
    return machine


def check(machine, name, src, n, dst, w, mem, expected, result):
    c = machine.cpu
    c.mem_write(SRC, words(mem))
    args = [SRC + src * 4, n, SRC + dst * 4, SRC + w * 4]
    assert machine.invoke(name, args) == result, (name, args)
    assert c.mem_read(SRC, len(mem) * 4) == words(expected), (name, args)
    counts[name] = counts.get(name, 0) + 1


def windows(machine, name, k, bias, shift):
    for n in [*range(21), 31, 32, 33, 65, 123]:
        for x, y, w in [
            (64, 360, 240),
            (64, 64, 240),
            (64, 65, 240),
            (64, 63, 240),
            (64, 64 + n + k - 1, 240),
            (64, 64 + n + k - 2, 240),
            (64, 240, 240),
            (64, 241, 240),
            (64, 239, 240),
            (64, 360, 65),
            (240, 64, 224),
        ]:
            mem = [R.getrandbits(32) for _ in range(512)]
            expected = mem.copy()
            for i in range(n):
                total = bias + sum(
                    expected[x + i + j] * expected[w + j] for j in range(k)
                )
                expected[y + i] = (total & MASK) >> shift
            check(machine, name, x, n, y, w, mem, expected, n)


def bins(machine, name):
    for n in [0, 1, 2, 3, 4, 5, 7, 8, 15, 32, 63, 64, 127, 255, 256, 257]:
        for x in [0, 299, 300, 301, 555, 556]:
            for value in (0, MASK, 0x01010101, None):
                mem = [MASK] * 820
                mem[x : x + n] = [
                    R.getrandbits(32) if value is None else value for _ in range(n)
                ]
                expected = mem.copy()
                clear = name == "histogram"
                if clear:
                    expected[300:556] = [0] * 256
                for i in range(n):
                    v = expected[x + i]
                    for s in (0, 8, 16, 24):
                        j = 300 + ((v >> s) & 255)
                        expected[j] = (expected[j] + 1) & MASK
                check(machine, name, x, n, 300, 0, mem, expected, 256 if clear else n)


def other(machine, probe):
    for n in range(256, 280, 4):
        check(
            probe,
            f"clear{n}",
            0,
            0,
            1,
            0,
            [MASK] * (n + 2),
            [MASK] + [0] * n + [MASK],
            n,
        )
    for n in [*range(66), 127, 128, 255, 256, 511]:
        for keys in [
            list(range(n)),
            list(reversed(range(n))),
            [42] * n,
            [R.getrandbits(32) for _ in range(n)],
        ]:
            mem = keys + [MASK] * (n + 2)
            result = sorted(x ^ 0x80000000 for x in keys)
            check(
                machine,
                "heapsort",
                0,
                n,
                n + 1,
                0,
                mem,
                keys + [MASK] + result + [MASK],
                n,
            )
        text = bytes(R.choice(b"0123456789,,,") for _ in range(n))
        src = text.ljust((n + 3) // 4 * 4, b"\0")
        fields = [int(v or b"0") & MASK for v in text.split(b",")[:-1]]
        machine.cpu.mem_write(SRC, src)
        machine.cpu.mem_write(PACK, words([MASK] * (len(fields) + 1)))
        assert machine.invoke("decimal", [SRC, n, PACK, SCRATCH]) == len(fields)
        assert machine.cpu.mem_read(PACK, 4 * (len(fields) + 1)) == words(
            fields + [MASK]
        )
        counts["decimal"] = counts.get("decimal", 0) + 1


def guards(machine):
    c = machine.cpu
    ends = [base + 0x8000 for base in (SRC, PACK, SCRATCH)]
    for p in ends:
        c.mem_unmap(p, 4096)
    for n in [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 32, 33, 63, 64, 65]:
        for name, extra, out in [
            ("fir", 15, n),
            ("histogram", 0, 256),
            ("heapsort", 0, n),
        ]:
            x, y, w = ends[0] - 4 * (n + extra), ends[1] - 4 * out, ends[2] - 64
            c.mem_write(x, words([7] * (n + extra)))
            c.mem_write(w, words([2] * 16))
            assert machine.invoke(name, [x, n, y, w]) == out
            expected = {
                "fir": [1] * n,
                "histogram": [3 * n] + [0] * 6 + [n] + [0] * 248,
                "heapsort": [0x80000007] * n,
            }[name]
            assert c.mem_read(y, 4 * out) == words(expected)
            counts["guard"] = counts.get("guard", 0) + 1


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    suite = Machine(CPU, Path("build/suite/rv32imc/rv32imc-ftftlc.elf"))
    probe = probes()
    windows(suite, "fir", 16, 128, 8)
    for k, bias, shift in variants:
        windows(probe, f"dot{k}", k, bias, shift)
    bins(suite, "histogram")
    bins(probe, "bins")
    other(suite, probe)
    guards(suite)
    print(sum(counts.values()), "passed", counts)
