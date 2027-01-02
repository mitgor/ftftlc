# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows x64 compiler](https://github.com/mitgor/ftftlc/commit/5d6175a1bd8b169c248541b1e9dfe1da17ac9fc5) adapts the [Apple Silicon approach](../apple_spans/README.md) to AVX-512BW and x64 scaled addressing. The [PR #27 merge](https://github.com/mitgor/ftftlc/commit/23298a1add3f2c9af11e15d4e76e1e68ab3b2d04) provides the control. Its [native worker](results/arm-sync.json) matched the one from the [previous Windows study](https://github.com/mitgor/ftftlc/blob/23298a1/study/windows/blend.md) byte for byte. All 15 workloads use unchanged sources at plain `-O3`. The [NGINX server comparison](nginx/README.md) is a separate experiment.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.09820 | 3.97822 | 1.51322 | 3.80261 |
| Composite, instructions | 2,172 | 100,376 | 34,889 | 94,245 |
| Lookup, µs | 1.39807 | 2.60352 | 2.37787 | 2.54521 |
| Lookup, instructions | 45,276 | 81,982 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.53× for FTLC, 3.58× for Clang, 3.44× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) paired the current build with PR #27 on identical inputs. The primary tables use four concurrent workers. Compare the builds within each experiment. Timing and instrumentation ran separately. The [instruction traces](results/trace.json) estimate the incremental count per call from three pairs of 32 and 288 repetitions.

* [Eight-pixel overlap](results/summary.md#eight-pixel-forward-overlap) showed the largest gain. CPU time fell from 3.83460 to 1.25746 µs (−67.21%). Estimated instructions fell from 100,394 to 5,196 (−94.82%). The dependence on the previous vector still limits throughput.
* Standard compositing changed by −0.02% in CPU time and −0.20% in estimated instructions. Writing over the foreground changed CPU time by −0.03%. Both time differences are smaller than each build's median absolute deviation.
* [Short spans](results/summary.md#short-spans) use prefixes of both standard input planes. The median fell 0.71% at 48 pixels, 5.67% at 64 pixels and 2.60% at 112 pixels. These inputs and the two overlap tests are excluded from the standard charts.
* Lookup used 2.26% less CPU time at 25% occupancy. The standard 75% table took 1.11% longer and the 87.5% table took 0.58% longer. The standard slowdown exceeds the relative median absolute deviations of 0.42% and 0.25%. Estimated instructions increased by 0.07–0.34% across the three inputs. The smaller code footprint comes with a real tradeoff in this run.

## Alpha compositing

For foreground channel `x`, background channel `y` and foreground alpha `a`, the source computes

```text
s = x*a + y*(255-a)
u = s + 128
channel = (u + (u >> 8)) >> 8
```

The [AVX2 and AVX-512BW paths](../../src/arch/rgba.h) center both input vectors with memory-source XOR instructions. This combines each load with its subtraction of 128 in signed byte representation. The shuffled foreground alpha is now `a ^ 128`. XOR with alternating bytes 0x80 and 0x7f supplies unsigned weights `a` and `255-a` for the interleaved colors.

`vpmaddubsw` sums each pair of products into a signed word. The weights sum to 255, so even the extremes of the centered sum are **−32,640 and 32,385**. Saturation is impossible. Flipping bit 15 adds 32,768 modulo 65,536. That cancels the centering offset of 32,640 and adds the rounding bias of 128.

For this unsigned word, `vpmulhuw` by 257 computes `floor(257*u / 65536)`. This equals the source expression because `floor((u + floor(u/256))/256)` is unchanged if the inner fractional part is retained. The RGB results fit in one byte.

The fourth component uses the same operations with different constants. Two shuffle indices with the high bit set zero its weights. The corresponding bytes in the XOR mask are also zero. This makes the multiply-add produce zero irrespective of either input alpha. Flipping bit 15 gives 32,768. Its unsigned high product with 512 is exactly 256, which `vpackuswb` saturates to **255**. That removes the final OR from every 16-pixel AVX-512BW blend and every eight-pixel AVX2 blend.

The [emitter](../../src/arch/x64/codegen.cpp) broadcasts four arithmetic masks and two shuffle masks from one 64-byte table. In each 128-bit lane, the wide shuffles select bytes 3 and 7 or 11 and 15 directly from the centered foreground. They can issue independently of the background load and byte interleave. AVX2 retains a single shuffle of the interleaved pairs. This is the first half of a wide vector in the [timed executable](blend.asm#L61).

```asm
vpxord      (%rdi,%rax), %zmm18, %zmm22
vpxord      (%r10,%rax), %zmm18, %zmm23
vpshufb     %zmm16, %zmm22, %zmm26
vpunpcklbw  %zmm23, %zmm22, %zmm24
vpxord      %zmm17, %zmm26, %zmm26
vpmaddubsw  %zmm24, %zmm26, %zmm24
vpxord      %zmm19, %zmm24, %zmm24
vpmulhuw    %zmm20, %zmm24, %zmm24
```

Eight 16-pixel vectors share one byte offset and back edge. A 128-pixel trip takes 131 instructions. The second loop keeps full vectors on AVX-512BW down to 16 pixels. AVX2 handles a remaining group of eight and scalar code handles the last zero to seven pixels.

The change is in [width selection](blend.asm#L7). PR #27 treated an unsafe 16-pixel operation as grounds to run the entire long span in scalar order. Instead the compiler computes `dst - plane - 1` for each input plane using unsigned byte addresses. A `cmovbq` selects the smaller result. Subtracting one puts a zero gap at the top of the unsigned range, alongside backward distances. Both are safe.

| Closest positive forward gap | Largest safe group |
|---|---|
| 1–31 bytes | Scalar |
| 32–63 bytes | Eight pixels, AVX2 |
| At least 64 bytes or no forward gap | 16 pixels, AVX-512BW when available |

The [AVX2 loop](blend.asm#L3221) uses two memory-source XORs and one store per eight pixels. Each vector loads both planes before storing. The next vector then reads any new values. The [feedback driver](forward.c) places output exactly 32 bytes into the background. Every pixel after the first eight depends on an earlier result, so a 64-byte load would read stale data. The [scalar reference](inplace.py) follows this recurrence in order.

The wide path still requires AVX-512F/BW/VL, VNNI, full OS ZMM state and a private register bank. The [separate in-place check](results/summary.md#foreground-as-output) runs the [same driver as Apple Silicon](../apple_cursor/inplace.c) with the foreground as output. It includes one restore per batch. Successive calls use the opaque result left by the first call.

## Key-value lookup

The [x64 record pass](../../src/arch/x64/scaled_access.h) retains 32 queries per loop branch. In exploratory short runs on this Ryzen, copying Apple's 128-query group with 16 retries was slower than the previous Windows loop. Instead, the compiler exposes four independent query loads at a time. The [first group](blend.asm#L243) starts with

```asm
movl  (%r9,%r10), %eax
imull $0x9e3779b1, %eax, %r11d
shrl  $0x16, %r11d
movq  (%rdi,%r11,8), %rbx
movl  0x4(%r9,%r10), %r12d
movl  0x8(%r9,%r10), %r13d
movl  0xc(%r9,%r10), %r14d
cmpl  %eax, %ebx
```

The first table load starts before the next three keys are read. Those keys stay in registers across the first query's collision checks. This costs four register saves and restores per grouped call and an alias check. An output that leads the query array by 1–15 bytes can change a later key in this group. That case stays on the original loop. In-place and backward stores cannot reach the next key. A gap of at least 16 bytes can affect the next group, whose loads still follow all four stores. The compiler never moves record loads across stores, since output can also alias the table.

On the [first collision](blend.asm#L596), an unsigned comparison checks whether the index is at most 1,009 in a 1,024-slot table. In that case 14 more records fit, addressed with a scaled index and fixed displacements of 8 through 112 bytes. Each load remains behind the previous sentinel and key tests. Fourteen mismatches advance the index by 14 and repeat the check. Near the end of the table, one masked step handles wraparound. Tables with 32 slots retain ten retries.

The low word holds the key and the high word holds the payload. On a hit or empty slot, a shift extracts the payload. Only aligned tables below the queries with matching hash and wrap widths qualify for the paired load. Short spans, insufficient alignment, possible unsigned index overflow and leftover queries use the compact loop.

Reducing the replicated retry sequence from 16 to 14 shrinks the [lookup function](blend.asm#L216) from [15,185 bytes](blend.asm#L3401) to 13,370 bytes including cold branches and cleanup. The native executable shrank from 94,208 to 92,672 bytes. A shorter sequence can add range checks on long collision chains.

## Validation

A [clean build](results/rebuild.json) reproduced the measured driver and all three Windows workers byte for byte. The [PR #27 control](results/arm-sync.json) reproduced all three [PR #26 workers](results/integrated.json). Smoke timings are excluded.

* [Forward overlaps](blend_edges.c) cover 31,570 whole-buffer comparisons per mode with `-O2`, `-O3`, `-Os`, `-mno-avx512f` and `-mno-avxvnni` builds. The checks vary the distance from both input planes across the vector width.
* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](../rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. Both the default and forced AVX2 outputs matched a Clang `-O0 -ffp-contract=off` reference after accounting for the Windows CRT expanding LF to CRLF on standard output. The FTFTLC output SHA-256 was `6cc46987de6ff5ec9fc43a79045d78af8e08aff238cad05980e12b5e56c891e4`.
* [Probe checks](check_probes.py) exercise [42,120 grouped lookup cases](../apple_groups/check.c) and [11,124 query overlap cases](query_edges.c) per optimization level, inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths. They also compare both blend paths with a fresh Clang `-O0` reference built from the same test source.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
