# Apple Silicon FIR and base-128 decoding

[All 15 results](results.md) · [Chart](comparison.svg) · [CSV](apple.csv) · [ARM64 assembly](loops.asm) · [Previous measurements](../cpu/results.md)

On an Apple M4 Max, locked FTFTLC had the lowest median process CPU time, cycles and retired instructions among the four compilers on all 15 unchanged workloads. Its geometric mean speedups in CPU time were 2.73× over FTLC 0.6.2, 2.13× over Apple Clang 21 and 2.51× over GCC 16.2. Q8 had the narrowest CPU lead at 4.39% over GCC.

| Task | Locked FTFTLC | Native Clang | CPU reduction | Cycles, FTFTLC / Clang | Instructions, FTFTLC / Clang |
|---|---:|---:|---:|---:|---:|
| FIR | 1.2939 µs | 1.8593 µs | 30.41% | 4,721 / 6,793 | 25,075 / 37,799 |
| Varints | 1.7951 µs | 3.4209 µs | 47.52% | 6,859 / 12,904 | 37,193 / 103,684 |

Plain FTFTLC also uses the new code at `-O3`. Its geometric mean CPU time was within 0.02% of the locked build. The locked ten-kernel worker grew from 249,072 to 265,584 bytes. Its Mach-O `__text` section grew by 512 bytes, from 206,272 to 206,784. That pushed the `__TEXT` segment across a 16 KiB alignment boundary. The default executable was 166,512 bytes. Locking also selects a larger lookup loop.

The [paired measurements](results.md#same-session-controls) compare the previous and current locked builds running together. FIR used **13.22% less CPU time, 13.22% fewer cycles and 6.56% fewer instructions**. Varints used **38.13% less CPU time, 38.35% fewer cycles and 31.67% fewer instructions**.

## FIR with mirrored coefficients

The [Windows version](../windows/fir/README.md) shares each broadcast across two independent AVX-512 vectors. Apple Silicon has 128-bit NEON vectors. The previous ARM64 backend already kept four independent vectors of four outputs in flight. Increasing this to eight vectors in a trial caused stack spills and lost the throughput gain. We kept four and reduced the number of multiplies.

The [ARM64 pass](../../src/arch/a64/word_loops.h) now tries the existing Cortex-A76 symmetry check on Apple Silicon for eight- and sixteen-tap filters. The check runs once after proving the output range is disjoint from both input ranges, the input indices cannot wrap and at least one full group fits. For each matching pair of weights, it replaces two products with one.

```text
a × w + b × w = (a + b) × w   modulo 2³²
```

This identity preserves the unsigned wraparound of the [C loop](../../benchmarks/suite/kernels.c), including when the pre-add overflows. We still apply the bias before the logical right shift. Nonmatching coefficients take the original vector path. Possible aliasing, short inputs and the final remainder retain the scalar order.

For every four taps, the new schedule visits word offsets in order 0, 3, 2, 1. Mirroring pairs 0 with 3 and 2 with 1. Finishing each pair together limits the number of live input vectors. A separate base address for each offset leaves displacements divisible by 16, so adjacent NEON vectors can load together using `ldp`. The table counts only the main loop, including its backedge.

| 16-tap loop | Outputs per trip | Vector loads, paired + single | Vector multiplies including MLA | Instructions per trip |
|---|---:|---:|---:|---:|
| Previous locked FTFTLC | 16 | 2 + 24 | 64 | 105 |
| Locked FTFTLC with mirrored coefficients | 16 | 12 + 4 | 32 | 98 |
| Native Apple Clang 21 | 4 | 1 + 14 | 16 | 37 |

Both FTFTLC loops load 28 vectors. The new loop exchanges half of its multiplications for additions. The [full call counts](results.md) also include the runtime checks and worker overhead.

The asymmetric control changes one of the two center coefficients in a separate input copy and recomputes every expected output. The new build used 0.29% more CPU time and 0.41% more cycles. The time difference was smaller than the median absolute deviation for either build. The large improvement on the standard filter depends on its symmetry.

## Varints and continuation bits

The [input](../../benchmarks/extended/cases.py) contains 3,072 unsigned values in 7,264 bytes. Each byte contributes seven low bits. The upper bit signals that another byte follows. We adapted the separate Windows exits so a completed value can go straight to its store with a known byte count.

On Apple Silicon the [decoder](../../src/arch/base128.h) keeps the continuation bit in the partial result. An ARM64 bitfield insert replaces that bit and everything above it with the next zero-extended byte. The first two byte tests now look like this.

```asm
ldrb    w13, [x12]
tbz     w13, #7, one_byte
ldrb    w14, [x12, #1]
bfi     w13, w14, #7, #25
tbz     w14, #7, two_bytes
```

The other inserts start at bits 14, 21 and 28. Only four bits of the fifth byte fit in a 32-bit result, so the final branch tests the original byte. Five continuation bits restart that value in the scalar loop without a store. The fast loop requires five bytes remaining and never reads the next value across a store. The [assembly](loops.asm) grows from 40 to 46 instructions in the fast region, while each value uses only one of the five exits.

The [order diagnostic](../../benchmarks/native10/order.py) takes the same 3,072 values, shuffles them once, then groups them by encoded length. With four concurrent workers, locked FTFTLC and Clang took 5.0593 and 7.4238 µs per shuffled call, and 3.0206 and 4.9866 µs per grouped call respectively. FTFTLC retired almost the same number of instructions on both orders, yet the shuffled case needed 13,437 cycles versus 7,492 grouped. This is consistent with higher branch prediction costs. We did not measure branch misses directly. Both inputs repeat after warmup.

## Measurements

We built [da5e8a4](https://github.com/mitgor/ftftlc/commit/da5e8a47f58c) on an Apple M4 Max. The entire `benchmarks/` tree matches [the merge of PR 37](https://github.com/mitgor/ftftlc/commit/571597ddc90e). Input, reference, source and comparison compiler hashes match the [previous native experiment](../cpu/raw/apple.json).

The [runner](../cpu/run_native.py) starts five workers together and rotates their launch order. Default and locked FTFTLC come from the same compiler. FTLC 0.6.2, Apple Clang 21.0.0 and GCC 16.2.0 use `-O3 -mcpu=native`. All five consume the same fixtures, with a full output check before and after timing.

The [macOS counters](../../benchmarks/suite/counters.c) return process user and system time, retired instructions, performance-core instructions and CPU cycles. The [sampler](../../benchmarks/apple/batches.py) warms up each worker for three CPU seconds, synchronizes at sample boundaries, then collects ten samples of at least two accepted CPU seconds each. It targets 5 ms batches and excludes batches with less than 99% of instructions on performance cores. This does not pin threads or fix clock frequency. Shared power, caches and scheduling can still change times. For example, the new varint loop took about 6,860 cycles per call in both the main run and the paired control, yet its median time changed from 1.80 to 2.44 µs. This is consistent with different effective clock rates.

We report medians of per-call values. The CSV includes median absolute deviation as a percentage of the CPU median, elapsed time for accepted batches and cycles in `cycle_units`. Compare workers within a run. The two-worker and four-worker controls have different background load from the main five-worker run.

## Reproduction

Follow the [native setup](../cpu/README.md#reproduce-the-comparison). Keep the previous compiler built from `571597d` as `build/before` in the new checkout to reproduce the paired controls.

```sh
sh build-macos.sh
python3 study/prepare.py
python3 study/cpu/check.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
python3 study/apple_fir/control.py
```

The [guard-page tests](../windows/fir/bounds.c) include every remainder, wrapping products, mirrored and nearly mirrored weights, truncated encodings, a fifth continuation and overlapping buffers. The [control script](control.py) checks executable hashes before timing and uses a separate directory for alternate inputs. The official files remain untouched.

Measurements land in `build/cpu/run.json` and `build/cpu/control.json`. To verify the archived samples and rebuild the reports, run `python3 study/windows/fir/report.py --apple` from the repository root. Add `--write` to update the chart, tables and CSV.
