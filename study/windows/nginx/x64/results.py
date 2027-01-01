"""Recompute the Windows, WSL 2 and native Linux x64 HTTP results."""
from itertools import permutations
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent))
from prepare import sha, ARCHIVES
from report import CASES, trial_stats

HOSTS = {
    "windows": ("Windows 11", "Clang (Win32)"),
    "wsl": ("Ubuntu on WSL 2", "GCC (Linux)"),
    "xeon": ("Native Linux", "GCC (Xeon)"),
}
LABELS = {"ftftlc": "FTFTLC", "ftlc": "FTLC", "native": "Reference"}
COLORS = {"ftftlc": "#00786b", "ftlc": "#aa5218", "native": "#3157ad"}


def load(host):
    data = json.loads((ROOT / (host + ".json")).read_text())
    assert data["archive"] == ARCHIVES["nginx.tar.gz"]
    assert data["seconds"] == 4 and data["warmup"] == 3
    systems = {"windows": "Windows", "wsl": "microsoft-standard-WSL2", "xeon": "Linux"}
    assert systems[host] in data["os"]
    assert ("X5675" if host == "xeon" else "9950X3D") in data["cpu"]
    assert len(data["client"]) == 64
    assert set(data["sources"]) == {
        "build.py", "nginx.conf", "modules.txt", "sources.txt",
        "x64/build_servers.py", "x64/run.py", "client.c" if host == "windows" else "x64/linux.c",
    }
    for path, digest in data["sources"].items():
        assert sha(ROOT.parent / path) == digest, (host, path)
    names = ["native"] if host == "xeon" else list(LABELS)
    assert list(data["servers"]) == names
    for name in names:
        server = data["servers"][name]
        assert server["info"][0] == "nginx version: nginx/1.31.11"
        assert len(server["sha256"]) == 64 and server["bytes"] > 0
    orders = [names] * 6 if host == "xeon" else list(permutations(names))
    expected = [(*case, k) for case in CASES for order in orders for k in order]
    first = trial_stats(data, expected)
    if host == "xeon":
        return first, []
    repeat = json.loads((ROOT / (host + "-repeat.json")).read_text())
    second = trial_stats(repeat, expected)
    samples = repeat.pop("results")
    original = data.pop("results")
    assert data == repeat, "Server, client or configuration changed between rounds"
    identities = json.loads((ROOT / "rebuild.json").read_text())[host]
    for name in names:
        ref = identities["servers"][name]
        assert ref["timed"] == data["servers"][name]["sha256"]
        if host == "windows" and name == "native":
            assert ref["text_sha256"] == ref["rebuilt_text_sha256"]
        else:
            assert ref["timed"] == ref["rebuilt"]
    combined = trial_stats({"results": original + samples}, expected * 2)
    return combined, [first, second]


def save(name, value):
    path = ROOT / name
    if "--write" in sys.argv:
        path.write_text(value)
    else:
        assert path.read_text() == value, path


def render():
    lines = [
        "# NGINX 1.31.11 · x64 loopback",
        "",
        "[Method and limitations](README.md) · [Chart](servers.svg)",
    ]
    svg = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="1004" viewBox="0 0 1080 1004" role="img">',
        '<title>NGINX throughput and server CPU cost on the same Ryzen 9 9950X3D</title>',
        '<rect width="1080" height="1004" fill="white"/>',
        '<g font-family="Segoe UI,Arial,sans-serif" fill="#162d49" font-size="16">',
        '<text x="24" y="36" font-weight="700" font-size="25">NGINX 1.31.11 · Windows x64 and WSL 2</text>',
        '<text x="24" y="64">Ryzen 9 9950X3D · HTTP/1.1 loopback · one server process · median of 12 trials</text>',
        '<g font-weight="700"><text x="24" y="104">Server build</text>',
        '<text x="248" y="104">Requests/s · higher is better</text>',
        '<text x="665" y="104">Server CPU µs/request · lower is better</text></g>',
    ]
    rounds = {host: load(host) for host in HOSTS}
    rows = {host: item[0] for host, item in rounds.items()}
    for host, (title, ref) in HOSTS.items():
        lines += [
            "", f"## {title}", "",
            f"[First round]({host}.json) · [Second round]({host}-repeat.json)" if host != "xeon" else "[Raw data](xeon.json)", "",
            "| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |",
            "|---|---:|---|---:|---:|---:|---:|---:|",
        ]
        for clients, size in CASES:
            for k, label in LABELS.items():
                if host == "xeon" and k != "native":
                    continue
                rate, cpu, p95, count, mad = rows[host][clients, size, k]
                label = ref if k == "native" else label
                lines.append(f"| {size//1024} KiB | {clients} | {label} | {rate:,.0f} | {mad:.2f}% | {cpu:.2f} | {p95:,.1f} | {count:,} |")
    for j, case in enumerate(CASES):
        y = 122 + 280 * j
        svg += [
            f'<rect y="{y}" width="1080" height="36" fill="#eaf0f6"/>',
            f'<text x="24" y="{y+24}" font-size="18" font-weight="700">{case[1]//1024} KiB · {case[0]} client{"s" if case[0] != 1 else ""}</text>',
        ]
        for h, host in enumerate(("windows", "wsl")):
            start = y + 67 + 116 * h
            svg.append(f'<text x="24" y="{start+30}" font-weight="700">{"Windows" if h == 0 else "WSL 2"}</text>')
            for i, (k, label) in enumerate(LABELS.items()):
                base = start + i * 30
                if k == "native":
                    label = HOSTS[host][1]
                svg.append(f'<text x="114" y="{base}">{label}</text>')
                for col, left in enumerate((248, 665)):
                    maximum = max(rows[o][(*case, other)][col] for o in ("windows", "wsl") for other in LABELS)
                    value = rows[host][(*case, k)][col]
                    width = 299 * value / maximum
                    text = f"{value:,.0f}" if col == 0 else f"{value:.2f}"
                    svg += [
                        f'<rect x="{left}" y="{base-13}" width="{width:.2f}" height="15" rx="2" fill="{COLORS[k]}"/>',
                        f'<text x="{left+width+8:.2f}" y="{base}">{text}</text>',
                    ]
    svg += ['<text x="24" y="985" font-size="15">Each workload shares scales across both systems. Windows builds differ in runtime. The Linux client runs inside WSL.</text>', '</g></svg>']
    chart = "\n".join(svg) + "\n"
    ET.fromstring(chart)
    save("servers.svg", chart)
    lines += [
        "",
        "Rate MAD is the median absolute deviation of the rates divided by their median. "
        "Rates, CPU costs and p95 latencies are medians over all 12 trials on the Ryzen "
        "or six on the Xeon. Counts exclude warmup. The Xeon is a separate machine.",
        "",
        "## Throughput by round",
        "",
        "Each rate is the median of six trials. The second round used the same binaries "
        "and reversed which operating system ran first. All trials contribute to the tables above.",
        "",
        "| System | File | Clients | Server | Round 1 req/s | Round 2 req/s |",
        "|---|---|---:|---|---:|---:|",
    ]
    for host in ("windows", "wsl"):
        title, ref = HOSTS[host]
        first, second = rounds[host][1]
        for clients, size in CASES:
            for k, label in LABELS.items():
                label = ref if k == "native" else label
                one, two = (r[clients, size, k][0] for r in (first, second))
                lines.append(f"| {title} | {size//1024} KiB | {clients} | {label} | {one:,.0f} | {two:,.0f} |")
    save("results.md", "\n".join(lines) + "\n")
    print("Verified 234 x64 NGINX trials")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    render()
