# Standalone 15-block Q8 on Apple M4 Max

[All 15 workloads](results.md) · [Integrated rerun](merged/results.md) · [Rotating worker order](results.md#rotating-worker-order) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

The [previous eight-block change](../q8-short-loads/README.md) improved a standalone eight but raised median CPU time by 0.51% at 15 blocks in the cleanup test. A 15-block input executed the eight-, four-, two- and one-block paths in sequence. A 31-block input already had a faster way to finish its last 15 blocks. The Apple ARM64 backend now shares that finish between the two lengths.

## Results per call

| Q8 blocks | FTFTLC ns | Prior ns | Apple Clang 21 ns | GCC 16.2 ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](results.md#rotating-worker-order) | 3.910 | 3.912 | 4.043 | 4.161 | 11.325 | 11.330 | 11.720 | 12.054 |
| [15](results.md#rotating-worker-order) | **7.246** | 7.320 | 7.479 | 7.565 | **20.940** | 21.151 | 21.580 | 21.825 |
| [31](results.md#rotating-worker-order) | 14.792 | 14.867 | 15.118 | 15.245 | 42.612 | 42.890 | 43.424 | 43.791 |
| [256 standard](results.md#paired-q8-cpu-time-in-ns-per-call) | 88.98 | 89.30 | 94.54 | 93.30 | 345.49 | 345.43 | 362.42 | 360.74 |

At **15 blocks**, median process CPU time fell **1.01%** and cycles fell **1.00%** against prior main. CPU-time savings grew from 2.13% to 3.12% against Clang and from 3.24% to 4.22% against GCC. FTFTLC won all 40 synchronized comparisons against all three controls on both metrics.

The [three-generation comparison](results.md#three-ftftlc-generations) directly tested both sides of the regression. Fifteen blocks took 8.358 ns against 8.433 ns for prior main and 8.493 ns before the eight-block change. That is a 0.88% reduction against prior main and a **1.59% reduction against the older build**. In the [separate cleanup test](results.md#q8-cleanup-groups), 15 blocks took 7.618 ns against 7.704 ns, down 1.11%.

At eight blocks, CPU time changed by less than 0.05% against prior main. The new build won 17 of 40 samples against prior main and all 40 against each external compiler. The extra dispatch costs two instructions. At 31 blocks, CPU time fell 0.50% against prior main with 39 of 40 wins. The full 256-block loop took 0.36% less CPU time, with cycles within 0.02% of the control. Compare within each row because system load differed between runs.

The [continuous repeat](results.md#continuous-q8-control) includes migrations and measured 140.72 ns for 256 blocks versus 140.16 ns for prior main, 0.40% higher. The [prefix test](results.md#q8-by-block-count) and three-generation comparison measured 0.10% and 0.25% less CPU time at that length. All three comparisons remained ahead of Clang and GCC.

FTFTLC led FTLC, Clang and GCC in median CPU time, cycles and retired instructions on [all 15 standard workloads](results.md). Performance cores retired 99.986% of included instructions.

## Integrated rerun

The [merge build](https://github.com/mitgor/ftftlc/commit/e74e77f225f58945e817842e16e06211b3c7b03f) includes the [Apple lookup and compositing changes](../../../study/apple_cursor/README.md) and concurrent Pi and Windows changes. The Q8 C++ executable and the C worker matched the original measurements byte for byte. The native worker for the first ten workloads matched the lookup study. The [integrated report](merged/results.md) uses the same controls, inputs, flags and sampling method.

In the rerun FTFTLC again recorded the lowest median CPU time, cycles and retired instructions on all 15 workloads against FTLC, Clang and GCC. The 750 samples retained 316,554 of 590,491 batches. Performance cores retired 99.946% of the included instructions.

The [256-block comparison](merged/results.md#paired-q8-cpu-time-in-ns-per-call) measured 145.53 ns against 144.93 ns for prior main, 151.75 ns for Clang and 152.00 ns for GCC. CPU time rose 0.42% against prior main, with six wins in ten paired samples. Both FTFTLC builds used 345.77 cycles per call. CPU time remained 4.10% below Clang and 4.26% below GCC.

### Final merge check

The [final compiler build](https://github.com/mitgor/ftftlc/commit/a210be1d6f918543a6073e0defbe733006ee70db) picked up [PR #25](https://github.com/mitgor/ftftlc/pull/25) after timing. All 15 workloads passed the [correctness run](rebuild.json). The C++ worker for Q8 and Sobel and the C worker for SAD and both NGINX workloads match the integrated rerun byte for byte. The native worker for the other ten workloads now matches the [PR #25 study](../../../study/apple_runs/results.md). Its timings remain in that separate report. The final check verifies outputs and binary hashes only.

## What changed in the assembly

The [kernel](../../compute/kernels.cpp) measures the integer dot products of llama.cpp Q8_0. Each result sums 32 signed byte products. Scaling, model evaluation and inference are outside the measurement. The [pass](../../../src/arch/a64/byte_windows.h) handles both signed and unsigned 32-byte dots with bounded counts and separate arrays.

1. The [short entry](loops.asm#L43) checks for exactly 15 blocks when the aligned count is zero. Smaller inputs skip the new reads. Two paired loads fetch the first 64 bytes of A without changing its base. An `ADD` sets the cursor to byte 64.
2. The [long entry](loops.asm#L319) reads those two blocks with a post-indexed `LD1` on the advanced A cursor. Both entries supply the same four vector registers. The [first shared load](loops.asm#L320) reads A blocks 2 and 3. Each subsequent A pair starts before the current B pair, keeping one pair ahead through blocks 12 and 13.
3. Three quartets produce 12 sums. The [last three results](loops.asm#L379) use the carried pair and a final 32-byte read per input. The code stores two words together and the last word separately. Each plane supplies exactly 480 bytes and output occupies 60 bytes.

| Executed operations for 15 blocks | Previous | New |
|---|---:|---:|
| Four-register input loads | 4 | 13 |
| Paired input loads | 21 | 4 |
| Single vector input loads | 2 | 0 |
| Signed dots | 30 | 30 |
| Pairwise adds / horizontal sums | 11 / 1 | 11 / 1 |
| Total instructions including worker dispatch and repeat | 128 | 103 |

[Apple Clang](loops.asm#L872) and [GCC](loops.asm#L895) each execute 15 trips of an 11-instruction loop. Both use a paired load from A and two single vector loads from B, two dependent dots and one horizontal sum per block. Clang stores a lane and counts down. GCC stores the low word and compares pointers. The 165 instructions in those loops exclude dispatch and the outer repeat.

The new entry adds seven static instructions to the FTFTLC worker. Calls with four through 14 blocks execute an extra compare and branch. The [eight-block body](loops.asm#L223), [15-block remainder after a full half](loops.asm#L319) and [32-block loop](loops.asm#L59) retain their instructions and operands up to relocated branches. The [report verifier](../batch_report.py) checks those regions against the prior worker and checks both incoming paths to the shared code.

An [earlier version](https://github.com/mitgor/ftftlc/commit/2036a655288d6eb19f28561a6e2fcae8e29004c7) duplicated the second A load at each entry. It improved 15 blocks but cost 1.81% more cycles at 31 across [four rounds](results.md#rejected-four-block-preload). Sharing that load moved the wide loop from address `0x100001240` to `0x10000123c` in the measured worker. The 31-block instruction sequence stayed the same apart from branch addresses. This suggests sensitivity to code placement. The timing data do not identify a specific hardware cause.

## Measurement

The [timed build](https://github.com/mitgor/ftftlc/commit/8208bdfa5a592133f29d969ceec9412820b13284) and [prior main](https://github.com/mitgor/ftftlc/commit/44fb4a5eff6e8438754d843ae45529f6b9509943) use the same inputs and compiler flags. The previous Q8 assembly matches the [earlier study](../q8-short-loads/loops.asm). The [third build](https://github.com/mitgor/ftftlc/commit/b4b19dfaf6882049d493b7cc98151bcaf38dbf44) predates the eight-block change.

The [standard controller](../batches.py) runs five workers concurrently at `-O3`. Each worker warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. Every batch is archived, including migrations. The controller checks output before and after timing and verifies each batch's return sum.

Only 256 blocks belong to the standard suite. The [prefix controller](../q8_lengths.py) checks every output byte at lengths 1 through 256. The four-worker comparison at 8, 15 and 31 blocks rotates submission order so each worker goes first once. It pools 40 sample averages per length and compiler. The separate five-worker comparison includes the older build at those lengths and 256. Percentages use unrounded medians within each run. Load and frequency vary between runs.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite). Run these commands from the repository root at the published revision on Apple Silicon.

```sh
git worktree add --detach build/q8-control 44fb4a5
git worktree add --detach build/q8-before b4b19df
sh build/q8-control/build-macos.sh
sh build/q8-before/build-macos.sh
sh build-macos.sh
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_lengths.py --pairs --include-fifteen
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/q8-before/build/ftftlc -O3 \
  benchmarks/compute/kernels.cpp -o build/q8-before/build/previous
python3 benchmarks/apple/q8_lengths.py --before build/q8-before/build/previous --include-fifteen
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/batch_report.py --q8-fifteen --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so the Mach-O identifier and signature match. The archived report also includes the rejected preload. To repeat that comparison, build `2036a65` in another worktree and repeat the smoke, standard and rotating-order steps with its compiler and the same control. Run `python3 benchmarks/apple/batch_report.py --q8-fifteen` on any host to verify the archived assembly, hashes, batches and tables.

To reproduce the integrated standard run, check out `e74e77f` in a fresh worktree, build the same `44fb4a5` control and repeat the build, preparation, smoke and standard batch commands above.
