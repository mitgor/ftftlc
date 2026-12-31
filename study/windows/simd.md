# Windows x64 in PR #8

This historical study covers the code in PR #8 and PR #9. See the [current Windows study](packed.md) for subsequent changes.

[All 15 workloads](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/results/summary.md) · [PR #7 versus this build](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/results/summary.md#windows-byte-loops-before-and-after) · [Matched AVX2 run](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/results/summary.md#windows-avx2-comparison) · [Disassembly](loops.asm)

The [Apple work](../apple_neon/README.md) suggested two ways to reduce repeated work on Windows. The compiler can reuse differences across two neighboring filters and precompute the bytes of a variable-length expansion. The signed dot product needed a different solution because AVX2 lacks the signed byte dot product used in the Apple loop.

All three passes run on compiler IR at `-O3`. They inspect operations, bounds and data dependencies. They have no dependency on a workload name, function name or input file. The study uses the unchanged [C](../../benchmarks/compute/kernels.c) and [C++](../../benchmarks/compute/kernels.cpp) workers. The [first x64 study](bytes.md) describes the previous code, including the NGINX hash and SAD reductions.

## What changed on the Ryzen 9 9950X3D

In the two-worker comparison with PR #7, Sobel used 16.0% less median process CPU time and Q8 used 9.6% less. The first NGINX measurements coincided with other CPU-intensive jobs. We kept both the original samples and a [repeat on the same executables](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/results/nginx-repeat.json). Escaping improved 44.1% in the busy run and 27.1% in the repeat. The latter had relative median absolute deviations below 0.6% for both compilers. Hashing changed by only 0.2% on repeat. Block SAD moved by 0.4%, within the spread of the samples.

The four-compiler tables use independent runs. Each worker warms up for three seconds of process CPU time and runs ten measured intervals of at least two CPU seconds each. Clock speeds, cache contention and thread placement can affect process CPU time even when time spent descheduled is excluded. No affinity setting was used for the published comparisons. The [CSV](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/results/native.csv) also gives elapsed time and scheduling share. Instruction estimates use separate instrumented runs.

## Sobel

In a 3 × 3 neighborhood, let `tl`, `tc`, `tr` be the top row, `ml` and `mr` the middle neighbors, and `bl`, `bc`, `br` the bottom row. Opposite coefficients in the two gradients allow four common differences.

```text
a = tr - bl      b = br - tl
c = mr - ml      d = bc - tc
dx = a + b + 2*c
dy = b - a + 2*d
```

The [shared matcher](https://github.com/mitgor/ftftlc/blob/2ca40f0/src/arch/differences.h) collects a coefficient pair for every load. It requires opposite pairs with power-of-two magnitudes or zeros. The absolute weights of each output sum to at most 128, keeping every intermediate within ±32,640 for unsigned bytes. ARM64 computes two groups of eight. Windows issues eight memory-source `vpmovzxbw` operations and four `vpsubw` operations for all 16 lanes.

The [first group](loops.asm#L49) contains 30 instructions including the four stores. The [interleaving code](https://github.com/mitgor/ftftlc/blob/2ca40f0/src/arch/byte_window.h) extracts the upper half before widening the low half. That frees the original register for reuse and removes two register copies per group. `vpunpcklwd` and `vpunpckhwd` operate independently in the two 128-bit halves. Store offsets of 64, 0, 96 and 32 bytes restore the order of the signed 32-bit pairs.

The pass handles short fixed windows of up to 64 positions. In this image, each row covers x = 1…62 with vector starts 1, 17, 33 and 47. The last group repeats two positions and reaches exactly the last valid neighbor. Checks cover the entire input neighborhood, output range and 32-bit cursor increment. Overlap takes the original path. This trades more static code for removal of the per-group loop and final scalar pixel.

## Q8

The [previous AVX2 loop](bytes.md#q8-dot-products) issued four 16-byte widening loads per 32-byte dot product. The [new loop](loops.asm#L1) uses two full-width loads. For any signed byte x, let u be its unsigned bit pattern. Then x equals `(u & 127) - (u & 128)`. The second operand y remains signed throughout.

```asm
vmovdqu     (%r9), %ymm3
vmovdqu     0x2000(%r9), %ymm4
vpand       %ymm3, %ymm0, %ymm5
vpmaddubsw  %ymm4, %ymm5, %ymm5
vpmaddwd    %ymm2, %ymm5, %ymm5
vpand       %ymm1, %ymm3, %ymm3
vpmaddubsw  %ymm4, %ymm3, %ymm3
vpmaddwd    %ymm2, %ymm3, %ymm3
vpsubd      %ymm3, %ymm5, %ymm5
```

The masks in YMM0 and YMM1 repeat 0x7f and 0x80. The largest unsigned input to either multiply is 128. Each adjacent pair lies in [−32,768, 32,512], so the saturating multiply-add is exact. Multiplication by halfword ones in YMM2 widens and sums the partial results **before** subtraction. A 16-bit subtraction would corrupt two products of −128 × −128, which add up to 32,768.

The [batch pass](https://github.com/mitgor/ftftlc/blob/2ca40f0/src/arch/x64/batch.h) reduces the first two blocks before computing the last two. The loop retains one store per four results. It executes 46 instructions per group versus 38 previously. Sixteen widening loads become eight full-width loads plus extra arithmetic. The timing shows why instruction count alone cannot predict throughput. These measurements do not identify a specific execution port or stall as the cause. The original loop handles tails and uncertain overlap.

## NGINX URI escaping

The [byte-table pass](https://github.com/mitgor/ftftlc/blob/2ca40f0/src/arch/byte_tables.h) recognizes a bitmap that selects a copied byte or a fixed prefix and two hexadecimal digits. It requires immutable lookup data and checks both arms and both induction variables. Each entry in a 1 KiB table contains the output in the low bytes and its length, 1 or 3, in the high byte.

Apple groups eight lookups and adds lengths in pairs. On Windows, [four lookups](loops.asm#L81) leave room for the cursor and addresses. Storing first lets the destructive shift reuse the packed word's register.

```asm
movl  %eax, (%r8,%rcx)
shrl  $0x18, %eax
addl  %eax, %ecx
```

Each four-byte store may cover up to three bytes of future output. Stores keep input order and at least three input bytes remain for the original scalar loop. They necessarily produce at least three more bytes, so all temporary bytes are overwritten within the exact output capacity. Inputs shorter than seven bytes, possible source and destination overlap, or possible 32-bit length overflow use the original loop.

## Verification

Run the [Windows reproduction steps](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/README.md#reproduce). The [checks](https://github.com/mitgor/ftftlc/blob/2ca40f0/study/windows/check_bytes.py) compare the complete output of five programs at `-O2`, `-O3` and `-Os` against Clang at `-O0`. These include [window aliases and boundaries](../apple_neon/windows.c), [other weights and block widths](byte_variants.c) and [all 65,536 signed byte pairs](signed_dot.c). A [guard-page test](escape_bounds.c) places the last input and last output bytes immediately before inaccessible pages for 774 lengths and patterns. The checks inspect the optimized assembly to catch tests that would otherwise exercise only a fallback.

Use the LLVM-MinGW objdump from the measurement toolchain with `-d --no-show-raw-insn` on each executable in `build/standard/{c,cpp}`. The [excerpts](loops.asm) use AT&T operand order. The C executable grew from 61,952 to 62,976 bytes and the C++ executable from 56,832 to 57,344 bytes. These are whole PE file sizes, including alignment, data and runtime code.
