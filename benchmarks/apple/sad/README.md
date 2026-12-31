# FFmpeg block SAD on the Apple M4 Max

[All 15 results](results.md) · [Paired samples](results.md#paired-ffmpeg-sad-cpu-time-in-ns-per-call) · [Load order comparison](results.md#sad-load-order) · [Measured assembly](loops.asm) · [Counters and hashes](run.json)

The [C worker](../../compute/kernels.c) computes 32 independent sums of absolute differences (SADs). Each result is the sum of 256 absolute differences between corresponding unsigned bytes in two 16×16 blocks. A call reads 16 KiB and writes 128 bytes. The benchmark measures this kernel with resident input. It excludes video decoding, motion search and file I/O.

On the M4 Max the new build took **115.09 ns per call** against 115.86 ns for [prior FTFTLC](https://github.com/mitgor/ftftlc/commit/bd2e7486783b8fd7579babb0197c37e448d7684b), about 0.7% less CPU time. The margin over Apple Clang 21 grew from 56.0% to 56.3%. The margin over GCC 16.2 grew from 12.9% to 13.5%.

The change is small. The new build used less CPU time in nine of ten [paired samples](results.md#paired-ffmpeg-sad-cpu-time-in-ns-per-call). In the eighth sample it took 0.12% longer. Median cycles fell from 362.32 to 359.14, and all ten pairs favored the new schedule by 0.80–0.92% in cycles. Both versions retired about 1,721 instructions per call. The median absolute deviations in CPU time were 0.25% for the new build and 0.39% for the old one.

About half of the SAD batches met the P-core threshold. Including every recorded batch gave 123.70 ns for the new build and 125.24 ns for the prior one. The results describe this M4 Max under load. A different CPU, data layout or working set may favor a different schedule.

## What the assembly does

[Apple Clang 21](loops.asm#L907) computes sixteen `UABD.16B` vectors per block. It uses widening adds and shifts to form halfwords and then words. Counting both lower and upper halves gives 12 `UADDL`, 24 `USHLL` and 40 `UADDW` instructions per block, followed by a reduction to a scalar result. [GCC 16.2](loops.asm#L1049) replaces the widening arithmetic with sixteen `UDOT.4S` operations against a vector of ones. Every dot product updates the same accumulator, `v27`. Both compilers use eight paired loads from the first input, sixteen single vector loads from the second, and one horizontal sum and word store per block.

[Prior FTFTLC](loops.asm#L321) already paired the loads from both inputs. Even and odd 16-byte chunks accumulate independently. An `ADD.4S` joins the two partial sums of each block. Three `ADDP.4S` instructions reduce four blocks into one vector for a [single store](loops.asm#L523). The [compiler change](https://github.com/mitgor/ftftlc/commit/855e0da177f0e9f5791a7b348e0ad34b7d3cdda2) preserves those operations and changes when the input vectors become available.

| Main loop per 32 blocks | Clang | GCC | Prior FTFTLC | New FTFTLC |
|---|---:|---:|---:|---:|
| Trips | 32 | 32 | 8 | 8 |
| Instructions per trip | 128 | 62 | 212 | 212 |
| Instructions per call inside the loop | 4,096 | 1,984 | 1,696 | 1,696 |
| Paired vector loads | 256 | 256 | 512 | 512 |
| Single vector loads | 512 | 512 | 0 | 0 |
| Byte difference vectors | 512 | 512 | 512 | 512 |
| Unsigned dot products | 0 | 512 | 512 | 512 |
| Stores | 32 | 32 | 8 | 8 |

These counts come from the loop back edges in the disassembly. Process counters also include setup, dispatch and worker overhead. The C worker is 67,440 bytes in both FTFTLC builds. Their instruction listings differ only in the SAD loop. The C++ and native worker listings are identical across the two builds, so changes in those timings reflect measurement variation.

### Four paired loads at a time

The old loop loaded 32 bytes from A and 32 from B, then computed two differences and two dot products. The [new loop](loops.asm#L22) loads 64 bytes from each plane before starting arithmetic. In B it loads offsets 32 and 48 before offsets 0 and 16. The first `UABD` still pairs A at offset 0 with B at offset 0.

```asm
ldp      q22, q23, [x10]          // A at 0 and 16
ldp      q24, q25, [x10, #0x20]   // A at 32 and 48
ldp      q26, q27, [x12, #0x20]   // B at 32 and 48
ldp      q28, q7,  [x12]          // B at 0 and 16
uabd.16b v22, v22, v28
udot.4s  v17, v22, v16
uabd.16b v22, v23, v7
udot.4s  v21, v22, v16
uabd.16b v22, v24, v26
udot.4s  v17, v22, v16
uabd.16b v22, v25, v27
udot.4s  v21, v22, v16
```

This schedule keeps eight input vectors live at once, up from four, without spilling in the measured loop. A [third build](loops.asm#L620) uses the same four loads but visits both planes in ascending order. Comparing the three schedules tests the effect of instruction order while keeping the arithmetic and input data fixed. The counters cannot isolate a particular load port, cache bank or execution unit.

### Isolating the scheduling change

In the [three-way comparison](results.md#sad-load-order), the prior 32-byte schedule took 362.25 cycles per call. Loading 64 bytes in ascending order on both planes took 360.78 cycles. Reversing the two B pairs reduced that to 359.10 cycles. All ten paired samples favored the final schedule over both alternatives in cycles. All three builds retired about 1,720 instructions per call.

The CPU-time difference between the two 64-byte schedules was only 0.49%, smaller than either schedule's median absolute deviation. Including migrations in this experiment put the forward schedule slightly ahead, at 129.84 versus 129.98 ns. Both still beat the prior 131.20 ns. In the [independent continuous run](results.md#continuous-ffmpeg-sad-control) the final build used 0.52% less CPU time and 0.82% fewer cycles than the prior build. The evidence for a small cycle saving is more consistent than the size of the time saving.

## Scope and correctness

The [ARM64 backend](../../../src/arch/a64/byte_windows.h) selects the new schedule for 256-byte unsigned SAD reductions on macOS with DotProd enabled. It still requires a recognized reduction and a contiguous array of 32-bit outputs. The compiler checks the capacities of distinct arrays or tests that the output is disjoint from both input spans and that subscripts fit. Short batches, leftover blocks and overlapping buffers retain the original fallback. Other block widths and the Q8 schedule are unchanged.

Each load stays inside the same 64-byte region. The maximum possible sum per block is 65,280. The [tests](../../compute/edges.c) flip one bit at every possible byte position in seven blocks, giving a distinct known answer per block across the vector loop and its tail. They also exercise 0–32 blocks, opposing extremes, unaligned data, outputs overlapping both planes and the last input against a protected page. The [Mac check](../../compute/check-macos.sh) compares all output bytes with unoptimized Clang, checks the load order in all sixteen windows of the wide loop, and repeats the correctness test with DotProd disabled.

## Measurement

The [batch controller](../batches.py) uses the standard smoke-tested binaries, fixtures and reference outputs at `-O3`. Workers verify output before and after timing and check the return sum for each batch. Five workers run concurrently, warm up for three process CPU seconds and synchronize at the start of each sample.

Other jobs were active. macOS controls placement. The controller targets 5 ms batches and includes those with at least 99% of instructions retired on P cores, in chronological order, until each sample accumulates at least two CPU seconds. Each time is the median of ten sample ratios of total CPU time to calls. No speed cutoff is used. The [archives](results.md#batches-retained) also retain every excluded batch.

The [continuous control](results.md#continuous-ffmpeg-sad-control) uses the standard two-second timer and includes every interval, regardless of migration. The separate [load order test](results.md#sad-load-order) runs the three FTFTLC schedules concurrently with the same P-core rule as the full suite. Compare builds within each experiment. Changes in clock speed and scheduling can affect absolute times between experiments.

## Reproduce

Follow the [native suite prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the [prior compiler](https://github.com/mitgor/ftftlc/commit/bd2e7486783b8fd7579babb0197c37e448d7684b) separately. For the forward-order comparison, unpack an isolated compiler source tree and change only the B load order.

```sh
git worktree add --detach build/sad-control bd2e748
sh build/sad-control/build-macos.sh
mkdir -p build/sad/forward-src
git archive 855e0da src build.sh build-macos.sh checksums.txt | tar -xf - -C build/sad/forward-src
sed -i '' 's/int slot = two_pairs ? (u \^ 2) : u;/int slot = u;/' build/sad/forward-src/src/arch/a64/byte_windows.h
sh build/sad/forward-src/build-macos.sh
FTLC_NOCACHE=1 build/sad/forward-src/build/ftftlc -O3 benchmarks/compute/kernels.c -o build/sad/forward
sh benchmarks/run.sh --native --smoke --previous build/sad-control/build/ftftlc
sh benchmarks/compute/check-macos.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py --sad --forward build/sad/forward
python3 benchmarks/apple/batch_report.py --sad --local
otool -tvV build/standard/c/ftftlc
```

Results go to `build/standard/batches/`. The forward build and `--forward` option are only needed for the three-way comparison. On any host, `python3 benchmarks/apple/batch_report.py --sad` checks the archived hashes, recomputes every sample and verifies the published tables.
