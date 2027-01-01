# Q8 eight-block CPU time on Apple M4 Max

[Original 15 workloads](results.md) · [Integrated rerun](merged/results.md) · [Rotating worker order](results.md#rotating-worker-order) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

The [prior schedule](../q8-pairs/README.md) reduced cycles at eight blocks but increased median process CPU time by 0.09% against its control. Starting six blocks from the second input first recovered that loss. In four additional rounds, median CPU time fell **0.84% against prior main** and cycles fell **0.77%**. FTFTLC beat prior main in 39 of 40 synchronized CPU-time samples and all 40 cycle samples. Against Clang and GCC it won every sample on both metrics.

## Results per call

| Q8 blocks | FTFTLC ns | Prior ns | Apple Clang 21 ns | GCC 16.2 ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](results.md#rotating-worker-order) | 3.478 | 3.507 | 3.608 | 3.692 | 11.251 | 11.338 | 11.623 | 11.893 |
| [31](results.md#rotating-worker-order) | 13.431 | 13.430 | 13.708 | 13.826 | 42.302 | 42.326 | 43.209 | 43.590 |
| [256 standard](q8.json.gz) | 118.59 | 118.34 | 123.88 | 124.12 | 346.35 | 346.52 | 362.65 | 361.53 |

At **eight blocks**, CPU-time savings widened from 2.79% to 3.60% against Clang and from 5.00% to 5.80% against GCC. The new build led in every submission order. In the [separate cleanup test](results.md#q8-cleanup-groups), eight blocks took 3.269 ns versus 3.295 ns, a 0.78% reduction. The gain comes with an instruction cost. The new group retires about 69 instructions per call including dispatch, compared with 66 previously. Twelve blocks also improved by 0.45%. At 15 blocks the median rose 0.51% but still beat Clang and GCC.

The [three-generation run](results.md#three-ftftlc-generations) compared both sides of the original regression in the same round. Eight blocks took 3.527 ns with the new build, 3.552 ns with prior main and 3.572 ns before the short streams. This is a 0.70% improvement against prior main and 1.25% against the older build. The same run at 31 blocks measured 42.39 cycles on both recent builds and 42.64 on the older one.

At **31 blocks**, the four-round CPU-time median was 0.01% higher than prior main. It remained 2.02% below Clang and 2.86% below GCC. The [initial prefix test](results.md#q8-by-block-count) showed a 0.09% reduction against prior main. At **256 blocks**, the standard run was 4.27% ahead of Clang and 4.46% ahead of GCC on CPU time. Against prior main the median rose 0.21% in the suite and 0.31% in the [unfiltered control](results.md#continuous-q8-control). It fell 0.27% in the prefix test and changed by less than 0.01% in the three-generation test. Cycles in those four comparisons stayed within 0.13% of prior main.

Only the 256-block row is part of the standard suite. FTFTLC had the lowest median CPU time, cycles and retired instructions against FTLC, Clang and GCC on [all 15 workloads](results.md). The short rows pool 40 sample averages per worker. Compare within each row because frequency and system load varied between runs.

## Integrated rerun

The [merge build](https://github.com/mitgor/ftftlc/commit/91347f9b8dd0cdee0c1619add270f178e7de82a4) also includes the [lookup and compositing changes](../../../study/apple_wide/README.md). The C and C++ workers, including the Q8 binary, match the original run byte for byte. The native worker for the first ten workloads matches the lookup study. Both runs use the same controls, inputs and flags. Compare Q8 against the control in its own run because the CPU clock varied.

FTFTLC led FTLC, Clang and GCC in median process CPU time, cycles and instructions on all 15 workloads again. The 750 samples retained 313,390 of 522,857 batches. Performance cores retired 99.961% of the included instructions.

The [integrated standard test](merged/results.md#paired-q8-cpu-time-in-ns-per-call) measured **115.64 ns** for 256 blocks against 115.63 ns for prior main, 121.01 ns for Clang and 120.61 ns for GCC. That is 0.01% above prior main and 4.44% and 4.12% below Clang and GCC respectively. Cycle counts were 345.20, 345.15, 361.00 and 360.06 in the same order.

## Eight-block load order

The [C++ kernel](../../compute/kernels.cpp) measures the integer dot products in llama.cpp Q8_0. Each result sums 32 signed byte products. Scaling, model evaluation and inference are outside the measurement. The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) also handles unsigned byte products on bounded, statically separate arrays. The schedule applies whenever general cleanup has at least eight results to compute, including the first eight of a 12-block input.

The [previous group](loops.asm#L647) began with three four-register loads. They brought in four blocks from A and two from B. Each subsequent pair started a new A read before the corresponding B pair. The [new group](loops.asm#L215) starts six B blocks and two A blocks before the first dot.

1. Two post-indexed `LD1` instructions read B blocks 0 through 3. Two `LDP` instructions read blocks 4 and 5 from the advanced B pointer. Two more paired loads supply A blocks 0 and 1.
2. After [four signed dots](loops.asm#L225) consume the first pair, the next two paired loads fetch B blocks 6 and 7 into the freed registers. The B cursor stays at byte 128. Loading all eight B blocks before the first dot caused a vector spill and reload in the pilot.
3. Two paired loads supply A blocks 2 and 3. The second quartet needs only two more four-register loads from A. All four accumulators still use two `SDOT` operations each, and three `ADDP` instructions reduce each quartet.
4. The [paired store and exit](loops.asm#L260) write 32 bytes. For larger remainders A is already at byte 256. B advances another 128 bytes and the output advances 32 bytes. Exact groups skip those updates.

| Eight blocks from first load through conditional exit | Prior | New |
|---|---:|---:|
| Input bytes / output bytes | 512 / 32 | 512 / 32 |
| Four-register loads / paired loads | 5 / 6 | 4 / 8 |
| Separate address additions | 0 | 2 |
| `SDOT` / `ADDP` | 16 / 6 | 16 / 6 |
| Executed instructions | 44 | 47 |

The schedule trades three extra instructions for earlier reads. Both [Apple Clang](loops.asm#L862) and [GCC](loops.asm#L885) use one paired load, two single vector loads, two dependent dots and a horizontal sum per block. Clang stores a single lane and counts down. GCC stores the low word and compares pointers. Both execute 88 loop instructions at eight blocks. The static counts exclude dispatch and the outer repeat loop, which the measurements include.

## Longer inputs

At 31 blocks the [alternate entry](loops.asm#L48) computes 16 results, followed by the [specialized 15-block remainder](loops.asm#L312). At 256 blocks the [full loop](loops.asm#L52) executes eight trips of 156 instructions, carrying the next pair across the midpoint. Both paths bypass the new group. The [report verifier](../batch_report.py) compares instructions and operands with the timed control for the full loop and the 15-block remainder, excluding relocated branches. It checks the short path's load order, absence of stack accesses and cursor updates.

## Verification and measurement

The [timed compiler](https://github.com/mitgor/ftftlc/commit/b85807f0ea9b6e0014d32dba325fd7940f7100be) and [prior main](https://github.com/mitgor/ftftlc/commit/b4b19dfaf6882049d493b7cc98151bcaf38dbf44) used the same inputs, benchmark sources and flags. The control's Q8 assembly matches the [previous study](../q8-pairs/loops.asm). The [older build](https://github.com/mitgor/ftftlc/commit/4c81ec8da7ff940e1be1267affb80cba331ba7d9) supplied that study's control. The verifier checks the older worker's hash against that archive. The [prefix tests](../q8_lengths.py) check every output byte at lengths 1 through 256. [Signed and unsigned tests](../../../study/apple_pair/remainders.c) also cover zero, invalid lengths, extrema, an odd distance between planes and output sentinels.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks outputs before and after timing and verifies each batch's return sum. Workers warm up for three process CPU seconds and synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. All attempts are archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. The [three-generation repeat](results.md#three-ftftlc-generations) adds the older worker to those four. The [order comparison](results.md#rotating-worker-order) adds four rounds at eight and 31 blocks. Each of the four workers is submitted first once. macOS chooses core placement. Each round reports medians of ten sample averages for repeated calls. The combined comparison pools the 40 averages for each length and worker. Percentages use unrounded medians. Compare workers within a run because load and frequency varied.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the timed compiler and the two controls in separate worktrees. Run the following from the repository root of the study revision.

```sh
git worktree add --detach build/q8-timed b85807f
git worktree add --detach build/q8-control b4b19df
git worktree add --detach build/q8-before 4c81ec8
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
python3 benchmarks/apple/batch_report.py --q8-short-loads --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so the Mach-O identifier and signature match. On any host run `python3 benchmarks/apple/batch_report.py --q8-short-loads` to verify the archived assembly, hashes, batches and tables.

To repeat the integrated measurements in a fresh worktree at `91347f9`, build the same `b4b19df` control, run `sh build-macos.sh` and `python3 study/prepare.py`, then repeat the smoke command and `python3 benchmarks/apple/batches.py` above. The archive check verifies both standard runs and compares their worker hashes.
