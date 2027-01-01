"""Recompute the Windows HTTP comparison directly from the latency histograms."""
from collections import defaultdict
from itertools import permutations
import json
from pathlib import Path
from statistics import median
import sys
import xml.etree.ElementTree as ET

from prepare import ARCHIVES, HERE, sha

CASES = ((1, 1024), (8, 1024), (8, 65536))
SERVERS = {"ftftlc": "FTFTLC x64", "ftlc": "FTLC x64", "stock": "Stock x86"}
COLORS = {"ftftlc": "#00786b", "ftlc": "#aa5218", "stock": "#3157ad"}


def summarize(data):
    assert data["warmup"] == 3 and data["seconds"] == 4 and data["archives"] == ARCHIVES
    assert set(data["servers"]) == set(SERVERS)
    for k, item in data["servers"].items():
        assert item["machine"] == ("x86" if k == "stock" else "x64")
        assert item["info"][0] == "nginx version: nginx/1.31.11"
        assert len(item["sha256"]) == 64 and item["bytes"] > 0
    assert set(data["sources"]) == {
        "build.py", "prepare.py", "modules.txt", "sources.txt", "measure.py", "client.c", "nginx.conf"
    }
    for name, digest in data["sources"].items():
        assert sha(HERE / name) == digest, name
    # This HTTP experiment used the PR #26 drivers. Pin their identities
    # from 23298a1:study/windows/results/compute.json across suite reruns.
    compilers = {
        "ftftlc": "41277b64293cbfb4e4726f17bbb02ea38a0756a72068be7c25336fd0f55b88db",
        "ftlc": "615cca9c5744792ecf2c5fa00f5432965ff235d240d0fbbf1d98393a693185d2",
    }
    code = json.loads((HERE / "code.json").read_text())
    assert code["different_bytes"] == 270
    assert 0 <= code["first_offset"] <= code["last_offset"] < 644176
    for k in ("ftftlc", "ftlc"):
        assert code[k]["sha256"] == data["servers"][k]["sha256"]
        assert code[k]["text_bytes"] == 644176
        assert data["compilers"][k] == compilers[k]
    expected = [
        (*case, label)
        for case in CASES
        for order in permutations(("stock", "ftftlc", "ftlc"))
        for label in order
    ]
    return trial_stats(data, expected)


def trial_stats(data, expected):
    """Read the same histogram and server-time format on Windows and Linux."""
    values = defaultdict(list)
    for row, key in zip(data["results"], expected, strict=True):
        assert key == (row["clients"], row["size"], row["server"])
        elapsed = row["elapsed_ticks"] / row["frequency"]
        assert 4 <= elapsed < 5
        assert 0 < row["cpu_100ns"] <= (elapsed + 0.1) * 1e7
        bins = row["latency_us"]
        assert bins and all(0 <= t <= 100000 and n > 0 for t, n in bins)
        assert all(x[0] < y[0] for x, y in zip(bins, bins[1:]))
        requests = sum(n for t, n in bins)
        cumulative = 0
        for t, n in bins:
            cumulative += n
            if cumulative * 100 >= 95 * requests:
                break
        assert t < 100000
        values[key].append((requests / elapsed, row["cpu_100ns"] / (10 * requests), t, requests))
    result = {}
    for key, samples in values.items():
        rates, cpu, p95, counts = zip(*samples)
        middle = median(rates)
        result[key] = (middle, median(cpu), median(p95), sum(counts),
                       100 * median(abs(x - middle) for x in rates) / middle)
    return result


def chart(rows):
    out = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="546" viewBox="0 0 1000 546" role="img">',
        '<title>NGINX 1.31.11 on Windows loopback. Median HTTP throughput and server CPU per request.</title>',
        '<rect width="1000" height="546" fill="white"/>',
        '<g font-family="Segoe UI,Arial,sans-serif" fill="#162d49" font-size="16">',
        '<text x="20" y="34" font-weight="700" font-size="23">NGINX 1.31.11 on Windows loopback</text>',
        '<text x="20" y="61">Ryzen 9 9950X3D · HTTP/1.1 keep-alive · one server process · median of six trials</text>',
        '<g font-weight="700"><text x="212" y="98">Requests/s · higher is better</text>',
        '<text x="610" y="98">Server CPU µs/request · lower is better</text></g>',
    ]
    for j, case in enumerate(CASES):
        y = 110 + 132 * j
        if j % 2 == 0:
            out.append(f'<rect y="{y}" width="1000" height="132" fill="#f1f5fa"/>')
        out.append(f'<text x="20" y="{y+24}" font-weight="700">{case[1]//1024} KiB · {case[0]} client{"s" if case[0] > 1 else ""}</text>')
        for i, (k, title) in enumerate(SERVERS.items()):
            base = y + 51 + i * 30
            out.append(f'<text x="30" y="{base}">{title}</text>')
            for m, left in enumerate((212, 610)):
                v = rows[(*case, k)][m]
                w = 271 * v / max(rows[(*case, other)][m] for other in SERVERS)
                label = f"{v:,.0f}" if m == 0 else f"{v:.2f}"
                out.append(f'<rect x="{left}" y="{base-13}" width="{w:.2f}" height="15" rx="2" fill="{COLORS[k]}"/>')
                out.append(f'<text x="{left+w+8:.2f}" y="{base}">{label}</text>')
    out += ['<text x="20" y="533" font-size="14">Each chart has its own scale. The official x86 build and the two POSIX x64 builds differ in runtime and modules.</text>', '</g></svg>']
    svg = "\n".join(out) + "\n"
    ET.fromstring(svg)
    return svg


def save(name, value):
    path = HERE / name
    if "--write" in sys.argv:
        path.write_text(value)
    else:
        assert path.read_text() == value, name


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    rows = summarize(json.loads((HERE / "run.json").read_text()))
    save("server.svg", chart(rows))
    table = [
        "# NGINX on Windows · measured rates",
        "",
        "[Method and reproduction](README.md) · [Raw histograms and executable hashes](run.json)",
        "",
        "| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |",
        "|---|---:|---|---:|---:|---:|---:|---:|",
    ]
    for clients, size in CASES:
        for k, title in SERVERS.items():
            rate, cpu, p95, count, mad = rows[clients, size, k]
            table.append(f"| {size//1024} KiB | {clients} | {title} | {rate:,.0f} | {mad:.2f}% | {cpu:.2f} | {p95:.1f} | {count:,} |")
    table += ["", "Rates, server CPU costs and p95 latencies are medians of six four-second trials. MAD is the median absolute deviation of the six rates divided by their median. Counts exclude warmup."]
    save("results.md", "\n".join(table) + "\n")
    print("Verified 54 Windows HTTP samples")
