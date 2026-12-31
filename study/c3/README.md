# ESP32-C3 assembly and binary size

> The [new ESP32-C3 study](../rv32/README.md) carries the Apple Silicon work to RV32IMC and compares three smaller FTLC builds against fresh GCC and Clang results.

**The fast build runs the four gzip round trips in 993,705 instructions and uses 8,064 bytes of code and constants.** That saves 172,904 instructions (14.8%) and 3,412 bytes (29.7%) over the previous C3 build. For a smaller firmware image I would choose the single-table build. It needs 4,992 bytes and executes 4.1% more instructions than the fastest option. It still saves 11.3% of the previous instruction count.

[Phase and size CSV](results/summary.csv) · [Per-input results and hot PCs](results/results.json) · [Gzip checks](results/check.txt) · [Independent compiler checks](results/probes.txt) · [Earlier cross-core study](../mcu/README.md)

## Apples-to-apples comparison

The main comparison retains all 14 externally visible codec functions, including helpers even if the compiler inlined their bodies. All builds use `-O3` on [the identical IR960 translation unit](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). The previous FTLC build is reproduced by disabling the new passes. Each instruction count includes four encodes and four decodes of 4,096 bytes each, with initialization, CRC and nested calls included. The workload covers repeated text, source, a binary and deterministic noise in a single fixed-Huffman DEFLATE block per gzip member.

| RV32IMC build | Executed instructions | Estimated cycles | Code | Constants | Total bytes |
|---|---:|---:|---:|---:|---:|
| Previous FTLC | 1,166,609 | 1,389,171 | 6,100 | 5,376 | 11,476 |
| FTLC fast | **993,705** | **1,196,574** | **3,584** | 4,480 | 8,064 |
| FTLC two tables | 1,018,201 | 1,221,070 | 3,592 | 2,432 | 6,024 |
| FTLC small | 1,034,537 | 1,237,406 | **3,584** | 1,408 | 4,992 |
| GCC 14.2.0 | 2,160,090 | 2,472,982 | 4,178 | 0 | 4,178 |
| Clang 23.1.8 | 2,296,095 | 2,576,900 | 3,764 | 0 | **3,764** |

The fast build executed 54.0% fewer instructions than GCC and 56.7% fewer than Clang. It improved all eight input and direction pairs versus the previous FTLC. The small build traded away some encoder performance on the repeated and binary fixtures. Both new extremes beat GCC and Clang on every pair. **Clang has the smallest total image.** Even FTLC small uses 814 bytes more than GCC and 1,228 more than Clang.

The table reports linked `.text` and `.rodata` for the codec. It excludes ELF metadata, address gaps, working buffers and unrelated firmware. For a second size comparison I relinked every object with `--gc-sections`, retaining only `gz_encode`, `gz_decode` and dependencies. This gave 8,666 bytes for the prior compiler, 7,272 fast, 5,232 two tables, 4,200 small, 3,570 GCC and 3,338 Clang. The CSV also records ELF file lengths. Execution counts apply to the full images.

## What changed inside FTLC

This is an experimental FTLC frontend and optimizer with LLVM 23.1.8 providing RV32 machine selection and register allocation. The [exporter](../../src/arch/ia32/export.cpp) consumes optimized FTLC IR directly. It shares the earlier ILP32 frontend, and inherits its restrictions to reviewed freestanding integer kernels with ordinary aligned word arrays. The implementation uses no gzip symbol names or source rewriting. I left GCC and Clang on their direct C paths.

| Cumulative step | Instructions | Code + constants |
|---|---:|---:|
| Previous compiler and link settings | 1,166,609 | 11,476 |
| Enable relaxed RV32 calls | 1,160,636 | 11,434 |
| Keep large loop bodies shared | 1,155,780 | 9,084 |
| Prove append-only output lanes and narrow table masks | 1,113,292 | 9,064 |
| Four-byte copies, address and induction changes, bounded reversals and compact CRC initialization | 993,705 | 8,064 |

**Compiler effect with the previous linker settings.** Disabling relaxation on the final fast build gives 999,698 instructions and 8,126 bytes. The last 5,993 instructions and 62 bytes come from allowing the linker to replace eligible `AUIPC; JALR` pairs with `JAL` or `C.JAL`. Both controls use their normal RV32 relaxation settings. The [RISC-V ELF ABI](https://docs.riscv.org/reference/abi/riscv-elf-linker-relaxation.html) specifies the range and relocation requirements.

### Sharing code and narrowing induction variables

Keeping an exported copy of each large function while embedding another copy in its caller accounted for much of the old text. The [inliner](../../src/ir/inline.cpp) now limits C3 inlining outside loops when the callee contains a cycle or exceeds eight blocks, while retaining forced inlining and hot-site opportunities. This shares the CRC, block and unpack loops. An earlier aggressive limit also outlined small bit operations and increased executed instructions considerably.

The [RV32 pass](../../src/arch/mcu/rv32.h) recognizes a positive, constant-stride induction variable from zero. It checks that even the first failing value fits signed 32 bits and reconstructs wide values for other users. In the clear loop the last increment reaches 1,024, so the subsequent scalar tail test is false. The former high-word carry and sign checks disappear. The linked loop at `0x10596` now has eight instructions per four zeroed words.

```asm
slli a2, a0, 2
addi a0, a0, 4
add  a2, a2, s1
sw   zero, 0(a2)
sw   zero, 4(a2)
sw   zero, 8(a2)
sw   zero, 12(a2)
blt  a0, a1, 0x10596
```

### Encoder addressing and reversal

At `0x105f2`, the three hash bytes share one base. The old sequence recalculated two addresses. The new pass moves constant displacements into `LBU` when they fit the [RV32 signed 12-bit offset](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html). Integer uses of the same indices keep their original wrap semantics. The RV32M selector also tests a hardware multiply for constants of the form 2ᵏ−1 inside loops.

```asm
lbu  a2, 0(a0)
lbu  a3, 1(a0)
lbu  a4, 2(a0)
mul  a2, a2, s5
mul  a3, a3, s6
add  a3, a3, a4
add  a2, a2, a3
andi a2, a2, 1023
```

When a dominating unsigned bound proves that all values of `x+C` belong to one 256-byte page, the top bits are constant. On the nine-bit path at `0x1026a`, the low byte of `s+256` is already `s` and the ninth bit is one. FTLC removes the mask and shifts that recovered this bit at run time. The measured `gz_symbol` count fell from 151,566 in the shared build to 137,796.

### Overlapping decoder copies

The [append proof](../../src/arch/mcu/append.h) checks all incoming cursor values, conditional word clears and intermediate effects. At lane zero the whole word is cleared. After a successful one-byte append, the unused higher lanes are still zero. This allows a store to replace the load, OR and store. Unrelated writes, missing clears, skipped lanes and unproven starting positions prevent this transformation.

The aligned path handles four consecutive bytes when at least five remain, leaving the original loop to produce the final live values. The first byte is loaded before the clear. A zero-extended word store writes that byte and clears the high lanes. The following three pairs retain forward order. With distance one, a load must observe the byte just written. A word-at-a-time source load would give the wrong answer. Here is the core of the linked loop at `0x10c62`.

```asm
sw   s7, 0(s5)
bgeu t6, s3, 0x10c3e
lbu  s7, 1(s6)
sb   s7, 1(s5)
lbu  s7, 2(s6)
sb   s7, 2(s5)
lbu  s6, 3(s6)
sb   s6, 3(s5)
addi a4, a4, 4
addi s3, s3, -4
```

FTLC also computes the union of possible low bits in the bounded decode table. A nine-bit mask fits `ANDI`. The previous twelve-bit positive mask needed two shifts. Across all decoder changes the decode count fell from 516,628 to 383,028.

### CRC storage

FTLC verifies the 256 entries of the induction-only table for XOR linearity and checks the recurrence and intervening effects before transforming it. It then stores just 32 words for the first table. For each index `i`, the low- and high-nibble contributions reconstruct `T[i] = T[i & 15] ^ T[i & 240]`. This saves 896 bytes and uses the caller's existing scratch table, preserving every entry. The 1,024-byte decode table and 256-byte reversal table remain. The small, two-table and fast versions add zero, one and three extra 1,024-byte CRC tables respectively. Their measured instruction differences all occur in CRC processing.

## Timing limits and validation

The [instruction tracer](../mcu/trace.py) counts Unicorn RV32 guest instructions from function entry through return, including nested calls. A compressed instruction counts once. The [cycle model](../mcu/model.py) assumes one cycle per instruction, two extra for a taken control transfer and one for an immediate load dependency. For FTLC fast the arithmetic is 993,705 + 2 × 85,626 + 31,617 = 1,196,574 cycles. These are **estimates for warm memory**, without hardware timing. The [ESP32-C3 technical reference](https://documentation.espressif.com/esp32-c3_technical_reference_manual_en.pdf) describes the four-stage scalar core. The penalty choices are modeling assumptions. Flash cache misses, alignment, real multiplication latency and interrupts can change results. For example, charging two additional cycles for every multiply increases the fast estimate by 23,944 cycles.

Each traced image had to reproduce all four [IR960 compressed member hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json). The source SHA-256 remained `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. [Differential tests](check.py) ran 277 inputs each on GCC, Clang, previous FTLC and all three tuned builds, including odd lengths, overlapping copies, corrupted trailers, output guards, direct CRC calls and all scratch-table entries. [Seven independent kernels](probes.c) checked 260 inputs each, including writes that invalidate the zero-lane proof and intervals that cross a byte boundary. A clean checkout plus the standalone patch reproduced the measured IR. The archived Xtensa, Arm, IA-32 and earlier RV32 IR comparisons were byte-identical.

## Reproduction

The standalone source patch targets [FTLC 0.5.9 at 299d604](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). The incremental patch applies to the prior MCU worktree. Choose one. The complete archive includes an already patched source tree and a macOS arm64 compiler. The RV32 images are freestanding codec ELF files for the benchmark harness, without ESP-IDF boot code.

Run from the root of the supplied tree on an Apple Silicon Mac with Xcode command line tools, Homebrew LLVM and LLD installed. The [script](run.sh) fetches a SHA-256 checked Espressif GCC archive and prepares the pinned IR960 fixtures. Recorded tools were LLVM and LLD 23.1.8, Espressif GCC 14.2.0, Python 3.12 and Unicorn 2.1.4.

```sh
python3 -m venv build/venv
. build/venv/bin/activate
python -m pip install -r study/requirements.txt
sh study/c3/run.sh
```

[Build and measurement details](measure.py) include all options. GCC and Clang compile with `-O3 -march=rv32imc -mabi=ilp32 -mstrict-align -ffreestanding -fno-pic -fno-strict-aliasing -ffunction-sections -fdata-sections`. LLVM consumes FTLC's typed IR at `-O3 -mattr=+m,+c,+relax -target-abi=ilp32`. LLD uses the same text address across builds. The earlier baseline omits the relaxation feature. All builds retain the original gzip source, with no external optimizer or C round trip in the FTLC path.

For the smallest profile, after setup run the following. Substitute `--emit-mcu=rv32imc` for fast or `--emit-mcu-two=rv32imc` for the intermediate build.

```sh
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/c3/ftftlc-ilp32 -S -O3 --emit-mcu-small=rv32imc build/codec.c > build/c3/example.ll
"$(brew --prefix llvm)/bin/llc" -O3 -mattr=+m,+c,+relax -target-abi=ilp32 -relocation-model=static -function-sections -data-sections -filetype=obj build/c3/example.ll -o build/c3/example.o
```

To audit the archive without rebuilding any code, run `python study/c3/replay.py` with pyelftools installed. For each profile, `build/c3/rv32imc-<profile>.asm` contains the disassembly, `.edges` contains PC transitions by input and operation, and `.live` is the secondary size-only image with unreferenced sections discarded.
