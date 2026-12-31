# A second IA-32 optimization pass for FTLC

**The default executes 853,771 instructions across the four gzip round trips.** The previous optimized FTLC took 1,391,723 on 386 and 1,424,491 on 486 and P5. Compact binary size falls from 4,928 to 3,760 bytes on 386 and from 4,944 to 3,776 on 486 and P5. The default beats GCC and Clang at both metrics on every CPU. Choose `tiny` for the minimum footprint or `small` for lower estimated latency within 32 bytes of that minimum.

[Per-phase CSV](results/summary.csv) · [ELF and flat sizes, entry addresses and hashes](results/footprint.csv) · [Per-input results and opcode frequencies](results/results.json) · [Assembly](results/asm/) · [Validation log](results/check.txt)

## Comparative results

Each cell gives **dynamic instructions / estimated clocks / compact binary bytes**. The first two metrics sum four encodes and four decodes. Size includes both entry points, helpers, lookup tables and internal alignment once. The codec has no startup or OS entry point.

| Build | 80386DX | 80486DX | Pentium P5 |
|---|---:|---:|---:|
| GCC 16.2.0 -O3 | 2,558,275 / 8,243,326 / 4,075 | 2,592,474 / 3,809,150 / 4,352 | 2,549,294 / 2,429,372 / 4,267 |
| Clang 23.1.8 -O3 | 2,825,818 / 8,986,918 / 3,901 | 2,825,818 / 4,191,313 / 3,901 | 2,825,818 / 3,139,904 / 3,901 |
| Previous optimized FTLC | 1,391,723 / 5,191,878 / 4,928 | 1,424,491 / 2,204,181 / 4,944 | 1,424,491 / 1,642,533 / 4,944 |
| Shared passes only | 1,227,009 / 4,386,923 / 4,224 | 1,227,009 / 1,889,261 / 4,240 | 1,227,009 / 1,440,361 / 4,240 |
| Two CRC slices | 886,491 / 3,503,538 / 4,848 | 886,491 / 1,595,899 / 4,848 | 886,491 / 1,152,453 / 4,848 |
| **Default** | **853,771 / 3,438,082** / 3,760 | **853,771 / 1,526,387** / 3,776 | **853,771 / 1,099,301** / 3,776 |
| Small | 919,289 / 3,610,506 / 2,816 | 919,289 / 1,633,841 / 2,816 | 919,289 / 1,194,967 / 2,816 |
| Tiny | 907,904 / 3,644,232 / **2,784** | 907,904 / 1,721,372 / **2,784** | 907,904 / 1,239,664 / **2,784** |

The default cuts executed instructions by 38.7% on 386 and 40.1% on 486 and P5 versus the previous FTLC. Estimated cycle savings are 33.8%, 30.8% and 33.1%, respectively. Every default encode and decode improved individually against previous FTLC and both direct controls, including noise. The single-slice path wins across these processors. The two-slice version adds another 1,024-byte table and creates more register pressure.

| Input, 4 KiB each | Encode instructions | Decode instructions | 386 clocks | 486 clocks | P5 clocks |
|---|---:|---:|---:|---:|---:|
| Repeated text | 20,024 | 18,827 | 218,466 | 108,865 | 68,712 |
| Compiler source | 137,997 | 91,822 | 907,046 | 413,819 | 297,923 |
| Compiler binary | 108,180 | 76,614 | 735,703 | 340,798 | 242,045 |
| Seeded noise | 272,068 | 128,239 | 1,576,867 | 662,905 | 490,621 |

## What FTLC changed

The [driver](../../src/driver/main.cpp) accepts three CPU selections. The [exporter](../../src/arch/ia32/export.cpp) works from typed FTLC IR, reusing the 32-bit WASI frontend layout. It emits LLVM IR and constrained inline assembly. LLVM 23.1.8 `llc -O3` handles final allocation, scheduling, selection and object generation. This is experimental support for freestanding ILP32 integer kernels with a flat address space and standard cdecl direction flag. The public ABI remains cdecl. The path assumes direct calls to visible bodies within the module, without interposition or exceptions. It has no general i386 system ABI, libc or OS runtime.

The same [IR960 source](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) was compiled by all three tools. Its SHA-256 is `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. The workload is the pinned fixed-Huffman single-block codec, bounded to 4,096-byte inputs. The corpus produces 7,494 gzip bytes. Conclusions are specific to this workload. No codec substitutions, precomputed input answers or source edits are used.

### Match search and overlap

The [386 encoder](results/asm/i386-ftlc.asm) checks the first byte separately. This avoids register setup on immediate mismatches. The [scan proof](../../src/arch/mcu/xtensa.h) requires two byte reads, no other memory effects, two bounds and a single length result. At 0x102ac the remaining scan uses the following sequence.

```asm
repe cmpsb
jne  finish
dec  ecx
finish:
sub  dword ptr [esp+8], ecx
```

ECX starts at the smaller of the remaining input length and the cap minus one. On mismatch the last comparison consumed one unequal byte, offsetting the first equal byte. When all bytes match, decrementing ECX credits that first byte. ZF distinguishes these outcomes even if the last permitted byte mismatches. The 959 repeated scans compared 11,337 pairs.

The [append proof](../../src/arch/mcu/append.h) checks the output cursor across all paths. At 0x1081d the decoder uses forward `REP MOVSB` on 941 matches totaling 11,337 bytes. A match with distance one reads the preceding store on every iteration. The fast path requires a positive distance bounded by the current position, nonzero count and a conservative non-wrapping index range. Other cases keep the scalar path. The final `REP STOSB` restores up to three unused lanes of the last word. Four `REP STOSD` instructions also clear 4,096 scratch dwords in total.

### CRC and register use

The [GCC decoder](results/asm/pentium-gcc.asm) at 0x10ffb and [Clang decoder](results/asm/pentium-clang.asm) at 0x10f00 recalculate the packed-byte position and perform a variable shift for each CRC step. The previous FTLC used two byte reads per iteration. The new loop folds two dwords into the accumulator per trip, retaining a scalar tail. In the 386 listing at 0x10069 the first byte step is as follows.

```asm
xor  ebx, dword ptr [eax+esi]
mov  dl, bl
shr  ebx, 8
xor  ebx, dword ptr [ecx+4*edx]
```

EDX was cleared once before entering the loop. Each byte step updates DL only. This avoids both the earlier 386 `MOVZX` and the repeated high-bit clears on 486 and P5. The shift separates the index write from its address use. The full loop does 29 instructions per eight bytes. No unaligned load is given a stronger LLVM alignment guarantee.

The optimizer checks all 256 initializer values for XOR linearity. Eight basis words occupy 32 bytes. Starting with T[0] = 0, each doubling reconstructs T[N+i] = T[N] XOR T[i] for i below N. This removes 992 constant bytes while preserving every caller-visible table entry before reading the input. The original checksum routine is also tested with input overlapping the table.

### Branches, calls and size

- The [shift matcher](../../src/arch/ia32/shifts.h) replaces a search using variable shifts by CL with a constant pre-shift and a five-byte loop. The 386 sequence at 0x1042b is `INC ESI`, `SHR ECX,1`, `JNE 0x1042b`. The last shift supplies ZF. A loop with a visible counter store is rejected.
- The [range pass](../../src/arch/ia32/ranges.h) tests the low range first and bypasses a redundant comparison after two paths join. At 0x1064e literals fall through directly after comparison with 256. Executed comparisons fell from 141,915 to 74,451 across all changes.
- Internal helpers with up to three parameters receive register arguments. Section collection drops unused cdecl adapters. Dynamic pushes fell from 35,870 to 18,059. Total data reads and writes fell from 467,576 to 321,080, including string operations.
- Default uses a 1,024-byte paired decoding table. Small and tiny reconstruct it from a 64-byte prefix table and the existing reversal table, after checking every entry. Tiny also requests minimum-size selection outside the initializer. This introduces 5,986 immediate multiplies by 31. Small keeps the shift/subtract sequence and wins on modeled cycles despite executing more instructions.

## How to interpret the counts

Unicorn 2.1.4 traces the standard linked ELF from entry through return, excluding the harness. A prefixed instruction counts once. The [replay model](../ia32/replay.cpp) obtains actual iteration counts from memory accesses, including mismatch exits with no final empty callback. The default has 2,845 repeat instructions and 27,627 repeated elements. Even charging one extra instruction per element gives 881,398 against 1,393,771 or 1,426,539 for previous FTLC. The CSV's `rep_hooks` counts extra emulator callbacks. Its `bytes` field counts dynamic instruction bytes. Use [footprint.csv](results/footprint.csv) for static sizes.

The clock columns are trace-driven estimates for zero-wait or cache-hit execution. No physical 386, 486 or Pentium was timed. For n processed elements the model uses the following base string costs, plus applicable address, prefix and alignment penalties.

| Instruction | 386 | 486 | P5 |
|---|---:|---:|---:|
| REP MOVS | 5 + 4n | 12 + 3n | 12 + n |
| REP STOS | 5 + 5n | 7 + 4n | 10 + n |
| REPE CMPS | 5 + 9n | 7 + 7n | 8 + 4n |

486 uses five for zero count and 13 for a single MOVS. Sources include the [Intel 386 REP table](https://www.scs.stanford.edu/nyu/04fa/lab/i386/REP.htm), [Intel486 DX2 Table 10.1](https://www.bitsavers.org/components/intel/80486/486DX2_Data_Sheet_Feb92.pdf#page=168) and [Fog's original Pentium instruction measurements](https://www.agner.org/optimize/instruction_tables.pdf#page=179).

The [operand costs](../ia32/model.py) and replay retain the earlier assumptions about branch refills on 386, address interlocks on 486 and greedy U/V pairing, bank conflicts and branch prediction on P5. P5 address stalls fell from 125,681 to 50,106 and estimated mispredictions from 20,335 to 12,828. Disabling pairing increases the default P5 estimate to 1,310,581. The separate stress scenario adds one wait per data transaction and four fetched bytes on 386 or six cycles per modeled line fill on 486 and P5. Default totals become 4,393,548, 1,558,745 and 1,114,397. The results omit real motherboard timing, detailed prefetch behavior and interrupts.

The [flat link](compact.ld) removes the ELF page gap and unwind metadata consistently for all compilers. Both links keep the same text and constant sizes. The compact images were separately executed at 0x10000 and checked. Their entry offsets are link-specific. No new cycle estimates are inferred from the compact memory layout.

## Verification and reproduction

All 24 binaries passed the reference hashes, zlib, 128 overlap and alignment cases and cdecl checks. The default, small and tiny builds on all CPUs plus i386 GCC and Clang agreed at every length from 0 through 4,096, including padding checks and rejection of corrupted trailers. Additional probes cover mismatches at scan bounds, side effects, arbitrary shift inputs, nonzero fills, alternate polynomials and overlapping CRC memory. The old code and constants matched exactly on all three CPUs. Renaming the previous FTLC build to legacy changes its ELF symbol and string tables.

From the project root on Apple Silicon with Xcode tools, Homebrew LLVM and LLD, and i686-elf GCC available, run the following. The GCC wrapper can use a locally unpacked Homebrew bottle. The build verifies the bootstrap against the project checksum. The package includes the original fixtures.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh study/x86/run.sh
```

The packaged binaries can be replayed with Python dependencies and a C++17 compiler using `sh study/x86/replay.sh`. This regenerates temporary PC and memory traces and checks both reports against the archived results. Run in a writable copy with about 500 MiB free.

For one object use the following commands. Substitute `i486` or `pentium` in both places. The other modes are `--emit-ia32-small`, `--emit-ia32-tiny`, `--emit-ia32-two`, `--emit-ia32-portable` and `--emit-ia32-legacy`, each followed by the same CPU selection.

```sh
cpu=i386
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/x86/ftftlc-ilp32 -S -O3 --emit-ia32="$cpu" build/codec.c >build/x86/out.ll
"$(brew --prefix llvm)/bin/llc" -O3 -mcpu="$cpu" -relocation-model=static \
    -function-sections -data-sections -filetype=obj build/x86/out.ll -o build/x86/out.o
```

Both direct compilers use `-O3 -march=<cpu> -mtune=<cpu> -ffreestanding -fno-pic -ffunction-sections -fdata-sections`. Clang's integrated assembler encodes the GCC assembly. The same LLD roots retain encode and decode. The compiler changes are local to the experimental exporter and its supporting IR routines.
