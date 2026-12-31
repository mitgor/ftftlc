# Apple Silicon FIR vectorization and byte counting at `-O3`

The new FTFTLC build used **89.2% fewer retired instructions** for the FIR filter and **15.4% fewer** for the histogram. The filter ran **6.31×** as fast as in the previous run. The histogram ran **1.19×** as fast. In this run FTFTLC used **16.9% less CPU time than Clang** on the filter and **9.4% less** on the histogram.

![Median worker CPU times by workload](../../benchmarks/results/cpu.svg)

[All 200 samples](../../benchmarks/results/sustained.json) · [CPU and elapsed quartiles](../../benchmarks/results/summary.md) · [How to run the benchmarks](../../benchmarks/README.md) · [Compiler changes](../../src/arch/a64/word_loops.h)

## Changes against the previous FTFTLC

| Task | Previous instructions | New instructions | Previous µs | New µs | Previous / new CPU time |
|---|---:|---:|---:|---:|---:|
| 16-tap FIR | 248,913 | 26,832 | 8.584 | 1.360 | 6.31× |
| Byte histogram | 82,130 | 69,491 | 2.998 | 2.509 | 1.19× |
| Decimal parsing | 92,584 | 92,584 | 4.175 | 4.313 | 0.97× |
| Heapsort | 175,936 | 175,944 | 9.499 | 9.837 | 0.97× |
| Gzip round trip | 686,159 | 686,159 | 49.906 | 53.308 | 0.94× |

Each row covers one complete task. The [previous run](https://github.com/mitgor/ftftlc/blob/bf81ac3be7784bd690fc9f0343fb825fc3327c21/benchmarks/results/sustained.json) and this run used identical benchmark sources, input and expected output hashes, and the same three comparison executables. [The comparison script](compare.py) checks those conditions. The previous and current runs took place separately. CPU frequency, temperature, process placement and code layout can all affect timing. Heapsort took 9.837 µs here versus 9.499 µs previously, and upstream FTLC took 9.443 µs in this run. The two FTFTLC workers contain identical 496-byte heapsort bodies at different addresses (`0x100001920` and `0x100001e70`). Timing alone cannot isolate the cause. The 104-byte decimal parser was also unchanged.

## Four-way results on the M4 Max

| Task · retired instructions | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| 16-tap FIR | 26,832 | 248,913 | 37,796 | 232,594 |
| Byte histogram | 69,491 | 82,130 | 82,052 | 90,253 |
| Decimal parsing | 92,584 | 92,584 | 145,816 | 147,861 |
| Heapsort | 175,944 | 175,932 | 169,035 | 206,461 |
| Gzip round trip | 686,159 | 1,541,379 | 1,767,073 | 1,660,172 |

| Task · CPU µs | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| 16-tap FIR | 1.360 | 8.578 | 1.635 | 7.027 |
| Byte histogram | 2.509 | 2.984 | 2.771 | 2.852 |
| Decimal parsing | 4.313 | 4.292 | 5.520 | 5.963 |
| Heapsort | 9.837 | 9.443 | 11.379 | 11.362 |
| Gzip round trip | 53.308 | 145.628 | 128.285 | 116.848 |

| Task · elapsed µs | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| 16-tap FIR | 1.366 | 8.581 | 1.636 | 7.035 |
| Byte histogram | 2.510 | 2.985 | 2.773 | 2.861 |
| Decimal parsing | 4.315 | 4.293 | 5.524 | 5.965 |
| Heapsort | 9.936 | 9.446 | 11.383 | 11.424 |
| Gzip round trip | 53.323 | 145.683 | 128.337 | 116.885 |

| Task · cycles | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| 16-tap FIR | 5,395 | 34,340 | 6,557 | 27,905 |
| Byte histogram | 10,066 | 12,002 | 11,070 | 11,344 |
| Decimal parsing | 18,496 | 18,241 | 22,322 | 24,162 |
| Heapsort | 38,700 | 37,866 | 44,835 | 44,822 |
| Gzip round trip | 212,978 | 577,089 | 510,742 | 469,001 |

FTLC is the unmodified upstream 0.5.9 release. The other controls are Apple Clang 21.0.0 and GNU GCC 16.2.0. The workloads are single-threaded, use hot data and check the full output before and after timing. Each workload and compiler gets at least three CPU seconds to warm up followed by ten consecutive samples of at least two CPU seconds each. Each cell reports the median of the per-iteration ratios. Process counters include the worker loop, indirect calls and worker-side pipe operations.

## FIR filter

The [earlier loop](https://github.com/mitgor/ftftlc/blob/bf81ac3be7784bd690fc9f0343fb825fc3327c21/benchmarks/results/asm/ftftlc-fir.asm) computed one result through a chain of scalar multiplies and adds, reloading the same coefficients for the next output. The new [ARM64 lowering](../../src/arch/a64/codegen.cpp) recognizes the unrolled integer sum of products after loop optimization. Its input is compiler IR. It checks contiguous offsets, matching coefficient offsets and a single destination store. The matcher supports 2 to 16 taps when those operations are exposed, with an optional constant bias and logical right shift. The emitted code takes the coefficients from the caller at runtime.

Four accumulators each hold four adjacent outputs. In the 16-tap case two paired loads fetch all coefficients into `v16` through `v19` before the loop. Each input window feeds all the accumulators that need it. For instance, the vector starting at sample 13 contributes to groups starting at samples 0, 4, 8 and 12. These five consecutive instructions use taps 13, 9, 5 and 1.

```asm
ldur    q25, [x11, #0x34]
mla.4s  v21, v25, v19[1]
mla.4s  v22, v25, v18[1]
mla.4s  v23, v25, v17[1]
mla.4s  v24, v25, v16[1]
```

The [NEON encoder](../../src/arch/a64/neon_form.h) selects one coefficient lane for each vector multiply or multiply-accumulate. See Arm's [NEON intrinsic reference](https://arm-software.github.io/acle/neon_intrinsics/advsimd.html) for `vmulq_laneq_u32` and `vmlaq_laneq_u32`. The output uses wrapping 32-bit arithmetic, adds the bias and applies the logical shift. The intermediate sum can wrap even when the final output is small.

The hot loop at `0x100001b88` has 105 instructions for 16 outputs. It performs 4 vector multiplies and 60 vector multiply-accumulates using 28 input vectors. The 4,080-output task runs 255 passes, giving 26,775 instructions in the loop. Setup, exit and worker overhead account for the remainder. There are no stack spills in this function.

The fast path checks the output range against both read ranges and checks that the 32-bit index plus the last tap cannot wrap. Overlap, short buffers and leftover elements use the original scalar loop. This preserves store-to-load dependencies when a caller filters in place. The final vector reads exactly through the last scalar sample required.

[FTFTLC listing](../../benchmarks/results/asm/ftftlc-fir.asm) · [FTLC](../../benchmarks/results/asm/ftlc-fir.asm) · [Clang](../../benchmarks/results/asm/clang-fir.asm) · [GCC](../../benchmarks/results/asm/gcc-fir.asm)

## Byte histogram

Four unpredictable updates per input word can hit the same counter. Simply batching loads before stores could lose increments. An early experiment replaced shifts with individual byte loads and kept all updates ordered. That reduced retired instructions but increased CPU time in the pilot. The selected version assigns each of the four byte positions a separate set of 256 counters. The first uses the destination and the other three use stack storage. The merge adds corresponding 32-bit lanes with NEON.

```asm
ldp   x8, x7, [x14]
ldp   x6, x14, [x14, #0x10]
and   x5, x8, #0xff
ldr   w4, [x2, x5, lsl #2]
add   w4, w4, #0x1
str   w4, [x2, x5, lsl #2]
ubfx  x5, x8, #8, #8
ldr   w4, [x9, x5, lsl #2]
add   w4, w4, #0x1
str   w4, [x9, x5, lsl #2]
```

The main loop at `0x100001818` counts 32 bytes in 134 instructions. Across 16 KiB, 512 trips give 68,608 instructions before initialization, merging, guards, exit and worker overhead. The independent counters also preserve multiplicities when all 32 bytes are equal.

The [optimizer](../../src/ir/pipeline.cpp) checks the loop before the generic vectorizer rewrites the preceding zero fill. It requires a full 256-word clear at a stable base, one ordinary input load and the four matching read-increment-write sequences, with no escaping loop values. A runtime test requires at least 512 input words and disjoint input and bin ranges. The shared scalar loop handles overlap, short inputs and the last zero to seven words. Both transformations leave unmatched code alone.

[FTFTLC listing](../../benchmarks/results/asm/ftftlc-histogram.asm) · [FTLC](../../benchmarks/results/asm/ftlc-histogram.asm) · [Clang](../../benchmarks/results/asm/clang-histogram.asm) · [GCC](../../benchmarks/results/asm/gcc-histogram.asm)

## Space and validation

The throughput improvements cost code space. From function entry through the last instruction, excluding trailing alignment, the FIR routine grew from **260 to 800 bytes** and the histogram from **180 to 956 bytes**. The histogram also reserves **3,072 bytes of additional stack**, including for short calls in this build. The optimizer limits the counter transformation to one loop per function. These changes apply to the native Apple Silicon speed build. The other ten benchmark configurations retain their existing guest counts.

[The disassembly check](inspect_code.py) verifies the four worker hashes. For FTFTLC and FTLC it rebuilds with symbols and verifies the entire executable text and its address against the timed executable before extracting listings. The final compiler includes an extra check for varying table bases during initialization. Both that build and a self-hosted rebuild reproduced the complete timed FTFTLC worker byte for byte.

[The native tests](probes.c) compare 4,160 complete memory images with Apple Clang at `-O0`. These include changing tap counts, bias, shift, arbitrary 32-bit values, repeated bytes, in-place writes, aliasing coefficients and partial clears. [Guard-page tests](validate.py) run the two compiled ARM64 routines in Unicorn on 186 additional cases. Inputs, coefficients and outputs end at unmapped pages. Independent Python oracles verify the results, input preservation and preceding guards. The [gzip regression checks](../apple/check.py) also passed all 4,097 input lengths from zero through 4,096, including alias and CRC checks. All published times and retired instruction counts above come from physical hardware.

## Reproduction

Use the [benchmark prerequisites](../../benchmarks/README.md#reproduce) from the repository root with the Python environment activated. The commands below run the native suite, keep the published guest data and update the generated reports. Keep the CPU otherwise idle while timing.

```sh
sh build.sh
python3 study/prepare.py
python3 benchmarks/apple.py
python3 benchmarks/suite/native_run.py
python3 benchmarks/report.py --write
python3 benchmarks/suite/report_suite.py --write
python3 study/word_loops/inspect_code.py --write
python3 study/word_loops/validate.py
```

To reconstruct the comparisons for the published checkout, run `python3 study/word_loops/compare.py` with the previous commit available locally. This command uses only Git and the Python standard library. The strict comparison requires the reference host and comparison executable hashes. The native tests and guard-page checks can also run separately from that historical comparison.
