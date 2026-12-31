# FTLC on ESP32 LX6 and ESP32-S3 LX7

This is the earlier gzip profile comparison. The [updated fast profile study](../lx_words/README.md) covers all nine tasks on both cores.

**Choose compact for a 4 KiB codec budget.** It runs the four gzip round trips in **913,338 instructions** and fits in **3,775 bytes** on both cores. Compared with the previous fast FTLC profile that saves **7.0% of instructions and 50.5% of bytes**. The fast profile reduces the instruction count to 854,458 by spending 3,484 additional bytes. The size profile fits in 2,679 bytes, 964 fewer than the earlier tiny build.

## Measurements

All builds use `-O3` on [the unchanged IR960 codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). Each row totals four 4,096-byte encodes and four decodes of the resulting members. QEMU counts guest instructions dynamically. Cycles are model estimates. Each CPU has its own target build, linked address map and trace.

| Build | LX6 instructions | LX6 cycles | LX6 bytes | LX7 instructions | LX7 cycles | LX7 bytes |
|---|---:|---:|---:|---:|---:|---:|
| GCC 14.2.0 | 2,253,962 | 2,815,176 | 3,823 | 2,231,382 | 2,595,647 | 3,789 |
| Clang 18.1.2 | 2,579,303 | 3,645,328 | 4,281 | 2,579,303 | 3,233,748 | 4,281 |
| Previous FTLC fast | 981,728 | 1,488,292 | 7,631 | 981,728 | 1,308,365 | 7,631 |
| Previous FTLC small | 1,022,584 | 1,602,724 | 4,567 | 1,022,584 | 1,386,005 | 4,567 |
| Previous FTLC tiny | 1,104,399 | 1,716,104 | 3,643 | 1,104,399 | 1,486,456 | 3,643 |
| **FTLC fast** | 854,458 | 1,195,369 | 7,259 | 854,458 | 1,072,908 | 7,259 |
| **FTLC compact** | 913,338 | 1,294,667 | 3,775 | 913,338 | 1,162,941 | 3,775 |
| **FTLC size** | 981,483 | 1,371,826 | 2,679 | 981,483 | 1,236,549 | 2,679 |

The new fast build saves 13.0% of instructions and 4.9% of linked bytes versus previous FTLC. It saves 62.1% of instructions versus GCC on LX6, 61.7% on LX7, and 66.9% versus Clang on both. Its tables alone occupy 4,384 bytes. Compact beats GCC by 59.5% and 59.1% in instructions, but its size margin over GCC is just 48 bytes and 14 bytes respectively. Choose size for a clear footprint advantage. It executes 11.1% fewer instructions in 26.5% fewer bytes than old tiny, and 56.0–56.5% fewer instructions in 29.3–29.9% fewer bytes than GCC. Compared with Clang it saves 61.9% of instructions and 37.4% of bytes.

The full link keeps all exported codec helpers. Bytes count linked `.codec` including literal pools and padding plus `.data` above the 16,384-byte corpus. The common 136-byte boot and harness, 53,284-byte BSS, ELF headers, address gaps and metadata are excluded. The constant tables occupy data RAM in this memory map. Code plus constants is 2,875 + 4,384 bytes for fast, 2,463 + 1,312 for compact and 2,327 + 352 for size.

A second link uses `--gc-sections` to discard unreachable helpers. Every one of these binaries passed the four round trips. The dynamic counts above refer to the full link. With unused sections removed GCC is smaller than compact on both cores. FTLC size remains the smallest at 2,450 bytes.

| Retained codec bytes | GCC | Clang | Previous fast | Previous tiny | Fast | Compact | Size |
|---|---:|---:|---:|---:|---:|---:|---:|
| LX6 | 3,174 | 3,586 | 6,890 | 2,902 | 6,646 | 3,546 | 2,450 |
| LX7 | 3,150 | 3,586 | 6,890 | 2,902 | 6,646 | 3,546 | 2,450 |

[Summary CSV](results/summary.csv) · [Section GC](results/gc.csv) · [Per-input results, hot PCs, instruction mix and hashes](results/results.json) · [Instruction counts by assembly line and input](results/instructions.csv) · [Disassemblies](results/asm/) · [Validation log](results/check.txt)

## Where the savings come from

The [FTLC inliner](../../src/ir/inline.cpp) and [ILP32 exporter](../../src/arch/ia32/export.cpp) work on typed FTLC IR. They match operations and control flow without testing source text, function names or fixture data. FTLC uses its experimental 32-bit WASI frontend layout. Espressif LLVM `llc` handles final instruction selection, scheduling, register allocation and object emission, including target assembly selected by FTLC. The Clang control independently compiles the original C. The GCC driver links all builds with the same windowed ABI, harness and script.

The 127,270-instruction reduction from previous to fast divides into 70,985 fewer in `gz_block`, 44,347 fewer in `gz_unpack`, 8,256 fewer in `gz_crc` and 4,090 fewer in `gz_symbol`, offset by 408 additional instructions elsewhere. These are counts by linked symbol. Inlining moves work across that boundary.

### Shift search and bit insertion

The Apple Silicon work used a structural [bit-field recognizer](../../src/arch/a64/field_tails.h). Here it proves that the initial clear, accumulation, optional carry and returned cursor agree. Fast and compact keep constant widths. Size shares one terminal store across alternatives, saving code at the cost of more instructions per symbol. In the [LX6 fast listing](results/asm/esp32-fast.asm), the eight-bit case starts at `0x40081185`. Once the lane is nonzero, a single SSL leaves both shift directions available.

```asm
l32i.n a11, a9, 0
ssl    a10
sll    a12, a8
or     a11, a11, a12
s32i.n a11, a9, 0
addi   a10, a10, -25
bltz   a10, done
srl    a12, a8
s32i.n a12, a9, 4
```

A field starting at bit 24 ends exactly at the boundary. Only lanes 25–31 need the carry. The aligned case writes the value directly. The previous sequence built 32, subtracted the lane and issued another shift-register setup for the carry. The fast trace has 9,474 SSR instructions versus 15,500 before, across all code paths.

For a proven search that increments an exponent until `(x >> e) < 2^p`, FTLC retains the entry test and replaces the entered loop with `32 - p - nsau(x | (1 << (p+1)))`. Setting that bit makes the entered result at least two. The distance case at `0x400815df` uses OR with 8, NSAU and subtraction from 30. The trace executes NSAU 998 times. A search with extra effects or another escaping result fails the [recognizer](../../src/arch/ia32/shifts.h).

### Match scan and forward copy

As on ESP32-C3, the first byte can reject a candidate before computing a bound or setting up a loop. A successful comparison enters a capped scan only if another byte is available. The [prefix proof](../../src/arch/mcu/xtensa.h) and the extra short-prefix check allow a direct jump to the literal path when the short result has no other use. The remaining scan loads at offset one. Its mismatch branch exits before incrementing the second pointer. Neither input is speculatively read past the bound.

For an overlapping back-reference, the next load may depend on the immediately preceding store. At `0x40081892` the loop body uses four instructions per byte, including both pointer updates.

```asm
loop   a13, end
l8ui   a7, a12, 0
addi.n a12, a12, 1
s8i    a7, a15, 0
addi.n a15, a15, 1
end:
```

This preserves distance-one matches. The guard checks a positive count, valid backward distance and non-wrapping bounds. The original loop remains for other cases. After copying, FTLC restores the unused high bytes of the final partial word. A separate loop clears scratch using four S32I.N stores and one pointer increment.

### CRC and decoder tables

The C3 table strategy stores eight 32-bit basis values. FTLC checks all 256 entries for XOR linearity and doubles the initialized prefix from one word to 256. The caller still sees the full table. This saves 96 constant bytes relative to the old 32-word initializer. Compact and size reuse this one scratch table. Fast adds three 1,024-byte slices. Its aligned bulk loop at `0x400810a6` processes one word in 18 instructions. Four EXTUI / ADDX4 / L32I.N chains feed three XORs. The pointer increment separates the input load from its use and independent reductions separate the last two table loads from their consumers. The bulk exit index and scalar tail match the original transformation.

Fast and compact use a 512-entry halfword decoder table. Size reduces that table to 32 entries and uses the existing byte reversal table for the suffix. FTLC checks the reconstructed entries and their widths before sharing the width calculation. Two EXTUI operations take five low and four high bits directly from the window. This removed 5,992 dynamic instructions in the size trial. It still costs more to reconstruct a symbol on incompressible data.

On LX6, the previous fast path executed 106,325 charged transfers, 73,602 immediate load uses and 11,337 hardware loopbacks. The new fast path records 72,635, 49,826 and 31,938 respectively. GCC already uses hardware loops. Its trace executes 190,520 L32I instructions and 112,609 SRLs, compared with 298,143 and 113,739 for Clang and 83,464 and 10,823 for fast. Fast also executes 73,399 L8UI and 11,984 L16UI operations. Neither control executes either narrow load in this workload. Counts combine density encodings with their full-length counterparts.

## Input sensitivity

These instruction counts are identical across the two FTLC targets. Each cell gives encode / decode.

| Input | Previous | Fast | Compact | Size |
|---|---:|---:|---:|---:|
| Repeated text | 47,564 / 42,514 | 44,119 / 38,278 | 49,728 / 43,385 | 49,825 / 43,764 |
| Compiler source | 150,750 / 111,069 | 133,881 / 101,710 | 146,277 / 106,817 | 149,244 / 118,357 |
| Compiler binary | 126,725 / 98,496 | 112,586 / 88,400 | 123,894 / 93,507 | 125,539 / 101,106 |
| Seeded noise | 271,001 / 133,609 | 226,389 / 109,095 | 235,528 / 114,202 | 247,691 / 145,957 |

Fast improves both directions on every input. Compact pays a penalty on repeated text. Size finishes just 245 instructions ahead of previous fast overall, with 23,741 fewer on encoding and 23,496 more on decoding. Use the per-input figures when the mix differs from these four cases.

## Verification and interpretation

The benchmark is the IR960 single fixed-Huffman DEFLATE block with gzip wrapper and CRC. It is a small freestanding workload. Other gzip implementations, longer inputs and other compression levels may behave differently. All measured objects use the source with SHA-256 `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Each member matches the [reference hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json). The compressed lengths are 80, 1,784, 1,293 and 4,337 bytes. Each member was decoded on the target emulator and independently decompressed with zlib.

The [extra tests](check.py) relink the same objects. An independent host build supplies expected bytes on 225 inputs per build, including empty data, partial words, overlap and length boundaries. Checks include guard words and rejection of damaged checksums. A [bit-at-a-time oracle](extra.c) checks 288 symbols and 256 lengths at each of 32 bit offsets, every distance from 1 to 32,768 at a rotating offset, and 160 CRC cases with separate and aliased buffers. The latter compare all 256 caller-visible table words and guards. The [prefix probe](../xtensa/probe.c) checks 25,600 cases per core and verifies that a visible counter increment prevents the transformation.

[Trace capture](../mcu/trace.py) runs Espressif QEMU 9.0.0 on each matching machine with one guest instruction per translation block and chaining disabled. It saves dynamic PC edges for eight calls, starting at codec entry and including the return. The [replay](replay.py) checks the source, artifact hashes, executed instruction encodings against ELF bytes, loop placement and section sizes. After an unconditional jump over alignment padding, linear objdump can misidentify the first instruction at the target. [Listing generation](run.py) restarts disassembly at any such executed target and verifies coverage. This leaves the executable unchanged.

Against the previous fast profile the central model estimates 19.7% fewer cycles on LX6 and 18.0% fewer on LX7 for fast. Its lead holds under both sensitivity scenarios.

The [cycle model](../mcu/model.py) starts at one cycle per instruction. It adds 3 cycles on LX6 or 2 on LX7 per nonsequential transfer, 2 or 1 respectively for an immediately consumed load, and one for a transfer to an instruction straddling a four-byte fetch word. Hardware loopbacks receive no transfer charge. The CSV light scenario drops split-target and load costs and subtracts one cycle per charged transfer. Stressed adds one per charged transfer and memory beat. These are assumptions for sensitivity analysis. There was no hardware CCOUNT measurement. Cache and flash stalls, bus contention, detailed pipeline interactions, window exceptions and additional loop setup costs can change the ranking.

The [ESP32 core configuration](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32/include/xtensa/config/core-isa.h) and [ESP32-S3 core configuration](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32s3/include/xtensa/config/core-isa.h) document the loop, NSAU, fetch and unaligned-load capabilities. The experiment requires ordinary byte-addressable RAM, word-aligned original buffers and loops enabled outside exception mode. The experimental exporter supports a limited set of freestanding little-endian integer kernels and ILP32 arguments. Check new code and memory maps independently.

## Reproduction

The cumulative compiler patch applies to FTLC `299d60406e75694077feeba827a2e2b1acdf859a`. The incremental patch applies to the workspace after the ESP32-C3 study. The packaged source already includes both rounds. In the packaged directory, replay only needs Python and pyelftools.

```sh
python3 -m pip install pyelftools==0.33
python3 -B study/lx/replay.py
```

For a complete rebuild on Apple Silicon with Xcode command line tools, use the repository root and the following commands. The scripts fetch pinned Espressif tools and the FTLC bootstrap and reuse verified fixtures when present.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh study/lx/run.sh
```

To emit a single object after setup, use the same target in both commands.

```sh
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/lx/ftftlc-ilp32 -S -O3 --emit-mcu-compact=esp32s3 build/codec.c >build/lx/example.ll
build/mcu/esp-clang/bin/llc -O3 -mcpu=esp32s3 -relocation-model=static -function-sections -data-sections -filetype=obj build/lx/example.ll -o build/lx/example.o
```

Use `esp32` for LX6 and `esp32s3` for LX7. The new options are `--emit-mcu-fast`, `--emit-mcu-compact` and `--emit-mcu-size`. The previous modes remain available as `--emit-mcu`, `--emit-mcu-small` and `--emit-mcu-tiny`. Run `python3 study/lx/run.py compact` for one profile on both cores. Rerun the validation script and `python3 study/lx/replay.py --write` after regenerating objects.
