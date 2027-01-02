"""Validation and per-invocation metrics shared by the native CPU studies."""

from hashlib import sha256
from pathlib import Path
from statistics import median

from release05.report import TASKS, HOSTS

ROOT = Path(__file__).resolve().parents[2]
labels = ["default", "ftftlc", "ftlc", "clang", "gcc"]


def summarize(task, record):
    assert record["max_error"] <= (1e-6 if task == "fluid" else 0)
    samples = record["samples"]
    assert len(samples) == 10
    assert all(
        x["cpu_ns"] >= 2e9 and min(x["cycles"], x["repeats"], x["wall_ns"]) > 0 for x in samples
    )

    def series(field):
        return [x[field] / x["repeats"] for x in samples]

    cpu = median(series("cpu_ns"))
    return dict(
        cpu_us=cpu / 1000,
        wall_us=median(series("wall_ns")) / 1000,
        cycle_units=median(series("cycles")),
        cpu_mad_pct=100 * median(abs(x - cpu) for x in series("cpu_ns")) / cpu,
    )


def collect(host, data, trace=None):
    assert host in ("apple", "windows", "linux")
    win = host == "windows"
    apple = host == "apple"
    assert not data["smoke"] and data["cpu"].startswith(
        HOSTS[host] if apple else "AMD " + HOSTS["windows"]
    )
    assert data["compilers"]["ftlc"]["version"].startswith("ftlc 0.6.2 ")
    assert data["compilers"]["default"]["sha256"] == data["compilers"]["ftftlc"]["sha256"]
    assert data["results"].keys() == data["workers"].keys() == TASKS.keys()
    for cc in labels:
        flags = ["-O3"]
        if cc != "default":
            flags.append(
                "-lockcputype" if cc == "ftftlc" else ("-mcpu=native" if apple else "-march=native")
            )
        assert data["compilers"][cc]["flags"] == flags
        for kind in ("native", "c", "cpp"):
            assert len(data["binaries"][cc][kind]) == 64 and data["sizes"][cc][kind] > 0
    for name, h in data["sources"].items():
        if name.startswith("benchmarks/") or name == "study/cpu/linux_perf.py":
            assert sha256((ROOT / name).read_bytes()).hexdigest() == h, name
    if win:
        assert trace is not None
        assert trace["binaries"] == data["binaries"]
        assert trace["flags"] == ["-disable_traces", "-tls_flags", "0"]
    rows = {}
    for task in TASKS:
        row = rows[task] = {}
        for cc in labels:
            record = data["results"][task][cc]
            timing = summarize(task, record)
            samples = record["samples"]
            if win:
                pairs = trace["totals"][task][cc]
                assert len(pairs) == 3 and all(y > x > 0 for x, y in pairs)
                counts = median((y - x) / 256 for x, y in pairs)
            elif not apple:
                assert all(x["instructions"] > 0 for x in samples)
                counts = median(x["instructions"] / x["repeats"] for x in samples)
            else:
                assert all(
                    x["p_instructions"] >= 0.99 * x["instructions"] > 0
                    and x["attempted"] >= x["accepted"] > 0
                    for x in samples
                )
                counts = median(x["instructions"] / x["repeats"] for x in samples)
            row[cc] = dict(cpu_us=timing.pop("cpu_us"), instructions=counts, **timing)
    return rows
