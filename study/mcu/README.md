# FTLC on ESP32 and Nordic Bluetooth cores

> See the [Nordic Cortex-M follow-up](../nordic/README.md) for updated M0, M4 and M33 results. This archived comparison selects the original Nordic profile with `--emit-mcu-legacy`.

> See the [LX6 and LX7 follow-up](../xtensa/README.md) for updated Xtensa results. This archived comparison selects the original Xtensa profile with `--emit-mcu-legacy`.

> See the [subsequent C3-specific study](../c3/README.md) for updated RV32 results. This archived comparison uses the original hoisting profile for RV32IMC.

The optimized compiler executed **31–51% fewer instructions than Clang and 43–46% fewer than GCC**, rounded to whole percentages. On the central cycle model, it saved **27–44% versus the faster comparison build**. ESP32-C3 had the largest estimated gain. The price was code and constant storage. FTLC used 10,178–11,476 bytes, compared with 3,620–4,658 bytes for the two controls.

These results apply to the [IR960 fixed-block gzip benchmark](https://github.com/mitgor/ir960/tree/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip). Every build used the same byte-for-byte unchanged C file. **Instructions are guest execution counts. Cycles are projections for warm, single-core execution.** No board timing or silicon performance counter measurements were made.

[Exact totals and phases](results/summary.csv) · [Per-input results, opcodes and hot addresses](results/results.json) · [Checks](results/check.txt) · [Artifact hashes](results/artifacts.csv) · [Reproduction](#reproduction)

## Results

Each cell gives **executed instructions / estimated cycles**, summed across four encodes and four decodes at `-O3`. The right column is the cycle reduction against whichever of GCC and Clang had the lower estimate. Exact integers allow replay of the arithmetic. Differences of a few percent can change with scheduling and memory placement.

| Device and CPU profile | FTLC + LLVM | GCC | Clang | Cycle saving |
|---|---:|---:|---:|---:|
| ESP32, Xtensa LX6 | 1,277,074 / 1,954,944 | 2,253,962 / 2,815,176 | 2,579,303 / 3,645,328 | 30.6% |
| ESP32-S3, Xtensa LX7 | 1,277,074 / 1,686,345 | 2,231,382 / 2,595,647 | 2,579,303 / 3,233,748 | 35.0% |
| ESP32-C3, RV32IMC | 1,166,609 / 1,389,171 | 2,160,090 / 2,472,982 | 2,296,095 / 2,576,900 | 43.8% |
| nRF51822, Cortex-M0 | 1,510,514 / 2,242,239 | 2,783,830 / 3,495,742 | 2,726,155 / 3,647,073 | 35.9% |
| nRF52832 / nRF52840, Cortex-M4 | 1,073,393 / 1,357,281 | 1,871,117 / 2,251,162 | 1,552,542 / 1,864,153 | 27.2% |
| nRF5340 application / nRF54L15, Cortex-M33 with DSP | 1,073,393 / 1,357,281 | 1,870,406 / 2,261,040 | 1,552,542 / 1,864,153 | 27.2% |
| nRF5340 network, Cortex-M33 without DSP | 1,073,393 / 1,357,281 | 1,876,392 / 2,261,040 | 1,558,528 / 1,870,139 | 27.4% |

FTLC won on both metrics in each of the 56 individual CPU, input and direction comparisons. The M0 illustrates why the two metrics matter. Clang executed fewer instructions than GCC but used enough extra memory operations to lose under the zero-wait model. The same optimized Thumb sequence and conservative issue assumptions give identical FTLC totals on M4 and both M33 profiles. This does not imply identical board performance.

The Nordic rows group compatible CPUs. The [nRF52 comparison](https://docs.nordicsemi.com/r/bundle/struct_nrf52/page/struct/nrf52.html) identifies the M4 family. The [nRF5340 application core](https://docs.nordicsemi.com/r/bundle/ps_nrf5340/page/chapters/soc_overview/doc/soc_overview.html) and [nRF54L15 CPU](https://docs.nordicsemi.com/r/bundle/ps_nrf54l15/page/overview.html) support DSP. The [nRF5340 network core](https://docs.nordicsemi.com/r/bundle/ps_nrf5340/page/chapters/cpu_network/doc/cpu.html-reference_ns1_fkb_2r) lacks it, so GCC and Clang used `cortex-m33+nodsp` and LLVM used `-mattr=-dsp`. All Thumb targets use soft float.

**Memory matters on nRF51.** The harness uses 4 KiB input, 8 KiB packed, 4 KiB output and 4 KiB scratch, plus stack. A 16 KiB nRF51822 cannot fit this allocation. Budget for the 32 KiB part and check remaining radio stack space. The emulator uses separate buffers in a synthetic address space. The [nRF51822 specification](https://docs-be.nordicsemi.com/bundle/nRF51-Series/raw/resource/enus/nRF51822_PS_v3.4.pdf) lists both RAM sizes and the single-cycle multiplier.

## Compiler changes

[FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a) has no native backends for these cores. This opt-in build extends the previous [ILP32 exporter](../../src/arch/ia32/export.cpp) with MCU selection, [address hoisting](../../src/arch/mcu/address.h) and a software implementation of the [checked CRC loop](../../src/arch/a64/crc32.h). FTLC performs C parsing, optimization, recognition, constant evaluation and target-specific lowering. LLVM `llc -O3` supplies final instruction selection, scheduling, register allocation and object emission. The comparison Clang binaries compile C directly with its full optimization pipeline. No external `opt`, generated C, source rewriting, source-name tests or linked replacement codec runs on the FTLC path.

The exporter uses the wasm32 frontend's ILP32 sizes. Its contract covers little-endian freestanding integer kernels with ordinary, word-aligned buffers, 32-bit integer or pointer arguments, and no ABI-sensitive headers or target-specific preprocessor logic. It is experimental. Do not use it as a general firmware compiler. It assumes four-byte alignment for original word accesses and up to four-byte alignment for merged doublewords. Generated byte windows keep alignment one. Xtensa direct halfword loads require normal byte-addressable data RAM. M4/M33 builds assume unaligned halfwords are enabled. Verify new programs and target memory maps independently.

### What each transformation bought

These are cumulative dynamic instruction counts. The baseline uses exactly the same FTLC frontend and machine backend with the extra passes disabled. The release alone cannot generate these objects.

| Core | Base | Packed reads, bit windows and reverse | Decode and initializer tables | Byte writes | Final |
|---|---:|---:|---:|---:|---:|
| LX6 / LX7 | 2,657,303 | 1,707,675 | 1,462,405 | 1,440,240 | 1,277,074 |
| RV32IMC | 2,296,915 | 1,566,408 | 1,348,343 | 1,321,901 | 1,166,609 |
| M0 | 3,000,864 | 2,102,359 | 1,720,468 | 1,648,797 | 1,510,514 |
| M4 | 2,049,103 | 1,391,192 | 1,188,553 | 1,178,127 | 1,073,393 |
| M33 DSP | 2,044,873 | 1,391,192 | 1,188,553 | 1,178,127 | 1,073,393 |
| M33 no DSP | 2,020,084 | 1,391,192 | 1,188,553 | 1,178,127 | 1,073,393 |

The largest reduction comes from recognizing that a word load, variable shift and mask extract exactly one packed byte. FTLC recovers a byte address before register allocation. The [bit-window pass](../../src/arch/a64/bit_window.h) proves that a nine-bit lookahead touches exactly two bytes. The [paired select pass](../../src/arch/a64/select_table.h) combines two results of the same bounded input into one 512-entry halfword table. The [byte-write pass](../../src/arch/ia32/byte_or.h) narrows only a proven byte-lane OR while preserving word clears and overlapping copies. The approach follows [IR960’s table work](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/tuned.md) at the compiler level.

### Breaking the CRC dependency chain

The original loop builds a 256-entry table and consumes successive bytes through dependent indices. FTLC evaluates an induction-only initializer, pools identical tables and copies eight words per iteration into the original scratch array. This preserves caller-visible writes. Before slicing, FTLC checks all 256 entries for linearity over XOR using the lowest set bit recurrence. It also checks the table lookup, input progression, loop bounds, intervening effects and two-byte tail. This works even after the optimizer has reassociated the polynomial arithmetic.

For a little-endian word, let `x = state ^ word`. With `T0` the original table and `Tj+1[i] = T0[Tj[i] & 255] ^ (Tj[i] >> 8)`, the next state is the XOR of `T3[x0]`, `T2[x1]`, `T1[x2]` and `T0[x3]`, where byte zero is least significant. Four independent loads replace four serial lookups. The loop consumes eight bytes at a time and leaves at least two bytes for the original path. It never needs a padded read beyond the final byte.

On M4 the loop at `0x10084` loads a word, XORs the state, and uses `UXTB`, `UBFX` and register-scaled `LDR.W` for byte slices. The trace contains 16,352 `UBFX` instructions. Slicing saves 104,734 instructions versus the byte-write build on M4, 138,283 on M0, 126,656 on RV32IMC and 93,743 on each Xtensa. It adds 3,072 bytes of constants plus some code. **Use `--emit-mcu-byte=<cpu>` for a smaller image** when space or nonvolatile memory bandwidth dominates. For M4 this takes 6,758 bytes and an estimated 1,485,905 cycles versus 10,178 bytes and 1,357,281 cycles for the default.

### Xtensa LX6 and LX7

The original LLVM lowering reconstructed the nine-bit window from two `L8UI` loads, a shift and OR. Both [ESP32](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32/include/xtensa/config/core-isa.h) and [ESP32-S3](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32s3/include/xtensa/config/core-isa.h) enable hardware unaligned loads. An explicit `L16UI` with a memory operand eliminates 17,976 instructions. Encoding masks in `EXTUI` saves 51,447 more by reducing live constants and stack traffic. This is the linked ESP32 decode path beginning at `0x400820fa`.

```asm
l16ui a8, a8, 0
extui a9, a14, 0, 3
ssr   a9
srl   a8, a8
extui a8, a8, 0, 9
l32i.n a9, a1, 36
addx2 a8, a8, a9
l16ui a8, a8, 0
srli  a9, a8, 12
add.n a14, a14, a9
extui a3, a8, 0, 12
```

The two loads read the packed stream and then the decoded pair. A further address-hoisting experiment saved only 988 instructions and raised split branch targets from 24,268 to 34,323 on LX6. It increased the central estimate by 3,253 cycles, so the default omits it. GCC still schedules loads better here. The LX6 trace has 14,561 immediate load dependencies for GCC versus 152,195 for FTLC, and GCC gets 14,488 zero-overhead loop backs. This explains why the modeled cycle advantage is smaller than the instruction advantage.

### RISC-V ESP32-C3

FTLC hoists both byte-array origins to the preheader. Address arithmetic wraps modulo 2³² only at the pointer use, leaving other arithmetic and bounds checks intact. The linked hot loop at `0x10a88` executes 15,567 times. Its two byte addresses now take two additions instead of four.

```asm
mv    s5, a4
add   a4, a4, a0
add   a5, a3, s5
lbu   a4, 0(a4)
lbu   a5, 0(a5)
bne   a4, a5, 0x10aae
```

After setup costs, this saved 28,636 instructions. With strict alignment the decoder keeps separate byte loads for a potentially odd stream address. The same hoist increased M0 counts by 14,845 and M4/M33 counts by 31,945, so it is enabled by default only for RV32IMC.

### Nordic Thumb

M0 has no `RBIT`. FTLC uses a 256-byte reversal table. In `gz_decode` at `0x11000`, two `LDRB` operations and a shift safely assemble the stream window. The aligned paired-table lookup at `0x1101e` uses one `LDRH`. Its 481,920 dynamic memory transfers make the M0 estimate particularly sensitive to memory speed.

M4/M33 emit `RBIT` directly and drop the reversal table. FTLC executes 7,855 reversals versus 13,847 for Clang and zero explicit `RBIT` instructions for GCC on M4. The paired table absorbs much of the decoder work. The M4 sequence at `0x11054` uses the Thumb-2 barrel shifter to advance the bit position directly from the packed width.

```asm
lsr.w  r1, lr, #3
ldrh   r1, [r0, r1]
and    r4, lr, #7
lsrs   r1, r4
bfc    r1, #9, #23
ldrh.w r8, [r5, r1, lsl #1]
add.w  lr, lr, r8, lsr #12
bfc    r8, #12, #20
```

## Workload and validation

The [unchanged source](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) has SHA-256 `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Each call uses a 4,096-byte fixture. Repeat, source, binary and deterministic noise produced 80, 1,784, 1,293 and 4,337 bytes respectively. This is a bounded, single fixed-Huffman DEFLATE block with a gzip header and trailer. It does not characterize arbitrary GNU gzip levels, dynamic Huffman trees, streaming I/O or Bluetooth traffic.

All 60 measured binaries produced the four [reference member hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json). Each member was independently inflated with zlib and decoded by the measured binary. The [differential checks](check.py) ran 205 additional inputs on five builds per CPU, including the final three competing binaries, FTLC base and FTLC byte. These covered short and odd lengths, overlapping copies, buffer guards, corrupted checksums and byte equality against the M0 GCC build. Three [independent kernels](kernels.c) checked 108 return values and full scratch tables using another polynomial, a nonlinear table and a write after initialization. The standalone patch was applied to a clean upstream tree and rebuilt. The emitted IR matched for all seven defaults. The previous i386, i486 and Pentium IR outputs also matched their archived copies.

[Execution tracing](trace.py) starts at `gz_encode` or `gz_decode` and includes nested calls, return instructions, initialization and CRC. It excludes the harness, program startup and I/O. Espressif QEMU runs the two actual machine models with a windowed ABI, register windows and hardware loops enabled. It logs one guest instruction per translation block in the code region. The caller and verification run outside the counted codec. ARM M-class and RV32IMC use Unicorn code hooks with a return sentinel. Compressed RISC-V and Thumb instructions count once each. Predicated-off Thumb slots are excluded from the execution count and charged separately to cycles. For M4 the FTLC trace has 53,291 such slots. Including them gives 1,126,684 instruction slots.

Image sizes are linked codec text including literal pools and padding, plus separate constants. They include public helper functions and exclude the harness, stack, buffers, ELF headers, toolchain runtime and unrelated sections. Each Xtensa image places codec text in IRAM and constants in data RAM. A firmware integration must account for the RAM cost of that placement or measure cache behavior with flash-resident tables.

## Cycle estimates

The [model](model.py) replays counts of each executed PC and its successor against the linked disassembly. Start with one cycle per executed instruction and add one per skipped IT slot. A taken control transfer is identified by its nonsequential successor. A load-use dependency means the immediately following sequential instruction reads the loaded register, as inferred from the operands. This approximation omits longer-range dependencies, many pipeline overlaps and instruction-specific forwarding.

| Core | Additional cycles in the central estimate |
|---|---|
| LX6 | 3 per taken transfer, 1 if its target instruction crosses a four-byte fetch boundary, 2 per immediate load use |
| LX7 | 2 per taken transfer, same split penalty, 1 per immediate load use |
| RV32IMC | 2 per taken transfer and 1 per immediate load use |
| M0 | 2 per taken transfer, another 1 for BL, 1 per single load/store and N per N-register transfer |
| M4 / M33 | 2 per taken transfer, 1 per immediate single-load use and N per N-register transfer, including 2 for a doubleword |

The LX6 and LX7 pipeline lengths follow the [ESP32 datasheet](https://documentation.espressif.com/ESP32_datasheet_en.pdf#page=26) and [ESP32-S3 datasheet](https://documentation.espressif.com/esp32_s3_datasheet_en.pdf#page=36). The [Xtensa LX handbook, pp. 116–117](https://loboris.eu/ESP32/Xtensa_lx%20Overview%20handbook.pdf#page=146) describes taken and split-target penalties. The ESP-IDF headers linked above give the fetch width and data pipeline delay. Hardware loop back edges incur no refill. The [C3 manual](https://documentation.espressif.com/esp32-c3_technical_reference_manual_en.pdf) specifies a four-stage scalar in-order core. C3 refill and load-use prices are explicit assumptions. The two Xtensa builds have the same optimized execution count. The difference in the central model comes from 116,404 transfers and 152,195 immediate dependencies, each priced one cycle higher on LX6.

The [M0 timing table](https://documentation-service.arm.com/static/5e8e294afd977155116a6a5b#page=34) specifies zero-wait-state operation. The [M4 technical reference](https://documentation-service.arm.com/static/5fce431be167456a35b36ade#page=30) gives a variable refill of one to three cycles. We use two. The [M33 manual](https://documentation-service.arm.com/static/66be1ce8882fec713ef49954#page=13) describes limited dual issue. This model conservatively gives no credit for pairing on M33. It treats integer multiplication as single issue and assumes normal, warm memory. Alignment-specific data penalties, flash or RRAM waits, bus competition, register-window exceptions, interrupts, DMA, radio work and cache misses can change the results.

The CSV includes two sensitivity scenarios. The light scenario reduces refill cost by one and removes load dependencies and split fetch penalties. The stressed scenario adds one cycle per transfer of control and one per data beat to the central model. FTLC remains ahead for each profile when all builds use the same scenario. These scenarios are not confidence bounds. The table-heavy code could be disproportionately affected by slow constant memory. For deployment, measure repeated batches with fixed clocks and explicit placement, separating cold and warm runs. Use Xtensa CCOUNT, C3 performance counters or DWT CYCCNT where implemented. A hardware timer around repeated batches can cover the M0.

## Reproduction

From an FTLC checkout containing the patch and study files, use an Apple Silicon Mac with Xcode command line tools, Homebrew LLVM, LLD, Python 3.12 and the shared libraries for Arm GCC (GMP, MPFR, MPC, ISL and zstd). The build uses a checked FTLC bootstrap and the existing experimental `FTL_IA32_EXPORT` build switch. It leaves released compiler builds unchanged.

```sh
python3 -m venv build/venv
. build/venv/bin/activate
python -m pip install -r study/requirements.txt
sh study/mcu/run.sh
```

[Tools](tools.sh) fetch the pinned macOS arm64 Espressif archives from the [ESP-IDF v5.4.2 manifest](https://github.com/espressif/esp-idf/blob/v5.4.2/tools/tools.json). [Arm GCC setup](arm.sh) prefers an installed cross compiler or extracts Homebrew bottles into the build directory. The recorded versions were Arm GCC 16.2.0 and GNU binutils 2.47, Espressif Xtensa and RISC-V GCC 14.2.0, Espressif Clang/LLVM 18.1.2 for Xtensa, Clang/LLVM and LLD 23.1.8 for Arm and RISC-V, QEMU 9.0.0 and Unicorn 2.1.4. Homebrew versions can change. The [build driver](compile.py) records the exact options. Controls use `-O3 -ffreestanding -fno-pic -fno-strict-aliasing` with function and data sections. Each CPU uses one ABI and linker configuration across all variants. No LTO or profile training was used.

For a single target after setup, use the CPU keys `esp32`, `esp32s3`, `rv32imc`, `m0`, `m4`, `m33` or `m33net`.

```sh
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/mcu/ftftlc-ilp32 -S -O3 --emit-mcu=m4 build/codec.c > build/mcu/example.ll
VARIANTS="gcc clang base ftlc" python study/mcu/compile.py m4
VARIANTS="gcc clang base ftlc" python study/mcu/trace.py m4
```

The archive contains ELF images, disassemblies, FTLC IR, objects and per-call edge counts under `build/mcu`. To replay the estimates without any cross compilers, run `python study/mcu/model.py` from its extracted root with pyelftools installed. To regenerate from source, apply the standalone patch to the upstream commit and copy the archive's study directory into the checkout. The incremental patch is for the prior Apple and IA-32 worktree only. Apply one patch.
