"""Measure non-multiple Q8 lengths and isolate the row guard change on macOS."""

import ctypes
import json
import os
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import shutil
import struct
import subprocess as sp
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace

sys.path.insert(0, "benchmarks/native10")
import run

OUT = Path("build/standard")


def prefix(raw, ref, length):
    assert struct.unpack_from("<II", raw) == (0, 256)
    return raw[:4] + struct.pack("<I", length) + raw[8:], ref[: length * 4]


def main():
    if not __debug__ or len(sys.argv) != 2 or sys.platform != "darwin":
        sys.exit(
            "Run after the standard suite with a path to the intervening Sobel driver"
        )
    run.snapshot = ctypes.CDLL(str(OUT / "counters.dylib")).snapshot
    run.args = SimpleNamespace(smoke=False)
    os.environ.update(FTLC_NOCACHE="1", FTLC_VERIFY_IR="1")
    driver = Path(sys.argv[1])
    data = dict(driver=run.sha(driver.read_bytes()), binaries={}, inputs={}, results={})
    with TemporaryDirectory(dir=OUT) as tmp:
        run.D = run.F = Path(tmp)
        # Match the original output basename for the Mach-O code signature.
        middle = run.D / "middle"
        middle.mkdir()
        sp.run(
            [driver, "-O3", "benchmarks/compute/kernels.cpp", "-o", middle / "ftftlc"],
            check=True,
        )
        for key in ("previous", "ftftlc", "sobel_base"):
            source = middle / "ftftlc" if key == "sobel_base" else OUT / "cpp" / key
            shutil.copy(source, run.D / key)
            data["binaries"][key] = run.sha(source.read_bytes())
        raw, ref = [
            (OUT / "fixtures" / ("q8" + ext)).read_bytes() for ext in (".bin", ".ref")
        ]
        # Exercise the actual timed worker at every legal nonempty length.
        for n in range(1, 257):
            block, expected = prefix(raw, ref, n)
            (run.D / "input.bin").write_bytes(block)
            answer = sp.check_output(["./ftftlc"], cwd=tmp, input=b"1\n0\n")
            assert int(answer) == n and (run.D / "output.bin").read_bytes() == expected
        print("Verified 256 Q8 lengths", flush=True)
        for name in ("sobel", "q8_31", "q8_255"):
            labels = ["previous", "ftftlc"]
            if name == "sobel":
                labels.insert(1, "sobel_base")
                blobs = [
                    (OUT / "fixtures" / (name + ext)).read_bytes()
                    for ext in (".bin", ".ref")
                ]
            else:
                blobs = prefix(raw, ref, int(name.split("_")[1]))
            data["inputs"][name] = [run.sha(blob) for blob in blobs]
            for ext, blob in zip((".bin", ".ref"), blobs, strict=True):
                (run.F / (name + ext)).write_bytes(blob)
            print("Starting", name, flush=True)
            with ThreadPoolExecutor(len(labels)) as pool:
                jobs = {k: pool.submit(run.measure, name, k) for k in labels}
                data["results"][name] = {k: job.result() for k, job in jobs.items()}
            (OUT / "extra.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
