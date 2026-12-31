# ESP32-C3 after the Apple Silicon study

This page records the earlier gzip profile comparison. The [current ESP32-C3 study](../c3_words/README.md) covers the updated fast profile across all five workloads.

**Choose compact for a C3 firmware build.** It runs the four round trips in 948,129 instructions with 3,638 bytes of code and constants. Compared with the previous fast FTLC profile that saves 45,576 instructions and 4,426 bytes. Against GCC and Clang it uses fewer instructions and fewer bytes with either link policy. Fast minimizes instruction count. Tiny saves another 600 bytes of full code at the cost of 36,822 instructions compared with compact.

[Results CSV](results/summary.csv) · [Per-input counts and hot addresses](results/results.json) · [Disassemblies](results/asm/) · [Checks](results/check.txt) · [Tool versions](results/versions.json) · [Reproduction](#reproduction)

## What ran

All seven builds used the same [IR960 gzip source](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) at SHA-256 `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Each encode or decode column covers four separate 4,096-byte inputs. Repeated text, compiler source, i960 compiler bytes and seeded noise compressed to 7,494 bytes in total. The codec emits a fixed-Huffman DEFLATE block per member. The numbers cover that implementation, including table setup and nested calls, and exclude I/O and startup. General GNU gzip and dynamic Huffman trees were outside the benchmark.

The previous FTLC fast and small profiles reproduced the archived linked code and constants byte for byte. GCC 14.2.0 from Espressif and Clang 23.1.8 compiled the C directly at `-O3` for RV32IMC, ILP32, strict alignment, freestanding, no PIC, no strict aliasing and separate sections. FTLC `-O3` used its experimental ILP32 integer frontend, optimizer and [MCU exporter](../../src/arch/ia32/export.cpp) with LLVM 23.1.8 `llc -O3` for instruction selection and register allocation. All used LLD 23.1.8 with relaxation.

| Build | Encode | Decode | Instructions | Estimated cycles | Code | Constants | Total bytes | Live bytes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GCC | 1,263,874 | 896,216 | 2,160,090 | 2,472,982 | 4,178 | 0 | 4,178 | 3,570 |
| Clang | 1,280,164 | 1,015,931 | 2,296,095 | 2,576,900 | 3,764 | 0 | 3,764 | 3,338 |
| FTLC previous fast | 610,677 | 383,028 | 993,705 | 1,196,574 | 3,584 | 4,480 | 8,064 | 7,272 |
| FTLC previous small | 631,093 | 403,444 | 1,034,537 | 1,237,406 | 3,584 | 1,408 | 4,992 | 4,200 |
| **FTLC fast** | **508,275** | **347,101** | **855,376** | **1,016,673** | 3,418 | 4,384 | 7,802 | 7,138 |
| **FTLC compact** | 534,149 | 413,980 | 948,129 | 1,134,410 | 3,286 | 352 | 3,638 | 2,964 |
| **FTLC tiny** | 570,971 | 413,980 | 984,951 | 1,190,803 | **2,686** | 352 | **3,038** | **2,818** |

Total bytes include linked `.text` and `.rodata` with all 14 exported codec functions. Live bytes use a second link with `--gc-sections` retaining the encoder, decoder and dependencies. Both measurements exclude working buffers, segment gaps, metadata and unrelated firmware. For example, the tiny ELF container itself is 11,852 bytes. File sizes and hashes are in the CSV. Instruction counts are from the full link. Both link layouts passed the corpus checks.

Fast cut executed instructions by 13.92% and linked bytes by 3.25% versus prior fast. It beat that baseline on all eight input and direction pairs. Compact cut instructions by 8.35% and size by 27.12% versus prior small. Its decoder alone costs 30,952 more instructions than prior fast. Tiny beats prior fast by only 0.88% in combined instructions, while reducing the footprint by 62.33%. The speed profile is considerably larger than GCC and Clang. Both smaller profiles beat both direct compilers on every input and direction.

## What transferred from ARM64

The [C3 core](https://documentation.espressif.com/esp32-c3_technical_reference_manual_en.pdf#page=31) is a four-stage, in-order, scalar RV32IMC implementation. The compiler reuses the control-flow proofs and adapts the emitted code to this ISA. It avoids relying on ARM CRC, RBIT or unaligned 64-bit loads. Each compressed RISC-V instruction counts once. See the [RISC-V compressed extension](https://docs.riscv.org/reference/isa/unpriv/c-st-ext).

### Bound match scans once

The old match loop did address arithmetic for two indexed byte loads and tested two length conditions for each matched byte. The new selector peels the first comparison. For a surviving pair it computes the remaining limit once with the input index incremented in wrapping 32-bit arithmetic. It checks four lanes per group with immediate displacements. Branches after each pair preserve the first mismatch and prevent a speculative read beyond it. The residual loop covers the final zero to three bytes. The fast encoder's block function fell from 374,235 to 283,852 instructions across the changes.

From [fast at 0x10640](results/asm/fast.asm), the first two lanes are

```asm
lbu  a5, 1(a2)
lbu  a6, 1(a3)
bne  a5, a6, 0x1069a
lbu  a5, 2(a2)
lbu  a6, 2(a3)
bne  a5, a6, 0x10698
```

Four equal lanes take 17 instructions in steady state, including the pointer increments and loop test. The loop entry, mismatches and residual path have separate costs.

### Exploit forward copies and literal frequency

The [shared append proof](../../src/arch/mcu/append.h) establishes the cursor and the initial zero lanes, verifies the only escaping loop value and rejects interfering writes. A guarded path requires positive count, valid previous history and indices small enough to avoid wrapping. It handles a distance of one by storing each byte before reading its successor. At `0x10bec` the first three pairs have a counter or pointer update between the load and its use.

```asm
lbu  s6, 0(s3)
addi s2, s2, -4
sb   s6, 0(s4)
lbu  s6, 1(s3)
addi s4, s4, 4
sb   s6, -3(s4)
```

A final byte loop clears the unused lanes in the last word. On a failed guard the scalar path remains. Testing the literal range first skips the end-marker and rejection checks for ordinary literals. The fast unpacker fell from 284,368 to 249,353 instructions. Across the entire workload taken transfers fell from 85,626 to 66,762 and immediate load dependencies from 31,617 to 27,773.

### Reduce constant storage and shorten table dependencies

The CRC initializer is checked for XOR linearity over every index. Eight 32-bit basis values replace 32 stored words. Starting with two initialized entries, each doubling reconstructs the next half from the first half and one basis value. Stores still populate all 256 caller-visible entries. Fast also keeps three extra 1,024-byte CRC slices. Compact and tiny update one aligned word at a time through the caller's table, with shifts scheduled after the table loads. The original byte tail is retained.

Compact and tiny factor the 512-entry paired decoder into 32 halfwords and a suffix reconstructed through the existing byte reversal table. After proving equal widths on all rows, the selector uses the prefix width directly. At [0x109d2](results/asm/compact.asm) an aligned `LHU` fetches the base and an `LBU` supplies the reversed suffix. The same `SRLI` result drives the suffix shift and bit cursor. The 352 constant bytes comprise 256 reversal bytes, 64 prefix bytes and 32 CRC basis bytes. The decoder uses data-dependent lookup addresses.

### Share code and fold addresses

The [inliner](../../src/ir/inline.cpp) checks for acyclic callers of loop functions and limits repeated copies of branchy helper bodies there. Tiny also shares larger loop callees and uses the [ARM64 terminal field-store merger](../../src/arch/a64/field_tails.h) before recording natural word alignment. For a bounded reversal index in one byte page, the selector folds the index bias into matching high and low relocations. The resulting straight-line access uses `LUI`, `ADD`, `LBU`. The guards constrain the transform to a proven range and preserve the original masked fallback. A shift-loop rewrite tested during development added instructions on this target and was dropped.

## How to interpret cycles and tests

The [tracer](../mcu/trace.py) counts Unicorn RV32 instructions from entry through the return sentinel. The [cycle estimate](../mcu/model.py) uses the earlier warm-memory model, one cycle per instruction, two extra per taken transfer and one extra per immediate load dependency. For fast this gives 855,376 + 2 × 66,762 + 27,773 = 1,016,673. Branch penalties, flash/cache behavior, multiplier timing and interrupts can change real performance. No ESP32-C3 hardware timing was collected.

[Checks](results/check.txt) include 277 differential gzip cases per full ELF, byte-identical streams against GCC, zlib decompression, corrupted checksums, guard bytes, direct CRC results and all table entries. Memory hooks verified natural alignment on the four inputs for both links. Each new profile also passed 9,216 symbol and cursor combinations, 44 overlapping CRC input/table cases, 4,864 bounded prefix tests including a store-bearing near miss, zero and nonzero fills, and seven independent 260-case kernels. A clean application of the cumulative compiler patch reproduced the three new LLVM IR outputs. The exporter remains experimental and restricted to reviewed freestanding integer kernels with naturally aligned word buffers. No general upstream compatibility claim is implied.

## Reproduction

The bundle contains patched sources based on [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a), the unchanged fixture, compiler, linked RV32 images, assembly and saved instruction edges. On Apple Silicon with LLVM and LLD installed, run from the project root. The [script](run.sh) obtains the pinned GCC toolchain and checksum-verified FTLC bootstrap if absent.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh study/rv32/run.sh
```

Set `LLVM_BIN` and `LLD` to override tool discovery. To verify the saved measurements without rebuilding, run `python3 study/rv32/replay.py` with the Python dependencies installed. Rebuild uses the same [compiler and link commands](../c3/measure.py) as the prior study. The three opt-in switches are `--emit-mcu-fast=rv32imc`, `--emit-mcu-compact=rv32imc` and `--emit-mcu-tiny=rv32imc`. The existing `--emit-mcu=rv32imc` and `--emit-mcu-small=rv32imc` still select the previous builds.
