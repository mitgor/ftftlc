"""Cross-build the upstream POSIX static-file server on Windows with FTFTLC."""
import os
from pathlib import Path
import subprocess as sp
import sys

here = Path(__file__).resolve().parent
cc = Path(sys.argv[1]).resolve()
name = cc.stem.upper()
if name not in ("FTLC", "FTFTLC"):
    raise SystemExit("Pass ftlc.exe or ftftlc.exe")
os.chdir("nginx-1.31.11")
Path("objs").mkdir(exist_ok=True)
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
Path("objs/ngx_auto_config.h").write_text(config)
modules = (here / "modules.txt").read_text().split()
s = "#include <ngx_config.h>\n#include <ngx_core.h>\n"
s += "".join(f"extern ngx_module_t {m};\n" for m in modules)
s += "ngx_module_t *ngx_modules[] = {" + "".join(f"&{m}," for m in modules) + "NULL};\n"
s += "char *ngx_module_names[] = {" + "".join(f'"{m}",' for m in modules) + "NULL};\n"
Path("objs/ngx_modules.c").write_text(s)
files = (here / "sources.txt").read_text().split()
incs = "src/core src/event src/event/modules src/event/quic src/os/unix objs src/http src/http/modules".split()
os.environ.update(FTLC_NOCACHE="1", FTLC_UNIT_JOBS="6")
sys.exit(sp.call([cc, "-O3", *("-I" + i for i in incs), *files, "objs/ngx_modules.c", "-o", "nginx.exe"]))
