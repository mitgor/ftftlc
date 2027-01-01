"""Run a balanced, serialized comparison on Windows loopback after prepare.py."""
import http.client
from itertools import permutations
import json
from pathlib import Path
import shutil
import socket
import subprocess as sp
import sys
import tempfile
import time

import platform
HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE))
from prepare import sha


def sample(label, clients, size, seconds, warmup):
    exe = Path(label + ".exe").resolve()
    assert sha(exe) == data["servers"][label]["sha256"]
    with tempfile.TemporaryDirectory(dir=".") as name:
        work = Path(name)
        for directory in ("conf", "logs", "html", "temp"):
            (work / directory).mkdir()
        shutil.copyfile(HERE / "nginx.conf", work / "conf/nginx.conf")
        body = bytes(range(256)) * (size // 256)
        (work / "html/test.bin").write_bytes(body)
        test = sp.run([exe, "-t"], cwd=work, timeout=15, capture_output=True)
        assert not test.returncode, test.stderr
        with socket.socket() as check:
            if sys.platform == "linux":
                check.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            check.bind(("127.0.0.1", 18826))
        proc = sp.Popen([exe], cwd=work)
        try:
            for attempt in range(50):
                assert proc.poll() is None
                try:
                    c = http.client.HTTPConnection("127.0.0.1", 18826, timeout=3)
                    c.request("GET", "/test.bin", headers={"Host": "localhost"})
                    response = c.getresponse()
                    assert response.status == 200 and response.read() == body
                    c.close()
                    break
                except ConnectionRefusedError:
                    time.sleep(0.05)
            else:
                raise RuntimeError("No loopback listener")
            # With master_process off the launched process must serve requests.
            assert int((work / "logs/nginx.pid").read_text()) == proc.pid
            command = [Path("client.exe").resolve(), str(proc.pid), str(clients), str(size)]
            for duration in (warmup, seconds):
                result = json.loads(sp.check_output([*command, str(duration)], timeout=duration + 15))
                assert result["cpu_100ns"] and result["latency_us"] and proc.poll() is None
            assert not (work / "logs/error.log").read_bytes()
            return result
        finally:
            if proc.poll() is None:
                proc.terminate()
            proc.wait(timeout=10)


if not __debug__:
    sys.exit("Enable assertions")
smoke = "--smoke" in sys.argv
data = json.loads(Path("servers.json").read_text())
data.update(client=sha("client.exe"), results=[], seconds=1 if smoke else 4, warmup=1 if smoke else 3)
data["sources"] = {name: sha(HERE / name) for name in (
    "build.py", "nginx.conf", "modules.txt", "sources.txt", "x64/build_servers.py", "x64/run.py",
    "client.c" if sys.platform == "win32" else "x64/linux.c")}
names = list(data["servers"])
orders = list(permutations(names)) if len(names) == 3 else [names] * 6
for clients, size in ((1, 1024), (8, 1024), (8, 65536)):
    for order in orders:
        for label in order:
            row = sample(label, clients, size, data["seconds"], data["warmup"])
            count = sum(n for _, n in row["latency_us"])
            print(label, clients, size, count, round(count * row["frequency"] / row["elapsed_ticks"]), flush=True)
            data["results"].append(dict(server=label, clients=clients, size=size, **row))
            if not smoke:
                Path("trial.json").write_text(json.dumps(data, separators=(",", ":")) + "\n")
        if smoke:
            break
