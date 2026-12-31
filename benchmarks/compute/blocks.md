# Apple ARM64 block reductions

[Final measurements](results/blocks.md) · [Raw samples](results/blocks.json) · [Paired-store trial](results/paired.md) · [Trial samples](results/paired.json) · [Previous compiler study](assembly.md) · [Standard native suite](../README.md#standard-native-suite)

The [final Q8 and SAD machine code](results/asm/blocks.asm) was extracted from the measured binaries with `otool -tvV`. The control, Clang and GCC disassembly excerpts linked below matched the corresponding instructions in the final run. Both Q8 and SAD read 16 KiB per call from the same resident byte planes. Q8 produces 256 signed dot products and SAD produces 32 unsigned differences summed over 256 bytes each. The two reductions have different bottlenecks. Q8 already uses a short dot chain per block. SAD had sixteen dependent dot instructions before it could store a single result.

## Q8 scheduling

This section documents the paired-store build. The [subsequent P-core study](../apple/q8/README.md) retains the 16-block group and issues each vector store as soon as four dot products are ready.

[Apple Clang](results/asm/clang.asm#L1) and [GCC](results/asm/gcc.asm#L1) both process one 32-byte block at a time with an `LDP` for one plane and two `LDR` instructions for the other. Two `SDOT` operations feed `ADDV`, followed by a single-lane store. The [previous FTFTLC](results/asm/ftftlc.asm#L1) already used paired loads on both planes and three `ADDP` operations to finish four sums. It still performed two separate vector stores for every eight blocks. The entry guard masked pointer tags and compared both input spans to the output, even for separately allocated global arrays.

The [updated pass](../../src/arch/a64/byte_windows.h) computes a maximum safe block count for distinct global objects from the input size, second-plane offset, stride and output size. The count proves the input subscript cannot wrap and both reads stay within one object distinct from the output. Other pointers retain the full range checks. Short, overlapping or leftover blocks use the original loop. This allows adjacent 128-bit results to wait for a single paired store.

The [first trial](results/asm/paired.asm#L63) ended each eight-block iteration with the following sequence.

```asm
addp.4s v17, v17, v18
stp     q16, q17, [x13]
add     x10, x10, #0x100
add     x12, x12, #0x100
add     x13, x13, #0x20
cmp     x13, x11
b.ne    0x1000011ec
```

Instructions fell from 1,742 to 1,689. Median time was 125.6 ns against 124.9 ns for the previous compiler, a difference smaller than the 1.69% median absolute deviation. The unchanged input traffic and similar cycles (367 vs 366) limit how much can be inferred from the instruction savings.

The [final pass](results/asm/blocks.asm#L1) also checks for a dominating unsigned length comparison. In the Q8 worker the original `n <= 256` guard proves the global capacity, so the fast path only needs a minimum count. For short dot products on distinct arrays with capacity for at least 16 blocks, a loop iteration produces 16 outputs. Two paired stores write 64 bytes. Unknown pointers retain the eight-block threshold. Counts from 8 through 15 on large static buffers now use the original block loop, a potential tradeoff for small calls.

```asm
stp q16, q17, [x13]
stp q18, q19, [x13, #0x20]
add x10, x10, #0x200
add x12, x12, #0x200
add x13, x13, #0x40
cmp x13, x11
b.ne 0x1000011e4
```

On the final run all five Q8 workers retired zero instructions on performance cores. In that run FTFTLC reduced instructions from 1,756 to 1,620 and cycles from 577 to 566 compared with the matched control. It used 2.6% less CPU time than that control and 17.4% less than GCC. The earlier, mostly performance-core run showed only a 2.5% lead over GCC with the first trial. The larger lead cannot be attributed entirely to the last change in scheduling.

## Block SAD scheduling

[Clang](results/asm/clang.asm#L235) widens byte differences and combines the wider vectors. [GCC](results/asm/gcc.asm#L71) uses `UABD` and an unsigned dot product with a vector of ones, accumulating all sixteen chunks into `v27`. [Previous FTFTLC](results/asm/ftftlc.asm#L241) used a similar chain through `v17`, then `ADDV`, `FMOV` and a word store.

The [paired version](results/asm/paired.asm#L110) keeps neighboring loads together on both planes and alternates the dot instructions between two accumulators. Each chain contains eight dot products. Adding the two partial sums preserves the result modulo 2³². A final tree of three `ADDP` instructions produces four block sums in order for one vector store.

```asm
ldp      q22, q23, [x10]
ldp      q24, q25, [x12]
uabd.16b v22, v22, v24
udot.4s  v17, v22, v16
uabd.16b v22, v23, v25
udot.4s  v21, v22, v16
```

This reduced instructions from 2,127 to 1,722 and median cycles from 386 to 362 in the first sustained trial. The trial took 6.4% less CPU time than the previous fork and 12.6% less than GCC. Alternating between four blocks after every 16 bytes broke up the paired loads in exploratory builds. Widening into halfwords with `UABAL` and `UABAL2` also took more cycles in short tests. Neither schedule was retained. The tradeoff for processing four blocks together is a larger loop body and a separate fallback. The [final SAD loop](results/asm/blocks.asm#L133) also reuses the upper bound established by the original kernel.

All five SAD workers retired more than 90% of instructions on efficiency cores in the final run. FTFTLC took 305.9 ns per call, compared with 408.4 ns for the previous compiler, 390.6 ns for GCC and 663.3 ns for Clang. That is a 25.1% reduction against the previous fork and a 21.7% reduction against the faster rival. The gain over the control appeared in both runs, with different magnitudes.

## Reproduce

The control is [c13fd53](https://github.com/mitgor/ftftlc/commit/c13fd532fd427a6f0800f95fa899fc8d70b8da92), the compiler from the preceding study. The [initial trial](https://github.com/mitgor/ftftlc/commit/9dbee5de1aba8bc174fb12eaeb8b2256040f65f5) also incorporated the radix and lookup changes from main. All five compilers used `-O3` on identical sources and fixtures. Each measurement includes dispatch and batch overhead. The controller checks every output before and after timing. The [protocol](README.md#reproduce) gives the compiler requirements, hardware counters and sample durations.

```sh
sh build-macos.sh
sh benchmarks/compute/check-macos.sh
git worktree add --detach build/q8-control c13fd53
(cd build/q8-control && sh build-macos.sh)
python3 benchmarks/compute/bench.py --previous build/q8-control/build/ftftlc
python3 benchmarks/compute/summary.py build/compute/run.json
for label in ftftlc previous clang gcc; do
    for lang in c cpp; do
        otool -tvV "build/compute/$lang/$label" > "build/compute/$label.$lang.s"
    done
done
```

The [C checks](edges.c) compare all 0–32 SAD block counts, maximum differences, unaligned data, overwrites of future blocks in either plane and bytes beyond the output. [C++ checks](edges.cpp) cover 0–256 Q8 blocks and four input offsets within the input buffer. Both compare complete byte streams against unoptimized Clang with DotProd enabled and disabled.

## Interpreting repeated measurements

The two runs use the same [C](kernels.c) and [C++](kernels.cpp) source files, fixtures, reference hashes, flags and compiler control. The workers share the host with other processes. Scheduling and the mix of performance and efficiency cores can move absolute times substantially between runs. Compare times against the competitors and the control within each row. Neither the ten adjacent samples nor the medians establish a guaranteed speedup on other hardware.
