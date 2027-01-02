"""Measure the unchanged 7-Zip SDK worker and the previous locked fluid worker on x64."""

from concurrent.futures import ThreadPoolExecutor
import tarfile
import json
import lzma
import os
from pathlib import Path
import shutil
import subprocess as sp
import sys
from types import SimpleNamespace
from urllib.request import urlretrieve

sys.path[:0] = ["benchmarks", "study/cpu"]
import standard
from standard import run

if not __debug__ or not (run.WIN or sys.platform == "linux"):
    raise RuntimeError("Run on Windows or Linux x64 with assertions enabled")
counter_group = None
if not run.WIN:
    from linux_perf import counters as counter_group
out = Path("build/7z")
here = Path("study/apple_fluid")
root = Path("build/cpu")
out.mkdir(parents=True, exist_ok=True)
archive = out / "src.tar.gz"
if not archive.exists():
    urlretrieve("https://github.com/ip7z/7zip/archive/refs/tags/26.06.tar.gz", archive)
assert (
    run.sha(archive.read_bytes())
    == "63bbf0ede83e4286ec8a2905ed732a12acc36dd4771984d870b054240ce761fa"
)
sdk = Path("7zip-26.06/C")
bench = Path("7zip-26.06/CPP/7zip/UI/Common/Bench.cpp")
with tarfile.open(archive) as tar:
    for member in tar:
        path = Path(member.name)
        if member.isfile() and (sdk in path.parents or path == bench):
            dest = out / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(tar.extractfile(member).read())
# The pinned Apple fixture may be copied over from the original study.
if not (out / "plain.bin").exists():
    text = (out / bench).read_text()
    with (out / "generator.inc").open("w") as fd:
        for cls in ("CBaseRandomGenerator", "CBenchRandomGenerator"):
            start = text.index("class " + cls)
            fd.write(text[start : text.index("\n};", start) + 3] + "\n")
    generator = out / ("generate" + run.EXT)
    sp.run(
        [
            os.environ.get("CXX", "clang++"),
            "-O2",
            "-std=c++17",
            "-I" + str(out),
            here / "generate.cpp",
            "-o",
            generator,
        ],
        check=True,
    )
    buf = sp.check_output([generator])
    if run.WIN and len(buf) > 1114112:
        buf = buf.replace(b"\r\n", b"\n")
    (out / "plain.bin").write_bytes(buf)
plain = (out / "plain.bin").read_bytes()
assert run.sha(plain) == "e92d9ba5a4447cdbf5a26dea8544f483b4d5028611ae460f5ec234aed3907110"
(out / "plain.bin").write_bytes(plain)
os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
drivers = {"previous": "./before.exe" if run.WIN else "build/before", **standard.tools()}
drivers["default"] = drivers["ftftlc"]
if not run.WIN:
    drivers["clang"] = os.getenv("CLANG", "clang")
common = ["-DZ7_ST"]


def exe(name):
    return name + run.EXT


src = out / sdk
files = [
    here / "worker.c",
    src / "LzmaEnc.c",
    src / "LzmaDec.c",
    src / "LzFind.c",
    src / "CpuArch.c",
]
data = dict(
    archive=run.sha(archive.read_bytes()),
    inputs={},
    compilers={},
    workers={},
    common_flags=common,
    results={},
)
data["sources"] = {
    p.as_posix(): run.sha(p.read_bytes()) for p in [*files, here / "generate.cpp", out / bench]
}
for label, driver in drivers.items():
    cc = shutil.which(driver)
    args = ["-O3"]
    if label != "default":
        args.append("-lockcputype" if label in ("ftftlc", "previous") else "-march=native")
    data["compilers"][label] = dict(
        version=sp.check_output([cc, "--version"], text=True).splitlines()[0],
        sha256=run.sha(Path(cc).read_bytes()),
        flags=args,
    )
    link = []
    if not run.WIN and label in ("clang", "gcc") and os.getenv("FTFTLC_SYSROOT"):
        link = ["--sysroot=" + os.environ["FTFTLC_SYSROOT"], "-L/usr/lib/x86_64-linux-gnu"]
        data["compilers"][label]["link_flags"] = link
    sp.run([cc, *args, *link, *common, "-I" + str(src), *files, "-o", out / exe(label)], check=True)
    data["workers"][label] = run.sha((out / exe(label)).read_bytes())
    (out / ("job-" + label)).mkdir(exist_ok=True)
# Rebuild the previous native worker with the same basename as the timed worker.
previous = root / "prior" / exe("ftftlc")
previous.parent.mkdir(exist_ok=True)
sp.run(
    [
        drivers["previous"],
        "-O3",
        "-lockcputype",
        "-Ibuild",
        "benchmarks/native10/worker.c",
        "-o",
        previous,
    ],
    check=True,
)
data["prior_native"] = run.sha(previous.read_bytes())
native = root / "native"
shutil.copy2(previous, native / exe("previous"))
(native / "job-previous").mkdir(exist_ok=True)
job = out / "job-clang"
(job / "input.bin").write_bytes(b"\0" + plain)
sp.run([(out / exe("clang")).resolve()], cwd=job, input=b"1\n0\n", check=True)
packed = (job / "output.bin").read_bytes()
assert run.sha(packed) == "42838563a93780d4d46e60675161cd39d0136f548a639aaf695a20198d15dbcf"
assert (
    lzma.decompress(
        packed[:5] + len(plain).to_bytes(8, "little") + packed[5:], format=lzma.FORMAT_ALONE
    )
    == plain
)
for name, buf in (("plain", plain), ("packed", packed)):
    data["inputs"][name] = dict(bytes=len(buf), sha256=run.sha(buf))
(out / "encode.bin").write_bytes(b"\0" + plain)
(out / "decode.bin").write_bytes(b"\1" + packed)
(out / "build.json").write_text(json.dumps(data, indent=2) + "\n")
if "--build-only" in sys.argv:
    sys.exit(0)
main = json.loads((root / "run.json").read_text())
assert not main["smoke"]
for label, cc in main["compilers"].items():
    assert data["compilers"][label] == cc
for label in ("previous", "ftftlc"):
    path = native / exe(label)
    expected = data["prior_native"] if label == "previous" else main["binaries"][label]["native"]
    assert run.sha(path.read_bytes()) == expected


def check(name, size, buf):
    ref = packed if name == "encode" else plain
    assert size == len(ref) and buf == ref
    return 0


with ThreadPoolExecutor(len(drivers)) as pool:
    for task in ("fluid", "encode", "decode"):
        run.F = root / "fixtures" if task == "fluid" else out
        labels = list(drivers)[:2] if task == "fluid" else list(drivers)
        if task != "fluid":
            run.verify = check
        if task == "decode":
            labels.reverse()
        run.D = native if task == "fluid" else out
        run.args = SimpleNamespace(smoke=False)
        jobs = {c: pool.submit(run.measure, task, c, counter_group) for c in labels}
        data["results"][task] = {c: j.result() for c, j in jobs.items()}
        (out / "control.json").write_text(json.dumps(data, indent=2) + "\n")
