# Apple Silicon lookup and decimal conversion

[All ten tasks](../windows/results/summary.md) · [Raw M4 Max counters](../windows/results/apple.json) · [Additional runs](control.json) · [Compiler passes](https://github.com/mitgor/ftftlc/commit/c48ef5091399d349b8a342bfd3d6b4c82537d5d6) · [Block placement](https://github.com/mitgor/ftftlc/commit/8cec83b942ca30729dbe552c0c1e9875de705bcb)

On the Apple M4 Max, both loops now use less CPU time than all three comparison builds. Lookup took **2.979 µs** per 2,048 queries, 9.6% less CPU time than Apple Clang. Decimal conversion took **2.322 µs** per 2,048 values, 52.2% less than upstream FTLC and 60.9% less than Clang. Each compiler built the [unchanged worker](../../benchmarks/native10/worker.c) with `-O3` and its default CPU target.

| Task and metric | FTFTLC | FTLC | Apple Clang | GCC |
|---|---:|---:|---:|---:|
| Lookup CPU time, µs | **2.979** | 3.487 | 3.297 | 4.064 |
| Lookup cycles | **11,678** | 13,649 | 12,908 | 15,894 |
| Lookup instructions | **58,970** | 66,989 | 64,770 | 73,670 |
| Decimal CPU time, µs | **2.322** | 4.858 | 5.945 | 6.457 |
| Decimal cycles | **8,756** | 18,486 | 22,488 | 24,432 |
| Decimal instructions | **67,652** | 92,628 | 145,865 | 147,910 |

The median absolute deviations for FTFTLC and Clang on lookup were 0.25% and 0.30% of their respective medians. Both workers received more than 97% of one core and retired over 99% of instructions on performance cores during this task. Median wall times were 2.996 and 3.313 µs. Results describe repeated in-memory data on one machine.

## What changed in lookup

The [input](../../benchmarks/extended/cases.py) contains 1,024 two-word records followed by 2,048 queries. The key is in the first word and the payload in the second. The earlier compiler tested for an empty slot and a matching key with separate branches. It shifted the slot for each new key load and then recomputed the winning payload index. Apple Clang used a conditional compare and a preadjusted base for payloads, but still scaled the slot on each retry.

The [late comparison fold](../../src/ir/condchain.cpp) lets the ARM64 backend use `CCMP` when both exits select the same values. The [record pass](../../src/arch/a64/record.h) keeps a byte offset through the loop. It requires the initial logical shift and the retry mask to prove that all slots fit in 29 bits. Scaling by eight then fits in an unsigned 32-bit register. The address transformation applies to this IR pattern independently of the hash multiplier, key distribution or table size.

The disassembly below shows the initial check, the shared payload load and one collision step. The input base is `x0`, the payload base is `x9 = x0 + 4`, and `w12` holds the query.

```asm
    lsl  w13, w13, #3
    ldr  w14, [x0, w13, uxtw]
    cmp  w14, #0
    ccmp w14, w12, #4, ne
    b.ne retry
done:
    ldr  w12, [x9, w13, uxtw]
    str  w12, [x2, w11, uxtw #2]
    // Outer loop and return omitted.
retry:
    add  w13, w13, #8
    and  w13, w13, #0x1ff8
    ldr  w14, [x0, w13, uxtw]
    cmp  w14, #0
    ccmp w14, w12, #4, ne
    b.eq done
```

When the key is zero, the immediate flags in `CCMP` set Z. Otherwise the comparison sets Z for an exact match. Both cases take the same exit. The mask is the original 1,023 shifted by three. The compiler emits five guarded retries per loop, with a backward branch on the last mismatch. The query order, wraparound, payload of an empty slot and aliasing behavior stay intact.

On this input 1,185 queries finished at the initial slot. The remaining 863 required 5,029 additional probes. Counting instructions in the two loops predicts a saving of **8,017 instructions per task**.

* Each retry avoids a shift, saving 5,029 instructions.
* Each payload avoids a shift and an addition, saving another 4,096.
* On 512 misses the old zero check skipped two instructions. The conditional compare sequence pays those 1,024 instructions, plus one addition to set up the payload base.
* The 83 queries finishing on a multiple of five retries each pay one extra branch to the payload load.

This estimate excludes harness and operating system activity. The control run measured a difference of 8,020 retired instructions per task between PR #3 and the current build. The [probe counter](count.py) reproduces the calculation from the exact input.

Block order mattered. In the first unrolled version, even an immediate hit jumped over the retry group. It beat Clang on the standard input but regressed on the sparse table. Placing retries after the return lets the first hit fall through to the payload load. Short trials showed a large improvement on sparse inputs with a similar instruction count. We did not measure branch misses, so the precise microarchitectural cause remains open. All published timings use the final layout.

## What changed in decimal conversion

The [decimal loop](../../benchmarks/suite/kernels.c) consumes 11,057 bytes and emits 2,048 unsigned values. The [shared matcher](../../src/arch/byte_fields.h) recognizes the induction variable, accumulator, output count and both loop exits. The [ARM64 pass](../../src/arch/a64/radix.h) extracts the radix, byte adjustment and separator from the IR.

The original loop used `MADD` followed by a dependent subtraction and a length check on every digit. The revised loop tests whether ten bytes remain, then lets each nonseparator fall through to the next position. The byte adjustment can execute independently of the preceding accumulator.

```asm
ldrb w8, [x14]
cmp  w8, #0x2c
b.eq emit_at_zero
sub  w8, w8, #0x30
madd w13, w13, w10, w8
ldrb w8, [x14, #1]
cmp  w8, #0x2c
b.eq emit_at_one
```

A delimiter commits the previous accumulator before any load from the next field. Each exit updates the position by the number of consumed bytes. A full group without a separator carries its partial result forward. Short tails enter the original scalar loop with the current position, count and accumulator. This preserves empty fields, unterminated input, arbitrary bytes and arithmetic modulo 2³². Ten bytes is an unroll factor. Field length is unrestricted.

The complete worker’s Mach-O `__text` grew by 400 bytes, from 30,068 to 30,468. Both executables occupy 83,952 bytes. The new paths run at `-O3` on macOS ARM64 with size optimization disabled.

## Control runs and table occupancy

We ran the [merged PR #3 worker](https://github.com/mitgor/ftftlc/commit/ba3cfb6bb373300cea467c62b77dabfa145b6c1e), current FTFTLC and Clang concurrently in a separate experiment. The same warmup and sampling protocol applied. This isolates the compiler change better than comparing measurements collected at different times.

| Standard task | CPU time reduction vs PR #3 | Cycle reduction | Instruction reduction |
|---|---:|---:|---:|
| Lookup | 14.31% | 14.12% | 11.97% |
| Decimal | 53.72% | 53.71% | 26.95% |

Compare times within each run. In this repeat the current worker spent 98.8% of elapsed time scheduled on lookup, with 99.5% of retired instructions on performance cores. Its median cycles per CPU nanosecond were 3.92 in the main run and 3.48 here.

The [extra inputs](../windows/probes.py) use 2,048 queries with half hits at two occupancies. The standard fixture has 75% hits. The hit rate and query sequence also affect the cost, so the three rows do not isolate occupancy alone.

| Occupied slots | Mean probes | Longest chain tested | FTFTLC µs | Clang µs | FTFTLC cycles | Clang cycles |
|---|---:|---:|---:|---:|---:|---:|
| 256 (25%) | 1.25 | 7 | 1.122 | 1.090 | 4,407 | 4,287 |
| 768 (75%, standard) | 3.46 | 55 | 3.342 | 3.722 | 11,644 | 12,912 |
| 896 (87.5%) | 13.73 | 136 | 10.413 | 15.741 | 40,923 | 61,742 |

FTFTLC took **2.93% more CPU time** than Clang on the sparse table even though it retired 2.72% fewer instructions. Only 383 of 2,048 queries needed a retry there. On the crowded table FTFTLC took **33.85% less CPU time** and retired 12.78% fewer instructions. FTFTLC led Clang on the standard case by 10.21% in this repeat. The benefit varies with the number and order of probes.

## Reproduction and checks

Use the [macOS instructions](../windows/README.md#macos) from the repository root. This run used macOS 27.2.1, FTLC 0.5.9, Apple Clang 21.0.0 and Homebrew GCC 16.2.0. All 27 source and input hashes match the [previous run](https://github.com/mitgor/ftftlc/blob/ba3cfb6bb373300cea467c62b77dabfa145b6c1e/study/windows/results/apple.json). The three comparison binaries also have identical hashes.

The [counter library](../../benchmarks/suite/counters.c) reads macOS process user and system time, cycles, retired instructions and performance-core instructions. Each single-threaded worker warms up for three CPU seconds and runs ten samples of at least two CPU seconds. The harness rotates launch order, checks batch totals and compares full outputs before and after timing. Reported values are medians per task. The [CSV](../windows/results/native.csv) includes wall times and variability. There is no frequency or core-affinity lock.

```sh
set -e
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
python3 study/apple_probe/check.py
python3 study/apple_probe/count.py
build/ftftlc -O3 study/apple_probe/check.c -o build/probe-check
build/probe-check
build/ftftlc -O3 benchmarks/native10/regress.c -o build/regress
build/regress
llvm-objdump -d --no-show-raw-insn build/cycles/ftftlc
```

The [macOS CI job](../../.github/workflows/benchmarks.yml) runs correctness checks separately from the M4 Max timing experiment. The [IR test](check.py) checks for the scaled retry loop, the decimal fast path and the existing five-byte varint path. It also compiles [seven variations](variants.c) spanning four radices and three table sizes. All 2,688 cases matched Clang at `-O0` byte for byte with FTFTLC at each of `-O2`, `-O3` and `-Os`. The [differential test](check.c) exercises 9,234 byte streams, 133,120 queries and zero queries, including overlapping buffers, collisions across the last slot and nonzero payloads at empty keys.

For the additional runs, build the previous worker from `ba3cfb6` in a separate checkout with the same prepared codec and copy its `build/cycles/ftftlc` to `build/cycles/baseline`. After the four-compiler run, invoke `python3 study/apple_probe/compare.py --run`. It checks the input and worker hashes and writes `build/cycles/control.json`. Without arguments it audits [the published control samples](control.json) offline. Use `python3 study/windows/publish.py` to verify the four-compiler report.
