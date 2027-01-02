# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows x64 compiler](https://github.com/mitgor/ftftlc/commit/9fbcaeea03b2f539461bd1cda109d82a68e36100) adapts the [Apple Silicon approach](../apple_adaptive/README.md) to x64 by choosing the vector width from the distance to the next overwritten pixel and scheduling independent hash computations in small groups. The [PR #29 merge](https://github.com/mitgor/ftftlc/commit/484f168b3ad45378a95be434f4e116d66bdfabb7) provides the control. Its [native worker](results/arm-sync.json) matched the one from the [previous Windows study](https://github.com/mitgor/ftftlc/blob/484f168/study/windows/blend.md) byte for byte. All 15 workloads use unchanged sources at plain `-O3`. The [NGINX server comparison](nginx/README.md) is a separate experiment.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.09853 | 4.00728 | 1.51570 | 3.82678 |
| Composite, instructions | 2,166 | 100,380 | 34,889 | 94,245 |
| Lookup, µs | 1.32832 | 2.62832 | 2.39022 | 2.56887 |
| Lookup, instructions | 50,877 | 81,979 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.55× for FTLC, 3.59× for Clang, 3.46× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) paired the current build with PR #29 on identical inputs. The primary tables use four concurrent workers. Compare the builds within each experiment. Timing and instrumentation ran separately. The [instruction traces](results/trace.json) estimate the incremental count per call from three pairs of 32 and 288 repetitions.

* **Lookup** on the standard 75% full table went from 1.37907 to 1.29997 µs per call, a 5.74% reduction. Relative median absolute deviation was 0.43% and 0.29%, respectively. The 25% and 87.5% full tables took 0.66% and 2.55% less time. Estimated instructions rose by 8.91–14.25% across the three inputs.
* **Compositing** on the standard span went from 97.94 to 98.35 ns per call. The 0.42% increase is smaller than the relative median absolute deviation of either run (0.47%). Estimated instructions fell 0.15%.
* With the [foreground as output](results/summary.md#foreground-as-output), the time difference was +0.03%. With [eight pixels of forward overlap](results/summary.md#eight-pixel-forward-overlap), it was −0.64%. Both changes were smaller than the variation within the runs.
* **[Short spans](results/summary.md#short-spans)** with a four-pixel remainder used 50.60–66.01% less CPU time. The 48-, 64- and 112-pixel controls changed by at most 0.11%. These measurements use prefixes of both standard planes on the same binaries. Neither the short spans nor the two overlap tests contribute to the 15-workload averages.

![Paired CPU times for eight span lengths](results/spans.svg)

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

The fourth component uses the same operations with different constants. Two shuffle indices with the high bit set zero its weights. The corresponding bytes in the XOR mask are also zero. This makes the multiply-add produce zero irrespective of either input alpha. Flipping bit 15 gives 32,768. Its unsigned high product with 512 is exactly 256, which `vpackuswb` saturates to **255**. That removes the final OR from every 16-pixel AVX-512BW blend and both AVX2 widths.

The [emitter](../../src/arch/x64/codegen.cpp) broadcasts four arithmetic masks and two shuffle masks from one 64-byte table. In each 128-bit lane, the wide shuffles select bytes 3 and 7 or 11 and 15 directly from the centered foreground. They can issue independently of the background load and byte interleave. AVX2 retains a single shuffle of the interleaved pairs. This is the first half of a wide vector in the [timed executable](blend.asm#L61).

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

Eight 16-pixel vectors share one byte offset and back edge. A 128-pixel trip takes 131 instructions. The second loop keeps full vectors on AVX-512BW down to 16 pixels. AVX2 handles the remaining groups of eight and four. Only zero to three pixels need scalar cleanup. The standard 2,048-pixel input divides evenly into 128-pixel trips, so it only tests the dispatch and wide loop.

The [width check](blend.asm#L7) computes `dst - plane - 1` for each input plane using unsigned byte addresses. A `cmovbq` selects the smaller result. Subtracting one puts a zero gap at the top of the unsigned range, alongside backward distances. Both are safe.

| Closest positive forward gap | Largest safe group |
|---|---|
| 1–15 bytes | Scalar |
| 16–31 bytes | Four pixels, XMM |
| 32–63 bytes | Eight pixels, YMM |
| At least 64 bytes or no forward gap | 16 pixels, ZMM when available |

With a 16-byte lead, storing the first four pixels changes the inputs for the next four. An eight-pixel load would read stale data. PR #29 used scalar code for this entire span. The new [AVX2 loops](blend.asm#L3233) load both input vectors before each store and complete the store before loading the next group. They load shuffle and arithmetic masks from a constant pool only for the widths they need. The same four-pixel loop handles a short tail after a wider loop.

The [feedback driver](forward.c) places output exactly 32 bytes into the background. Every pixel after the first eight depends on an earlier result, so even a CPU with AVX-512BW must use the eight-pixel path here. The [scalar reference](inplace.py) follows this recurrence in order.

The wide path still requires AVX-512F/BW/VL, VNNI, full OS ZMM state and a private register bank. The [separate in-place check](results/summary.md#foreground-as-output) runs the [same driver as Apple Silicon](../apple_cursor/inplace.c) with the foreground as output. It includes one restore per batch. Successive calls use the opaque result left by the first call.

## Key-value lookup

The [Apple pass](../apple_adaptive/README.md#key-value-lookup) loads eight independent keys together. In exploratory Windows runs, groups of eight put more pressure on registers. The [x64 record pass](../../src/arch/x64/scaled_access.h) keeps four keys per batch and 32 queries per loop branch. PR #29 already loaded those four keys together. Its first collision test came immediately after the fourth load. The [new schedule](blend.asm#L249) uses that interval for three independent multiply-and-shift chains.

```asm
movl  (%r9,%r10), %eax
imull $0x9e3779b1, %eax, %r11d
shrl  $0x16, %r11d
movq  (%rdi,%r11,8), %rbx
movl  0x4(%r9,%r10), %r12d
movl  0x8(%r9,%r10), %r13d
movl  0xc(%r9,%r10), %r14d
imull $0x9e3779b1, %r12d, %r15d
shrl  $0x16, %r15d
imull $0x9e3779b1, %r13d, %ebp
shrl  $0x16, %ebp
imull $0x9e3779b1, %r14d, %esi
shrl  $0x16, %esi
cmpl  %eax, %ebx
```

The first table load can overlap arithmetic on the other keys. The optimization requires a direct 32-bit multiply by a constant followed by a constant logical right shift. The other three indices stay in registers across the first collision checks. Each later **table load** still follows the preceding output store because output can alias the table. The first store is at `40b5b0`, the next record load at `40b5b7`.

Why did lookup get faster while executing more instructions? In PR #29 the second hash starts [after the first result store](blend.asm#L3546). Here the hash is ready earlier, but the allocator inserts a [register copy](blend.asm#L268) before the load. The same pattern occurs on bounded retries for the second through fourth keys. [Replaying the standard fixture](publish.py) against those instructions gives 1,536 first-probe copies and 3,946 retry copies. Together they account for about 98% of the estimated increase of 5,602 instructions per call. The schedule exposes more independent work while the first load is outstanding. The timings measure the total effect and cannot isolate how much latency the CPU hid.

An output that leads the query array by 1–15 bytes can change a later key in this group. That case stays on the original loop. In-place and backward stores cannot reach the next key. A gap of at least 16 bytes can affect the next group, whose loads still follow all four stores.

On the [first collision](blend.asm#L640), an unsigned comparison checks whether the index is at most 1,011 in a 1,024-slot table. Then 12 more records fit at fixed displacements of 8 through 96 bytes from the scaled index. Each load remains behind the previous sentinel and key tests. Twelve mismatches advance the index by 12 and repeat the check. Near the end of the table, one masked step handles wraparound. Tables with 32 slots retain ten retries.

The low word holds the key and the high word holds the payload. On a hit or empty slot, a shift extracts the payload. Only aligned tables below the queries with matching hash and wrap widths qualify for the paired load. Short spans, insufficient alignment, possible unsigned index overflow and leftover queries use the compact loop.

The new schedule and the change from 14 to 12 retries reduce the [lookup function](blend.asm#L218) from [13,370 bytes](blend.asm#L3506) to 12,620 bytes (`40b500` through `40e64b`), including cold branches and cleanup. The native executable shrank from 92,672 to 91,648 bytes. The shorter retry sequence can add range checks on long collision chains. The paired comparison measures both changes together.

## Validation

A [clean build](results/rebuild.json) reproduced the measured driver and all three Windows workers byte for byte. The [PR #29 control](results/arm-sync.json) reproduced all three [PR #28 workers](https://github.com/mitgor/ftftlc/blob/484f168/study/windows/results/rebuild.json). Smoke timings are excluded.

* [Forward overlaps](blend_edges.c) cover 31,570 whole-buffer comparisons per mode with `-O2`, `-O3`, `-Os`, `-mno-avx512f` and `-mno-avxvnni` builds. The checks vary the distance from both input planes across the vector width.
* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](../rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. Both the default and forced AVX2 outputs matched a Clang `-O0 -ffp-contract=off` reference after accounting for the Windows CRT expanding LF to CRLF on standard output. The FTFTLC output SHA-256 was `4f4944afc01ef1fdc5ce422c2ccd5ddc3862a2b477b8e8491cd29c724c9ce25e`.
* [Probe checks](check_probes.py) exercise [42,120 grouped lookup cases](../apple_groups/check.c), [11,124 query overlap cases](query_edges.c) and [6,048 alias and cleanup cases](../apple_adaptive/edges.c) per optimization level, inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths. They also compare both blend paths with a fresh Clang `-O0` reference built from the same test source.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
