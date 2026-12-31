"""Cross-check Xtensa traces against published records and render the per-core tables."""

import argparse
import csv
from pathlib import Path

HERE = Path(__file__).parent
CPUS = {"esp32": "ESP32 · LX6", "esp32s3": "ESP32-S3 · LX7"}
TASKS = {
    "fir": "FIR",
    "histogram": "Histogram",
    "decimal": "Decimal",
    "heapsort": "Heapsort",
    "gzip": "Gzip",
    "composite": "Compositing",
    "structural": "JSON structure",
    "varints": "Varints",
    "lookup": "Lookup",
}
LABELS = ["ftftlc", "previous", "ftlc+exporter", "clang", "gcc"]


def checked():
    rows = {}
    with Path("benchmarks/extended/results/suite.csv").open() as f:
        suite = {
            (r["target"], r["workload"], r["compiler"]): int(r["instructions"])
            for r in csv.DictReader(f)
            if r["target"] in CPUS
        }
    for path in ["results.csv", "previous.csv"]:
        with (HERE / path).open() as f:
            for r in csv.DictReader(f):
                cpu, task, label = r["target"], r["workload"], r["compiler"]
                if path == "previous.csv":
                    assert label == "ftftlc" and task in list(TASKS)[:5]
                    label = "previous"
                else:
                    assert int(r["instructions"]) == suite.pop((cpu, task, label))
                k = (cpu, task, label)
                assert k not in rows
                m = rows[k] = {
                    key: int(v)
                    for key, v in r.items()
                    if key not in ("target", "workload", "compiler")
                }
                assert min(m.values()) >= 0 and m["instructions"] > 0
                branch, load = (3, 2) if cpu == "esp32" else (2, 1)
                assert (
                    m["cycles"]
                    == m["instructions"]
                    + branch * m["taken"]
                    + m["split_target"]
                    + load * m["load_use"]
                )
                m["bytes"] = m["text_bytes"] + m["constant_bytes"]
    assert not suite and len(rows) == 82
    return rows


def render(rows):
    lines = [
        "# Xtensa results by processor",
        "",
        "[Interpretation and assembly](README.md) · [Raw counters](results.csv) · [Previous FTFTLC](previous.csv)",
        "",
        "All builds use `-O3`. Each number covers one full task. The first five rows have a previous-build measurement. The last four are new tests. The cycle estimates use the same trace model for every compiler on a given core. The byte counts cover individual function bodies except for gzip, which includes the entire linked codec and its tables.",
        "",
    ]
    for cpu, title in CPUS.items():
        lines.extend(["## " + title, ""])
        for key, metric in (
            ("instructions", "Executed instructions"),
            ("cycles", "Estimated cycles"),
            ("bytes", "Linked bytes"),
        ):
            lines.extend(
                [
                    "### " + metric,
                    "",
                    "| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |",
                    "|---|---:|---:|---:|---:|---:|",
                ]
            )
            for name, desc in TASKS.items():
                values = [rows.get((cpu, name, label), {}).get(key) for label in LABELS]
                best = min(v for i, v in enumerate(values) if i != 1)

                def cell(i, v, best=best):
                    if v is None:
                        return "—"
                    return f"**{v:,}**" if v == best and i != 1 else f"{v:,}"

                lines.append(
                    "| "
                    + desc
                    + " | "
                    + " | ".join(cell(i, v) for i, v in enumerate(values))
                    + " |"
                )
            lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    path = HERE / "tables.md"
    text = render(checked())
    if args.write:
        path.write_text(text)
    else:
        assert text == path.read_text()
    print("Verified 72 Xtensa comparisons and 10 earlier measurements")
