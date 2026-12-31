"""Capture per-call PC transitions for analysis without timing the emulator."""

import collections
import json
import struct
import sys
import zlib
from pathlib import Path

from compile import CPUS, D, variants

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import itertools

import unicorn as uc
from bench import DST, END, PACK, SRC, Machine
from elftools.elf.elffile import ELFFile
from esp import execute
from prepare import REF, digest

ref = json.loads(REF.read_text())["inputs"]
raw = Path("build/cases.bin").read_bytes()
cases = {key: raw[j * 4096 : (j + 1) * 4096] for j, key in enumerate(ref)}
assert __debug__ and all(digest(v) == ref[k]["sha256"] for k, v in cases.items())


def verify(k, member, ok, out):
    assert ok == 1 and out == cases[k] and zlib.decompress(member, 31) == out
    assert digest(member) == ref[k]["gzip_sha256"]


def capture(cpu, variant):
    name = cpu + "-" + variant
    elf = D / (name + ".elf")
    rows = {}

    def save(k, op, edges):
        rows[k + "-" + op] = [[a, b, n] for (a, b), n in sorted(edges.items())]

    if cpu.startswith("esp"):
        with elf.open("rb") as f:
            image = ELFFile(f)
            sym = {
                s.name: s["st_value"]
                for s in image.get_section_by_name(".symtab").iter_symbols()
            }
            section = image.get_section_by_name(".codec")
            lo = section["sh_addr"]
            hi = lo + section.data_size
        tmp = D / ("tmp-" + name)
        tmp.mkdir(exist_ok=True)
        data, trace = execute(elf, sym, cpu, tmp, 600)
        for j, k in enumerate(cases):
            n, ok, member, out = struct.unpack_from("<II8192s4096s", data, j * 0x3008)
            verify(k, member[:n], ok, out)
        calls = [(k, op) for k in cases for op in ("encode", "decode")]
        last = None
        edges = collections.Counter()
        with trace.open("rb") as log:
            for line in log:
                if not line.startswith(b"Trace "):
                    continue
                pc = int(line.split(b"/", 2)[1], 16)
                if last is not None:
                    edges[last, pc] += 1
                if lo <= pc < hi:
                    if last is None:
                        k, op = calls.pop(0)
                        assert pc == sym["gz_" + op]
                        edges = collections.Counter()
                    last = pc
                elif last is not None:
                    save(k, op, edges)
                    last = None
        assert not calls and last is None
        trace.unlink()
    else:
        m = Machine(cpu.removesuffix("net"), elf)
        c = m.cpu
        log = []
        c.hook_add(uc.UC_HOOK_CODE, lambda c, pc, size, u: log.append(pc))
        for k, raw in cases.items():
            c.mem_write(SRC, raw)
            for op in ("encode", "decode"):
                log.clear()
                val = m.call(op, len(raw) if op == "encode" else n)
                assert log[0] == m.symbols["gz_" + op] & ~1
                log.append(END)
                save(k, op, collections.Counter(itertools.pairwise(log)))
                if op == "encode":
                    n = val
                else:
                    verify(
                        k,
                        bytes(c.mem_read(PACK, n)),
                        val,
                        bytes(c.mem_read(DST, len(raw))),
                    )
    print(name, sum(n for row in rows.values() for _, _, n in row), flush=True)
    (D / (name + ".edges")).write_text(json.dumps(rows))


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("enable assertions")
    for cpu in sys.argv[1:] or CPUS:
        for variant in variants(cpu):
            capture(cpu, variant)
