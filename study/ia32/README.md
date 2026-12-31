# FTLC on 80386, 80486 and first-generation Pentium

> The [second IA-32 study](../x86/README.md) reduces both executed instructions and compact binary size on 386, 486 and Pentium. It includes the latest FTLC, GCC and Clang results.

**The optimized path executed 44–46% fewer instructions than GCC and 50–51% fewer than Clang on this gzip workload.** The trace-based model projects 1.48–1.73× GCC throughput and 1.73–1.91× Clang throughput. The biggest change is recognizing packed byte operations before selecting x86 instructions. The best CRC indexing sequence depends on the processor.

Instruction counts come from running linked 32-bit binaries in Unicorn. Cycles are **estimates**. No period CPU or motherboard was measured. Use the rankings to prioritize hardware tests. The last digits of the cycle counts below are provided for reproducibility.

[Full results by input and opcode](results/results.json) · [Phase and optimization comparison](results/summary.csv) · [Assembly listings](results/asm/) · [Validation](results/check.txt) · [Reproduction](#reproduction)

## What changed in FTLC

[Upstream 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a) has no 32-bit x86 backend. The experimental build reuses FTLC’s 32-bit WASI frontend layout for a freestanding subset of C with 32-bit integers and pointers. It records pointer arguments separately because internal pointers are widened to 64 bits. The [new exporter](../../src/arch/ia32/export.cpp) works directly on optimized, typed FTLC instructions, builds constants, selects the CPU-specific operations and emits LLVM IR. LLVM 23.1.8 `llc -O3` supplies x86 instruction selection, scheduling, register allocation and object generation. There is no C round trip, external optimizer pipeline, source-name matching or dependency on the earlier digest-locked translator.

The reported FTLC binaries therefore use a **hybrid FTLC + LLVM backend**. The baseline uses the same frontend, exporter, ABI and LLVM selector with the new passes disabled. It isolates the effect of the FTLC changes. An unmodified release cannot produce this target. The experiment does not implement a general i386 OS target, system headers, runtime, native linker, C++ ABI or complete LLVM lowering. Unsupported operations such as ordered accesses fail compilation. Use this path only with reviewed freestanding kernels. Check the linked ISA and outputs for each new program.

## Comparison

All three toolchains read the original [IR960 codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). The SHA-256 is `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Each direction processes four members of 4,096 bytes each, with 7,494 compressed bytes in total. The [reference data](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json) covers repeated text, compiler C source, the prefix of the i960 compiler binary, and seeded noise. These results describe the bounded, single fixed-Huffman block codec. They do not measure GNU gzip, dynamic Huffman blocks, disk access or arbitrary file sizes.

| Processor | Build at -O3 | Encode instructions | Decode instructions | Total instructions | Encode cycles est. | Decode cycles est. | Total cycles est. |
|---|---|---:|---:|---:|---:|---:|---:|
| 80386DX | GCC 16.2 | 1,582,219 | 976,056 | 2,558,275 | 5,084,196 | 3,159,130 | 8,243,326 |
| | Clang 23.1.8 | 1,674,817 | 1,151,001 | 2,825,818 | 5,370,575 | 3,616,343 | 8,986,918 |
| | FTLC baseline | 1,506,351 | 1,157,722 | 2,664,073 | 4,749,551 | 3,730,897 | 8,480,448 |
| | **FTLC optimized** | **883,077** | **508,646** | **1,391,723** | **3,315,383** | **1,876,495** | **5,191,878** |
| 80486DX | GCC 16.2 | 1,603,878 | 988,596 | 2,592,474 | 2,306,117 | 1,503,033 | 3,809,150 |
| | Clang 23.1.8 | 1,674,817 | 1,151,001 | 2,825,818 | 2,520,043 | 1,671,270 | 4,191,313 |
| | FTLC baseline | 1,506,351 | 1,157,722 | 2,664,073 | 2,385,523 | 1,734,979 | 4,120,502 |
| | **FTLC optimized** | **899,461** | **525,030** | **1,424,491** | **1,369,281** | **834,900** | **2,204,181** |
| Pentium P5 | GCC 16.2 | 1,515,161 | 1,034,133 | 2,549,294 | 1,451,160 | 978,212 | 2,429,372 |
| | Clang 23.1.8 | 1,674,817 | 1,151,001 | 2,825,818 | 1,846,343 | 1,293,561 | 3,139,904 |
| | FTLC baseline | 1,506,351 | 1,157,722 | 2,664,073 | 1,828,002 | 1,327,336 | 3,155,338 |
| | **FTLC optimized** | **899,461** | **525,030** | **1,424,491** | **994,561** | **647,972** | **1,642,533** |

| Processor | Fewer instructions vs GCC / Clang | Estimated speedup vs GCC / Clang | Estimated speedup vs FTLC baseline |
|---|---:|---:|---:|
| 386 | 45.60% / 50.75% | 1.59× / 1.73× | 1.63× |
| 486 | 45.05% / 49.59% | 1.73× / 1.90× | 1.87× |
| P5 | 44.12% / 49.59% | 1.48× / 1.91× | 1.92× |

GCC won the direct comparison with Clang on every target. GCC changed its code generation for each CPU. Clang produced identical dynamic counts for this workload under all three targets. The same instruction stream can have different costs because these processors differ in branch handling, instruction issue, address generation and memory timing.

## Assembly findings

### CRC index and table

The [Pentium GCC decoder](results/asm/pentium-gcc.asm) at `0x10ffb` runs 16 instructions per byte. It derives a word index, extracts the byte using `SHR EAX,CL`, updates the CRC and branches. The [Clang decoder](results/asm/pentium-clang.asm) at `0x10f00` also uses 16 instructions. Its loop masks the offset with −4, loads a dword and shifts it by CL. Both recalculate the table on every invocation.

The compiler can prove the low byte of `(state ^ input_byte) & 255` by narrowing the inputs before XOR. This lets the selector fold the byte read into `XOR BL,[EDX+EAX]`. The [386 decoder](results/asm/i386-ftlc.asm) at `0x109e7` processes **two bytes in 11 instructions**.

```asm
movzx ebx, cl
xor   bl, byte ptr [edx + eax]
shr   ecx, 8
xor   ecx, dword ptr [ebp + 4*ebx]
movzx ebx, cl
xor   bl, byte ptr [edx + eax + 1]
shr   ecx, 8
xor   ecx, dword ptr [ebp + 4*ebx]
add   eax, 2
cmp   eax, esi
jb    0x109e7
```

On the [486](results/asm/i486-ftlc.asm) and [P5](results/asm/pentium-ftlc.asm), both `MOVZX EBX,CL` operations become the following two instructions.

```asm
xor   ebx, ebx
mov   bl, cl
```

The two inputs to the full-register XOR are identical. It clears the high bits, and then the byte move sets the low bits. The pair costs four modeled 386 clocks against three for register `MOVZX`. On the 486 the pair costs two against three. P5 also pays a potential 0F decode penalty for `MOVZX`. The two instructions above depend on each other and cannot pair with one another. Across 32,768 CRC bytes this rewrite adds 32,768 instructions, saves an estimated 32,768 clocks on the 486 and 65,534 on P5. The 386 version stays shorter. [Intel 386 MOVZX](https://www.scs.stanford.edu/nyu/04fa/lab/i386/MOVZX.htm) · [Intel 486DX2 table 10.1](https://device.report/m/0634d9f502a4b580011cdfd4e79559a9d2ceb512af7558e8049f6c7e1188910c) · [Fog’s P1 instruction measurements](https://www.agner.org/optimize/instruction_tables.pdf#page=178)

The initializer pass recognizes a bounded induction variable, a single ordinary indexed store, pure integer operations and no escaping loop values. It evaluates every row at compile time. The actual table output still goes into caller memory through `REP MOVSD`. Each invocation copies 256 dwords. This preserves the observable table even when its input overlaps scratch. There is no assumption that a table passed by a caller is preinitialized.

### Packed fields, equality and output

The [packed-byte pass](../../src/ir/prepare_codegen.cpp) removes word loads and variable shifts when the exact byte is known. A byte equality check that previously zero-extended two loads now uses `MOVZX EBX, BYTE PTR [ESI+EBX]` and `CMP BL,BYTE PTR [ESI+EBP]` at `0x1026c` and `0x10273`. This alone removes 16,529 instructions. No speculative multi-byte match compares were added.

The [field pass](../../src/arch/a64/bit_window.h) proves that a nine-bit read always needs exactly two adjacent bytes, then uses a halfword load, a shift by the low three bit-position bits and a mask. The [select pass](../../src/arch/a64/select_table.h) enumerates a bounded key to pack a cursor increment and result. Both are shared target-independent IR routines from the Apple experiment. In the linked 386 decoder the lookup and unpack at `0x1073f` are as follows.

```asm
movzx eax, word ptr [eax + eax + 0x11f40]
mov   edx, eax
shr   edx, 12
add   edx, ebx
and   eax, 0xfff
```

The [byte OR pass](../../src/arch/ia32/byte_or.h) requires a proven 0–255 value, the same word and lane expressions and no intervening write. It preserves any preceding word clear. It converts the read, variable shift, OR and word store to a byte read-modify-write, such as `OR BYTE PTR [ECX],AL`. The offset is masked to preserve the original unsigned wraparound. It rejects a nine-bit source that might change the next byte.

### Constant multiplication

The [Clang encoder](results/asm/i386-clang.asm) runs `IMUL ECX,ECX,0xfb` 5,986 times. FTLC recognizes constants of the form `2^k − (1 + 2^s)`. The [FTLC encoder](results/asm/i386-ftlc.asm) at `0x1020c` calculates 251 × x modulo 2³² by subtracting 5 × x from 256 × x.

```asm
lea   edi, [edx + 4*edx]
shl   edx, 8
sub   edx, edi
```

This changes register allocation and spills elsewhere. The next table measures the whole binary after each change. GCC also avoids dynamic `IMUL` in its three builds.

## Pass-by-pass experiment

The stages are cumulative until the last row, which is a rejected broader policy. Counts at a given stage matched on the three builds. Processor selections are highlighted in the cycle columns.

| FTLC stage | Instructions | 386 cycles | 486 cycles | P5 cycles |
|---|---:|---:|---:|---:|
| Baseline exporter | 2,664,073 | 8,480,448 | 4,120,502 | 3,155,338 |
| Packed bytes, reversal and field bounds | 1,792,522 | 6,486,569 | 2,939,956 | 2,309,087 |
| Paired select table | 1,689,635 | 6,061,668 | 2,778,932 | 2,197,960 |
| Precomputed initialization | 1,528,412 | 5,655,065 | 2,562,489 | 1,978,352 |
| Byte OR | 1,478,160 | 5,542,193 | 2,504,045 | 1,933,206 |
| LEA for constant products | 1,465,586 | 5,414,310 | 2,375,547 | 1,879,069 |
| Fused byte XOR | 1,408,252 | 5,225,898 | 2,269,049 | 1,755,200 |
| Narrow equality | 1,391,723 | **5,191,878** | 2,236,949 | 1,708,067 |
| Split CRC zero extension | 1,424,491 | 5,208,270 | **2,204,181** | **1,642,533** |
| Split byte loads throughout | 1,689,177 | 5,839,604 | 2,303,427 | 1,681,832 |

Requiring low-byte registers for every load adds register pressure on IA-32. The broad variant made 585,423 memory accesses versus 467,576 for the selected builds. Keep the split inside the CRC index idiom only. The compiler retains the experimental flags for rerunning this comparison.

The linked optimized code occupies 2,623 bytes on 386 and 2,626 bytes on 486 and P5. Pooled read-only tables add 2,304 bytes, comprising 256 for reversal, 1,024 for the paired select and 1,024 for the initialized table. Total code plus constants is 4,927–4,930 bytes. GCC’s code occupies 4,075–4,352 bytes and Clang’s 3,901 bytes with no separate read-only tables. Smaller instruction streams here require extra data space and data-dependent loads. Avoid these table transformations for constant-time code.

## Timing model and limits

[The harness](measure.py) loads ELF sections in flat 32-bit protected-mode addressing, enters the cdecl functions with a return sentinel, checks callee-saved registers and stack restoration, and records the executed PC sequence plus actual data addresses, sizes and read/write directions. Each encode is followed by its decode. The counter includes internal calls and returns and excludes caller setup. It counts a completed `REP MOVSD` as one x86 instruction. Unicorn issues callbacks for each repetition and a final stop. [The replay](replay.cpp) collapses these events and charges the full data transfers. All eight copies move 2,048 dwords in total. Counting each moved dword as an operation instead would add 2,040 to the optimized totals.

[Capstone decoding and operand costs](model.py) cover the entire linked text section, including unexecuted paths. Unknown forms in this workload fail the model. The checked code uses only legacy instructions in the measured links, with no BSWAP, CMOV, MMX or SIMD. The first exploratory LLVM baseline object did contain BSWAP in a dead standalone helper. Linking each build with separate function sections and garbage collection rooted at the same two entry points removed that helper. This matters because Unicorn alone does not enforce a 386 ISA. Check new binaries separately.

* **80386DX** uses Intel clock counts by operand direction. Register ALU operations generally cost two clocks. Register-memory arithmetic can cost six and memory arithmetic with writeback seven. A taken conditional branch costs 7 + m versus 3 on fall-through. The model calculates m from the actual next instruction, treating displacement and immediate fields as one component each. It adds one clock for base-plus-index addressing and two per dword boundary split. The immediate multiply by 251 uses a 14-clock estimate. The model assumes no external wait states, no paging misses and available prefetched instructions. A 386SX or a board with slow RAM needs a different bus model. [Intel 80386 instruction tables](https://www.scs.stanford.edu/nyu/04fa/lab/i386/c17.htm) · [Jcc](https://www.scs.stanford.edu/nyu/04fa/lab/i386/Jcc.htm) · [IMUL](https://www.scs.stanford.edu/nyu/04fa/lab/i386/IMUL.htm) · [REP](https://www.scs.stanford.edu/nyu/04fa/lab/i386/REP.htm)
* **80486DX** uses a cache-hit, single-issue estimate. Register ALU and plain moves generally cost one clock, a memory ALU source two and a memory read-modify-write three. Branches cost three taken and one untaken. The model adds one clock for an immediately dependent address and two for a split access. The cost of the observed multiply is approximated at 18 clocks and SETcc at four. [Intel 486DX2 core timing summary, chapter 10](https://device.report/m/0634d9f502a4b580011cdfd4e79559a9d2ceb512af7558e8049f6c7e1188910c)
* **Original Pentium** uses greedy U/V pairing with full-register dependencies for partial writes, stack exceptions, immediate/displacement restrictions, prefix costs, address stalls and data bank conflicts. A CL shift costs four clocks in a register. The predictor uses 64 sets of four entries, the preceding U address, two-bit counters, allocation on taken branches and a three- or four-cycle miss cost. It approximates replacement with LRU and does not model every prefetch or wrong-path effect. Paired duration is the larger slot cost plus modeled penalties. P5 FTLC had 450,132 pairs, 125,681 address stalls and 20,335 modeled branch misses. GCC paired 902,275 instructions with neighbors and incurred 25,078 modeled branch misses. GCC's high pairing rate explains why the modeled 32.39% cycle reduction is smaller than the 44.12% instruction reduction. [Intel Pentium user manual](https://www.bitsavers.org/components/intel/pentium/1993_Intel_Pentium_Processor_Users_Manual_Volume_1.pdf) · [Fog’s P1 branch and pairing studies](https://www.agner.org/optimize/microarchitecture.pdf#page=20) · [Instruction tables](https://www.agner.org/optimize/instruction_tables.pdf#page=178)

### Sensitivity checks

| Alternative assumption | FTLC cycles | GCC cycles | Clang cycles |
|---|---:|---:|---:|
| 386, one extra wait per data transaction and four fetched bytes | 6,717,424 | 10,808,371 | 11,720,578 |
| 486, six extra clocks per modeled line fill | 2,241,177 | 3,842,102 | 4,223,917 |
| P5, six extra clocks per modeled line fill | 1,660,593 | 2,443,274 | 3,153,692 |
| P5, disable dual issue and replay branch history | 2,062,351 | 3,220,229 | 3,859,565 |

These are separate scenarios. The cache scenario starts cold, carries state between calls, uses real trace addresses, and assumes LRU and no write allocation. It uses a unified 8 KiB four-way cache with 16-byte lines for the 486 and split 8 KiB two-way caches with 32-byte lines for P5. It charges fetch and read misses without reconstructing the external memory system. The 386 fetch approximation ignores discarded prefetch bytes. The fixed buffer spacing can create cache conflicts. These checks show that the result survives the stated alternatives. They do not provide confidence intervals or cycle-accurate predictions. Exact clock savings from choosing one CRC sequence over another are small enough to warrant board tests.

## Validation

* All 39 measured builds produced every expected gzip SHA-256 and zlib decoded all four outputs. The original source has no edits. A clean application of the standalone patch reproduced the 33 FTLC variant IR files and linked binaries byte for byte.
* [Boundary tests](check.py) ran the selected three FTLC builds and the i386 GCC and Clang controls at every length from 0 to 4,096. Compressed streams matched, decoded output passed zlib, and all flipped trailers were rejected. A further 128 alignment and overlapping-match cases ran on all 12 headline and baseline images. Guards and cdecl preservation were checked.
* [Unrelated C kernels](probes.c) checked alternate polynomials, seed-dependent initialization, high index bits, constant products and nine-bit values that cannot safely use byte OR. The original CRC function also passed checks with input and table sharing storage. [Check log](results/check.txt)

## Reproduction

The test host was Apple Silicon. Install Xcode command line tools, Homebrew LLVM and LLD, Python 3.12 and an i686-elf GCC toolchain. The [GCC wrapper](gcc.sh) can also unpack the Homebrew cross-GCC bottle locally on a compatible machine with its libraries installed. The recorded versions were GCC 16.2.0, Homebrew Clang, LLVM and LLD 23.1.8, Unicorn 2.1.4 and Capstone 5.0.9.

From the patched FTLC tree run the following.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python -m pip install -r study/requirements.txt
sh study/ia32/toolchain.sh
```

The [bootstrap](build.sh) checks the released FTLC binary against the upstream checksum and enables `FTL_IA32_EXPORT` only for this separate build. [Fixture preparation](../prepare.py) pins and checks IR960. The test scripts use `build/ia` for generated files. The collection of PC and data traces needs roughly 600 MiB of temporary disk space. The reported snapshot is in [results](results/).

For a single object after the bootstrap and fixture preparation, select `i386`, `i486` or `pentium` in both compiler commands.

```sh
cpu=i386
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
build/ia/ftftlc-ilp32 -S -O3 --emit-ia32="$cpu" build/codec.c > build/ia/out.ll
"$(brew --prefix llvm)/bin/llc" -O3 -mcpu="$cpu" -relocation-model=static \
    -function-sections -data-sections -filetype=obj build/ia/out.ll -o build/ia/out.o
```

The GCC and Clang controls used `-O3 -march=<cpu> -mtune=<cpu> -ffreestanding -fno-pic -ffunction-sections -fdata-sections`. GCC emitted assembly, and Clang’s integrated assembler encoded it without running the Clang C frontend. Clang compiled the original C directly for `i386-unknown-none-elf`. All objects were linked with LLD at text address `0x10000` and the same two function roots. These ELF images are callable test fixtures. They have no operating-system startup or command-line interface.
