"""Build the same static HTTP module set with native x64 toolchains."""
from pathlib import Path
import json
import os
import platform
import shutil
import subprocess as sp
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from prepare import sha, ARCHIVES, VERSION

WIN = sys.platform == "win32"
NATIVE = "--system-only" in sys.argv
ROOT = Path.cwd()
GCC = os.environ.get("CC", "gcc")
CLANG = (ROOT / "llvm/bin/clang.exe").resolve()
assert __debug__ and sha("nginx.tar.gz") == ARCHIVES["nginx.tar.gz"]
assert platform.machine().lower() in ("amd64", "x86_64")
os.environ.update(FTLC_NOCACHE="1", FTLC_UNIT_JOBS="6")
meta = dict(archive=ARCHIVES["nginx.tar.gz"], os=platform.platform(), servers={})
meta["cpu"] = (sp.check_output(["powershell", "-NoProfile", "-Command",
    "(Get-CimInstance Win32_Processor).Name"], text=True).strip() if WIN else
    next(line.split(":")[1].strip() for line in Path("/proc/cpuinfo").read_text().splitlines()
         if line.startswith("model name")))
if WIN:
    for label in ("ftftlc", "ftlc"):
        cc = ROOT / "drivers" / (label + ".exe")
        sp.run([sys.executable, HERE.parent / "build.py", cc], check=True)
        shutil.move(VERSION + "/nginx.exe", label + ".exe")
os.chdir(VERSION)
objs = Path("objs")
objs.mkdir(exist_ok=True)
files = (HERE.parent / "sources.txt").read_text().split()
modules = (HERE.parent / "modules.txt").read_text().split()
source = '#include <ngx_config.h>\n#include <ngx_core.h>\n'
source += ''.join(f'extern ngx_module_t {m};\n' for m in modules)
source += 'ngx_module_t *ngx_modules[] = {' + ''.join(f'&{m},' for m in modules) + 'NULL};\n'
source += 'char *ngx_module_names[] = {' + ''.join(f'"{m}",' for m in modules) + 'NULL};\n'
(objs / 'ngx_modules.c').write_text(source)
# Reuse the static HTTP configuration from the earlier experiment.
Path("objs/ngx_auto_headers.h").write_text("""
#define NGX_HAVE_UNISTD_H 1
#define NGX_HAVE_INTTYPES_H 1
#define NGX_HAVE_LIMITS_H 1
""")
features = """
GCC_ATOMIC C99_VARIADIC_MACROS NONALIGNED LITTLE_ENDIAN PREAD PWRITE LOCALTIME_R
CLOCK_MONOTONIC POSIX_MEMALIGN MAP_ANON MSGHDR_MSG_CONTROL FIONBIO FIONREAD
GETADDRINFO SELECT DLOPEN SCHED_YIELD
""".split()
# Windows has no POSIX identity changes. Reject any such request. This
# build runs in the foreground as the launching user, without fork.
config = """
#define NGX_CONFIGURE "POSIX select static HTTP"
#define NGX_COMPILER "FTL family (-O3)"
#define NGX_CPU_CACHE_LINE 64
#define NGX_ALIGNMENT 16
#define NGX_PTR_SIZE 8
#define NGX_SIG_ATOMIC_T_SIZE 4
#define NGX_TIME_T_SIZE 8
#define NGX_SYS_NERR 134
#define NGX_PREFIX "./"
#define NGX_CONF_PREFIX "conf/"
#define NGX_SBIN_PATH "nginx.exe"
#define NGX_CONF_PATH "conf/nginx.conf"
#define NGX_PID_PATH "logs/nginx.pid"
#define NGX_LOCK_PATH "logs/nginx.lock"
#define NGX_ERROR_LOG_PATH "logs/error.log"
#define NGX_HTTP_LOG_PATH "logs/access.log"
#define NGX_HTTP_CLIENT_TEMP_PATH "client_body_temp"
#define NGX_USER "nobody"
#define NGX_GROUP "nobody"
#define NGX_SMP 1
#define setuid(id) (errno = ENOSYS, -1)
#define setgid(id) (errno = ENOSYS, -1)
#define initgroups(name,gid) (errno = ENOSYS, -1)
"""
for i in ("TIME_T", "SIZE_T", "OFF_T"):
    config += f"#define NGX_MAX_{i}_VALUE 9223372036854775807LL\n#define NGX_{i}_LEN 20\n"
config += "".join(f"#define NGX_HAVE_{i} 1\n" for i in features)
if WIN:
    (objs / "ngx_auto_headers.h").write_text("#define NGX_WIN32 1\n")
    config = '\n'.join(l for l in config.splitlines() if l.startswith(("#define NGX_PREFIX", "#define NGX_CONF_",
        "#define NGX_SBIN", "#define NGX_PID", "#define NGX_LOCK", "#define NGX_ERROR_LOG", "#define NGX_HTTP_",
        "#define NGX_CPU", "#define NGX_SMP", "#define NGX_ALIGNMENT"))) + '\n'
    config += """
#define NGX_CONFIGURE "Win32 select static HTTP"
#define NGX_COMPILER "Clang x64 (-O3)"
#define NGX_HAVE_C99_VARIADIC_MACROS 1
#define NGX_HAVE_INET6 1
#define NGX_HAVE_SELECT 1
"""
    files = [p.replace("ngx_select_module.c", "ngx_win32_select_module.c") for p in files if "os/unix" not in p]
    files += sorted(str(p) for p in Path("src/os/win32").glob("*.c") if p.stem not in ("ngx_service", "ngx_stat"))
    opts = ["-DFD_SETSIZE=1024", "-Isrc/os/win32", "-ladvapi32", "-lws2_32"]
else:
    if not NATIVE:
        for label in ("ftftlc", "ftlc"):
            cc = ROOT / "build" / (label if label == "ftftlc" else "ftlc-x64-linux")
            (objs / "ngx_auto_config.h").write_text(config)
            incs = "src/core src/event src/event/modules src/event/quic src/os/unix objs src/http src/http/modules".split()
            sp.run([cc, "-O3", *("-I" + p for p in incs), *files, "objs/ngx_modules.c", "-o", "../" + label + ".exe"], check=True)
    config = config.replace("FTL family", "GCC")
    config = '\n'.join(l for l in config.splitlines() if not l.startswith(("#define setuid", "#define setgid", "#define initgroups"))) + '\n'
    opts = ["-Isrc/os/unix", "-D_GNU_SOURCE", "-ldl"]
(objs / "ngx_auto_config.h").write_text(config)
cc = CLANG if WIN else GCC
incs = "src/core src/event src/event/modules src/event/quic objs src/http src/http/modules".split()
sp.run([cc, "-O3", *("-I" + p for p in incs), *files, "objs/ngx_modules.c", *opts, "-o", "../native.exe"], check=True)
os.chdir(ROOT)
meta["reference"] = sp.check_output([cc, "--version"], text=True).splitlines()[0]
for k in (["native"] if NATIVE else ["ftftlc", "ftlc", "native"]):
    exe = (ROOT / (k + ".exe")).resolve()
    data = exe.read_bytes()
    if WIN:
        pe = int.from_bytes(data[60:64], 'little')
        assert data[pe:pe+6] == b"PE\0\0\x64\x86"
    else:
        assert data[:5] == b"\x7fELF\x02" and data[18:20] == b"\x3e\0"
    info = sp.check_output([exe, "-V"], text=True, stderr=sp.STDOUT).splitlines()
    meta["servers"][k] = dict(info=info, bytes=len(data), sha256=sha(exe))
Path("servers.json").write_text(json.dumps(meta, indent=2))
