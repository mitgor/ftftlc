"""Recompute the M4 Max comparison from the original five-way batch logs."""

import hashlib
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ADAPTIVE = "--adaptive" in sys.argv
SPANS = "--spans" in sys.argv or ADAPTIVE
RUNS = "--runs" in sys.argv or SPANS
CURSOR = "--cursor" in sys.argv or RUNS
WIDE = "--wide" in sys.argv or CURSOR
GROUPS = "--groups" in sys.argv or WIDE
BASE = 28 if ADAPTIVE else 26 if SPANS else 24 if RUNS else 22 if CURSOR else 20 if WIDE else 18 if GROUPS else 16
if ADAPTIVE:
    HERE = ROOT / "study/apple_adaptive"
elif SPANS:
    HERE = ROOT / "study/apple_spans"
elif RUNS:
    HERE = ROOT / "study/apple_runs"
elif CURSOR:
    HERE = ROOT / "study/apple_cursor"
elif GROUPS:
    HERE = ROOT / ("study/apple_wide" if WIDE else "study/apple_groups")
sys.path.insert(0, str(ROOT / "benchmarks/apple"))
from batch_report import (
    FIELDS,
    HEADER,
    LABELS,
    NAMES,
    RULE,
    check_inputs,
    summarize,
    tables,
    verify_task,
)


def load(name):
    return json.loads((HERE / (name + ".json")).read_text())


def verify(run):
    check_inputs(run, archived=False, focus="composite")
    for path, digest in run["sources"].items():
        if path.startswith("benchmarks/"):
            assert hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest, path
    assert run["cpu"] == "Apple M4 Max" and tuple(run["fields"]) == FIELDS
    # Pin each control to its own merge and all three worker binaries.
    if ADAPTIVE:
        assert run["compilers"]["previous"]["sha256"] == (
            "4a62d6a1f03c277035abd8849bc65f89a733484f2c0be63665a7815e625e71dd"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "e2072930f4c2c0e470312677f2b05f879dcae3367df58abb2617e677055de876",
            "native": "87d891ab0f7bf52bda989b2592cd7fa193604b7b1253a7c127af153d01817741",
        }
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
    elif SPANS:
        assert run["compilers"]["previous"]["sha256"] == (
            "df9e820b95a05107fb726b91a86e470dc906f599cf3d8bf9f6dcfd6cc7e41967"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "d03c1b17ea8fb4f6fa50799ecee665d69c651c6c4fbcfb9c280174ead60f990f",
            "native": "5b4c82f246594bf47a51c8c7c54b2650832b3818e66f7d367a5a7da7bf26a40d",
        }
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
    elif RUNS:
        assert run["compilers"]["previous"]["sha256"] == (
            "5b2af359d25dda050279e88c344b3cbf70c4caec70ecc4631ac689632d69b6cc"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "de44789821ce1a3aebce634bee3ba9d80d8c8343a78bbd942777ef42df52c16e",
            "native": "7151d52a998e0a6efbc1660c39c1aafdfe0f037bc57ab366ce966f54e968c9d4",
        }
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
    elif CURSOR:
        assert run["compilers"]["previous"]["sha256"] == (
            "d06b5bf97a660704a4d74a41e5625c2272d866b54b9e1a52c61042225061f382"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "de44789821ce1a3aebce634bee3ba9d80d8c8343a78bbd942777ef42df52c16e",
            "native": "fca319afeda9553dfd46cbf4c968906498c9fe2e3f6787822763f94e01864597",
        }
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
    elif WIDE:
        release = json.loads((ROOT / "study/windows/results/release-macos.json").read_text())
        assert run["compilers"]["previous"] == release["compilers"]["ftftlc"]
        # The Mach-O signature includes the output filename. The
        # control is linked as "previous", the release as "ftftlc".
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "a2f74ad46eca07a8a3fbfdc66260e639e9ce2f4953d39b1cc637ddc085f2ffb5",
            "native": "35a4dcc6c424f95c06d7d80a4a1b6f1c306540d2dd6bb220df19d02cc8da83d4",
        }
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
        for lang in ("c", "cpp"):
            assert run["binaries"]["ftftlc"][lang] == release["binaries"]["ftftlc"][lang]
    elif GROUPS:
        assert run["compilers"]["previous"]["sha256"] == (
            "275b11496f25ff53483ce4b4d74bfdb7cff7e45a8f84522a04b172959f473bd2"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "b3b8f9b0fbb153ec592ebd516e256e958945f4c97b90bf0c1a3bdfc0a8a528ec",
            "native": "3f81fee1acaf21ba28f163bfc83137603ae455e2c88ba86ed3b3c2c03c4e1e2a",
        }
        prior = json.loads((ROOT / "study/apple_extended/run.json").read_text())
        assert prior["sources"] == run["sources"]
        assert run["binaries"]["ftftlc"]["native"] != run["binaries"]["previous"]["native"]
        # The integrated build includes the separate Q8 change. Its two
        # application workers must match the measured Q8 executables.
        q8 = json.loads((ROOT / "benchmarks/apple/q8-31/run.json").read_text())
        for lang in ("c", "cpp"):
            assert run["binaries"]["ftftlc"][lang] == q8["binaries"]["ftftlc"][lang]
    else:
        assert run["compilers"]["previous"]["sha256"] == (
            "2f95796657929ec79512023ddcd15da6ede2a4c72b8293adc4555c7a4d78de1f"
        )
        assert run["binaries"]["previous"] == {
            "c": "952c8d8b39eb283b3603a1bc9cfd1053b899937b9ce9566497f3d02051c92672",
            "cpp": "e1e9daa0e9e92682e40af2f6751a6c83da226eeb72d7fba469c2bf1bb6de6961",
            "native": "bd2c2ea6725d3db7f943bcbffb1a797a9958e3bce9bc34ab59c77c98d27c47d3",
        }
    version = 4 if WIDE else 3
    assert run["compilers"]["ftftlc"]["version"].startswith(f"ftftlc 0.5.9-ftftlc.{version} ")
    rebuild = load("rebuild")
    assert rebuild["smoke"] and rebuild["flags"] == run["flags"]
    assert rebuild["workers"] == run["workers"]
    assert set(rebuild["results"]) == set(NAMES)
    assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in rebuild["results"].values())
    for key in ("binaries", "compilers"):
        assert rebuild[key]["ftftlc"] == run[key]["ftftlc"]
    assert all(run["sources"][k] == v for k, v in rebuild["sources"].items())
    if RUNS:
        # The Pi 5 changes on main altered the driver, but the integrated
        # compiler must emit the same three Apple benchmark executables.
        integrated = load("integrated")
        assert integrated["smoke"] and integrated["flags"] == run["flags"]
        assert integrated["workers"] == run["workers"]
        assert integrated["sources"] == rebuild["sources"]
        assert integrated["binaries"]["ftftlc"] == run["binaries"]["ftftlc"]
        assert set(integrated["results"]) == set(NAMES)
        assert all(r["ftftlc"]["max_error"] <= 1e-6 for r in integrated["results"].values())
    asm = (HERE / "loops.asm").read_text()
    if WIDE:
        # Ensure the report's assembly contains both optimized paths.
        blend, lookup = asm.split("; ftftlc lookup lines ")
        lookup = lookup.split("; previous SHA-256")[0]
        streams = 9 if SPANS else 5 if RUNS else 1
        assert blend.count("ld1.16b") == 2 * streams and blend.count("st1.16b") == streams
        assert blend.count("], #64") == 3 * streams
        if CURSOR:
            assert "zip1.16b" in blend and "zip1.8h" in blend
        if ADAPTIVE:
            assert lookup.count("#0x3ef\n") == 256
            assert lookup.count("ldp\tw") == 32
            assert "ccmp\tx13, #0x1f, #0x0, hs" in lookup
            assert "csel\tw11, w1, wzr, hs" in blend
            assert "ccmp\tx11, #0xf, #0x0, hs" in blend
            assert "cmp\tx11, #0x3f" in blend
            # The first eight batches can use LDP's short offset.
            # All query words must precede the first output of their batch.
            loads = stores = 0
            for line in lookup.splitlines():
                if "[x13" in line:
                    if "ldp\tw" in line:
                        loads += 2
                    elif "ldr\tw" in line:
                        loads += 1
                if "str\tw" in line and "[x10], #0x4" in line:
                    assert loads == (8 if stores % 8 == 0 else 0)
                    stores += 1
                    loads = 0
            assert stores == 256
        elif SPANS:
            assert lookup.count("#0x3ef\n") == 128
            assert lookup.count("[x5, #0x80]") == 128
            assert lookup.count("lsr\tx8, x6, #32\n") == 128
            assert "mov\tx5, x6\n" not in lookup
            assert "csel\tx13, x14, x13, hs" in blend
        elif RUNS:
            assert lookup.count("#0x3f4\n") == 64
            assert lookup.count("[x5, #0x58]") == 64
            assert lookup.count("lsr\tx8, x6, #32\n") == 64
            assert "mov\tx5, x6\n" not in lookup
        elif CURSOR:
            assert lookup.count("#0x3f9\n") == 32
            assert lookup.count("[x6, #0x30]") == 32
        assert lookup.count("uxtw #3]") == (512 if ADAPTIVE else 256 if SPANS else 128 if RUNS else 64 if CURSOR else 48)
        assert lookup.count(", #32\n") == (256 if ADAPTIVE else 128 if SPANS else 64 if RUNS else 32 if CURSOR else 16)
    for label in LABELS:
        assert run["binaries"][label]["native"] in asm
    return {n: verify_task(HERE, run, n) for n in NAMES}


def verify_repeat(run):
    folder = HERE / "repeat"
    repeat = json.loads((folder / "run.json").read_text())
    windows = json.loads((ROOT / "study/windows/results/blend-control.json").read_text())
    assert repeat["sources"] == windows["sources"]
    assert repeat["binaries"] == {k: v["native"] for k, v in run["binaries"].items()}
    cases = {
        "lookup": "Lookup, 75% full",
        "composite": "Compositing",
        "lookup-256": "Lookup, 25% full",
        "lookup-896": "Lookup, 87.5% full",
    }
    assert set(repeat["results"]) == set(repeat["batches"]) == set(cases)
    lines = [
        "## Separate repeat and table occupancy",
        "",
        "These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.",
        "",
        f"| Input | FTFTLC µs | PR #{BASE} µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for name, title in cases.items():
        verify_task(folder, repeat, name)
        times = {k: summarize(repeat, name, k)["cpu_us"] for k in LABELS}
        delta = 100 * (times["ftftlc"] / times["previous"] - 1)
        samples = repeat["results"][name]["ftftlc"]["samples"]
        kept = 100 * sum(r["accepted"] for r in samples) / sum(r["attempted"] for r in samples)
        cells = " | ".join(f"{t:.4f}" for t in times.values())
        lines.append(f"| [{title}](repeat/{name}.json.gz) | {cells} | {delta:+.2f}% | {kept:.1f}% |")
    return lines


def varint_report(run):
    folder = HERE / "varints"
    check = json.loads((folder / "run.json").read_text())
    assert check["binaries"] == {k: v["native"] for k, v in run["binaries"].items()}
    assert set(check["results"]) == set(check["batches"]) == {"varints"}
    for ext in ("bin", "ref"):
        path = "build/standard/fixtures/varints." + ext
        assert check["sources"][path] == run["sources"][path]
    verify_task(folder, check, "varints")
    asm = (HERE / "varints.asm").read_text()
    for label in ("previous", "ftftlc"):
        assert check["binaries"][label] in asm
    digests = [line.split()[-1] for line in asm.splitlines() if line.startswith("; Varints 316 bytes")]
    assert len(digests) == 2 and digests[0] == digests[1]
    lines = [
        "## Varint timing repeat",
        "",
        "The [316-byte decoder](varints.asm) moved by 16 bytes. Its machine code was identical. "
        "The [additional run](varints/run.json) uses the same five executables and fixtures. "
        "The charts retain the first measurement. [Raw repeat batches](varints/varints.json.gz).",
        "",
        "| Run | FTFTLC µs | PR #28 µs | FTLC µs | Clang µs | GCC µs | Time change |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for title, record in (("Main", run), ("Repeat", check)):
        times = {k: summarize(record, "varints", k)["cpu_us"] for k in LABELS}
        delta = 100 * (times["ftftlc"] / times["previous"] - 1)
        cells = " | ".join(f"{times[k]:.4f}" for k in LABELS)
        lines.append(f"| {title} | {cells} | {delta:+.2f}% |")
    return lines


def alias_report(run, forward=False):
    mode = "forward" if forward else "alias"
    folder = HERE / mode
    data = json.loads((folder / "run.json").read_text())
    for ext in ("c", "py"):
        path = HERE / ("forward." + ext) if forward else ROOT / "study/apple_cursor" / ("inplace." + ext)
        if forward and ADAPTIVE and ext == "c":
            path = ROOT / "study/windows/forward.c"
        assert data["sources"][str(path.relative_to(ROOT))] == hashlib.sha256(path.read_bytes()).hexdigest()
    for ext in ("bin", "ref"):
        path = "build/standard/fixtures/composite." + ext
        if forward:
            digest = data["sources"]["build/standard/forward/composite." + ext]
            if ADAPTIVE:
                reference = json.loads((ROOT / "study/windows/results/forward.json").read_text())
                assert digest == reference["sources"]["composite." + ext]
            else:
                assert digest == (run["sources"][path] if ext == "bin" else "b9f5729a3b221401ba76f3785178c77e5e5d4aac5f648ddf67cc6fcc81572e10")
        else:
            assert data["sources"][path] == run["sources"][path]
    labels = ("previous", "ftftlc")
    all_times = verify_task(folder, data, "composite", labels)
    source = "../apple_cursor/inplace.c" if RUNS else "inplace.c"
    lines = [
        "## Foreground as output",
        "",
        f"This [separate check]({source}) uses the unchanged compositing function with its original input and writes the result over the foreground. Each batch includes one input restore. The first call produces opaque pixels, so later calls preserve them. Only the two FTFTLC builds ran together. These [batches](alias/composite.json.gz) are excluded from the standard charts.",
        "",
        "| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |",
        "|---|---:|---:|---:|---:|",
    ]
    if forward:
        gap = 8 if ADAPTIVE else 16
        driver = "../windows/forward.c" if ADAPTIVE else "forward.c"
        lines[0] = f"## Output {gap} pixels into the background"
        lines[2] = (
            f"The [extra check]({driver}) uses the unchanged kernel and standard 2,048 pixels. "
            f"Each output becomes the background input {gap} pixels later. The [driver](forward.py) "
            "reconstructs that dependency in scalar order and checks the output. Each batch includes "
            "one input restore. The [two-worker measurements](forward/run.json) and "
            "[raw batches](forward/composite.json.gz) are separate from the main charts."
        )
    for label, title in zip(labels, (f"PR #{BASE}", "FTFTLC")):
        r = summarize(data, "composite", label)
        lines.append(
            f"| {title} | {r['cpu_us']:.4f} | {all_times[label]/1000:.4f} | "
            f"{r['cycles']:,.0f} | {r['instructions']:,.0f} |"
        )
    return lines


def render():
    data = load("run")
    unfiltered = verify(data)
    stats = {n: {k: summarize(data, n, k) for k in LABELS} for n in NAMES}
    samples = [
        s
        for row in data["results"].values()
        for item in row.values()
        for s in item["samples"]
    ]
    accepted, attempted = (
        sum(s[k] for s in samples) for k in ("accepted", "attempted")
    )
    lines = [
        "# Apple Silicon · M4 Max",
        "",
        "[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)",
        "",
        f"All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #{BASE}. Each of the {len(samples)} samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted {accepted:,} of {attempted:,} batches in chronological order. The table below also reports CPU time including migrations.",
    ]
    report = tables(lines, stats, "composite")
    extra = [
        "",
        f"## Changes from PR #{BASE}",
        "",
        f"Negative percentages indicate reductions from PR #{BASE}. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.",
        "",
        "| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |",
        "|---|---:|---:|---:|---:|",
    ]
    for name in NAMES:
        before, after = (stats[name][k] for k in ("previous", "ftftlc"))
        deltas = [
            100 * (after[m] / before[m] - 1)
            for m in ("cpu_us", "cycles", "instructions")
        ]
        changes = " | ".join("0.00%" if abs(v) < 0.005 else f"{v:+.2f}%" for v in deltas)
        times = [
            [r["cpu_ns"] / r["repeats"] for r in data["results"][name][k]["samples"]]
            for k in ("previous", "ftftlc")
        ]
        faster = sum(new < old for old, new in zip(*times, strict=True))
        extra.append(f"| {NAMES[name]} | {changes} | {faster}/10 |")
    extra += [
        "",
        "## CPU time including all batches in µs",
        "",
        "Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.",
        "",
        HEADER,
        RULE,
    ]
    for n in NAMES:
        values = " | ".join(f"{unfiltered[n][k]/1000:.4f}" for k in LABELS)
        extra.append(f"| {NAMES[n]} | {values} |")
    extra.extend(
        [
            "",
            "## Batches retained (%)",
            "",
            "Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).",
            "",
            HEADER,
            RULE,
        ]
    )
    for n in NAMES:
        parts = []
        for k in LABELS:
            group = data["results"][n][k]["samples"]
            parts.append(
                f"{100*sum(s['accepted'] for s in group)/sum(s['attempted'] for s in group):.1f}"
            )
        extra.append(f"| [{NAMES[n]}]({n}.json.gz) | " + " | ".join(parts) + " |")
    if GROUPS:
        extra += ["", *verify_repeat(data)]
    if CURSOR:
        extra += ["", *alias_report(data)]
    if SPANS:
        extra += ["", *alias_report(data, forward=True)]
    if ADAPTIVE:
        extra += ["", *varint_report(data)]
    return report + "\n".join(extra) + "\n"


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable assertions")
    output = render()
    path = HERE / "results.md"
    if "--write" in sys.argv:
        path.write_text(output)
    else:
        assert path.read_text() == output
    print("Verified 750 Apple samples, the raw batches and the independent rebuild")
