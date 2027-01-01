"""Per-worker user-space PMU group for the ARM64 Linux benchmark."""

from contextlib import ExitStack, contextmanager
import ctypes
import os
import struct
import time


@contextmanager
def counters(pid):
    # Linux arm64 perf_event_open, PERF_TYPE_HARDWARE, PERF_ATTR_SIZE_VER0.
    # Group cycles and instructions so they cover exactly the same interval.
    libc = ctypes.CDLL(None, use_errno=True)
    clock = ctypes.c_int()
    error = libc.clock_getcpuclockid(pid, ctypes.byref(clock))
    if error:
        raise OSError(error, os.strerror(error))
    leader = -1
    with ExitStack() as stack:
        for event in (0, 1):  # PERF_COUNT_HW_CPU_CYCLES, INSTRUCTIONS
            read_format = 8 | 1 | 2  # GROUP | TOTAL_TIME_ENABLED | TOTAL_TIME_RUNNING
            flags = (1 << 5) | (1 << 6)  # exclude_kernel, exclude_hv
            attr = struct.pack("<II5Q16x", 0, 64, event, 0, 0, read_format, flags)
            fd = libc.syscall(241, attr, pid, -1, leader, 8)  # PERF_FLAG_FD_CLOEXEC
            if fd < 0:
                error = ctypes.get_errno()
                raise OSError(error, "perf_event_open: " + os.strerror(error))
            stack.callback(os.close, fd)
            if leader == -1:
                leader = fd

        def read():
            cpu_ns = time.clock_gettime_ns(clock.value)
            nr, enabled, running, cycles, instructions = struct.unpack(
                "<5Q", os.read(leader, 40)
            )
            if nr != 2 or enabled != running:
                raise RuntimeError("Incomplete or multiplexed Pi hardware counters")
            return cpu_ns, instructions, cycles, 0, time.perf_counter_ns()

        yield read
