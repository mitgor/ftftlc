# Independent portable cached FIR replay on Raspberry Pi 5

Across **94 independent windows** the optimized portable C build
took **51.375 ms** of median process CPU per 1.0005 seconds of RF. It
used 2.47% less CPU than installed NEON and 6.10% less than
the previous portable build. All **376,188,000 complex output samples**
matched bit-for-bit.

## CPU time per window

| Capture period in 2026 | Windows | Installed, ms | Previous, ms | Optimized, ms | Faster than installed |
|---|---:|---:|---:|---:|---:|
| November–December | 64 | 52.679 | 54.727 | 51.392 | 64 |
| October 25–26 | 30 | 52.665 | 54.665 | 51.336 | 30 |
| Combined | 94 | 52.674 | 54.712 | 51.375 | 94 |

The CPU columns report the median across all timed calls for each build,
with three calls per window. The final column counts windows in which
the optimized build had a lower median than the installed library.
The optimized build saved 1.299 ms against
installed NEON and 3.337 ms against the previous portable build
by overall medians. The median of paired savings against NEON was
1.294 ms. The optimized build also beat the previous portable build on
94 of 94 windows. See [aggregate results](independent.json) for the distributions.

| Build | Middle 50% of all 282 timed calls, ms | Peak RSS, KiB |
|---|---:|---:|
| Installed NEON | 52.610–52.752 | 55,856 |
| Previous portable C | 54.636–54.783 | 54,784 |
| Optimized portable C | 51.299–51.471 | 54,784 |

## How the archive was selected

The executable was frozen at the [12-window trial](portable.md).
This replay used all remaining windows from the
[100-window Stream1090 archive](../stream1090/independent.md) after
excluding six previously used for FIR testing. The other six FIR inputs
were outside that archive. The 94 inputs span 45 UTC dates and
94.047 seconds of RF. They were independent of FIR tuning, although
previously used to test a different processing stage. No filtering used
FIR output or timing. All input hashes matched the archive manifest, the
94 digests were distinct, and the sample intervals were disjoint within
each receiver epoch. The archive is a convenience sample.

## Verification

The [runner](runner.c) converted 2,401,200 UC8 complex input samples per
window. All three builds processed the same data and emitted 4,002,000
complex FP32 results per call. The first call warmed the cache. Only
`rescue_fir_cached` was timed using the process CPU clock. Two batches
of 33 windows and a third of 28 rotated the first build after each input.
Each build ran once per window in a separate process.

All 282 included processes exited successfully. Within each window
the four 32,016,000-byte buffers from the first process matched one another.
The other two processes each produced a byte-identical 128,064,000-byte
stream. This checked **1,128 complete buffers**, including warm-ups,
with no tolerance. The per-window SHA-256 digests also matched all four
calls in a separate Apple Clang build of the portable source with contraction,
loop vectorization and SLP disabled. The comparison covers 752,376,000 FP32
components before counting repetitions. This test measures FIR samples
and CPU time. It does not measure end-to-end receiver performance.

Each batch also checked 6,125 [boundary cases](edges.c), including
misaligned buffers and partial blocks, against the installed library.
The [standalone test](check.c) exercised all 24 taps individually and
matched GCC with contraction disabled on 256 deterministic rounds.

The Pi used temporary RAM storage, private devices and networking, core 3,
nice 19, a 35% quota, a 1 GiB memory cap and a 240-second deadline per
batch. Other benchmarks triggered pauses. The Pi was shared and a
reference process briefly overlapped the final batch. These timings
measure CPU consumption under that load. Only complete three-build
comparisons were kept. The six omitted process records had the same
output hashes as the reruns. All 177 manifest entries verified locally
and on the Pi before cleanup. Receiver counters advanced, the five
monitored services retained their PIDs and the guard checks stayed clear.
The installed FIR library hash stayed unchanged.

## Reproduction

See the [binary hashes](portable.md) and [build procedure](README.md#offline-reproduction). The previous
portable compiler is available at `1d94259` and the optimized compiler
at `9e5bdf5`. Use the current verification script with these compilers.
Clean builds reproduced the benchmark executables. In an
isolated AArch64 scratch directory with a copy of the reference library,
run `sh verify.sh --portable --once /path/to/batch/*.uc8` separately
for each batch. The wrapper prints individual CPU seconds to stderr.
The original recordings and process logs remain private.
