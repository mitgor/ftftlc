"""Rebuild the four-compiler report using only committed samples."""

import csv
import hashlib
import io
import json
from pathlib import Path
from statistics import median
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
D = ROOT / "study/windows/results"
sys.path.insert(0, str(ROOT / "benchmarks/native10"))
import report as native

COMPILERS = {"ftftlc": "FTFTLC", "ftlc": "FTLC", "clang": "Clang", "gcc": "GCC"}
COLORS = ["#00786b", "#af5a1b", "#365bbc", "#874e91"]
HOSTS = {"windows": "Windows · Ryzen 9 9950X3D", "apple": "macOS · Apple M4 Max"}
TITLES = dict(zip(native.NAMES, native.TITLES))
ORDER = "heapsort fir fluid structural lookup decimal histogram gzip composite varints".split()


COMPUTE = {
    "q8": "Q8 dot",
    "sobel": "Sobel",
    "sad": "Block SAD",
    "nginx_hash": "NGINX hash",
    "nginx_escape": "NGINX escape",
}
TITLES.update(COMPUTE)


def read(name):
    return json.loads((D / (name + ".json")).read_text())


def save(path, text):
    if "--write" in sys.argv:
        path.write_text(text, encoding="utf-8", newline="\n")
    else:
        assert path.read_text(encoding="utf-8") == text, path


def chart(data, key, title, *, comparison=False):
    tasks = list(COMPUTE) if comparison else [*ORDER, *COMPUTE]
    hosts = (
        {"plain": "All compilers at -O3", "avx2": "Clang and GCC at -O3 -mavx2 -mbmi2"}
        if comparison
        else HOSTS
    )
    subtitle = (
        "Median per batch in µs. Shorter is better. Each row uses the same scale for both runs."
        if comparison
        else "Median per complete task at -O3. Shorter is better. Each workload and host has its own scale."
    )
    width, height = 1080, 156 + 86 * len(tasks)
    svg = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" role="img">',
        (
            f"<title>{title}</title>"
            if comparison
            else f"<title>{title} on Windows and macOS</title>"
        ),
        f'<rect width="{width}" height="{height}" fill="white"/>',
        '<g font-family="system-ui,sans-serif" fill="#192d43">',
    ]

    def label(x, y, t, size=14, weight=400):
        svg.append(
            f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}">{t}</text>'
        )

    label(18, 34, title, 24, 700)
    label(
        18,
        59,
        subtitle,
    )
    for j, c in enumerate(COMPILERS.values()):
        x = 18 + 149 * j
        svg.append(f'<rect x="{x}" y="77" width="17" height="11" fill="{COLORS[j]}"/>')
        label(x + 24, 88, c, 15, 600)
    for x, host in zip((148, 620), hosts.values()):
        label(x, 122, host, 17, 650)
    for i, name in enumerate(tasks):
        y = 134 + 86 * i
        if not i % 2:
            svg.append(
                f'<rect x="0" y="{y}" width="{width}" height="86" fill="#f1f5f9"/>'
            )
        label(18, y + 47, TITLES[name], 16, 600)
        row_max = max(data[h][name][cc][key] for h in hosts for cc in COMPILERS)
        for x, host in zip((148, 620), hosts):
            vals = [data[host][name][cc][key] for cc in COMPILERS]
            for j, v in enumerate(vals):
                top = y + 9 + 18 * j
                length = 325 * v / (row_max if comparison else max(vals))
                svg.append(
                    f'<rect x="{x}" y="{top}" width="{length:.2f}" height="12" rx="2" fill="{COLORS[j]}"/>'
                )
                label(
                    round(x + length + 6, 2),
                    top + 11,
                    (
                        f"{v:.4f}"
                        if key == "cpu_us" and name in COMPUTE
                        else f"{v:.3f}" if key == "cpu_us" else f"{v:,.0f}"
                    ),
                    13,
                    700 if j == 0 else 400,
                )
    result = "\n".join(svg + ["</g>", "</svg>", ""])
    ET.fromstring(result)
    return result


def table(rows, fmt):
    lines = ["| Workload | FTFTLC | FTLC | Clang | GCC |", "|---|---:|---:|---:|---:|"]
    for name, row in rows.items():
        fmt_row = ".4f" if fmt == ".3f" and name in COMPUTE else fmt
        vals = [row[cc] for cc in COMPILERS]
        cells = [
            f"**{v:{fmt_row}}**" if v == min(vals) else f"{v:{fmt_row}}" for v in vals
        ]
        lines.append("| " + " | ".join([TITLES.get(name, name), *cells]) + " |")
    return lines


def cpu_us(item):
    samples = item["samples"]
    assert item["max_error"] == 0 and len(samples) == 10
    assert all(s["cpu_ns"] >= 2e9 and s["repeats"] > 0 for s in samples)
    return median(s["cpu_ns"] / s["repeats"] for s in samples) / 1000


def windows_control():
    control = read("control")
    current = read("windows")
    assert control["binaries"] == {
        "ftftlc": current["binaries"]["ftftlc"],
        "baseline": "968d23c3879286ae6286ebbdaffe48fd4162c31739e59faf3d4abfc1b15be3dc",
    }
    assert set(control["results"]) == set(control["inputs"]) == {"lookup", "decimal"}
    lines = [
        "## Windows compiler change",
        "",
        "In a [separate two-process run](control.json), the pre-0.2 and 0.2 FTFTLC workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.",
        "",
    ]
    for name, row in control["results"].items():
        assert control["inputs"][name] == current["sources"][name + ".bin"]
        before, now = cpu_us(row["baseline"]), cpu_us(row["ftftlc"])
        lines.append(
            f"* {TITLES[name]} went from {before:.3f} to {now:.3f} µs "
            f"({100 * (now / before - 1):+.2f}% CPU time)."
        )
    return lines + [""]


def windows_bytes(run, trace):
    assert run["binaries"] == trace["binaries"]
    assert set(run["compilers"]) == set(run["binaries"]) == set(COMPILERS)
    assert (
        set(run["results"])
        == set(run["workers"])
        == set(trace["totals"])
        == set(COMPUTE)
    )
    data = {}
    for n in COMPUTE:
        assert set(run["results"][n]) == set(trace["totals"][n]) == set(COMPILERS)
        lang = run["workers"][n]
        # The controller has one executable per language. Select the
        # corresponding digest for the native ten-interval checks.
        workers = {cc: r[lang] for cc, r in run["binaries"].items()}
        selected = dict(run, binaries=workers)
        data[n] = {}
        for cc in COMPILERS:
            pairs = trace["totals"][n][cc]
            assert len(pairs) == 3 and all(b > a > 0 for a, b in pairs)
            estimate = median((b - a) / 256 for a, b in pairs)
            counter = {
                cc: {
                    "binary": trace["binaries"][cc][lang],
                    "results": {n: {"totals": pairs, "instructions": estimate}},
                }
            }
            data[n][cc] = native.summarize(selected, n, cc, counter)
    return data


def avx2_comparison(standard):
    plain = read("compute")
    run = read("avx2")
    for key in ("sources", "compilers", "workers", "os", "cpu"):
        assert run[key] == plain[key]
    for cc in COMPILERS:
        rebuild = cc in ("clang", "gcc")
        assert run["flags"][cc] == (["-O3", "-mavx2", "-mbmi2"] if rebuild else ["-O3"])
        for lang in ("c", "cpp"):
            assert (run["binaries"][cc][lang] != plain["binaries"][cc][lang]) == rebuild
    # The first AVX2 trial motivated combining the four reductions.
    trial = read("avx2-unbatched")
    for key in ("sources", "workers", "os", "cpu", "flags"):
        assert trial[key] == run[key]
    for cc in ("ftlc", "clang", "gcc"):
        assert trial["compilers"][cc] == run["compilers"][cc]
    windows_bytes(trial, trial)
    data = windows_bytes(run, run)
    save(
        D / "avx2.svg",
        chart(
            {"plain": standard, "avx2": data},
            "cpu_us",
            "Windows x64 · Ryzen 9 9950X3D · Process CPU time",
            comparison=True,
        ),
    )
    lines = [
        "## Windows AVX2 comparison",
        "",
        "![Default and AVX2 timings on Windows](avx2.svg)",
        "",
        "In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). See the [x64 assembly study](../bytes.md) for the differences between the loops.",
        "",
    ]
    for key, label, fmt in (
        ("cpu_us", "Median CPU time in µs", ".4f"),
        ("cpu_mad_pct", "Median absolute deviation as a percentage of CPU time", ".2f"),
        ("instructions", "Estimated dynamic instructions", ",.0f"),
    ):
        rows = {n: {cc: r[key] for cc, r in row.items()} for n, row in data.items()}
        lines += ["### " + label, "", *table(rows, fmt), ""]
    return lines


def compute_results():
    run = read("compute")
    trace = read("compute-trace")
    assert not run["smoke"] and run["flags"] == ["-O3"]
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert (
                hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest
            ), path
    sys.path.insert(0, str(ROOT / "benchmarks/compute"))
    from fixtures import fixtures

    for n, lang, data, ref in fixtures():
        assert run["workers"][n] == lang
        for suffix, blob in [(".bin", data), (".ref", ref)]:
            key = "build/standard/fixtures/" + n + suffix
            assert hashlib.sha256(blob).hexdigest() == run["sources"][key]
    apple = json.loads((ROOT / "benchmarks/compute/results/blocks.json").read_text())
    assert (
        apple["hardware_counters"] and not apple["smoke"] and apple["flags"] == ["-O3"]
    )
    assert set(apple["results"]) == set(COMPUTE)
    for path, digest in run["sources"].items():
        name = Path(path).name
        if name != "standard.py":
            assert apple["sources"][name] == digest, name
    return {
        "windows": windows_bytes(run, trace),
        "apple": {
            n: {cc: native.summarize(apple, n, cc) for cc in COMPILERS} for n in COMPUTE
        },
    }


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    sources = native.read("apple")["sources"]
    for path in [
        "native10/worker.c",
        "native10/run.py",
        "native10/fluid.c",
        "extended/operations.c",
        "suite/kernels.c",
    ]:
        f = ROOT / "benchmarks" / path
        assert hashlib.sha256(f.read_bytes()).hexdigest() == sources[f.name], path
    data = {}
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    compute = compute_results()
    header = True
    for host in HOSTS:
        run = read(host)
        traces = read("trace") if host == "windows" else None
        if traces:
            assert set(traces) == set(COMPILERS)
            for record in traces.values():
                assert set(record["results"]) == set(ORDER)
        assert (
            not run["smoke"] and not run["serial"] and native.HOSTS[host] in run["cpu"]
        )
        assert run["sources"] == sources and set(run["results"]) == set(ORDER) == set(
            native.NAMES
        )
        assert set(run["versions"]) == set(run["binaries"]) == set(COMPILERS)
        assert len(set(run["binaries"].values())) == 4
        data[host] = {}
        for name in ORDER:
            assert set(run["results"][name]) == set(COMPILERS)
            data[host][name] = {}
            for cc in COMPILERS:
                r = native.summarize(run, name, cc, traces)
                data[host][name][cc] = r
        data[host].update(compute[host])
        for name, row in data[host].items():
            for cc, r in row.items():
                if header:
                    writer.writerow(["host", "task", "compiler", *r])
                    header = False
                writer.writerow(
                    [
                        host,
                        name,
                        cc,
                        *["" if v is None else round(v, 5) for v in r.values()],
                    ]
                )
    save(D / "native.csv", buf.getvalue())
    lines = [
        "# Four compilers on two native hosts",
        "",
        "[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](apple.json) · [Windows instruction traces](trace.json)",
        "",
        "The first ten tasks use the original worker. The five additional tasks use separate C and C++ workers. The Mac was heavily loaded for those five. Q8 ran on efficiency cores and SAD ran mostly on them. Compare compilers within each row. The [Apple study](../../../benchmarks/compute/blocks.md) includes an earlier trial on performance cores.",
        "",
        "[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Apple compute samples](../../../benchmarks/compute/results/blocks.json)",
        "",
        "Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.",
    ]
    for key, title, fmt in [
        ("cpu_us", "Process CPU time in µs", ".3f"),
        ("instructions", "Dynamic instructions", ",.0f"),
        ("cycles", "Process cycles and Windows cycle units", ",.0f"),
    ]:
        lines += ["", "## " + title, ""]
        if key != "cycles":
            save(D / (key + ".svg"), chart(data, key, title))
            lines += [f"![{title}](./{key}.svg)", ""]
        if key == "instructions":
            lines += [
                "Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.",
                "",
            ]
        if key == "cycles":
            lines += [
                "Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.",
                "",
            ]
        for host, label in HOSTS.items():
            rows = {
                n: {cc: r[key] for cc, r in row.items()}
                for n, row in data[host].items()
            }
            lines += ["### " + label, "", *table(rows, fmt), ""]
            if key == "cpu_us":
                marker = f"<!-- {host}-native -->"
                root = ROOT / "readme.md"
                before, _, after = root.read_text().split(marker)
                save(
                    root,
                    marker.join(
                        [before, "\n" + "\n".join(table(rows, fmt)) + "\n", after]
                    ),
                )
    lines += avx2_comparison(compute["windows"])
    lines += windows_control()
    extra = read("windows-extra")
    # Pin the separate 0.2 sensitivity study to its original executables.
    assert extra["binaries"] == {
        "ftftlc": "df606992d8513395eead47d74e9ead4e07c5c6629e432edee666da4f7c45d0a7",
        "ftlc": "e4c45520708c52d5ea6c7422a77e5e132e09258f328932f3a19bcf162aa1df29",
        "clang": "a9facc597578364421c2f8f9918dbac4e657a0a63ba93109a091b1812370029e",
        "gcc": "c3ecd700b93621a621f50b5ae6144df2f2d4540ff79faaebd1ac54e939dfa1b0",
    }
    assert extra["binaries"]["ftftlc"] == read("windows")["binaries"]["ftftlc"]
    assert (
        extra["inputs"]
        == json.loads((ROOT / "study/cycles/results/windows-extra.json").read_text())[
            "inputs"
        ]
    )
    assert set(extra["results"]) == set(extra["inputs"])
    other = read("probes")
    assert other["binaries"] == extra["binaries"]
    assert (
        set(other["inputs"])
        == set(other["results"])
        == {
            "heap-2816",
            "heap-2817",
            "heap-1536",
            "heap-1537",
            "lookup-256",
            "lookup-896",
            "structural-shuffled",
            "structural-grouped",
        }
    )
    extra["results"].update(other["results"])
    costs = {}
    for name, rows in extra["results"].items():
        costs[name] = {}
        assert set(rows) == set(COMPILERS)
        for cc, item in rows.items():
            costs[name][cc] = cpu_us(item)
    lines += [
        "## Additional Windows inputs",
        "",
        "These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. The FTFTLC ten-task executable is byte-identical across the two studies. The Clang executable changed.",
        "",
        "[Order and size checks](windows-extra.json) and [distribution and threshold checks](probes.json) use the same executables. Values are median CPU µs. The 1,024-element check uses a different array from the main heapsort row. Lookup suffixes count occupied slots out of 1,024.",
        "",
        *table(costs, ".3f"),
    ]
    heap = read("heap-trace")
    assert heap["binaries"] == extra["binaries"]
    assert set(heap["totals"]) == {n for n in costs if n.startswith("heap-")}
    counts = {}
    for name in sorted(heap["totals"]):
        records = heap["totals"][name]
        assert set(records) == set(COMPILERS)
        counts[name] = {}
        for cc, pairs in records.items():
            assert len(pairs) == 3 and all(b > a > 0 for a, b in pairs)
            counts[name][cc] = median((b - a) / 256 for a, b in pairs)
    lines += [
        "",
        "### Additional heapsort instructions",
        "",
        "Estimated dynamic instructions per sort from [three paired traces](heap-trace.json) of each timed executable. The numeric suffix is the array length.",
        "",
        *table(counts, ",.0f"),
    ]
    save(D / "summary.md", "\n".join(lines) + "\n")
    print(
        "Verified 120 native results, 40 AVX2 results, 124 Windows instruction estimates, 4 controls and 48 additional measurements."
    )


if __name__ == "__main__":
    main()
