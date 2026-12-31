"""Recompute the report from linked code, data and per-call dynamic PC edges."""

import sys
import re
import hashlib
import csv
import json
from pathlib import Path
from elftools.elf.elffile import ELFFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "mcu"))
import model

D = model.D = Path("build/nordic")
OUT = Path("study/nordic/results")


def measure(cpu, label):
    stem = D / (cpu + "-" + label)
    row = model.model(cpu, label)
    ins = model.parse(stem.with_suffix(".asm"))
    edges = json.loads(stem.with_suffix(".edges").read_text())
    assert len(edges) == 8
    with stem.with_suffix(".elf").open("rb") as f:
        image = ELFFile(f)
        section = image.get_section_by_name(".text")
        code = section.data()
        lo = section["sh_addr"]
        encoded = {}
        for match in re.finditer(
            r"^\s*([0-9a-f]+):\s+([0-9a-f]{4}(?: [0-9a-f]{4})?)\s+",
            stem.with_suffix(".asm").read_text(),
            re.MULTILINE,
        ):
            encoded[int(match[1], 16)] = b"".join(
                int(x, 16).to_bytes(2, "little") for x in match[2].split()
            )
        for calls in edges.values():
            for a, _b, n in calls:
                w, op, _args = ins[a]
                assert lo <= a <= lo + len(code) - w and w in (2, 4) and n > 0
                assert code[a - lo : a - lo + w] == encoded[a], (stem, hex(a))
                if cpu == "m0":
                    assert w == 2 or op == "bl", (stem, op)
                if cpu == "m33net":
                    assert not op.startswith(("smlabb", "smlad", "smulbb", "uxtab")), (
                        stem,
                        op,
                    )
        if label in ("ftlc", "two", "small", "tiny"):
            assert row["mix"]["ldm"] >= 512 and row["mix"]["stm"] >= 1536
    row["sha256"] = {
        ext: hashlib.sha256(stem.with_suffix("." + ext).read_bytes()).hexdigest()
        for ext in ["elf", "asm", "edges", "o"]
        + ([] if label in ("gcc", "clang") else ["ll"])
    }
    row["gc_sha256"] = hashlib.sha256(
        (D / (cpu + "-" + label + "-gc.elf")).read_bytes()
    ).hexdigest()
    row["bytes"] = row["code"] + row["constants"]
    return row


def main():
    if not __debug__:
        raise RuntimeError("enable assertions")
    file = OUT / "results.json"
    assert (
        hashlib.sha256(Path("build/codec.c").read_bytes()).hexdigest()
        == "3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75"
    )
    if sys.argv[1:] == ["--write"]:
        from run import CPUS, PROFILES

        report = {cpu: {k: measure(cpu, k) for k in PROFILES} for cpu in CPUS}
        file.write_text(json.dumps(report, indent=2) + "\n")
        with (OUT / "summary.csv").open("w") as f:
            table = csv.writer(f, lineterminator="\n")
            fields = [
                "instructions",
                "cycles",
                "light",
                "stressed",
                "taken",
                "skipped_slots",
                "load_use",
                "memory_beats",
            ]
            table.writerow(
                [
                    "cpu",
                    "build",
                    "code",
                    "constants",
                    "bytes",
                    "encode_ins",
                    "decode_ins",
                    *fields,
                ]
            )
            for cpu, variants in report.items():
                for label, r in variants.items():
                    table.writerow(
                        [
                            cpu,
                            label,
                            r["code"],
                            r["constants"],
                            r["bytes"],
                            *[
                                r["phases"][op]["instructions"]
                                for op in ("encode", "decode")
                            ],
                            *[r["total"][k] for k in fields],
                        ]
                    )
    else:
        for cpu, variants in json.loads(file.read_text()).items():
            for label, saved in variants.items():
                assert saved == json.loads(json.dumps(measure(cpu, label))), (
                    cpu,
                    label,
                )
            print(cpu, len(variants), "builds verified")


if __name__ == "__main__":
    main()
