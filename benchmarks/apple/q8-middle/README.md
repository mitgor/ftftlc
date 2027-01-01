# Short Q8 dot products on Apple M4 Max

[All 15 results](results.md) · [Six lengths](results.md#q8-by-block-count) · [Four cleanup cases](results.md#q8-cleanup-groups) · [Disassembly](loops.asm) · [Standard counters](run.json) · [Unfiltered repeat](control.json)

FTFTLC now handles two blocks in **4.02 cycles**, down from 6.03 in [the prior compiler](https://github.com/mitgor/ftftlc/commit/3d0c618d47437f431a88fa7300d4323a087e67d2). Apple Clang and GCC each took 5.03 cycles. The direct pair also helps at three blocks. One block held at 3.02 cycles. The full 256-block workload retained its lead over Clang and GCC.

Across the [15 standard workloads](results.md) FTFTLC used less median CPU time, fewer cycles and fewer retired instructions than FTLC, Apple Clang and GCC on every workload. The standard Q8 input has 256 blocks. The shorter calls are separate diagnostics.

The [C++ kernel](../../compute/kernels.cpp) computes the integer part of a llama.cpp Q8_0 dot product. Each output sums 32 signed byte products. The full input uses two 8 KiB planes and produces 256 independent 32-bit outputs. These measurements exclude scaling and model inference.

## Short calls

| Blocks | FTFTLC ns | Prior ns | Clang ns | GCC ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 1.166 | 1.166 | 1.555 | 1.556 | 3.02 | 3.02 | 4.03 | 4.03 |
| 2 | 1.564 | 2.341 | 1.953 | 1.952 | 4.02 | 6.03 | 5.03 | 5.03 |
| 3 | 2.140 | 2.381 | 2.389 | 2.386 | 5.43 | 6.04 | 6.05 | 6.04 |
| 31 | 17.301 | 17.261 | 16.937 | 17.062 | 44.22 | 44.27 | 43.45 | 43.79 |

At two blocks the median CPU time fell by **33.19%** versus the previous build. It was 19.90% lower than Clang and 19.88% lower than GCC. At three blocks the reductions were **10.09%**, 10.42% and 10.30% respectively. Both lengths beat all three controls in all ten [paired samples](lengths.json). Percentages use unrounded medians.

**31 blocks remain a weak point.** Even with seven fewer instructions and one fewer store, the new build took 0.23% longer than the previous one by median CPU time. It used slightly fewer cycles. It trailed Clang by 2.15% and GCC by 1.40% in CPU time, losing all ten pairs against both.

The [supplemental run](results.md#q8-cleanup-groups) measured the cleanup groups separately. At four blocks both FTFTLC builds used 8.05 cycles. At eight blocks the new build took **4.67% more CPU time** and used 14.08 cycles against 13.45 previously. It lost all ten pairs. In a short pilot, testing for an exact exit after eight recovered about a cycle there but cost several cycles at 256 blocks. The selected schedule keeps an early exit after four.

At 12 and 15 blocks the new build used **7.73% and 6.49% less CPU time** than prior FTFTLC, winning every pair. Clang and GCC still had lower medians at all four supplemental sizes. CPU frequency varied enough that 15 blocks took more cycles but less CPU time than 12 in these separate tests.

## Full 256-block workload

| Median per call | FTFTLC | Prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Process CPU ns | 99.93 | 99.98 | 105.44 | 104.34 |
| Cycles | 346.82 | 346.65 | 361.73 | 360.39 |
| Retired instructions | 1,274.45 | 1,272.44 | 2,830.52 | 2,834.53 |

At full size FTFTLC used **5.22% less CPU time than Clang** and **4.22% less than GCC**. The change from prior FTFTLC is inconclusive. The median fell by 0.045% and cycles rose by 0.049%. The new compiler used less CPU time in four of ten [paired samples](results.md#paired-q8-cpu-time-in-ns-per-call). Relative median absolute deviation in CPU time was 2.08% for the new build and 2.09% for the control. Including batches with migrations gave 99.93 ns and 100.20 ns respectively.

The Mac was running other CPU-intensive jobs. In the [separate unfiltered run](results.md#continuous-q8-control), FTFTLC took 139.90 ns against 139.63 ns previously, 147.49 ns for Clang and 146.95 ns for GCC. Performance cores accounted for 97.04% of FTFTLC instructions in that repeat. The two FTFTLC builds differ by less than 0.2% in CPU time there.

The [four-worker repeat](results.md#q8-by-block-count) measured 127.70 ns per 256 blocks against 127.65 ns for prior FTFTLC, 133.34 ns for Clang and 132.77 ns for GCC. FTFTLC won five of ten pairs against the prior build. At 255 blocks, median CPU time fell from 130.30 to 129.97 ns. Both sizes beat Clang and GCC in every pair.

## What the assembly does

The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) handles both signed and unsigned 32-byte dot products. The fast path at `-O3` requires separate global input and output storage, capacity for at least 64 blocks and a proven upper bound. The original loop guard excludes zero. Unknown overlap keeps its runtime checks and scalar fallback. The Cortex-A76 schedule remains separate.

### Two and three blocks

The [previous entry](loops.asm#L303) bypassed setup for one block. For two blocks it calculated an aligned count of zero twice, then tested whether it had a pair to process. The [new entry](loops.asm#L3) takes the same branch for a single block. It then compares the count with three, before rounding or setting up stream pointers.

The [direct pair](loops.asm#L263) uses four `LDP` instructions to load exactly 64 bytes from each plane. Two independent accumulators each consume two `SDOT` instructions. The first `ADDP` combines adjacent lanes within each accumulator. The second finishes both sums and duplicates the result in the upper half. A single `STR D` writes only the two low words. All of these instructions preserve the compare flags, so `B.NE` can exit at two without another comparison. At three, execution falls through to the [shared last block](loops.asm#L279) with index two. Its `STR S` preserves the integer bits.

[Clang](loops.asm#L556) and [GCC](loops.asm#L581) each finish one output per loop iteration. They load one plane with an `LDP` and the other with two `LDR` instructions. Each iteration has two dependent `SDOT` instructions, an `ADDV` and one 32-bit store. Clang counts down and uses a lane store. GCC compares the output cursor to an end pointer.

### Remainders and full trips

For 31 blocks both builds [enter the second half](loops.asm#L98) of the 32-block body, which handles the first 16. The [old cleanup](loops.asm#L477) made three trips through a four-block loop. The [new cleanup](loops.asm#L179) tests the low bits of the original count. For 15 remaining blocks it executes groups of eight, four, two and one. The eight-block group advances the input pointers with eight four-register loads and writes eight results with one [paired vector store](loops.asm#L220). The four-block group can exit immediately when no pair or single remains. Each group stops loading at its own boundary.

| Blocks | Prior instructions | New instructions | Prior stores | New stores |
|---:|---:|---:|---:|---:|
| 1 | 14 | 14 | 1 | 1 |
| 2 | 33 | 22 | 1 | 1 |
| 3 | 44 | 34 | 2 | 2 |
| 31 | 197 | 190 | 6 | 5 |
| 255 | 1,289 | 1,282 | 20 | 19 |
| 256 | 1,263 | 1,265 | 16 | 16 |

These counts follow the executed path from the count guard to the common exit in the [two FTFTLC listings](loops.asm). They exclude the worker repeat loop. A paired or multiple-register store counts as one instruction. The static region grew by 54 instructions (216 bytes).

At 256 blocks the [new loop](loops.asm#L21) and [prior loop](loops.asm#L319) have identical instructions and operands up to the relocated back edge. Each trip executes 156 instructions, including 32 four-register loads, 64 signed dot products, 24 pairwise additions and two four-register stores. Eight trips execute 1,248 loop instructions against 2,816 for either Clang or GCC. The extra entry comparison and branch run once per call.

## Verification and measurement

The control is [main at 3d0c618](https://github.com/mitgor/ftftlc/commit/3d0c618d47437f431a88fa7300d4323a087e67d2), the merge of PR #15. It combines the [staggered loads](../q8-ahead/README.md) with the [16-block entry point](../../../study/apple_compress/README.md#q8). The benchmark sources, fixtures, FTLC, Clang and GCC workers and the FTFTLC C and native workers match the [PR #15 study](../../../study/apple_compress/run.json) by SHA-256. The C++ worker contains Q8 and Sobel.

The [prefix test](../q8_lengths.py) compares every output byte at counts 1 through 256 with an independent reference. The [signed and unsigned tests](../../../study/apple_pair/remainders.c) cover counts 0 through 258 with a 257-block limit, an odd gap between planes and sentinel words after the output. They check extreme values and the exact store widths on short inputs. The [assembly checks](../../compute/check-macos.sh) verify both wide groups and the shorter paths.

The [standard run](../batches.py) starts five workers at `-O3`. Each warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms. Each sample collects at least two CPU seconds from batches with at least 99% of instructions on performance cores. macOS controls placement. All batches are archived, including migrations. The workers check output before and after timing and the return sum of each batch.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six-length comparison](results.md#q8-by-block-count) and [cleanup measurements](results.md#q8-cleanup-groups) run four workers with the standard performance-core rule. Each reported time averages repeated calls within a sample and takes the median across samples. These are throughputs on resident data including worker overhead. Compare concurrent workers within a run because frequency and scheduling vary.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the control separately, then run these commands from the repository root.

```sh
git worktree add --detach build/q8-control 3d0c618
sh build/q8-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/batch_report.py --q8-middle --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. On any host run `python3 benchmarks/apple/batch_report.py --q8-middle` to verify the archived hashes, assembly, counters and tables.
