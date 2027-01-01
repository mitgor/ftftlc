# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows x64 compiler](https://github.com/mitgor/ftftlc/commit/a05e7218117b58be3cd05163fa088a5be9247306) adapts the [Apple Silicon overlap and lookup checks](../apple_cursor/README.md) to AVX2, AVX-512BW and x64 scaled addressing. The [PR #23 merge](https://github.com/mitgor/ftftlc/commit/4fa42b2) provides the control. Its native worker reproduced the [previous Windows executable](results/arm-sync.json) byte for byte. All 15 workloads use unchanged sources at plain `-O3`.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.11253 | 5.65174 | 1.70077 | 5.22796 |
| Composite, instructions | 2,212 | 100,380 | 34,889 | 94,245 |
| Lookup, µs | 1.38948 | 2.61513 | 2.37916 | 2.55297 |
| Lookup, instructions | 45,574 | 81,978 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.52× for FTLC, 3.51× for Clang, 3.53× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) ran the same inputs on the current compiler and PR #23 concurrently. Compare builds within each experiment. Timing and instrumentation ran separately. The [instruction traces](results/trace.json) estimate the incremental count per call from three pairs of 32 and 288 repetitions.

* Standard lookup fell from 1.5280 to 1.3715 µs per call, **10.25% less CPU time** and **14.55% fewer estimated instructions**. At 87.5% occupancy it took 19.90% less CPU time. At 25% occupancy it took 1.12% less, close to the observed variation. Both extra tables use a 50% hit rate. The standard table is 75% full with 75% hits.
* Standard compositing retired an estimated 13.87% fewer instructions. Its CPU median rose from 0.09866 to 0.09876 µs, a 0.11% change within the measured variability. The standard input uses separate output.

The primary four-compiler timings include periods of high system load. Windows reported 100% total CPU utilisation during a spot check. Seven tasks exceeded the 5% relative median absolute deviation threshold for at least one compiler. The [repeat table](results/summary.md#windows-timing-variability) shows the first run and the repeats. The [third heapsort check](heapsort_check.py) measured 4.5938 µs for FTFTLC and 4.8275 µs for GCC, with relative median absolute deviations below 0.4% for all four compilers. The main charts retain the first run. In particular, heapsort’s first-run difference from GCC was smaller than its variation. The block SAD medians for FTLC and FTFTLC also differed by less than 1%.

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

The [emitter](../../src/arch/x64/codegen.cpp) broadcasts four arithmetic masks and two shuffle masks from one 64-byte table. In each 128-bit lane, the wide shuffles select bytes 3 and 7 or 11 and 15 directly from the centered foreground. They can issue independently of the background load and byte interleave. AVX2 retains a single shuffle of the interleaved pairs. This is the first half of a wide vector in the [timed executable](blend.asm#L7).

```asm
vpxord      (%rdi,%r11), %zmm18, %zmm22
vpxord      (%r10,%r11), %zmm18, %zmm23
vpshufb     %zmm16, %zmm22, %zmm26
vpunpcklbw  %zmm23, %zmm22, %zmm24
vpxord      %zmm17, %zmm26, %zmm26
vpmaddubsw  %zmm24, %zmm26, %zmm24
vpxord      %zmm19, %zmm24, %zmm24
vpmulhuw    %zmm20, %zmm24, %zmm24
```

Four vectors share one byte offset and back edge. A 64-pixel trip now takes 67 instructions compared with 78 for two trips of the [previous loop](blend.asm#L2446). That saves 352 loop instructions per standard call before setup and cleanup. An instruction with a memory operand still performs both the load and arithmetic. The reduction in retired instructions need not translate proportionally into time saved.

| Main loop at plain `-O3` | Pixels per trip | Instructions per trip | Arithmetic |
|---|---:|---:|---|
| [FTFTLC wide path](blend.asm#L6) | 64 | 67 | AVX-512BW, memory-source XOR |
| [PR #23](blend.asm#L2446) | 32 | 39 | AVX-512BW, register XOR |
| [FTLC](blend.asm#L2971) | 1 | 49 | Scalar integer multiplies |
| [Clang](blend.asm#L3074) | 4 | 68 | SSE word multiply-add, shifts and adds |
| [GCC](blend.asm#L3183) | 1 | 46 | Scalar integer multiplies |

These static counts include the back edge and exclude setup and cleanup. The report measures the complete operation. Clang and GCC use their default x64 targets at `-O3`. FTFTLC and FTLC require AVX2 and BMI2. This host also supports the wider instructions selected by FTFTLC at runtime. The comparison includes that difference in instruction sets.

The vector path requires a safe index range and at least eight pixels. For a plane of `n` bytes and unsigned byte displacement `d = output - foreground`, the overlap check accepts `d - 1 >= 2*n - 1` or `d == n`. The first test admits earlier addresses, the exact foreground and disjoint higher addresses. The second admits the exact background. These stores only replace pixels already read. The scalar path preserves the original loop order for other overlaps and the last zero to seven pixels. The wide path still requires AVX-512F/BW/VL, VNNI, full OS ZMM state and a private register bank.

The [separate in-place check](results/summary.md#foreground-as-output) runs the same [driver as Apple Silicon](../apple_cursor/inplace.c) with the foreground as output. It includes one restore per batch. Successive calls use the opaque result left by the first call. The old scalar overlap path took 3.97604 µs per call versus 0.09748 µs with vectorization, a **40.79× speedup**. This extra experiment is excluded from all 15-workload aggregates.

## Key-value lookup

The [x64 record pass](../../src/arch/x64/scaled_access.h) groups 32 queries and shares one range check across up to ten retries per collision. Short trials varied group size, retry length and table occupancy. Ten retries performed well on both standard and dense inputs on this Ryzen. Apple Silicon uses six. The [earlier x64 pass](https://github.com/mitgor/ftftlc/blob/4fa42b2/study/windows/blend.md#key-value-lookup) grouped 16 queries and masked each retry individually.

On the [first collision](blend.asm#L459), an unsigned comparison checks whether the current index is at most 1,013 in a 1,024-slot table. If so, ten more records fit. A single memory operand uses the table base, the index scaled by eight and a fixed byte displacement.

```asm
cmpl  $0x3f5, %eax
ja    masked_step
movq  0x8(%rdi,%rax,8), %r11
testl %r11d, %r11d
je    selected
cmpl  %ecx, %r11d
je    selected
movq  0x10(%rdi,%rax,8), %r11
```

Every subsequent load remains guarded by both the sentinel and query-key tests. Ten mismatches advance the index by ten and repeat the check. Near the end of the table, one masked step handles wraparound. The low word holds the key and the high word holds the payload. On a hit or empty slot, a shift extracts the payload. Output stores still precede later query loads. Only aligned tables below the queries with matching hash and wrap widths qualify. Short spans, insufficient alignment, possible unsigned index overflow and leftover queries use the compact loop.

The code size tradeoff is substantial. Including cold branches and cleanup, the [new lookup](blend.asm#L75) occupies 10,673 bytes versus [1,920 bytes before](blend.asm#L2487). The native executable grew from 80,384 to 89,600 bytes. Larger instruction footprints can matter in applications with other hot code.

## Validation

A [clean build](results/rebuild.json) reproduced the measured driver and all three Windows workers byte for byte. Its smoke times are excluded from the tables.

* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](https://github.com/mitgor/ftftlc/blob/a05e721/study/rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. Both the default and forced AVX2 outputs matched the GCC `-O0` reference from the Mac, SHA-256 `0ea5d59d2b4da9d89682d7edbd6de9850aff6b8309673846c20fe0d97dead2bf`.
* [Probe checks](check_probes.py) exercise [42,120 lookup cases](../apple_groups/check.c), inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths. They also compare both blend paths with a fresh Clang `-O0` reference built from the same test source.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
