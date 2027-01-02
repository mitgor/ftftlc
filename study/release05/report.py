"""Rebuild release tables and charts from verified samples. Use --write to update."""

import csv
import gzip
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from statistics import median, geometric_mean
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
RAW = HERE / "raw"
HOSTS = {"apple": "Apple M4 Max", "windows": "Ryzen 9 9950X3D", "pi": "Raspberry Pi 5"}
CC = {"ftftlc": "FTFTLC", "ftlc": "FTLC 0.6.2", "clang": "Clang", "gcc": "GCC"}
TASKS = {
    "decimal": "Decimal",
    "histogram": "Histogram",
    "fir": "FIR",
    "heapsort": "Heapsort",
    "gzip": "Gzip",
    "composite": "Alpha blend",
    "structural": "JSON scan",
    "varints": "Varints",
    "lookup": "Lookup",
    "fluid": "Fluid dynamics",
    "q8": "Q8 dot",
    "sobel": "Sobel",
    "sad": "Block SAD",
    "nginx_hash": "NGINX hash",
    "nginx_escape": "NGINX escape",
}
COLORS = ["#007660", "#a24a10", "#2856ba", "#844297"]
METRICS = {
    "cpu_us": "Process CPU time (µs)",
    "instructions": "Dynamic instructions",
    "cycles": "Cycles and Windows cycle units",
}
CHECKSUMS = {
    name: h
    for h, name in (
        line.split() for line in (ROOT / "checksums.txt").read_text().splitlines() if line.strip()
    )
}


def save(name, value):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(value, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == value, path


def apple_batches(d, task):
    blob = (RAW / (task + ".json.gz")).read_bytes()
    assert sha256(blob).hexdigest() == d["batches"][task]
    assert d["fields"] == [
        "repeats",
        "cpu_ns",
        "instructions",
        "cycles",
        "p_instructions",
        "wall_ns",
    ]
    all_cpu = {}
    batches = json.loads(gzip.decompress(blob))
    assert batches.keys() == CC.keys()
    for cc, intervals in batches.items():
        unfiltered = []
        for batch, sample in zip(intervals, d["results"][task][cc]["samples"], strict=True):
            kept = [b for b in batch if 100 * b[4] >= 99 * b[2]]
            assert kept[-1] == batch[-1] and sum(b[1] for b in kept[:-1]) < 2e9
            totals = dict(zip(d["fields"], map(sum, zip(*kept, strict=True)), strict=True))
            assert sample == dict(**totals, accepted=len(kept), attempted=len(batch))
            unfiltered.append(sum(b[1] for b in batch) / sum(b[0] for b in batch) / 1000)
        all_cpu[cc] = median(unfiltered)
    return all_cpu


def collect():
    data = {}
    trace = json.loads((RAW / "trace.json").read_text())
    assert set(trace["totals"]) == TASKS.keys()
    reference = None
    for host in HOSTS:
        d = json.loads((RAW / (host + ".json")).read_text())
        assert not d["smoke"] and d["results"].keys() == d["workers"].keys() == TASKS.keys()
        assert d["flags"] == (["-O3", "-mcpu=cortex-a76"] if host == "pi" else ["-O3"])
        assert d["compilers"].keys() == d["binaries"].keys() == CC.keys()
        platform = {"apple": "a64-macos", "windows": "x64-windows", "pi": "a64-linux"}[host]
        assert d["compilers"]["ftlc"]["sha256"] == CHECKSUMS["ftlc-" + platform]
        assert d["compilers"]["ftlc"]["version"].startswith("ftlc 0.6.2 ")
        assert d["compilers"]["ftftlc"]["version"].startswith("ftftlc 0.6.2-ftftlc.1 ")
        if host == "windows":
            assert trace["binaries"] == d["binaries"]
            first = json.loads((RAW / "windows-merged.json").read_text())
            baseline = json.loads((RAW / "trace-merged.json").read_text())
            assert first["sources"] == d["sources"] and first["flags"] == d["flags"]
            assembly = (HERE / "descent.asm").read_text()
            for run in (first, d):
                assert run["binaries"]["ftftlc"]["native"] in assembly
            assert first["binaries"] == baseline["binaries"] and not first["smoke"]
            for cc in CC:
                if cc != "ftftlc":
                    assert first["compilers"][cc] == d["compilers"][cc]
                for task in TASKS:
                    series = first["results"][task][cc]["samples"]
                    assert len(series) == 10 and all(s["cpu_ns"] >= 2e9 for s in series)
                    pairs = baseline["totals"][task][cc]
                    assert len(pairs) == 3 and all(b > a > 0 for a, b in pairs)
        else:
            check = json.loads((RAW / (host + "-release.json")).read_text())
            assert check["smoke"] and check["sources"].items() <= d["sources"].items()
            assert check["compilers"]["ftftlc"] == d["compilers"]["ftftlc"]
            assert check["binaries"]["ftftlc"] == d["binaries"]["ftftlc"]
        for cc in CC:
            assert set(d["binaries"][cc]) == {"native", "cpp", "c"}
        for file, digest in d["sources"].items():
            if file.startswith("benchmarks/"):
                assert sha256((ROOT / file).read_bytes()).hexdigest() == digest, file
        fixtures = {f: h for f, h in d["sources"].items() if f.startswith("build/")}
        assert len(fixtures) == 32
        if reference is None:
            reference = fixtures
        assert fixtures == reference, (host, fixtures.items() ^ reference.items())
        data[host] = {}
        for task in TASKS:
            row = data[host][task] = {}
            assert d["results"][task].keys() == CC.keys()
            all_cpu = apple_batches(d, task) if host == "apple" else {}
            for cc in CC:
                r = d["results"][task][cc]
                samples = r["samples"]
                assert r["max_error"] <= (1e-6 if task == "fluid" else 0)
                assert len(samples) == 10
                assert all(
                    s["cpu_ns"] >= 2e9 and s["repeats"] > 0 and s["cycles"] > 0 for s in samples
                )

                def per_call(field):
                    return [s[field] / s["repeats"] for s in samples]

                cpu = per_call("cpu_ns")
                mid = median(cpu)
                inst = median(per_call("instructions"))
                if host == "windows":
                    pairs = trace["totals"][task][cc]
                    assert len(pairs) == 3 and all(b > a > 0 for a, b in pairs)
                    inst = median((b - a) / 256 for a, b in pairs)
                assert inst > 0
                row[cc] = dict(
                    cpu_us=mid / 1000,
                    instructions=inst,
                    cycles=median(per_call("cycles")),
                    wall_us=median(per_call("wall_ns")) / 1000,
                    cpu_mad_pct=100 * median(abs(x - mid) for x in cpu) / mid,
                    scheduled_pct=100
                    * sum(s["cpu_ns"] for s in samples)
                    / sum(s["wall_ns"] for s in samples),
                    apple_all_us=all_cpu.get(cc, ""),
                    apple_kept_pct=(
                        (
                            100
                            * sum(s["accepted"] for s in samples)
                            / sum(s["attempted"] for s in samples)
                        )
                        if all_cpu
                        else ""
                    ),
                )
    return data


def value(x, metric):
    return f"{x:,.4f}" if metric == "cpu_us" else f"{x:,.0f}"


def chart(data, metric):
    title = METRICS[metric] + " per task"
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        viewBox="0 0 1240 1370",
        width="1240",
        height="1370",
        role="img",
    )
    ET.SubElement(svg, "title").text = title + " across three hosts, FTFTLC 0.5.0"
    ET.SubElement(svg, "desc").text = (
        "Four bars for each task on each host. Shorter is better. Values in the linked tables."
    )

    def rect(x, y, w, h, color):
        ET.SubElement(
            svg, "rect", x=str(x), y=str(y), width=str(w), height=str(h), fill=color, rx="2"
        )

    def label(x, y, msg, size=15, color="#19304a", bold=False, right=False):
        ET.SubElement(
            svg,
            "text",
            x=str(x),
            y=str(y),
            fill=color,
            **{
                "font-family": "Arial, Helvetica, sans-serif",
                "font-size": str(size),
                "font-weight": "bold" if bold else "normal",
                "text-anchor": "end" if right else "start",
            },
        ).text = msg

    rect(0, 0, 1240, 1370, "#ffffff")
    label(22, 38, title, 26, bold=True)
    label(1215, 37, "FTFTLC   /   0.5.0", 17, COLORS[0], True, True)
    label(
        22,
        66,
        "Median per call   ·   Shorter is better   ·   Each workload and host has its own scale",
        16,
    )
    for i, (name, color) in enumerate(zip(CC.values(), COLORS)):
        rect(24 + i * 165, 88, 21, 10, color)
        label(53 + i * 165, 99, name, 16, color, True)
    rect(10, 118, 1220, 42, "#172f49")
    label(24, 145, "Workload", 17, "#ffffff", True)
    for j, host in enumerate(HOSTS.values()):
        label(200 + j * 345, 145, host, 18, "#ffffff", True)
    for i, (name, task) in enumerate(TASKS.items()):
        y = 160 + i * 78
        if not i % 2:
            rect(10, y, 1220, 78, "#f1f5f9")
        label(24, y + 44, task, 16, bold=True)
        for j, host in enumerate(HOSTS):
            x = 200 + j * 345
            rect(x - 15, y, 1, 78, "#d0dbe7")
            nums = [data[host][name][cc][metric] for cc in CC]
            for k, (num, color) in enumerate(zip(nums, COLORS)):
                top = y + 8 + k * 17
                rect(x, top, round(220 * num / max(nums), 3), 10, color)
                label(x + 318, top + 10, value(num, metric), 14, color, num == min(nums), True)
    note = (
        "Apple and Pi use hardware counters. Windows uses separate DynamoRIO estimates."
        if metric == "instructions"
        else "Apple uses performance-core batches. CPU time excludes time waiting to run."
    )
    label(24, 1356, note + "   ·   All builds use -O3. Pi adds -mcpu=cortex-a76.", 15)
    ET.indent(svg)
    return ET.tostring(svg, encoding="unicode") + "\n"


def leaders(row, metric):
    best = min(row[cc][metric] for cc in CC)
    winners = [cc for cc in CC if row[cc][metric] == best]
    return winners[0] if len(winners) == 1 else None


def scorecard(data):
    lines = [
        "| Host | Fastest CPU time | Fewest instructions | vs FTLC 0.6.2 | vs Clang | vs GCC | vs best rival |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for host, rows in data.items():
        fields = [HOSTS[host]]
        for metric in ("cpu_us", "instructions"):
            fields.append(str(sum(leaders(r, metric) == "ftftlc" for r in rows.values())) + "/15")
        competitors = list(CC)[1:]
        for cc in [*competitors, None]:
            ratios = []
            for r in rows.values():
                best = min(r[c]["cpu_us"] for c in ([cc] if cc else competitors))
                ratios.append(best / r["ftftlc"]["cpu_us"])
            fields.append(f"{geometric_mean(ratios):.2f}×")
        lines.append("| " + " | ".join(fields) + " |")
    return "\n".join(lines)


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    data = collect()
    buf = StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["host", "task", "compiler", *data["apple"]["q8"]["gcc"]])
    for host, rows in data.items():
        for task, row in rows.items():
            for cc, stats in row.items():
                writer.writerow(
                    [host, task, cc, *(f"{v:.7f}" if v != "" else "" for v in stats.values())]
                )
    save("native.csv", buf.getvalue())
    score = scorecard(data)
    lines = [
        "# FTFTLC 0.5.0 measurements",
        "",
        "[Methods and raw samples](README.md) · [CSV](native.csv)",
        "",
        "The first two columns count FTFTLC wins. Speedups are geometric means of rival CPU time divided by FTFTLC CPU time. The best rival can change on each task.",
        "",
        score,
        "",
        "## Closest comparisons",
        "",
        "These were the two smallest CPU margins per host. The percentages show how much less CPU time FTFTLC used than the fastest rival. Sub-percent gaps should be treated as practical ties.",
        "",
    ]
    for host, rows in data.items():
        gaps = []
        for task, row in rows.items():
            rival = min((cc for cc in CC if cc != "ftftlc"), key=lambda cc: row[cc]["cpu_us"])
            gap = 100 * (1 - row["ftftlc"]["cpu_us"] / row[rival]["cpu_us"])
            gaps.append((gap, f"{TASKS[task]} ({gap:.2f}% vs {CC[rival]})"))
        lines.append(
            f"* **{HOSTS[host]}** — " + ", ".join(msg for _, msg in sorted(gaps)[:2]) + "."
        )
    lines += [
        "",
        "See the [Windows heapsort rerun](README.md#windows-heapsort) and the [Pi 5 block SAD comparison](README.md#pi-5-throughput). GCC used fewer instructions on that Pi task.",
        "",
        "## All tasks",
        "",
        "Bold marks the lowest unrounded median. Small gaps may reflect clock changes or scheduling. Compare within each host. Windows instruction counts are estimates and its cycle units come from the OS.",
    ]
    for metric, title in METRICS.items():
        lines += ["", "## " + title, ""]
        if metric != "cycles":
            save(metric + ".svg", chart(data, metric))
            lines += [f"![{title}]({metric}.svg)", ""]
        for host, rows in data.items():
            lines += [
                "### " + HOSTS[host],
                "",
                "| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |",
                "|---|---:|---:|---:|---:|",
            ]
            for task, row in rows.items():
                cells = [TASKS[task]]
                for cc in CC:
                    text = value(row[cc][metric], metric)
                    cells.append("**" + text + "**" if cc == leaders(row, metric) else text)
                lines.append("| " + " | ".join(cells) + " |")
            lines.append("")
    save("results.md", "\n".join(lines).rstrip() + "\n")
    marker = "<!-- release05 -->"
    before, _, after = (ROOT / "readme.md").read_text().split(marker)
    save("../../readme.md", marker.join([before, "\n" + score + "\n", after]))
    print(score)


if __name__ == "__main__":
    main()
