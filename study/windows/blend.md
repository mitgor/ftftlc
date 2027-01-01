# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows x64 compiler](https://github.com/mitgor/ftftlc/commit/7466b5d67e71593216b0e000468ec79d0c644744) adapts the [Apple Silicon approach](../apple_runs/README.md) to AVX-512BW and x64 scaled addressing. The [PR #25 merge](https://github.com/mitgor/ftftlc/commit/09959d1c01313b6cb28330e2667e17ecf8d62b2a) provides the control. Its [native worker](results/arm-sync.json) matched the one from the [previous Windows study](https://github.com/mitgor/ftftlc/blob/09959d1/study/windows/blend.md) byte for byte. All 15 workloads use unchanged sources at plain `-O3`. The [NGINX server comparison](nginx/README.md) is a separate experiment.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.09820 | 3.98554 | 1.51290 | 3.81413 |
| Composite, instructions | 2,176 | 100,374 | 34,889 | 94,245 |
| Lookup, µs | 1.38433 | 2.60131 | 2.36164 | 2.53373 |
| Lookup, instructions | 45,201 | 81,984 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.53× for FTLC, 3.58× for Clang, 3.45× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) paired the current build with PR #25 on identical inputs. The primary tables use four concurrent workers. Compare the builds within each experiment. Timing and instrumentation ran separately. The [instruction traces](results/trace.json) estimate the incremental count per call from three pairs of 32 and 288 repetitions.

* Standard lookup used 0.47% less CPU time and 0.82% fewer estimated instructions. The CPU reduction was 0.26% at 25% table occupancy and 0.84% at 87.5%. On the standard input the control’s relative median absolute deviation was 0.71%. These small timing differences give limited evidence of a speedup.
* Standard compositing used 1.77% fewer estimated instructions and essentially unchanged CPU time (+0.02%). Writing over the foreground also gave similar times (98.39 ns before and 98.70 ns after).
* The [short-span test](results/summary.md#short-spans) uses the same worker binaries and [prefixes of both standard input planes](spans.py). At 48 pixels the CPU median fell from 6.441 to 4.481 ns. At 112 it fell from 9.730 to 6.887 ns. At 64 pixels the old loop completed the entire span in one trip, while the new cleanup loop takes four. The median rose from 4.601 to 4.730 ns. These three inputs are excluded from the 15-workload aggregates.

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
vpxord      (%rdi,%rax), %zmm18, %zmm22
vpxord      (%rcx,%rax), %zmm18, %zmm23
vpshufb     %zmm16, %zmm22, %zmm26
vpunpcklbw  %zmm23, %zmm22, %zmm24
vpxord      %zmm17, %zmm26, %zmm26
vpmaddubsw  %zmm24, %zmm26, %zmm24
vpxord      %zmm19, %zmm24, %zmm24
vpmulhuw    %zmm20, %zmm24, %zmm24
```

Eight 16-pixel vectors share one byte offset and back edge. A 128-pixel trip takes 131 instructions compared with 134 for two trips of the [previous loop](blend.asm#L3493). That saves 48 loop instructions per standard call before dispatch and cleanup. The main advantage of the second loop is that full vectors use AVX-512BW down to 16 pixels, including short spans. AVX2 handles a remaining group of eight and the vector part on CPUs without the guarded wide path. Scalar code handles the last zero to seven pixels.

The old overlap check rejected any output starting strictly inside a plane. The new check compares the unsigned byte distance from **each** plane with the vector width. A forward gap from 1 through 63 bytes can overwrite a later input of the same 16-pixel operation and keeps the scalar loop. For spans of eight through 15 pixels the corresponding range is 1 through 31 bytes. Zero and backward distances are safe. Longer forward distances are also safe because each operation reads both input vectors and stores its result before the next operation loads its inputs. This order matters when an earlier output becomes a later input.

The wide path still requires AVX-512F/BW/VL, VNNI, full OS ZMM state and a private register bank. The [separate in-place check](results/summary.md#foreground-as-output) runs the [same driver as Apple Silicon](../apple_cursor/inplace.c) with the foreground as output. It includes one restore per batch. Successive calls use the opaque result left by the first call.

## Key-value lookup

The [x64 record pass](../../src/arch/x64/scaled_access.h) retains 32 queries per loop branch. In short trials the 64-query Apple group gave inconsistent results on the Ryzen, especially on dense inputs. The x64 first probe already keeps the payload in the same register as the retries. The longer retry range reduces the number of bounds checks on long collision chains. Tables with fewer than 64 slots retain the earlier thresholds.

On the [first collision](blend.asm#L546), an unsigned comparison checks whether the current index is at most 1,007 in a 1,024-slot table. If so, 16 more records fit. A single memory operand uses the table base, the index scaled by eight and a fixed byte displacement.

```asm
cmpl  $0x3ef, %eax
ja    masked_step
movq  0x8(%rdi,%rax,8), %r11
testl %r11d, %r11d
je    selected
cmpl  %ecx, %r11d
je    selected
movq  0x10(%rdi,%rax,8), %r11
```

Every subsequent load remains guarded by both the sentinel and query-key tests. Sixteen mismatches advance the index by 16 and repeat the check. Near the end of the table, one masked step handles wraparound. The low word holds the key and the high word holds the payload. On a hit or empty slot, a shift extracts the payload. Output stores still precede later query loads. Only aligned tables below the queries with matching hash and wrap widths qualify. Short spans, insufficient alignment, possible unsigned index overflow and leftover queries use the compact loop.

Including cold branches and cleanup, the [new lookup](blend.asm#L162) occupies 15,185 bytes versus [10,673 bytes before](blend.asm#L3562). The native executable grew from 89,600 to 94,208 bytes. The larger footprint may matter in applications with other hot code.

## Validation

A [clean build](results/rebuild.json) reproduced the measured driver and all three Windows workers byte for byte. After integration of the concurrent [Apple Q8 update](https://github.com/mitgor/ftftlc/commit/53be383), the [final Windows driver](results/integrated.json) had a different hash but reproduced all three timed workers and the [NGINX executable](nginx/code.json) byte for byte. Both smoke runs are excluded from the tables.

* [Forward overlaps](blend_edges.c) cover 31,570 whole-buffer comparisons per mode with default, `-mno-avx512f` and `-mno-avxvnni` builds. The checks vary the distance from both input planes across the vector width.
* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](https://github.com/mitgor/ftftlc/blob/7466b5d/study/rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. Both the default and forced AVX2 outputs matched a Clang `-O0 -ffp-contract=off` reference after accounting for the Windows CRT expanding LF to CRLF on standard output. The FTFTLC output SHA-256 was `4eff7b5d4ddc3dc19b1f5519078d0ec47d0a82dce7635f98eeaef728e42d95e9`.
* [Probe checks](check_probes.py) exercise [42,120 lookup cases](../apple_groups/check.c), inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths. They also compare both blend paths with a fresh Clang `-O0` reference built from the same test source.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
