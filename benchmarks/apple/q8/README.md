# Apple Silicon Q8 dot products

[All 15 results](results.md) · [Paired Q8 samples](results.md#paired-q8-cpu-time-in-ns-per-call) · [Measured disassembly](loops.asm) · [Sample counters and hashes](run.json) · [Backend](../../../src/arch/a64/byte_windows.h)

The [llama.cpp-style Q8 kernel](../../compute/kernels.cpp) computes 256 independent signed dot products per call. Each dot reads two blocks of 32 bytes and writes one 32-bit result. The test stops before floating-point scaling. It measures the integer kernel on resident data and excludes model loading, decoding and token generation.

On the M4 Max, median process CPU time fell from **121.02 to 119.81 ns per call**. Apple Clang 21 measured 123.20 ns and GCC 16.2 measured 122.99 ns. Within this run the new build saved 2.75% against Clang and 2.59% against GCC. The [prior build](https://github.com/mitgor/ftftlc/commit/d458095c2cb5205d88048b3371deedc12ecc40ea) saved 1.77% and 1.61% respectively.

The improvement over prior FTFTLC is small. Its size, 1.00%, is below the new build's 1.24% median absolute deviation. The new build took less CPU time in **all ten paired samples**, with savings ranging from 0.64% to 1.47%. Each pair also favored the new build in cycles. Including every measured batch regardless of core placement yielded 131.78 ns for the new build and 133.53 ns for the old one. The direction held under both calculations on this machine.

In an [independent continuous run](results.md#continuous-q8-control), the same binaries used the original timer after the other workloads finished. Every two-second interval exceeded 99% P-core instructions without filtering. FTFTLC took 102.06 ns against 102.87 ns for the prior build, 104.71 ns for Clang and 104.37 ns for GCC. The gain over the prior build was 0.79%. The Mac was less busy during this check. Compare compilers within each run because absolute CPU time changed with host conditions.

## Reading the measured assembly

[Apple Clang](loops.asm#L278) uses one paired load for the first plane and two single vector loads for the second. Two dependent `SDOT` instructions accumulate the two halves of one block. `ADDV` reduces four lanes, and `ST1` writes one result with a pointer increment. [GCC](loops.asm#L303) advances the input pointer earlier, uses the same reduction and stores the low word with a post-indexed `STR`. Both branch once per block.

Both FTFTLC builds inline the loop in the C++ worker. The two planes use separate pointers so that each can use paired vector loads. Four independent accumulators hold four block sums. Three `ADDP` instructions reduce those sums to one four-lane result. The full loop processes 16 blocks per iteration, with 16 iterations for the standard input.

| Work in the main loop per 256 blocks | Clang | GCC | Prior FTFTLC | New FTFTLC |
|---|---:|---:|---:|---:|
| Paired 128-bit loads | 256 | 256 | 512 | 512 |
| Single 128-bit loads | 512 | 512 | 0 | 0 |
| Signed dot operations | 512 | 512 | 512 | 512 |
| Horizontal reductions | 256 ADDV | 256 ADDV | 192 ADDP | 192 ADDP |
| Output stores | 256 ST1 | 256 STR | 32 STP | 64 STR |
| Loop branches | 256 | 256 | 16 | 16 |

The [prior loop](loops.asm#L173) kept the first result in `v16` while the next twelve blocks were processed. It accumulated four vectors before writing them with [two paired stores](loops.asm#L243). That schedule used registers `v16` through `v26`. The [new loop](loops.asm#L36) issues a store immediately after each group of four and reuses `v16` through `v23`.

```asm
addp.4s v16, v16, v17
addp.4s v17, v18, v19
addp.4s v16, v16, v17
str     q16, [x13]        // finish four results
movi.2d v16, #0           // start the next group with the same registers
```

Every call still reads 16 KiB and writes 1 KiB. Replacing two paired stores with four single stores per iteration costs 32 extra instructions per call. The loop grows from 99 to 101 instructions. Across 16 trips that gives 1,584 and 1,616 instructions, plus roughly 23 instructions per call for setup and worker overhead. The measured totals are **1,607 to 1,639 instructions** and **355.73 to 352.84 cycles**. Clang and GCC each execute 11 instructions per block, or 2,816 in the main loop, with measured totals of 2,832 and 2,836. Earlier store issue and shorter register lifetimes are plausible explanations. The measurements do not separate those effects. Short development trials also varied unrolling, load order and how many results waited for a store. Increasing the group from 16 to 32 blocks saved loop instructions but did not consistently save cycles.

## Safety and scope

The [compiler change](https://github.com/mitgor/ftftlc/commit/5abcd5dba3e7fc06fe9c987dfed343cd460bf076) applies at `-O3` on macOS ARM64 with DotProd enabled. It covers both signed and unsigned 32-byte dot products. The existing matcher still requires a single contiguous output, two regularly spaced input planes and a zero initial accumulator. Other block lengths and absolute differences retain their previous store schedules.

Stores can move ahead of later reads only on the disjoint path. Distinct global objects use the array capacity proof. Other buffers require a runtime check of both input ranges and the output span, including the 32-bit subscript bound. Short, overlapping or leftover inputs use the original loop. [Signed](../../compute/edges.cpp) and [unsigned](../../compute/edges.c) tests place the output over the next four-block group on either plane. The [Mac test](../../compute/check-macos.sh) checks the machine code and compares complete buffers with unoptimized Clang, both with and without DotProd.

## Measurement

All five compilers used the unchanged standard C and C++ sources, fixture bytes and reference outputs at `-O3`. The [batch controller](../batches.py) verifies the smoke run's hashes and reuses its workers, [output verifier](../../native10/run.py) and [macOS counters](../../suite/counters.c). It runs Q8 first and then the other fourteen workloads in standard order. All five workers run concurrently with rotating launch order. Each worker checks the output before and after timing, warms up for three process CPU seconds and checks the return sum for every batch.

Other jobs were active. macOS controls placement. Workers synchronize at the start of each sample and adapt repeat counts to target about 5 ms of process CPU time per batch. The controller includes each batch with at least 99% of instructions retired on P cores, in chronological order, until the sample contains at least two CPU seconds. It divides total accepted CPU time by total accepted calls, then takes the median of ten samples. No timing cutoff is used. Sample end times can differ. The scheduled percentages use wall time for accepted batches only.

This differs from the [prior measurement](../README.md#measurement), which qualified whole two-second intervals. Use the matched prior FTFTLC column for comparisons. For Q8, about half the batches qualified. The [unfiltered check](results.md#paired-q8-cpu-time-in-ns-per-call) recomputes each sample using every batch, including migrations. [Per-workload archives](results.md#batches-retained) are gzip-compressed JSON keyed by compiler, with ten arrays of chronological counter deltas. The field order is in [run.json](run.json).

## Reproduce

From the checkout root on Apple Silicon, follow the [standard suite prerequisites](../../README.md#standard-native-suite). Build the previous compiler in a separate worktree.

```sh
git worktree add --detach build/q8-control d458095
sh build/q8-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-control/build/ftftlc
sh benchmarks/compute/check-macos.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/batch_report.py --local
otool -tvV build/standard/cpp/ftftlc
```

Local results are in `build/standard/batches/`. On any host, `python3 benchmarks/apple/batch_report.py` checks the archived hashes, recomputes every sample and verifies the published tables. The [older study](../../compute/blocks.md) describes the earlier paired-store implementation.
