"""Log total host utilization every two seconds on Windows."""

import ctypes as ct
from pathlib import Path
import time


def snap():
    v = (ct.c_ulonglong * 3)()
    if not ct.windll.kernel32.GetSystemTimes(*[ct.byref(v, 8 * i) for i in range(3)]):
        raise ct.WinError()
    return v[0], v[1] + v[2]


a = snap()
for i in range(1200):
    if Path("done").exists():
        break
    time.sleep(2)
    b = snap()
    print(
        time.strftime("%H:%M:%S"), round(100 * (1 - (b[0] - a[0]) / (b[1] - a[1])), 1), flush=True
    )
    a = b
