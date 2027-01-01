# PR #16 byte loops on the Ryzen 9 9950X3D

[PR #16 results](https://github.com/mitgor/ftftlc/blob/a2e6789/study/windows/results/summary.md) · [Assembly excerpts](packed.asm) · [Raw control samples](results/byte-control.json) · [Instruction traces](results/byte-control-trace.json) · [Reproduction steps](https://github.com/mitgor/ftftlc/blob/a2e6789/study/windows/README.md#reproduce)

The [x64 compiler changes](https://github.com/mitgor/ftftlc/commit/1c001ae) build on the [PR #15 merge](https://github.com/mitgor/ftftlc/commit/3d0c618). The [Apple work](../apple_compress/README.md) suggested keeping permutation controls available across iterations, subtracting before doubling in a gradient and avoiding unnecessary cleanup. This pass uses the corresponding x64 operations where they help. All benchmark sources, fixtures and timing controllers are unchanged.

## Measurements against PR #15

Both compilers ran together on the same fixtures at plain `-O3`. Negative percentages indicate a reduction. The [four-compiler medians](https://github.com/mitgor/ftftlc/blob/a2e6789/study/windows/results/summary.md#process-cpu-time-in-µs) come from a separate run. This table uses unrounded medians to calculate the changes.

| Workload | PR #15 µs | New µs | CPU time change | PR #15 instructions | New instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 0.05841 | 0.05326 | -8.82% | 1,317 | 1,231 | -6.58% |
| Sobel | 0.20877 | 0.19787 | -5.22% | 5,690 | 5,444 | -4.33% |
| Block SAD | 0.04636 | 0.04639 | +0.07% | 842 | 842 | -0.01% |
| NGINX hash | 1.08671 | 1.08762 | +0.08% | 44,409 | 44,408 | -0.00% |
| NGINX escape | 0.49363 | 0.38275 | -22.46% | 7,785 | 5,600 | -28.06% |

Each target took less CPU time in all ten corresponding sample intervals. The small differences on block SAD and header hashing are inconclusive. The [NGINX repeat](results/summary.md#windows-byte-loops-before-and-after) used the same two binaries. Escaping took 379.88 ns on repeat and 382.75 ns in the first comparison. PR #15 moved from 493.63 to 724.02 ns, making the apparent saving 47.53% on repeat. Both runs favor the new compiler. The baseline varied substantially between runs for reasons these measurements cannot isolate, so use the smaller 22.46% estimate with care.

We measured process CPU time after three CPU seconds of warmup, with ten intervals of at least two CPU seconds per worker. Launch order rotates. CPU frequency and affinity are unlocked. The Windows cycle counter can follow a fixed-rate clock, so the study does not infer a hardware CPI. Dynamic instruction counts are estimates from separate DynamoRIO traces on the timed executables. Each estimate uses the median of three differences between runs of 288 and 32 calls, divided by 256. The static loop counts below exclude setup and worker overhead.

## Q8 signed dot products

The [previous loop](packed.asm#L888) rebuilt a byte bias, a vector of negative ones and the final lane order on every group of eight results. The [new preheader](packed.asm#L157) initializes them once, after CPU and OS checks. The [loop](packed.asm#L164) uses 37 instructions per group instead of 40. On 256 blocks this removes 93 repeated setup instructions over 32 trips. The dynamic estimate also includes dispatch and the worker.

For each signed pair, XOR with 128 represents the first input as an unsigned byte shifted up by 128. `VPMADDUBSW` with the bias followed by `VPMADDWD` with negative ones computes the correction for each four products. Its intermediate pair sum ranges from −32,768 to 32,512 and fits a signed halfword. `VPDPBUSD` adds the biased products to the correction. This preserves the −128 case. Three shuffle-and-add steps reduce partial sums before `VPERMD` interleaves them using the resident index vector.

The [256-bit AVX-VNNI](packed.asm#L116) and [AVX2](packed.asm#L45) paths remain available. The [instruction-set comparison](results/summary.md#windows-q8-instruction-sets) measured 54.22 ns for the selected wide path, 104.0 ns for AVX-VNNI and 137.6 ns for AVX2 on the same input. The plain `-O3` comparison uses the [FTLC](packed.asm#L202), [Clang](packed.asm#L239) and [GCC](packed.asm#L292) workers without host-specific flags.

## Sobel

The [new code](packed.asm#L512) starts all eight unsigned byte-to-halfword loads for a group of 32 pixels before issuing the four differences. Their right operands use distinct registers. Once the subtractions finish, those registers are available for the two gradient sums. With a positive unit term to start a sum, the backend forms the difference of the diagonals independently of the doubled middle term. The existing magnitude bound keeps the intermediates within signed halfwords.

```asm
vpsubw      %zmm16, %zmm17, %zmm25
vpaddw      %zmm19, %zmm19, %zmm22
vpaddw      %zmm22, %zmm25, %zmm25
vmovdqu64   0x40a8(%rip), %zmm26
vpermi2w    %zmm25, %zmm24, %zmm26
```

RIP-relative loads avoid materializing four table addresses per row. The [prior wide path](packed.asm#L931) used 69 instructions for the two windows. The new one uses 65. At 62 rows that removes 248 address instructions. The source footprint, row checks, repeated two output positions and interleaving order stay the same.

## NGINX escaping

The [previous implementation](packed.asm#L1006) kept four control vectors per 64-byte panel in addition to the classification, bit, digit and prefix vectors. The [new expansion pass](../../src/arch/byte_tables.h) needs one selector vector for each of three panels. The constant data shrinks from 1,024 to 448 bytes. The fast path requires the wide vector checks plus VBMI, VBMI2 and POPCNT.

The [guarded setup](packed.asm#L818) loads seven vectors and derives three masks. One 64-byte input represents 192 candidate output bytes, ordered as literal or prefix, high digit, low digit. For candidate position `j`, bits 0–5 of the selector give `floor(j/3)`. Bit 6 selects the high digit in `VPERMI2B`. Bit 7 marks the always-retained first position. Both byte permutes ignore bit 7, so the same selector also supplies the high bit for the keep mask.

A panel begins 64 positions after its predecessor. Since 64 leaves remainder one on division by three, the low digit positions in one panel coincide with the first positions in the next panel, wrapping around after three. Reading those sign bits once sets masks K2 through K4. The [inner loop](packed.asm#L833) builds the final keep masks in K5 through K7 and issues three exact-length `VPCOMPRESSB` stores. It uses 43 instructions per 64 bytes, down from 53.

The [exit check](packed.asm#L884) also matters. Previously an exactly divisible length retained a scalar suffix of 64 bytes so the original latches could produce the final state. The compiler now proves that both latches reach a common exit and the only live result is the updated output cursor. In that case the 8 KiB input takes 128 vector trips and exits directly. A partial vector, other live results or overlapping buffers retain the appropriate scalar path.

## Validation

The [Windows checks](check_bytes.py) include signed extremes, misalignment, aliasing, exact page boundaries, odd lengths, [an extra live output](panel_edges.c), and [all 256 eight-byte selection masks](../apple_compress/expand.c). They check the wide path against disabled-feature variants and inspect the loop back edges for repeated setup. The compiler reserves the high vector registers on these guarded paths only when ordinary allocation cannot use them. The generated self loops contain no calls.

The final smoke build reproduced all three timed FTFTLC executables. The ten original tasks share a worker identical to the one built by PR #15. See the [control data](results/byte-control.json), [additional AVX2 comparison](results/summary.md#windows-avx2-comparison) and [Zen 5 comparison](results/summary.md#windows-zen-5-comparison) for the other binaries and compiler options.
