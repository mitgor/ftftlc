"""Build both POSIX servers from pristine upstream archives in an empty scratch directory."""
import hashlib
import json
from pathlib import Path
import platform
import shutil
import subprocess as sp
import sys
import tarfile
import zipfile

HERE = Path(__file__).resolve().parent
VERSION = "nginx-1.31.11"
ARCHIVES = {
    "nginx.tar.gz": "70a9423c0adb82c6092ce2aed7b724c0fb5a50ca15749b1be36f5d76eb19915e",
    "nginx.zip": "1913c83d49159b2624106da6337095d34d835056ce585b91dd3aa76178f16538",
}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    if not __debug__ or sys.platform != "win32":
        raise SystemExit("Use Windows Python 3.12+ with assertions enabled")
    for path, digest in ARCHIVES.items():
        assert sha(path) == digest
    clang = Path(sys.argv[1]).resolve()
    cc = {label: Path(label + ".exe").resolve() for label in ("ftlc", "ftftlc")}
    for label in (*cc, "stock"):
        Path(label).mkdir()
    with zipfile.ZipFile("nginx.zip") as archive:
        with archive.open(VERSION + "/nginx.exe") as src:
            Path("stock/nginx.exe").write_bytes(src.read())
    with tarfile.open("nginx.tar.gz") as archive:
        if Path(VERSION).exists():
            raise SystemExit("Use a fresh scratch directory")
        archive.extractall(filter="data")
    for label, compiler in cc.items():
        sp.run([sys.executable, HERE / "build.py", compiler], check=True)
        shutil.move(VERSION + "/nginx.exe", label + "/nginx.exe")
    sp.run([clang, "-O3", "-Wall", "-Wextra", HERE / "client.c", "-o", "client.exe", "-lws2_32"], check=True)
    metadata = dict(
        os=platform.platform(), archives=ARCHIVES,
        sources={p.name: sha(p) for p in (HERE / f for f in (
            "nginx.conf", "build.py", "prepare.py", "modules.txt", "sources.txt", "client.c", "measure.py"
        ))},
        compilers={label: sha(c) for label, c in cc.items()},
        client_compiler=sp.check_output([clang, "--version"], text=True).splitlines()[0],
        client=sha("client.exe"), servers={},
    )
    for label in (*cc, "stock"):
        exe = Path(label) / "nginx.exe"
        info = sp.check_output([exe.resolve(), "-V"], text=True, stderr=sp.STDOUT)
        raw = exe.read_bytes()
        offset = int.from_bytes(raw[60:64], "little")
        assert raw[offset:offset+4] == b"PE\0\0"
        machine = int.from_bytes(raw[offset+4:offset+6], "little")
        metadata["servers"][label] = dict(
            sha256=sha(exe), bytes=len(raw), machine={0x8664: "x64", 0x14c: "x86"}[machine], info=info.splitlines()
        )
    Path("build.json").write_text(json.dumps(metadata, indent=2) + "\n")


if __name__ == "__main__":
    main()
