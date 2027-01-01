"""Verify the stored measurements or print a local sustained run as Markdown."""

from argparse import ArgumentParser
from hashlib import sha256
import json
from pathlib import Path
from statistics import median
import sys

from fixtures import fixtures

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE.parent / "native10"))
from report import source_digest, summarize

NAMES = dict(
    q8="Q8 dot",
    sobel="Sobel",
    sad="Block SAD",
    nginx_hash="NGINX hash",
    nginx_escape="NGINX escape",
)


def render(data):
    assert not data["smoke"]
    assert set(data["results"]) == set(NAMES)
    compilers = [
        k
        for k in ("ftftlc", "previous", "ftlc", "clang", "gcc")
        if k in data["compilers"]
    ]
    assert set(compilers) == set(data["binaries"]) == set(data["compilers"])
    for k in compilers:
        assert set(data["binaries"][k]) == {"c", "cpp"}
    expected = {}
    for path in [
        HERE / name
        for name in ("kernels.c", "kernels.cpp", "worker.h", "fixtures.py", "bench.py")
    ] + [HERE.parent / "native10/run.py", HERE.parent / "suite/counters.c"]:
        expected[path.name] = source_digest(path, data["sources"][path.name])
    stats = {}
    for name, _, raw, ref in fixtures():
        expected[name + ".bin"] = sha256(raw).hexdigest()
        expected[name + ".ref"] = sha256(ref).hexdigest()
        assert set(data["results"][name]) == set(compilers)
        for label in compilers:
            item = data["results"][name][label]
            assert item["max_error"] == 0
            samples = item["samples"]
            assert len(samples) == 10
            assert all(
                s["cpu_ns"] >= 2e9 and s["repeats"] > 0 and s["wall_ns"] > 0
                for s in samples
            )
            if data["hardware_counters"]:
                assert all(
                    0 <= s["p_instructions"] <= s["instructions"] for s in samples
                )
                stats[name, label] = summarize(data, name, label)
            else:
                assert all(
                    s["instructions"] == s["cycles"] == s["p_instructions"] == 0
                    for s in samples
                )
                stats[name, label] = dict(
                    cpu_us=median(s["cpu_ns"] / s["repeats"] for s in samples) / 1000
                )
    assert data["sources"] == expected, "Source or fixture mismatch"
    lines = [
        "# Compute measurements",
        "",
        f'{data["cpu"]} · {data["os"]} · `{" ".join(data["flags"])}`',
        "",
    ]
    metrics = [("cpu_us", "Median process CPU time per task (µs)", ".4f")]
    if data["hardware_counters"]:
        metrics.extend(
            [
                ("instructions", "Median instructions per task", ",.0f"),
                ("cycles", "Median cycles per task", ",.0f"),
                ("cpu_mad_pct", "Median absolute deviation of CPU time (%)", ".2f"),
                ("p_instructions_pct", "Instructions on performance cores (%)", ".1f"),
                ("scheduled_pct", "CPU time as a share of wall time (%)", ".1f"),
            ]
        )
    for key, title, fmt in metrics:
        lines.extend(
            [
                "## " + title,
                "",
                "| Workload | " + " | ".join(compilers) + " |",
                "|---|" + "---:|" * len(compilers),
            ]
        )
        for name, task in NAMES.items():
            cells = [format(stats[name, k][key], fmt) for k in compilers]
            lines.append("| " + task + " | " + " | ".join(cells) + " |")
        lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = ArgumentParser()
    parser.add_argument("run", nargs="?", type=Path)
    args = parser.parse_args()
    saved = HERE / "results"
    if args.run:
        print(render(json.loads(args.run.read_text())), end="")
    else:
        builds = {}
        # The paired-store and final scheduling trials share one control.
        for raw, table, control in [
            ("apple", "summary", None),
            ("tuned", "tuned", "apple"),
            ("paired", "paired", "tuned"),
            ("blocks", "blocks", "tuned"),
        ]:
            data = json.loads((saved / (raw + ".json")).read_text())
            assert data["hardware_counters"] and len(data["compilers"]) == 5
            assert data["flags"] == ["-O3"]
            assert render(data) == (saved / (table + ".md")).read_text()
            if control:
                assert data["compilers"]["previous"] == builds[control]
            builds[raw] = data["compilers"]["ftftlc"]
