"""Rebuild the four-compiler report using only committed samples."""

import csv
import hashlib
import io
import json
from pathlib import Path
from statistics import geometric_mean, median
import struct
import subprocess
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
        "Median per complete task in µs. Shorter is better. Each row uses the same scale for both runs."
        if comparison
        else "Median per complete task at -O3. Shorter is better. Each workload and host has its own scale."
    )
    if key == "instructions" and not comparison:
        subtitle = "DynamoRIO estimates on Windows and retired instructions on macOS at -O3. Each workload and host has its own scale."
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
        if i % 2 == 0:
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
    archived = read("windows-extra")
    sources = read("windows")["sources"]
    assert control["binaries"] == {
        "ftftlc": archived["binaries"]["ftftlc"],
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
        assert control["inputs"][name] == sources[name + ".bin"]
        before, now = cpu_us(row["baseline"]), cpu_us(row["ftftlc"])
        lines.append(
            f"* {TITLES[name]} went from {before:.3f} to {now:.3f} µs "
            f"({100 * (now / before - 1):+.2f}% CPU time)."
        )
    return lines + [""]


def windows_bytes(run, trace, labels=COMPILERS, names=COMPUTE):
    assert run["binaries"] == trace["binaries"]
    assert set(run["compilers"]) == set(run["binaries"]) == set(labels)
    assert (
        set(run["results"])
        == set(run["workers"])
        == set(trace["totals"])
        == set(names)
    )
    data = {}
    for n in names:
        assert set(run["results"][n]) == set(trace["totals"][n]) == set(labels)
        lang = run["workers"][n]
        # The controller has one executable per language. Select the
        # corresponding digest for the native ten-interval checks.
        workers = {cc: r[lang] for cc, r in run["binaries"].items()}
        selected = dict(run, binaries=workers)
        data[n] = {}
        for cc in labels:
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


def blend_report(rows):
    path = D.parent / "blend.md"
    marker = "<!-- measured-windows -->"
    before, _, after = path.read_text().split(marker)
    lines = [
        "",
        "Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.",
        "",
        "| Metric | FTFTLC | FTLC | Clang | GCC |",
        "|---|---:|---:|---:|---:|",
    ]
    for name in ("composite", "lookup"):
        for key, unit, fmt in (("cpu_us", "µs", ".5f"), ("instructions", "instructions", ",.0f")):
            cells = [f"{rows[name][cc][key]:{fmt}}" for cc in COMPILERS]
            lines.append(f"| {TITLES[name]}, {unit} | " + " | ".join(cells) + " |")
    lines += [
        "",
        "Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was "
        + ", ".join(
            f"{geometric_mean(r[cc]['cpu_us'] / r['ftftlc']['cpu_us'] for r in rows.values()):.2f}× for {COMPILERS[cc]}"
            for cc in ("ftlc", "clang", "gcc")
        )
        + ". Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.",
        "",
    ]
    save(path, marker.join([before, "\n".join(lines), after]))


def repeat_report(rows):
    repeat = read("repeat")
    assert set(repeat) == {
        name for name, row in rows.items()
        if any(c["cpu_mad_pct"] > 5 for c in row.values())
    }
    check = read("heapsort-check")
    manifest = read("windows")
    assert check["binaries"] == manifest["binaries"]
    assert set(check["results"]) == {"heapsort"}
    assert set(check["results"]["heapsort"]) == set(COMPILERS)
    heap = {cc: native.summarize(check, "heapsort", cc, read("trace")) for cc in COMPILERS}
    detail = "The [extra heapsort check](heapsort-check.json) measured " + ", ".join(
        f"{heap[cc]['cpu_us']:.4f} µs for {title}" for cc, title in COMPILERS.items()
    ) + ". The charts retain the first run."
    if not repeat:
        return [
            "## Windows timing variability",
            "",
            "No workload exceeded the [repeat threshold](../repeat.py) of 5% relative median absolute deviation for any compiler. See the [per-compiler measurements](native.csv).",
            "",
            detail,
            "",
        ]
    lines = [
        "## Windows timing variability",
        "",
        "A [second run](repeat.json) covers every workload where at least one compiler's median absolute deviation exceeded 5% of its median CPU time. All four original executables ran together again using the [same protocol](../repeat.py). The charts and rankings above retain the first run. Each entry gives median CPU time in µs followed by relative median absolute deviation.",
        "",
        "| Workload | Run | FTFTLC | FTLC | Clang | GCC |",
        "|---|---|---:|---:|---:|---:|",
    ]
    for name, item in repeat.items():
        compute = name in COMPUTE
        manifest = read("compute" if compute else "windows")
        traces = read("compute-trace" if compute else "trace")
        worker = manifest["workers"][name] if compute else None
        assert set(item["results"]) == set(item["binaries"]) == set(COMPILERS)
        for cc, digest in item["binaries"].items():
            binary = manifest["binaries"][cc]
            assert digest == (binary[worker] if worker else binary)
        manifest["results"][name] = item["results"]
        if compute:
            again = windows_bytes(manifest, traces)[name]
        else:
            again = {cc: native.summarize(manifest, name, cc, traces) for cc in COMPILERS}
        trials = [("First", rows[name]), ("Repeat", again)]
        for label, row in trials:
            cells = [f"{row[cc]['cpu_us']:.4f} ({row[cc]['cpu_mad_pct']:.2f}%)" for cc in COMPILERS]
            lines.append(f"| {TITLES[name]} | {label} | " + " | ".join(cells) + " |")
    return lines + ["", detail, ""]


def span_chart(rows):
    """Show how the same four-pixel remainder behaves at different lengths."""
    height = 152 + len(rows) * 55
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="900" height="{height}" viewBox="0 0 900 {height}" role="img">',
        '<title>Short RGBA spans on Windows x64, PR #29 and FTFTLC</title>',
        '<rect width="100%" height="100%" fill="white"/>',
        '<g font-family="system-ui,sans-serif" fill="#192d43">',
    ]

    def label(x, y, text, size=15, weight=400, anchor="start"):
        out.append(
            f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" font-weight="{weight}">{text}</text>'
        )

    label(22, 32, "Alpha compositing on short spans", 23, 700)
    label(22, 58, "Ryzen 9 9950X3D · Median process CPU time per call at -O3 · Shorter is faster")
    label(22, 95, "Pixels", 14, 700)
    label(104, 95, "Tail", 14, 700)
    colors = ("#60738a", COLORS[0])
    for i, name in enumerate(("PR #29", "FTFTLC")):
        x = 225 + 125 * i
        out.append(f'<rect x="{x}" y="83" width="17" height="12" fill="{colors[i]}"/>')
        label(x + 24, 95, name, 14, 700)
    label(870, 95, "Time change", 14, 700, "end")
    scale = 445 / max(max(a, b) for _, a, b in rows)
    for i, (n, a, b) in enumerate(rows):
        y = 110 + 55 * i
        if i % 2 == 0:
            out.append(f'<rect x="12" y="{y}" width="876" height="54" fill="#f3f6f9"/>')
        label(22, y + 32, n, 17, 700)
        label(104, y + 32, "4 pixels" if n % 8 else "None")
        for j, value in enumerate((a, b)):
            width = value * scale
            top = y + 9 + j * 21
            out.append(f'<rect x="225" y="{top}" width="{width:.2f}" height="15" fill="{colors[j]}"/>')
            label(round(233 + width), top + 13, f"{value:.2f} ns", 14)
        label(870, y + 32, f"{100 * (b / a - 1):+.2f}%", 16, 700, "end")
    label(22, height - 14, "Tail counts pixels left after 16- and 8-pixel groups. These paired tests are separate from the 15 workloads.", 14)
    result = "\n".join(out + ["</g>", "</svg>", ""])
    ET.fromstring(result)
    return result


def lookup_copies(asm, fixture):
    """Count register copies in the first and bounded probes on the standard input."""
    lines = asm.splitlines()
    copies = [
        "movl %" in prev and ", %" in prev
        for prev, line in zip(lines, lines[1:])
        if "movq " in line and "(%rdi," in line
    ]
    # 32 first probes, then 12 bounded loads and a masked step per query.
    loaded = [bool(i % 4) for i in range(32)]
    assert copies == loaded + [flag and j < 12 for flag in loaded for j in range(13)]
    data, n, ref = fixture
    words = struct.unpack("<4096I", data)
    assert n == 2048
    total = 0
    for i, key in enumerate(words[2048:]):
        slot = (key * 2654435761 & 0xFFFFFFFF) >> 22
        total += loaded[i % 32]
        while words[2 * slot] not in (0, key):
            bounded = slot <= 1023 - 12
            for _ in range(12 if bounded else 1):
                slot = (slot + 1) & 1023
                total += bounded and loaded[i % 32]
                if words[2 * slot] in (0, key):
                    break
        assert words[2 * slot + 1] == struct.unpack_from("<I", ref, 4 * i)[0]
    return total


def blend_control(windows):
    control = read("blend-control")
    labels = ("baseline", "ftftlc")
    cases = {
        "composite": "Composite",
        "lookup": "Lookup, 75% full",
        "lookup-256": "Lookup, 25% full",
        "lookup-896": "Lookup, 87.5% full",
    }
    assert control["binaries"] == {
        "ftftlc": windows["binaries"]["ftftlc"],
        "baseline": "472776546097848fd610081bfe0b565f5eafeb9ad51534594c310c5d035504e0",
    }
    asm = (D.parent / "blend.asm").read_text()
    blend, lookup = asm.split("# FTFTLC PR #29", 1)[0].split("# lookup")
    lookup, narrow = lookup.split("# composite AVX2 loop")
    for reg, step in (("%ymm", 8), ("%xmm", 4)):
        assert narrow.count("vpmaddubsw " + reg) == narrow.count("vpmulhuw " + reg) == 2
        assert narrow.count("vpackuswb " + reg) == 1 and f"addl $0x{step}," in narrow
    assert blend.count("vpackuswb") == 9 and "vpord" not in blend
    assert blend.count("vpmaddubsw") == 18 and blend.count("vpmulhuw") == 18
    assert sum("vpxord " in line and "(" in line for line in blend.splitlines()) == 18
    assert lookup.count("movq (%rdi,") == 64 and lookup.count("shrq $0x20,") == 32
    assert "cmpq $0xf," in blend and "cmpq $0x1f," in narrow
    assert "cmpq $0x3f," in blend and "cmovbq" in blend
    assert lookup.count("cmpl $0x3f3,") == lookup.count("movq 0x60(%rdi,") == 32
    assert "cmpq $0xf," in lookup
    # Four hashes but only one record read before the first store of each batch.
    loads = hashes = shifts = records = stores = 0
    for line in lookup.splitlines():
        loads += "(%r9,%r10)" in line
        hashes += "imull $0x9e3779b1," in line
        shifts += "shrl $0x16," in line
        records += "movq (%rdi," in line
        if "(%rdx,%r10)" in line:
            assert loads == hashes == shifts == (4 if stores % 4 == 0 else 0)
            assert records == 1
            stores += 1
            loads = hashes = shifts = records = 0
            if stores == 32:
                break
    assert stores == 32
    sys.path.insert(0, str(ROOT / "benchmarks/extended"))
    from cases import fixtures

    inputs = fixtures()
    data, n, ref = inputs["lookup"]
    fixture = struct.pack("<II", 9, n) + data + bytes(64)
    assert hashlib.sha256(fixture).hexdigest() == windows["sources"]["lookup.bin"]
    assert hashlib.sha256(ref).hexdigest() == windows["sources"]["lookup.ref"]
    assert lookup_copies(lookup, inputs["lookup"]) == 5482
    for digest in (*windows["binaries"].values(), control["binaries"]["baseline"]):
        assert digest in asm
    assert set(control["results"]) == set(cases)
    assert set(control["trace"]) == set(labels)
    assert set(control["sources"]) == {
        name + ext for name in cases for ext in (".bin", ".ref")
    }
    for label in labels:
        assert set(control["trace"][label]["results"]) == set(cases)
    lines = [
        "## Windows compositing and lookup",
        "",
        "The [merged PR #29](https://github.com/mitgor/ftftlc/commit/484f168) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.",
        "",
        "The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).",
        "",
        "| Workload | PR #29 µs | Current µs | Time change | PR #29 instructions | Current instructions | Count change |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    extra = read("probes")["inputs"]
    # Reference words generated independently from the fixed seed in probes.py.
    refs = {
        "lookup-256": "15e119749bdd18c424440a8aadb81d4eb0138e437a614e760369d06ff41b7aa8",
        "lookup-896": "3b15d585ca08709683ed29fcc45b26d7f4965c1b9bd2e05d3fec1dda65e86817",
    }
    for name, title in cases.items():
        assert set(control["results"][name]) == set(labels)
        if name in ORDER:
            for ext in (".bin", ".ref"):
                path = name + ext
                assert control["sources"][path] == windows["sources"][path]
        else:
            assert control["sources"][name + ".bin"] == extra[name]
            assert control["sources"][name + ".ref"] == refs[name]
        old, new = (
            native.summarize(control, name, cc, control["trace"]) for cc in labels
        )
        a, b = old["cpu_us"], new["cpu_us"]
        x, y = old["instructions"], new["instructions"]
        lines.append(
            f"| {title} | {a:.4f} | {b:.4f} | {100*(b/a-1):+.2f}% | "
            f"{x:,.0f} | {y:,.0f} | {100*(y/x-1):+.2f}% |"
        )
    alias = read("inplace")
    assert set(alias["results"]) == {"composite"}
    assert set(alias["binaries"]) == set(alias["trace"]) == set(labels)
    assert alias["sources"]["inplace.c"] == hashlib.sha256(
        (ROOT / "study/apple_cursor/inplace.c").read_bytes()
    ).hexdigest()
    for path in ("composite.bin", "composite.ref"):
        assert alias["sources"][path] == control["sources"][path]
    lines += [
        "",
        "### Foreground as output",
        "",
        "This [separate comparison](inplace.json) uses the [same alias check as on Apple Silicon](../../apple_cursor/inplace.c) with the original compositing kernel. Each batch restores the input once. After the first call, pixels are opaque and later calls preserve them. These two-worker measurements are excluded from the 15-workload charts.",
        "",
        "| Build | CPU µs | Estimated instructions |",
        "|---|---:|---:|",
    ]
    for label, title in zip(labels, ("PR #29", "FTFTLC")):
        row = native.summarize(alias, "composite", label, alias["trace"])
        lines.append(f"| {title} | {row['cpu_us']:.5f} | {row['instructions']:,.0f} |")
    forward = read("forward")
    assert set(forward["results"]) == {"composite"}
    assert set(forward["binaries"]) == set(forward["trace"]) == set(labels)
    assert forward["sources"]["forward.c"] == hashlib.sha256(
        (D.parent / "forward.c").read_bytes()
    ).hexdigest()
    assert forward["sources"]["composite.bin"] == control["sources"]["composite.bin"]
    # Independent Clang -O0 output for forward.c on the standard input.
    assert forward["sources"]["composite.ref"] == (
        "4e87701d0601767e875e43401543de49169276552e2266ca476e526dfbf6139a"
    )
    lines += [
        "",
        "### Eight-pixel forward overlap",
        "",
        "The [feedback test](../forward.c) places output eight pixels into the background. Each store supplies a later input. The [driver](../inplace.py) checks the result against a scalar recurrence. This [paired run](forward.json) is separate from the 15 workloads.",
        "",
        "| Build | CPU µs | Estimated instructions |",
        "|---|---:|---:|",
    ]
    for label, title in zip(labels, ("PR #29", "FTFTLC")):
        row = native.summarize(forward, "composite", label, forward["trace"])
        lines.append(f"| {title} | {row['cpu_us']:.5f} | {row['instructions']:,.0f} |")
    spans = read("spans")
    assert spans["binaries"] == control["binaries"]
    assert set(spans["results"]) == {f"composite-{n}" for n in (4, 12, 28, 48, 60, 64, 68, 112)}
    lines += [
        "",
        "### Short spans",
        "",
        "The [same native workers](spans.json) process [prefixes of both standard planes](../spans.py). Lengths of 4, 12, 28, 60 and 68 pixels leave four pixels after the wider loops. The other lengths have no such tail. These two-worker runs are separate from the main charts.",
        "",
        "| Pixels | PR #29 ns | FTFTLC ns | CPU time change |",
        "|---:|---:|---:|---:|",
    ]
    # Rebuild both input planes and the output independently of the timed worker.
    planes, count, ref = inputs["composite"]
    assert count == 2048
    span_rows = []
    for name, row in spans["results"].items():
        assert set(row) == set(labels)
        n = int(name.split("-")[1])
        pixels = planes[:4 * n] + planes[4 * count:4 * (count + n)]
        fixture = struct.pack("<II", 6, n) + pixels.ljust(len(planes) + 64, b"\0")
        assert hashlib.sha256(fixture).hexdigest() == spans["sources"][name + ".bin"]
        assert hashlib.sha256(ref[:4 * n]).hexdigest() == spans["sources"][name + ".ref"]
        a, b = (1000 * cpu_us(row[label]) for label in labels)
        span_rows.append((n, a, b))
        lines.append(f"| {n} | {a:.3f} | {b:.3f} | {100*(b/a-1):+.2f}% |")
    save(D / "spans.svg", span_chart(span_rows))
    return lines + [""]


def byte_control():
    control = read("byte-control")
    plain = read("pr16-compute")
    for key in ("cpu", "os", "flags", "smoke", "workers", "sources"):
        assert control[key] == plain[key]
    for key in ("binaries", "compilers"):
        assert control[key]["ftftlc"] == plain[key]["ftftlc"]
    assert control["compilers"]["previous"]["sha256"] == (
        "a65133a877c4599823f2261adb13f9565c9b6bcbb1f490342dff48260878f0ef"
    )
    assert control["binaries"]["previous"] == {
        "c": "14272edfd221bb31e49ecb81ae0c18c46c7529fca6defc8797b4ec6dc9d41c32",
        "cpp": "57088a5b2e0a6cddab55ddf3c19f5aed8bb3648d17178cda493b0fa1383a4d38",
    }
    asm = (D.parent / "packed.asm").read_text()
    for digest in control["binaries"]["previous"].values():
        assert digest in asm
    rows = windows_bytes(control, read("byte-control-trace"), ("previous", "ftftlc"))
    lines = [
        "## Windows byte loops before and after",
        "",
        "The following byte loop, AVX2, Zen 5 and Q8 studies use the [PR #16 measurements](pr16-compute.json) and [traces](pr16-compute-trace.json). The C and C++ workers match the current Windows build byte for byte. The four-compiler tables above use fresh timings and traces.",
        "",
        "In a [separate run](byte-control.json), [PR #15](https://github.com/mitgor/ftftlc/commit/3d0c618) and PR #16 ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.",
        "",
        "| Workload | PR #15 µs | New µs | CPU time change | PR #15 instructions | New instructions |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for name, row in rows.items():
        old, new = row["previous"], row["ftftlc"]
        a, b = old["cpu_us"], new["cpu_us"]
        lines.append(
            f"| {TITLES[name]} | {a:.4f} | {b:.4f} | {100*(b/a-1):+.1f}% | "
            f"{old['instructions']:,.0f} | {new['instructions']:,.0f} |"
        )
    repeat = read("nginx-repeat")
    names = {"nginx_hash", "nginx_escape"}
    assert set(repeat["results"]) == names
    assert repeat["binaries"] == {k: v["c"] for k, v in control["binaries"].items()}
    assert repeat["sources"] == {
        k: v for k, v in control["sources"].items() if Path(k).stem in names
    }
    lines += [
        "",
        "We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.",
        "",
        "| Workload | Run | PR #15 µs | MAD | New µs | MAD | CPU time change |",
        "|---|---|---:|---:|---:|---:|---:|",
    ]
    for name, row in repeat["results"].items():
        assert set(row) == {"previous", "ftftlc"}
        for label, measurements in (
            ("First", control["results"][name]),
            ("Repeat", row),
        ):
            values = []
            for key in ("previous", "ftftlc"):
                record = measurements[key]
                assert record["max_error"] == 0 and len(record["samples"]) == 10
                times = []
                for item in record["samples"]:
                    assert item["cpu_ns"] >= 2e9 and item["repeats"] > 0
                    times.append(item["cpu_ns"] / item["repeats"] / 1000)
                v = median(times)
                values.append((v, 100 * median(abs(t - v) for t in times) / v))
            (a, am), (b, bm) = values
            lines.append(
                f"| {TITLES[name]} | {label} | {a:.4f} | {am:.1f}% | {b:.4f} | {bm:.1f}% | {100*(b/a-1):+.1f}% |"
            )
    return lines + [""]


def avx2_comparison():
    plain = read("pr16-compute")
    standard = windows_bytes(plain, read("pr16-compute-trace"))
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
    for key in ("workers", "os", "cpu", "flags"):
        assert trial[key] == run[key]
    # The archived run predates Pi counter support. Only the controllers
    # can differ. Validate those files against their preserved versions.
    assert trial["sources"].keys() == run["sources"].keys()
    for path, digest in trial["sources"].items():
        if path in ("benchmarks/standard.py", "benchmarks/native10/run.py"):
            assert native.source_digest(ROOT / path, digest) == digest
        else:
            assert run["sources"][path] == digest, path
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
        "In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC retained runtime dispatch to AVX-512 for Q8, Sobel and NGINX escaping. The next comparison enables both widths of VNNI for Clang and GCC. See the [x64 assembly study](../packed.md) for the differences between the loops.",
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


def zen5_comparison():
    run = read("zen5")
    plain = read("pr16-compute")
    names = ("q8", "sobel", "nginx_escape")
    for key in ("sources", "compilers", "os", "cpu"):
        assert run[key] == plain[key]
    assert run["workers"] == {n: plain["workers"][n] for n in names}
    flags = ["-O3", "-march=znver5"]
    assert run["flags"] == dict(
        ftftlc=["-O3"], fallback=["-O3", "-mno-avxvnni"],
        ftlc=["-O3"], clang=flags, gcc=flags,
    )
    for cc in ("ftftlc", "ftlc"):
        assert run["binaries"][cc] == plain["binaries"][cc]
    assert run["binaries"]["fallback"]["cpp"] == read("q8-dispatch")["binaries"]["fallback"]
    for lang in ("c", "cpp"):
        assert len({v[lang] for v in run["binaries"].values()}) == 5
    labels = ("ftftlc", "fallback", "ftlc", "clang", "gcc")
    # The fallback and default binaries were built with the same driver.
    drivers = dict(run["compilers"], fallback=run["compilers"]["ftftlc"])
    rows = windows_bytes(dict(run, compilers=drivers), run, labels, names)
    lines = [
        "## Windows Zen 5 comparison",
        "",
        "In this [separate run](zen5.json), Clang and GCC used `-O3 -march=znver5`. FTFTLC and FTLC used the unmodified plain `-O3` executables. A fifth worker used `-O3 -mno-avxvnni` to force the AVX2 fallback in FTFTLC. The [controller](../zen5.py) rechecked the inputs, driver hashes and output of each worker.",
        "",
        "| Workload | Metric | FTFTLC | FTFTLC AVX2 | FTLC | Clang | GCC |",
        "|---|---|---:|---:|---:|---:|---:|",
    ]
    for n, row in rows.items():
        for key, title, fmt in (
            ("cpu_us", "CPU µs", ".4f"), ("cpu_mad_pct", "MAD %", ".2f"),
            ("instructions", "Instructions", ",.0f"),
        ):
            values = " | ".join(format(row[k][key], fmt) for k in labels)
            lines.append(f"| {TITLES[n]} | {title} | {values} |")
    return lines + [""]


def q8_dispatch():
    plain = read("pr16-compute")
    run = read("q8-dispatch")
    for key in ("sources", "compilers", "os", "cpu"):
        assert run[key] == plain[key]
    flags = [
        "-O3", "-mavx2", "-mbmi2", "-mavxvnni",
        "-mavx512f", "-mavx512bw", "-mavx512vl", "-mavx512vnni",
    ]
    assert run["flags"] == dict(
        ftftlc=["-O3"],
        vex=["-O3", "-mno-avx512f"],
        fallback=["-O3", "-mno-avxvnni"],
        clang=flags,
        gcc=flags,
    )
    assert run["binaries"]["ftftlc"] == plain["binaries"]["ftftlc"]["cpp"]
    assert len(set(run["binaries"].values())) == 5
    assert set(run["results"]) == {"q8"}
    assert (
        set(run["results"]["q8"])
        == set(run["flags"])
        == set(run["totals"])
        == set(run["binaries"])
    )
    asm = (D.parent / "packed.asm").read_text()
    for digest in run["binaries"].values():
        assert digest in asm
    for lang in ("c", "cpp"):
        assert plain["binaries"]["ftftlc"][lang] in asm
    for cc in COMPILERS:
        assert plain["binaries"][cc]["cpp"] in asm
    lines = [
        "## Windows Q8 instruction sets",
        "",
        "An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with the 256-bit AVX-VNNI and AVX2 paths. Clang and GCC could use both AVX-VNNI and AVX-512 VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.",
        "",
        "| Driver | Flags | CPU ns | MAD | Estimated instructions |",
        "|---|---|---:|---:|---:|",
    ]
    for cc in ("ftftlc", "vex", "fallback", "clang", "gcc"):
        pairs = run["totals"][cc]
        count = median((b - a) / 256 for a, b in pairs)
        trace = {
            cc: dict(
                binary=run["binaries"][cc],
                results=dict(q8=dict(totals=pairs, instructions=count)),
            )
        }
        assert run["results"]["q8"][cc]["max_error"] == 0
        row = native.summarize(run, "q8", cc, trace)
        title = "FTFTLC" if cc in ("fallback", "vex") else COMPILERS[cc]
        options = " ".join(run["flags"][cc])
        lines.append(
            f"| {title} | `{options}` | {1000 * row['cpu_us']:.2f} | {row['cpu_mad_pct']:.2f}% | {count:,.0f} |"
        )
    return lines + [""]


def compute_results():
    run = read("compute")
    trace = read("compute-trace")
    assert not run["smoke"] and run["flags"] == ["-O3"]
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest, path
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
        if name == "run.py":
            saved = apple["sources"][name]
            assert native.source_digest(ROOT / path, saved) == saved
        elif name != "standard.py":
            assert apple["sources"][name] == digest, name
    return windows_bytes(run, trace)


def apple_rerun():
    """Check all timed sources and workers against the final compiler rebuild."""
    folder = ROOT / "study/apple_neon"

    def load(filename):
        return json.loads((folder / (filename + ".json")).read_text())

    ten, five, check = load("ten"), load("five"), load("rebuild")
    baseline = json.loads((ROOT / "benchmarks/apple/performance.json").read_text())
    assert check["smoke"] and not ten["smoke"] and not five["smoke"]
    assert check["cpu"] == ten["cpu"] == five["cpu"] == "Apple M4 Max"
    assert check["os"] == ten["os"] == five["os"]
    assert check["flags"] == ten["flags"] == five["flags"] == ["-O3"]
    assert check["workers"] == ten["workers"] | five["workers"] == baseline["workers"]
    assert set(ten["workers"]) == set(ORDER)
    assert set(five["workers"]) == set(COMPUTE)
    assert check["sources"] == ten["sources"] | five["sources"]
    for path, digest in check["sources"].items():
        assert baseline["sources"][path] == digest, path
        if path.startswith("benchmarks/"):
            assert native.source_digest(ROOT / path, digest) == digest, path
    assert check["compilers"]["ftftlc"] == five["compilers"]["ftftlc"]
    assert ten["compilers"]["ftftlc"] == five["compilers"]["previous"]
    for cc in ("ftlc", "clang", "gcc"):
        assert ten["compilers"][cc] == five["compilers"][cc]
    assert (
        check["binaries"]["ftftlc"]
        == ten["binaries"]["ftftlc"] | five["binaries"]["ftftlc"]
    )
    assert (
        baseline["binaries"]["ftftlc"]["native"] == ten["binaries"]["ftftlc"]["native"]
    )
    asm = (folder / "loops.asm").read_text()
    for cc in ("ftftlc", "previous", "clang", "gcc"):
        for lang in ("c", "cpp"):
            assert five["binaries"][cc][lang] in asm
    assert set(check["results"]) == set(check["workers"])
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in check["results"].values())
    data = {}
    controls = []
    for run, names in ((ten, ORDER), (five, COMPUTE)):
        labels = set(COMPILERS) | ({"previous"} if run is five else set())
        assert set(run["compilers"]) == set(run["binaries"]) == labels
        assert set(run["results"]) == set(names)
        for key, digest in run["sources"].items():
            assert check["sources"][key] == digest
        for name in names:
            assert set(run["results"][name]) == labels
            assert len(
                {run["binaries"][cc][run["workers"][name]] for cc in labels}
            ) == len(labels)
            for item in run["results"][name].values():
                assert name == "fluid" or item["max_error"] == 0
                assert all(
                    0 <= r["p_instructions"] <= r["instructions"]
                    for r in item["samples"]
                )
            row = {cc: native.summarize(run, name, cc) for cc in COMPILERS}
            data[name] = row
            if run is five:
                old = native.summarize(run, name, "previous")
                new = row["ftftlc"]
                change = 100 * (new["cpu_us"] / old["cpu_us"] - 1)
                controls.append(
                    f"| {TITLES[name]} | {old['cpu_us']:.4f} | {new['cpu_us']:.4f} | {change:+.2f}% | {old['cycles']:,.0f} | {new['cycles']:,.0f} | {old['instructions']:,.0f} | {new['instructions']:,.0f} |"
                )
    pairs = load("pairs")
    assert len(pairs["pairs"]) == 10
    for ext in (".bin", ".ref"):
        path = "build/standard/fixtures/q8" + ext
        assert pairs["sources"][path] == five["sources"][path]
    labels = ["ftftlc", "previous"]
    for cc in labels:
        assert pairs["binaries"][cc] == five["binaries"][cc]["cpp"]
    for i, pair in enumerate(pairs["pairs"]):
        assert list(pair) == (labels[::-1] if i % 2 else labels)
        for sample in pair.values():
            assert sample["repeats"] > 0 and sample["cpu_ns"] >= 2e9
            assert 0 <= sample["p_instructions"] <= sample["instructions"]
            assert sample["cycles"] > 0 and sample["wall_ns"] > 0
    controls += [
        "",
        "In a [separate alternating Q8 test](../../apple_neon/pairs.json), the previous and new binaries took turns. The following savings use the median of the ten within-pair changes.",
        "",
    ]
    for metric, title in (("cycles", "Cycles"), ("cpu_ns", "CPU time")):
        changes = []
        for pair in pairs["pairs"]:
            now, before = (pair[k] for k in labels)
            ratio = (now[metric] / now["repeats"]) / (
                before[metric] / before["repeats"]
            )
            changes.append(100 * (1 - ratio))
        controls.append(
            f"* {title} fell in {sum(c > 0 for c in changes)} of 10 pairs. Median savings were {median(changes):.2f}%."
        )
    return data, controls


def apple_release():
    subprocess.run([sys.executable, ROOT / "study/apple_packed/verify.py"], check=True)
    subprocess.run([sys.executable, ROOT / "study/apple_pair/verify.py"], check=True)
    subprocess.run([sys.executable, ROOT / "study/apple_release/verify.py"], check=True)
    subprocess.run([sys.executable, ROOT / "study/apple_compress/verify.py"], check=True)
    folder = ROOT / "study/apple_extended"
    for options in ([], ["--groups"], ["--wide"], ["--cursor"], ["--runs"], ["--spans"], ["--adaptive"]):
        for script in ("chart.py", "verify.py"):
            subprocess.run([sys.executable, folder / script, *options], check=True)
    run = json.loads((ROOT / "study/apple_adaptive/run.json").read_text())
    rows, comparisons = {}, []
    for name in [*ORDER, *COMPUTE]:
        rows[name] = {cc: native.summarize(run, name, cc) for cc in COMPILERS}
        old = native.summarize(run, name, "previous")
        new = rows[name]["ftftlc"]
        change = 100 * (new["cpu_us"] / old["cpu_us"] - 1)
        comparisons.append(
            f"| {TITLES[name]} | {old['cpu_us']:.4f} | {new['cpu_us']:.4f} | {change:+.2f}% | "
            f"{old['cycles']:,.0f} | {new['cycles']:,.0f} | {old['instructions']:,.0f} | {new['instructions']:,.0f} |"
        )
    return rows, comparisons


def main():
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    subprocess.run([sys.executable, ROOT / "study/windows/nginx/report.py"], check=True)
    subprocess.run([sys.executable, ROOT / "study/windows/nginx/x64/results.py"], check=True)
    archived = native.read("apple")["sources"]
    sources = dict(archived)
    # The Pi port added optional PMU support to the host controller.
    sources["run.py"] = hashlib.sha256(
        (ROOT / "benchmarks/native10/run.py").read_bytes()
    ).hexdigest()
    for path in [
        "native10/worker.c",
        "native10/run.py",
        "native10/fluid.c",
        "extended/operations.c",
        "suite/kernels.c",
    ]:
        f = ROOT / "benchmarks" / path
        assert native.source_digest(f, archived[f.name]) == archived[f.name], path
    data = {}
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    compute = compute_results()
    windows = read("windows")
    traces = read("trace")
    assert set(traces) == set(COMPILERS)
    for record in traces.values():
        assert set(record["results"]) == set(ORDER)
    assert (
        not windows["smoke"]
        and not windows["serial"]
        and native.HOSTS["windows"] in windows["cpu"]
    )
    assert windows["sources"] == sources and set(windows["results"]) == set(
        ORDER
    ) == set(native.NAMES)
    assert set(windows["versions"]) == set(windows["binaries"]) == set(COMPILERS)
    assert len(set(windows["binaries"].values())) == 4
    # Require the final Windows rebuild to reproduce all three timed workers.
    check = read("rebuild")
    assert check["smoke"] and check["flags"] == ["-O3"]
    five = read("compute")
    archived_five = read("pr16-compute")
    for key in ("sources", "workers", "flags"):
        assert five[key] == archived_five[key]
    assert five["binaries"]["ftftlc"] == archived_five["binaries"]["ftftlc"]
    assert windows["versions"] == {
        cc: five["compilers"][cc]["version"] for cc in COMPILERS
    }
    assert check["compilers"]["ftftlc"] == five["compilers"]["ftftlc"]
    assert check["binaries"]["ftftlc"] == dict(
        five["binaries"]["ftftlc"], native=windows["binaries"]["ftftlc"]
    )
    for path, digest in five["sources"].items():
        assert check["sources"][path] == digest
    by_name = {Path(p).name: v for p, v in check["sources"].items()}
    assert all(by_name[name] == digest for name, digest in sources.items())
    assert set(check["results"]) == set(ORDER) | set(COMPUTE)
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in check["results"].values())
    sync = read("arm-sync")
    integrated = read("integrated")
    for key in ("cpu", "os", "flags", "smoke", "workers", "sources"):
        assert integrated[key] == check[key], key
    assert set(integrated["results"]) == set(check["results"])
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in integrated["results"].values())
    # PR #28 changed only the native worker between PR #26 and PR #29.
    assert integrated["binaries"]["ftftlc"] == dict(
        sync["binaries"]["ftftlc"],
        native="ecd517b24450c7a0f6dfcb99ab190e5e7ce286c88f7ec07777efc98484af65cf",
    )
    old = read("blend-control")["binaries"]["baseline"]
    assert sync["compilers"]["ftftlc"]["sha256"] == (
        "4cfa1c9c9156394df4cf34c3e590f1661719e6952164119a3addfd52bccc6fa7"
    )
    assert sync["smoke"] and sync["flags"] == check["flags"]
    assert sync["sources"] == check["sources"] and sync["workers"] == check["workers"]
    assert sync["binaries"]["ftftlc"] == dict(check["binaries"]["ftftlc"], native=old)
    assert set(sync["results"]) == set(check["results"])
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in sync["results"].values())
    # The 0.4.0 native worker predates the paired record pass.
    release = read("release")
    mac = read("release-macos")
    for manifest in (release, mac):
        assert manifest["smoke"] and manifest["flags"] == ["-O3"]
        assert manifest["workers"] == check["workers"]
        assert manifest["compilers"]["ftftlc"]["version"].startswith("ftftlc 0.5.9-ftftlc.4 ")
        assert set(manifest["results"]) == set(ORDER) | set(COMPUTE)
        assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in manifest["results"].values())
    assert old != windows["binaries"]["ftftlc"]
    assert release["binaries"]["ftftlc"] == dict(
        check["binaries"]["ftftlc"], native="58cee29a4334db63b11e1bfe028ec44247c0cb68a985c6516d1880bc66434b08"
    )
    assert release["sources"] == check["sources"]
    groups = json.loads((ROOT / "study/apple_groups/rebuild.json").read_text())
    # The C++ worker also includes the Q8 scheduling change from 5fef5f6.
    assert mac["binaries"]["ftftlc"] == dict(
        groups["binaries"]["ftftlc"], cpp="4201a304607843c93fabe0aa62b51cf8f181dd44bf8bbd8da2140f57eb388e2b"
    )
    data["windows"] = {}
    for name in ORDER:
        assert set(windows["results"][name]) == set(COMPILERS)
        data["windows"][name] = {
            cc: native.summarize(windows, name, cc, traces) for cc in COMPILERS
        }
    data["windows"].update(compute)
    blend_report(data["windows"])
    _, historical = apple_rerun()
    data["apple"], controls = apple_release()
    header = True
    for host in HOSTS:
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
        "[Windows study](../README.md) · [NGINX x64 on Windows and WSL](../nginx/x64/README.md) · [Stock x86 comparison](../nginx/README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_adaptive/run.json) · [Windows instruction traces](trace.json)",
        "",
        "All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/9fbcaeea03b2f539461bd1cda109d82a68e36100). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #29](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.",
        "",
        "The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/7c8d1788d37cc57a8aafce2132cd95cf3cd786bc). All 15 Apple tasks ran alongside the PR #28 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_adaptive/README.md) includes the raw batches, timing including migrations, and the control build.",
        "",
        "[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_adaptive/results.md) · [Final Apple rebuild](../../apple_adaptive/rebuild.json)",
        "",
        "The [0.4.0 Windows smoke build](release.json) matches both current application workers. The [PR #29 smoke run](arm-sync.json) reproduced the PR #28 native control. Both application workers also match [PR #26](integrated.json). The [macOS release build](release-macos.json) remains the control for the [earlier Apple run](../../apple_wide/results.md). Smoke timings are excluded.",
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
    lines += blend_control(windows)
    lines += repeat_report(data["windows"])
    lines += [
        "## Apple compiler change",
        "",
        "The PR #28 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_adaptive/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.",
        "",
        "| Workload | PR #28 µs | New µs | Change | PR #28 cycles | New cycles | PR #28 instructions | New instructions |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
        *controls,
        "",
        "## Earlier Apple comparison with PR #6",
        "",
        "[PR #7 assembly study](../../apple_neon/README.md) · [Five workloads](../../apple_neon/five.json) · [Earlier rebuild](../../apple_neon/rebuild.json)",
        "",
        "These five M4 Max workloads ran alongside the FTFTLC build from PR #6. Both columns use the same inputs and batch protocol. Negative percentages indicate lower process CPU time. The ten original workloads have identical FTFTLC executables across the two builds.",
        "",
        "| Workload | Prior µs | New µs | Change | Prior cycles | New cycles | Prior instructions | New instructions |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
        *historical,
        "",
    ]
    lines += byte_control()
    lines += avx2_comparison()
    lines += zen5_comparison()
    lines += q8_dispatch()
    lines += windows_control()
    extra = read("windows-extra")
    # Pin the separate 0.2 sensitivity study to its original executables.
    assert extra["binaries"] == {
        "ftftlc": "df606992d8513395eead47d74e9ead4e07c5c6629e432edee666da4f7c45d0a7",
        "ftlc": "e4c45520708c52d5ea6c7422a77e5e132e09258f328932f3a19bcf162aa1df29",
        "clang": "a9facc597578364421c2f8f9918dbac4e657a0a63ba93109a091b1812370029e",
        "gcc": "c3ecd700b93621a621f50b5ae6144df2f2d4540ff79faaebd1ac54e939dfa1b0",
    }
    assert extra["binaries"]["ftftlc"] == read("control")["binaries"]["ftftlc"]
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
        "These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. These data use the original archived executables. The release comparison above uses fresh builds.",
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
        "Verified release workers, timing repeats, 120 native results, 15 Apple controls, 5 historical Apple controls, 14 Windows byte controls, 40 AVX2 results, 5 Q8 dispatch results, 15 Zen 5 results, 8 Windows blend and lookup controls, 2 in-place controls, 2 forward overlap controls, Windows instruction estimates, 4 controls and 48 additional measurements."
    )


if __name__ == "__main__":
    main()
