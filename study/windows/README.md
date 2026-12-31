# Native Windows x64 optimizations

[All ten workloads](results/summary.md) · [CPU chart](results/cpu_us.svg) · [Instruction chart](results/instructions.svg) · [Full CSV](results/native.csv) · [Raw Windows samples](results/windows.json) · [Instruction estimates](results/trace.json) · [Apple samples](results/apple.json)

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time in all ten standard workloads. Histogram used **2.224 µs**, 13.7% less time than the faster of GCC and Clang. Gzip used **70.488 µs**, 33.8% less. The standard 1,024-element sort took **4.582 µs**, 4.9% less than GCC. For each of these three tasks, the slowest FTFTLC interval average was below the fastest GCC and Clang interval averages. All comparisons use repeated resident data on one Windows machine.

The four Windows builds used the [same worker](../../benchmarks/native10/worker.c), original kernels and original fixtures. [The Windows compiler revision](https://github.com/mitgor/ftftlc/commit/33ed9bda2142374954912868c0c4b1cfab66e0b0) changes the speed-oriented optimization pipeline. The matchers use IR operations, control flow and data dependencies. They have no source-name, benchmark-dispatch or input-hash checks.

## Windows assembly

The examples use AT&T operand order from the measured PE executable. The virtual addresses below refer to that build. SIMD lowering requires the function's ISA to allow AVX2. The worker at SHA-256 `968d23c3879286ae6286ebbdaffe48fd4162c31739e59faf3d4abfc1b15be3dc` is the FTFTLC binary in the timing and instruction logs. All workers used plain `-O3` without additional tuning flags. The x64 FTLC toolchain requires AVX2 and BMI2. Compiler defaults can target different ISA levels, so the results compare out-of-the-box builds.

### Histogram

The [x64 pass](../../src/arch/x64/histogram.h) recognizes the full ordered pattern of four increments from one packed word. The old loop loaded one word, then copied, shifted and masked the high bytes. GCC extracted bytes from both `%al` and `%ah`. FTFTLC now folds the byte selection into addresses. The first four updates start at `0x409fac`.

```asm
movzbl  (%rdi,%r10,4), %ecx
movzbl  1(%rdi,%r10,4), %eax
movzbl  2(%rdi,%r10,4), %r11d
movzbl  3(%rdi,%r10,4), %ebx
addl    $1, (%rdx,%rcx,4)
addl    $1, (%rdx,%rax,4)
addl    $1, (%rdx,%r11,4)
addl    $1, (%rdx,%rbx,4)
```

The measured loop executed an estimated 36,924 instructions per histogram, versus 57,460 for Clang and 57,463 for GCC. Four words share one loop branch. All bytes of a word are fetched before its first update. The next word is read after those updates, so the scalar ordering survives even when the buffers overlap. This also handles four copies of the same byte correctly. The original loop processes zero to three remaining words. Unlike the Apple pass, this path needs no private counter arrays.

### Gzip

The [byte reduction pass](../../src/arch/x64/byte_reduction.h) breaks the serial dependency in a table-driven checksum. The scalar recurrence uses the previous lookup result to form the next address. The compiler recognizes the state update and its dominating 256-entry initialization. It evaluates a restricted integer expression for every possible byte and checks that XOR of the contributions from its set bits reproduces each entry. Unknown or nonlinear tables retain the original loop.

For a linear update, a byte followed by seven zero bytes has a fixed contribution to the state eight steps later. The compiler precomputes this contribution for each position. The low four bytes of input are XORed with the incoming state. Eight lookups can then proceed independently before combining the results. At `0x40bbc2`, the first two use tables 1,024 bytes apart.

```asm
xorl    (%rdx,%rax), %edi
movzbl  %dil, %r9d
movq    %rdi, %r10
shrl    $8, %r10d
movzbl  %r10b, %r10d
movl    0x413090(,%r9,4), %r9d
xorl    0x412c90(,%r10,4), %r9d
```

The program still initializes its visible scratch table before reading input. The original loop finishes the last one to eight bytes of a nonempty stream. The [bit reversal pass](../../src/ir/prepare_codegen.cpp) also replaces matched mask-and-shift sequences in the Huffman paths with byte lookups, visible at `0x40b4f9` and `0x40c01e`. This trades space for throughput. The Windows worker grew from 67,584 to 77,312 bytes on disk, including the 8 KiB slicing table. FTFTLC executed about 1,411,893 instructions per task versus 2,148,494 for GCC and 2,154,773 for Clang. The timing includes four 4 KiB encodes and four decodes, with compressed bytes and independent decompression checked outside timing.

### Heapsort

The [tree transformation](../../src/arch/selected_load.h) selects code using the **remaining** heap size at the start of each descent. Above 2,304 nodes, two conditional moves select the winning index and value. After the heap shrinks, a branch lets the CPU predict the next child and start the next load early. This heuristic reflects short trials on repeated arrays on the Ryzen. Input order, CPU and repetition all affect the crossover.

Both paths reuse the left index from the bounds check. Once the incoming edges prove it cannot be the maximum unsigned index, the right child is exactly four bytes beyond the left. The right load stays behind its own bounds check. At `0x40a783` the larger path uses the following sequence with local labels.

```asm
leal    1(%rcx), %eax
movl    %ecx, %r11d
movl    (%rdx,%r11,4), %ebx
cmpl    %edi, %eax
jb      both
movq    %rcx, %rax
jmp     selected
both:
movl    4(%rdx,%r11,4), %r11d
cmpl    %r11d, %ebx
cmovbl  %eax, %ecx
cmovbl  %r11d, %ebx
selected:
cmpl    %r10d, %ebx
```

The 1,024-element fixture used about 167,246 instructions versus 197,439 for GCC. At 4,096 elements FTFTLC used 45.212 µs versus 54.042 for Clang and 116.235 for GCC. The [additional inputs](results/summary.md#additional-windows-inputs) use the same timed executables and range from 1,024 through 4,096 elements, the maximum supported by this worker. At 4,096 elements the instruction estimates were 825,546 for FTFTLC, 964,499 for Clang and 961,703 for GCC. GCC and Clang had similar instruction counts here with very different timings. Child selection changes the balance between branch mispredictions and serial data dependencies. These traces cannot isolate either cost.

The extra 1,024-element array differs from the main fixture. FTFTLC led on median CPU time at all six additional sizes. The margins over GCC were only 2.0% at 2,816 elements and 2.7% at 2,817. Both interval ranges overlapped GCC's, so the ranking near this crossover could change on a repeat run. See also the [earlier branch experiment](../cycles/README.md#why-keep-the-two-conditional-moves).

### FIR

The [window pass](../../src/arch/x64/fir.h) uses the [existing sum-of-products matcher](../../src/arch/word_loops.h). It checks the source, coefficient and output ranges before vectorizing. Short arrays, possible 32-bit subscript wrap, overlapping outputs and the final remainder use scalar code. Products and sums retain their low 32 bits. No narrower sample or coefficient range is assumed.

Starting at `0x40a169`, each tap feeds four independent YMM accumulators for 32 consecutive outputs. The memory operands advance four bytes for the next tap. The last multiply can reuse the coefficient register.

```asm
vpbroadcastd (%rcx), %ymm1
vpmulld      (%rdi,%r10,4), %ymm1, %ymm2
vpmulld      0x20(%rdi,%r10,4), %ymm1, %ymm3
vpmulld      0x40(%rdi,%r10,4), %ymm1, %ymm4
vpmulld      0x60(%rdi,%r10,4), %ymm1, %ymm1
```

For the 16-tap workload, FTFTLC took 1.289 µs and approximately 20,996 dynamic instructions, against Clang at 6.304 µs and 174,541 instructions.

### Fluid dynamics

The [shared scatter vectorizer](../../src/arch/scatter_slp.h) follows the branches that select destination addresses for the D2Q9 lattice. It proves separation of the two planes before reusing input values. The collision stage processes four opposing pairs in packed single precision. The x64 pass combines adjacent groups into one eight-lane subtraction when both use the same correction. It then extracts the two halves for the final opposite operations. These instructions begin at `0x40b179`.

```asm
vinserti128 $1, %xmm8, %ymm3, %ymm3
vsubps      %ymm3, %ymm2, %ymm2
vmovdqa     %xmm2, %xmm3
vsubps      %xmm5, %xmm3, %xmm3
vextracti128 $1, %ymm2, %xmm2
vaddps      %xmm5, %xmm2, %xmm2
```

The density reduction, divisions and ordered scatter stores remain scalar. The pass preserves expression order and introduces no reciprocal approximation. Eight steps over 256 cells cost 13.410 µs versus 18.563 µs for FTLC, 20.596 µs for Clang and 19.101 µs for GCC. Eighteen additional flow grids matched the scalar Clang reference byte for byte.

### JSON structural offsets

The [quoted scan pass](../../src/arch/quoted_scan.h) recognizes the quote, escape and position transitions and a private compiler-generated membership table. It returns offsets of structural bytes outside strings. It does not parse a syntax tree.

1. `vpcmpeqb`, `vpor` and `vpmovmskb` classify 32 bytes per block into punctuation, quotes and escapes.
2. Unsigned additions propagate carries past runs of escapes. Opposite start and end parity signals an odd run. A 33rd bit retains the carry at a block boundary. Prefix XOR of the unescaped quotes gives the inside-string mask.
3. `tzcnt` finds the next set bit. Clearing that bit emits offsets in increasing order. The original loop handles tails, overlap and ambiguous escaping outside a quoted string. It resumes before any output for the ambiguous block.

The standard scan took 3.002 µs and approximately 60,053 instructions. GCC took 7.037 µs and 266,234 instructions. The separate grouped and shuffled cases use the same strings in different orders. FTFTLC took 2.115 and 2.114 µs respectively, compared with 6.027 and 5.939 µs for GCC.

### Key-value lookup

The [scaled-address pass](../../src/arch/x64/scaled_access.h) combines nested pointer shifts and proves the selected slot fits 31 bits before widening `2*slot+1`. The two relevant memory operands are `(%rdi,%rcx,8)` and `4(%rdi,%r10,8)`. They fetch a key and its associated value. Probing order, wraparound and the empty-slot check are unchanged. The result needs no extra speculative read.

FTFTLC took 2.049 µs against Clang's 2.351 µs on 2,048 queries. Clang executed slightly fewer instructions, about 72,270 against 72,858. Removing address arithmetic on the dependency chain is a plausible contributor to the time difference. Extra tests with equal numbers of hits and misses show that the advantage over Clang shrank from 11.6% with 256 occupied slots to 0.8% with 896 occupied slots. Treat this last difference as a near tie. These counters do not isolate the cost of individual instructions or branch misses.

## Measurement

Each worker was single-threaded. All four versions of a task ran together, with rotating launch order. After at least three CPU seconds of warm-up, each process contributed ten intervals of at least two CPU seconds each. The report takes the median of the per-call ratios. Each interval checks the accumulated return value. The original runner verifies the complete defined output before and after timing, including independent gzip decompression and the flow tolerance and mass checks.

The [counter protocol](../../benchmarks/native10/README.md#counters-and-comparability) distinguishes user plus kernel CPU time from elapsed time. Windows build 26300 reports process cycle units via QueryProcessCycleTime. These can follow a fixed-rate clock. We leave Windows CPI blank. Separate DynamoRIO runs estimate instructions on the same SHA-256-checked binaries by subtracting totals for 32 calls from totals for 288, dividing by 256 and taking the median of three pairs. Apple uses process counters. There is no frequency or core-affinity lock. CPU time includes on-core stalls. Wall time also includes descheduling. The Mac had substantial concurrent load. Use the CSV for scheduling share, performance-core share and median absolute deviation.

All results apply to these resident inputs, repeated in batches. The Windows compilers were FTFTLC, FTLC 0.5.9, LLVM-MinGW Clang 23.1.8 and w64devkit GCC 16.2.0. On the M4 Max they were FTFTLC, FTLC 0.5.9, Apple Clang 21.0.0 and GNU GCC 16.2.0. The [Apple Silicon study](../apple_probe/README.md) reran all ten tasks after the lookup and decimal changes. All 27 source and fixture hashes match across hosts. FTFTLC led all ten standard M4 Max tasks by median CPU time, cycles and retired instructions. Its scheduled share ranged from 57.7% to 97.6% of one core. Over 89.8% of its measured instructions ran on performance cores in every task. The Windows measurements in this report are from [PR #2](https://github.com/mitgor/ftftlc/pull/2).

## Reproduce

Use the [native toolchain setup](../../benchmarks/native10/reproduce.md) and Python with assertions enabled. Keep LF source endings on both hosts. Run in scratch checkouts. The commands below use the original timing harness with a four-compiler list. They do not require a previous driver.

### macOS

```sh
sh build-macos.sh -O3 study/windows/verify.c -o build/verify
./build/verify
python3 study/prepare.py
python3 benchmarks/native10/fixtures.py
python3 study/cycles/measure.py --labels ftftlc ftlc clang gcc --names lookup decimal heapsort structural gzip fir fluid histogram composite varints --out apple-probe
```

### Windows

Use the same generated `build/codec.c` and `build/native10/fixtures` as on macOS. Put the pinned upstream bootstrap at `ftlc.exe` in the scratch checkout and unpack the exact toolchains in the paths described above. The existing controller expects the new driver at the checkout root.

```powershell
./build-windows.ps1 -Bootstrap ./ftlc.exe -Compile @('-O3','study/windows/verify.c','-o','build/verify.exe')
./build/verify.exe
Copy-Item build/ftftlc.exe ./ftftlc.exe
python study/cycles/measure.py --labels ftftlc ftlc clang gcc --names heapsort fir fluid structural lookup decimal histogram gzip composite varints
python study/cycles/sensitivity.py
./benchmarks/native10/count.ps1
python study/cycles/trace_windows.py
python study/windows/probes.py
python study/windows/heap_trace.py
llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe -d --no-show-raw-insn build/cycles/ftftlc.exe
```

The [regression test](verify.c) covers heap lengths around the cutoff, overlapping FIR buffers, partial vectors, escape sequences that cross chunk boundaries, in-place JSON scans, collision chains, overlapping histograms, all 65,536 low-halfword reversals, a second checksum polynomial and a nonlinear table. For the extra flow comparison follow the [earlier check instructions](../cycles/README.md#reproduce) with a separate control driver.

### Offline report

Copy the Mac's `build/cycles/apple-probe.json` into `study/windows/results/apple.json`. Copy the Windows files `windows.json`, `trace.json`, `windows-extra.json`, `probes.json` and `heap-trace.json` from `build/cycles` into that same results directory. Run `python3 study/windows/publish.py --write` to regenerate the charts, tables, CSV and both root tables. Without `--write` the script verifies them offline.
