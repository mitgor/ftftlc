# Faster gzip code from FTLC

> These studies predate the FTFTLC rename and retain historical build names. See the [0.5.0 comparison of FTFTLC, FTLC, Clang and GCC](release05/results.md) for the release results. The [Apple Silicon](apple_descent/results.md) and [Windows x64](windows/descent/results.md) follow-ups cover heapsort and block SAD on newer builds.

> The [latest LX6 and LX7 study](lx/README.md) applies the Apple Silicon and ESP32-C3 work to Xtensa. It compares new speed and size profiles against the earlier builds, GCC and Clang.

> The [new ESP32-C3 study](rv32/README.md) carries the Apple Silicon work to RV32IMC and compares three smaller FTLC builds against fresh GCC and Clang results.

> The [Apple Silicon follow-up](arm64/README.md) compares the previous table build with faster and smaller ARM64 builds and a fresh Apple Clang run on the same M4 Max.

> The [second IA-32 study](x86/README.md) reduces both executed instructions and compact binary size on 386, 486 and Pentium. It includes the latest FTLC, GCC and Clang results.

> The [Nordic Cortex-M follow-up](nordic/README.md) reduces instructions and linked size on M0, M4 and both M33 configurations. It compares speed and size options with GCC and Clang.

> The [Xtensa LX6 and LX7 follow-up](xtensa/README.md) compares four FTLC speed and size options on ESP32 and ESP32-S3. It includes a smaller-than-GCC profile, instruction traces and linked sizes with and without section garbage collection.

> The [ESP32-C3 assembly follow-up](c3/README.md) reduces both executed instructions and linked size, with three speed and size options on the unchanged codec.

> The [ESP32 and Nordic follow-up](mcu/README.md) compares unchanged gzip across seven core configurations, including separate nRF5340 application and network profiles. It includes executed instructions, estimated cycles, code size and compiler patches.

> The [IA-32 follow-up](ia32/README.md) compares processor-specific FTLC, GCC and Clang builds on unchanged gzip. It includes a new FTLC exporter and trace-driven cycle estimates for the 386, 486 and Pentium.

> The [Apple Silicon follow-up](apple/README.md) measures the current compiler with unchanged gzip and native Apple Clang `-O3`. The results below are the earlier cross-target snapshot. Its Apple `opt` variant used only the bit-reversal optimization. Use the original study archive or the follow-up’s `rbit_only` compiler to reproduce that variant.

**On the M4 Max, a compiler-only change removed 126,804 of 1,541,035 instructions (8.23%) across four gzip round trips.** The same input C and optimization level were used. A separate, opt-in change to the codec brought the total to 956,198 (37.95% below the original). The larger reduction depends on this particular fixed-Huffman format.

The practical choice is to try the compiler patch for existing AArch64 code that reverses bits with masks and shifts. Use the table-based codec only for the bounded format below. On 32-bit machines, start with the freestanding object experiment and measure flash, RAM and timing on the intended board before adopting it.

[Instruction counts and sizes (CSV)](results/summary.csv) · [Per-input counts and instruction mix](results/counts.json) · [Xtensa trace totals](results/esp.json) · [Direct compiler controls](results/controls.json) · [M4 Max samples](results/native.json) · [Reproduction](#reproduction)

## What ran

The baseline is [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). The workload and reference hashes come from [IR960 revision 34ad679](https://github.com/mitgor/ir960/tree/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip). IR960 itself pins FTLC 0.5.8. The study uses its workload and verification method with the newer frontend.

[IR960's codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) implements a gzip member with one final fixed-Huffman DEFLATE block, greedy LZ77, a 1,024-bucket last-position table, maximum match length 258, a gzip header and an IEEE CRC-32 and length trailer. Each call processes at most 4,096 bytes. The decoder is for bounded benchmark data. It does not handle arbitrary gzip streams, dynamic trees or untrusted input. These numbers do not measure the GNU gzip CLI or zlib's compressor. See the [DEFLATE fixed codes](https://www.rfc-editor.org/rfc/rfc1951#section-3.2.6) and [gzip member format](https://www.rfc-editor.org/rfc/rfc1952#section-2.3).

Each input is exactly 4 KiB. Repeated text produced 80 bytes, compiler C source 1,784, the self-hosted i960 compiler prefix 1,293 and seeded noise 4,337. All variants reproduced the same 7,494 bytes from 16,384 input bytes. [prepare.py](prepare.py) builds the original self-host compiler as a host program, then feeds it its own source. It checks the entire 16,744-byte i960 result and the four input hashes. No external RTEMS workspace is needed.

| Variant | Apple Silicon | All 32-bit targets |
|---|---|---|
| base | Checksum-verified release, original C | Release SSA, experimental bridge, original C |
| opt | Patched compiler, original C | Patched SSA, same bridge, original C |
| tuned | Patched compiler, specialized C | Patched SSA, same bridge, specialized C |
| codec / fixed | Apple Clang directly on original / specialized C | Target Clang or GCC directly on original / specialized C |

The new optimization is part of the AArch64 compiler. The [target list](../src/targets.h) and [upstream build matrix](../docs/build.md) have no i386, Thumb, Xtensa or RV32 code generator. The 32-bit results come from actual target binaries using an experimental path from FTLC SSA through [bridge.py](bridge.py) and a second compiler. They demonstrate that the optimization transfers to these targets. They do not establish native FTLC support for those ABIs.

## Dynamic instructions

Each pair is **compression / decompression**, summed over the four members. Percentages use the sum of both directions relative to the original for that target. Counts include helper calls and returns, header, trailer, hashing, CRC and any dynamic table initialization. The harness, file I/O, boot and compiler are excluded. Compare variants within one row. An instruction can do different amounts of work on different machines.

| Target | Original | Reversal pass | Reduction | Pass plus fixed codec | Reduction |
|---|---:|---:|---:|---:|---:|
| Apple AArch64 | 739,274 / 801,761 | 667,978 / 746,253 | 8.23% | 577,625 / 378,573 | 37.95% |
| 80386 | 986,244 / 973,242 | 887,654 / 848,588 | 11.39% | 718,710 / 466,296 | 39.52% |
| 80486 | 986,244 / 973,242 | 887,654 / 848,588 | 11.39% | 718,710 / 466,296 | 39.52% |
| Pentium P5 | 986,244 / 973,242 | 887,654 / 848,588 | 11.39% | 718,710 / 466,296 | 39.52% |
| ESP32 LX6 | 901,861 / 823,059 | 776,185 / 683,921 | 15.35% | 650,160 / 440,072 | 36.80% |
| ESP32-C3 RV32IMC | 818,322 / 924,948 | 727,629 / 742,412 | 15.67% | 585,492 / 414,320 | 42.65% |
| nRF51822 M0 | 970,269 / 1,249,793 | 858,149 / 1,094,365 | 12.05% | 836,770 / 510,030 | 39.34% |
| nRF52832 / 52840 M4 | 702,741 / 648,606 | 655,409 / 647,665 | 3.57% | 590,774 / 388,207 | 27.56% |
| nRF5340 M33 | 702,741 / 648,606 | 655,409 / 647,665 | 3.57% | 590,774 / 388,207 | 27.56% |

The pass helps most when many symbols need reversing. On Apple, the repeated text round trip improved by just 0.4%, compared with 11.6% for noise. **The x86 repeated-text decoder regressed** from 117,629 to 120,827 instructions (+2.72%) and its round trip cost 1.3% more. The specialized version used fewer instructions in each direction on every measured member.

For historical context only, the [IR960 compact receipt](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/compact.json) reports 473,962 / 309,434 on this workload. That is a different ISA and an existing RTEMS emulator measurement. Its [design notes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/results/jt-sprint.md) prompted the private-scratch experiment here.

## Apple hardware cross-check

These are native macOS 27.2.1 runs of the same three FTLC Mach-O executables, measured separately from emulation. The harness warms up with four checked round trips. It then times 2,048 calls in each direction using CLOCK_MONOTONIC. One whole-process warmup per variant is discarded, then 15 samples rotate the starting variant. The combined column is the median of each run's sum. The two phase medians need not add to it.

| M4 Max | Encode ms | Decode ms | Combined ms | Process instructions retired | Fewer retired |
|---|---:|---:|---:|---:|---:|
| Original | 40.704 | 57.821 | 98.004 | 804,950,795 | — |
| Reversal pass | 41.404 | 51.268 | 92.787 | 739,776,119 | 8.10% |
| Pass plus fixed codec | 37.755 | 42.032 | 79.773 | 504,744,066 | 37.30% |

The pass reduced median combined time 5.3% and decode time 11.3%. **Encoding alone took 1.7% longer at the median.** Its interquartile ranges overlapped (39.74–42.56 ms original, 38.93–41.73 ms patched). There is no reliable encoder throughput win from RBIT alone in this sample. The fixed codec reduced combined time 18.6%. Core placement, background load and frequency were uncontrolled.

The macOS `/usr/bin/time -l` counter includes process startup, checks, I/O and timing loops. The emulated difference predicts 126,804 × 512 = 64,923,648 fewer instructions for the timed loops. The measured median process difference was 65,174,676. The agreement is useful because the two methods have different boundaries. [Raw timing and counter samples](results/native.json)

## From SSA to machine instructions

### AArch64

Upstream already narrows recognized packed-word byte extractions in [prepare_codegen.cpp](../src/ir/prepare_codegen.cpp). The release dump of `gz_byte` is a zero extension, address addition and unsigned byte load. Reimplementing that IR960 idea would double-count an existing improvement.

The missed pattern reverses neighboring bits, then pairs, then nibbles in the low halfword. Three stages have the form `((x & m) << k) | ((x >> k) & m)`, with masks 0x5555, 0x3333, 0x0f0f and shifts 1, 2, 4. After those stages the low byte is the bit reversal of the original low byte. Swapping the two low bytes gives the reversed low halfword. A 32-bit RBIT followed by a logical shift of 24 or 16 yields those exact values for any high input bits. RBIT reverses bit positions, whereas REV swaps byte positions. [Arm A64 ISA overview](https://developer.arm.com/-/media/Files/pdf/graphics-and-multimedia/ARMv8_InstructionSetOverview.pdf#page=23)

The [late pass](../src/ir/prepare_codegen.cpp) verifies operation, width, constants and operand identity. It also recognizes an input mask pushed into the first left arm, requiring exactly the intersection of the two masks. A distributed 9-bit extraction can keep the high bit alive separately. Tracing output bit 15 through the three swaps gives input bit 8, lowered to a shift and mask. Other uses survive and the [pipeline](../src/ir/pipeline.cpp) removes dead nodes. No function name, codec digest, memory rewrite or assumed input range is used by this pass. [A64 emission](../src/arch/a64/codegen.cpp) uses the existing RBIT encoder and normal register allocation.

In the 8-bit path for symbols 280 and above, the original instruction at 0x1000028ac starts a sequence of 13 operations. Each of three stages uses MOV, two ANDs and ORR, followed by a final AND. Here is the full replacement from the Mach-O disassembly, with instruction words in hexadecimal.

```asm
10000274c: 5ac00129    rbit w9, w9
100002750: 53187d29    lsr  w9, w9, #24
```

This saves 44 instruction bytes at that site. Across both directions the executed AND count fell from 184,289 to 97,997, with 13,847 RBIT executions. Branch-and-link stayed at 5,973. Thus helper elimination cannot explain the first gain. The 9-bit decoder still uses RBIT, LSR, UBFIZ, UBFX and ORR because the even portion feeds other users. A future combine must price those shared uses. The [Apple ABI](https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms) remains unchanged.

### 80386, 80486 and first-generation Pentium

Each build uses a separate Clang CPU selection, a flat 32-bit address space, stack arguments and EAX return. The three .text hashes match for every FTLC variant. All three are run in Unicorn x86-32. No claim is made that Unicorn enforces individual 386/486/P5 feature sets. Disassembly inspection found scalar integer operations including MOVZX, IMUL, SETcc and shifts through CL. There is no CMOV, BSWAP, SSE or MMX dependency in these images. The release x86-64 backend assumes a different ABI and much newer ISA features. [Intel 80386 reference](https://www.bitsavers.org/components/intel/80386/230985-001_80386_Programmers_Reference_Manual_1986.pdf#page=65) · [FTLC installation requirements](../docs/install.md)

The standalone `gz_rev` object shows the price of table addressing. After loading EAX, `0f b6 c8` zero-extends AL into ECX. The seven-byte `0f b6 89 44 2a 01 00` reads a byte from 0x12a44 + ECX. A second lookup uses AH, the two halves are shifted and ORed, then SHR uses CL. Inlined constant-width uses can drop a lookup. Across both directions MOVZX rose from 125,164 to 142,224, but AND fell from 187,158 to 99,560 and SHR from 131,376 to 87,594. In the specialized build PUSH fell from 41,843 to 64 as the helper call structure changed.

For a 386, compare indexed table reads with the arithmetic sequence across different memory wait states. For a 486, include table placement and conflict effects in its unified cache. On P5, independent operations may pair across the U and V pipelines, while dependent address calculations and CL shifts constrain scheduling. Equal instruction streams give no estimate of these cycle differences. [Intel i486 reference](https://bitsavers.org/components/intel/80486/i486_Processor_Programmers_Reference_Manual_1990.pdf#page=29) · [Intel Pentium pipeline discussion, chapter 2](https://www.bitsavers.org/components/intel/MMX/243006-001_Intel_Architecture_MMX_Technology_Developers_Manual_Mar1996.pdf#page=15)

### ESP32 families

The original [ESP32 has Xtensa LX6 cores](https://documentation.espressif.com/ESP32_datasheet_en.pdf#page=26). The [ESP32-C3 uses RISC-V](https://documentation.espressif.com/ESP32-C3_Datasheet_en.pdf#page=33). They require different binaries. No S3, C6 or radio stack was measured.

* **LX6.** The freestanding harness uses GCC's call0 ABI throughout, stack in DRAM and code in IRAM. The reversal routine uses L32R for the table address, EXTUI twice for indices, two 16-bit ADD.N operations and two L8UI reads. The two shifts and OR reconstruct the needed lanes. Across the codec L32R fell from 57,202 to 13,887 as mask literals disappeared, while L8UI rose from 98,244 to 112,091. LOOP performs repeat control in hardware. The first reset stub left exception mode enabled, loop bodies ran once and the CRC check against zlib failed. Those counts were discarded. [esp.S](esp.S) clears exception mode and synchronizes before calling C. This image is for the simulator, with no ESP-IDF bootloader or windowed-ABI interoperation.
* **C3.** The RV32IMC build uses an ILP32 ABI, a table base materialized by LUI/ADDI and LBU loads. The disassembler's `zext.b` here is an alias for ANDI with 255 (0x0ff57613). No bit-manipulation extension is needed. Executed compressed left shifts fell from 113,898 to 62,671. Halfword table reads and byte stores appear in the specialized decoder. A compressed 16-bit instruction and a 32-bit instruction each count once. [RISC-V compressed extension](https://docs.riscv.org/reference/isa/unpriv/c-st-ext)

### Nordic Bluetooth MCUs

The representative cores are the [nRF51822 Cortex-M0](https://www.nordicsemi.com/Products/nRF51822), [nRF52 Cortex-M4 family](https://docs.nordicsemi.com/r/bundle/struct_nrf52/page/struct/nrf52.html) and [nRF5340 Cortex-M33](https://docs.nordicsemi.com/r/bundle/ps_nrf5340/page/chapters/soc_overview/doc/soc_overview.html). These runs exercise integer Thumb code. They exclude peripherals, interrupts, Bluetooth stack, flash timing and power use.

* M0 loads the table pointer PC-relative, extracts indices with UXTB and reads bytes with LDRB. The compiled `gz_rev` uses 12 instructions including BX LR. Extra data traffic matters. The pass raises STR executions from 102,471 to 112,014 even as it reduces total instructions.
* M4 and M33 have identical .text here. Their corresponding function starts `fa90 f0a0 RBIT r0,r0`, then LSRS, RSB.W, LSRS and BX LR. LLVM already selected RBIT 9,703 times in the baseline, including all 6,933 decoder reversals. The new pass gets to 13,847 and saves only 941 instructions in decoding. The specialized decoder removes much of the conditional work instead. IT executions across both directions drop from 55,021 to 941.
* A single separate input, compressed output, restored output and scratch set consumes 20 KiB before the stack. A 16 KiB nRF51 configuration cannot hold that layout. Reuse the input area for restored bytes after compression, then reduce or stream buffers before attempting a device build. Keep constant tables in read-only storage and measure flash waits. [Nordic nRF52 CPU documentation](https://docs.nordicsemi.com/r/bundle/ps_nrf52832/page/cpu.html)

## What the specialization costs

[The fixed-codec generator](specialize.py) starts from the hash-checked IR960 C. It precomputes the 256-word reflected CRC table, a 288-entry encoding table and a 512-entry nine-bit lookahead table. Each halfword packs the value in nine bits and the width above it. The generator verifies that the decode prefixes partition all 512 keys. Reserved codes still reach the decoder's existing rejection check. It hoists the maximum match bound out of the byte loop, stores decoded bytes directly, and zeroes only the last partial word's unused lanes on success. Forward, byte-at-a-time copies preserve overlapping back references, including distance one. This follows the ideas in [IR960's tuned gzip study](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/tuned.md).

The experiment assumes disjoint buffers, valid internal symbol indices, private scratch and the bounded encoder/decoder entry points. Scratch contents after return and partially written bytes on failure may differ. The standalone helpers are internal to this experiment. Initializing a constant table at build time changes the work per call. The extra gain includes this change, the new output loop, table dispatch and different inlining. It cannot be attributed to the compiler patch alone.

| Target | Unique executed instruction bytes, base → opt → tuned | Text + read-only bytes, base → opt → tuned |
|---|---:|---:|
| Apple | 3,592 → 3,188 → 2,728 | 8,129 → 7,617 → 9,848 |
| x86-32 | 3,429 → 3,191 → 2,772 | 7,091 → 6,980 → 8,040 |
| LX6 | 3,037 → 2,620 → 2,303 | 6,370 → 5,954 → 7,402 |
| RV32IMC | 3,320 → 2,974 → 2,478 | 6,636 → 6,308 → 7,398 |
| M0 | 3,392 → 3,178 → 2,482 | 7,284 → 7,160 → 7,816 |
| M4 / M33 | 3,428 → 3,372 → 2,794 | 7,404 → 7,356 → 8,110 |

The right column is a section sum. Apple includes the harness and runtime in `__text` and `__const`. Other rows cover the codec ELF text and read-only tables, including literal pools in code. The LX6 linker places the tables in DRAM for the experiment. Read-only here describes use, not flash placement. The sum excludes file headers, section gaps, other sections, stacks and buffers. Unique executed bytes count each encountered instruction address once across all calls. A smaller hot path can coexist with a larger stored image. The pass alone shrank both metrics in every row. The specialized version increased stored bytes over the original in every row.

## Independent compiler controls

Totals below use the same test data, calls and counters, bypassing the SSA bridge and feeding the C directly to the target compiler. Both C variants were measured. On Apple the control is Apple Clang 21 with generic Armv8-A, SHA3 instructions disabled because the emulator rejected BCAX. The other controls use the same freestanding cross flags as the bridge. These are configuration-specific controls. In particular, an optimizer that sees FTLC's already inlined SSA encoded in C can make different decisions about vectorization, aliasing and register pressure than when starting with the original functions.

| Target | Direct original C | Direct fixed C | FTLC path fixed C |
|---|---:|---:|---:|
| Apple | 1,771,036 | 1,334,006 | 956,198 |
| x86-32 | 2,825,818 | 1,976,831 | 1,185,006 |
| LX6 | 2,245,603 | 1,655,124 | 1,090,232 |
| RV32IMC | 2,296,095 | 1,572,203 | 999,812 |
| M0 | 2,726,155 | 1,753,739 | 1,346,800 |
| M4 / M33 | 1,552,542 | 1,175,371 | 978,981 |

Direct Clang on M4/M33 decodes the specialized source in **352,170** instructions versus **388,207** through the bridge. Prefer that control for a decode-only workload if board timing and footprint agree. The FTLC path wins the aggregate there through compression. The [full controls](results/controls.json) include per-member results and code sizes.

## Measurement and validation

* [bench.py](bench.py) maps linked Mach-O segments or ELF allocated sections, initializes the target calling convention and counts Unicorn instruction callbacks from function entry until return to a sentinel. Every observed instruction address is checked against the text section. Capstone decodes the actual bytes at those PCs. For Thumb, conditional execution follows Unicorn's hook semantics. These counts describe the model and are not calibrated hardware PMU counts. Only Apple also has hardware samples.
* [esp.py](esp.py) runs [Espressif QEMU](https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/tools/qemu.html) with the ESP32 machine, one guest instruction per translation block and chaining disabled. It parses executed blocks, requires eight calls in the expected order, checks entry addresses, excludes the caller and reads back results with QMP. The [link script](esp.ld) separates the codec and harness. The trace is temporary. [QEMU logging options](https://www.qemu.org/docs/master/system/qemu-manpage.html)
* The bridge accepts three exact SSA byte streams. It reconstructs parallel copies on phi edges, keeps unsigned operations modulo 32 bits and preserves the signed bounded loop comparisons. For this reviewed code the wide computations are addresses or bounded indices. The only merged 64-bit store is the header and the 128-bit zero stores clear scratch. They become aligned 32-bit stores. The three global indices of the specialized dump are mapped to regenerated tables. M4/M33 use the bit-reverse intrinsic. The other 32-bit builds use a 256-byte reverse table, with unused portions removed by the target compiler. FTLC's diagnostic dump omits information needed for general conversion. An unknown dump fails closed.
* Each primary and control build checks every compressed SHA-256 against IR960 and checks zlib output plus its own decode. The Unicorn runner additionally verifies system gzip output. [test.py](test.py) compares both optimization levels against an independent Clang -O0 oracle on all 65,536 low-halfword inputs plus 65,536 full-width values, seven expressions each. Three near misses change a mask, shift or source operand. It also checks IR selection and rejects an altered SSA dump.
* [Boundary results](results/tests.json) cover 175 cases per variant on eight Unicorn configurations, totaling 4,200 additional round trips and 4,200 flipped-CRC rejections. Cases cover empty members, tails, 257–260-byte boundaries, distances one through eight and 4 KiB input. Streams agree across the three variants, with guard and padding checks. LX6 has the four measured cases per build only. A self-hosted rebuild of the candidate reproduced the optimized benchmark byte for byte with the same executable name. No physical 32-bit targets were accessed.

## Reproduction

Run at the FTLC source root on Apple Silicon. The recorded environment used Xcode command line tools with Apple Clang 21, Homebrew LLVM and LLD 23.1.8, Python 3.12, Xtensa GCC 14.2.0 (esp-14.2.0_20241119) and Espressif QEMU 9.0.0 (20240606). The [bootstrap](build.sh) checks the upstream compiler checksum before execution. [esp-tools.sh](esp-tools.sh) verifies the two archive hashes from [ESP-IDF v5.4.2](https://github.com/espressif/esp-idf/blob/v5.4.2/tools/tools.json). Generated binaries stay under `build/`.

```sh
# With llvm and lld installed through Homebrew
export LLVM_BIN="$(brew --prefix llvm)/bin"
export LLD="$(brew --prefix lld)/bin/ld.lld"
python3.12 -m venv build/venv
. build/venv/bin/activate
python -m pip install -r study/requirements.txt
sh study/esp-tools.sh
study/run.sh
```

For just the Apple experiment, use the same Python environment, omit the Xtensa downloads and run the following.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
study/build.sh
python study/bench.py apple
```

The full run writes `build/summary.csv`, detailed JSON, three SSA dumps, translated C, the specialized `build/fixed.c`, linked images and disassemblies. The [snapshot](results/) is kept separate. Compare counts and section hashes with the same tools. Hardware timings vary. A different FTLC revision requires reviewing the new SSA, especially pointer widths, new operations and globals, before updating the three accepted hashes.

For an existing Apple project, compile the same sources and flags with `build/ftlc-a64-macos` and `build/candidate` and compare the linked disassemblies. The pass is enabled on the optimized A64 path and does not rewrite existing binaries. To port this beyond the three reviewed dumps, first add a typed, versioned export with data layouts, relocations, volatile and alias metadata. Test the target ABI against independently built callers. The highest-value next measurements are matched ROM/RAM placement on the MCUs and a mixed memory/ALU profile on real 386, 486 and P5 hardware.
