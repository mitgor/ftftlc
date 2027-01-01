# Apple M4 Max compositing and lookup

[All 15 results](results.md) · [Measured assembly](loops.asm) · [Windows and Apple charts](../windows/results/summary.md) · [Raw samples](run.json) · [Independent rebuild](rebuild.json)

The [Apple ARM64 changes](https://github.com/mitgor/ftftlc/commit/d066dd83dac00570a2d3d95bdb5a61ff8390c55b) build on the [merge of PR #18](https://github.com/mitgor/ftftlc/commit/18e9b4e242fde7849d659055049b201bd1fabe0c). The previous Windows work showed that processing more pixels per loop and making collision offsets independent can reduce CPU time. On Apple Silicon the [previous NEON and lookup paths](../apple_extended/README.md) already used widening multiply-adds and independent offsets. The new schedules reduce address calculations and loop branches.

## Results against PR #18

Each call processes 2,048 pixels or 2,048 queries. The table shows medians per complete call. Changes use the unrounded medians from the two FTFTLC builds in this run. Negative percentages indicate a reduction.

| Workload and metric | FTFTLC | PR #18 | FTLC | Clang | GCC | Change from PR #18 |
|---|---:|---:|---:|---:|---:|---:|
| Compositing, CPU µs | 0.4482 | 0.4480 | 3.5283 | 1.1775 | 3.4592 | +0.04% |
| Compositing, cycles | 1,421 | 1,421 | 11,196 | 3,733 | 10,950 | 0.00% |
| Compositing, instructions | 7,232 | 9,276 | 67,635 | 18,991 | 67,628 | -22.04% |
| Lookup, CPU µs | 2.5415 | 2.9323 | 3.5017 | 3.3040 | 4.0563 | -13.33% |
| Lookup, cycles | 9,906 | 11,451 | 13,658 | 12,921 | 15,813 | -13.49% |
| Lookup, instructions | 51,351 | 54,842 | 66,992 | 64,776 | 73,676 | -6.37% |

FTFTLC led FTLC 0.5.9, Apple Clang 21 and GCC 16.2 on **15 of 15** inputs for process CPU time, **15 of 15** for cycles and **15 of 15** for retired instructions. Including every recorded batch, FTFTLC had the lowest median CPU time on 15 inputs. All compilers used plain `-O3`.

**Compositing retired 22.04% fewer instructions with essentially unchanged time.** The median cycles per call were 1,420.5 for both builds. Median instructions per cycle fell from 6.53 to 5.09. Pairing memory operations and removing loop overhead reduced the work the CPU could already overlap. The measurements do not identify a specific execution port as the limit.

**Lookup used 13.33% less CPU time and 13.49% fewer cycles.** It beat PR #18 in all ten paired samples. Fewer dynamic branches and separate branch sites for successive queries could explain why the cycle gain exceeded the 6.37% instruction reduction. Branch misses were not measured.

The Mac temporarily scheduled the five lookup workers mostly on efficiency cores. Only about 9% of recorded batches met the threshold. Including all batches gave medians of 2.5444 µs for FTFTLC and 2.9471 µs for PR #18. A [separate repeat](results.md#separate-repeat-and-table-occupancy) retained 99.7% of FTFTLC lookup batches and measured a 13.05% reduction in CPU time. In the same repeat compositing took 0.46% longer than PR #18. The primary tables retain the original run.

![Four consumer and server tasks from the same five-way run](cpu.svg)

## Alpha compositing

The [new main loop](loops.asm#L41) reads 16 consecutive pixels from each plane. Four NEON register pairs load 128 bytes in total. Each `TBL` replicates the foreground alpha, and XOR with an all-ones vector gives the complementary weight. `UMULL` and `UMLAL` compute the two products per channel in 16 bits. The largest possible sum is 65,025. For weighted sum `s`, `URSHR` computes `(s+128)>>8`. The two rounded narrowing adds combine this correction with `s`, matching the original integer rounding. Two paired stores write 64 bytes with opaque alpha.

| Hot loop | Pixels per trip | Instructions per trip | Instructions per 16 pixels |
|---|---:|---:|---:|
| [FTFTLC](loops.asm#L41) | 16 | 56 | 56 |
| [PR #18](loops.asm#L516) | 4 | 18 | 72 |
| [Apple Clang](loops.asm#L776) | 4 | 37 | 148 |

These static counts cover the loop through its back edge. The [measured counts](results.md#median-retired-instructions-per-call) include setup, return and worker overhead. The new loop saves 16 instructions per 16 pixels, or 2,048 instructions on the 2,048-pixel fixture before setup. It still performs the same number of vector multiplies, rounding operations and byte shuffles. Those operations can limit throughput even when the CPU issues fewer branches.

The [compiler](../../src/arch/rgba.h) checks index bounds and verifies that the output is disjoint from both input planes. The [four-pixel loop](loops.asm#L99) handles the remaining complete vectors. At most three pixels need scalar cleanup. Overlap retains the original scalar order. [FTLC](loops.asm#L675) and [GCC](loops.asm#L885) use scalar channel arithmetic on this input. Clang operates on four 32-bit lanes per channel.

## Key-value lookup

The [previous loop](loops.asm#L571) checked the output cursor after every query. The [new loop](loops.asm#L171) shares that comparison and back edge across eight queries. A first-slot hit takes ten instructions before the shared test. Eight first-slot hits take 82 instructions instead of 96. Each result store precedes the next query load, including when a store changes a later query.

On a collision, the [retry code](loops.asm#L257) adds 8, 16, 24 and 32 bytes to a common origin and masks each candidate with `0x1ff8` for the 1,024-slot input. The mask selects the slot and drops the three alignment bits. Each load follows the prior nonzero and mismatch checks. A fourth miss advances the origin by 32 bytes. Longer chains continue until an empty slot or a matching key. [Clang](loops.asm#L850) and [GCC](loops.asm#L926) advance one slot per retry.

The [optimizer](../../src/arch/a64/record.h) limits grouping to the guarded streaming path with a matching low-bit mask, a single original loop-carried index and no merged exit value. It reuses the [compact indexed loop](loops.asm#L457) for fewer than eight queries, any remaining queries and counts where the biased subscript may wrap. The changes preserve the Cortex-A76 retry schedule and the Windows lowering.

### Code size

The measured lookup body grew from 404 to 1,296 bytes. The blend body grew from 356 to 596 bytes. The complete native worker remained 83,952 bytes on disk due to layout padding. The separate C and C++ workers have identical disassembly across the two FTFTLC builds. Their timings show run-to-run variation. The executable hashes differ because macOS signs each file with its own identifier.

## Measurement and reproduction

The five workers used the same unchanged input files and plain `-O3`. The controller rotated launch order and synchronized each sample start. After three CPU seconds of warm-up, each process collected ten samples of at least two CPU seconds each. It counted batches with at least 99% of instructions retired on performance cores. [All-batch medians](results.md#cpu-time-including-all-batches-in-µs) include batches with migrations. The [raw logs](results.md#batches-retained-) preserve every batch. Process CPU time excludes time waiting to run. Frequency, shared caches and other CPU load still affect it.

Other CPU-intensive processes ran during this measurement. Across the 75 worker and workload combinations, 9.0% to 100.0% of recorded batches met the threshold. Compare builds within this run. The [PR #17 study](../apple_extended/README.md) measured earlier code under different load.

From a clean checkout of this branch on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, run the following from the repository root.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
# Use the measured compiler revision even if the current branch has moved.
mkdir -p build
git worktree add --detach build/measured-groups d066dd83dac00570a2d3d95bdb5a61ff8390c55b
git worktree add --detach build/before-groups 18e9b4e242fde7849d659055049b201bd1fabe0c
sh build/before-groups/build-macos.sh
sh build/measured-groups/build-macos.sh
cp build/measured-groups/build/ftftlc build/ftftlc
cp build/measured-groups/build/ftlc-a64-macos build/ftlc-a64-macos
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/before-groups/build/ftftlc
sh study/apple_extended/check.sh
sh study/apple_groups/check.sh
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
```

[Alpha tests](../apple_extended/check.sh) cover all 16,777,216 combinations of alpha and two channel values and 7,224 buffer cases per optimization level. The [new query checks](check.c) cover 21,060 combinations at each of `-O2`, `-O3` and `-Os`, including wraparound, partially filled groups, overlapping records and results that overwrite future queries. The [IR checks](check.sh) verify that the optimized paths are present.

The controller saves new samples in `build/standard/batches` and the separate repeat in `build/standard/repeat`. The [rebuild manifest](rebuild.json) comes from an independent clean build of `d066dd8` with `python3 benchmarks/standard.py --smoke --labels ftftlc`. Its compiler and all three FTFTLC workers matched the measured binaries byte for byte. Run `python3 study/apple_extended/verify.py --groups` and `python3 study/apple_extended/chart.py --groups` to verify these committed results. The combined publisher `python3 study/windows/publish.py` also verifies the Windows comparison, charts, CSV and root tables.
