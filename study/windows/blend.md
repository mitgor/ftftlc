# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows compiler](https://github.com/mitgor/ftftlc/commit/e5eddba03a0725f9ae9169731d296b70f5badff6) applies two ideas from [Apple Silicon](../apple_groups/README.md). It amortizes the compositing loop test across independent vectors and shares a bounds check across multiple queries. Neither change depends on a function name or a particular input length. The [earlier AVX2 study](https://github.com/mitgor/ftftlc/blob/4c81ec8/study/windows/blend.md) describes the starting point.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.10891 | 4.02173 | 1.52537 | 3.83878 |
| Composite, instructions | 2,757 | 100,375 | 34,889 | 94,245 |
| Lookup, µs | 1.74629 | 2.61088 | 2.38591 | 2.55699 |
| Lookup, instructions | 54,406 | 81,981 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.39× for FTLC, 3.44× for Clang, 3.36× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) ran the same inputs on the release candidate and [PR #19](https://github.com/mitgor/ftftlc/commit/4c81ec8) concurrently. Its medians can differ from the main four-compiler run.

* Compositing fell from 0.2218 to 0.1079 µs per call, **51.37% less CPU time** and **53.73% fewer estimated instructions**.
* Standard lookup fell from 1.7743 to 1.7075 µs per call, **3.76% less CPU time** and **12.95% fewer estimated instructions**.
* Lookup CPU time fell 21.90% on the 25%-full table and 6.64% on the 87.5%-full table. The two additional fixtures use a 50% hit rate. The standard table is 75% full with 75% hits.

Nine workloads met the [repeat criterion](results/summary.md#windows-timing-variability). FTFTLC recorded the lowest median on each second run. Relative median absolute deviation fell below 1.1% for every repeat. Heapsort's initial 0.6% lead over GCC was smaller than the relative deviations of 13.8% and 14.3%. The repeat measured 4.6085 µs for FTFTLC and 4.8355 µs for GCC. Block SAD was close on the repeat at 47.7 ns for FTFTLC versus 48.0 ns for FTLC.

Absolute times shifted for several compilers between runs. Process CPU time excludes time spent off CPU, but clock changes, thread placement and shared resources can still affect it. This experiment did not isolate their individual contributions.

## Alpha compositing

For foreground channel `x`, background channel `y` and foreground alpha `a`, the source computes

```text
s = x*a + y*(255-a)
u = s + 128
channel = (u + (u >> 8)) >> 8
```

The [shared algorithm](../../src/arch/rgba.h) unpacks the two planes into adjacent byte pairs. Within each 128-bit lane, foreground alpha lands at byte 6 or 14. A lane-local shuffle repeats it and XOR with alternating 0 and 255 constructs the unsigned weights `a, 255-a`. XOR with 128 converts each color to its signed offset from 128.

`vpmaddubsw` forms two products and sums them into one signed word per channel. The weights sum to 255, so even the extremes of the centered sum are **−32,640 and 32,385**. Saturation is impossible. Flipping bit 15 adds 32,768 modulo 65,536. That cancels the centering offset of 32,640 and adds the rounding bias of 128.

For this unsigned word, `vpmulhuw` by 257 computes `floor(257*u / 65536)`. This equals the source expression because `floor((u + floor(u/256))/256)` is unchanged if the inner fractional part is retained. The result fits in one byte. Lane-local packing restores pixel order and OR sets alpha to 255.

The [x64 emitter](../../src/arch/x64/codegen.cpp) uses ZMM16–21 for the shuffle and five broadcast constants. It performs two independent 64-byte blends per trip using ZMM22–27. The constants stay outside the loop. Each 128-bit lane does the same arithmetic, with no cross-lane shuffle. The pair processes 32 pixels in 42 instructions, including one shared index update and branch.

| Main loop at plain `-O3` | Pixels per trip | Instructions per trip | Arithmetic |
|---|---:|---:|---|
| [FTFTLC wide path](blend.asm#L6) | 32 | 42 | Two AVX-512BW vectors |
| [PR #19](blend.asm#L563) | 8 | 23 | AVX2 byte multiply-add, unsigned high multiply |
| [FTLC](blend.asm#L652) | 1 | 49 | Scalar integer multiplies |
| [Clang](blend.asm#L755) | 4 | 68 | SSE word multiply-add, 32-bit shifts and adds |
| [GCC](blend.asm#L864) | 1 | 46 | Scalar integer multiplies |

These static counts include the back edge and exclude setup and cleanup. The report measures the complete operation. Clang and GCC use their default x64 targets at `-O3`. FTFTLC and FTLC require AVX2 and BMI2. This host also supports the wider instructions selected by FTFTLC at runtime. The comparison includes that difference in instruction sets.

The vector path requires disjoint source and destination ranges, a safe index range and at least eight pixels. The wide path also requires the existing dot-product dispatch flag, including AVX-512F/BW/VL, VNNI and OS support for the full ZMM state. It runs only in functions where other operations cannot use the private registers. AVX2 handles remaining groups of eight or the entire vector portion if the flag is clear. Overlap and the last zero to seven pixels use the original scalar order.

## Key-value lookup

The first hit previously needed a separate 32-bit add for the biased subscript, an index increment, a comparison and a branch for every query. The [new pass](../../src/arch/x64/scaled_access.h) folds the bias and the position within each group into displacements. In the [worker](blend.asm#L50), the first query reads `0x2000(%rdi,%r10)` and the last reads `0x203c(%rdi,%r10)`. Stores use the same byte offset. One `addq $0x40`, comparison and branch advance the entire group of 16.

The pass first checks that the biased 32-bit subscript cannot wrap before the last query. A compact copy handles shorter inputs, possible wrap and remainders. Each query loads its key after the preceding output store. This matters when an output overwrites a future key or part of the table. The common first hit bypasses the empty-slot check. Collisions use two independently masked offsets from the same origin, with each read still guarded by the previous slot checks. Sparse masks retain serial updates.

The [Apple pass in 0.4.0](../apple_groups/README.md#key-value-lookup) grouped eight queries with four retries. Windows trials covered groups of 2, 4, 8 and 16 and different retry counts. Sixteen with two retries balanced standard and dense-table performance. This costs code space. The lookup function grew from 193 to 1,975 bytes including cleanup and collision branches. The full ten-task worker grew from 78,336 to 80,384 bytes. [Clang](blend.asm#L825) and [GCC](blend.asm#L912) each advance a single slot per collision.

## Validation

* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](https://github.com/mitgor/ftftlc/blob/e5eddba/study/rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. The Windows output matched the GCC `-O0` reference from the Mac, SHA-256 `7d15e4045af64fcb9ae0332675abbc4b5a882f2334ca45926c31e079a77d552a`.
* [Probe checks](check_probes.py) exercise [21,060 lookup cases](../apple_groups/check.c), inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
