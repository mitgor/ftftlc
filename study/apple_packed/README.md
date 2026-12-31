# M4 Max code generation after the Windows AVX2 work

[All 15 results](results.md) · [Measured disassembly](loops.asm) · [Counters and hashes](run.json) · [Charts and Windows comparison](../windows/results/summary.md)

The [Windows work](../windows/simd.md) showed two useful changes for these loops. Reduce nearby results early and use fewer loads when packed input is cheap to unpack. ARM64 has different instructions for both jobs. We measured the changes against the [merge of PR #8](https://github.com/mitgor/ftftlc/commit/bd2e7486783b8fd7579babb0197c37e448d7684b), upstream FTLC, Apple Clang and GNU GCC. All used the same standard sources and fixtures at `-O3`.

| Workload | PR #8 µs | FTFTLC µs | CPU time change | Cycle change | Instruction change |
|---|---:|---:|---:|---:|---:|
| Sobel | 0.6751 | 0.6015 | -10.89% | -10.88% | -12.70% |
| Q8 | 0.1142 | 0.1145 | +0.29% | -0.02% | -0.06% |
| NGINX escaping | 2.1942 | 1.8248 | -16.83% | -16.87% | -4.64% |

Negative values indicate reductions. The main table uses performance-core samples. See the [complete comparison](results.md) for all 15 tasks, all five drivers, variation and results including migrations.

## Sobel

In the [earlier filter](loops.asm#L601), each group of eight lanes needed two left shifts to double the middle-neighbor differences, followed by two vector additions. The [new code](loops.asm#L369) reuses the four widening differences across the two gradients and folds each doubling into its accumulation. Here V16 contains eight copies of 2.

```asm
add.8h v24, v19, v21
mla.8h v24, v23, v16
mla.8h v21, v25, v16
sub.8h v19, v21, v19
```

The [shared matcher](../../src/arch/differences.h) proves that each output's absolute weights sum to at most 128. Even the largest intermediate is bounded by 128 × 255 = 32,640. The accumulation uses halfword lanes and the final stores widen signed results to 32 bits. The two halves of each 16-pixel group save four arithmetic instructions in total.

There is also a shorter overlap check. Three rows addressed relative to one center by the same zero-extended stride, with identical horizontal bounds, fit inside one interval. The compiler tests that entire interval against the output and rejects crossing the 56-bit address boundary used for the tag check. This can conservatively reject an output in a gap between rows. Other layouts keep individual range checks. The original loop handles possible aliasing, including in-place writes into future input pixels.

## NGINX escaping

The [earlier loop](loops.asm#L1299) issued eight input loads and eight table loads per iteration. The [new loop](loops.asm#L1170) issues two unaligned word loads and eight table loads. Four byte indices come from each input word using a mask, two `UBFX` instructions and a shift. The loop still consumes exactly eight bytes.

```asm
ldur w5, [x6, #-4]
and  w4, w5, #0xff
ldr  w4, [x8, w4, uxtw #2]
ubfx w3, w5, #8, #8
ldr  w3, [x8, w3, uxtw #2]
```

Each lookup returns up to three payload bytes with a length of one or three in the high byte. If the last payload byte is below 128 for every table entry, the payload is less than 2²³. Adding two words cannot carry into their length fields. The [table pass](../../src/arch/byte_tables.h) can then add first and extract the combined length with a single shifted add. An arbitrary eight-bit alphabet keeps separate length extraction. The 1 KiB table, input and output disjointness check, overflow check and scalar finish are unchanged. At least three input bytes remain to overwrite any extra store bytes.

A trial with the single sequential cursor from x64 cost more M4 Max cycles. The final schedule keeps the paired updates and reduces memory traffic instead. Both timed Mach-O workers remain 67,440 bytes each, the same sizes as the control.

## Q8 dot products

The [Windows loop](../windows/loops.asm#L1) splits a signed byte into two parts to use AVX2. Apple already has a signed byte dot product. The [new schedule](loops.asm#L1) uses paired loads for four blocks, starts all four `SDOT` chains and reduces each pair as soon as both finish. The first `ADDP` follows the sixth dot product. The [prior schedule](loops.asm#L135) waited until the eighth. Testing the aligned count directly removes a comparison before loop entry. The 256-block fixture still reads 16 KiB, writes 1 KiB and issues 512 dot products. The throughput change was within run variation. Increasing unrolling and using post-indexed stores saved instructions in trials but did not consistently save cycles.

The [batch selector](../../src/arch/a64/byte_windows.h) checks for an upper bound of 15 blocks on 32-byte dot products. Such a loop could never enter the 16-block path used for large distinct arrays. It now stores one group of four results per trip before returning to the original loop for at most three blocks. Both input planes still need to be disjoint from the destination. The [short diagnostic](short.c) exercises all lengths 1 through 15 in each timed unit and checks zero and rejected lengths before starting. Its results are separate from the 15-workload suite.

## Measurement and reproduction

The [controller](../../benchmarks/apple/batches.py) launches five single-threaded workers together. It verifies output bytes before and after timing and checks the accumulated return value in every batch. Each worker warms up for three process CPU seconds. The workers synchronize at the start of ten samples. Batches target 5 ms each. A sample ends when batches with at least 99% of instructions retired on performance cores reach two CPU seconds. Qualification depends only on core residency. The [report](results.md) includes a second calculation using every recorded batch. The separate continuous Q8 run uses the original timer and includes every interval.

Other jobs ran on this Mac during timing. CPU time excludes time descheduled but remains sensitive to clock speed, shared caches and contention. Compare the two compiler builds within the same sample series. The [CSV](../windows/results/native.csv) includes process CPU time, wall time, cycles, retired instructions and scheduling share. The ten-task workers from both FTFTLC builds had identical instruction listings.

After the first full run, the [SAD scheduling change](../../benchmarks/apple/sad/README.md) landed on main. We rebuilt FTFTLC and verified the hashes of all 15 executables (three workers per compiler). Only the FTFTLC C worker changed. We repeated all three workloads it runs with all five compilers, keeping the PR #8 baseline. The ten original tasks, Q8 and Sobel used identical executables before and after the integration. The [manifest](run.json) includes the first build hashes under `initial_build`. The [final smoke test](rebuild.json) checks all 15 workloads with the new driver.

Follow the [native prerequisites](../../benchmarks/README.md#standard-native-suite). Run these commands in a scratch checkout on Apple Silicon.

```sh
git worktree add --detach build/before-packed bd2e748
sh build/before-packed/build-macos.sh
prior=build/before-packed/build/ftftlc
sh benchmarks/run.sh --native --smoke --previous "$prior"
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
sh study/apple_packed/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 study/apple_packed/short.py "$prior" build/ftftlc
python3 benchmarks/standard.py --smoke --labels ftftlc
```

The primary logs are in `build/standard/batches`, the short check is in `build/short-dots/short.json` and the final verification is in `build/standard/smoke.json`. To verify this archive offline, run `python3 study/apple_packed/verify.py`. It replays every recorded batch, verifies worker and input hashes and checks the generated tables. The combined report is verified by `python3 study/windows/publish.py`.

The [additional edge cases](edges.c) compare three alphabets whose largest digits are 127, 128 and 255. They put the last input and last output bytes immediately before inaccessible pages. The [checks](check.sh) compare the complete output with unoptimized Clang at three FTFTLC optimization levels and inspect the ARM64 instructions. The standard workload sources and timing scripts are unchanged. Only the expected instruction counts in the macOS assembly test were updated.
