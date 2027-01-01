# Apple M4 Max · grouped RGBA blending and lookup

[All 15 results](results.md) · [Disassembly for five builds](loops.asm) · [Windows and Apple charts](../windows/results/summary.md) · [Raw samples](run.json)

The [ARM64 compiler](https://github.com/mitgor/ftftlc/commit/fe8397cadc0d872edcc587b5c6f2ccdb84e87d04) and the [merged PR #24 compiler](https://github.com/mitgor/ftftlc/commit/a61ad4c4474be8e82ca6db594ab43553fefbc61e) ran alongside FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. All five compiled the same sources at plain `-O3`. The control includes the [previous Apple optimizations](../apple_cursor/README.md) and the [Windows work](../windows/blend.md). The benchmark sources, fixtures and timing protocol are unchanged.

## Results against PR #24

FTFTLC led the three comparison compilers on median CPU time, cycles and retired instructions in all 15 workloads. Across the 15 per-workload ratios, geometric mean CPU speedup was **2.01× over Clang**, **2.38× over GCC** and **2.70× over FTLC**. Against the merged FTFTLC control, the geometric mean speedup was 1.010×.

| Task and metric per call | PR #24 | FTFTLC | Change | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, CPU µs | 3.3986 | 2.9678 | −12.68% | 5.0251 | 4.7536 | 5.8270 |
| Lookup, cycles | 9,332 | 8,116 | −13.03% | 13,691 | 12,974 | 15,881 |
| Lookup, instructions | 44,697 | 42,250 | −5.48% | 67,008 | 64,791 | 73,697 |
| Compositing, CPU µs | 0.5360 | 0.5356 | −0.08% | 4.2072 | 1.4016 | 4.1190 |
| Compositing, cycles | 1,425 | 1,424 | −0.03% | 11,220 | 3,738 | 10,963 |
| Compositing, instructions | 6,335 | 6,142 | −3.03% | 67,648 | 18,997 | 67,642 |

Percentages use unrounded medians. Each call processes 2,048 queries or pixels. Lookup used less CPU time in all ten paired samples. The [repeat](results.md#separate-repeat-and-table-occupancy) measured a 12.30% reduction. Two extra inputs with 50% hits gave smaller savings of 2.48% at 25% table occupancy and 2.76% at 87.5% occupancy.

Compositing split the ten paired samples evenly. The repeat measured a 0.04% increase in CPU time. Both trials showed 3.03% fewer instructions, with essentially unchanged cycles. On this machine the extra loop tests cost little relative to the vector arithmetic. Median time on each of the other 13 tasks changed by less than 0.5% against PR #24.

The performance-core rule retained 306,615 of 449,035 batches (68.3%). Including all batches, FTFTLC still led all 15 tasks on CPU time. Absolute times moved between runs. For example, 1,424 cycles in 0.5356 µs for compositing implies about 2.66 GHz. In the repeat 1,422 cycles in 0.4825 µs implies about 2.95 GHz. These ratios of medians approximate the effective clock rate, and the change is much larger than the difference between the two FTFTLC builds on that loop.

## Alpha compositing

The [NEON blend](../../src/arch/rgba.h) adopts the Windows strategy of processing 64 pixels per main loop branch. Each of four groups consumes 64 bytes from each plane and writes 64 bytes. Advancing each pointer immediately after its four vector accesses lets the backend fold the update into a post-indexed instruction. Each group can reuse the same registers. The [measured worker](loops.asm) has no spills in this loop.

```asm
ld1.16b  {v19, v20, v21, v22}, [x14], #64
ld1.16b  {v23, v24, v25, v26}, [x8], #64
tbl.16b  v27, {v19}, v17
eor.16b  v28, v27, v18
umull.8h v7, v19, v27
umull2.8h v19, v19, v27
umlal.8h v7, v23, v28
umlal2.8h v19, v23, v28
```

The shuffle broadcasts each foreground alpha. XOR with all ones gives the complementary weight. Widening multiply and multiply-add produce a sum bounded by 65,025. The existing `URSHR` and `RADDHN` sequence rounds the division by 255 exactly, then `ORR` sets opaque alpha. The old loop issued 49 instructions per 16 pixels. Four groups now take 190 instructions including one compare and branch, saving 192 loop instructions over 2,048 pixels. The amount of vector arithmetic stays the same.

The 16-pixel loop still handles short spans and remainders. A four-pixel loop and the scalar tail complete the output. The original alias guard permits disjoint output, a destination at or before the foreground, and the exact background address. Scalar execution preserves dependencies on all other overlaps.

The [in-place check](results.md#foreground-as-output) took 0.5689 µs per call compared with 0.5699 µs on PR #24. It saved 192 instructions with essentially unchanged time and cycles. Each batch restores the input once. After the first call all pixels are opaque, so the remaining calls reuse those values. Only the two FTFTLC builds ran together for this check.

## Key-value lookup

The [record pass](../../src/arch/a64/record.h) doubles the macOS group from 32 to 64 queries, giving the predictor separate branch sites for more positions. The [register allocator hint](../../src/arch/a64/codegen.cpp) asks a shared address on a cold path to avoid the hot load’s register when several loads feed a common result. Here the first probe and retries all use `x6`, while the retry address uses `x5`. This removes the old `mov x5, x6` on first-probe hits and empty slots.

```asm
ldr  w8, [x13], #4
mul  w7, w8, w14
lsr  w7, w7, #22
ldr  x6, [x0, w7, uxtw #3]
cmp  w6, #0
ccmp w6, w8, #4, ne
b.ne retry
lsr  x8, x6, #32
str  w8, [x10], #4
```

The Windows version checks room for ten retries. Short M4 Max trials compared group sizes of 32 and 64 with several retry lengths. Eleven gave a useful balance of cycles and code size. The Apple guard now checks for 11 slots, up from six. On this 1,024-slot table, slot 1,012 is the last safe start. A collision there allows offsets 8 through 88 from one address. Slot 1,013 requires a masked step. Every read still follows the prior key test, and each store still precedes the next query.

```asm
cmp  w7, #0x3f4
b.hi masked_step
add  x5, x0, x7, lsl #3
ldr  x6, [x5, #8]
cmp  w6, #0
ccmp w6, w8, #4, ne
b.eq use_payload
ldr  x6, [x5, #16]
```

The widened load requires an aligned table followed by queries in the same word array and a non-wrapping query index. Other layouts, short batches and remainders retain the compact word-load path. In particular, batches of 32–63 queries now use that path throughout. Timings for 2,048 queries do not predict short-batch performance.

## Code size

| ARM64 region | PR #24 instructions | New instructions | Extra bytes |
|---|---:|---:|---:|
| Compositing | 139 | 338 | 796 |
| Lookup | 1,556 | 4,212 | 10,624 |

These are static counts including guards, retries and cleanup. The native Mach-O worker grew from 83,952 to 100,464 bytes including padding and signing overhead. The extra code can cost instruction-cache space in a larger program.

## Measurement and validation

Five single-threaded workers ran concurrently on the M4 Max. The [controller](../../benchmarks/apple/batches.py) rotated launch order and checked outputs before and after timing. Each worker warmed up for three CPU seconds, then collected ten synchronized samples of at least two CPU seconds each. Each sample sums batches with at least 99% of instructions retired on performance cores. The median of the ten per-call rates is reported. CPU time comes from user and system time, with hardware cycles and retired instructions from [macOS process counters](../../benchmarks/suite/counters.c).

The machine was busy. CPU time excludes time waiting to run, but clock speed, shared resources and core placement can still affect it. See [all batches including migrations](results.md#cpu-time-including-all-batches-in-µs), per-worker scheduling shares in the [CSV](../windows/results/native.csv) and [separate repeats](results.md#separate-repeat-and-table-occupancy). The additional density tests change the hit rate too. Compare compilers within a row.

An [independent rebuild](rebuild.json) reproduced the driver and all three FTFTLC workers byte for byte. The [RGBA checks](../apple_extended/check.sh) cover all 16,777,216 channel triples against GCC and 7,224 buffer cases per level. [Lookup checks](../apple_groups/check.c) exercise 42,120 cases per level including wrapped chains, both alignments, tails and aliases at `-O2`, `-O3` and `-Os`. A further [256 cases](check.py) check the same native worker at the guard boundary, with up to 1,023 retries and nonzero payloads in empty records.

The [Pi 5 update](https://github.com/mitgor/ftftlc/commit/c484305) landed during measurement. After [integrating that code](https://github.com/mitgor/ftftlc/commit/9a7d7eec3dd64e88a4658190fdaa96687bc1c461), the [new compiler build](integrated.json) produced byte-identical copies of the three timed Apple workers. The in-place executable also matched. The driver itself changed.

## Reproduce

From this checkout on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, build both measured revisions.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before a61ad4c4474be8e82ca6db594ab43553fefbc61e
git worktree add --detach build/after fe8397cadc0d872edcc587b5c6f2ccdb84e87d04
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
python3 study/apple_runs/check.py
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
python3 study/apple_cursor/inplace.py
```

Fresh measurements go to `build/standard/{batches,repeat,alias}`. To verify the archived measurements, tables and charts on any host, run the following.

```sh
python3 study/apple_extended/verify.py --runs
python3 study/apple_extended/chart.py --runs
python3 study/windows/publish.py
```
