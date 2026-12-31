"""Generate the README graphic, offline dashboard and per-work-unit CSV."""

import argparse
import csv
import html
import io
import json
import statistics
import sys
from inputs import OUT, SOURCE, NAMES, LABELS, sha

sys.path.insert(0, "benchmarks")
from report import PLATFORMS, CODEC, cross

WORK = {
    "gzip": ["Gzip round trip", "4 × 4 KiB, encode + decode"],
    "decimal": ["Decimal parsing", "2,048 unsigned integers"],
    "histogram": ["Byte histogram", "16 KiB, 256 bins"],
    "fir": ["16-tap FIR filter", "4,080 output samples"],
    "heapsort": ["Heapsort", "1,024 signed keys"],
}
COLORS = ["#057669", "#5c6e86", "#365cc1", "#a05024"]
TITLES = ["FTFTLC", "FTLC", "Clang", "GCC"]


def read(filename):
    return json.loads((OUT / filename).read_text())


def summarize(row):
    warm = row["warmup"]
    samples = row["samples"]
    assert warm["cpu_ns"] >= 3_000_000_000 and len(samples) == 10
    for s in samples:
        assert 2_000_000_000 <= s["cpu_ns"] and s["iterations"] > 0
        assert s["wall_ns"] > 0 and s["cpu_ns"] <= s["wall_ns"] * 1.03
        assert s["instructions"] > 0 and s["cycles"] > 0
    metrics = {}
    for metric, scale in [("cpu_ns", 1000), ("wall_ns", 1000), ("instructions", 1)]:
        key = metric.replace("_ns", "_us")
        values = [r[metric] / r["iterations"] / scale for r in samples]
        q1, med, q3 = statistics.quantiles(values, n=4, method="inclusive")
        metrics[key] = round(med, 6)
        metrics[key + "_q1"] = round(q1, 6)
        metrics[key + "_q3"] = round(q3, 6)
    metrics["iterations"] = sum(r["iterations"] for r in samples)
    metrics["warmup_s"] = round(warm["cpu_ns"] / 1e9, 6)
    metrics["measured_cpu_s"] = round(sum(r["cpu_ns"] for r in samples) / 1e9, 6)
    metrics["measured_wall_s"] = round(sum(r["wall_ns"] for r in samples) / 1e9, 6)
    metrics["p_core_pct"] = round(
        100
        * sum(r["p_instructions"] for r in samples)
        / sum(r["instructions"] for r in samples),
        2,
    )
    return metrics


def collect():
    native = read("sustained.json")
    guest = read("kernels.json")
    assert set(guest["targets"]) == set(PLATFORMS) - {"apple"}
    assert guest["kernels_sha256"] == native["sources"]["kernels.c"]
    assert native["sources"]["codec.c"] == CODEC
    for file in ("worker.c", "counters.c", "kernels.c", "native_run.py", "inputs.py"):
        assert sha((SOURCE / file).read_bytes()) == native["sources"][file], file
    assert set(native["results"]) == set(NAMES) == set(WORK)
    assert set(native["versions"]) == set(native["binaries"]) == set(LABELS)
    for rows in native["results"].values():
        assert set(rows) == set(LABELS)
        for field in ("input_sha256", "output_sha256"):
            assert len({r[field] for r in rows.values()}) == 1
    platforms = {**PLATFORMS, "apple": native["cpu"] + " · ARM64"}
    results = {}
    for cpu in platforms:
        results[cpu] = {}
        if cpu != "apple":
            gzip = read(cpu + ".json")
            assert gzip["codec_sha256"] == CODEC and gzip["cpu"] == cpu
            extra = guest["targets"][cpu]
            for label in ("gcc", "clang", "llc", "ftftlc"):
                assert extra["versions"][label] == gzip["versions"][label], (cpu, label)
            for label, baseline in (("ftftlc", "ftftlc"), ("ftlc+exporter", "base")):
                assert (
                    extra["builds"][label]["option"]
                    == gzip["builds"][baseline]["option"]
                )
        for name in WORK:
            entries = results[cpu][name] = []
            for label in LABELS:
                if cpu == "apple":
                    row = native["results"][name][label]
                    if name != "gzip":
                        assert row["input_sha256"] == guest["inputs"][name]
                        assert row["output_sha256"] == guest["outputs"][name]
                    entries.append(summarize(row))
                elif name == "gzip":
                    entries.append({"instructions": cross(gzip, label)[2]})
                else:
                    config = extra["builds"][
                        "ftlc+exporter" if label == "ftlc" else label
                    ]
                    n = config["instructions"][name]
                    assert isinstance(n, int) and n > 0
                    entries.append({"instructions": n})
    return platforms, results


def csv_data(results):
    f = io.StringIO()
    columns = ["target", "workload", "compiler", "method", *results["apple"]["gzip"][0]]
    writer = csv.DictWriter(f, fieldnames=columns, lineterminator="\n")
    writer.writeheader()
    for cpu, workloads in results.items():
        method = (
            "hardware"
            if cpu == "apple"
            else "qemu"
            if cpu.startswith("esp")
            else "unicorn"
        )
        for name, rows in workloads.items():
            for compiler, values in zip(LABELS, rows, strict=True):
                if cpu != "apple" and compiler == "ftlc":
                    compiler = "ftlc+exporter"
                writer.writerow(
                    dict(
                        target=cpu,
                        workload=name,
                        compiler=compiler,
                        method=method,
                        **values,
                    )
                )
    return f.getvalue()


def svg(title, rows):
    # The same zero-based scale is used for all four bars within a row.
    parts = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="636" viewBox="0 0 1120 636" role="img" aria-labelledby="heading desc">',
        '<title id="heading">Median CPU time in microseconds per workload</title>',
        '<desc id="desc">Shorter bars mean less CPU time. Each workload uses its own scale. Black marks show the middle half of ten samples.</desc>',
        '<rect width="1120" height="636" fill="#ffffff" rx="14"/>',
        '<g font-family="Inter, -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif">',
    ]

    def text(x, y, label, size=16, color="#16283c", weight=400):
        parts.append(
            f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" font-weight="{weight}">{html.escape(label)}</text>'
        )

    text(32, 44, "CPU time per workload", 28, weight=700)
    text(
        32,
        75,
        title + "  ·  -O3  ·  Median of ten samples  ·  Lower is better",
        17,
        "#52657c",
    )
    text(32, 124, "WORKLOAD", 14, "#52657c", 700)
    for i, name in enumerate(TITLES):
        text(290 + i * 205, 124, name, 19, COLORS[i], 700)
    for j, (key, (name, desc)) in enumerate(WORK.items()):
        y = 144 + j * 84
        parts.append(f'<path d="M32 {y}h1056" stroke="#dce4ec"/>')
        text(32, y + 35, name, 19, weight=600)
        text(32, y + 60, desc, 15, "#52657c")
        scale = 166 / max(r["cpu_us_q3"] for r in rows[key])
        for i, r in enumerate(rows[key]):
            x = 290 + i * 205
            text(x, y + 35, f"{r['cpu_us']:.2f} µs", 20, weight=600)
            parts.append(
                f'<rect x="{x}" y="{y + 47}" width="166" height="12" rx="3" fill="#eaf0f5"/>'
            )
            width = r["cpu_us"] * scale
            parts.append(
                f'<rect x="{x}" y="{y + 47}" width="{width:.2f}" height="12" rx="3" fill="{COLORS[i]}"/>'
            )
            a, b = (x + r[k] * scale for k in ("cpu_us_q1", "cpu_us_q3"))
            parts.append(
                f'<path d="M{a:.2f} {y + 44}v18m0 -9H{b:.2f}m0 -9v18" stroke="#142334" stroke-width="1.6" fill="none"/>'
            )
    parts.append('<path d="M32 564h1056" stroke="#dce4ec"/>')
    text(
        32,
        605,
        "Each row has its own scale. Thin marks show the middle 50% of samples. Warm-up excluded.",
        16,
        "#52657c",
    )
    return "\n".join(parts + ["</g></svg>", ""])


def markdown(platforms, results):
    lines = [
        "# Results by workload",
        "",
        (
            "Each number covers one full task. Lower is better. Compare compilers within a row. "
            "[Methods and inputs](../README.md) · [CSV](suite.csv) · [Native samples](sustained.json)"
        ),
        "",
        "## Physical timings",
        "",
        platforms["apple"]
        + " at `-O3`. Each cell gives the median and the middle 50% of ten observations in microseconds. The three-second warm-up is excluded.",
    ]
    for field, title in (("cpu_us", "CPU time"), ("wall_us", "Elapsed time")):
        lines.extend(
            [
                "",
                "### " + title + " in µs",
                "",
                "| Workload | FTFTLC | FTLC | Clang | GCC |",
                "|---|---:|---:|---:|---:|",
            ]
        )
        for task, rows in results["apple"].items():
            values = [
                f"{r[field]:.3f} ({r[field + '_q1']:.3f}–{r[field + '_q3']:.3f})"
                for r in rows
            ]
            lines.append("| " + WORK[task][0] + " | " + " | ".join(values) + " |")
    lines.extend(
        [
            "",
            "## Instructions per task",
            "",
            "Apple Silicon uses median retired instructions. Other targets use dynamic guest instruction counts. FTLC¹ means the original FTLC release on Apple Silicon and the shared exporter baseline on the other targets. The gzip entry uses the sustained worker on Apple and the four guest round trips on other platforms.",
        ]
    )
    for task, (title, unit) in WORK.items():
        lines.extend(
            [
                "",
                "### " + title,
                "",
                unit,
                "",
                "| Platform | FTFTLC | FTLC¹ | Clang | GCC |",
                "|---|---:|---:|---:|---:|",
            ]
        )
        for cpu, title in platforms.items():
            vals = [round(row["instructions"]) for row in results[cpu][task]]
            lines.append(
                "| " + title + " | " + " | ".join(f"{n:,}" for n in vals) + " |"
            )
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if not __debug__:
        raise RuntimeError("Enable assertions")
    platforms, results = collect()
    content = json.dumps(
        {
            "platforms": platforms,
            "work": WORK,
            "labels": TITLES,
            "colors": COLORS,
            "results": results,
        },
        ensure_ascii=False,
        separators=(",", ":"),
    ).replace("<", "\\u003c")
    dashboard = (
        (SOURCE / "dashboard.template.html").read_text().replace("/*DATA*/", content)
    )
    for path, text in [
        (OUT / "suite.csv", csv_data(results)),
        (OUT / "summary.md", markdown(platforms, results)),
        (OUT / "cpu.svg", svg(platforms["apple"], results["apple"])),
        (OUT / "dashboard.html", dashboard),
    ]:
        if args.write:
            path.write_text(text)
        elif path.read_text() != text:
            raise SystemExit(
                f"Outdated {path}. Run python3 benchmarks/suite/report_suite.py --write"
            )
    print("Verified 220 workload comparisons, including 200 native timing samples")


if __name__ == "__main__":
    main()
