# Five Windows x64 byte loops in PR #6

This page records the first Windows implementation. See the [current assembly study](packed.md) and [current measurements](results/summary.md) for subsequent changes.

[All 15 results](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/summary.md) · [AVX2 comparison](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/summary.md#windows-avx2-comparison) · [Raw timings](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/compute.json) · [Instruction traces](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/compute-trace.json) · [Compiler changes](https://github.com/mitgor/ftftlc/compare/v0.2.0...4a99525)

On a Ryzen 9 9950X3D, the largest changes since [FTFTLC 0.2](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) were in Sobel and NGINX hashing. The [C](../../benchmarks/compute/kernels.c) and [C++](../../benchmarks/compute/kernels.cpp) sources, inputs and reference outputs stayed fixed. The passes match arithmetic and memory access patterns in the compiler IR.

| Work per call | 0.2 µs | New µs | 0.2 instructions, approx. | New instructions, approx. | CPU time saved vs faster of Clang and GCC at plain `-O3` |
|---|---:|---:|---:|---:|---:|
| Sobel, both gradients on 62 × 62 pixels | 2.8760 | 0.4220 | 112,444 | 16,035 | 85.5% |
| NGINX hash, 512 HTTP field names | 2.9346 | 1.0912 | 87,988 | 44,407 | 58.4% |
| Q8, 256 signed 32-byte dot products | 0.2354 | 0.1479 | 6,931 | 2,458 | 55.9% |
| NGINX escape, 8 KiB | 2.6677 | 2.2397 | 119,536 | 103,152 | 19.3% |
| SAD, 32 blocks of 16 × 16 bytes | 0.0480 | 0.0474 | 1,485 | 845 | 49.9% |

The 0.2 and new runs were separate. The last column compares workers timed together in the new run. Values are median process CPU time per complete batch. These resident kernels omit network traffic, image decoding and model inference. The SAD median was only 0.26 ns below upstream FTLC in this run. Treat that gap as a tie.

## Compiler flags

At plain `-O3` FTFTLC and FTLC use AVX2 and BMI2 by default. The Clang 23.1.8 and GCC 16.2.0 workers used 128-bit instructions in the Q8 loop. To separate that difference from instruction selection, the [second comparison](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/summary.md#windows-avx2-comparison) rebuilt Clang and GCC with `-O3 -mavx2 -mbmi2` and timed all four again.

With these features enabled, FTFTLC used 85.3% less CPU time on Sobel, 58.6% less on hashing, 23.4% less on Q8 and 19.3% less on escaping than the faster of Clang and GCC. SAD took 47.77 ns against GCC’s 47.99 ns. The gap of 0.46% was smaller than FTFTLC’s 0.56% median absolute deviation. The lower instruction count on SAD did not translate into a clear time advantage.

[Original chart of default and matched feature flags](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/avx2.svg)

## NGINX hash

At `0x140001650` Clang unrolls two bytes. GCC handles one at `0x140001700`. Both do a range check and conditional move for case conversion, then a shift and subtraction for each multiply by 31. Each byte depends on the previous hash.

The [translation pass](../../src/arch/byte_tables.h) evaluates the byte mapping T for all 256 inputs. When every output fits in a byte, the Windows pass can group four updates into one, modulo 2⁶⁴.

```text
h' = h × B⁴ + T[a] × B³ + T[b] × B² + T[c] × B + T[d]
```

Four 256-entry tables store the weighted terms. For integer bases 2 through 255 each term fits in an unsigned 32-bit word because 255⁴ is less than 2³². The x64 loads clear the upper half of the registers before the 64-bit adds. The measured inner loop starts at `0x409f30`. Its four independent lookups feed this sequence in AT&T syntax.

```asm
imulq $0xe1781, %rcx, %rcx
addq  %r11, %rbx
addq  %r12, %r13
addq  %rbx, %r13
addq  %r13, %rcx
addl  $4, %r10d
cmpl  %eax, %r10d
jb    0x409f30
```

Here `0xe1781` is 31⁴. The grouped path needs a simple read-only loop with an unsigned unit-stride index and more than four bytes left. One to four scalar iterations finish a nonempty field, preserving the original values at loop exit. Two adjacent stores of the low and high halves become one `movq` when the index is even and no access intervenes. The C executable grew from 56,320 to 61,952 bytes, including 4 KiB of weights and two 256-byte tables for translation and escaping. Short inputs or cold caches can make that trade worse.

## Q8 dot products

In 0.2 each vector load was followed by a sign comparison and two unpacks. The [lane vectorizer](../../src/ir/vectorize_lanes.cpp) can instead load contiguous halves for a single integer product reduction with no stores in the reduction loop. The [final simplifier](../../src/ir/pipeline.cpp) removes an addition of a full vector of zeroes. Here is the new loop at `0x4011d1`.

```asm
vpmovsxbw (%r9), %ymm0
vpmovsxbw 0x2000(%r9), %ymm1
vpmaddwd  %ymm1, %ymm0, %ymm0
vpmovsxbw 0x10(%r9), %ymm1
vpmovsxbw 0x2010(%r9), %ymm2
vpmaddwd  %ymm2, %ymm1, %ymm1
vpaddd    %ymm1, %ymm0, %ymm0
```

Each operand is sign-extended to 16 bits, including −128. Pairwise products accumulate into 32-bit lanes. Even the worst-case pair of products sums to at most 32,768. A horizontal reduction produces one output word per block. With AVX2 enabled, Clang also uses four widening memory operands and two multiply-adds at `0x140001540`. GCC widens from registers.

### Four results in one store

The [first version](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/avx2-unbatched.json) ([33cd6e2](https://github.com/mitgor/ftftlc/commit/33cd6e2)) still reduced one block at a time. That took 0.201 µs against Clang’s 0.195 µs with AVX2. The [batch pass](../../src/arch/x64/batch.h) now recognizes the horizontal sum and combines four independent accumulators. Here is the end of the Q8 loop at `0x401278`.

```asm
vphaddd      %ymm1, %ymm0, %ymm0
vphaddd      %ymm3, %ymm2, %ymm1
vphaddd      %ymm1, %ymm0, %ymm0
vextracti128 $1, %ymm0, %xmm1
vpaddd       %xmm1, %xmm0, %xmm0
vmovdqu      %xmm0, (%r10)
```

Each 128-bit half now has one partial sum per block. Adding the two halves produces four adjacent outputs without a round trip through integer registers. The pass proves that the input and output ranges are separate and checks the 32-bit block offset for wraparound. It retains the original loop for overlapping buffers and any leftover blocks.

## Sobel

The [shared window analysis](../../src/arch/byte_window.h) accepts pairs of linear combinations of unsigned bytes. It bounds the sum of absolute weights at 128 per expression, so even intermediate magnitudes fit signed 16-bit lanes (128 × 255 = 32,640). The generated loop processes 16 pixels at a time. At `0x409d0a` the first difference uses just three instructions.

```asm
vpmovzxbw  0x1(%rax,%r9), %ymm0
vpmovzxbw -0x1(%rax,%r9), %ymm1
vpsubw    %ymm1, %ymm0, %ymm2
```

Both derivatives reuse corner loads. The loop doubles a difference with `vpsllw`, then interleaves results using `vpunpcklwd` and `vpunpckhwd`. Those unpacks operate within each 128-bit half. Widening with `vpmovsxwd` and storing at byte offsets 0, 64, 32 and 96 restores the original pixel order. The C++ worker grew from 55,808 to 56,832 bytes.

The runtime guard checks the output index for wraparound and checks the destination against every input row including its neighboring bytes. If they overlap, the scalar path preserves the original read/write order. For a disjoint 62-pixel row, vector starts are 1, 17, 33 and 46. Recomputing three pixels avoids a long scalar tail. Pixel 62 still executes the original scalar iteration. No vector reads past the input row.

## Block SAD and NGINX escape

The [x64 backend](../../src/arch/x64/codegen.cpp) folds the second load into `vpsadbw` at `0x4011f0`. The same four-block reduction works here because each 64-bit lane sums at most 64 byte differences. Its upper 32 bits stay zero. This reduces the instruction count while leaving the number of input bytes loaded unchanged. GCC also uses 256-bit memory operands in the AVX2 run. Clang uses 128-bit `vpsadbw` there.

At `0x40a043` the escape loop loads an input byte, indexes a pooled byte predicate and tests the result. The [bitmap transform](../../src/arch/byte_tables.h) requires an immutable table and a boolean test. It leaves the original emission path for percent escapes intact.

## Reproduce

Follow the [Windows build and timing steps](README.md#reproduce). The four processes run concurrently in rotating launch order for each workload. Each gets three CPU seconds to warm up and ten samples of at least two CPU seconds each. Separate DynamoRIO runs estimate instructions from three pairs of batch lengths. Timing excludes instrumentation. See the [CSV](https://github.com/mitgor/ftftlc/blob/bfb3aa2/study/windows/results/native.csv) for wall time, scheduled fraction and median absolute deviation.

[check_bytes.py](check_bytes.py) compares byte-for-byte output against Clang at `-O0` for FTFTLC at `-O2`, `-O3` and `-Os`. It includes the existing edge cases and [7,196 polynomial, 112 window and 64 signed dot-product cases](byte_variants.c) covering seeds, wraparound, factor limits, tails, overlapping buffers and guard bytes. Inspect both sets of timed binaries from PowerShell.

```powershell
$dump = 'llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe'
foreach ($suite in 'standard','avx2') {
    foreach ($lang in 'c','cpp') {
        foreach ($cc in 'ftftlc','ftlc','clang','gcc') {
            & $dump -d --no-show-raw-insn "build/$suite/$lang/$cc.exe" > "build/$suite-$lang-$cc.s"
        }
    }
}
```
