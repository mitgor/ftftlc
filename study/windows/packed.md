# Windows x64 after PR #9

[15-workload results](results/summary.md) · [Disassembly](packed.asm) · [Previous Windows loops](simd.md) · [Apple Silicon study](../apple_packed/README.md) · [Reproduction steps](README.md#reproduce)

We tested the same inputs and source files on a Ryzen 9 9950X3D. The compiler recognizes operations, data dependencies, ranges and loop bounds. All three changes apply to optimized Windows x64 code. The comparison uses the [merge of PR #9](https://github.com/mitgor/ftftlc/commit/2ca40f0ffba2489692b4fc759d6b7ee9daa428d2).

## Measured changes

In the paired comparison, each time covers one complete task. Negative changes indicate a reduction. [All 15 results](results/summary.md) include a separate four-compiler run, traces and a second NGINX comparison.

| Workload | PR #9 µs | FTFTLC µs | CPU time change | Instruction change |
|---|---:|---:|---:|---:|
| Q8 dot | 0.1323 | 0.1000 | -24.39% | -34.14% |
| Sobel | 0.3480 | 0.2905 | -16.53% | -20.75% |
| Block SAD | 0.0465 | 0.0465 | -0.05% | +1.67% |
| NGINX hash | 1.0823 | 1.0828 | +0.05% | -0.02% |
| NGINX escape | 1.5883 | 1.5111 | -4.86% | -5.00% |

The SAD estimates in the two-worker run rose from 829 to 843 instructions. Individual estimates for PR #9 ranged from 824 to 848. The current range was 841 to 845. The CPU times differed by 0.02 ns per call. This run cannot establish a meaningful change in SAD throughput. NGINX hashing also stayed within 0.1% of PR #9.

In the separate [Q8 run](results/summary.md#windows-q8-instruction-sets) FTFTLC took 101.97 ns with dispatch and 134.91 ns using only AVX2. Clang took 195.49 ns and GCC took 244.97 ns with AVX-VNNI enabled.

## Q8 signed dot products

The Apple code can directly multiply signed bytes with `SDOT`. The VEX form of x86 `VPDPBUSD` multiplies **unsigned** bytes by **signed** bytes and accumulates groups of four into 32-bit lanes. Flipping the sign bit of x gives an unsigned value x + 128. For each group the [batch pass](../../src/arch/x64/batch.h) computes

```text
correction = -128 × sum(y)
result     = correction + dot(x + 128, y)
```

The [measured loop](packed.asm#L73) uses the following five instructions per block before the horizontal reduction. YMM1 contains byte copies of 128 and YMM3 contains halfword copies of −1.

```asm
vmovdqu     0x2000(%r9), %ymm0
vpxor       (%r9), %ymm1, %ymm2
vpmaddubsw  %ymm0, %ymm1, %ymm4
vpmaddwd    %ymm3, %ymm4, %ymm4
vpdpbusd    %ymm0, %ymm2, %ymm4
```

Two adjacent products of 128 with signed bytes sum to a value in [−32,768, 32,512]. The saturating instruction is exact over that range. The next multiply-add widens before summing and negating. The [allocator](../../src/arch/x64/codegen.cpp) gives the correction and result the same register. This removes two register moves per block. The loop produces four results in 30 instructions including the store and back edge, down from 46.

At plain `-O3`, [FTLC](packed.asm#L104) uses byte comparisons and unpacks to sign-extend both operands, then `VPMADDWD` and a horizontal reduction per block. [Clang](packed.asm#L141) and [GCC](packed.asm#L194) use 128-bit registers for these products. FTFTLC reduces four independent blocks in one tree of three `VPHADDD` instructions before combining the 128-bit halves. That is why the report includes a separate comparison with more CPU features enabled.

When permitted to use AVX-VNNI, [Clang](packed.asm#L552) widened bytes before `VPMADDWD` and [GCC](packed.asm#L584) used `VPDPWSSD` on widened words. Both reduced one block per iteration. [FTFTLC with AVX-VNNI disabled](packed.asm#L503) retained the four-block reduction. We tested the fallback on the same Ryzen processor. We did not measure a second CPU lacking the extension.

The [generated Windows executable](packed.asm#L1) checks CPUID leaf 7 for subleaf 1 and then tests EAX bit 4 once at startup. The AVX2 baseline already needs OS support for YMM state. Only executables referencing this flag receive the check. The loop tests the cached result outside the repeated group. The [previous split-byte algorithm](simd.md#q8) remains available on AVX2 processors without AVX-VNNI. Compile with `-mno-avxvnni` to omit the optional path.

## Sobel gradients

The [filter pass](../../src/arch/differences.h) pairs input bytes with opposite coefficients across both outputs. A [32-pixel group](packed.asm#L291) loads the eight input vectors once. `VPUNPCKLBW` and `VPUNPCKHBW` interleave opposite neighbors, then `VPMADDUBSW` computes their differences. If both coefficients are even, alternating +2 and −2 folds doubling into the multiply-add. The maximum absolute difference after doubling is 510. The existing bound on the sum of absolute weights keeps each complete halfword result within ±32,640.

In each 128-bit half, the low unpack selects eight pixels and the high unpack selects the other eight. The [interleaved stores](../../src/arch/byte_window.h) put the second half 128 bytes beyond the first. Each 62-pixel row uses two groups starting at columns 1 and 31. The overlapping two pixels are computed twice. This keeps all loads within the input neighborhood. The narrower path handles 16–31 and 33–48 positions.

A single disjointness test covers three rows with symmetric offsets and identical horizontal bounds. For source length n and destination length m, overlap means the distance from the input start to the output start lies between −(m−1) and n−1. Adding m−1 maps this to one unsigned comparison with n+m−1. The original loop handles possible aliases including an output in a gap between rows.

## NGINX URI escaping

The [byte-table pass](../../src/arch/byte_tables.h) uses the Apple technique of adding two lengths together. It keeps four table entries live at a time and processes four groups per trip. Individual byte loads were faster here in short trials than extracting four indices from an input word. A moving source pointer frees the old index register.

The top byte of each word holds the length. With a seven-bit alphabet, the low three bytes are less than 2²³. Two payloads therefore add without a carry into the length. The sum gives the next pair's offset after a right shift. The loop stores the first word before shifting it to calculate the second store address, so the shift can reuse that register. Other alphabets use separate shifts. The [hot loop](packed.asm#L409) takes 91 instructions per 16 bytes, down from four trips of 24. The 1 KiB table is unchanged.

At least three input bytes remain for the scalar finish to overwrite temporary bytes inside the exact output capacity. The original loop also handles short inputs, possible overlap and possible cursor overflow. The whole C executable grew from 62,976 to 63,488 bytes. The C++ worker stayed at 57,344 bytes.

## Timing and checks

Each worker warms up for three seconds of process CPU time and measures ten intervals of at least two CPU seconds each. Workers run concurrently without processor affinity. Scheduling, clock speed and cache contention can change small differences. The main four-way run uses plain `-O3` for all compilers. A separate [two-worker comparison](results/summary.md#windows-byte-loops-before-and-after) isolates the change since PR #9. The original ten workloads were timed while compiler experiments were in progress. Their final FTFTLC executable matched the one timed byte for byte. All five workloads in the changed executables were run after the final register allocation change.

Instruction counts are DynamoRIO estimates on the timed files. Three pairs of 32 and 288 calls remove fixed startup costs. The Windows cycle units in the [CSV](results/native.csv) can track a fixed-rate clock. We use process CPU time to compare speed. The [additional Q8 measurements](results/summary.md#windows-q8-instruction-sets) separate compiler defaults from AVX-VNNI availability.

The [tests](check_bytes.py) compare complete output streams with Clang at `-O0`, check all 65,536 signed byte pairs and repeat them with optional dispatch disabled. [Boundary cases](packed_edges.c) cover a full-byte alphabet, a 49-position gradient, variable strides, misalignment and in-place writes. The [guard-page test](escape_bounds.c) exercises exact input and output bounds.
