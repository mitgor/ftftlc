# Windows x64 after PR #11

[All 15 results](results/summary.md) · [Disassembly](packed.asm) · [Apple Silicon study](../apple_release/README.md) · [Previous Windows study](https://github.com/mitgor/ftftlc/blob/b8d0262/study/windows/packed.md) · [Reproduction steps](README.md#reproduce)

The largest gain on this Ryzen 9 9950X3D came from reducing more independent signed dot products together. The other changes move work out of the Sobel row loop and shorten the chain of output address calculations during URI escaping. The compiler matches data flow and loop bounds. The benchmark sources and fixtures are unchanged.

## Measured changes

These two workers ran together on the same fixtures, one built by [PR #11](https://github.com/mitgor/ftftlc/commit/b8d0262e6b1c39b9ca797888a0187cc353ae218c) and one by the new compiler. Negative changes indicate reductions. The main four-compiler timings are [reported separately](results/summary.md#process-cpu-time-in-µs).

| Workload | PR #11 µs | FTFTLC µs | CPU time change | Instruction change |
|---|---:|---:|---:|---:|
| Q8 dot | 0.1005 | 0.0669 | -33.42% | -29.14% |
| Sobel | 0.2890 | 0.2688 | -6.98% | -4.98% |
| Block SAD | 0.0464 | 0.0464 | +0.00% | -0.51% |
| NGINX hash | 1.0811 | 1.0856 | +0.42% | -0.01% |
| NGINX escape | 1.5112 | 1.4417 | -4.59% | -9.92% |

The [repeat comparison](results/summary.md#windows-byte-loops-before-and-after) includes median absolute deviations for NGINX. Interpret small changes in block SAD and header hashing cautiously. Windows instruction counts are [estimates from traces](results/byte-control-trace.json).

## Q8 signed dot products

The [Apple pass](../apple_pair/README.md) groups independent 32-byte dots before horizontal reduction. The x64 [batch pass](../../src/arch/x64/batch.h) now packs two dots into each of four ZMM registers. This machine supports unsigned-by-signed `VPDPBUSD`. Unlike ARM64 `SDOT`, its first byte operand is unsigned. The loop flips the sign bit of each signed x to represent x + 128 and seeds the accumulator with −128 × sum(y).

```asm
vmovdqu64  0x2000(%r9), %zmm26
vpxord     (%r9), %zmm16, %zmm22
vpmaddubsw %zmm26, %zmm16, %zmm18
vpmaddwd   %zmm17, %zmm18, %zmm18
vpdpbusd   %zmm26, %zmm22, %zmm18
```

ZMM16 holds byte copies of 128 and ZMM17 holds halfword copies of −1. Two signed bytes each multiplied by 128 sum to a value between −32768 and 32512, so the saturating multiply-add is exact. `VPMADDWD` widens before negation. The same accumulator feeds the dot instruction without a copy.

In the [wide loop](packed.asm#L142), three pairs of even/odd shuffles and dword adds reduce the partial sums inside each 128-bit lane. Extracting the upper half gives odd-numbered dots. Unpacking them with the even dots restores output order. Two lane shuffles and an add combine low and high partial sums before one 32-byte store. This takes **42 instructions per eight dots**, compared with **60** for two trips through the [256-bit loop](packed.asm#L98). At 256 blocks that saves 576 loop instructions before dispatch and cleanup.

[PE startup](packed.asm#L1) checks AVX-VNNI first. The wider path also requires AVX-512F, BW, VL, VNNI, OSXSAVE and XCR0 bits 1, 2, 5, 6 and 7. The [emitter](../../src/arch/x64/codegen.cpp) uses volatile high registers only inside the guarded operation, so ordinary spills stay compatible with AVX2. An odd number of four-block groups sends the whole vector prefix through the 256-bit path. At most three scalar blocks remain. The original alias and capacity checks still guard all paths. The [AVX2 fallback](packed.asm#L37) splits the sign bit before multiplication.

At plain `-O3`, [FTLC](packed.asm#L189) expands signed bytes in YMM registers and reduces each block separately. [Clang](packed.asm#L226) and [GCC](packed.asm#L279) widen the input and use 128-bit multiply-adds. The [additional Q8 run](results/summary.md#windows-q8-instruction-sets) enables both widths of VNNI for Clang and GCC and times all three FTFTLC variants.

See the [Q8 results](results/summary.md#windows-q8-instruction-sets) for timing and instruction estimates with [AVX-VNNI](packed.asm#L662) and [AVX2](packed.asm#L695). [Clang](packed.asm#L744) widened each 32-byte input to a full ZMM register, multiplied adjacent word pairs with `VPMADDWD` and reduced one block per iteration. [GCC](packed.asm#L774) used two 256-bit `VPDPWSSD` instructions on widened halves followed by a horizontal reduction. These measurements apply to the Ryzen host. CPUs with different vector throughput or clock behavior may rank the paths differently.

## Sobel gradients

The [paired difference pass](../../src/arch/differences.h) now computes the symmetric-row range limit and broadcasts the packed coefficients once per image when their operands dominate the loop entry. The [disassembly](packed.asm#L347) places the address calculation and both `VPBROADCASTD` instructions before the row loop. The per-row test still checks the moving addresses for overlap. A row failing the test takes the scalar path.

The [32-pixel path](packed.asm#L378) interleaves opposing pixels and multiplies by adjacent signed coefficients [1, −1] or [2, −2]. Starting each eligible sum with a positive unit term lets the subtraction finish before the doubled contribution arrives. The second group recomputes the last two columns of the first group to cover all 62 interior positions without reading past the row.

## NGINX URI escaping

The [expansion pass](../../src/arch/byte_tables.h) carries the output address through the loop and converts it back to a count once on exit. Eight independent byte loads and table lookups precede each group of stores. Copying the ARM64 eight-byte load required extra shifts and masks on this host. The selected x64 sequence keeps `MOVZBL` and uses a base-only store followed by a base-plus-length store.

The 1 KiB table carries the length in the high byte of each word. With seven-bit digits the payloads cannot carry into that byte when added in pairs. A shift of their sum gives the next pointer increment. Other alphabets use separate shifts. The [main loop](packed.asm#L496) takes **163 instructions for 32 input bytes**, down from two trips of 91. The larger step leaves 32 scalar bytes on this 8 KiB input, up from 16. At least three scalar bytes always remain to overwrite the temporary suffix of the last wide store. Short inputs, possible overlap and possible cursor overflow retain the original loop.

The [repeat with the same binaries](results/nginx-repeat.json) provides a second measurement of the effect of this change.

The two wider loops cost space. The complete C worker grew from 63,488 to 64,000 bytes and the C++ worker from 57,344 to 57,856 bytes.

## Timing and checks

Each worker warmed up for three process CPU seconds and then completed ten intervals of at least two CPU seconds each. Workers ran concurrently without affinity. Frequency, core placement and competing work can affect close timings. The ten original tasks ran during compiler development. Rebuilding with the final compiler reproduced the timed executable byte for byte. All five tasks in the changed executables were timed with the final compiler. The [rebuild manifest](results/rebuild.json) records all three digests.

Instruction counts are DynamoRIO estimates from three pairs of 32 and 288 calls on the timed files. Subtracting totals and dividing by 256 removes fixed startup work. The Windows cycle units in the [CSV](results/native.csv) can track a fixed-rate clock. We use process CPU time to compare speed.

The [Windows checks](check_bytes.py) compare output streams with Clang at `-O0`, cover all 65,536 signed byte pairs and check each disabled-feature build. [Dot](dot_bounds.c) and [escape](escape_bounds.c) tests place buffers against inaccessible pages. Other tests cover [odd plane spacing and tails](../apple_pair/remainders.c), [overlapping rows and full-byte alphabets](packed_edges.c).
