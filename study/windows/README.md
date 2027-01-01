# Native Windows x64 optimizations

[Results](results/summary.md) · [CPU chart](results/cpu_us.svg) · [Instruction chart](results/instructions.svg) · [CSV](results/native.csv) · [Windows samples](results/windows.json) · [Instruction estimates](results/trace.json) · [Apple measurements](../apple_extended/README.md)

The [current assembly study](packed.md) shows how the compiler keeps Q8 constants in registers, schedules widening loads before the Sobel differences and packs three escape controls into one selector byte. The [PR #15 baseline](https://github.com/mitgor/ftftlc/blob/3d0c618/study/windows/packed.md) documents the previous code. The [AVX2 study](simd.md) describes the fallback used on processors without AVX-VNNI. The [original study](bytes.md) covers header hashing and block SAD.

All 15 Windows rows were measured again at plain `-O3` on a Ryzen 9 9950X3D. A [separate comparison with PR #15](results/summary.md#windows-byte-loops-before-and-after) covers all five tasks in the two changed executables. PR #15 and the current compiler emit the same [ten-task worker](../../benchmarks/native10/worker.c). The [final smoke test](results/rebuild.json) verified the hashes of all three FTFTLC workers. Its short samples are excluded from the timing tables.

FTFTLC and FTLC require AVX2 and BMI2. The [Zen 5 comparison](results/summary.md#windows-zen-5-comparison) enables `-march=znver5` for Clang and GCC and adds FTFTLC with the wide paths disabled. The [AVX2 comparison](results/summary.md#windows-avx2-comparison) also runs all five byte workloads with AVX2 and BMI2 enabled for Clang and GCC. The [Q8 comparison](results/summary.md#windows-q8-instruction-sets) enables AVX-VNNI and AVX-512 VNNI for both compilers and measures all three FTFTLC paths. The older lookup and decimal control and input sensitivity runs below are from [0.2](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results).

## What changed in 0.2

On a Ryzen 9 9950X3D, FTFTLC 0.2 had the lowest median process CPU time on each of the ten original inputs. Decimal took **1.901 µs** per 2,048 values, 61.8% less time than Clang and 66.6% less than GCC. Lookup took **1.999 µs** per 2,048 queries, 15.3% less time than Clang and 20.8% less than GCC. Heapsort was close at 4.592 µs versus GCC's 4.820 µs. Small margins can change with scheduling and frequency.

All four compilers built the [same worker](../../benchmarks/native10/worker.c) at plain `-O3`. All 27 source and input digests match the preceding run. The two ten-task FTFTLC executables compared for 0.2 each occupy 77,312 bytes on disk. The new worker SHA-256 is `df606992d8513395eead47d74e9ead4e07c5c6629e432edee666da4f7c45d0a7`. The two x64 FTLC compilers require AVX2 and BMI2. Compiler defaults can target different ISA levels.

The [x64 changes](https://github.com/mitgor/ftftlc/compare/f771bcd...de6325c) recognize control flow, types, addresses and data dependencies. These passes run on speed-optimized Windows builds. Source names, benchmark dispatch numbers and fixture hashes play no role in the optimizer.

### Decimal conversion

The [shared radix pass](../../src/arch/radix.h) uses the [byte stream matcher](../../src/arch/byte_fields.h) from the Apple work. One length test covers up to ten bytes. A delimiter branches out before the next load, writes the completed field and resets the accumulator. An unterminated partial field carries into the next group. Short inputs and the tail use the scalar loop.

For radix ten the Windows backend computes the bias **after** adding the byte to the product. That makes −48 the displacement of the second `lea`. Both address calculations execute as 32-bit arithmetic with the original wraparound. Here is a digit from the measured executable in AT&T order.

```asm
movzbl  (%rdi,%r9), %eax
cmpl    $0x2c, %eax
je      delimiter
leal    (%rcx,%rcx,4), %ecx
leal    -0x30(%rax,%rcx,2), %ecx
```

The first `lea` computes five times the old value. The second doubles that, adds the byte and subtracts ASCII zero. On ARM64 the pass still adjusts the byte independently so the accumulator can use a multiply-add. The [variant check](check_probes.py) compares bases 7, 12, 17 and 36 and three table sizes against scalar Clang at three FTFTLC optimization levels.

### Key-value lookup

The [x64 emitter](../../src/arch/x64/codegen.cpp) can now omit a separate zero extension when the defining operation is known to clear the high half and every use folds into a scaled address with an argument base and an eight-byte stride. The following instructions at `0x40afd2` use the slot as an eight-byte index. The adjacent payload is four bytes beyond the key.

```asm
imull   $0x9e3779b1, %r9d, %r10d
shrl    $22, %r10d
movl    (%rdi,%r10,8), %ecx
cmpl    %r9d, %ecx
je      payload
testl   %ecx, %ecx
jne     retry
payload:
movl    4(%rdi,%r10,8), %r9d
```

The [probe pass](../../src/arch/x64/scaled_access.h) tests equality first only when the two comparisons are private and their exits select the same value. A nonzero mismatch enters a group of three retries away from the straight-line payload path. Each retry increments and masks the slot and tests the loaded word before any subsequent load. Even a long collision chain can wrap without reading beyond the table. The transform requires a small loop with one carried index, one load and one selected exit value.

The [extra inputs](results/summary.md#additional-windows-inputs) vary occupancy and use equally many hits and misses. At 25% occupancy, FTFTLC used 0.826 µs and Clang used 0.969 µs. At 87.5%, they took 8.561 and 10.011 µs respectively. These measurements reflect repeated resident queries. Branch history and cache behavior can differ on a live request stream. The traces count executed instructions and cannot attribute time to specific branch misses.

### Why the stride matters

An experimental build also removed zero extensions from four-byte array accesses. It lowered the heapsort instruction count but slowed the extra 2,816-element sort to 31.3 µs. A short same-host comparison pointed to the broader addressing change. The release restricts the new fold to eight-byte strides. That brought the 2,816-element case to 22.856 µs versus 23.972 µs for GCC. The 4,096-element sort took 45.152 µs against Clang’s 54.040 µs and GCC’s 114.923 µs. The [release timings](results/summary.md#additional-windows-inputs) and [instruction counts](results/summary.md#additional-heapsort-instructions) use that narrower rule. We did not isolate the effect of register allocation, branch alignment or individual hardware stalls.

In the [two-worker control](results/summary.md#windows-compiler-change), lookup fell from 2.025 to 1.971 µs and decimal from 2.925 to 1.863 µs. The four-compiler tables use a separate run. Against the [previous worker traces](https://github.com/mitgor/ftftlc/blob/f771bcd/study/windows/results/trace.json), estimated instructions per task dropped 13.4% for lookup (72,858 to 63,108) and 26.9% for decimal (92,573 to 67,627). The broader experimental fold yielded fewer instructions again, at the cost of the slowdown on larger heaps. Process CPU time accounts for time actually scheduled, but shared caches, boost frequency and simultaneous work can still affect it.

## Earlier Windows assembly study

The sections below preserve the assembly addresses, worker sizes and measurements from [PR #2](https://github.com/mitgor/ftftlc/pull/2). See its [archived tables and extra inputs](https://github.com/mitgor/ftftlc/blob/f771bcd/study/windows/results/summary.md) for the corresponding raw data. See the [current tables](results/summary.md) for the latest run.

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

The 1,024-element fixture used about 167,246 instructions versus 197,439 for GCC. At 4,096 elements FTFTLC used 45.212 µs versus 54.042 for Clang and 116.235 for GCC. The [additional inputs](https://github.com/mitgor/ftftlc/blob/f771bcd/study/windows/results/summary.md#additional-windows-inputs) use the same timed executables and range from 1,024 through 4,096 elements, the maximum supported by this worker. At 4,096 elements the instruction estimates were 825,546 for FTFTLC, 964,499 for Clang and 961,703 for GCC. GCC and Clang had similar instruction counts here with very different timings. Child selection changes the balance between branch mispredictions and serial data dependencies. These traces cannot isolate either cost.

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

## Measurement

Each worker was single-threaded. All four versions of a task ran together, with rotating launch order. All 15 Apple tasks also included a prior FTFTLC control. The charts show the current worker and the three comparison compilers. After at least three CPU seconds of warm-up, each process contributed ten intervals of at least two CPU seconds each. The report takes the median of the per-call ratios. Each interval checks the accumulated return value. The original runner verifies the complete defined output before and after timing, including independent gzip decompression and the flow tolerance and mass checks.

The [counter protocol](../../benchmarks/native10/README.md#counters-and-comparability) distinguishes user plus kernel CPU time from elapsed time. Windows build 26300 reports process cycle units via QueryProcessCycleTime. These can follow a fixed-rate clock. We leave Windows CPI blank. Separate DynamoRIO runs estimate instructions on the same SHA-256-checked binaries by subtracting totals for 32 calls from totals for 288, dividing by 256 and taking the median of three pairs. Apple uses process counters. There is no frequency or core-affinity lock. CPU time includes on-core stalls. Wall time also includes descheduling. The Mac had substantial concurrent load. Use the CSV for scheduling share, performance-core share and median absolute deviation.

All results apply to these resident inputs, repeated in batches. The Windows compilers were FTFTLC, FTLC 0.5.9, LLVM-MinGW Clang 23.1.8 and w64devkit GCC 16.2.0. On the M4 Max they were FTFTLC, FTLC 0.5.9, Apple Clang 21.0.0 and GNU GCC 16.2.0. The current [Apple measurements](../apple_extended/README.md) accumulate two CPU seconds per sample on batches with at least 99% of instructions retired on performance cores. [Batch records and unfiltered medians](../apple_extended/results.md) show how migrations affected the same runs. The archived [PR #4 Apple results](results/apple.json) remain available for the earlier lookup and decimal study.

## Reproduce

Use the [native toolchain setup](../../benchmarks/native10/reproduce.md) and Python with assertions enabled. Keep LF source endings on both hosts. Run in scratch checkouts. The Windows commands below use the original timing harness with a four-compiler list.

### macOS

Follow the [Apple build, timing and control steps](../apple_extended/README.md#measurement-and-reproduction). The Apple baseline for all 15 tasks is the merge of PR #16.

### Windows

Use the same generated `build/codec.c` and `build/native10/fixtures` as on macOS. Put the pinned upstream bootstrap at `ftlc.exe` in the scratch checkout and unpack the exact toolchains in the paths described above. The controller expects the new driver at the checkout root. To reproduce the two-worker control, first build [PR #15](https://github.com/mitgor/ftftlc/tree/3d0c618) in a separate checkout with the same bootstrap. Save its driver here as `build/before15.exe`.

```powershell
./build-windows.ps1 -Bootstrap ./ftlc.exe -Compile @('-O3','study/windows/verify.c','-o','build/verify.exe')
./build/verify.exe
Copy-Item build/ftftlc.exe ./ftftlc.exe
python study/windows/check_probes.py
python study/windows/check_bytes.py
python study/cycles/measure.py --labels ftftlc ftlc clang gcc --names lookup decimal heapsort fir fluid structural histogram gzip composite varints
./benchmarks/native10/count.ps1
python study/cycles/trace_windows.py
python benchmarks/standard.py --names q8 sobel sad nginx_hash nginx_escape
Copy-Item build/standard/run.json build/plain.json -Force
python benchmarks/standard.py --labels ftftlc --previous build/before15.exe --names q8 sobel sad nginx_hash nginx_escape
Copy-Item build/standard/run.json build/standard/byte-control.json -Force
Copy-Item build/plain.json build/standard/run.json -Force
python study/windows/trace_compute.py
python study/windows/trace_compute.py --control
python study/windows/avx2.py
python study/windows/recheck.py
# On CPUs with both AVX-VNNI and AVX-512 VNNI
python study/windows/q8_dispatch.py
# On the Ryzen 9 9950X3D
python study/windows/zen5.py
python benchmarks/standard.py --smoke --labels ftftlc
llvm-mingw-20261215-ucrt-x86_64/bin/llvm-objdump.exe -d --no-show-raw-insn build/cycles/ftftlc.exe
```

The [regression test](verify.c) covers heap lengths around the cutoff, overlapping FIR buffers, partial vectors, escape sequences that cross chunk boundaries, in-place JSON scans, collision chains, overlapping histograms, all 65,536 low-halfword reversals, a second checksum polynomial and a nonlinear table. For the extra flow comparison follow the [earlier check instructions](../cycles/README.md#reproduce) with a separate control driver.

To repeat the historical sensitivity runs, use the [0.2 procedure](https://github.com/mitgor/ftftlc/blob/v0.2.0/study/windows/README.md#reproduce). For the separate lookup and decimal timing comparison, compile the unchanged worker at `-O3 -Ibuild` with the Windows driver from [PR #4](https://github.com/mitgor/ftftlc/tree/f771bcd) into `build/cycles/baseline.exe`. Run `python study/windows/control.py`. The script requires the previous worker digest. It compares two processes, so compare those medians within the control run.

Run the commands from the repository root. The AVX2 comparison reads the manifest and the two pairs of FTFTLC and FTLC workers from `build/standard`. Keep that directory intact until the comparison finishes. Only the Clang and GCC workers are recompiled. [Disassembly and checks](bytes.md#reproduce) show how to inspect both sets of executables.

### Offline report

Run `python3 study/windows/publish.py` to verify the committed results offline. To update the Windows results, copy `windows.json` and `trace.json` from `build/cycles`, `compute-trace.json`, `byte-control.json`, `nginx-repeat.json` and `byte-control-trace.json` from `build/standard`, `avx2.json` from `build/avx2`, `q8-dispatch.json` from `build/q8-dispatch` and `zen5.json` from `build/zen5` into `study/windows/results`. Save `build/standard/run.json` there as `compute.json` and `build/standard/smoke.json` as `rebuild.json`. Refresh the [assembly excerpts](packed.asm) with the matching C and C++ worker disassembly and SHA-256 values from the new manifest. Keep the earlier AVX2 trial (`avx2-unbatched.json`) and the separate 0.2 control and sensitivity files intact. Run `python3 study/windows/publish.py --write` to regenerate the charts, tables, CSV and both root tables. The publication checks verify the current workers against the rebuild and check the older controls against their own manifests.
