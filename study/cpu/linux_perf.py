"""Per-worker Linux x86-64 userspace counters for the native suite."""

from contextlib import contextmanager, ExitStack
import ctypes as ct
import os
import platform
import struct
import sys
import time

if sys.platform != "linux" or platform.machine() != "x86_64":
    raise RuntimeError("The syscall number below requires Linux x86-64")

libc = ct.CDLL(None, use_errno=True)
libc.syscall.restype = ct.c_long


def event(pid, config, leader=-1):
    # perf_event_attr, VER0. PERF_TYPE_HARDWARE, group reads with time_enabled
    # and time_running. Exclude kernel and hypervisor, count just one thread.
    attr = (ct.c_uint64 * 8)(64 << 32, config, 0, 0, 1 | 2 | 8, 32 | 64)
    fd = libc.syscall(298, ct.byref(attr), pid, -1, leader, 8)  # PERF_FLAG_FD_CLOEXEC
    if fd < 0:
        raise OSError(ct.get_errno(), "perf_event_open requires user hardware counters")
    return fd


@contextmanager
def counters(pid):
    clock = ct.c_int()
    error = libc.clock_getcpuclockid(pid, ct.byref(clock))
    if error:
        raise OSError(error, os.strerror(error))
    with ExitStack() as stack:
        leader = event(pid, 1)  # PERF_COUNT_HW_INSTRUCTIONS
        stack.callback(os.close, leader)
        stack.callback(os.close, event(pid, 0, leader))  # PERF_COUNT_HW_CPU_CYCLES

        def read():
            cpu = time.clock_gettime_ns(clock.value)
            nr, enabled, running, instructions, cycles = struct.unpack("5Q", os.read(leader, 40))
            if nr != 2 or enabled != running:
                raise RuntimeError("Incomplete or multiplexed perf counter group")
            return cpu, instructions, cycles, 0, time.perf_counter_ns()

        yield read


if __name__ == "__main__":
    # Compile perf_check.c as build/loop.so. Subtract a short run to remove
    # most of the fixed Python/ctypes call overhead.
    loop = ct.CDLL("./build/loop.so").check
    loop.argtypes = [ct.c_int]
    loop.restype = None
    with counters(os.getpid()) as read:
        for i in range(3):

            def instructions(n):
                start = read()
                loop(n)
                return read()[1] - start[1]

            small = instructions(1_000_000)
            large = instructions(101_000_000)
            print(small, large, large - small)
            if abs(large - small - 200_000_000) > 20_000:
                raise RuntimeError("Unexpected count on two-instruction loop")
