# Q8 at eight and 31 blocks on Apple M4 Max

[All 15 results](results.md) · [Six lengths](results.md#q8-by-block-count) · [Four cleanup cases](results.md#q8-cleanup-groups) · [Disassembly](loops.asm) · [Standard counters](run.json) · [Unfiltered repeat](control.json)

At **31 blocks**, FTFTLC went from trailing both compilers in the [previous study](../q8-middle/README.md) to using **3.00% less CPU time than Apple Clang and 3.61% less than GCC**. It beat each of them and the prior FTFTLC build in all ten [paired samples](lengths.json). The standard 256-block input retained its lead in three measurements.

FTFTLC had the lowest median process CPU time, cycles and retired instructions against FTLC, Clang and GCC on [all 15 standard workloads](results.md). The shorter Q8 lengths are separate diagnostics.

## Short inputs

| Blocks | FTFTLC ns | Prior ns | Clang ns | GCC ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 8 | **3.20** | 3.71 | 3.14 | 3.20 | 12.05 | 14.03 | 11.62 | 11.89 |
| 31 | **11.38** | 11.71 | 11.73 | 11.80 | 42.80 | 44.19 | 43.45 | 43.81 |

**Eight blocks recovered the lost performance.** The new build used 13.80% less CPU time than the control, winning all ten [pairs](cleanup.json). Its median was 1.91% slower than Clang and 0.03% slower than GCC. It retired four more instructions per call while using nearly two fewer cycles. At 31 blocks it retired nine more instructions and used 2.82% less CPU time than the prior build. Percentages use unrounded medians.

At 12 and 15 blocks FTFTLC used 7.99% and 2.33% less CPU time than the previous build and beat both Clang and GCC in every pair. Four blocks still lagged both. One and two held at about three and four cycles respectively. At three blocks, cycles rose from 5.42 to 5.52 with both builds measuring 1.48 ns.

## Full 256-block workload

| Median per call | FTFTLC | Prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Process CPU ns | 117.46 | 117.56 | 122.56 | 122.23 |
| Cycles | 347.17 | 347.98 | 362.50 | 361.44 |
| Retired instructions | 1,274.25 | 1,275.25 | 2,831.54 | 2,835.40 |

FTFTLC used **4.16% less CPU time than Clang** and **3.90% less than GCC**. It used fewer cycles than the prior build in all ten [paired samples](results.md#paired-q8-cpu-time-in-ns-per-call), with a median reduction of 0.23%. CPU time was effectively unchanged. The new build won six pairs and the median fell by 0.09%, smaller than the relative median absolute deviations of 0.49% and 0.66%.

Including all batches, even those with migrations, gave 126.68 ns for FTFTLC against 126.91 ns previously, 136.33 ns for Clang and 134.01 ns for GCC. The [continuous repeat](results.md#continuous-q8-control) measured 96.24 ns, 96.29 ns, 100.47 ns and 100.11 ns respectively. Machine load fell between the standard and continuous runs.

At 256 blocks the [four-worker repeat](results.md#q8-by-block-count) measured 90.94 ns against 91.63 ns previously, 96.82 ns for Clang and 96.54 ns for GCC. FTFTLC used less CPU time in eight of ten pairs against the previous build and all ten against both Clang and GCC. At 255 blocks, the medians were 90.71 ns, 90.99 ns, 96.50 ns and 96.22 ns respectively.

## Assembly

The [input](../../compute/kernels.cpp) consists of two 8 KiB planes of signed bytes. Each output sums 32 signed byte products. This measures the integer dot product in llama.cpp Q8_0. It excludes scale factors and inference. The same compiler pass also handles unsigned byte dots.

### Eight blocks

The [earlier study](../q8-middle/README.md) measured a regression at eight blocks. The old compiler used 14.08 cycles against 13.45 before the introduction of the eight-block group. That group skipped the main loop, so changing the full loop would not address the regression.

The [previous assembly](loops.asm#L552) loaded both input planes in groups of four registers before clearing the corresponding accumulators. The [new eight-block group](loops.asm#L211) still loads ahead from plane A. It clears two accumulators with `MOVI` before reading plane B. In this worker the allocator gives A four consecutive registers for each load. B uses two pairs, sometimes spanning nonconsecutive registers such as `q28` and `q7`. Each pair of loads advances the cursor with a separate `ADD`.

| Eight outputs | Prior FTFTLC | FTFTLC |
|---|---:|---:|
| Input bytes | 512 | 512 |
| Four-register `LD1` with pointer update | 8 | 4 |
| Paired vector loads | 0 | 8 |
| Separate input pointer updates | 0 | 4 |
| `SDOT` / `ADDP` | 16 / 6 | 16 / 6 |
| Paired output stores | 1 | 1 |

The [new exit](loops.asm#L260) tests the low three count bits immediately after storing eight words. Zero skips the four-, two- and one-block checks. A short pilot with just the early exit took about 13 cycles. Moving the clears earlier brought that to about 12. Applying that schedule to the full loop instead cost about five cycles at 256 blocks in pilots. The compiler limits it to the eight-block group.

### 31 blocks

The compiler [enters halfway](loops.asm#L128) through the 32-block body to compute 16 results, then processes 8 + 4 + 2 + 1. The early exit after eight falls through because seven blocks remain. The [final pair](loops.asm#L286) writes eight bytes. The [last block](loops.asm#L319) uses two signed dots, a horizontal sum and a four-byte store. No lookahead crosses a group boundary.

The [prior repeat loop](loops.asm#L355) reloaded the block count and operation index from the stack on every call. Their addresses had been passed to `fread`. Without knowing whether the callee retained those addresses, the compiler had to allow for later calls changing the locals.

The [bundled runtime](../../../src/rt/runtime/posix.c) fills the destination synchronously and never retains it. The [alias analysis](../../../src/ir/alias.cpp) now records this for the destination of the macOS runtime implementation. It still accounts for the write. A user definition or a separate escape of the pointer prevents that inference. In the [new worker](loops.asm#L4) the two loads execute before the repeat loop. Each iteration still [loads the volatile function pointer](loops.asm#L16). The [range guard](loops.asm#L33) sends invalid counts to a separate block, allowing successful calls to fall through to the worker's running total.

The measurements include worker dispatch. The improvement at 31 blocks combines changes in dispatch, code layout and the dot-product schedule. It does not isolate a speedup for a standalone function.

### 256 blocks

The [new loop](loops.asm#L51) and [prior loop](loops.asm#L392) have identical instructions and operands up to the relocated back edge. Eight trips each execute 156 instructions. The two 16-block halves still use post-indexed four-register transfers for both planes. No cleanup runs.

[Clang](loops.asm#L685) and [GCC](loops.asm#L710) process one block per iteration. Each uses one paired load, two single vector loads, two dependent signed dot products and a horizontal sum. Clang stores a single lane and counts down. GCC stores the low word and compares the output cursor to an end pointer. Both execute 2,816 loop instructions against FTFTLC's 1,248. These counts exclude dispatch and the worker repeat loop.

## Verification and measurement

The control is [main at 40f2eb8](https://github.com/mitgor/ftftlc/commit/40f2eb8b65243fdf58d448bf6a8833e293e9feae). Its Q8 body matches the [previous study](../q8-middle/loops.asm). Benchmark sources, fixtures, FTLC, Clang and GCC workers and the FTFTLC native worker match that study by SHA-256. The FTFTLC C and C++ workers both changed. They share the [worker protocol](../../compute/worker.h).

The [Apple ARM64 transform](../../../src/arch/a64/byte_windows.h) requires separate global input and output storage, capacity for at least 64 blocks and a proven upper bound. The [prefix check](../q8_lengths.py) compares every output byte for lengths 1 through 256. [Signed and unsigned tests](../../../study/apple_pair/remainders.c) use an odd distance between planes, extreme values and output sentinels. [Runtime tests](../../../study/apple_pair/fread.c) exercise writes to locals, a pointer saved elsewhere and a replacement function that retains its destination.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks the output before and after timing and verifies the return sum for every batch. Each worker warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. Every batch is archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. Each time is the median across ten sample averages for repeated calls. Other jobs ran on this Mac. Compare concurrent workers within each test because frequency and scheduling vary.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the control separately, then run these commands from the repository root.

```sh
git worktree add --detach build/q8-control 40f2eb8
sh build/q8-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/batch_report.py --q8-tail --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. On any host run `python3 benchmarks/apple/batch_report.py --q8-tail` to verify the archived hashes, assembly, counters and tables.
