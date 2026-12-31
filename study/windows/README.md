# Native Windows x64 optimizations

[All ten workloads](results/summary.md) · [CPU chart](results/cpu_us.svg) · [Instruction chart](results/instructions.svg) · [Full CSV](results/native.csv) · [Raw Windows samples](results/windows.json) · [Instruction estimates](results/trace.json) · [Apple samples](results/apple.json)

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time in eight of the ten tests. Its largest margin over the faster of GCC and Clang was on FIR, at 79.5% less time. GCC led on gzip. Clang led on histogram at 2.561 µs, just ahead of GCC at 2.567 µs. FTFTLC took 3.049 µs.

The four builds used the [same worker](../../benchmarks/native10/worker.c), original kernels and original fixtures. [The compiler revision](https://github.com/mitgor/ftftlc/commit/4640dd513c03bb17d7cd26a17894e5864e67875f) changes the speed-oriented optimization pipeline. The matchers use IR operations, control flow and data dependencies. They have no source-name, benchmark-dispatch or input-hash checks.

## Windows assembly

The examples use AT&T operand order from the measured PE executable. The virtual addresses below refer to that build. SIMD lowering requires the function's ISA to allow AVX2. All workers used plain `-O3` without additional tuning flags. The x64 FTLC toolchain requires AVX2 and BMI2. Compiler defaults can target different ISA levels, so the results compare out-of-the-box builds.

### Heapsort

The [tree transformation](../../src/arch/x64/selected_load.h) recognizes a binary descent whose children have indices `2*i+1` and `2*i+2` and whose limit shrinks. It duplicates only a small region with one entry and verified exits. The dispatch checks the initial extent once per descent. It retains the two conditional moves for inputs over 2,816 nodes. This cutoff is a tuning heuristic for the tested workloads and CPU. A sweep on repeated, randomly populated heaps favored the branch at 1,537 and 2,560 nodes and the conditional moves at 3,072 and 4,096. The crossover varied with input order. The extra rows on each side of the final cutoff show the limits of this heuristic. At 2,816 elements FTFTLC took 40.584 µs, versus 23.166 µs for GCC. At 2,817 elements FTFTLC took 37.711 µs, versus 23.231 µs for GCC. The heap comparison depends strongly on size and input order.

For smaller heaps, the loop carries the left index from the preceding bounds check. It loads the left child once and reads the right child only when present. A missing right child goes to the same block as a left win. The selected index and value travel together. The standard fixture fits this path. These instructions begin at `0x40a6c3`, with local labels for branch targets.

```asm
leal    1(%rcx), %eax
movl    %ecx, %r11d
movl    (%rdx,%r11,4), %r11d
cmpl    %edi, %eax
jae     left
movl    %eax, %ebx
movl    (%rdx,%rbx,4), %ebx
cmpl    %ebx, %r11d
jb      right
```

For 1,024 elements FTFTLC took **4.628 µs** and about **175,864 instructions**. GCC took **4.794 µs** and about **197,439 instructions**. All ten FTFTLC interval averages were below all ten GCC averages. The gap was 3.45% in this run. Repeating the same array can help branch prediction. A second array with 1,024 elements took 4.655 µs versus GCC's 4.822 µs. At 4,096 elements the branchless path took 58.423 µs, behind Clang at 53.945 µs and ahead of GCC at 114.286 µs. [Earlier measurements](../cycles/README.md#why-keep-the-two-conditional-moves) explain the risk of always using the branch.

### FIR

The [window pass](../../src/arch/x64/fir.h) uses the [existing sum-of-products matcher](../../src/arch/word_loops.h). It checks the source, coefficient and output ranges before vectorizing. Short arrays, possible 32-bit subscript wrap, overlapping outputs and the final remainder use scalar code. Products and sums retain their low 32 bits. No narrower sample or coefficient range is assumed.

Starting at `0x40a099`, each tap feeds four independent YMM accumulators for 32 consecutive outputs. The memory operands advance four bytes for the next tap. The last multiply can reuse the coefficient register.

```asm
vpbroadcastd (%rcx), %ymm1
vpmulld      (%rdi,%r10,4), %ymm1, %ymm2
vpmulld      0x20(%rdi,%r10,4), %ymm1, %ymm3
vpmulld      0x40(%rdi,%r10,4), %ymm1, %ymm4
vpmulld      0x60(%rdi,%r10,4), %ymm1, %ymm1
```

For the 16-tap workload, FTFTLC took 1.294 µs and approximately 20,997 dynamic instructions, against Clang at 6.321 µs and 174,541 instructions.

### Fluid dynamics

The [shared scatter vectorizer](../../src/arch/scatter_slp.h) follows the branches that select destination addresses for the D2Q9 lattice. It proves separation of the two planes before reusing input values. The collision stage processes four opposing pairs in packed single precision. The x64 pass combines adjacent groups into one eight-lane subtraction when both use the same correction. It then extracts the two halves for the final opposite operations. These instructions begin at `0x40b079`.

```asm
vinserti128 $1, %xmm8, %ymm3, %ymm3
vsubps      %ymm3, %ymm2, %ymm2
vmovdqa     %xmm2, %xmm3
vsubps      %xmm5, %xmm3, %xmm3
vextracti128 $1, %ymm2, %xmm2
vaddps      %xmm5, %xmm2, %xmm2
```

The density reduction, divisions and ordered scatter stores remain scalar. The pass preserves expression order and introduces no reciprocal approximation. Eight steps over 256 cells cost 13.425 µs versus 18.513 µs for FTLC, 20.650 µs for Clang and 19.203 µs for GCC. Eighteen additional flow grids matched the scalar Clang reference byte for byte.

### JSON structural offsets

The [quoted scan pass](../../src/arch/x64/quoted_scan.h) recognizes the quote, escape and position transitions and a private compiler-generated membership table. It returns offsets of structural bytes outside strings. It does not parse a syntax tree.

1. `vpcmpeqb`, `vpor` and `vpmovmskb` classify 32 bytes per block into punctuation, quotes and escapes.
2. Unsigned additions propagate carries past runs of escapes. Opposite start and end parity signals an odd run. A 33rd bit retains the carry at a block boundary. Prefix XOR of the unescaped quotes gives the inside-string mask.
3. `tzcnt` finds the next set bit. Clearing that bit emits offsets in increasing order. The original loop handles tails, overlap and ambiguous escaping outside a quoted string. It resumes before any output for the ambiguous block.

The standard scan took 3.003 µs and approximately 60,057 instructions. GCC took 7.064 µs and 266,234 instructions. The separate grouped and shuffled cases use the same strings in different orders. FTFTLC took 2.107 and 2.111 µs respectively, compared with 6.000 and 5.905 µs for GCC.

### Key-value lookup

The [scaled-address pass](../../src/arch/x64/scaled_access.h) combines nested pointer shifts and proves the selected slot fits 31 bits before widening `2*slot+1`. The two relevant memory operands are `(%rdi,%rcx,8)` and `4(%rdi,%r10,8)`. They fetch a key and its associated value. Probing order, wraparound and the empty-slot check are unchanged. The result needs no extra speculative read.

FTFTLC took 2.047 µs against Clang's 2.353 µs on 2,048 queries. Clang executed slightly fewer instructions, about 72,270 against 72,858. Removing address arithmetic on the dependency chain is a plausible contributor to the time difference. Extra tests with equal numbers of hits and misses show that the advantage over Clang shrank from 11.6% with 256 occupied slots to 0.5% with 896 occupied slots. These counters do not isolate the cost of individual instructions or branch misses.

## Measurement

Each worker was single-threaded. All four versions of a task ran together, with rotating launch order. After at least three CPU seconds of warm-up, each process contributed ten intervals of at least two CPU seconds each. The report takes the median of the per-call ratios. Each interval checks the accumulated return value. The original runner verifies the complete defined output before and after timing, including independent gzip decompression and the flow tolerance and mass checks.

The [counter protocol](../../benchmarks/native10/README.md#counters-and-comparability) distinguishes user plus kernel CPU time from elapsed time. Windows build 26300 reports process cycle units via QueryProcessCycleTime. These can follow a fixed-rate clock. We leave Windows CPI blank. Separate DynamoRIO runs estimate instructions on the same SHA-256-checked binaries by subtracting totals for 32 calls from totals for 288, dividing by 256 and taking the median of three pairs. Apple uses process counters. There is no frequency or core-affinity lock. CPU time includes on-core stalls. Wall time also includes descheduling. The Mac had substantial concurrent load. Use the CSV for scheduling share, performance-core share and median absolute deviation.

All results apply to these resident inputs, repeated in batches. The Windows compilers were FTFTLC, FTLC 0.5.9, LLVM-MinGW Clang 23.1.8 and w64devkit GCC 16.2.0. On the M4 Max they were FTFTLC, FTLC 0.5.9, Apple Clang 21.0.0 and GNU GCC 16.2.0. FTFTLC led seven M4 Max rows by median CPU time. Across those ten tasks, the FTFTLC worker received between 21.9% and 43.1% of one core. At least 94% of its measured instructions ran on performance cores in each task. The Apple worker rebuilt byte for byte identically to the previous revision.

## Reproduce

Use the [native toolchain setup](../../benchmarks/native10/reproduce.md) and Python with assertions enabled. Keep LF source endings on both hosts. Run in scratch checkouts. The commands below use the original timing harness with a four-compiler list. They do not require a previous driver.

### macOS

```sh
sh build-macos.sh -O3 study/windows/verify.c -o build/verify
./build/verify
python3 study/prepare.py
python3 benchmarks/native10/fixtures.py
python3 study/cycles/measure.py --labels ftftlc ftlc clang gcc --out apple-current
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
llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe -d --no-show-raw-insn build/cycles/ftftlc.exe
```

The [regression test](verify.c) covers heap lengths around the cutoff, overlapping FIR buffers, partial vectors, escape sequences that cross chunk boundaries, in-place JSON scans and collision chains. For the extra flow comparison follow the [earlier check instructions](../cycles/README.md#reproduce) with a separate control driver.

### Offline report

Copy the Mac's `build/cycles/apple-current.json` into `study/windows/results/apple.json`. Copy the Windows files `windows.json`, `trace.json`, `windows-extra.json` and `probes.json` from `build/cycles` into that same results directory. Run `python3 study/windows/publish.py --write` to regenerate the charts, tables, CSV and root Windows table. Without `--write` the script verifies them offline.
