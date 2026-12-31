"""Profile functions from linked Xtensa executables with the existing QEMU protocol."""

import itertools
import json
import struct
import sys
from collections import Counter
from pathlib import Path

from elftools.elf.elffile import ELFFile

sys.path[:0] = ["study", "benchmarks/suite"]
from esp import execute
from inputs import NAMES, fixtures


def trace_calls(cpu, stem, names, cases):
    d = stem.parent
    binary = stem.with_suffix(".elf")
    with binary.open("rb") as f:
        elf = ELFFile(f)
        symbols = {
            s.name: s["st_value"]
            for s in elf.get_section_by_name(".symtab").iter_symbols()
        }
        sizes = {
            s.name: s["st_size"]
            for s in elf.get_section_by_name(".symtab").iter_symbols()
        }
        sec = elf.get_section_by_name(".codec")
        lo = sec["sh_addr"]
        hi = lo + sec.data_size
    data, path = execute(binary, symbols, cpu, d)
    offset = 0
    for name in names:
        ref = cases[name][-1]
        assert struct.unpack_from("<I", data, offset)[0] * 4 == len(ref), name
        offset += 4
        assert data[offset : offset + len(ref) + 4] == ref + bytes(4), name
        offset += len(ref) + 4
    traces = {}
    pcs = None
    with path.open("rb") as trace:
        for line in trace:
            if not line.startswith(b"Trace "):
                continue
            pc = int(line.split(b"/", 2)[1], 16)
            if lo <= pc < hi:
                if pcs is None:
                    name = names[len(traces)]
                    assert pc == symbols[name], (name, hex(pc))
                    traces[name] = pcs = []
                pcs.append(pc)
            elif pcs is not None:
                pcs.append(pc)
                pcs = None
    path.unlink()
    assert len(traces) == len(names) and pcs is None
    edges = {
        name: [[a, b, n] for (a, b), n in Counter(itertools.pairwise(seq)).items()]
        for name, seq in traces.items()
    }
    stem.with_suffix(".edges").write_text(json.dumps(edges))
    return sizes, edges


if __name__ == "__main__":
    cases, _ = fixtures()
    for arg in sys.argv[1:]:
        stem = Path(arg)
        cpu = stem.name.split("-")[0]
        sizes, edges = trace_calls(cpu, stem, NAMES[:4], cases)
        print(
            stem,
            [(k, sizes[k], sum(e[2] for e in v)) for k, v in edges.items()],
            flush=True,
        )
