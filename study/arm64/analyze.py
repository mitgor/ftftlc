"""Measure linked sections and replay the isolated FTLC codec regions."""

import json
import sys
import subprocess as sp
from measure import D, cc, n, profiles
import lief
import unicorn as uc

sys.path.insert(0, "study")
from bench import Machine, REF, SRC, B, digest

ref = json.loads(REF.read_text())["inputs"]
data = (B / "cases.bin").read_bytes()
cases = {k: data[i * 4096 : i * 4096 + 4096] for i, k in enumerate(ref)}
results = {}
for k in (*cc, "stripped"):
    exe = D / (k + "-run")
    timed = lief.parse(str(exe))
    binary = timed
    text = binary.get_section("__text")
    code = bytes(text.content)
    sym = exe
    if k in profiles:
        sym = D / (k + "-sym")
        sp.run(
            [cc[k], "-O3", "-g", "-Ibuild", "study/apple/driver.c", "-o", sym],
            check=True,
        )
        debug = lief.parse(str(sym))
        assert bytes(debug.get_section("__text").content) == code
        binary = debug
    with (D / (k + "-symbols.asm")).open("wb") as stream:
        sp.run(["otool", "-tv", sym], stdout=stream, check=True)
    symbols = {s.name[1:]: s.value for s in binary.symbols if s.value}
    lo = min(addr for name, addr in symbols.items() if name.startswith("gz_"))
    hi = text.virtual_address + len(code) if k in profiles else symbols["main"]
    entries = {name: addr - lo for name, addr in symbols.items() if lo <= addr < hi}
    assert all(name.startswith("gz_") for name in entries)
    assert 0 <= lo - text.virtual_address < hi - text.virtual_address <= len(code)
    blob = code[lo - text.virtual_address : hi - text.virtual_address]
    row = results[k] = {
        "file_bytes": exe.stat().st_size,
        "sha256": n.sha(exe),
        "text_bytes": len(code),
        "text_sha256": digest(code),
        "codec_bytes": len(blob),
        "codec_sha256": digest(blob),
        "codec_start": lo,
        "entry_offsets": entries,
    }
    if k in profiles:
        (D / (k + ".bin")).write_bytes(blob)
        # Re-map the extracted bytes at an unrelated address, without
        # any Mach-O segments, external functions or other read-only data.
        m = Machine("apple", sym)
        m.cpu = uc.Uc(uc.UC_ARCH_ARM64, uc.UC_MODE_ARM)
        m.cpu.mem_map(SRC, 0x60000)
        m.start = 0x10000
        m.text = blob
        m.ro = 0
        m.symbols = {name: m.start + off for name, off in entries.items()}
        m.cpu.mem_map(
            m.start, (len(blob) + 4095) & ~4095, uc.UC_PROT_READ | uc.UC_PROT_EXEC
        )
        m.cpu.mem_write(m.start, blob)

        def check_read(cpu, access, addr, size, value, limits):
            if addr < SRC:
                assert limits[0] <= addr and addr + size <= limits[1]

        m.cpu.hook_add(uc.UC_HOOK_MEM_READ, check_read, (m.start, m.start + len(blob)))
        row["trace"] = m.run(cases, ref)
    print(k, row["file_bytes"], len(code), len(blob), entries, flush=True)
(D / "code.json").write_text(json.dumps(results, indent=2) + "\n")
