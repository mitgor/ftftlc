# Q8 paired loads on Apple M4 Max

[All 15 results](results.md) · [Q8 by length](results.md#q8-by-block-count) · [Cleanup groups](results.md#q8-cleanup-groups) · [Disassembly](loops.asm) · [Standard counters](run.json) · [Unfiltered repeat](control.json)

At **eight blocks**, FTFTLC used **5.07% less CPU time than prior FTFTLC, 2.23% less than Apple Clang and 4.29% less than GCC**. It beat all three in each of the ten [paired samples](cleanup.json). Using fixed offsets for both input planes cut the median from 12.05 to 11.42 cycles. Four blocks also moved ahead of both compilers.

The optimized worker kept its lead over Clang and GCC at **31 and 256 blocks**. The margin narrowed at 31 blocks. The full loop at 256 blocks was unchanged. FTFTLC had the lowest median process CPU time, cycles and retired instructions against FTLC, Clang and GCC on [all 15 standard workloads](results.md). The standard suite uses the 256-block input.

## Results per call

| Blocks | FTFTLC ns | Prior ns | Apple Clang 21 ns | GCC 16.2 ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | **2.362** | 2.913 | 2.551 | 2.547 | 6.53 | 8.03 | 7.04 | 7.03 |
| [8](q8_8.json.gz) | **4.213** | 4.438 | 4.309 | 4.402 | 11.42 | 12.05 | 11.69 | 11.97 |
| [31](q8_31.json.gz) | **16.230** | 16.114 | 16.312 | 16.481 | 43.19 | 42.91 | 43.40 | 43.76 |
| [256 standard](q8.json.gz) | **101.70** | 101.60 | 107.66 | 106.55 | 346.36 | 346.20 | 361.69 | 360.54 |

At 31 blocks, FTFTLC used 0.50% less CPU time than Clang and 1.52% less than GCC. It beat both and trailed prior FTFTLC in all ten [pairs](lengths.json). The prior build was 0.116 ns quicker. When the eight and four both have more work after them, the new code executes eight additional instructions. CPU time rose by 0.72% at 31 blocks and 1.46% at 12. The 255-block median rose by 0.12%. All ten diagnostic lengths had lower medians than Clang and GCC.

At 256 blocks FTFTLC used 5.53% less CPU time than Clang and 4.56% less than GCC. It beat both in all ten [standard samples](results.md#paired-q8-cpu-time-in-ns-per-call). Against prior FTFTLC the difference was small. The median rose by 0.10% and cycles rose by 0.15 per call. FTFTLC won six time comparisons and lost all ten cycle comparisons to the prior build. The separate [four-worker test](results.md#q8-by-block-count) measured 121.62 ns and 346.39 cycles against 121.64 ns and 346.43 cycles previously.

Including migrated batches in the standard run gave 112.31 ns for FTFTLC, 110.33 ns for the prior build, 121.33 ns for Clang and 118.85 ns for GCC. The [continuous repeat](results.md#continuous-q8-control) measured 132.32, 131.85, 137.93 and 137.68 ns respectively. Machine load varied substantially between runs.

## Fixed-offset loads

The [input](../../compute/kernels.cpp) contains two signed byte planes. Each output is the sum of 32 products. This measures the integer part of llama.cpp's Q8_0 dot product. Scale factors and the rest of inference are outside the benchmark. Timings include worker dispatch.

At eight blocks, [FTFTLC](loops.asm#L33) rounds the count down to a multiple of 16 and gets zero. It skips both halves of the main loop. The [previous cleanup](loops.asm#L564) read plane A with four post-indexed `LD1` instructions. Plane B needed eight `LDP` instructions and four separate additions. Addresses within each plane depended on updates to its cursor.

The [new cleanup](loops.asm#L211) reads both planes at fixed offsets. For each pair of blocks it loads both halves of each block, starts two independent accumulators, then feeds each its second half. Three pairwise additions pack four results. A single paired store writes all eight words. The following `TST` and branch skip all three cursor updates if the low three count bits are zero. The [four-block group](loops.asm#L264) uses the same schedule and tests the low two bits.

| Work for an exact eight-block group | Prior FTFTLC | FTFTLC |
|---|---:|---:|
| Bytes read / written | 512 / 32 | 512 / 32 |
| Four-register loads with writeback | 4 | 0 |
| Paired vector loads | 8 | 16 |
| Separate input / output pointer adds | 4 / 1 | 0 / 0 |
| `SDOT` / `ADDP` | 16 / 6 | 16 / 6 |
| Paired output stores | 1 | 1 |

A separate eight-block entry also improved the eight-block pilot but cost about a cycle at four blocks. The selected schedule keeps the existing count tests. The [compiler](../../../src/arch/a64/byte_windows.h) reuses the paired dot reduction for signed and unsigned 32-byte blocks when the large-array optimization has proved a bound and disjoint storage. It keeps adjacent halves together for load pairing. No extra reads cross the group boundary.

## Longer inputs

At 31 blocks the [second half](loops.asm#L128) handles 16. The remaining 15 use 8 + 4 + 2 + 1. Both larger groups advance all three pointers. At 256 blocks there is no cleanup. The [full loop](loops.asm#L51) still transfers four registers at a time with writeback. Its instructions and register assignments through the last comparison match the control. Eight trips of 156 instructions execute 512 signed dots in 1,248 loop instructions.

[Apple Clang](loops.asm#L699) and [GCC](loops.asm#L722) each process one block per iteration. They load two vectors as a pair and two separately. Two dependent signed dots feed an `ADDV` per result. Clang stores a lane and counts down. GCC stores the low word and compares pointers. At eight blocks they execute 88 loop instructions, rising to 2,816 at 256 blocks. These static counts exclude dispatch and the outer repeat loop.

## Verification and measurement

The control is [main at 00c2a23](https://github.com/mitgor/ftftlc/commit/00c2a2307395be53d546f62d13b524c7297ffc10). Its Q8 assembly matches the [previous study](../q8-tail/loops.asm). The [checks](../batch_report.py) compare the complete input and benchmark source hashes, FTLC, Clang and GCC workers, and FTFTLC's native and C workers against that study. The [prefix check](../q8_lengths.py) compares every output byte at lengths 1 through 256. [Additional tests](../../../study/apple_pair/remainders.c) cover signed and unsigned bytes, extrema, an odd distance between planes and output sentinels.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks outputs before and after timing and verifies the returned sum for every batch. Each worker warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. All batches are archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. Each time is the median across ten sample averages for repeated calls. Other jobs ran on this Mac. Compare concurrent workers within each test because frequency and scheduling vary. Percentages use unrounded medians.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the control separately, then run these commands from the repository root.

```sh
git worktree add --detach build/q8-control 00c2a23
sh build/q8-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/batch_report.py --q8-eight --local
otool -tvV build/standard/cpp/ftftlc
```

The timed compiler was linked as `new` and copied to `build/ftftlc`. The standard build links it as `ftftlc`. The Mach-O identifier, UUID and signature differ. Both builds produced byte-identical workers for all 15 benchmarks. To reproduce the [archived compiler hash](run.json) as well, run these steps after `sh build-macos.sh` and before building the workers.

```sh
mkdir -p build/e
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/ftlc-a64-macos -std=c++23 -O3 \
  -DFTL_ARCH_A64 -DFTL_OS_MACOS -DFTL_A64_SELECT_TABLES -DFTL_A64_PACKED \
  -DFTL_A64_SHARE -DFTL_A64_UNROLL -Isrc -Ibuild/ftftlc-gen src/unity.cpp -o build/e/new
cp build/e/new build/ftftlc
```

Local results go to `build/standard/batches/`. On any host run `python3 benchmarks/apple/batch_report.py --q8-eight` to verify the archived hashes, assembly, counters and tables.
