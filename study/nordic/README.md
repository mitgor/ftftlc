# FTLC on Nordic Cortex-M0, M4 and M33

On four gzip round trips, the new FTLC default saves **19.4% of executed instructions and 28.7% of linked bytes on M0** against the previous FTLC build. **M4 and M33 save 18.1% and 28.9%**. The smallest build beats both GCC and Clang in instructions, estimated cycles and bytes on all four CPU profiles.

**For M0 I would use small.** It takes 4,080 more instructions than the default across the entire corpus, but saves 3,084 bytes and an estimated 24,552 cycles. On M4 and M33 the default has the lowest instruction count and cycle estimate. Small saves 3,084 bytes at a cost of 0.9% more instructions. Tiny minimizes footprint on all three cores.

[Full results](results/summary.csv) · [Linked footprint and stack writes](results/footprint.csv) · [Instruction mix, hot PCs, per-input totals and hashes](results/results.json) · [Codec checks](results/check.txt) · [Independent loop checks](results/probes.txt)

## GCC and Clang comparison

Every cell gives **executed instructions / estimated cycles / linked bytes**. The first two metrics are summed over the four encodes and four decodes. Size is the complete codec's text and read-only data, including literal pools. All paths use `-O3`. FTLC tiny also asks the backend for size-oriented code on functions without a recognized initializer.

| Compiler | Cortex-M0 | Cortex-M4 | Cortex-M33 DSP | Cortex-M33 no DSP |
|---|---:|---:|---:|---:|
| GCC 16.2.0 | 2,783,830 / 3,495,742 / 3,696 | 1,871,117 / 2,251,162 / 3,620 | 1,870,406 / 2,261,040 / 3,624 | 1,876,392 / 2,261,040 / 3,624 |
| Clang 23.1.8 | 2,726,155 / 3,647,073 / 3,804 | 1,552,542 / 1,864,153 / 4,658 | 1,552,542 / 1,864,153 / 4,658 | 1,558,528 / 1,870,139 / 4,658 |
| Previous FTLC | 1,510,514 / 2,242,239 / 10,336 | 1,073,393 / 1,357,281 / 10,178 | 1,073,393 / 1,357,281 / 10,178 | 1,073,393 / 1,357,281 / 10,178 |
| **Default** | **1,218,143** / 1,837,880 / 7,368 | **878,740 / 1,120,554** / 7,232 | **878,740 / 1,120,554** / 7,232 | **878,740 / 1,120,554** / 7,232 |
| Two | 1,222,239 / 1,821,536 / 5,316 | 886,884 / 1,132,754 / 5,180 | 886,884 / 1,132,754 / 5,180 | 886,884 / 1,132,754 / 5,180 |
| Small | 1,222,223 / **1,813,328** / 4,284 | 886,868 / 1,149,090 / 4,148 | 886,868 / 1,149,090 / 4,148 | 886,868 / 1,149,090 / 4,148 |
| Tiny | 1,283,772 / 1,919,641 / **3,276** | 931,090 / 1,256,126 / **2,976** | 931,090 / 1,256,126 / **2,976** | 931,090 / 1,256,126 / **2,976** |

Default executes 56.2% fewer instructions than GCC and 55.3% fewer than Clang on M0. The M4 and M33 reductions are 53.0–53.2% against GCC and 43.4–43.6% against Clang. Default's larger tables cost almost twice the footprint of GCC. Tiny is 11.4–17.9% smaller than GCC and 13.9–36.1% smaller than Clang.

### Which devices these results represent

- M0 uses Thumb-1 for the [nRF51822](https://docs-be.nordicsemi.com/bundle/nRF51-Series/raw/resource/enus/nRF51822_PS_v3.4.pdf). The harness reserves 4 KiB input, 8 KiB packed, 4 KiB output and 4 KiB scratch, plus stack. A 16 KiB part cannot fit this layout. A 32 KiB part needs a separate RAM budget for the radio and application.
- M4 covers the [nRF52832 and nRF52840](https://docs.nordicsemi.com/r/bundle/struct_nrf52/page/struct/nrf52.html) with soft-float calling conventions.
- M33 DSP covers the [nRF5340 application processor](https://docs.nordicsemi.com/r/bundle/ps_nrf5340/page/chapters/soc_overview/doc/soc_overview.html) and the [nRF54L15 main CPU](https://docs.nordicsemi.com/r/bundle/ps_nrf54l15/page/overview.html).
- The [nRF5340 network processor](https://docs.nordicsemi.com/r/bundle/ps_nrf5340/page/chapters/cpu_network/doc/cpu.html-reference_ns1_fkb_2r) has no DSP extension. The controls use `cortex-m33+nodsp` and FTLC uses LLVM `-mattr=-dsp`. Both M33 profiles execute on Unicorn's M33 core model. This checks instructions and output under emulation, without simulating the peripheral and memory systems of each SoC.

### Binary size and RAM

The primary link retains all public functions for comparison with the earlier study. Its text and constant totals exclude ELF metadata, address gaps and exception indexes. FTLC and Clang contribute an extra 16-byte `.ARM.exidx` section. GCC contributes none. The [footprint CSV](results/footprint.csv) also reports a second, compact link rooted at `gz_encode` and `gz_decode`, with unused sections removed. The following **flash spans include exception indexes and alignment padding**. Each compact image passed four additional round trips and checksum rejection tests. The instruction counts above come from the original full links.

| Compact link | M0 | M4 | M33 DSP | M33 no DSP |
|---|---:|---:|---:|---:|
| GCC | 3,112 | 3,048 | 3,048 | 3,048 |
| Clang | 3,444 | 3,932 | 3,932 | 3,932 |
| Previous FTLC | 8,016 | 7,856 | 7,856 | 7,856 |
| Default | 6,752 | 6,592 | 6,592 | 6,592 |
| Small | 3,664 | 3,520 | 3,520 | 3,520 |
| Tiny | **2,672** | **2,400** | **2,400** | **2,400** |

Sharing helpers increased the deepest observed compact-link stack write from 88 to 120 bytes on M0 and from 64 to 88 on the other cores. These depths cover the tested calls only. They are insufficient as worst-case stack budgets for interrupt-driven firmware.

## Compiler and assembly analysis

The experimental [driver](../../src/driver/main.cpp) routes the original C through FTLC's 32-bit frontend and typed IR optimizer. The [exporter](../../src/arch/ia32/export.cpp) emits LLVM IR including constrained Thumb assembly. LLVM `llc` handles final instruction selection, scheduling, allocation and object emission. The comparison Clang driver uses its normal full optimization pipeline. No C substitution, input recognition, external optimizer or replacement codec runs on the FTLC path.

| Cumulative stage | M0 instructions / bytes | M4 and M33 instructions / bytes |
|---|---:|---:|
| Previous FTLC | 1,510,514 / 10,336 | 1,073,393 / 10,178 |
| Share large callees and hoist byte bases | 1,511,249 / 8,428 | 1,080,564 / 8,250 |
| Prove append-only output bytes | 1,455,468 / 8,392 | 1,043,115 / 8,234 |
| Shared loop, offset and constant optimizations | 1,366,677 / 7,392 | 996,175 / 7,282 |
| Thumb-specific default | 1,218,143 / 7,368 | 878,740 / 7,232 |

Sharing alone costs some instructions. It removes large duplicate bodies outside hot loops. The [append proof](../../src/arch/mcu/append.h) enables byte stores and batches of four while retaining the read-after-write order of overlapping matches. The [offset pass](../../src/arch/mcu/rv32.h) folds byte displacements from 0 to 31 on M0 and from −255 to 4,095 on M4/M33. The low 32 bits of address arithmetic are preserved. The last row measures the additional benefit from the Thumb-specific work.

### Seven instructions in the comparison loop

The [scan matcher](../../src/arch/mcu/xtensa.h) checks two byte loads, a unit induction variable, a constant cap, an unsigned end test and a single observable length. Extra stores or live values invalidate the replacement. The Thumb emitter compares the first pair before calculating the remaining count. The first increment uses 32-bit wrap. If it is below the end, the remaining length is the smaller of the remaining input and the cap minus one. Otherwise the length is one.

Of 15,567 byte pairs, 4,230 were first comparisons. Subsequent comparisons use an index in a register. The portable M0 loop needed 14 instructions on its continuing path, including two stack reloads. The new M0 loop at 0x10484 occupies 14 bytes.

```asm
pair:
    ldrb    r7, [r2, r4]
    ldrb    r6, [r0, r4]
    cmp     r6, r7
    bne     done
    adds    r4, r4, #1
    cmp     r4, r3
    bls     pair
done:
```

[Short-prefix handling](../../src/arch/mcu/thumb.h) bypasses the common minimum-length test when a known zero or one cannot pass it. The compiler requires a side-effect-free join and a destination already reachable independently without incoming phi values. On M4 the first mismatch at 0x104e8 jumps straight to the literal path at 0x1048c. This reduced the noise encode from 237,308 instructions in the trial to 225,020, below previous FTLC's 235,527. The scan does no speculative wider reads.

### Clearing scratch and rebuilding tables

The four-word fill matcher requires two adjacent, aligned doubleword zero stores, a provable trip count, no other memory effects and no live values leaving the loop. A count divisible by four lets the compiler issue four consecutive stores of the same four zero registers. Each iteration clears 64 bytes.

```asm
clear:
    stmia   r5!, {r0,r1,r2,r3}
    stmia   r5!, {r0,r1,r2,r3}
    stmia   r5!, {r0,r1,r2,r3}
    stmia   r5!, {r0,r1,r2,r3}
    subs    r4, #1
    bne     clear
```

For a verified linear 256-word CRC table the compiler stores 32 nibble contributions. An outer loop loads each high-nibble contribution. Four groups of `LDMIA`, four `EORS` and `STMIA` each regenerate a full row. Writeback advances the pointers. The source rewinds by 64 bytes for the next row. Matching low-register lists preserve word order and fit Thumb-1. The original scratch table remains visible. The compiler checks the complete linearity relation before using this representation.

The default uses three further 1,024-byte slices. Two and small use one and zero additional slices respectively. On M0, small reduces memory beats from 396,228 to 367,596. This explains why the central timing estimate favors small even though default wins in instructions. On M4 and M33 the scaled loads and `UBFX` instructions make the four-slice version more attractive.

### Bit fields and DSP

On M0 the compiler keeps a reversed byte in the low lane when all uses extract the top byte of a 32-bit reversal. This removes a left shift followed by its inverse. Unaligned bit windows stay as byte loads. The decoder uses an aligned halfword for a table entry. M4 and M33 use `RBIT`, scaled loads and halfword bit windows in ordinary RAM. Their tiny profile reconstructs a proven 512-entry paired table from 32 halfwords and a reversed suffix. It uses 192 bytes of constants including the CRC seed. M0 also needs a 256-byte reversal table.

The M4 hash step uses the following sequence. Both multiplicands of the halfword operation fit in a signed halfword.

```asm
    movs    r5, #251
    smlabb  r2, r2, r5, r3
    rsb     r0, r0, r0, lsl #5
    add     r0, r2
```

The DSP-enabled M33 executes 5,986 `SMLABB` operations. The network build instead executes 5,986 ordinary `MLA` operations. Equal instruction counts here are consistent with different encodings. The cycle model gives both one issue slot. A separate attempt to carry a conditionally cleared bit-writer word in a register added instructions after register allocation and was dropped.

## Correctness, timing and limitations

[IR960 codec.c](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) is unchanged, with SHA-256 `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. It generates a single fixed-Huffman DEFLATE block in a gzip member, with a 4 KiB input limit. This workload does not establish performance for a full general-purpose gzip implementation.

Each build encoded 4,096 bytes of repeated text, compiler source, compiler binary and pseudorandom noise. The [reference members](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json) were 80, 1,784, 1,293 and 4,337 bytes. All 40 builds matched every hash and recovered all inputs. Previous FTLC, GCC and Clang reproduced the earlier PC-edge counts exactly. [Differential tests](check.py) compared each build against a separate host encoder on 225 more inputs, checked zlib inflation, guard bytes, partial final words and checksum rejection. [Independent kernels](probes.py) test 25,600 prefix cases per profile, two guarded fills and 108 complete table and return-value comparisons per profile, including negative cases.

The default beats previous FTLC, GCC and Clang in instructions and estimated cycles in both directions for every input. Tiny beats both external compilers throughout. Compared with previous FTLC, tiny uses 153,200 versus 142,034 instructions for noise decoding on M4/M33. Its noise encode and decode also cost more modeled cycles on those cores. The small table trades arithmetic for fewer constants, and LLVM outlining introduces additional calls.

[Trace collection](../mcu/trace.py) counts Unicorn 2.1.4 guest instructions from function entry to return, including in-code calls and excluding the host harness. Instructions skipped by Thumb IT predication are charged separately in the [model](../mcu/model.py). Replay verifies the encoding of every executed PC against its ELF. The central model starts at one cycle per instruction or skipped IT slot and adds two per taken transfer. M0 adds one per BL, one per single load/store and N per multi-register transfer of N words. M4/M33 add one per immediate single-load dependency and N per multi-register transfer, including two for doublewords. Light reduces the transfer cost by one and drops load dependencies. Stressed adds one per transfer and memory beat to the central model.

See the [Arm M0 timing tables](https://documentation-service.arm.com/static/5e8e294afd977155116a6a5b#page=36), [M4 technical reference](https://documentation-service.arm.com/static/5fce431be167456a35b36ade#page=30) and [M33 technical reference](https://documentation-service.arm.com/static/66be1ce8882fec713ef49954#page=13). These are estimates for warm, zero-wait memory and a fast multiplier. There is no physical board timing. The model omits M33 dual issue, detailed pipelines, cache and flash or RRAM waits, unaligned data penalties, radio activity, DMA and interrupts. The experimental exporter assumes little-endian freestanding integer kernels, 32-bit arguments, ordinary byte-addressable memory, aligned original word arrays and enabled unaligned halfwords on M4/M33. It uses FTLC's WASI ILP32 frontend layout.

## Reproduction

From the repository root on Apple Silicon use Xcode command line tools, Homebrew LLVM and LLD, Arm bare-metal GCC with binutils, and Python 3.12. The GCC wrapper can unpack Homebrew bottles locally. The bootstrap executable is checksum verified. The scripts fetch the pinned IR960 checkout if missing.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh study/nordic/run.sh
```

The bundled images and PC edges can be checked with `python3 study/nordic/replay.py` using just pyelftools. To regenerate a subset after setup, use `CORES="m0 m4" python3 study/nordic/run.py ftlc tiny`. Rerun the check and replay scripts after any rebuild.

```sh
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/nordic/ftftlc-ilp32 -S -O3 --emit-mcu-small=m4 build/codec.c >build/nordic/sample.ll
"$(brew --prefix llvm)/bin/llc" -O3 -mcpu=cortex-m4 -float-abi=soft -relocation-model=static -function-sections -data-sections -filetype=obj build/nordic/sample.ll -o build/nordic/sample.o
```

FTLC targets are `m0`, `m4`, `m33` and `m33net`. For the last target use `-mcpu=cortex-m33 -mattr=-dsp` in llc. Use `--emit-mcu` for default, or append `-two`, `-small` or `-tiny`. Diagnostic options `-legacy`, `-share`, `-append` and `-portable` select the earlier stages.
