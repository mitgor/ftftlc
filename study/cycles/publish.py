"""Validate the paired native measurements and regenerate the cycle report."""

import csv
import hashlib
import io
import json
from pathlib import Path
import sys
from statistics import median
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
D = ROOT / "study/cycles/results"
sys.path.insert(0, str(ROOT / "benchmarks/native10"))
import report as native

LABELS = native.LABELS
TITLES = dict(zip(native.NAMES, native.TITLES))
ORDER = ["fluid", "varints", "heapsort"] + [
    n for n in TITLES if n not in ("fluid", "varints", "heapsort")
]


def save(name, data):
    if "--write" in sys.argv:
        (D / name).write_text(data, encoding="utf-8", newline="\n")
    else:
        assert (D / name).read_text(encoding="utf-8") == data, name


def read(name):
    return json.loads((D / (name + ".json")).read_text())


def chart(host, table, unit):
    w, h = 1040, 1150
    svg = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img">',
        f"<title>{host} — CPU time and {unit.lower()} per workload</title>",
        f'<rect width="{w}" height="{h}" fill="white"/>',
        '<g font-family="system-ui,sans-serif" fill="#15283a" font-size="14">',
    ]

    def text(x, y, value, size=14, weight=400):
        svg.append(
            f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}">{value}</text>'
        )

    text(18, 34, host, 24, 700)
    text(
        18,
        58,
        "Median per task at -O3. Shorter is better. Each row and metric has a separate scale.",
    )
    for j, label in enumerate(["FTFTLC", "Prior FTFTLC", "FTLC", "Clang", "GCC"]):
        x = 20 + 170 * j
        svg.append(
            f'<rect x="{x}" y="77" width="17" height="11" fill="{native.COLORS[j]}"/>'
        )
        text(x + 23, 87, label)
    text(148, 119, "Process CPU time · µs", 16, 700)
    text(598, 119, unit, 16, 700)
    for i, name in enumerate(ORDER):
        y = 131 + i * 100
        if not i % 2:
            svg.append(f'<rect y="{y}" width="{w}" height="100" fill="#f3f6fa"/>')
        text(18, y + 54, TITLES[name], 16, 600)
        for key, x in [("cpu_us", 148), ("cycles", 598)]:
            vals = [table[name][label][key] for label in LABELS]
            for j, v in enumerate(vals):
                top = y + 8 + 18 * j
                length = 310 * v / max(vals)
                svg.append(
                    f'<rect x="{x}" y="{top}" width="{length:.2f}" height="12" rx="2" fill="{native.COLORS[j]}"/>'
                )
                text(
                    round(x + length + 6, 2),
                    top + 11,
                    f"{v:.3f}" if key == "cpu_us" else f"{v:,.0f}",
                    13,
                    700 if j == 0 else 400,
                )
    data = "\n".join(svg + ["</g>", "</svg>", ""])
    ET.fromstring(data)
    return data


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    lines = [
        "# CPU time and cycles per task",
        "",
        "[How to read these numbers](../README.md) · [Full data including elapsed time and variability](native.csv) · [Apple samples](apple.json) · [Windows samples](windows.json) · [Windows instruction traces](trace.json)",
        "",
        "Each cell gives **CPU µs / cycles** at `-O3`. Windows reports OS cycle units, which cannot establish hardware CPI. The last column gives the change in CPU time relative to the prior FTFTLC ([8296fde](https://github.com/mitgor/ftftlc/commit/8296fdea08c0977ee8e0e023dc547236d0ac611e)). Negative is faster. Small differences can reflect scheduling, frequency and measurement noise.",
    ]
    csvbuf = io.StringIO()
    writer = None
    manifests = native.read("apple")["sources"]
    for path in [
        "native10/worker.c",
        "native10/fluid.c",
        "native10/run.py",
        "suite/kernels.c",
        "extended/operations.c",
    ]:
        file = ROOT / "benchmarks" / path
        assert (
            native.source_digest(file, manifests[file.name]) == manifests[file.name]
        ), path
    first_inputs = {}
    for host, title in native.HOSTS.items():
        raw = read(host)
        win = host == "windows"
        trace = read("trace") if win else None
        assert not raw["smoke"] and not raw["serial"] and title in raw["cpu"]
        assert raw["sources"] == manifests and set(raw["results"]) == set(ORDER)
        assert set(raw["versions"]) == set(raw["binaries"]) == set(LABELS)
        assert len(set(raw["binaries"].values())) == len(LABELS)
        table = {}
        for name in ORDER:
            assert set(raw["results"][name]) == set(LABELS)
            table[name] = {}
            for label in LABELS:
                row = native.summarize(raw, name, label, trace)
                table[name][label] = row
                if writer is None:
                    writer = csv.writer(csvbuf, lineterminator="\n")
                    writer.writerow(["host", "task", "compiler", *row])
                writer.writerow(
                    [
                        host,
                        name,
                        label,
                        *["" if v is None else round(v, 5) for v in row.values()],
                    ]
                )
        unit = "Windows process cycle units" if win else "Apple process cycles"
        save(host + ".svg", chart(title, table, unit))
        lines.extend(
            [
                "",
                f"## {title}",
                "",
                f"![{title} CPU time and {unit}](./{host}.svg)",
                "",
                "| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | CPU change |",
                "|---|---:|---:|---:|---:|---:|---:|",
            ]
        )
        for name, rows in table.items():
            cells = [f"{r['cpu_us']:.3f} / {r['cycles']:,.0f}" for r in rows.values()]
            delta = rows["ftftlc"]["cpu_us"] / rows["previous"]["cpu_us"] - 1
            lines.append(
                "| " + " | ".join([TITLES[name], *cells, f"{delta:+.1%}"]) + " |"
            )
        lines.extend(
            [
                "",
                "### Dynamic instructions per task",
                "",
                "| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |",
                "|---|---:|---:|---:|---:|---:|",
            ]
        )
        for name, rows in table.items():
            lines.append(
                "| "
                + " | ".join(
                    [
                        TITLES[name],
                        *[f"{r['instructions']:,.0f}" for r in rows.values()],
                    ]
                )
                + " |"
            )
        extra = read(host + "-extra")
        assert extra["binaries"] == raw["binaries"]
        if win:
            trial = read("rejected-branch")
            assert trial["binaries"]["ftftlc"] != raw["binaries"]["ftftlc"]
            assert trial["binaries"]["previous"] == raw["binaries"]["previous"]
            assert trial["inputs"]["heapsort"] == manifests["heapsort.bin"]
            assert trial["inputs"]["heap-4096"] == extra["inputs"]["heap-4096"]
            for name in ("heapsort", "heap-4096"):
                for label in ("ftftlc", "previous"):
                    samples = trial["results"][name][label]["samples"]
                    assert len(samples) == 10 and all(
                        s["cpu_ns"] >= 2e9 and s["repeats"] > 0 for s in samples
                    )
        names = ["varints-shuffled", "varints-grouped"] + (
            ["heap-1024", "heap-4096"] if win else []
        )
        assert set(extra["results"]) == set(extra["inputs"]) == set(names)
        lines.extend(
            [
                "",
                "### Input sensitivity",
                "",
                f"Separate [diagnostic runs]({host}-extra.json) using the same executables. Values are median CPU µs per call.",
                "",
                "| Input | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |",
                "|---|---:|---:|---:|---:|---:|",
            ]
        )
        for name in names:
            digest = extra["inputs"][name]
            assert first_inputs.setdefault(name, digest) == digest
            assert set(extra["results"][name]) == set(LABELS)
            vals = []
            for label in LABELS:
                item = extra["results"][name][label]
                assert item["max_error"] == 0 and len(item["samples"]) == 10
                assert all(
                    r["cpu_ns"] >= 2e9 and r["repeats"] > 0 for r in item["samples"]
                )
                us = median(r["cpu_ns"] / r["repeats"] for r in item["samples"]) / 1000
                vals.append(f"{us:.3f}")
            lines.append("| " + " | ".join([name, *vals]) + " |")
    save("native.csv", csvbuf.getvalue())
    save("summary.md", "\n".join(lines) + "\n")
    print(
        "Verified 100 native measurements, 50 instruction traces and 30 input checks."
    )


if __name__ == "__main__":
    main()
