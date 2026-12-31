# Apple ARM64 hot loops at -O3, first tuning run

These listings describe [the first tuned compiler](https://github.com/mitgor/ftftlc/commit/c13fd53). See the [subsequent Q8 and SAD analysis](blocks.md) for the latest run.

**FTFTLC led Apple Clang 21 and GCC 16.2 on all five median CPU times and cycle counts** in this M4 Max run. The largest gain came from processing eight Sobel pixels together. For NGINX the biggest change came from simplifying the per-byte work in the header hash.

| One call | Previous FTFTLC (µs) | FTFTLC (µs) | Clang (µs) | GCC (µs) | CPU time saved vs faster rival |
|---|---:|---:|---:|---:|---:|
| OpenCV Sobel | 4.3319 | **1.2176** | 4.1251 | 4.0127 | 69.7% |
| NGINX header hash | 3.9146 | **2.9090** | 3.3919 | 3.6945 | 14.2% |
| NGINX URI escape | 3.8961 | **3.8034** | 4.1812 | 4.5047 | 9.0% |
| llama.cpp Q8 | 0.1241 | **0.1137** | 0.1183 | 0.1172 | 3.0% |
| FFmpeg block SAD | 0.1280 | **0.1291** | 0.2683 | 0.1353 | 4.6% |

[All medians, cycles and variability](results/tuned.md) · [Raw samples, source and binary hashes](results/tuned.json) · [Workloads and protocol](README.md#what-runs)

Each median covers ten samples of at least two CPU seconds after warm-up. Each build ran the same C and C++ sources with the same fixtures, and all 25 outputs matched the references exactly. The comparison uses process CPU time per call on resident data. The workers ran concurrently. Core placement and clocks varied. Q8 and SAD have small leads, with median absolute deviations of 0.9–1.4% and 1.9–2.5% respectively across the three competitors. These results describe one machine and these kernels. End-to-end application performance and other Apple chips remain unmeasured.

## Reading the disassembly

The [FTFTLC](results/asm/ftftlc.asm), [previous FTFTLC](results/asm/previous.asm), [Apple Clang](results/asm/clang.asm) and [GCC](results/asm/gcc.asm) listings come directly from `otool -tvV` on the measured executables. Each section retains the original addresses and identifies the worker and line range. FTFTLC inlined Q8 and SAD into the dispatcher. The other two compilers emitted separate functions. The counters cover a full call including amortized dispatch. The loop analysis below uses static disassembly, with no per-instruction time attribution.

## OpenCV Sobel

[GCC](results/asm/gcc.asm#L26) emits a 24-instruction scalar pixel loop with eight byte loads and two word stores. [Previous FTFTLC](results/asm/previous.asm#L23) also worked one pixel at a time. [Clang](results/asm/clang.asm#L23) emits overlap checks, a four-pixel NEON path and scalar code. Its vector path widens to 32-bit lanes early and issues eight individual stores for four pairs of derivatives. The counters alone cannot tell which path Clang took.

The [new pass](../../src/arch/a64/byte_windows.h) recognizes two interleaved results computed from linear combinations of unsigned bytes. It bounds the sum of absolute coefficients at 128, so each intermediate magnitude is at most 32,640. The [generated loop](results/asm/ftftlc.asm#L160) loads exactly eight bytes at each offset, computes in halfwords, interleaves the two derivatives and sign-extends at the stores.

```asm
zip1.8h   v17, v18, v16
sshll.4s  v19, v17, #0x0
str       q19, [x14], #0x40
sshll2.4s v17, v17, #0x0
zip2.8h   v16, v18, v16
sshll.4s  v18, v16, #0x0
stp       q17, q18, [x4]
sshll2.4s v16, v16, #0x0
str       q16, [x4, #0x20]
```

Per row the guard checks the output index for wrap and compares the output span against each input span, including neighboring pixels. On disjoint data seven vector iterations cover 56 interior pixels and the original loop handles the last six. On overlap the original loop handles the entire row. Instruction count fell from 100,775 to 30,922 per image.

## NGINX header hash

[Clang](results/asm/clang.asm#L374) uses a post-indexed byte load, `SUB / ORR / CMP / CSEL` for ASCII case folding and `LSL / SUB / ADD` for the base-31 recurrence. [GCC](results/asm/gcc.asm#L149) uses a similar sequence, then moves the hash through SIMD registers to pack the halves. [Previous FTFTLC](results/asm/previous.asm#L147) already used `MADD`, but still spent four instructions on case folding and split the result into two stores.

The [byte table pass](../../src/arch/a64/byte_tables.h) evaluates a constant range translation for every possible unsigned byte. It only creates a 256-byte lookup if every mapped value fits. The multiply and add retain the original arithmetic and order. The [new inner loop](results/asm/ftftlc.asm#L337) takes six instructions per byte.

```asm
ldrb w8, [x0, w13, uxtw]
ldrb w8, [x9, w8, uxtw]
madd x14, x14, x10, x8
add  w13, w13, #0x1
cmp  w13, w11
b.lo 0x100004c64
```

The low and high stores become one `STR X14` when the low index is even, the next index cannot wrap and no intervening access can observe the split. This relies on little-endian layout. The batch of 512 names fell from 68,074 to 47,613 instructions.

## NGINX URI escape

[Clang](results/asm/clang.asm#L425) shifts the byte to index a word, loads the word, shifts again and uses `TBZ`. [GCC](results/asm/gcc.asm#L204) extracts the word index with `UBFX`, forms a variable mask and branches on `TST`. [Previous FTFTLC](results/asm/previous.asm#L194) also computed the mask at run time.

For an immutable bitmap and a boolean membership branch, FTFTLC expands the 32-byte bitmap into a pooled 256-byte predicate. The [new test](results/asm/ftftlc.asm#L372) is three instructions including the input load.

```asm
ldrb w8, [x0, w14, uxtw]
ldrb w7, [x10, w8, uxtw]
cbnz w7, 0x100004d1c
```

The escape path retains the two hex lookups and all three output bytes. The change removes about four instructions per input byte, reducing the total from 123,511 to 90,740. Time improved only 2.4% over the previous fork. The branch and variable-length stores remain, and the extra table load depends on the input load.

## Q8 and block SAD

For Q8, [Clang](results/asm/clang.asm#L1) stores directly with `ST1.S` and [GCC](results/asm/gcc.asm#L1) with `STR S28`. [Previous FTFTLC](results/asm/previous.asm#L1) used `ADDV / FMOV / STR` per result. [FTFTLC now](results/asm/ftftlc.asm#L57) keeps four independent dot products in SIMD registers and reduces all four with three pairwise adds.

```asm
addp.4s v16, v16, v17
addp.4s v17, v18, v19
addp.4s v16, v16, v17
str     q16, [x13]
```

Two groups share one loop branch. The guard checks both input planes against the output and checks the byte index for overflow. Short, overlapping and remaining blocks use the original loop. This cut instructions from 3,599 to 1,742. Cycles fell more modestly from 380 to 353.

For SAD, [Clang](results/asm/clang.asm#L235) widens the differences for reduction. [GCC](results/asm/gcc.asm#L71) and [FTFTLC](results/asm/ftftlc.asm#L241) use `UABD` and `UDOT` with ones. GCC retired fewer instructions (2,005 vs 2,128), while FTFTLC took fewer cycles (397 vs 424). The FTFTLC loop is identical to the [earlier loop](results/asm/previous.asm#L73). Its 0.8% time increase against that control is within sample variability.

## Reproduction and safeguards

The new passes run at `-O3` in the Apple ARM64 build. They match IR operations and addresses, independent of kernel names. [C](edges.c) and [C++](edges.cpp) regression tests compare byte streams against unoptimized Clang, including overlapping buffers, short blocks, unaligned data, high contrast, out-of-range coefficients, mutable bits and translations wider than a byte.

The control is the FTFTLC build from the [first study](results/apple.json). Run these commands in a checkout of `c13fd53` to reproduce this historical comparison. The rebuilt control matched the measured compiler SHA-256 on the test host.

```sh
sh build-macos.sh
sh benchmarks/compute/check-macos.sh
control=$(mktemp -d "$PWD/build/control.XXXXXX")
cp -R src build.sh checksums.txt "$control/"
mkdir "$control/build"
cp build/ftlc-a64-macos "$control/build/"
(
    cd "$control" || exit 1
    sed -i '' -e '/byte_windows.h/d' -e '/byte_tables.h/d' \
        -e '/Backend::ByteWindows::lower(f)/d' -e '/Backend::ByteTables::lower(m, f)/d' src/ir/pipeline.cpp
    rm src/arch/a64/byte_windows.h src/arch/a64/byte_tables.h
    sh build.sh
)
python3 benchmarks/compute/bench.py --previous "$control/build/ftftlc"
python3 benchmarks/compute/summary.py build/compute/run.json
for label in ftftlc previous clang gcc; do
    for lang in c cpp; do
        otool -tvV "build/compute/$lang/$label" > "build/compute/$label.$lang.s"
    done
done
```
