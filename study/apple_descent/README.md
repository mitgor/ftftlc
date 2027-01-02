# Apple Silicon heapsort and block SAD

[All 15 results](results.md) · [CPU and instruction chart](comparison.svg) · [CSV](apple.csv) · [Assembly](loops.asm) · [Compiler commit](https://github.com/mitgor/ftftlc/commit/f2737be5bf6f397e178d64c16bb31971349032fe)

The [Windows x64 study](../windows/descent/README.md) found that checking two children together helped heap traversal and that wider loads reduced the cost of summing byte differences. We tested both ideas on the M4 Max. ARM64 has conditional selection and 128-bit NEON vectors, so the preferred instruction sequences differ.

FTFTLC led all 15 tasks on median CPU time, cycles and retired instructions in the [four-compiler run](results.md). Its geometric mean speedup over the fastest rival per task was **1.87×**. Retention ranged from 53.26% to 99.85% across the 60 measurements. Recomputing CPU time with all batches included kept the same 15 winners and the same 1.87× geometric mean to two decimal places. Q8 had the smallest CPU-time lead, 4.31% over GCC.

### What changed from 0.5.0

In the [two-worker comparison](results.md#changes-from-050), **heapsort used 1.73% less process CPU time, 1.85% fewer cycles and 10.77% fewer instructions**. It took less CPU time in all ten paired intervals. The two-worker run took place under heavier load than the four-compiler heapsort run. Comparing the medians across the two runs would conflate the code change with the clock and scheduling differences.

**Block SAD retired 7.91% fewer instructions**. Cycles fell 0.17% and favored the new code in all ten pairs. CPU time fell just 0.05% and favored it in six pairs. The median absolute deviations were 0.60% for the release and 0.63% for the new build. Treat that CPU result as a tie.

On a separate 4,096-key heap, the new compiler used 2.87% less CPU time and 11.95% fewer instructions. The shorter SAD inputs show how easily a small difference can change sign. With 31 blocks, CPU time fell 0.12% on performance cores but rose 0.36% when including all batches. That input runs seven full groups followed by three cleanup blocks.

## Heap descent

The [tree matcher](../../src/arch/selected_load.h) recognizes a shrinking unsigned bound, adjacent 32-bit children, their comparison and the selected index. The Mac now uses the [paired descent developed for the Cortex-A76](../rpi5/README.md). Entry proves `left < bound`, so subtracting one from the bound is safe. If `left < bound - 1`, both children exist. Equality takes the guarded single-child path. A larger next index ends the descent without reading a child.

The [0.5.0 loop](loops.asm#L1-L29) checked for a right child between two loads on every level. The [new loop](loops.asm#L31-L83) issues both loads together. Register `x14` points four bytes past `x2`, so both loads use the same scaled index. While the loads are in flight, the loop begins forming the next index.

```asm
ldr    w7, [x2,  w13, uxtw #2]
ldr    w6, [x14, w13, uxtw #2]
lsl    w5, w13, #1
add    w4, w5, #3
cmp    w7, w6
cinc   w3, w13, lo
csinc  w13, w4, w5, lo
csel   w7, w6, w7, lo
```

The same comparison selects the child index, its next left index and the key. If the right child wins, the next left index is `2 * left + 3`. Otherwise it is `2 * left + 1`. Both calculations use the original 32-bit arithmetic. Ties keep the left child. The parent comparison and store retain their original order.

In short trials, branching on the larger key as on Windows cost more cycles on this machine. Computing the next index only after choosing the child retired fewer instructions but lengthened the dependency chain. The selected loop keeps all three conditional operations. The check at the bottom of the loop covers the next pair of loads.

[FTLC 0.6.2](loops.asm#L85-L112) and [Apple Clang](loops.asm#L114-L139) select the index and load the chosen key again. [GCC](loops.asm#L141-L172) branches on which child wins. The FTFTLC change trades extra code for a shorter common path, retaining a separate loop for the single-child case.

## Block sums of absolute differences

A standard call reads two 8 KiB planes and writes 32 results. Each result sums 256 unsigned byte differences. The [NEON pass](../../src/arch/a64/byte_windows.h) checks consecutive loads, a constant displacement between the planes, a zero starting sum and a 32-bit output. The new schedule applies when the inputs and output use distinct static storage with room for at least four results. Existing range guards and cleanup handle incomplete groups. Dynamic pointers keep the previous overlap checks and paired load schedule.

For each 64 bytes, the [old loop](loops.asm#L174-L387) used four `LDP` instructions. The [new loop](loops.asm#L389-L585) reads the first input into four consecutive registers and advances its cursor with one `LD1`. The two independent loads for the other input still read the farther pair first. The first difference uses matching bytes in registers `v19` and `v25`.

```asm
ld1.16b  { v19, v20, v21, v22 }, [x10], #64
ldp      q23, q24, [x12, #0x20]
ldp      q25, q26, [x12]
uabd.16b v19, v19, v25
udot.4s  v17, v19, v16
uabd.16b v19, v20, v26
udot.4s  v18, v19, v16
```

`v16` contains ones. Two independent dot products accumulate the differences into 32-bit lanes. Delaying each accumulator's initialization until its block starts and reducing the first pair early frees consecutive registers for `LD1`. The full four-block loop falls from **212 to 195 instructions**. Sixteen loads and one explicit pointer increment disappear per trip. Eight trips save 136 instructions per standard call. Both loops transfer the same number of input bytes and execute 512 `UABD` and 512 `UDOT` instructions. A multi-register load still has to deliver all four vectors, so instruction savings need not translate proportionally into time savings.

[FTLC](loops.asm#L587-L694) widens each difference with pairwise additions. [Apple Clang](loops.asm#L696-L825) widens the partial sums before horizontal reduction. [GCC](loops.asm#L827) uses one dependent chain of 16 dot products per block. In preliminary trials, post-incrementing both input streams cut instructions further but cost more cycles. Widening absolute differences with `UABDL` and `UABAL` was also slower. Only the selected schedule appears in the measured comparison.

## Measurements

The [run manifest](raw/run.json) records the macOS version, tools, inputs and executable hashes. All compilers used plain `-O3` on an Apple M4 Max. The entire `benchmarks/` directory has the same Git tree ID as 0.5.0, `26985dff10e831e7be479c8afe9be6542c40f0ae`. The upstream FTLC 0.6.2, Apple Clang 21 and GCC 16.2 workers reproduced their release-study hashes. The FTFTLC C++ worker was also identical. The FTFTLC native and C workers remained 166,512 and 83,952 bytes respectively. Their disassembly changed even though their file sizes stayed the same.

The [standard Apple runner](../../benchmarks/apple/batches.py) launches four single-threaded workers per task, rotates launch order and synchronizes sample starts. Workers verify output before and after timing and check each batch checksum. The [macOS counters](../../benchmarks/suite/counters.c) use `proc_pid_rusage` for user plus system CPU time, cycles, retired instructions and performance-core instructions. Each worker warms up for three CPU seconds, then collects ten samples with at least two CPU seconds each. A call processes one complete fixture. Fixture generation, compilation and process startup are outside the timed interval.

The runner retains batches where at least 99% of instructions ran on performance cores. This rule uses placement alone. Other processes were active on this Mac. CPU time excludes time waiting for a core, while frequency, cache contention and memory traffic can still affect it. The [CSV](apple.csv) includes the median of the ten sample times recomputed with all batches (`all_cpu_us`), the percentage of retained batches, dispersion and wall time. The [raw batch files](raw/) preserve both accepted and excluded measurements.

The [control runner](control.py) runs two workers together under the same protocol and checks the executable hashes of both builds. Compare the [control timings](control.csv) within that run. It includes a [4,096-key input](../cycles/sensitivity.py) and two shorter prefixes of the SAD fixture. They stay outside the standard suite. The measurements describe repeated kernel calls with resident buffers. Application performance depends on the surrounding work.

## Reproduce

From the repository root on Apple Silicon, use Python 3.10 or later with assertions enabled and the [macOS build tools](../../docs/ftftlc.md). For the control, build tag `v0.5.0` separately with the pinned FTLC 0.6.2 bootstrap and copy its driver to `build/release` here. Both drivers print the same version string. The executable hashes distinguish the builds.

```sh
sh build-macos.sh
python3 study/prepare.py
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
python3 benchmarks/standard.py --smoke
sh benchmarks/compute/check-macos.sh
sh study/apple_descent/check.sh
python3 benchmarks/apple/batches.py
python3 study/apple_descent/control.py
```

The [regression checks](check.sh) exercise 1,025 heap lengths with the final word next to a protected page, compare every SAD length from zero to 32 against Clang, and inspect both optimized loops. The existing macOS checks cover overlap, unaligned buffers, guard pages and the fallback with dot products disabled.

New runs go to `build/standard/batches` and `build/standard/control`. The checked-in copies are in `raw/` and `control/`. Run `python3 study/apple_descent/publish.py` on any host to verify the compressed batches, recompute the sample totals and check the published files. Add `--write` to regenerate the tables, CSVs and chart. The assembly excerpts use `llvm-objdump -d --no-show-raw-insn` on the measured binaries.
