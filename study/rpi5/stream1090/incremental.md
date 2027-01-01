# Incremental Stream1090 on Cortex-A76

The opt-in build saved **20.72 ms of process CPU per 1.0005 seconds of RF**
against the frozen compiler. This closes 49.5% of the 41.83 ms gap measured
in the same session. The installed library still uses 21.11 ms less CPU.
Keep the installed decoder in service.

| Build | Median CPU, ms | Middle 50%, ms | CPU above installed |
|---|---:|---:|---:|
| Installed library linked to the file harness | 104.55 | 104.34–104.91 | — |
| Frozen FTFTLC and current default | 146.39 | 146.25–146.49 | 40.0% |
| Earlier lane-mask pass | 138.33 | 138.26–138.49 | 32.3% |
| Updated FTFTLC with lane masks | 125.67 | 125.57–125.79 | 20.2% |

The updated pass used 14.15% less CPU than the frozen compiler and 9.15% less
than the earlier lane-mask pass. It improved on both in all six windows.
Maximum reported RSS was 14.25 MiB for each build.

## Assembly comparison

| Loop | Installed AArch64 | Frozen FTFTLC | Updated FTFTLC |
|---|---|---|---|
| Interleaved unsigned bytes | LD2 and widening arithmetic | Scalar byte loads, shifts and halfword stores | One Q load for eight pairs, AND and USHR to split, SHL and ADD on eight halfwords |
| Linear magnitude | SMULL, SMLAL, SCVTF, vector FSQRT and FMLA | Two scalar square roots per unrolled iteration | SMULL, SMLAL, SCVTF and FSQRT on four lanes, then separate FMUL and FADD |
| Shift registers | Scalar indexed updates | Scalar eight-trip loop | Two groups of four lanes, UZP1 or UZP2 before word shifts, then ADDV to form the mask |

The [byte splitter](../../../src/arch/a64/split_bytes.h) checks all three
memory ranges before widening. The original loop handles overlaps, short
inputs and tails. The [float vectorizer](../../../src/ir/vectorize.cpp)
recognizes integer input and output with explicit intermediate float rounding.
The [lane-mask pass](../../../src/arch/a64/lane_mask.h) moves extraction before
shifts only when the selected word contains every required bit. The I/Q
regression covers all 65,536 byte pairs, misaligned vector starts, lengths
0 through 65 and overlapping buffers. The shift-register test matched GCC
on 4,096 iterations.

## Measurement and correctness

Two rounds rotated and reversed execution order across six evaluation clips
at 2.4 MS/s. Each of the 48 processes ran one warmup and three timed calls.
The table reports 36 timed calls per build, with inclusive quartiles. Every
process exited successfully. Each final output matched the archived reference
in order, including all eight timestamp bytes and 14 payload bytes per record.
A separate check emitted every pass for the installed, default and updated
builds. All four passes per clip matched, including warmup.

| Window | Events | Default, ms | Earlier pass, ms | Updated, ms |
|---|---:|---:|---:|---:|
| 1 | 60 | 146.27 | 138.32 | 125.72 |
| 2 | 41 | 146.37 | 138.50 | 125.90 |
| 3 | 40 | 146.48 | 138.56 | 125.59 |
| 4 | 27 | 146.12 | 138.21 | 125.63 |
| 5 | 44 | 146.49 | 138.28 | 125.63 |
| 6 | 35 | 146.46 | 138.27 | 125.63 |

The 247 events cover 6.003 unique RF seconds. Repeating the clips tests
repeatability. Live throughput and reception range remain unmeasured.

## Reproduction

Use the [private replay workflow](README.md#reproduction-on-the-private-test-host)
in a fresh copy. The [compile script](compile.sh) uses the pinned decoder with
the same demodulation thresholds for all builds. Run the [test script](check.sh)
to exercise both [lane updates](check.c) and [I/Q conversion](iq.c).
Use `-O3 -mcpu=rpi5 -flane-masks` at link time to enable the updated passes.
Omitting the flag reproduced the frozen incremental executable byte for byte.
The earlier pass is a historical comparison. The standard workflow builds
the current default and updated versions. For the all-pass check, remove
the final-pass-only output condition in a scratch copy of the harness and
compare each output with four copies of the corresponding archived records.
