# ESP32 LX6 and ESP32-S3 LX7

[All nine workloads by core](tables.md) · [Trace statistics](results.csv) · [Previous FTFTLC](previous.csv) · [Consumer and server study](../../benchmarks/extended/README.md)

The fast profile reduced dynamic instructions by **56.02% for FIR** and **32.20% for histogram** on both Xtensa cores relative to [09acea6](https://github.com/mitgor/ftftlc/commit/09acea6bb958c4a97818bdec480ce93f85bed286). FTFTLC used the fewest instructions on the original five tasks. GCC led on the four newly added tasks. These rankings describe the tested inputs and compiler versions.

## Instructions per original task

LX6 and LX7 executed the same number of instructions for these kernels except for GCC's gzip build. The two targets were compiled, linked and traced independently. The [full tables](tables.md) separate them for every metric.

| Task | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR · 4,080 outputs | **193,824** | 440,680 | 440,680 | 318,247 | 285,614 |
| Histogram · 16 KiB | **86,317** | 127,309 | 124,058 | 115,722 | 90,639 |
| Decimal · 2,048 fields | **90,513** | 90,513 | 156,858 | 158,910 | 151,943 |
| Heapsort · 1,024 keys | **163,032** | 184,465 | 184,465 | 171,819 | 169,641 |
| Gzip · LX6 | **853,946** | 854,458 | 2,657,303 | 2,579,303 | 2,253,962 |
| Gzip · LX7 | **853,946** | 854,458 | 2,657,303 | 2,579,303 | 2,231,382 |

The [four C kernels](../../benchmarks/suite/kernels.c), [fixtures](../../benchmarks/suite/inputs.py) and [IR960 gzip codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) are unchanged. Gzip covers four 4 KiB encode and decode pairs. Every compiler uses `-O3` and the Xtensa windowed ABI. FTFTLC emits LLVM IR with `--emit-mcu-fast=esp32` or `--emit-mcu-fast=esp32s3`. Upstream FTLC has no native output for either target, so the control is the FTLC-derived frontend and shared ILP32 exporter with the target passes off. Both exporter paths use Espressif LLVM 18.1.2 for final code generation. Espressif Clang 18.1.2 and GCC 14.2.0 compile C directly. See the [build flags](../mcu/compile.py).

## What transferred from ARM64 and RV32

The [Apple Silicon work](../word_loops/README.md) established which sliding sums and byte updates are safe to transform. The [C3 pass](../c3_words/README.md) showed how to keep four accumulators live with a scalar register ring. Xtensa adds scaled addressing, two-byte density instructions and a hardware loop. See Espressif's [LX6](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32/include/xtensa/config/core-isa.h) and [LX7](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32s3/include/xtensa/config/core-isa.h) configurations.

The [shared recognizer](../../src/arch/word_loops.h) proves the loop shape from IR. The [MCU pass](../../src/arch/mcu/word_loops.h) checks word alignment and forwards selected loads. The [Xtensa lowering](../../src/arch/mcu/xt_words.h) uses only operations supported in both builds. It never assumes that caller data fits in 16 bits. The S3 path uses full-width scalar products throughout. Narrowing inputs to use packed instructions would require a separate range proof.

### FIR

The old loop held addresses of coefficients in registers and on the stack, then recomputed sample addresses for each output. The new loop produces four adjacent outputs together. It primes three samples, then loads one weight and one new sample per tap. That is **35 data loads for four outputs** at 16 taps. Full-function loads fell from 187,680 to 35,701. Both versions perform 65,280 full-width multiplies.

The [first tap](asm/esp32-ftftlc.asm#L190-L201) shows how the compiler fits this into the windowed register file.

```asm
movi.n a3, 4
loop   a3, end_of_four_taps
l32i.n a6, a5, 0
l32i.n a7, a2, 12
mull   a13, a13, a6
mull   a3, a14, a6
add.n  a9, a9, a13
add.n  a10, a10, a3
mull   a13, a15, a6
mull   a3, a7, a6
add.n  a11, a11, a13
add.n  a12, a12, a3
```

Once LOOP has taken the count, a3 holds products. The oldest sample in a13 is consumed immediately and its register becomes the other product slot. Alternating products puts an independent instruction between each multiply and its dependent addition. The sample names rotate at compile time. After four taps the same register layout is ready for another hardware iteration. Aligning the tile once avoids a jump for every group of outputs.

The pass accepts 4, 8, 12 or 16 contiguous products with a signed 12-bit constant bias and an optional logical right shift. Arithmetic wraps modulo 2³². A runtime check covers both coefficient and sample ranges, including the final tap. Short inputs, potential overlap, excessive lengths and up to three remaining outputs use the ordered scalar path. The matched function shrank from 350 to 271 bytes. GCC produced 192 bytes.

### Histogram

The compiler reads all four bytes before updating any bin, preserving the original snapshot if the input overlaps the bins. Each increment completes before the next bin load, including when all keys are identical. ADDX4 forms a scaled address while the previous load is in flight. The [first update](asm/esp32-ftftlc.asm#L137-L146) illustrates the schedule.

```asm
loop   a3, end_of_word
l8ui   a9, a2, 0
l8ui   a10, a2, 1
l8ui   a11, a2, 2
l8ui   a12, a2, 3
addx4  a9, a9, a8
l32i.n a13, a9, 0
addx4  a10, a10, a8
addi.n a13, a13, 1
s32i.n a13, a9, 0
```

The loop uses 21 instructions per word, including its cursor update. There is no branch per word or array of private bins. The measured number of immediately dependent loads fell from 20,480 to zero. The function shrank from 122 to 108 bytes. GCC uses 97 bytes.

The instruction lead over GCC is 4.77%. Loading bytes separately adds 12,288 loads relative to GCC. A useful sensitivity check is to divide the cycle lead by those additional loads. Holding other costs fixed, about 1.02 extra cycles per additional load on LX6 or 0.68 on LX7 would consume the model's lead. Measure memory placement on hardware before inferring a timing win.

### Other tasks

- The [guarded selection](asm/esp32-ftftlc.asm#L63-L78) forwards both the chosen array index and its value. The optional neighbor remains behind its bound check. Heapsort now performs 20,822 loads, down from 29,438.
- Long clear loops use eight narrow stores per pointer increment when the trip count permits it. The gzip codec spends eight more bytes on this change. Each encode saves 128 instructions and the decodes are unchanged. Text and tables total 7,267 bytes. For a smaller flash footprint see the earlier [compact profile study](../lx/README.md).
- Decimal conversion already used direct byte loads and multiplication. Its instruction count was unchanged.
- The extension highlights remaining costs. On each Xtensa target, GCC used 88,079 instructions for compositing against FTFTLC's 108,560. GCC also led the JSON scan, varint decode and table probes. The inputs measure isolated operations, with no application-wide weighting.

## What was measured

[Espressif QEMU](../esp.py) runs each matching machine with one instruction per translation block and chaining disabled. The [tracer](profile_xt.py) counts executed addresses in the linked code region from function entry through return, excluding startup and the test harness. The [measurement script](measure.py) checks ELF hashes and output data, then reconciles the counts with the public results. The four ordinary kernels use ELF function sizes, excluding external literal pools and padding. Gzip uses the full linked code and constants. Compare [LX6 FTFTLC](asm/esp32-ftftlc.asm), [LX7 FTFTLC](asm/esp32s3-ftftlc.asm), [FTLC with exporter](asm/esp32-ftlc.asm), [Clang](asm/esp32-clang.asm) and [GCC](asm/esp32-gcc.asm).

**Physical ESP32 CPU time was unavailable.** The [cycle model](../mcu/model.py) starts at one cycle per instruction. It adds 3 cycles on LX6 or 2 on LX7 for a taken control transfer, 2 or 1 for an immediately consumed load, and 1 for a branch target spanning a four-byte fetch boundary. Hardware loop backs have no branch penalty. The model omits cache, flash and bus stalls, interrupts and extra multiplier latency. The [tables](tables.md) report estimates separately from dynamic counts.

## Reproduce

After [toolchain and fixture setup](../../benchmarks/README.md), use the study Python environment from the repository root. The full guest runs populate the result records used for reconciliation.

```sh
sh build.sh
python3 benchmarks/cross.py esp32 esp32s3
python3 benchmarks/suite/guest_run.py
python3 benchmarks/extended/guest.py
python3 study/lx_words/validate.py
python3 study/lx_words/measure.py
python3 study/lx_words/report.py
```

[Validation](validate.py) relinks the measured kernel objects and separately compiled [probes](probes.c) with a [GCC reference](check.c). It checks all 768 words after each call, including untouched regions. Each machine passes 6,996 cases across counts 0–65, tap widths, extreme biases and shifts, overlaps, repeated keys, wraparound and sorting. The four compiler builds also passed the full-output suite checks.

Use `measure.py --write` to refresh the CSV and listings, or `--reuse` to reuse recorded kernel edges. For the historical column, build and run the first two guest benchmark commands in a second checkout at `09acea6`, then use `measure.py --previous /path/to/checkout` here. To refresh the combined reports, run the [extended suite report](../../benchmarks/extended/README.md#reproduction) and then `python3 study/lx_words/report.py --write`.
