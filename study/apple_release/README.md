# FTFTLC 0.3.0 on Apple M4 Max

[15 workloads and controls](results.md) · [Disassembly](loops.asm) · [Windows comparison](../windows/results/summary.md) · [Release notes](../../docs/releases/0.3.0.md)

Each workload ran together with [PR #12](https://github.com/mitgor/ftftlc/commit/1f3daaa6bd9dcdaeac9f8368c36acce0dcdd1e1f), upstream FTLC 0.5.9, Apple Clang and GNU GCC at plain `-O3`. The inputs, kernels and timing controllers are unchanged from that merge. The [Windows study](../windows/packed.md) suggested grouping independent dot products, keeping neighboring pixels together and shortening address dependencies. The best instructions for doing that differ across the two CPUs.

## Results against PR #12

| Workload | PR #12 CPU time | 0.3.0 CPU time | Cycles | Instructions |
|---|---:|---:|---:|---:|
| Q8, 256 blocks | 128.51 ns | 127.92 ns | +0.02% | −20.54% |
| Sobel, 64 × 64 | 650.00 ns | 649.23 ns | −0.19% | −3.40% |
| URI escaping, 8 KiB | 1,794.99 ns | 1,758.19 ns | −1.87% | −2.49% |

URI escaping used less CPU time in all ten paired samples. The 2.05% median saving remained about 2% when all batches were included. The changes in Q8 and Sobel timing were smaller than normal variation. Counting every batch left Q8 tied to four decimal places in microseconds and reversed the tiny Sobel lead. A [continuous Q8 run](results.md#continuous-q8-control) measured 112.84 ns for 0.3.0 and 112.69 ns for PR #12.

## Q8

On ARM64, `SDOT` accepts both operands as signed bytes. Each 32-byte dot uses two operations followed by pairwise reductions. No sign bias or correction term is needed. The [main loop](loops.asm#L12) works on 32 blocks per iteration. A post-indexed `LD1` fills four consecutive registers and advances the input by 64 bytes. One `ST1` writes 16 results and advances the output by 64 bytes. The [earlier loop](loops.asm#L231) used register pairs and separate pointer updates.

The [four-register study](../../benchmarks/apple/q8-wide/README.md) accounts for the 328 instructions saved on 256 blocks. This input runs exactly eight main iterations and skips cleanup. The same number of bytes and dot products still pass through the CPU. Fewer decoded instructions need not reduce cycles when a single instruction moves four registers.

This release extends the scheme to [remaining quartets](loops.asm#L176). Four post-indexed loads replace eight load pairs and two pointer increments. A register allocation hint allows each input cursor to stay in its register. Including the branch, one trip takes 22 instructions, down from [28](loops.asm#L447). A length of 31 or 255 blocks uses seven such trips, saving 42 instructions there. The final pair and single block retain their bounds checks. The [Pi 5 path](../rpi5/README.md) keeps its separate Cortex-A76 schedule.

## Sobel

The Windows code processes adjacent pixels in a 256-bit vector. On macOS, the [difference pass](../../src/arch/differences.h) groups two 16-pixel windows, saving the second vector for the next calculation. For 62 interior pixels the starts are 0, 16, 30 and 46. Moving the final pair back together repeats two results while keeping both source windows adjacent. The halo stays inside the original footprint and the overlap guard protects repeated writes. A trailing single window still works for odd group counts.

The [first pair](loops.asm#L665) and [second pair](loops.asm#L740) each use three `LDP` instructions instead of six individual vector loads. The same arithmetic produces both interleaved gradients. Across 62 rows the change removes 372 instructions. Only short expressions with at most eight terms qualify, limiting register pressure.

## NGINX escaping

The [x64 loop](../windows/packed.md) uses independent byte loads. The [ARM64 loop](loops.asm#L1406) reads a single 64-bit word and exposes independent table indices by extracting every field from the same register.

```asm
ldr  x5, [x7], #8
// ... lower indices ...
ubfx x21, x5, #32, #8
ldr  w21, [x10, x21, lsl #2]
ubfx x22, x5, #40, #8
ldr  w22, [x10, x22, lsl #2]
```

The [previous sequence](loops.asm#L1535) shifted the high half down first. Using 64-bit indices removes that dependency and reduces the loop from 40 to 39 instructions. There are 1,023 trips on this 8 KiB input. The scalar suffix overwrites the spare bytes of the last wide store. Overlap, capacity and alphabet checks are unchanged.

## Measurement and reproduction

The machine had other CPU work running during this comparison. Process CPU time excludes time waiting to run, but includes the effects of frequency, core placement and contention. Compare the concurrent workers within this run. Absolute times from a quieter run can differ substantially.

Each worker warms up for three CPU seconds. Each of ten synchronized samples accumulates at least two CPU seconds from short batches where performance cores retired at least 99% of the instructions. The [report](results.md) includes the retained fraction, medians with all batches, paired sample counts and a separate continuous control for Q8. A lower median by a fraction of a percent is weak evidence of a speedup.

Follow the [toolchain and fixture setup](../../benchmarks/native10/reproduce.md) on Apple Silicon. In a scratch checkout with both Git revisions available, run the following from the root.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before-release 1f3daaa
sh build/before-release/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/before-release/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
sh study/apple_packed/check.sh
sh study/apple_pair/check.sh
python3 study/apple_release/check.py
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
```

The [additional checks](check.py) compare all 256 nonempty Q8 prefixes with the reference and test [13 guarded row widths](windows.c). The [earlier edge tests](../apple_pair/check.sh) cover signed and unsigned dots, odd spacing, misalignment and tagged pointers. Use `otool -tvV` with the worker paths in [loops.asm](loops.asm) to inspect the timed programs.

The measurement files are in `build/standard/batches`. A separate clean build with `sh build-macos.sh` followed by `python3 benchmarks/standard.py --smoke --labels ftftlc` reproduced the [driver and all three workers](rebuild.json). Run `python3 study/apple_release/verify.py` and `python3 study/windows/publish.py` to validate the published data offline.
