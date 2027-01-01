# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows x64 changes](https://github.com/mitgor/ftftlc/commit/7baa5e22a988e63d74d10622f03ffa2091d632ec) follow the [Apple Silicon study](../apple_wide/README.md). Both platforms reduce address calculations and can load a key and payload together. On x64 the compiler also uses saturation during packing to produce opaque alpha. These transformations match operations, data flow and memory layout. The [PR #21 study](https://github.com/mitgor/ftftlc/blob/f11a8a1/study/windows/blend.md) documents the previous Windows implementation.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.09829 | 3.99470 | 1.52057 | 3.81997 |
| Composite, instructions | 2,567 | 100,375 | 34,889 | 94,245 |
| Lookup, µs | 1.53331 | 2.60628 | 2.36825 | 2.53923 |
| Lookup, instructions | 53,349 | 81,982 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.50× for FTLC, 3.55× for Clang, 3.42× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) ran the same inputs on the current compiler and [PR #21](https://github.com/mitgor/ftftlc/commit/f11a8a1) concurrently. The baseline Windows worker matched the [0.4.0 release](results/release.json) byte for byte. Compare builds within the same run because frequency and scheduling vary.

* Compositing fell from 0.1080 to 0.0977 µs per call, **9.57% less CPU time** and **7.05% fewer estimated instructions**.
* Standard lookup fell from 1.7091 to 1.5142 µs per call, **11.40% less CPU time** and **1.96% fewer estimated instructions**.
* The 25%-full table took **8.96% more CPU time**. The 87.5%-full table took **23.78% less**. Both additional fixtures use a 50% hit rate. The standard table is 75% full with 75% hits.

In the main four-compiler run, the relative median absolute deviation was below 1% in all 60 measurements. None crossed the [5% repeat threshold](results/summary.md#windows-timing-variability). The difference between FTFTLC and FTLC on block SAD was within sample variation. Timing and instrumentation ran separately. The [instruction traces](results/trace.json) estimate the incremental count per call from three pairs of 32 and 288 repetitions.

## Alpha compositing

For foreground channel `x`, background channel `y` and foreground alpha `a`, the source computes

```text
s = x*a + y*(255-a)
u = s + 128
channel = (u + (u >> 8)) >> 8
```

The [shared algorithm](../../src/arch/rgba.h) unpacks the two planes into adjacent byte pairs. Within each 128-bit lane, foreground alpha lands at byte 6 or 14. For RGB a lane-local shuffle repeats it and XOR with alternating 0 and 255 constructs the unsigned weights `a, 255-a`. XOR with 128 converts each color to its signed offset from 128.

`vpmaddubsw` forms two products and sums them into one signed word per channel. The weights sum to 255, so even the extremes of the centered sum are **−32,640 and 32,385**. Saturation is impossible. Flipping bit 15 adds 32,768 modulo 65,536. That cancels the centering offset of 32,640 and adds the rounding bias of 128.

For this unsigned word, `vpmulhuw` by 257 computes `floor(257*u / 65536)`. This equals the source expression because `floor((u + floor(u/256))/256)` is unchanged if the inner fractional part is retained. The RGB results fit in one byte.

The fourth component uses the same operations with different constants. Two shuffle indices with the high bit set zero its weights. The corresponding bytes in the XOR mask are also zero. This makes the multiply-add produce zero irrespective of either input alpha. Flipping bit 15 gives 32,768. Its unsigned high product with 512 is exactly 256, which `vpackuswb` saturates to **255**. That removes the final OR from every 16-pixel AVX-512BW blend and every eight-pixel AVX2 blend.

The [emitter](../../src/arch/x64/codegen.cpp) broadcasts four 64-bit patterns outside the wide loop. The shuffle and masks occupy ZMM16–20. Two independent 64-byte vectors share a byte offset. The loop advances it by 128 and compares with the precomputed end. The previous loop used a 32-bit pixel counter and zero-extended it into an address register each trip. Removing that move and two ORs saves three instructions per trip, or 192 over the 64 trips of a standard call, before setup and cleanup.

| Main loop at plain `-O3` | Pixels per trip | Instructions per trip | Arithmetic |
|---|---:|---:|---|
| [FTFTLC wide path](blend.asm#L6) | 32 | 39 | AVX-512BW with saturating alpha |
| [PR #21](blend.asm#L531) | 32 | 42 | AVX-512BW with explicit alpha OR |
| [FTLC](blend.asm#L1088) | 1 | 49 | Scalar integer multiplies |
| [Clang](blend.asm#L1191) | 4 | 68 | SSE word multiply-add, shifts and adds |
| [GCC](blend.asm#L1300) | 1 | 46 | Scalar integer multiplies |

These static counts include the back edge and exclude setup and cleanup. The report measures the complete operation. Clang and GCC use their default x64 targets at `-O3`. FTFTLC and FTLC require AVX2 and BMI2. This host also supports the wider instructions selected by FTFTLC at runtime. The comparison includes that difference in instruction sets.

The vector path requires disjoint source and destination ranges, a safe index range and at least eight pixels. The wide path also requires the existing dot-product dispatch flag, including AVX-512F/BW/VL, VNNI and OS support for the full ZMM state. It runs only in functions where other operations cannot use the private registers. AVX2 handles remaining groups of eight or the entire vector portion if the flag is clear. Overlap and the last zero to seven pixels use the original scalar order.

## Key-value lookup

The [x64 record pass](../../src/arch/x64/scaled_access.h) retains the previous grouping of 16 queries and two guarded retries per position. When the queries follow a table of two-word records in the same word array, the initial hash width and the matching wrap mask bound every record. The compiler checks the array alignment and unsigned index range before entering the grouped loop. It requires the result store to consume the payload of the selected record, with no intervening write. Short spans, four-byte-only alignment, possible wrap and trailing queries use the compact loop. A mismatched mask or unrelated array keeps word loads.

The [first probe](blend.asm#L64) illustrates the key difference. On little-endian x64, the low 32 bits of the loaded record hold the key. An empty slot or a hit selects the high word. The old code read that word through a second indexed address.

```asm
movq  (%rdi,%rax,8), %r11
cmpl  %ecx, %r11d
je    selected
testl %r11d, %r11d
jne   retry
selected:
shrq  $0x20, %r11
movl  %r11d, (%rdx,%r10)
```

Every retry still waits for the preceding key and empty-slot checks. Its record can replace the temporary index in the same register. This removes the extra move and jump on the first retry exit and avoids saving RBX. Each output store precedes the next query, preserving aliases into records and future queries. The [new lookup](blend.asm#L47) occupies 1,920 bytes versus [1,975 bytes before](blend.asm#L575). Both native worker files are 80,384 bytes.

Short trials also tested conditional moves, individual early loads for both words and different group sizes. The 16-query, two-retry schedule with one load per record was faster on the standard and dense inputs than the alternatives with conditional moves or separate early loads. On a sparse table, fewer chains need a retry and the payload shift still runs on every hit. See the [occupancy comparison](results/summary.md#windows-compositing-and-lookup) for the measured tradeoff.

## Validation

A [clean build](results/rebuild.json) reproduced the measured driver and all three Windows workers byte for byte. A [second build](results/arm-sync.json) included the [concurrent Raspberry Pi updates](https://github.com/mitgor/ftftlc/commit/19a13c830378478b626c6d902872402267e5be62). The driver differed only in its embedded source digest and the four-byte COFF timestamp field. All three worker hashes still matched. Neither smoke run supplies timings for the tables.

* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](https://github.com/mitgor/ftftlc/blob/7baa5e2/study/rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. Both the default and forced AVX2 outputs matched the GCC `-O0` reference from the Mac, SHA-256 `b4908e47a0e0f01ec809c187278f86294b25fd0d35f6353fa0a3da45d7d7f24e`.
* [Probe checks](check_probes.py) exercise [42,120 lookup cases](../apple_groups/check.c), inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise forced AVX2 fallback and the other workers, including their vector and fallback paths. They also compare both blend paths with a fresh Clang `-O0` reference built from the same test source.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
