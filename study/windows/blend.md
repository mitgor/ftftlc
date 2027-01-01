# Windows x64 compositing and lookup

[15 workloads](results/summary.md) · [Paired measurements](results/summary.md#windows-compositing-and-lookup) · [Disassembly](blend.asm) · [Reproduction](README.md#reproduce)

The [Windows changes](https://github.com/mitgor/ftftlc/commit/c9352ab) build on the [PR #17 merge](https://github.com/mitgor/ftftlc/commit/a2e6789). The [Apple work](../apple_extended/README.md) suggested keeping colors packed during rounding and calculating collision offsets from a single starting slot. Both changes apply to loop patterns in the compiler. The [kernel source](../../benchmarks/extended/operations.c), input generators and timing code are unchanged.

<!-- measured-windows -->
Each call processes 2,048 pixels or 2,048 queries. The four single-threaded workers ran concurrently on a Ryzen 9 9950X3D. Times are median process CPU time per call. Instruction estimates come from separate DynamoRIO runs on the same executables.

| Metric | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Composite, µs | 0.21845 | 3.92593 | 1.48995 | 3.75887 |
| Composite, instructions | 5,976 | 100,376 | 34,889 | 94,245 |
| Lookup, µs | 1.79061 | 2.59860 | 2.35280 | 2.53280 |
| Lookup, instructions | 62,503 | 81,982 | 72,270 | 81,127 |

Across all 15 workloads, the geometric mean of each compiler's CPU time divided by FTFTLC's was 3.29× for FTLC, 3.33× for Clang, 3.20× for GCC. Each workload has equal weight. These ratios apply to this machine, compiler flags and resident inputs.
<!-- measured-windows -->

## Effect of the compiler change

The [two-worker comparison](results/summary.md#windows-compositing-and-lookup) isolates the change from PR #17. Its medians differ from the four-compiler run because the two runs had different concurrent loads.

* Compositing fell from 0.6890 to 0.2167 µs, a **68.56%** reduction in CPU time and **63.73%** fewer estimated instructions.
* Standard lookup fell from 1.9752 to 1.7632 µs, a **10.73%** reduction in CPU time with **0.96%** fewer estimated instructions.
* At 87.5% occupancy, lookup used **11.41%** less CPU time while the estimated count rose by 0.02%. At 25% occupancy, the count fell 4.04% but the time difference of +0.09% was smaller than the median absolute deviation of either run.

Longer probe sequences give the CPU more opportunities to overlap independent address calculations. The timing pattern is consistent with that explanation. The experiment did not measure execution-port utilization or branch misses. The extra fixtures use 50% hits, compared with 75% for standard lookup, so the three rows do not isolate occupancy alone.

## Alpha compositing

For foreground channel `x`, background channel `y` and foreground alpha `a`, the source computes

```text
s = x*a + y*(255-a)
u = s + 128
channel = (u + (u >> 8)) >> 8
```

The [AVX2 implementation](../../src/arch/rgba.h) unpacks the two planes into adjacent byte pairs. Within each 128-bit half, foreground alpha lands at byte 6 or 14. A lane-local shuffle repeats it and XOR with alternating 0 and 255 constructs the unsigned weights `a, 255-a`. XOR with 128 converts each color to its signed offset from 128.

`vpmaddubsw` now forms two products and sums them into one signed word per channel. The weights sum to 255, so even the extremes of the centered sum are **−32,640 and 32,385**. Saturation is impossible. Flipping bit 15 adds 32,768 modulo 65,536. That cancels the centering offset of 32,640 and adds the rounding bias of 128.

For this unsigned word, `vpmulhuw` by 257 computes `floor(257*u / 65536)`. This equals the source expression because `floor((u + floor(u/256))/256)` is unchanged if the inner fractional part is retained. The result fits in one byte. Lane-local packing restores pixel order and OR sets alpha to 255.

| Main loop at plain `-O3` | Pixels per trip | Instructions per trip | Arithmetic |
|---|---:|---:|---|
| [FTFTLC](blend.asm#L6) | 8 | 23 | AVX2 byte multiply-add, unsigned high multiply |
| [PR #17](blend.asm#L95) | 4 | 32 | 128-bit word multiplies, shifts and adds |
| [FTLC](blend.asm#L175) | 1 | 49 | Scalar integer multiplies |
| [Clang](blend.asm#L278) | 4 | 68 | SSE word multiply-add, 32-bit shifts and adds |
| [GCC](blend.asm#L387) | 1 | 46 | Scalar integer multiplies |

These static counts include the back edge and exclude setup and cleanup. The report measures the entire operation separately. FTFTLC and FTLC require AVX2 and BMI2 on x64. Clang and GCC used their default targets. Different target flags can change the comparison.

The vector path requires disjoint output and input planes, a safe index range and at least eight pixels. It uses unaligned loads and stores. The original loop handles overlaps and the final zero to seven pixels. Lengths four through seven previously used a four-pixel vector and now run scalar.

## Key-value lookup

[PR #17](blend.asm#L129) incremented and masked the slot three times in succession. A later address depended on the preceding masked result. For a mask of the form `2^k - 1`, discarding the upper bits after each addition gives the same low bits as discarding them at the end. The [retry pass](../../src/arch/x64/scaled_access.h) uses offsets 1, 2, 3 and 4 from one origin when the increment has no other users. The copied sums use wrapping arithmetic. A mask with gaps keeps the serial recurrence.

In the [new lookup](blend.asm#L31), the first three `lea` instructions read the same R10. The fourth retry advances R10 for the next group. Each slot load still follows the prior empty-slot and key checks. The code never assumes the table extends beyond its wrap boundary. A separate [addressing change](../../src/arch/x64/codegen.cpp) uses the already zero-extended loop index directly for the output store. This removes one register copy per query while retaining the existing handling of dependent four-byte loads in heap walks.

[Clang](blend.asm#L348) and [GCC](blend.asm#L435) each advance one slot per collision. The new FTFTLC function takes 193 bytes versus 141 bytes in PR #17. The complete ten-task executable grew from 77,312 to 78,336 bytes on disk, including section padding. The two other FTFTLC workers match PR #16 byte for byte.

## Validation

* [RGBA cases](../apple_extended/rgba.c) cover 7,224 lengths, alignments and overlap cases per optimization level at `-O2`, `-O3` and `-Os`.
* The [kernel checks](../rpi5/kernels.c) enumerate all 16,777,216 combinations of alpha and two channel values against division by 255. They also cover full, narrower and sparse masks, wraparound, long collision chains and overlapping query and result arrays. The Windows output matched the GCC `-O0 -ffp-contract=off` reference from the Mac, SHA-256 `24c182caae5d0e66ce98e6598c9c130b84ddc034d9d016a423f2b45dcc626a26`.
* [Probe checks](check_probes.py) inspect the generated IR and compare variant outputs with scalar Clang. [Byte loop checks](check_bytes.py) exercise the other workers, including their vector and fallback paths.
* The [paired run](blend_control.py) verifies both worker hashes, records the fixture hashes and checks full output before and after timing. DynamoRIO runs separately from timing. The [raw evidence](results/blend-control.json) includes all ten intervals and three pairs of instruction totals per worker and input.
