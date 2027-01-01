# Short Q8 streams on Apple M4 Max

[All 15 results](results.md) · [Rotating worker order](results.md#rotating-worker-order) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

FTFTLC widened its **cycle lead over both Apple Clang and GCC at eight and 31 blocks**. For each length it used fewer cycles than the prior build in all 40 synchronized samples across four submission orders. At 31 blocks the CPU-time lead also widened. At eight blocks the five-instruction saving did not translate into a consistent CPU-time improvement over prior main.

## Results per call

| Blocks | FTFTLC cycles | Prior cycles | Clang 21 cycles | GCC 16.2 cycles | FTFTLC ns | Prior ns | Clang ns | GCC ns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](results.md#rotating-worker-order) | 11.387 | 11.422 | 11.647 | 12.031 | 3.055 | 3.052 | 3.146 | 3.233 |
| [31](results.md#rotating-worker-order) | 42.427 | 42.713 | 43.445 | 43.803 | 11.028 | 11.168 | 11.485 | 11.510 |
| [256 standard](q8.json.gz) | 346.47 | 346.35 | 362.41 | 361.41 | 117.72 | 118.26 | 123.89 | 123.32 |

At **eight blocks**, cycle savings rose from 1.93% to 2.24% against Clang and from 5.06% to 5.35% against GCC. The new build beat both on CPU time in all 40 paired samples, with medians 2.88% and 5.49% lower. Against prior main the median rose 0.09% and only 17 of 40 sample times improved. In the initial [cleanup test](results.md#q8-cleanup-groups), instructions fell from 71.01 to 66.01 per call, cycles fell 0.40% and CPU time rose 0.35%. The [three-generation run](results.md#three-ftftlc-generations) also showed fewer cycles and a small CPU-time increase of 0.13% against prior main.

At **31 blocks**, cycle savings rose from 1.69% to 2.34% against Clang and from 2.49% to 3.14% against GCC. CPU time fell 1.26% against prior main, winning 30 of 40 paired samples. The CPU-time leads rose from 2.75% to 3.98% over Clang and from 2.97% to 4.19% over GCC. In the [initial prefix run](results.md#q8-by-block-count), instructions fell from 188.05 to 185.05, cycles fell 0.70% and CPU time fell 0.58%. The three-generation run measured a 0.93% CPU-time reduction against prior main.

The short rows pool all four additional rounds, which were run after CPU time and cycles moved in opposite directions at eight blocks. The standard suite uses **256 blocks**. FTFTLC led FTLC, Clang and GCC in median CPU time, cycles and retired instructions across [all 15 workloads](results.md). At 256 blocks it used 4.98% less CPU time than Clang and 4.54% less than GCC. Compared with prior main, the median fell 0.46% in the standard suite and 0.01% in the [unfiltered control](results.md#continuous-q8-control). It rose 0.20% in the prefix run and 0.21% in the three-generation run. Cycles stayed within 0.1% of prior main across these tests. The three-generation run measured 345.66 cycles versus 345.60 for prior main and 346.77 [before the midpoint preload](https://github.com/mitgor/ftftlc/commit/d2f060d3e6382b1cc23225425baba6ae494065c5).

## At eight blocks

The [C++ kernel](../../compute/kernels.cpp) measures the integer part of llama.cpp Q8_0. Each result sums 32 signed byte products. The test excludes scaling and inference. Eight blocks read 256 bytes from each plane and write 32 bytes. The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) handles signed and unsigned products on bounded, statically separate arrays. It selects groups by the remaining length. There is no separate kernel for the benchmark sizes.

The [previous group](loops.asm#L644) loaded each 32-byte block with an `LDP` on each plane. A full stream on both inputs did poorly in trials at this length. The [new group](loops.asm#L215) combines two addressing modes.

* Four post-indexed `LD1` instructions advance the first cursor by 64 bytes each. The loop starts the next pair of blocks before loading the current pair on the second plane.
* The first `LD1` on the second plane advances that cursor by 64 bytes. Six `LDP` instructions read the rest at offsets 0 through 160 in 32-byte steps from that base. Those loads can issue independently.
* The [paired store](loops.asm#L257) writes eight words. An exact group exits immediately. If more blocks remain, only the second input and output need advancing, by 192 and 32 bytes respectively. Four-block cleanup keeps both planes at fixed offsets.

| Eight-block group through the exit test | Prior | New |
|---|---:|---:|
| Four-register loads / paired loads | 0 / 16 | 5 / 6 |
| `SDOT` / `ADDP` | 16 / 6 | 16 / 6 |
| Instructions from first load through conditional exit | 49 | 44 |

## At 31 blocks

The first 16 results use the [alternate entry](loops.asm#L48) of the 32-block body. When exactly 15 blocks remain after at least one full half, the [longest remainder](loops.asm#L309) still computes twelve results in quartets and then three together. The same schedule handles 47, 63 and subsequent lengths of this form. A standalone 15 uses the regular cleanup.

Previously, the [last three results](loops.asm#L801) needed six paired loads after the stores for the first twelve. Now the last quartet starts the first plane's next 64-byte read while its final dots are in flight. The next two blocks stay in `v16` through `v19`. The [last three reads](loops.asm#L367) finish both planes before the first output store. Each plane ends with a 32-byte paired load. There is no speculative read beyond the final block.

The [last two stores](loops.asm#L383) use offsets 48 and 56 from the original output cursor, eliminating an address calculation. The eight-byte store writes the first two results of the triple and the four-byte store writes the last one.

| Fifteen-block remainder from first load through exit | Prior | New |
|---|---:|---:|
| Four-register loads / paired loads | 12 / 6 | 14 / 2 |
| Input bytes / output bytes | 960 / 60 | 960 / 60 |
| `SDOT` / `ADDP` / `ADDV` | 30 / 11 / 1 | 30 / 11 / 1 |
| Instructions | 81 | 78 |

## Full loop and external compilers

The [full loop](loops.asm#L52) matches the [previous loop](loops.asm#L481) instruction for instruction. It still carries a pair across the midpoint and stops lookahead before the back edge. At 256 blocks it exits before either changed path. Eight trips of 156 instructions execute 512 signed dots in 1,248 loop instructions. The two shorter paths together remove nine static instructions, or 36 bytes, from this worker's Q8 region.

[Apple Clang](loops.asm#L868) and [GCC](loops.asm#L891) use a paired load and two single vector loads per block. Two dependent `SDOT` instructions feed `ADDV`. Clang stores a single lane and counts down. GCC stores the low word and compares pointers. Both execute 11 instructions per block, or 88, 341 and 2,816 for the three sizes. The assembly counts exclude dispatch and the outer repeat loop. Measured counters include both.

## Verification and measurement

The [timed compiler](https://github.com/mitgor/ftftlc/commit/5fef5f6de209a5199d28cb398ea8fdb383805b93) and [prior main](https://github.com/mitgor/ftftlc/commit/4c81ec8da7ff940e1be1267affb80cba331ba7d9) used identical benchmark sources, flags and inputs. The [report verifier](../batch_report.py) checks the source and worker hashes, load order, cursor updates, final stores and full loop. It matches the control's assembly to the [midpoint study](../q8-throughput/loops.asm) and the new native and C workers to the [compositing and lookup study](../../../study/apple_groups/run.json). The [prefix tests](../q8_lengths.py) check every output byte at lengths 1 through 256. [Signed and unsigned tests](../../../study/apple_pair/remainders.c) also cover zero, invalid lengths, extrema, an odd distance between planes and output sentinels.

The [0.4.0 integration](https://github.com/mitgor/ftftlc/commit/8d5436d785123b935b05ec0bd5d9fc072bcbffb4) included the compiler change while timing was in progress. Rebuilding after integration changed the compiler version and executable hash. The merged compiler produced byte-identical native, C and C++ workers for all 15 workloads. The archive retains the compiler identity from the timed run.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks outputs before and after timing and verifies each batch's return sum. Workers warm up for three process CPU seconds and synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. All attempts are archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. The [three-generation repeat](results.md#three-ftftlc-generations) adds the older worker to those four. The [order comparison](results.md#rotating-worker-order) adds four rounds at eight and 31 blocks. Each of the four workers is submitted first once. macOS chooses core placement. Each round reports medians of ten sample averages for repeated calls. The combined comparison pools the 40 averages for each length and worker. Percentages use unrounded medians. Compare workers within a run because load and frequency varied.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the timed compiler and the two controls in separate worktrees. Run the following from the repository root of the study revision.

```sh
git worktree add --detach build/q8-timed 5fef5f6
git worktree add --detach build/q8-control 4c81ec8
git worktree add --detach build/q8-before d2f060d
sh build/q8-control/build-macos.sh
sh build/q8-before/build-macos.sh
sh build/q8-timed/build-macos.sh
python3 study/prepare.py
cp build/q8-timed/build/ftlc-a64-macos build/ftlc-a64-macos
cp build/q8-timed/build/ftftlc build/ftftlc
python3 benchmarks/standard.py --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/q8_lengths.py --pairs
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/q8-before/build/ftftlc -O3 \
  benchmarks/compute/kernels.cpp -o build/q8-before/build/previous
python3 benchmarks/apple/q8_lengths.py --before build/q8-before/build/previous
python3 benchmarks/apple/batch_report.py --q8-pairs --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so the Mach-O identifier and signature match. On any host run `python3 benchmarks/apple/batch_report.py --q8-pairs` to verify the archived assembly, hashes, batches and tables.
