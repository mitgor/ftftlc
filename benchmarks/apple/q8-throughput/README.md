# Q8 at 256 blocks on Apple M4 Max

[All 15 results](results.md) · [Paired samples](results.md#paired-q8-cpu-time-in-ns-per-call) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

At **256 blocks**, FTFTLC used **0.34% less process CPU time than prior main, 4.62% less than Apple Clang and 4.37% less than GCC**. In the same run, prior main led Clang by 4.30% and GCC by 4.05%. The new schedule saves about 0.88 cycles per call. FTFTLC also recorded lower median CPU time, cycles and retired instructions than FTLC, Clang and GCC on [all 15 standard workloads](results.md).

## Results per call

| Blocks | FTFTLC ns | Prior ns | Apple Clang 21 ns | GCC 16.2 ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](q8_8.json.gz) | 4.152 | 4.151 | 4.225 | 4.374 | 11.43 | 11.44 | 11.65 | 12.02 |
| [31](q8_31.json.gz) | 15.032 | 15.031 | 15.261 | 15.374 | 42.79 | 42.79 | 43.45 | 43.79 |
| [256 standard](q8.json.gz) | **126.97** | 127.40 | 133.12 | 132.78 | **345.84** | 346.72 | 361.76 | 360.94 |

Only the 256-block row is part of the standard suite. In the [cleanup run](results.md#q8-cleanup-groups), eight blocks used 1.73% less CPU time than Clang and 5.08% less than GCC. At [31 blocks](results.md#q8-by-block-count) the leads were 1.50% and 2.22%. Both lengths measured less than 0.03% slower than prior main. FTFTLC led both external compilers at all ten diagnostic lengths. The largest increase against prior main was 0.28% at four blocks, which skips the changed loop.

## Checking the 256-block regression

In the [31-block study](../q8-31/README.md), CPU time at 256 blocks rose 1.17% while cycles fell 0.04%. Both builds in that study ran the same full loop. The earlier unfiltered control even reversed the timing order. The new comparison uses simultaneous controls to separate a small scheduling gain from run-to-run frequency changes.

* In the [standard samples](results.md#paired-q8-cpu-time-in-ns-per-call), the new loop beat prior main in seven of ten CPU-time measurements and all ten cycle measurements. It beat Clang and GCC in all ten on both metrics.
* In the [continuous control](results.md#continuous-q8-control), which includes migrations, the median fell from 123.45 to 122.85 ns and from 349.88 to 348.88 cycles. This repeat used the same five workers.
* The [four-worker test](results.md#q8-by-block-count) measured 121.23 versus 121.62 ns and 346.21 versus 347.14 cycles at 256 blocks.
* The [three-generation repeat](results.md#three-ftftlc-generations) adds [the build before the 31-block change](https://github.com/mitgor/ftftlc/commit/a2e67894165b413c64c6765058688297423c1d52). Its worker matches the prior worker in the [31-block archive](../q8-31/run.json). At 256 blocks the new loop took 104.028 ns, versus 104.338 ns for prior main and 104.301 ns for the older build. It used 345.09 cycles versus 345.95 for both controls. At 31 blocks it retained the 28-instruction saving and used 0.97% less CPU time than the older build. All three builds were within 0.1% at eight blocks.

The 256-block improvement is small compared with the variation between samples. The standard CPU-time median absolute deviations were 1.71% and 1.48% for the new and prior builds. The consistent reduction of about one cycle across four runs is stronger evidence than any single timing. Compare within each run because system load varied. Including the discarded batches in the standard comparison gave 128.00 versus 128.54 ns.

## The 32-block loop

The [C++ kernel](../../compute/kernels.cpp) computes the integer dot product in llama.cpp Q8_0. Each result sums 32 signed byte products. This test excludes scaling and inference. The 256-block input occupies two 8 KiB planes and produces 1 KiB of output. The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) applies to bounded signed or unsigned 32-byte products with proven separate global storage. It uses the runtime length and has no test for 256.

[Apple Clang 21](loops.asm#L876) and [GCC 16.2](loops.asm#L899) each run 256 iterations. Both use a paired load for one plane and two single vector loads for the other. Two dependent `SDOT` instructions accumulate one block, then `ADDV` reduces four lanes. Clang stores a single lane and decrements a counter. GCC stores the low word and compares pointers.

FTFTLC uses independent accumulators and reduces four results into one vector with three `ADDP` instructions. Each post-indexed `LD1` reads four registers, enough for two consecutive blocks on one plane. Each `ST1` writes 16 results. The [prior loop](loops.asm#L489) started the load sequence again after each store, so the [second half](loops.asm#L566) opened with three loads before the first dot.

The new loop starts with the second input plane. This lets the alternate entry advance that pointer with one load while preserving the original base for cleanup. For a full trip the sequence is now continuous across the midpoint.

1. The [full entry](loops.asm#L52) reads blocks 0 and 1 of the second plane. Each subsequent pair begins by reading the next pair of that plane and the current pair of the first plane.
2. The [load at `0x100001328`](loops.asm#L118) brings blocks 16 and 17 into `v16` through `v19` before the last first-plane load of the first half. Those registers survive the [store](loops.asm#L129). The second half opens with just two loads. Its first `SDOT` uses `v16` at `0x100001368`.
3. The final pair skips lookahead. The [second store and back edge](loops.asm#L205) advance to the next trip only if the output cursor has not reached the aligned limit.

| Per trip | Prior FTFTLC | FTFTLC |
|---|---:|---:|
| Four-register reads before / after the first store | 16 / 16 | 17 / 15 |
| Input bytes / output bytes | 2,048 / 128 | 2,048 / 128 |
| `SDOT` / `ADDP` / zero initializations | 64 / 24 / 32 | 64 / 24 / 32 |
| Loop instructions | 156 | 156 |

Both FTFTLC loops execute 1,248 instructions over eight trips, compared with 2,816 for each external compiler. All four execute 512 signed dots. The change shifts when input becomes available without reducing the total work or increasing traffic. The instruction counts here exclude dispatch and the outer repeat loop, which the measurements include.

For an odd number of full 16-block groups, the [alternate entry](loops.asm#L48) preloads the first pair and branches to the second half. That load replaces the one moved above the store, adding four bytes of static code. At 31 blocks the next 15 results still use the [twelve plus three path](../q8-31/README.md#the-31-block-path). At eight blocks [the branch before dispatch](loops.asm#L43) skips the stream entirely and uses the [fixed-offset loads](../q8-eight/README.md#fixed-offset-loads).

## Verification and measurement

The [timed compiler](https://github.com/mitgor/ftftlc/commit/fde53ca6dc3cb931365a0368097b5737194511b0) and [prior main](https://github.com/mitgor/ftftlc/commit/d2f060d3e6382b1cc23225425baba6ae494065c5) used identical inputs, benchmark sources and flags. The [report verifier](../batch_report.py) matches the prior Q8 disassembly against the [31-block archive](../q8-31/loops.asm), checks worker hashes and validates the alternate entry, register groups, loop counts and cleanup. The [prefix tests](../q8_lengths.py) check every output byte at lengths 1 through 256. [Signed and unsigned tests](../../../study/apple_pair/remainders.c) also cover zero, invalid lengths, extrema, an odd distance between planes and output sentinels.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks outputs before and after timing and verifies each batch's return sum. Workers warm up for three process CPU seconds and synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. All attempts are archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. The [three-generation repeat](results.md#three-ftftlc-generations) adds the older worker to those four. Each number is the median across ten sample averages for repeated calls. Percentages use unrounded medians. Compare workers within a run because load and frequency varied.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the timed compiler and the two controls in separate worktrees. Run the following from the repository root of the study revision.

```sh
git worktree add --detach build/q8-timed fde53ca
git worktree add --detach build/q8-control d2f060d
git worktree add --detach build/q8-before a2e6789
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
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/q8-before/build/ftftlc -O3 \
  benchmarks/compute/kernels.cpp -o build/q8-before/build/previous
python3 benchmarks/apple/q8_lengths.py --before build/q8-before/build/previous
python3 benchmarks/apple/batch_report.py --q8-throughput --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so the Mach-O identifier and signature match. On any host run `python3 benchmarks/apple/batch_report.py --q8-throughput` to verify the archived assembly, hashes, batches and tables.
