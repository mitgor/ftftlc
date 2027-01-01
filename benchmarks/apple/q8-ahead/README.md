# Q8 on the Apple M4 Max at one and 256 blocks

[All 15 results](results.md) · [Six lengths](results.md#q8-by-block-count) · [Disassembly](loops.asm) · [Standard counters](run.json) · [Continuous control](control.json) · [Length counters](lengths.json)

The [C++ kernel](../../compute/kernels.cpp) computes the integer part of a llama.cpp Q8_0 dot product. Each output sums 32 signed byte products. At full size that means two 8 KiB input planes and 256 independent 32-bit outputs. The measurements exclude scale factors and inference.

Across the [15 standard workloads](results.md) FTFTLC had the lowest median CPU time, cycles and retired instructions against FTLC, Apple Clang and GCC on every workload. The standard Q8 input has 256 blocks. A [separate test](results.md#q8-by-block-count) covers one block and five other lengths.

## One-block comparison

| Median per call | FTFTLC | Prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Process CPU ns | 1.02 | 2.04 | 1.36 | 1.36 |
| Cycles | 3.01 | 6.03 | 4.02 | 4.02 |
| Retired instructions | 23.01 | 36.02 | 25.02 | 29.02 |

The direct path reduced CPU time by **49.89%** relative to the prior compiler and won all ten paired samples. It saved 24.98% against Clang and 25.17% against GCC. Percentages use unrounded medians. These are averages per call over repeated independent calls, so they measure throughput including worker overhead.

## Full-size comparison

| Median per 256 blocks | FTFTLC | Prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Process CPU ns | 107.73 | 109.28 | 112.84 | 112.29 |
| Cycles | 347.07 | 352.74 | 362.57 | 361.55 |
| Retired instructions | 1,271.29 | 1,269.30 | 2,831.53 | 2,835.42 |

The new build used less CPU time and fewer cycles than the prior build in [all ten paired samples](results.md#paired-q8-cpu-time-in-ns-per-call). The median fell **1.42% in CPU time** and **1.61% in cycles**. Relative median absolute deviation in CPU time was 0.47% for the new build and 0.40% for the prior build. Including every batch, even those with migrations, gave 118.26 ns against 120.97 ns.

The CPU-time saving against Clang rose from 3.16% to **4.54%** and against GCC from 2.68% to **4.07%**. The additional single-block test costs two instructions at full size. The previous loop retired slightly fewer instructions but took more cycles.

The [continuous repeat](results.md#continuous-q8-control) measured 122.07 ns against 123.52 ns previously, 127.86 ns for Clang and 126.87 ns for GCC. The improvement against prior FTFTLC was 1.17% in CPU time and 1.56% in cycles.

The [four-worker repeat](results.md#q8-by-block-count) measured 120.81 ns for FTFTLC against 122.80 ns previously, 126.11 ns for Clang and 125.94 ns for GCC. The new build again used less CPU time than prior FTFTLC in all ten pairs. At 255 blocks, CPU time fell from 123.05 to 121.27 ns.

**Short-input tradeoff.** The two- and three-block cases were effectively unchanged against prior FTFTLC. At 31 blocks the wide loop never runs, and the new build took 16.14 ns against 15.83 ns previously, about 2% longer. Clang and GCC led at two and 31 blocks. All four compilers measured 2.11 ns at three blocks.

## How one block bypasses cleanup

The [earlier four-register study](../q8-wide/README.md) measured a regression from five to six cycles on one block. The short case skipped the new wide loop entirely. Its cleanup instructions were the same at different addresses, so those results could not establish the cause of the extra cycle.

There was avoidable work on that path. The [prior compiler](loops.asm#L244) rounded the count down to multiples of 32, four and two, computed cursors and tested each group before reaching the [last word](loops.asm#L459). At a count of one all three rounded counts are zero.

The new [entry test](loops.asm#L6) branches directly to the [single result](loops.asm#L231) before calculating any group sizes. Each LDP reads two 16-byte vectors from one plane. Two SDOTs accumulate the products in four word lanes. ADDV reduces those lanes and STR S stores the low word, preserving signed integer bits. The two planes retain their original spacing even for a short call. The entry guard for zero and the upper bound remain intact.

The shortcut adds 11 instructions to the static Q8 region, including a compare and branch executed on longer inputs. In a pilot, placing the test after the wide-loop check cost about four cycles for one block. Checking at entry took about three.

## What changed at 256 blocks

The [prior loop](loops.asm#L253) and [new loop](loops.asm#L14) both process 32 blocks per trip. Each LD1 reads 64 bytes into four consecutive registers and advances the corresponding pointer. Call those transfers A0, A1, … and B0, B1, … in input order. Each numbered pair provides two dot products.

| Point in a trip | Prior FTFTLC | New FTFTLC |
|---|---|---|
| First eight reads | A0 A1 B0 B1 A2 A3 B2 B3 | A0 A1 B0 A2 B1 A3 B2 A4 |
| By the first 64-byte store | 8 A and 8 B | 9 A and 8 B |
| By the second 64-byte store | 16 A and 16 B | 16 A and 16 B |

After the first two results, registers v16–v19 are free. The compiler [loads A2](loops.asm#L23) into them before B1, while A1 remains in v20–v23. Each subsequent pair switches the roles of the two groups. The first 15 B transfers use v24–v27. The loop starts the next A transfer early even across the [first store](loops.asm#L91). It skips that transfer on the [last pair](loops.asm#L157), so the final B load never requires an extra A read. The separate quartet cleanup uses the same bound.

| Work in the 256-block loop | FTFTLC, both versions | [Apple Clang 21](loops.asm#L481) | [GCC 16.2](loops.asm#L506) |
|---|---:|---:|---:|
| Trips | 8 | 256 | 256 |
| Instructions per trip | 156 | 11 | 11 |
| Loads | 256 LD1 | 256 LDP + 512 LDR | 256 LDP + 512 LDR |
| Signed dot products | 512 | 512 | 512 |
| Horizontal reductions | 192 ADDP | 256 ADDV | 256 ADDV |
| Stores | 16 ST1 | 256 ST1 lane | 256 STR S |
| Instructions in the loop | 1,248 | 2,816 | 2,816 |

Clang and GCC each finish one output before branching. Both use a paired load for A and individual loads for B. Clang counts down and GCC tests an output end pointer. FTFTLC combines four sums with three ADDPs and stores four such vectors together. These static counts exclude dispatch, guards and the worker repeat loop. The two FTFTLC versions do the same arithmetic and transfer the same bytes. Only the instruction order and register assignments changed inside the full loop.

In short pilots, keeping one more 64-byte group live caused the allocator to lose some consecutive register groups. The resulting loop needed more load and store instructions. Expanding the loop to 64 blocks per trip saved less than half a cycle on the full input while nearly doubling the loop body. The compiler retains 32 blocks per trip.

## Eligibility and correctness

The [macOS ARM64 transform](../../../src/arch/a64/byte_windows.h) applies at `-O3` to signed and unsigned 32-byte dots where distinct global storage and a count bound prove that all accesses fit. Unknown overlap still uses the existing runtime checks and scalar fallback. The Cortex-A76 schedule remains separate.

The [prefix check](../q8_lengths.py) compares every output byte at counts 1 through 256 with an independent reference. The [signed and unsigned tests](../../../study/apple_pair/remainders.c) use an odd gap between planes and sentinel words for counts 0 through 258 with a 257-block limit. They also check the largest unsigned and most negative signed products on the direct one-block path. The [assembly tests](../../compute/check-macos.sh) count the loads on either side of the first store.

## Measurement

The control came from [main at 9d5240b](https://github.com/mitgor/ftftlc/commit/9d5240b000f25fa56f429a6f2f67fd72b4cab8e6). Its Q8 disassembly matches the [0.3.0 study](../../../study/apple_release/loops.asm). The standard sources, fixtures, FTLC, Clang and GCC workers, and FTFTLC native and C workers match that study by SHA-256.

The [controller](../batches.py) runs five workers concurrently at `-O3`. Each warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. Every batch is archived, including migrations. Each worker checks outputs before and after timing and the return sum of each batch.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [four-worker comparison](results.md#q8-by-block-count) uses the performance-core rule at six lengths, including a second full-size measurement. Other jobs were running on the Mac. Compare workers within a run because frequency and scheduling changed between runs.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the control separately, then run these commands from the repository root.

```sh
git worktree add --detach build/q8-control 9d5240b
sh build/q8-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/batch_report.py --q8-ahead --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. On any host run `python3 benchmarks/apple/batch_report.py --q8-ahead` to verify the archived hashes, assembly, counters and tables.
