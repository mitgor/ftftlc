# FTLC on ESP32 LX6 and ESP32-S3 LX7

> The [latest LX6 and LX7 study](../lx/README.md) applies the Apple Silicon and ESP32-C3 work to Xtensa. It compares new speed and size profiles against the earlier builds, GCC and Clang.

The new default executes **981,728 instructions** and occupies **7,631 linked bytes** on the four IR960 gzip round trips. That saves **23.1% of instructions and 30.6% of bytes** against the earlier Xtensa FTLC build. The smallest profile executes **1,104,399 instructions in 3,643 bytes**. It beats both controls on total instructions and footprint, including when all four builds use section garbage collection.

Use the default for throughput, `small` when 4.5 KiB is available, and `tiny` for the smallest image. The default spends 4,480 bytes on tables. On a device using this memory map they also occupy data RAM. The small profile gives up 4.2% in instruction count against the default to save 3,064 bytes.

## Results

All compiler paths use `-O3`. Instructions are dynamic QEMU counts. Cycles are model estimates. Each total covers four encodes and four decodes of 4,096 bytes per input, including checksum setup and processing. The decoder takes the compressed length. The shared harness and boot code are excluded.

| Build | LX6 instructions | LX6 cycles | LX6 bytes | LX7 instructions | LX7 cycles | LX7 bytes |
|---|---:|---:|---:|---:|---:|---:|
| GCC 14.2.0 | 2,253,962 | 2,815,176 | 3,823 | 2,231,382 | 2,595,647 | 3,789 |
| Clang 18.1.2 | 2,579,303 | 3,645,328 | 4,281 | 2,579,303 | 3,233,748 | 4,281 |
| Previous FTLC | 1,277,074 | 1,954,944 | 11,003 | 1,277,074 | 1,686,345 | 11,003 |
| **FTLC default** | **981,728** | **1,488,292** | 7,631 | **981,728** | **1,308,365** | 7,631 |
| FTLC two | 1,006,240 | 1,586,388 | 5,587 | 1,006,240 | 1,369,669 | 5,587 |
| FTLC small | 1,022,584 | 1,602,724 | 4,567 | 1,022,584 | 1,386,005 | 4,567 |
| **FTLC tiny** | 1,104,399 | 1,716,104 | **3,643** | 1,104,399 | 1,486,456 | **3,643** |

The default cuts executed instructions by 56.4% versus GCC on LX6, 56.0% on LX7, and 61.9% versus Clang on either core. Central estimated cycle savings are 47.1% and 49.6% versus GCC, 59.2% and 59.5% versus Clang. The model predicts 23.9% and 22.4% fewer cycles than previous FTLC. Identical FTLC counts come from separate linked targets and separate runs. GCC differed, especially in the match loop.

Bytes sum the linked `.codec` section (including literal pools and padding) and the additional `.data` bytes above the 16,384-byte corpus. The main link keeps every exported helper, consistent with the earlier study. The common 136-byte boot and harness, 53,284-byte BSS, debug metadata, ELF headers and address gaps are excluded. The profile totals split into 3,151 + 4,480 for default and 3,195 + 448 for tiny. A second link with `--gc-sections` retained only reachable code and data. Tiny then used **2,902 bytes** versus 3,174 for LX6 GCC, 3,150 for LX7 GCC and 3,586 for Clang. All these smaller images were run for correctness. Cycle and instruction totals above refer to the first link.

[Summary and sensitivity estimates](results/summary.csv) · [Section GC comparison](results/gc.csv) · [Per-input counts, hot PCs, instruction mix and hashes](results/results.json) · [Tests](results/check.txt)

### Input sensitivity

| Input | Previous encode / decode | Default encode / decode | Tiny encode / decode |
|---|---:|---:|---:|
| Repeated text | 84,968 / 100,283 | 47,564 / 42,514 | 52,671 / 48,048 |
| Compiler source | 183,982 / 155,371 | 150,750 / 111,069 | 155,857 / 131,384 |
| Compiler binary | 161,692 / 146,470 | 126,725 / 98,496 | 131,832 / 112,427 |
| Pseudorandom bytes | 288,389 / 155,919 | 271,001 / 133,609 | 276,108 / 196,072 |

Default wins each direction on every input against previous FTLC, GCC and Clang on both cores. Tiny beats both outside compilers in all of those tests. Its main regression against previous FTLC is noise decoding, up 25.8% in instructions. Incompressible data forces frequent symbol lookups, making reconstruction of the compact table more expensive.

## What changed in FTLC

The [driver](../../src/driver/main.cpp) selects the stage. [Inlining](../../src/ir/inline.cpp), [packed writes](../../src/arch/mcu/append.h), [index analysis](../../src/arch/mcu/rv32.h), [Xtensa recognition](../../src/arch/mcu/xtensa.h) and the [ILP32 exporter](../../src/arch/ia32/export.cpp) work on typed FTLC IR. There are no function-name, source-text or fixture tests in these passes. The experimental exporter uses FTLC's 32-bit WASI frontend layout. Espressif LLVM `llc` handles final machine selection, scheduling, register allocation and object emission, with constrained inline assembly from FTLC for selected operations. Clang compiles the original C separately. No external optimizer, rewritten C input or replacement compression library is involved.

| Cumulative stage | Instructions | Code | Constants | Main change |
|---|---:|---:|---:|---|
| legacy | 1,277,074 | 5,627 | 5,376 | Prior Xtensa profile |
| share | 1,264,063 | 3,463 | 5,376 | Hoist byte bases and share substantial callees outside loops |
| append | 1,228,886 | 3,455 | 5,376 | Prove byte append and narrow the table mask |
| portable | 1,094,600 | 3,227 | 4,480 | Batch proven copies, fold byte offsets, narrow induction and compact the linear table initializer |
| default | 981,728 | 3,151 | 4,480 | Xtensa loop, field extraction, CRC schedule and bit-writer simplification |

Sharing alone increased modeled LX6 cycles from 1,954,944 to 1,978,797 due to transfers and split branch targets. The later stages recover that cost. Batched overlapping copies preserve sequential load/store order, including distance one. A trial hardware loop for clearing scratch increased spills in the hash loop and was dropped.

### Match search

The intermediate loop advanced a scalar index, computed two addresses, compared bytes, tested a constant cap and checked the end position. In the new path FTLC requires exactly the expected two byte reads, increment, two unsigned exit tests and a single merged length. It rejects extra stores, side effects and other live results. The first comparison is unconditional at this point in the CFG. For `first = uint32(i + 1)`, the count is `1 + min(cap - 1, end - min(end, first))`. The two unsigned minima handle a wrapped first increment and keep the count positive.

The linked default LX6 body begins at 0x400814fd. The LX7 body begins at 0x403814fd. Both first loads fit in a four-byte fetch word. Here is the executed inner sequence with symbolic labels.

```asm
    loop    a9, done
    l8ui    a14, a13, 0
    l8ui    a15, a12, 0
    addi.n  a13, a13, 1
    bne     a14, a15, done
    addi.n  a12, a12, 1
done:
    sub     a10, a12, a10
```

Only equal bytes advance the second pointer. A taken branch to LEND exits immediately. The count excludes the mismatch, and neither pointer is read ahead. The trace contains 4,230 LOOP setups and 11,337 hardware backedges for 15,567 byte pairs. The instruction between the second load and the comparison is independent. The setup jumps over possible padding and places MOV.N followed by LOOP at the aligned label. See [Cadence, sections 4.3.2.2–4.3.2.4](https://login.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf#page=85).

### CRC and bit packing

The earlier selector sometimes emitted SSR, SRL, AND and ADD before a word load. The new selector uses EXTUI to isolate the byte and ADDX4 to form its word address. [Cadence's EXTUI definition](https://login.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf#page=68) and [ADDX4 definition](https://www.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf#page=336) describe those operations. The four-slice path has three independent table results in registers before the first XOR. The fourth load reuses the second temporary.

```asm
    extui   a5, a10, 16, 8
    addx4   a5, a5, a14
    l32i.n  a5, a5, 0
    xor     a15, a15, a6
    extui   a6, a10, 24, 8
    addx4   a6, a6, a4
    l32i.n  a6, a6, 0
    xor     a15, a15, a5
    xor     a15, a15, a6
```

Compared with portable, the default removes 33,296 instructions from the CRC function. Across the codec, immediate load-use pairs fall from 129,891 to 73,602. The bit writer folds a constant addition into a comparison only when the mask proves no unsigned overflow. For example, `(p & 31) + 8 > 32` becomes `(p & 31) > 24`. A proven high byte and a redundant shift pair also disappear. The symbol function falls from 146,008 to 134,517 instructions.

GCC already uses hardware loops, with 14,488 loop backedges on LX6. The larger gap comes from the representation of the work. On LX6, GCC and Clang execute 190,520 and 298,143 L32I instructions, with no L8UI or L16UI in the traced codec. FTLC default executes 102,483 L32I, 73,399 L8UI and 11,984 L16UI. Its 15,500 SRL instructions compare with 112,609 for GCC and 113,739 for Clang. Counts group density encodings with their base mnemonic.

### The smallest profile

The common CRC transformation checks all 256 entries for linearity and rebuilds the writable first slice from 32 nibble contributions. Reducing the slice count from four to one saves 3,072 bytes. Tiny then searches for a smaller representation of an existing paired lookup. For each candidate prefix length it verifies every entry with integer arithmetic. This codec admits five low key bits and a reversed suffix. With `base = table[key & 31]`, the original pair equals `base + (rev8[key >> 5] >> (13 - (base >> 12)))`. All 512 possible keys agree. If the proof fails the full table remains. Reusing the existing reversal array cuts the pair table from 1,024 to 64 bytes. Added instructions cost 36 code bytes and 81,815 executed instructions over small.

## Measurement and limits

The [unchanged IR960 source](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c) implements a single fixed-Huffman DEFLATE block with a gzip wrapper and 4 KiB input limit. This is a narrow workload. Its SHA-256 is `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. All 20 primary binaries reproduced the [four reference hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json) and lengths 80, 1,784, 1,293 and 4,337 bytes. Each output was inflated with host zlib and decoded by the measured codec. The previous FTLC and both control traces matched the earlier per-call edge files exactly.

The [extra tests](check.py) ran the same codec objects on 225 more inputs per build, including empty input, 4 KiB limits, overlapping matches and mismatches around length 258. They compared bytes with a separate host build, checked guard words and required checksum damage to be rejected. A separate [73-byte prefix probe](probe.c) checks 25,600 cases per core and verifies that a counter store prevents scan substitution.

The [build script](../mcu/compile.py) uses the windowed ABI, static code, function and data sections, and Espressif GCC 14.2.0 and Espressif LLVM 18.1.2. [Tracing](../mcu/trace.py) runs Espressif QEMU 9.0.0 with the matching machine, one guest instruction per translation block and chaining disabled. It saves PC transitions for the eight calls. The [cycle model](../mcu/model.py) starts at one cycle per instruction, adds 3/2 per nonsequential transfer and 2/1 per immediately consumed load on LX6/LX7 respectively, plus one if the destination instruction straddles a four-byte fetch word. Hardware loopbacks have no extra branch cost. The [ESP32 configuration](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32/include/xtensa/config/core-isa.h) and [ESP32-S3 configuration](https://github.com/espressif/esp-idf/blob/v5.4.2/components/xtensa/esp32s3/include/xtensa/config/core-isa.h) document the loop option, four-byte fetch and differing data pipeline delays. The penalties are modeling choices. Light removes split and load costs and subtracts one cycle per charged transfer. Stressed adds one per charged transfer and memory beat. Both scenarios retain the default's lead.

No physical timer or CCOUNT measurement was made. Cache misses, flash stalls, bus contention, window spills on exceptions, detailed pipeline interactions and extra loop setup latency are outside this model. Use ordinary byte-addressable RAM, aligned original word buffers, hardware loops enabled and normal execution outside exception mode. The experimental path supports freestanding little-endian integer kernels and ILP32 arguments. Check new programs and hardware layouts separately.

## Reproduce

From the repository root on Apple Silicon with Xcode command line tools and Python 3.12, use a virtual environment. The full run obtains the pinned compiler bootstrap, Espressif tools and IR960 checkout.

```sh
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh study/xtensa/run.sh
```

In the packaged study, `python3 study/xtensa/replay.py` needs only pyelftools and the saved artifacts. It checks the source hash, recomputes counts and cycle estimates, verifies trace and binary hashes, and checks loop placement. To regenerate one build after setup use `python3 study/xtensa/run.py tiny` and then `python3 study/xtensa/replay.py --write` with all other profiles present.

```sh
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/xt/ftftlc-ilp32 -S -O3 --emit-mcu=esp32s3 build/codec.c >build/xt/sample.ll
build/mcu/esp-clang/bin/llc -O3 -mcpu=esp32s3 -relocation-model=static -function-sections -data-sections -filetype=obj build/xt/sample.ll -o build/xt/sample.o
```

Use `esp32` for both CPU arguments on LX6. The profile options are `--emit-mcu`, `--emit-mcu-two`, `--emit-mcu-small` and `--emit-mcu-tiny`. The diagnostic choices `--emit-mcu-legacy`, `--emit-mcu-share`, `--emit-mcu-append` and `--emit-mcu-portable` reproduce the stages above.
