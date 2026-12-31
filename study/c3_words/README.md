# ESP32-C3 · Reusing work across four outputs

FTFTLC's RV32IMC fast profile executed **35.13% fewer instructions for FIR** and **10.32% fewer for histogram** than the [previous compiler](https://github.com/mitgor/ftftlc/commit/63494b6662b98bc37bf91de8ff9449b5154cf906). Both functions also got smaller. The largest trade-off is in histogram, where four byte loads replace one word load. Slow memory could erase its lead over GCC and Clang.

[Current data](results.csv) · [Previous data](previous.csv) · [All platforms](../../benchmarks/results/summary.md) · [Inputs and oracles](../../benchmarks/suite/inputs.py)

## Executed instructions

Each row counts one complete task including setup inside the function and return. The four compiler builds used the same unchanged [kernel source](../../benchmarks/suite/kernels.c), [gzip codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) and runtime inputs. All outputs were checked. The previous column is a separate replay of the preceding FTFTLC build.

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR · 4,080 outputs | **195,868** | 301,950 | 301,950 | 285,629 | 281,539 |
| Histogram · 16 KiB | **106,790** | 119,078 | 119,628 | 111,367 | 111,367 |
| Decimal · 2,048 fields | **94,608** | 112,625 | 167,910 | 165,864 | 174,055 |
| Heapsort · 1,024 keys | **172,299** | 219,587 | 219,587 | 193,096 | 193,135 |
| Gzip · four 4 KiB round trips | **855,220** | 855,376 | 2,290,942 | 2,296,095 | 2,160,090 |

All builds use `-O3`. FTFTLC uses `--emit-mcu-fast=rv32imc`. Stock FTLC has no C3 output, so the control uses the FTLC-derived frontend with `--emit-mcu-base=rv32imc` and the target optimizations disabled. Both exporter paths use LLVM 23.1.8 for final instruction selection and register allocation. Clang 23.1.8 and Espressif GCC 14.2.0 compile C directly. The target uses ILP32, strict alignment and linker relaxation. See the [build flags](../mcu/compile.py) and [gzip build](../c3/measure.py).

## Estimated cycles

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | 204,030 | 310,110 | 310,110 | 293,789 | 289,699 |
| Histogram | 115,006 | 135,492 | 136,144 | 124,165 | 124,165 |
| Decimal | 131,877 | 149,894 | 194,122 | 187,984 | 196,171 |
| Heapsort | 211,717 | 267,628 | 267,628 | 259,594 | 249,381 |
| Gzip | 1,016,357 | 1,016,673 | 2,570,555 | 2,576,900 | 2,472,982 |

**No physical ESP32-C3 timing was collected.** Unicorn traces each executed guest instruction. The [existing model](../mcu/model.py) starts at one cycle per instruction, adds two per nonsequential transfer and one for each immediately consumed load. It gives multiply no extra penalty. This is a sensitivity estimate for the [C3 core](https://documentation.espressif.com/esp32-c3_technical_reference_manual_en.pdf#page=91). Flash and cache placement, bus stalls, interrupts and actual pipeline timing can change the ranking. The dashboard leaves C3 time blank.

## Linked bytes

The first four rows use ELF function symbol sizes. Gzip includes all linked text and read-only data, including 4,384 bytes of FTFTLC lookup tables. Headers, debug sections, stack and caller buffers are excluded. The [compressed extension](https://docs.riscv.org/reference/isa/v20260120/unpriv/c-st-ext.html) lets two-byte and four-byte instructions coexist. Both count once in the trace.

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | 312 | 322 | 322 | 294 | 248 |
| Histogram | 168 | 172 | 200 | 98 | 96 |
| Decimal | 76 | 78 | 92 | 94 | 90 |
| Heapsort | 250 | 266 | 266 | 218 | 200 |
| Gzip | 7,792 | 7,802 | 7,100 | 3,764 | 4,178 |

The fast build saves instructions on all five inputs. GCC has the smallest FIR, histogram and heapsort functions. Clang has the smallest codec. For firmware with a tight flash budget, see the [separate compact-profile study](../rv32/README.md).

## How the code changed

The [shared matcher](../../src/arch/word_loops.h) proves loop shape, addresses, memory order and absence of escaping values. The [C3 lowering](../../src/arch/mcu/rv_words.h) operates on those IR patterns without looking up source names, lengths, sample ranges or coefficient values. The [exporter](../../src/arch/ia32/export.cpp) declares register and memory effects. The Apple backend keeps its [NEON implementation](../word_loops/README.md).

### FIR

The useful idea from Apple Silicon is reuse across adjacent outputs. In RV32IMC the four accumulators are scalar registers. For each group of four outputs, the 16-tap filter needs only 19 distinct samples and 16 weights. Three initial samples prime a four-register ring. Each tap reads one weight and one entering sample. This is the [first tap](asm/ftftlc.asm#L144-L153).

```asm
lw   a3, 0(s1)
lw   t3, 12(a0)
mul  t6, t0, a3
add  a4, a4, t6
mul  t6, t1, a3
add  a5, a5, t6
mul  t6, t2, a3
add  a6, a6, t6
mul  t6, t3, a3
add  a7, a7, t6
```

The next tap overwrites t0 and starts with t1. After four taps the register names line up again, so the loop needs no rotation instructions. Four outputs formerly required 128 data loads. They now require 35. Across the task, including register restores, loads fell from 130,572 to 35,702. Both traces execute 65,280 multiplies. The new trace uses 48.01 instructions per output, down from 74.01.

The matcher accepts contiguous groups of 4, 8, 12 or 16 word products with a constant bias and optional logical shift. Arithmetic wraps at 32 bits. A range check covers the last sample and the entire coefficient array. Overlap with the output, short counts, very large ranges and final partial groups use a scalar loop that preserves store order.

### Histogram

The Apple pass distributes updates across four banks. The C3 keeps a single bank and reads all four bytes before the first update. This preserves the original word snapshot even when bins overlap the input. Repeated keys see prior stores in order. The [first update](asm/ftftlc.asm#L81-L90) schedules the next shift between a counter load and its use.

```asm
lbu  a3, 0(a0)
lbu  a4, 1(a0)
lbu  t1, 2(a0)
lbu  t0, 3(a0)
slli a3, a3, 2
add  a3, a3, a2
lw   a5, 0(a3)
slli a4, a4, 2
addi a5, a5, 1
sw   a5, 0(a3)
```

The hot loop executes 26 instructions per four bytes. An end pointer removes a per-word decrement. Immediate load dependencies fell from 8,192 to zero, with no extra counter arrays. The additional 12,288 loads relative to either direct compiler matter. An extra average cost of 0.75 cycles per additional load would consume the modeled 9,159-cycle lead, holding other costs fixed.

### Other workloads

- Decimal conversion uses a register-held 10 and one multiply per digit. The lowering applies to small even constants with two set bits. The trace replaces two shifts and an addition 9,009 times at a cost of one setup instruction.
- Heapsort [branches once](asm/ftftlc.asm#L291-L299) to select both a loaded value and its index. The default word is read on both original paths. The optional neighbor stays behind the bounds check. Loads fell from 29,437 to 20,821.
- Large clears use 24 compressed stores per full iteration. Loading zero into a5 lets the compiler encode stores through a4 as two-byte instructions. A jump into the first iteration handles the remainder. This saves 39 instructions per gzip encode and leaves all four decode counts unchanged.

Compare the linked listings for [FTFTLC](asm/ftftlc.asm), [FTLC with exporter](asm/ftlc.asm), [Clang](asm/clang.asm) and [GCC](asm/gcc.asm). The [gzip results](../../benchmarks/results/rv32imc.json) include per-input encode and decode counts.

## Reproduce

From the repository root, complete the [toolchain and input setup](../../benchmarks/README.md) and activate the study Python environment. Then run the following commands.

```sh
sh build.sh
python3 benchmarks/cross.py rv32imc
python3 benchmarks/suite/guest_run.py rv32imc
python3 study/c3_words/validate.py
python3 study/c3_words/measure.py
```

The last command checks ELF hashes, replays all four kernel builds, prices gzip edges and compares the CSV and linked listings with the checked-in files. Use `--write` to refresh these study files. To reproduce the previous column, build and run both benchmark commands in a second checkout at `63494b6`, then pass its root to `measure.py --previous` from the current checkout.

The [extra tests](validate.py) run 2,613 memory and output checks separately from the benchmark. Additional probes check rejection of reversed weights, weighted increments and an intervening store that invalidates a selected load. They check full-word random data, bias overflow, all four supported tap counts, tails, repeated keys, overlapping buffers, all six clear remainders, sorted and duplicate keys, decimal fields and inaccessible pages immediately after valid buffers.
