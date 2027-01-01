# Apple M4 Max · in-place RGBA and bounded lookup retries

[All 15 results](results.md) · [Five disassemblies](loops.asm) · [Windows and Apple charts](../windows/results/summary.md) · [Raw samples](run.json)

The [ARM64 compiler](https://github.com/mitgor/ftftlc/commit/aaa0db69bb30992143977b71328f510f0a3aca6f) and [PR #22 merge](https://github.com/mitgor/ftftlc/commit/44fb4a5eff6e8438754d843ae45529f6b9509943) ran alongside FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. All five compiled the same sources at plain `-O3`. The control includes the [previous Apple optimizations](../apple_wide/README.md) and the [Windows changes](../windows/blend.md).

## Results against PR #22

FTFTLC recorded the lowest median CPU time, cycles and retired instructions of the four compilers on all 15 workloads. Across the 15 per-workload CPU ratios, the geometric mean speedup was 2.66× over FTLC, 1.99× over Clang and 2.36× over GCC. The performance-core filter retained 316,960 of 552,254 batches (57.4%). FTFTLC also recorded the lowest CPU time on all 15 workloads with all batches included.

The standard lookup was faster in all ten paired samples. For compositing with separate output, the shorter setup saved six instructions per call. The time difference was smaller than the new build’s 0.30% median absolute deviation.

Each call uses 2,048 queries or 2,048 pixels. Changes use unrounded medians against the merged compiler. Negative percentages indicate reductions.

| Workload and metric | FTFTLC | PR #22 | FTLC | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, CPU µs | 3.0759 | 3.2083 | 4.5449 | 4.3057 | 5.2823 | −4.13% |
| Lookup, cycles | 9,230 | 9,660 | 13,696 | 12,969 | 15,903 | −4.45% |
| Lookup, instructions | 44,710 | 49,270 | 67,032 | 64,809 | 73,716 | −9.26% |
| Compositing, CPU µs | 0.4700 | 0.4710 | 3.6822 | 1.2281 | 3.6051 | −0.20% |
| Compositing, cycles | 1,428 | 1,428 | 11,213 | 3,739 | 10,988 | −0.01% |
| Compositing, instructions | 6,335 | 6,341 | 67,652 | 18,997 | 67,647 | −0.10% |

Including migrations, lookup took 3.2558 µs versus 3.4213 µs for PR #22. Standard compositing took 0.5034 µs versus 0.5019 µs. The small compositing difference reverses direction, so the data support a setup instruction saving with effectively unchanged throughput on separate output.

The [repeat](results.md#separate-repeat-and-table-occupancy) measured a 3.84% reduction on standard lookup and a 0.13% increase on separate-output compositing. At 87.5% occupancy lookup took 2.40% less CPU time and retired 18.76% fewer instructions. At 25% occupancy it retired 7.18% more instructions for essentially unchanged time (−0.14%). The range check costs instructions even on a short collision chain.

## Alpha compositing

Windows can make alpha opaque during the saturating pack. NEON uses rounded narrowing adds to reproduce division by 255 exactly. The same saturation trick does not apply. In short assembly trials, splitting the channels cost more cycles than the packed loop. The [blend pass](../../src/arch/rgba.h) keeps four vectors of packed pixels in flight and uses the existing 49-instruction loop for 16 pixels.

The [constant emitter](../../src/arch/a64/codegen.cpp) now recognizes local vectors containing four words whose bytes repeat. For the alpha shuffle it builds just the four byte indices and duplicates them twice. This takes five instructions instead of ten.

```asm
mov      w15, #0x703
movk     w15, #0xf0b, lsl #16
fmov     s17, w15
zip1.16b v17, v17, v17
zip1.8h  v17, v17, v17
```

The new overlap test takes one fewer instruction. A forward pass reads both inputs before storing each group. If output begins at or below the foreground, stores cannot touch future pixels. At the exact background address each store replaces only background pixels already read. The compiler strips pointer tags for this comparison and retains the original pointers for memory accesses. The scalar path preserves order for other overlaps and handles the final one to three pixels.

The standard input uses separate output. The [foreground alias experiment](results.md#foreground-as-output) exercises the extra vector path separately. It includes one buffer restore per batch and runs only the two FTFTLC builds. It took 0.4213 µs per call compared with 3.1916 µs on PR #22, a **7.58× speedup**. The first call produces fully opaque pixels. Further calls in the batch reuse those pixels, so this measures repeated in-place throughput on resident buffers.

## Key-value lookup

As in the Windows pass, an aligned 64-bit load fetches the key and payload together. Only a match or empty slot needs the high half. The [ARM64 pass](../../src/arch/a64/record.h) now groups 32 queries on macOS and adapts the [Cortex-A76](../rpi5/README.md) constant-offset retry sequence. The M4 Max uses six retries per check instead of the A76’s eighteen. For a table of 1,024 slots, the last safe start is slot 1,017.

```asm
cmp   w7, #0x3f9
b.hi  masked_step
add   x6, x0, x7, lsl #3
ldr   x5, [x6, #8]
cmp   w5, #0
ccmp  w5, w8, #4, ne
b.eq  use_payload
ldr   x5, [x6, #16]
```

These offsets remove an increment and mask per intervening probe. Each load follows the previous termination check. On six consecutive collisions the loop advances six slots and tests again. Near the boundary it takes one masked step, so wrapping remains safe. The table must precede the queries in the same word array. Short groups, alignment failures and possible index overflow keep the word-load fallback. Each output store still precedes the next query load, including when output aliases future queries.

The tradeoff is code size. Including guards, cold retries and cleanup, lookup grew from 404 to 1,556 instructions (+4,608 bytes). Compositing shrank from 145 to 139 instructions (−24 bytes). Mach-O padding kept the native worker at 83,952 bytes. The [full assembly](loops.asm) includes both versions.

## Measurement and validation

Five single-threaded workers ran concurrently on the M4 Max. The [controller](../../benchmarks/apple/batches.py) rotated launch order and checked outputs before and after timing. Each worker warmed up for three CPU seconds, then collected ten synchronized samples of at least two CPU seconds each. Each sample sums batches with at least 99% of instructions retired on performance cores. The median of the ten per-call rates is reported. CPU time comes from user and system time, with hardware cycles and retired instructions from [macOS process counters](../../benchmarks/suite/counters.c).

The machine was busy. CPU time excludes time waiting to run, but clock speed, shared resources and core placement can still affect it. See [all batches including migrations](results.md#cpu-time-including-all-batches-in-µs), per-worker scheduling shares in the [CSV](../windows/results/native.csv) and [separate repeats](results.md#separate-repeat-and-table-occupancy). The additional density tests change the hit rate too. Compare compilers within a row.

An [independent rebuild](rebuild.json) reproduced the driver and all three FTFTLC workers byte for byte. The [RGBA checks](../apple_extended/check.sh) cover all 16,777,216 channel triples against GCC and 7,224 buffer cases per level. [Lookup checks](../apple_groups/check.c) exercise 42,120 cases per level including wrapped chains, both alignments, tails and aliases at `-O2`, `-O3` and `-Os`.

## Reproduce

From this checkout on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, build both measured revisions.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before 44fb4a5eff6e8438754d843ae45529f6b9509943
git worktree add --detach build/after aaa0db69bb30992143977b71328f510f0a3aca6f
sh build/before/build-macos.sh
sh build/after/build-macos.sh
cp build/before/build/ftftlc build/control
cp build/after/build/ftftlc build/ftftlc
cp build/after/build/ftlc-a64-macos build/ftlc-a64-macos
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/control
sh study/apple_extended/check.sh
sh study/apple_groups/check.sh
python3 study/apple_release/check.py
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
python3 study/apple_cursor/inplace.py
```

Fresh measurements go to `build/standard/{batches,repeat,alias}`. To verify the archived measurements, tables and charts on any host, run the following.

```sh
python3 study/apple_extended/verify.py --cursor
python3 study/apple_extended/chart.py --cursor
python3 study/windows/publish.py
```
