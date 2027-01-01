"""Check the evidence and regenerate the native CPU report from raw deltas."""

import csv
import hashlib
import io
import json
from pathlib import Path
from statistics import median
import sys

HERE = Path(__file__).parent
D = HERE / "results"
NAMES = "decimal histogram fir heapsort gzip composite structural varints lookup fluid".split()
LABELS = ["ftftlc", "previous", "ftlc", "clang", "gcc"]
TITLES = [
    "Decimal",
    "Histogram",
    "FIR",
    "Heapsort",
    "Gzip",
    "Composite",
    "JSON scan",
    "Varints",
    "Lookup",
    "Fluid",
]
CC = ["FTFTLC", "Prior fork", "FTLC", "Clang", "GCC"]
HOSTS = {"apple": "Apple M4 Max", "windows": "Ryzen 9 9950X3D"}
COLORS = ["#087d71", "#7d8996", "#ae6620", "#3f60b0", "#8d4e95"]


def source_digest(path, recorded):
    """Check timed sources, including the controllers used before Pi PMU support."""
    live = hashlib.sha256(path.read_bytes()).hexdigest()
    if live != recorded and path.resolve() in (
        HERE.resolve() / "run.py",
        HERE.resolve().parent / "standard.py",
    ):
        snapshot = D / "ee536dd" / path.name
        return hashlib.sha256(snapshot.read_bytes()).hexdigest()
    return live


def read(name):
    return json.loads((D / (name + ".json")).read_text())


def write(name, text):
    if "--write" in sys.argv:
        (D / name).write_text(text)
    else:
        assert (D / name).read_text() == text, name


def summarize(run, name, label, trace=None):
    item = run["results"][name][label]
    rows = item["samples"]
    assert len(rows) == 10 and 0 <= item["max_error"] <= 1e-6
    for r in rows:
        assert r["cpu_ns"] >= 2e9 and r["repeats"] > 0 and r["cycles"] > 0
        assert r["wall_ns"] > 0
        assert (r["instructions"] == 0) == bool(trace)

    def rate(k):
        return median(r[k] / r["repeats"] for r in rows)

    cpu = rate("cpu_ns")
    result = dict(
        cpu_us=cpu / 1000,
        wall_us=rate("wall_ns") / 1000,
        cpu_mad_pct=100
        * median(abs(r["cpu_ns"] / r["repeats"] - cpu) for r in rows)
        / cpu,
        scheduled_pct=100
        * sum(r["cpu_ns"] for r in rows)
        / sum(r["wall_ns"] for r in rows),
        cycles=rate("cycles"),
    )
    if trace:
        assert trace[label]["binary"] == run["binaries"][label]
        info = trace[label]["results"][name]
        slopes = [(b - a) / 256 for a, b in info["totals"]]
        assert (
            len(slopes) == 3
            and min(slopes) > 0
            and median(slopes) == info["instructions"]
        )
        result.update(
            instructions=median(slopes),
            cpi=None,
            cycles_per_ns=None,
            p_instructions_pct=None,
        )
    else:
        result.update(
            instructions=rate("instructions"),
            cpi=median(r["cycles"] / r["instructions"] for r in rows),
            cycles_per_ns=median(r["cycles"] / r["cpu_ns"] for r in rows),
            p_instructions_pct=100
            * sum(r["p_instructions"] for r in rows)
            / sum(r["instructions"] for r in rows),
        )
    return result


def chart(host, table):
    svg = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1040" height="1008" viewBox="0 0 1040 1008" role="img">',
        f"<title>{host} — time and instructions per operation</title>",
        '<rect width="1040" height="1008" fill="#fff"/>',
        '<g font-family="system-ui,sans-serif" fill="#17283c" font-size="14">',
    ]

    def txt(x, y, text, attrs=""):
        svg.append(f'<text x="{x}" y="{y}" {attrs}>{text}</text>')

    txt(18, 34, host, 'font-size="24" font-weight="700"')
    txt(
        18,
        58,
        "Lower is better. Each row and metric has its own scale. First concurrent run at -O3.",
    )
    for j in [0, 2, 3, 4]:
        x = 20 + [0, 2, 3, 4].index(j) * 145
        svg.append(f'<rect x="{x}" y="77" width="16" height="10" fill="{COLORS[j]}"/>')
        txt(x + 22, 88, CC[j])
    txt(164, 117, "CPU time · µs", 'font-weight="700"')
    txt(599, 117, "Dynamic instructions", 'font-weight="700"')
    for i, name in enumerate(NAMES):
        y = 128 + 86 * i
        if not i % 2:
            svg.append(f'<rect y="{y}" width="1040" height="86" fill="#f3f6fa"/>')
        txt(18, y + 47, TITLES[i], 'font-size="16" font-weight="600"')
        for metric, x in (("cpu_us", 164), ("instructions", 599)):
            values = [
                table[name][label][metric] for label in LABELS if label != "previous"
            ]
            for k, v in enumerate(values):
                color = COLORS[[0, 2, 3, 4][k]]
                width = 305 * v / max(values)
                top = y + 9 + 18 * k
                svg.append(
                    f'<rect x="{x}" y="{top}" width="{width:.2f}" height="12" rx="2" fill="{color}"/>'
                )
                txt(
                    x + width + 6,
                    top + 11,
                    f"{v:,.0f}" if metric == "instructions" else f"{v:.3f}",
                    (
                        'font-size="13" font-weight="600"'
                        if v == min(values)
                        else 'font-size="13"'
                    ),
                )
    write(host.split()[0].lower() + ".svg", "\n".join(svg + ["</g></svg>", ""]))


def percent(delta):
    return "0.0%" if abs(delta) < 0.05 else f"{delta:+.1f}%"


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    md = [
        "# Native results at -O3",
        "",
        "Each cell gives **CPU µs / instructions** for one complete task. Lower is better. "
        "The bold time is the lowest observed median in its row. Close results can change order on another run. "
        "The prior fork is [9ffe706](https://github.com/mitgor/ftftlc/commit/9ffe706434315aae56d10de224352108bcfb6b36).",
        "",
        "[Methods and limits](../README.md) · [Full data including elapsed time and variability](native.csv)",
        "",
    ]
    refs = None
    for key, host in HOSTS.items():
        run = read(key)
        assert not run["smoke"] and not run["serial"] and list(run["results"]) == NAMES
        assert set(run["binaries"]) == set(LABELS)
        if refs is None:
            refs = run["sources"]
        assert refs == run["sources"]
        for p in (
            HERE / "run.py",
            HERE / "worker.c",
            HERE / "fluid.c",
            HERE.parent / "suite/kernels.c",
            HERE.parent / "extended/operations.c",
        ):
            assert source_digest(p, refs[p.name]) == refs[p.name], p
        trace = read("trace") if key == "windows" else None
        table = {}
        md += [
            "## " + host,
            "",
            f"![{host} CPU time and instructions]({host.split()[0].lower()}.svg)",
            "",
            (
                "Windows instructions are estimates from separate DynamoRIO runs."
                if trace
                else "Apple instructions come from per-process hardware counters. The first FIR, composite and gzip runs included extended efficiency-core execution. See [the repeat measurements](#apple-repeats-for-mixed-and-efficiency-core-runs) for a second comparison."
            ),
            "",
            "| Task | " + " | ".join(CC) + " |",
            "|---|" + "---:|" * 5,
        ]
        for name, title in zip(NAMES, TITLES):
            table[name] = {}
            for label in LABELS:
                rec = summarize(run, name, label, trace)
                table[name][label] = rec
                if buf.tell() == 0:
                    writer.writerow(["host", "task", "compiler", *rec])
                writer.writerow(
                    [
                        key,
                        name,
                        label,
                        *["" if v is None else round(v, 5) for v in rec.values()],
                    ]
                )
            best = min(r["cpu_us"] for r in table[name].values())
            cells = [title]
            for rec in table[name].values():
                t = f'{rec["cpu_us"]:.3f}'
                cells.append(
                    (f"**{t}**" if rec["cpu_us"] == best else t)
                    + f' / {rec["instructions"]:,.0f}'
                )
            md.append("| " + " | ".join(cells) + " |")
        chart(host, table)
        md += [
            "",
            "### Change from prior FTFTLC",
            "",
            "Positive percentages mean a reduction. Timings use the same concurrent run for both builds.",
            "",
            "| Task | Fewer instructions | Less CPU time | CPU µs | Elapsed µs | CPU share |",
            "|---|---:|---:|---:|---:|---:|",
        ]
        for name, title in zip(NAMES, TITLES):
            old, new = table[name]["previous"], table[name]["ftftlc"]
            a, b = [100 * (1 - new[k] / old[k]) for k in ("instructions", "cpu_us")]
            md.append(
                f'| {title} | {percent(a)} | {percent(b)} | {new["cpu_us"]:.3f} | {new["wall_us"]:.3f} | {new["scheduled_pct"]:.1f}% |'
            )
        md.append("")
    md += [
        "## Scheduling and input-order checks",
        "",
        "The solo column has one benchmark worker. Other programs could still run. The concurrent column has five workers. Times are CPU µs per operation. The two runs took place at different times.",
        "",
        "| Host | FTFTLC task | Concurrent | Solo | Concurrent elapsed | Solo elapsed |",
        "|---|---|---:|---:|---:|---:|",
    ]
    for key, host in HOSTS.items():
        original = read(key)
        check = read("apple-recheck" if key == "apple" else "windows-solo")
        assert original["binaries"]["ftftlc"] == check["binaries"]["ftftlc"]
        trace = read("trace") if key == "windows" else None
        for name in ("composite", "structural", "varints"):
            a, b = [summarize(r, name, "ftftlc", trace) for r in (original, check)]
            md.append(
                f'| {host} | {name} | {a["cpu_us"]:.3f} | {b["cpu_us"]:.3f} | {a["wall_us"]:.3f} | {b["wall_us"]:.3f} |'
            )
    md += [
        "",
        "### Apple repeats for mixed and efficiency-core runs",
        "",
        "FIR, composite and gzip had substantial efficiency-core time in the first run. "
        "All five builds were rerun for each affected workload. P-core share is weighted by retired instructions across all samples. "
        "Both the original and the repeat use the same binaries. [FIR and solo samples](apple-recheck.json) · [Composite and gzip repeats](apple-repeat.json)",
        "",
        "| Workload | Compiler | CPU µs | Instructions | P-core share | Repeat CPU µs | Repeat instructions | Repeat P-core share |",
        "|---|---|---:|---:|---:|---:|---:|---:|",
    ]
    for task in ("fir", "composite", "gzip"):
        repeat = read("apple-recheck" if task == "fir" else "apple-repeat")
        assert read("apple")["binaries"] == repeat["binaries"]
        for k, title in zip(LABELS, CC):
            halves = [summarize(r, task, k) for r in (read("apple"), repeat)]
            line = " | ".join(
                f'{r["cpu_us"]:.3f} | {r["instructions"]:,.0f} | {r["p_instructions_pct"]:.1f}%'
                for r in halves
            )
            md.append(f"| {TITLES[NAMES.index(task)]} | {title} | {line} |")
    md += [
        "",
        "### Ryzen input-order diagnostic",
        "",
        "Same items in shuffled order and grouped by length, using the same timed executables. Each entry gives CPU µs / estimated instructions. The JSON input for this check is a separate array of strings.",
        "",
        "| Input | " + " | ".join(CC) + " |",
        "|---|" + "---:|" * 5,
    ]
    probe, counts = read("order"), read("order-counts")
    assert read("windows")["binaries"] == probe["binaries"]
    for key, items in probe["results"].items():
        cells = [key]
        for k in LABELS:
            samples = items[k]["samples"]
            assert len(samples) == 10 and min(r["cpu_ns"] for r in samples) >= 2e9
            assert len(counts[key][k]) == 3
            inst = median((b - a) / 256 for a, b in counts[key][k])
            us = median(r["cpu_ns"] / r["repeats"] for r in samples) / 1000
            cells.append(f"{us:.3f} / {inst:,.0f}")
        md.append("| " + " | ".join(cells) + " |")
    md.append("")
    write("native.csv", buf.getvalue())
    write("summary.md", "\n".join(md))


if __name__ == "__main__":
    main()
