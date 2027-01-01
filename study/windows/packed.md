# Windows x64 after FTFTLC 0.3.0

[All 15 results](results/summary.md) · [Assembly excerpts](packed.asm) · [Apple Silicon study](../apple_release/README.md) · [Previous Windows study](https://github.com/mitgor/ftftlc/blob/v0.3.0/study/windows/packed.md) · [Reproduction steps](README.md#reproduce)

The [compiler changes](https://github.com/mitgor/ftftlc/commit/dab5430) use three ideas from Apple Silicon. Keep independent dot products together until the final reduction, handle neighboring gradient windows in one pass, and get several byte classifications from a single load. All three passes match loop structure, bounds and data flow. The standard workloads, inputs and timing code are unchanged.

## Measurements against 0.3.0

Each number below comes from the two compilers running together on a Ryzen 9 9950X3D. Negative changes mean less CPU time or fewer instructions. The [four-compiler timings](results/summary.md#process-cpu-time-in-µs) come from a separate run. The [Zen 5 comparison](results/summary.md#windows-zen-5-comparison) gives Clang and GCC explicit architecture flags and includes a forced AVX2 build of FTFTLC.

| Workload | 0.3.0 µs | New µs | CPU time change | 0.3.0 instructions | New instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 0.06748 | 0.05794 | -14.14% | 1,387 | 1,328 | -4.28% |
| Sobel | 0.27294 | 0.20654 | -24.33% | 8,233 | 5,695 | -30.83% |
| Block SAD | 0.04632 | 0.04633 | +0.03% | 843 | 842 | -0.09% |
| NGINX hash | 1.08398 | 1.08923 | +0.48% | 44,415 | 44,407 | -0.02% |
| NGINX escape | 1.47930 | 0.49339 | -66.65% | 42,158 | 7,787 | -81.53% |

The [NGINX repeat](results/summary.md#windows-byte-loops-before-and-after) measured 0.4929 µs for escaping versus 1.4766 µs for 0.3.0. Header hashing was 0.48% slower in the first comparison and within 0.04% of the release on repeat. Both builds use the same hash algorithm. The small differences in block SAD and header hashing are inconclusive.

## Q8 signed dot products

The [wide dot loop](packed.asm#L160) still computes eight independent results with four `VPDPBUSD` instructions. XOR with 128 converts the first signed input to an unsigned byte. A correction of −128 × sum(y) restores the signed result, including when either input contains −128. See the [earlier derivation](https://github.com/mitgor/ftftlc/blob/v0.3.0/study/windows/packed.md#q8-signed-dot-products).

After the three shuffle-and-add steps, four lanes contain the lower partial sums of even-numbered dots, then four contain their upper sums. The same layout repeats for the odd dots. The [new final reduction](packed.asm#L193) loads indices 0, 8, 1, 9 through 7, 15 and interleaves all eight dots at once.

```asm
vpermd        %zmm18, %zmm19, %zmm18
vextracti64x4 $1, %zmm18, %ymm19
vpaddd        %ymm19, %ymm18, %ymm0
vmovdqu       %ymm0, (%r10)
```

Including the index load, that replaces six instructions with four. The complete loop drops from 42 to 40 instructions per eight dots, saving 64 loop instructions at 256 blocks. Dynamic estimates include the surrounding worker. The [256-bit AVX-VNNI](packed.asm#L116) and [AVX2](packed.asm#L45) paths remain available. Upstream [FTLC](packed.asm#L203), [Clang](packed.asm#L240) and [GCC](packed.asm#L293) widen the input and reduce one block at a time at plain `-O3`.

On this CPU the [separate instruction set comparison](results/summary.md#windows-q8-instruction-sets) measured 59.30 ns with the default build, 104.13 ns with [AVX-VNNI](packed.asm#L866) and 137.14 ns with [AVX2](packed.asm#L899). With both widths of VNNI available, [Clang](packed.asm#L948) widened one block into a ZMM register and used `VPMADDWD`. [GCC](packed.asm#L978) used two `VPDPWSSD` instructions on widened halves.

## Sobel

The [difference pass](../../src/arch/differences.h) factors two linear combinations into at most six shared byte differences. Each coefficient must be between −2 and 2. A bound on the sum of absolute weights keeps the signed halfword intermediates in range. The existing [row check](packed.asm#L361) excludes overlapping output and verifies the output cursor.

The [wide path](packed.asm#L513) widens each 32-byte input directly from memory with `VPMOVZXBW`. One `VPSUBW` gives 32 differences. The compiler shares them across both gradients and uses addition to double a term. `VPERMI2W` interleaves 16 pairs at a time, then `VPMOVSXWD` sign extends the results for contiguous 64-byte stores. The second group starts 30 pixels after the first. Two repeated results allow the last load to stay within the halo. This row uses 69 instructions for the two groups, down from 112 in the [AVX2 implementation](packed.asm#L395), excluding dispatch and loop control.

## NGINX escaping

The [expansion pass](../../src/arch/byte_tables.h) recognizes a constant bitmap selecting either a copied byte or a prefix followed by two digit lookups. The [64-byte loop](packed.asm#L806) uses a 1 KiB table. For each input byte, its low six bits select a byte with four membership bits. The high two bits select one of those bits. The repeated bit and digit tables ignore unrelated bits introduced by shifting a word containing two bytes.

The compiler forms three vectors of candidate output bytes, representing 64 triples. Each first byte is the original value or the prefix. `VPERMI2B` selects those bytes and high digits. A masked `VPERMB` inserts the low digits. The keep mask includes the first byte of every triple and the other two only for escaped input. This also handles a triple split across vectors.

```asm
vpmovb2m   %zmm25, %k1
vpcompressb %zmm22, (%rcx) {%k1}
kmovq      %k1, %rax
popcntq    %rax, %rax
addq       %rax, %rcx
```

Each [masked store](packed.asm#L844) writes exactly the number of selected bytes. The pointer advances three times per 64 input bytes. The main loop takes 53 instructions, compared with two 163-instruction iterations of the [scalar table loop](packed.asm#L640). The original latches handle the final 1 to 64 bytes, including 64 on the standard 8 KiB input. Short buffers, overlapping ranges and possible cursor overflow retain the original safeguards.

One trial used a 512 KiB table with a precomputed entry for every pair of bytes. The compact vector loop ran faster on this host. Relative to the release, retaining fallback paths and adding the new controls grew the complete C worker from 64,000 to 65,536 bytes and the C++ worker from 57,856 to 58,880 bytes.

## Feature selection and checks

The [PE startup code](packed.asm#L1) checks AVX-VNNI, AVX-512F, BW, VL and VNNI, OSXSAVE, and XCR0 bits 1, 2, 5, 6 and 7 before enabling the wide paths. Compression additionally needs VBMI, VBMI2 and POPCNT. The [emitter](../../src/arch/x64/codegen.cpp) uses volatile high vector registers within the guarded operations. The compiler declines these paths when other operations could already use that register bank.

The [Windows tests](check_bytes.py) compare generated outputs with Clang at `-O0`, check all 65,536 signed byte pairs and force narrower paths. [Guard pages](escape_bounds.c) surround exact input and output extents. Additional cases exercise [13 row widths](../apple_release/windows.c), [aliasing, arbitrary byte alphabets and six shared differences](wide_edges.c), and [odd spacing and tails](../apple_pair/remainders.c).

The ten original workloads were measured during development. A final rebuild reproduced their executable byte for byte. The other five ran on the new binaries. The [rebuild manifest](results/rebuild.json) records all three digests. Each worker warmed up for three process CPU seconds and completed ten samples of at least two CPU seconds each. Workers ran concurrently without affinity. Frequency, core placement and competing work can affect close timings.

Separate DynamoRIO runs counted instructions on the timed files. The estimate uses the median of three differences between 288 and 32 calls, divided by 256 to remove fixed costs. Windows process cycle units may follow a fixed-rate clock. Use the CPU timings for comparisons on this host.
