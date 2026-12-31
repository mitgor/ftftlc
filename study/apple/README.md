# Apple Silicon • FTLC versus Apple Clang on unchanged gzip

> The [Apple Silicon follow-up](../arm64/README.md) compares the previous table build with faster and smaller ARM64 builds and a fresh Apple Clang run on the same M4 Max.

**The fastest FTLC build used 47.36% fewer retired instructions and took 54.80% less time than Apple Clang `-O3` on this M4 Max.** Four compression calls and four decompression calls took 56.77 µs with FTLC and 125.58 µs with Clang. That is a 2.21× speedup. With table generation disabled, the patched compiler still delivered 1.92× the Clang throughput.

The main win came from generating the hardware IEEE CRC-32 loop in both directions. The optional lookup table only helps decoding. I would use the default patch for broader testing and enable the table build for this workload when data-dependent memory access is acceptable.

[Raw hardware measurements](results/native.json) · [Pass-by-pass measurements](results/ablation.json) · [FTLC instruction traces](results/trace.json) · [Validation](results/check.txt) · [Disassemblies](results/asm/) · [Reproduction](#reproduction)

## What ran

[FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a), its two patched builds and Apple Clang 21.0.0 (clang-2100.5.3.3) compiled the [same translation unit](driver.c) with `-O3 -Ibuild`. The Clang executable came from `/usr/bin/clang` with its native defaults, including builtins and vector instructions. There were no ISA overrides or source-level intrinsics. All measurements used macOS 27.2.1 on an Apple M4 Max.

The included [IR960 codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) was byte-identical to the pinned source. SHA-256 was `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. All variants produced the four [published hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json). The 4 KiB inputs were repeated text, compiler C source, i960 compiler bytes and seeded noise. These compressed to 80, 1,784, 1,293 and 4,337 bytes respectively, totaling 7,494 bytes from 16,384. The fixture uses one final fixed-Huffman DEFLATE block per member. These numbers apply to this bounded in-memory codec. GNU gzip, dynamic trees, file I/O and other Apple chips remain unmeasured.

## Native results

Each direction covers all four members. A round trip combines the two batches from the same round. Counts are rounded medians of process hardware counters, with a small amount of harness work. The medians of sums can differ from sums of medians.

| Compiler | Encode instructions | Encode µs | Decode instructions | Decode µs | Round-trip instructions | Round-trip µs | Middle 50% in µs |
|---|---:|---:|---:|---:|---:|---:|---:|
| FTLC release | 739,459 | 57.48 | 802,142 | 82.98 | 1,541,597 | 140.45 | 139.21–141.88 |
| Apple Clang | 971,486 | 58.84 | 795,788 | 66.85 | 1,767,286 | 125.58 | 125.02–126.51 |
| FTLC patched, default | 538,174 | 26.91 | 541,804 | 38.37 | 1,080,010 | 65.33 | 64.89–65.68 |
| **FTLC patched, tables enabled** | **538,192** | **26.87** | **392,028** | **29.99** | **930,250** | **56.77** | **56.63–57.13** |

Compared with Clang, compression sped up 2.19× and decompression 2.23×. Compared with stock FTLC, the combined speedup was 2.47× with 39.66% fewer instructions. Stock FTLC illustrates why timing matters. It retired fewer instructions than Clang yet used about 579k cycles to Clang’s 512k. With the full patch that fell to 230k cycles. The two patched encoders have identical traced instruction counts. The 18-instruction difference above is counter noise.

The benchmark used [resident processes](native.py), one per build, with one active worker at a time. Each process warmed both directions. A measured phase ran 4,096 calls or 1,024 repetitions of the four-member set. The 24 rounds covered all 24 order permutations once, reversed the compiler order for decode, and alternated which phase ran first. Inputs, scratch and output stayed in memory. Calls used volatile function pointers, and the worker checked returned lengths and success totals. The in-process monotonic timer enclosed the batch loop only. No samples were dropped. CPU frequency and core selection were left to macOS, so absolute times can vary.

The parent sampled [Darwin process counters](counters.c) before and after each command using `proc_pid_rusage` and [XNU’s rusage_info_v6 fields](https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/resource.h). The raw file includes time, instructions, cycles and `ri_pinstructions`. The last divided by total instructions exceeded 99.98% per compiler across the main run. Counts include loop control, timing and the worker’s side of IPC. Median empty commands contributed about 17–18 instructions per four calls after batching. No overhead was subtracted. These measurements do not depend on instruction emulation.

## Where the savings came from

A separate run compared cumulative compiler changes using the same balanced design. The default patched build appears in both runs to show timing variation. The two timing columns below refer to distinct runs. The instruction counts in this table are **function-only traces** from entry to return, checked against identical machine-code bytes from the timed FTLC executables. They exclude the driver. Use the native table above for Clang comparisons.

| Cumulative FTLC passes | Encode | Decode | Instructions saved at this step | Main µs | Second run µs |
|---|---:|---:|---:|---:|---:|
| Release | 739,274 | 801,761 | — | 140.45 | — |
| Reverse bits with RBIT | 667,978 | 746,253 | 126,804 | — | 130.00 |
| Hardware IEEE CRC | 538,050 | 616,325 | 259,856 | — | 69.19 |
| Remove impossible spills | 538,050 | 567,173 | 49,152 | — | 67.70 |
| Narrow field loads | 538,050 | 541,652 | 25,521 | 65.33 | 66.50 |
| Generate select table | 538,050 | 391,852 | 149,800 | 56.77 | — |

The final trace totals 929,902 instructions. By input the totals were 115,830 for repeated text, 246,105 for source, 218,558 for binary and 349,409 for noise. A literal-heavy stream benefits most from the table. The noise member executes 4,097 symbol lookups against only 33 for repeated text.

### CRC dominates both directions

The [release loop](results/asm/release.asm) at `0x100001ee8` spends 30 instructions per table entry on shifts, sign extraction, masking, XOR, the store and loop control. Two input bytes then require 14 instructions at `0x100001f8c`, including two serial table loads. Clang vectorizes table setup with `BCAX` and `EOR3`. Its [inlined encoder](results/asm/clang.asm) still runs the following 12 instructions per byte at `0x100000ec8`. The next lookup address depends on the preceding load.

```asm
and  w12, w11, #0xfffffffc
ldr  w12, [x22, w12, uxtw]
and  w13, w8, #0x18
lsr  w12, w12, w13
eor  w12, w12, w10
and  w12, w12, #0xff
ldr  w12, [x21, w12, uxtw #2]
eor  w10, w12, w10, lsr #8
add  w11, w11, #1
add  w8, w8, #8
cmp  w20, w11
b.ne 0x100000ec8
```

[FTLC’s new pass](../../src/arch/a64/crc32.h) recognizes the reflected polynomial `0xedb88320`, validates the full eight-step recurrence and proves the 256-entry initialization. It preserves all 256 stores because scratch bytes remain observable and the input can overlap the table. It changes the update only when the same table reaches a recognized two-byte loop without intervening writes. The pass is limited to optimized A64 macOS code. This machine reports `hw.optional.arm.FEAT_CRC32=1`. The instructions implement the IEEE polynomial used by gzip. The similarly named CRC32C operations use a different polynomial. [Arm ACLE](https://arm-software.github.io/acle/main/acle.html) · [gzip trailer](https://www.rfc-editor.org/rfc/rfc1952#section-2.3.1)

The [new encoder](results/asm/candidate.asm) uses these two loops at `0x100001e6c` and `0x100001ec8`. The decoder generates the same operations.

```asm
crc32b w8, wzr, w13
str    w8, [x3, w13, uxtw #2]
add    w13, w13, #1
cmp    w13, #0x100
b.lo   0x100001e6c

ldr    x6, [x0, w7, uxtw]
crc32x w8, w8, x6
add    w7, w7, #8
cmp    w7, w13
b.lo   0x100001ec8
```

The bulk loop processes eight bytes in five instructions. It runs only with at least ten bytes remaining, preserving an iteration of the original loop and its exit values. For 4,096 bytes it processes 511 doublewords and leaves eight bytes to the scalar loop. Four calls execute exactly 2,044 `CRC32X` and 1,056 `CRC32B` instructions per direction. The trace shows 32,482 fewer instructions per call including setup and tail branches. The serial state dependency remains, but there are far fewer updates and the bulk path no longer needs a dependent lookup.

### Decoding a symbol

[Bit reversal](../../src/ir/prepare_codegen.cpp) replaces proven mask-and-shift networks with `RBIT` and extraction. Clang already emits `RBIT`. The next improvements address the surrounding instructions.

* [Packed writes](../../src/arch/a64/bit_window.h) test whether the next byte spills into another word. For `((i << 3) & 31) + 8` the maximum is 32. The pass proves the unsigned bound and removes an `ADD / CMP / B.LS` sequence from each of 16,384 writes. The trace delta is exactly 49,152.
* [Nine-bit reads](results/asm/carry.asm) previously used eight instructions plus five more at a word crossing. A little-endian halfword at `base + (p >> 3)` contains all nine bits for every starting bit offset. Both bytes are always needed, including at a page boundary. The pass also handles 25 bits in a 32-bit load. The same proof would fail on a five-bit read at the last byte, so that path stays unchanged. Across 5,992 fields and 1,509 crossings, replacing the original sequence with five instructions saves `3 × 5,992 + 5 × 1,509 = 25,521`.
* The [default build](results/asm/plain.asm) spends 29 instructions after the mask, from `0x100002128` through `0x100002198`, including eight conditional selects. Clang uses 27 from `0x1000011a0` through `0x100001208`. The [optional pass](../../src/arch/a64/select_table.h) identifies paired select chains for a cursor and a result. It evaluates every possible masked input at compile time. It accepts a table only if the expressions depend on that key and each row fits a four-bit cursor delta and 12-bit result. It does not inspect function names or contain Huffman codes. The backend places one read-only table after the function, with a fallback for long PC-relative distances. See [code generation](../../src/arch/a64/codegen.cpp).

Here is the complete [optimized sequence](results/asm/candidate.asm) from `0x100002114` to `0x100002134`. The first five instructions extract the key. The last four return the symbol and advance the bit position.

```asm
lsr  w7, w13, #3
ldrh w7, [x0, w7, uxtw]
and  w6, w13, #7
lsr  w7, w7, w6
and  w7, w7, #0x1ff
adr  x16, #952
ldrh w7, [x16, w7, uxtw #1]
add  w13, w13, w7, lsr #12
and  w7, w7, #0xfff
```

The net saving is `(29 − 4) × 5,992 = 149,800` instructions. The trace loses 47,936 `CSEL` instructions and 5,992 `RBIT` instructions, and gains 5,992 halfword loads. The table occupies 1,024 bytes at `0x1000024e0`. Treat that range as data when reading the linear disassembly. The driver’s entire Mach-O `__text` grew by 912 bytes, from 5,832 to 6,744, because it also lost code. For comparison, the release and Clang driver sections were 6,552 and 6,384 bytes. These include different runtimes and linked functions.

This table can change cache behavior and introduce a data-dependent memory access into arithmetic code. It is an opt-in compiler build, unsuitable as a blanket choice for constant-time code. The new passes recognize specific optimized IR shapes. A missed pattern leaves the ordinary code path in place. A future target without the CRC extension would need a separate feature gate. No CPU dispatch or speculative wide LZ77 match reads were added.

## Validation

[The native checks](check.py) ran the original encoder and decoder for every length from 0 through 4,096 using deterministic noise and overlapping repetitions at distances 1 through 16. All four builds agreed byte for byte. zlib independently decompressed each stream and checked the ordinary and overlapping-table CRCs. The [test driver](check.c) also checks guards, untouched words, rejection of oversized inputs and one corrupted CRC for every length. A separate oracle rebuilt all 512 table entries from the [fixed-code specification](https://www.rfc-editor.org/rfc/rfc1951#section-3.2.6).

[Independent C patterns](patterns.c) were compared with unoptimized Clang for 1,024 inputs across eight builds. Assembly checks cover a changed polynomial, a table write between initialization and use, volatile accesses, an oversized result, a nonadjacent high word and alternative field widths. The earlier reversal tests also passed at `-O2` and `-O3` on 131,072 inputs. A clean patch application and a self-hosted rebuild both reproduced the measured fast benchmark executable byte for byte. These are focused compiler regression checks. An upstream-wide compatibility suite and application workloads beyond this codec remain untested.

## Reproduction

Run in the patched FTLC tree on Apple Silicon with Xcode command line tools, a recent SDK providing `RUSAGE_INFO_V6` and Python 3.10 or later. The included build scripts check the bootstrap checksum, fetch the pinned IR960 checkout when needed, and verify fixture hashes. The native tests need only Python’s standard library. The main run writes `build/m4/native.json`, compiler binaries, benchmark binaries and assembly listings. Files in [results](results/) are the measured snapshot.

```sh
sh study/apple/run.sh
python3 study/apple/ablation.py
```

The default patched compiler is `build/m4/plain`. The fast one is `build/m4/candidate`. Both accept ordinary `-O3`. The build script passes `-DFTL_A64_SELECT_TABLES` when compiling FTLC itself. No defines are required when compiling the application. The archive includes the two compilers under `bin/` as `ftlc-plain` and `ftlc` respectively.

For an optional instruction-by-instruction cross-check after both runs, use Python 3.12 and the packages pinned in [requirements.txt](../requirements.txt).

```sh
python3.12 -m venv build/venv
build/venv/bin/python -m pip install -r study/requirements.txt
build/venv/bin/python study/apple/trace.py
```

[The trace script](trace.py) checks executable hashes, recompiles FTLC’s benchmark with symbols and asserts equality of the entire text section before counting Unicorn callbacks from function entry to return. It uses the existing study’s machine runner only. Neither the old specialized codec nor the cross-target translation path participates in these Apple runs.
