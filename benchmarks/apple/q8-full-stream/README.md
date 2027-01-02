# Apple M4 Max Q8 at 256 blocks

[Standard results](results.md) · [Integrated rerun](merged/results.md) · [Rotating worker order](results.md#rotating-worker-order) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

In the [last integrated run](../q8-fifteen/merged/results.md#paired-q8-cpu-time-in-ns-per-call), the 256-block dot product took 145.53 ns against 144.93 ns for the previous compiler. The 0.42% increase came with virtually identical cycle counts (345.771 and 345.774) and the same loop. That made it difficult to attribute the CPU-time difference to the compiler. This study compares a new schedule with both generations on the same input.

## Standard workload

| Compiler | CPU ns per call | Cycles | Retired instructions |
|---|---:|---:|---:|
| FTFTLC | 150.678 | 346.35 | 1,287.6 |
| Prior main | 150.847 | 346.81 | 1,274.7 |
| Apple Clang | 158.262 | 362.89 | 2,832.0 |
| GCC | 157.661 | 361.96 | 2,836.0 |

The new build used **0.11% less CPU time** and **0.14% fewer cycles** than prior main. It won [nine of ten CPU-time samples](results.md#paired-q8-cpu-time-in-ns-per-call) and all ten cycle comparisons. Its CPU-time lead rose from 4.69% to **4.79%** against Clang and from 4.32% to **4.43%** against GCC. The change costs about 13 additional retired instructions per call. Compare workers within each run because frequency and machine load varied.

## Rotating comparisons

| Blocks | FTFTLC ns | Prior main ns | Clang ns | GCC ns | CPU time vs prior main | CPU wins vs prior main |
|---:|---:|---:|---:|---:|---:|---:|
| 8 | 3.6299 | 3.6312 | 3.7793 | 3.8722 | −0.04% | 17/40 |
| 15 | 6.5867 | 6.5699 | 6.8032 | 6.8801 | +0.26% | 8/40 |
| 31 | 13.0185 | 13.0299 | 13.3064 | 13.4353 | −0.09% | 29/40 |
| 256 | 104.4394 | 104.6032 | 109.3251 | 109.0723 | −0.16% | 40/40 |

At 256 blocks the [rotating comparison](results.md#rotating-worker-order) also reduced cycles in all 40 comparisons, from a median of 345.036 to 344.323. The CPU-time advantage grew from 4.32% to 4.47% over Clang and from 4.10% to 4.25% over GCC. The [prefix check](results.md#q8-by-block-count) and [three-generation test](results.md#three-ftftlc-generations) found 0.20% and 0.06% less CPU time than prior main. The [continuous run](results.md#continuous-q8-control), including migrations, measured 119.26 ns against 119.67 ns.

All three short lengths retained their lead over both external compilers. Eight blocks were essentially tied with prior main. At 31 blocks FTFTLC beat prior main on cycles in 37 of 40 samples. At **15 blocks**, CPU time was 0.26% higher and cycles were 0.14% higher in the rotating test. In the [separate cleanup test](results.md#q8-cleanup-groups) CPU time was 0.24% lower. In the three-generation test it was 0.31% higher than prior main but still 1.50% lower than before the standalone 15-block optimization. The sign of this small difference varied across runs.

Across [all 15 standard workloads](results.md), FTFTLC recorded lower median process CPU time, cycles and retired instructions than FTLC, Clang and GCC. Performance cores retired 99.936% of included instructions.

## Integrated rerun

The [integrated build](https://github.com/mitgor/ftftlc/commit/c9d4516eb8746ca24cccca86a9f89239f784f7bb) includes the [Pi 5 changes](../../../study/rpi5/results/latest/summary.md) and [Apple lookup and compositing changes](../../../study/apple_spans/README.md) that landed during testing. The [second standard run](merged/results.md) uses the same control and inputs as the first. Only the FTFTLC native worker changed. The C and C++ workers, including the Q8 code, are byte-identical across the two runs.

At 256 blocks median CPU time fell **0.18%**, from 120.318 to 120.096 ns. Clang took 125.582 ns and GCC took 125.255 ns. The CPU-time lead grew from 4.19% to **4.37%** over Clang and from 3.94% to **4.12%** over GCC. Cycles fell from 345.932 to 345.557. The new build won nine of ten CPU-time comparisons and all ten cycle comparisons against the control. It retired 1,287 instructions per call against 1,274 for the control.

The [750 integrated samples](merged/run.json) had 99.997% of instructions on performance cores. FTFTLC led FTLC, Clang and GCC in median CPU time, cycles and instructions on all 15 workloads again.

## Assembly

The [C++ kernel](../../compute/kernels.cpp) takes two signed 32-byte blocks per result, one from each input plane. All four compilers emit two NEON `SDOT` instructions per result. At 256 blocks they read 16 KiB, execute 512 dots and store 1 KiB of results.

Clang and GCC each execute an 11-instruction loop 256 times. Both read one plane with `LDP`, read the other with two `LDR` instructions and reduce a single accumulator with `ADDV`. Clang stores a lane with `ST1` and decrements a count with `SUBS`. GCC uses `STR` and checks the output address with `CMP`.

The [prior FTFTLC loop](../q8-fifteen/loops.asm) handled 32 results in two groups. It loaded a pair from plane B early across the first store, then restarted the load sequence after every second store. The [new loop](loops.asm) uses the same vector arithmetic, with the preload carried across every loop branch. The backend applies this schedule to bounded signed or unsigned 32-byte dot products with proven disjoint buffers on Apple ARM64. It has no test for a specific benchmark or for a count of 256.

| Measured worker address | Action |
|---|---|
| `0x100001204` | Load two B blocks into `v16–v19`. Reserve 16 results for the final group. |
| `0x100001224` | Start the repeating group with the next B pair and current A pair. Issue 32 dots and 12 pairwise reductions across 16 results. |
| `0x100001328` | Refill `v16–v19` with the first B pair of the next group before the last A load. |
| `0x100001354` | Store four vectors, subtract 16 from the count and branch back with `CBNZ`. The pair stays in registers. |
| `0x100001360` | Finish the reserved group with 15 loads. No load reaches past its last block. |

At 256 blocks, the preload, 15 trips of 79 instructions and a 76-instruction final group take 1,262 instructions. The old body took 1,248 across eight trips. Those counts exclude dispatch and the worker repeat loop. The load count is exactly `1 + 15 × 16 + 15 = 256` four-register reads. The [report check](../batch_report.py) compares the load, arithmetic and store sequences against the prior worker, allowing pointer registers to change.

For 16 through 31 blocks, execution goes straight from the preload to the final group. A 31-block input continues into the existing 15-block finish. Its shared vector code now starts on a 32-byte boundary. Inputs below 16 bypass the preload. One to three blocks retain their direct entries. A standalone 15 skips the output end calculation, which now runs only for the ordinary cleanup groups. The schedule for eight results is unchanged apart from register allocation.

## Measurement

The [timed compiler](https://github.com/mitgor/ftftlc/commit/cbab6d468fecc7f1a4bdadcaa909e595d0323090) and [prior main](https://github.com/mitgor/ftftlc/commit/79b7e52b3a5ec0add337f11e778ced9fdaa18ddc) built the same workers at `-O3`. The previous worker matches the [standalone 15-block study](../q8-fifteen/loops.asm) instruction for instruction. The [older compiler](https://github.com/mitgor/ftftlc/commit/44fb4a5eff6e8438754d843ae45529f6b9509943) predates that change.

The [standard controller](../batches.py) runs five workers concurrently. Each warms up for three process CPU seconds. Workers synchronize at the start of ten samples. Batches target 5 ms, and each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. The archive retains all attempts, including migrations. The harness verifies output before and after timing and checks the return sum of each batch.

Only 256 blocks count toward the standard suite. The [length controller](../q8_lengths.py) checks every output byte at lengths 1 through 256. At 8, 15, 31 and 256 it rotates the four workers through all four starting positions, pooling 40 sample averages per compiler and length. A separate five-worker comparison includes the older compiler at those lengths. Percentages use unrounded medians.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite). Run these commands from the repository root on Apple Silicon. Use revision `b1f6dc7` for the first run and `c9d4516` for the integrated standard suite. Both produce the same Q8 worker.

```sh
git worktree add --detach build/q8-control 79b7e52
git worktree add --detach build/q8-before 44fb4a5
sh build/q8-control/build-macos.sh
sh build/q8-before/build-macos.sh
sh build-macos.sh
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_lengths.py --pairs --include-fifteen --include-full
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/q8-before/build/ftftlc -O3 \
  benchmarks/compute/kernels.cpp -o build/q8-before/build/previous
python3 benchmarks/apple/q8_lengths.py --before build/q8-before/build/previous --include-fifteen
python3 benchmarks/apple/q8_lengths.py --cleanup
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/batch_report.py --q8-full-stream --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so its identifier and signature match. Run `python3 benchmarks/apple/batch_report.py --q8-full-stream` on any host to verify the archived assembly, hashes, batches and tables.
