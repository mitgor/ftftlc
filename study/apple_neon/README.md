# Apple Silicon byte loops on M4 Max in PR #7

[Current Apple study](../apple_packed/README.md) · [Paired compiler results](../windows/results/summary.md#earlier-apple-comparison-with-pr-6) · [Raw ten](ten.json) · [Raw five](five.json) · [Assembly](loops.asm) · [Scheduling and variability CSV](https://github.com/mitgor/ftftlc/blob/bd2e748/study/windows/results/native.csv)

The [Windows x64 study](../windows/bytes.md) suggested two ways to reduce dependencies on ARM64. Combine independent weighted byte lookups, and calculate more adjacent image outputs from each load. On the M4 Max, the biggest gains came from changing the arithmetic inside those loops. Changing the store schedule in the already vectorized Q8 loop had a smaller effect.

| Work per call | FTFTLC µs | FTLC µs | Apple Clang µs | GCC µs | Time saved vs faster of Clang and GCC |
|---|---:|---:|---:|---:|---:|
| Q8, 256 signed 32-byte dot products | 0.1196 | 0.5404 | 0.1222 | 0.1222 | 2.1% |
| Sobel, both gradients on 62 × 62 pixels | 0.6867 | 3.8792 | 3.6827 | 3.6053 | 81.0% |
| SAD, 32 blocks of 16 × 16 bytes | 0.1244 | 0.1886 | 0.2813 | 0.1422 | 12.5% |
| NGINX hash, 512 HTTP field names | 1.9079 | 4.0958 | 3.5455 | 3.8293 | 46.2% |
| NGINX escape, 8 KiB | 2.3009 | 4.5469 | 4.8801 | 5.2431 | 52.9% |

These medians include every interval. The [earlier escape study](../../benchmarks/apple/README.md) selected intervals by P-core residency. Compare compilers within a row of the same experiment. Differences in background load, core placement and clock frequency affect absolute times.

## Sobel

The [old loop](loops.asm#L615) computed eight horizontal and vertical derivatives per iteration. It widened four corner loads independently, performed separate combinations for each derivative and finished six pixels per row in scalar code. The new [ARM64 pass](../../src/arch/differences.h) collects the coefficients of each byte in the two linear expressions. Opposite coefficient pairs share a widening subtraction.

For example, the top-right and bottom-left samples have coefficients (+1, −1) and (−1, +1) respectively. The compiler can use the same difference with opposite signs in the two outputs. For the [unchanged source](../../benchmarks/compute/kernels.cpp), the resulting arithmetic is

```text
a = top_right    − bottom_left
b = bottom_right − top_left
c = middle_right − middle_left
d = bottom       − top
dx = a + b + 2c
dy = b − a + 2d
```

The [new code](loops.asm#L209) uses each 16-byte input twice. `USUBL` widens and subtracts the low eight bytes and `USUBL2` uses the high eight. `ZIP1` and `ZIP2` interleave the signed results, then `SSHLL` and `SSHLL2` sign-extend them to the original 32-bit outputs. Pairs of Q registers go straight to memory with `STP`.

The fast path accepts 16–64 iterations, power-of-two coefficient magnitudes and a bounded sum of absolute weights. The bound of 128 limits the intermediate magnitude to 32,640. The compiler checks that the output cursor can advance without an invalid subscript and that the destination does not overlap any input row, including its halo. For 62 interior pixels, the four vector groups start at columns 1, 17, 33 and 47. The last group repeats two identical outputs and ends at column 62. The overlapping-input path preserves scalar order. Only the cursor may be live at loop exit.

The median fell from 30,905 to 13,171 instructions and from 3,183 to 2,022 cycles. The complete C++ worker stayed at 67,440 bytes on disk, even though the unrolled function takes more space in its text section.

## NGINX hashing

[Apple Clang](loops.asm#L1028) and [GCC](loops.asm#L1154) use a conditional select for ASCII case conversion, then a shift and subtraction for each multiply by 31. The [prior FTFTLC loop](loops.asm#L747) used one lookup and a dependent multiply-add per byte. The new [shared table pass](../../src/arch/byte_tables.h) groups four updates of the form `h = h * B + T[byte]` into one, modulo 2⁶⁴.

```text
h' = h × B⁴ + T[a] × B³ + T[b] × B² + T[c] × B + T[d]
```

The compiler checks all 256 translations and requires a read-only unit-stride loop with a base from 2 through 255. Each weighted entry fits in 32 bits because 255⁴ is below 2³². Four independent word loads feed a tree of 64-bit adds. For this loop the [ARM64 multiply-add](loops.asm#L449) uses 923,521 (31⁴) and runs once per group. The original loop finishes one to four bytes of each nonempty input and preserves all exit values. This also handles short fields without a speculative four-byte read.

The median fell from 47,599 to 39,690 instructions and from 9,395 to 5,923 cycles. These gains trade space for speed. Four 1 KiB tables contributed to growth from 67,440 to 83,952 bytes for the complete C executable, including Mach-O layout and signing overhead. The benchmark repeatedly uses resident inputs and tables.

## Q8 scheduling

[Apple Clang](loops.asm#L792) and [GCC](loops.asm#L1080) use two `SDOT` instructions, a horizontal `ADDV` and one word store per output. FTFTLC already used paired loads and four independent dot products. The [old schedule](loops.asm#L482) retained four result vectors for two paired stores at the end of each 16-block group.

The [parallel Q8 study](../../benchmarks/apple/q8/README.md) landed this same scheduling change on main while this comparison was underway. Our control is the PR #6 build, before either change. Rebuilding after integrating main reproduced the compiler and all three timed FTFTLC workers byte for byte.

The [new schedule](../../src/arch/a64/byte_windows.h) releases each four-result vector immediately. At [the first store](loops.asm#L36), the same SIMD registers become available for the next group.

```asm
addp.4s v16, v16, v17
addp.4s v17, v18, v19
addp.4s v16, v16, v17
str     q16, [x13]
movi.2d v16, #0
```

Replacing two paired stores with four individual stores over 16 groups adds 32 instructions per batch. The median rose from 1,606 to 1,638 instructions while cycles decreased from 355 to 353. The 0.49% CPU-time change is smaller than the new median absolute deviation of 0.86%. The counters cannot isolate register pressure or the cost of individual loads.

The [alternating test](pairs.py) ran the same two Q8 binaries one at a time with the order reversed after each pair. Each worker warmed up for three CPU seconds, then received ten intervals of at least two CPU seconds each. It used the same reference bytes and macOS counters. The new schedule used fewer cycles in 10 of 10 pairs and less CPU time in 8 of 10. Median paired savings were 0.89% in cycles and 1.58% in CPU time. The [raw pairs](pairs.json) show greater variation in nanoseconds than in cycles. This separate test checks the schedule change and is excluded from the four-compiler tables.

## Measurement and reproduction

An Apple M4 Max ran upstream FTLC 0.5.9, FTFTLC, Apple Clang 21.0.0 and GNU GCC 16.2.0 at plain `-O3`. Each executable ran on one thread. Compilers ran concurrently with rotating launch order, three process CPU seconds of warmup and ten intervals of at least two CPU seconds. The five additional workloads also ran the [PR #6 build](https://github.com/mitgor/ftftlc/commit/d458095c2cb5205d88048b3371deedc12ecc40ea) as a control. All inputs, sources and timing code stayed unchanged. The worker checked output before and after timing and the harness checked the result count of every batch.

The [macOS counters](../../benchmarks/suite/counters.c) measure process user plus kernel CPU time, cycles, retired instructions and the subset retired on performance cores. In the 60 four-compiler rows the P-core share ranged from 96.45% to 99.65%. Scheduled time ranged from 66.72% to 99.46% of wall time. These measurements include concurrent load and use no core filter.

The ten-task run started with the PR #6 compiler while the byte passes were being developed. The [final rebuild](rebuild.json) verified that the new compiler emitted the exact executable used for those ten timings, as well as both timed compute executables. The report checks all three SHA-256 digests. The five-task control used the earlier driver. The two compiler builds share a version string, so use their hashes to distinguish them.

Follow the [native prerequisites](../../benchmarks/README.md#standard-native-suite). Run from the repository root with a clean build directory.

```sh
mkdir -p build
git worktree add --detach build/after6 d458095
sh build/after6/build-macos.sh
sh build-macos.sh
python3 study/prepare.py
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
python3 benchmarks/standard.py --names decimal histogram fir heapsort gzip composite structural varints lookup fluid
cp build/standard/run.json build/ten.json
python3 benchmarks/standard.py --names q8 sobel sad nginx_hash nginx_escape --previous build/after6/build/ftftlc
cp build/standard/run.json build/five.json
python3 study/apple_neon/pairs.py
python3 benchmarks/standard.py --smoke --labels ftftlc
```

The [regression script](check.sh) compares all output bytes, including canaries, with scalar Clang at three optimization levels. The [extra filters](windows.c) vary lengths, alignment, coefficients and aliasing. The [polynomial cases](../windows/byte_variants.c) exercise high seeds, arithmetic wraparound, factor limits and tails. Run `python3 study/windows/publish.py` to validate the committed results offline. Use `--write` to regenerate the charts, CSV and root tables from the archived samples.
