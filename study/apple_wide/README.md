# Apple M4 Max · streaming RGBA and paired records

[All 15 results](results.md) · [Assembly from five executables](loops.asm) · [Windows and Apple charts](../windows/results/summary.md) · [M4 Max samples](run.json)

The [measured compiler](https://github.com/mitgor/ftftlc/commit/ebb4856fc572233397c0f1375a5fed0f84f1cc8e) builds on [FTFTLC 0.4.0](https://github.com/mitgor/ftftlc/releases/tag/v0.4.0). The [Windows experiments](../windows/blend.md) suggested two ways to reduce loop overhead. Keep more pixels in flight and distribute collision branches over more queries. The ARM64 changes are in the compiler. All five builds use the original benchmark sources, inputs and reference outputs at plain `-O3`.

## Results against 0.4.0

FTFTLC led FTLC 0.5.9, Apple Clang 21 and GCC 16.2 on **15 of 15** inputs for median CPU time, **15 of 15** for cycles and **15 of 15** for retired instructions. Counting all recorded batches, FTFTLC led on 15 inputs for CPU time.

Each call processes 2,048 pixels or 2,048 queries. The change column uses unrounded medians against 0.4.0, measured alongside the new build. Negative values indicate reductions.

| Workload and metric | FTFTLC | 0.4.0 | FTLC | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Compositing, CPU µs | 0.4645 | 0.4645 | 3.6402 | 1.2182 | 3.5700 | 0.00% |
| Compositing, cycles | 1,428 | 1,428 | 11,198 | 3,741 | 10,992 | +0.05% |
| Compositing, instructions | 6,342 | 7,234 | 67,657 | 18,998 | 67,649 | -12.34% |
| Lookup, CPU µs | 3.2339 | 3.3931 | 4.5729 | 4.3361 | 5.2962 | -4.69% |
| Lookup, cycles | 9,670 | 10,111 | 13,706 | 12,976 | 15,926 | -4.37% |
| Lookup, instructions | 49,275 | 51,380 | 67,033 | 64,817 | 73,724 | -4.10% |

Lookup took less CPU time in all ten synchronized samples. Compositing saved 12.34% of retired instructions. Its median CPU time was effectively unchanged and its cycle count rose 0.05%. The new bulk loop still needs the same vector arithmetic.

The [separate repeat](results.md#separate-repeat-and-table-occupancy) measured a 3.93% CPU time reduction on the standard lookup and a 0.04% reduction on compositing. Occupancy matters. The 25%-full table took **4.03% more CPU time** than 0.4.0 despite 9.21% fewer instructions. The 87.5%-full table took 0.26% less time. Both extra inputs use a 50% hit rate. The new build still led FTLC, Clang and GCC on both. The compiler does not know the table occupancy at compile time.

Varint decoding had the largest CPU time increase among the standard inputs at 0.68%. Other than lookup, the largest decrease was 1.46% for NGINX hashing. That workload runs identical machine code in both C workers, so its difference illustrates run-to-run variation.

Across the 75 compiler and workload combinations, 50.9% to 62.6% of recorded batches met the performance-core threshold. This was a busier run than the [previous M4 Max study](../apple_groups/README.md). For example, the 0.4.0 control and the new build both averaged about 3.07 cycles per CPU nanosecond on compositing. The earlier integrated build recorded about 3.91. Comparing absolute times between those runs would mix clock changes with compiler effects.

## Alpha compositing

The [NEON lowering](../../src/arch/rgba.h) keeps 16 RGBA pixels packed in four 128-bit registers. The [previous loop](../apple_groups/README.md#alpha-compositing) calculated three addresses, issued four paired loads and two paired stores, then incremented the pixel index. The new loop advances each stream with its memory operation. The output pointer is also the loop counter.

```asm
ld1.16b { v19, v20, v21, v22 }, [x14], #64
ld1.16b { v23, v24, v25, v26 }, [x8], #64
// 44 vector instructions
st1.16b { v0, v1, v2, v3 }, [x7], #64
cmp     x7, x13
b.ne    loop
```

The compiler keeps the pointer updates next to the loads and schedules all four opaque-alpha operations after narrowing. This lets the allocator reuse four consecutive registers. The [emitter](../../src/arch/a64/codegen.cpp) checks the physical registers and offsets before combining pairs. With other register assignments it can still emit individual or paired transfers.

Each group of four pixels uses `TBL` to broadcast alpha, `EOR` to complement it, and `UMULL` and `UMLAL` on each half to compute the weighted sum. For a sum `s` up to 65,025, `URSHR` gives `(s+128)>>8`. `RADDHN` and `RADDHN2` then compute `(s+128+((s+128)>>8))>>8` exactly. The last `ORR` forces opaque alpha. A four-pixel loop and scalar tail handle short spans. Overlapping inputs and output retain the scalar path.

The bulk loop falls from 56 to 49 instructions per 16 pixels. The same 44 arithmetic and shuffle instructions still run. An exploratory channel-separated version used `LD4` and `ST4` to skip alpha arithmetic. Despite a lower instruction count it took roughly 1,630 cycles for 2,048 pixels in a short performance-core test, versus about 1,430 for packed RGBA. That experiment was discarded and is excluded from all charts.

## Key-value lookup

The [record pass](../../src/arch/a64/record.h) now distributes 32 unrolled retries across 16 queries instead of eight. Each position gets two retries before looping. The two offsets come from the same origin. Each load remains behind the test for the preceding slot. A long collision chain can continue until a matching key or an empty slot is found.

When a table of two-word records precedes the queries in the same word array, the initial hash and the wrap mask bound every record below the first query. On the nonwrapping path the next key and its payload can share one aligned doubleword load. The low word is the key on little-endian Apple Silicon. A hit or an empty key selects the high word without a second dependent load.

```asm
ldr     w8, [x13], #4
mul     w7, w8, w14
lsr     w7, w7, #22
ldr     x6, [x0, w7, uxtw #3]
cmp     w6, #0
ccmp    w6, w8, #4, ne
b.ne    retry
lsr     x8, x6, #32
str     w8, [x10], #4
```

The compiler checks the table base for eight-byte alignment. Short inputs, a possible unsigned subscript wrap, an address aligned to four bytes but not eight or an incomplete final group use the compact word-load loop. Each result store still precedes the next query load. Outputs may overwrite records or later queries. A different input array or insufficient space before the first query prevents the paired load transformation.

This trades code size for fewer dynamic instructions. The lookup function grew from 324 to 404 ARM64 instructions including alignment padding (+320 bytes). Compositing shrank from 149 to 145 (−16 bytes). See the [complete functions](loops.asm) for the guards and cleanup paths.

## Measurement and validation

The M4 Max ran five single-threaded workers concurrently. Each sample started at a barrier. The [controller](../../benchmarks/apple/batches.py) rotated launch order across workloads and verified the output before and after timing. After three seconds of process CPU warm-up, each worker collected ten samples with at least two CPU seconds each. It used batches targeting 5 ms, retaining those with at least 99% of instructions retired on performance cores. The totals for each sample are divided by its completed repetitions. The tables report the median of those ten rates.

System load varied during this run. CPU time excludes time waiting for a core, but frequency, migration and shared resources affect results. Compare the builds within this run. The [unfiltered medians](results.md#cpu-time-including-all-batches-in-µs) include all recorded batches. The [repeat](results.md#separate-repeat-and-table-occupancy) uses the same five executables and adds two table densities. These extra runs are separate from the 15-workload results.

The release compiler matches the [0.4.0 macOS manifest](../windows/results/release-macos.json). The name `previous` changes the Mach-O signature identifier. All bytes before the signature data indicated by `LC_CODE_SIGNATURE` matched the release workers, including the text sections. The new C and C++ application workers match their release binaries byte for byte. The changes affect the native worker. The [independent rebuild](rebuild.json) reproduces the new compiler and all three FTFTLC workers.

## Reproduce

From the repository root on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, use the measured revisions.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/measure-apple ebb4856fc572233397c0f1375a5fed0f84f1cc8e
git worktree add --detach build/control-apple 8d5436d785123b935b05ec0bd5d9fc072bcbffb4
sh build/control-apple/build-macos.sh
sh build/measure-apple/build-macos.sh
cp build/measure-apple/build/ftftlc build/ftftlc
cp build/measure-apple/build/ftlc-a64-macos build/ftlc-a64-macos
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/control-apple/build/ftftlc
sh study/apple_extended/check.sh
sh study/apple_groups/check.sh
python3 study/apple_release/check.py
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
```

[Alpha tests](../apple_extended/check.sh) compare all 16,777,216 channel triples with a GCC reference and exercise 7,224 buffer cases per optimization level. [Lookup tests](../apple_groups/check.c) cover 42,120 combinations per level including both alignments, wrapped collisions, overlapping records and results that overwrite future queries. The checks run at `-O2`, `-O3` and `-Os`.

New measurements go to `build/standard/batches` and `build/standard/repeat`. To verify the archived logs, four-workload chart and combined Windows and Mac tables on any host, run the following.

```sh
python3 study/apple_extended/verify.py --wide
python3 study/apple_extended/chart.py --wide
python3 study/windows/publish.py
```
