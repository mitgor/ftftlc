# Apple Silicon follow-up on unchanged IR960 gzip

**Use the speed build for throughput.** It retired 26.22% fewer instructions, took 8.09% less time and shrank the linked codec by 4.21% versus the previous FTLC table build. Against Apple Clang `-O3` it was 2.41× as fast with 61.16% fewer retired instructions. **Use the size build for a small code budget.** It cut 1,260 bytes from the previous 4,184-byte codec and still ran 2.29× as fast as Clang.

[Native samples](results/native.json) · [Linked sizes, hashes, symbol offsets and traces](results/code.json) · [Disassemblies](results/asm/) · [Validation](results/check.txt) · [Reproduction](#reproduction)

## Measurements on the M4 Max

Apple M4 Max, macOS 27.2.1, Apple Clang 21.0.0 (clang-2100.5.3.3). All builds compiled the same [driver](../apple/driver.c) with `-O3 -Ibuild`. The control used `/usr/bin/clang` with its normal builtins, native defaults and system libraries. The previous FTLC profile reproduced the earlier experiment's entire `__text` section byte for byte. All four were timed again in the same session.

Each direction processes four 4,096-byte inputs. Each round trip includes four encodes and four decodes. Times are real elapsed microseconds. Counts are rounded medians of hardware instructions retired by the worker.

| Build | Encode instructions | Encode µs | Decode instructions | Decode µs | Round trip instructions | Round trip µs | Middle 50% µs |
|---|---:|---:|---:|---:|---:|---:|---:|
| Apple Clang | 971,752 | 78.52 | 795,970 | 89.71 | 1,767,695 | 168.72 | 166.73–171.76 |
| FTLC previous | 538,274 | 35.86 | 392,126 | 39.98 | 930,477 | 76.19 | 74.65–76.90 |
| FTLC speed | 444,591 | 33.60 | 241,909 | 36.42 | **686,492** | **70.02** | 69.34–70.96 |
| FTLC size | 471,816 | 33.17 | 282,717 | 40.12 | 754,576 | 73.58 | 72.71–74.61 |

The speed build beat both controls in every paired round. The size build beat the previous FTLC in 23 of 24 rounds overall, with a slightly slower median decoder. Instruction savings exceed time savings. For example, the speed decoder retired 38% fewer instructions versus previous FTLC, yet its cycles fell from 121,927 to 111,235. The bit cursor still depends on the loaded code width before the next symbol can be fetched.

[Resident workers](../apple/native.py) warmed both directions. Each timed phase ran 4,096 calls, equivalent to 1,024 corpus passes. The 24 rounds used all compiler permutations, reversed the order for decode and alternated which direction ran first. No samples were removed. The combined statistic uses per-round sums before taking the median. Calls through volatile function pointers kept the work observable. The worker's monotonic clock enclosed only the in-memory batch loop. The parent sampled [Darwin counters](../apple/counters.c) around each command, so the counts include small loop, timer and IPC costs. No overhead was subtracted. See [XNU resource fields](https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/resource.h). Across the combined phases, `ri_pinstructions / ri_instructions` ranged from 98.83% to 99.48%. Scheduling and clock frequency were uncontrolled. Compare within this run.

The [pinned IR960 source](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) has SHA-256 `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Repeated text, compiler C source, i960 compiler bytes and seeded noise produced 80, 1,784, 1,293 and 4,337 bytes respectively. All four streams matched the [published hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json). The scope is the bounded, single-block fixed-Huffman implementation. GNU gzip, dynamic trees, disk I/O, other workloads and other Apple chips remain unmeasured.

## Binary footprint

| Build | Linked codec bytes | Whole program `__text` bytes | Signed executable bytes |
|---|---:|---:|---:|
| Apple Clang | 4,560 | 6,384 | 51,016 |
| Apple Clang with linker dead stripping | 3,772 | 5,596 | 50,752 |
| FTLC previous | 4,184 | 6,744 | 49,936 |
| FTLC speed | 4,008 | 6,600 | 49,936 |
| FTLC size | **2,924** | **5,516** | **49,936** |

The codec span covers every linked `gz_*` function, alignment within that range and FTLC inline tables. In these binaries it starts at the first codec symbol and ends at Clang's `_main` or the end of FTLC's `__text`. Clang's separate constant pool and external `_bzero` implementation are excluded. Its extra `-Wl,-dead_strip` build is a size control only. That option removes unused externally visible helpers. The speed codec is 236 bytes larger than dead-stripped Clang, while the size codec is 848 bytes smaller. The whole program includes each compiler's runtime and the harness. All three FTLC binaries still need three 16 KiB file-backed segments before `__LINKEDIT`. The smaller code **does not shrink the signed FTLC file on disk** for this harness.

[Analysis](analyze.py) verifies the symbol-enabled FTLC builds have identical text to the timed programs. It extracts each codec as a raw ARM64 binary and loads it at a different address in Unicorn with only the codec and test buffers mapped. All four members pass with no external code. The resulting instruction counts exclude the driver. Timings and the compiler comparison above come exclusively from the native runs.

| FTLC trace | Encode | Decode | Repeat round trip | Source | Binary | Noise | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Previous | 538,050 | 391,852 | 115,830 | 246,105 | 218,558 | 349,409 | 929,902 |
| Speed | 444,271 | 241,665 | 51,916 | 194,122 | 164,791 | 275,107 | 685,936 |
| Size | 471,595 | 282,385 | 54,554 | 207,864 | 174,256 | 317,306 | 753,980 |

## Assembly decisions

The [ARM64 backend](../../src/arch/a64/codegen.cpp) lowers recognized IR shapes after optimization. It uses no source names, fixture hashes, external compiler or hand-written codec replacement. The [packed-data pass](../../src/arch/a64/packed.h) reuses the earlier byte-store, prefix-table and shift-loop analyses from the other targets. The [inliner](../../src/ir/inline.cpp) keeps multiply referenced loop bodies shared at call sites outside loops. This leaves one CRC helper in both new profiles.

**Decode output.** A cursor proof checks all stores, initial clearing and control-flow joins. When the destination lane is already zero, a byte store suffices. For back-references with distance at least eight, valid history, bounded indices and more than eight bytes remaining, a 64-bit load and store replace eight scalar copies. The next partial word is cleared before the wide store restores its prefix. A scalar tail preserves the final live values. Short overlapping distances stay scalar. In the [speed disassembly](results/asm/speed.asm) the copy at `0x100002228` is guarded by comparisons including `CCMP`.

```asm
ldr  x5, [x2, w5, uxtw]
add  w4, w8, #0x8
and  w30, w4, #0xfffffffc
str  wzr, [x2, w30, uxtw]
str  x5, [x2, w8, uxtw]
```

The trace contains 9,184 `STRB` outputs. The other 7,200 bytes came from 900 wide copies. Decoder `ORR` executions fell from 16,656 to 1,213. Testing the literal range first also avoids repeating the end-marker comparison. The fixed table still uses `LDRH`, then `ADD w13, w13, w7, LSR #12` to advance the bit position.

**Match search and field widths.** Peel the initial byte comparison, reject immediate mismatches and move the two length bounds outside the remaining scan. This retains bytewise reads and avoids speculative overreads. The remaining loop has two indexed `LDRB` operations and a single length test. Encoder `CMP` executions fell from 84,447 to 63,669 across all changes. The compiler replaces eligible variable shift loops with a clamped bit length. For the threshold eight case the emitted sequence is

```asm
orr  w9, w24, #0x10
clz  w9, w9
mov  w10, #0x1d
sub  w25, w10, w9
```

Setting bit four forces a minimum result of two on this loop path. The earlier guard still handles the one-bit result. The threshold four case uses `#8` and `30`. Both paths together execute 998 `CLZ` instructions. Folding split reversals lets a nine-bit field use `RBIT` and `LSR #23`.

**CRC.** [Clang's assembly](results/asm/clang.asm) vectorizes table initialization but retains a dependent table load per byte in the update loop. The previous FTLC already recognized IEEE CRC-32. The [speed pass](../../src/arch/a64/crc32.h) now processes 32 bytes per bulk loop, using two `LDP` instructions and four chained `CRC32X` operations. The scalar tail and observable table writes remain. This reduces load and loop bookkeeping, while each CRC still depends on the previous accumulator. [Arm's CRC definitions](https://arm-software.github.io/acle/main/acle.html) distinguish IEEE CRC-32 from CRC-32C.

**Size trade-off.** The compact profile checks all 512 table entries before representing them as 32 halfwords plus a reversed suffix. It extracts width from the base row before finishing the suffix. This removes 960 table bytes at the cost of 5,992 more `RBIT` executions in decode. It keeps an eight-byte CRC step and [merges equivalent terminal bit stores](../../src/arch/a64/field_tails.h). In the [size build](results/asm/size.asm) the symbol writer occupies 172 bytes versus 344 in the speed build. Both table profiles use data-dependent lookup addresses.

## Reproduction

The standalone Apple patch applies to [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). The bundle already contains patched sources and benchmark inputs. Run from the project root on Apple Silicon with Xcode command line tools and Python 3.12.

```sh
python3.12 -m venv build/venv
build/venv/bin/python -m pip install -r study/requirements.txt
sh study/arm64/run.sh
```

[Build script](build.sh) verifies the FTLC bootstrap checksum and enables IR verification with caches disabled. All profiles enable `FTL_A64_SELECT_TABLES`. Both new compilers add `FTL_A64_PACKED` and `FTL_A64_SHARE`. Speed adds `FTL_A64_UNROLL`. Size adds `FTL_A64_TINY`. These are opt-in compiler build switches. Applications still use ordinary `-O3`. Outputs are in `build/arm64`. The executable compilers are `prev`, `speed` and `size`. Run the following to compile an application with the fast profile.

```sh
build/arm64/speed -O3 -Ibuild study/apple/driver.c -o build/arm64/speed-run
```

The self-hosted speed compiler reproduced the benchmark executable byte for byte. Clean-source builds with the standalone patch also reproduced the three FTLC benchmark executables. [Validation](validate.py) compares lengths 0 through 4,096 against Clang, decompresses the reference streams with zlib and checks CRC aliasing, corruption handling and buffer guards. [Additional probes](probes.c) exercise 20,480 periodic round trips, zeroed final-word padding, all 288 symbols at 32 offsets, alternate prefix and width loops and observable side effects. Eight assembly tests cover recognition boundaries including volatile accesses and polynomial changes. This is a focused compiler experiment. The full upstream regression suite has not been run.
