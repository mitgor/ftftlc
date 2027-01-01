# Byte expansion and short dot products on Apple M4 Max

[All 15 results](results.md) · [Disassembly](loops.asm) · [Q8 by length](results.md#q8-by-block-count) · [Windows comparison](../windows/results/summary.md)

The [compiler changes](https://github.com/mitgor/ftftlc/commit/b9e6228) build on the [PR #14 merge](https://github.com/mitgor/ftftlc/commit/9d5240b000f25fa56f429a6f2f67fd72b4cab8e6). The benchmark sources, generated inputs and controllers were unchanged. We built all workers at plain `-O3` and ran both revisions alongside FTLC 0.5.9, Apple Clang 21 and GCC 16.2.

## Results against PR #14

| Workload | PR #14 CPU ns | New CPU ns | CPU change | Cycle change | Instruction change |
|---|---:|---:|---:|---:|---:|
| NGINX escaping, 8 KiB | 1,661.91 | 1,037.43 | −37.58% | −37.59% | −55.91% |
| Q8, 256 blocks | 103.50 | 103.67 | +0.17% | −0.04% | +0.16% |
| Sobel, 64 × 64 | 562.82 | 564.29 | +0.26% | +0.22% | −0.55% |

The escape loop used less CPU time in all ten paired samples. Including all batches, the time reduction was 38.13%. FTFTLC also recorded the lowest medians for CPU time, cycles and retired instructions across all 15 tasks compared with upstream FTLC, Clang and GCC.

Full-size Q8 and Sobel show no clear time improvement over PR #14. Their median absolute deviations in CPU time were 3.62% and 2.98%. Counting all batches reversed the small Q8 difference. A separate continuous run measured 131.22 ns for Q8 against 129.98 ns for PR #14.

The original ten workloads share a worker whose machine code was identical across the two builds. Even there, median CPU time varied by up to 0.88% between builds. To check the code sections, run `otool -s __TEXT __text build/standard/native/ftftlc | tail -n +2 | shasum -a 256` and repeat for `previous`. Both dumps gave `b04d902f6ff00a42acbb8b2ca7b8f0c819c3129be776a5d12e45ef36ba6b01ef` on this machine.

## NGINX escaping

The [Windows path](../windows/packed.md) prepares candidate bytes and compresses the selected ones with AVX-512. NEON can implement the same selection by arranging the output indices in advance. The [Apple loop](loops.asm#L1399) uses 34 instructions per 16 input bytes. The old loop took 39 instructions per eight.

1. The [compiler](../../src/arch/byte_tables.h) views a constant 256-bit membership set as 16 rows indexed by the high nibble. It assigns one bit per distinct nonempty row. A second table lists which rows include each low nibble. The two `TBL` results intersect in `CMTST`, giving an all-ones byte for each expansion. More than eight distinct nonempty rows retain the existing packed scalar table.
2. AND with the repeated weights 1 through 128 and three pairwise adds form two independent eight-bit masks. Each selects one 32-byte control record. Two digit lookups and `ZIP1` or `ZIP2` prepare digit pairs. `BSL` selects a literal or prefix for each input.
3. Two-register `TBL` reads from digit pairs followed by literals or prefixes. Each control record specifies the output order for eight inputs and carries the length in its unused last lane. In the [measured worker](loops.asm#L1419), both register pairs are consecutive. The [emitter](../../src/arch/a64/codegen.cpp) can copy them to reserved registers if allocation separates them.

The vector loop requires disjoint buffers, a representable worst-case output length and at least 40 input bytes. Each eight-input group produces 8 to 24 bytes but the store writes 32. Leaving at least 24 inputs ensures that subsequent output replaces all temporary bytes within the final output extent. On 8 KiB this gives 510 vector trips, three packed scalar trips and eight individual bytes. Overlap retains the original byte order.

There is a space cost. The control table takes 8 KiB. Including Mach-O layout and signing, the C worker grew from 67,440 to 83,952 bytes. The C++ worker stayed at 67,440 bytes. The resident-input run does not measure cold table misses.

## Q8

The [Windows implementation](../windows/packed.md) groups independent results. On Apple, the [two 16-result groups](loops.asm#L10) already use post-indexed four-register transfers and signed byte dots. Experiments with alternating input planes and earlier loads did not give a repeatable advantage. The change here is to reuse the second group for shorter runs.

For bounded, disjoint planes the [lowering](../../src/arch/a64/byte_windows.h) rounds the length down to a multiple of 16. Bit 4 selects the entry point. For example, 255 blocks start with 16, run seven full 32-block iterations and leave 15 blocks. The old path left 31. This avoids four trips through the quartet loop without duplicating any dot instructions. At 256 blocks no cleanup is needed in either version. Dispatch costs two extra instructions in that case.

In the [six-length sweep](results.md#q8-by-block-count), 31 blocks took 15.06 ns against 15.75 ns for PR #14, a 4.39% CPU time saving and 4.11% fewer cycles. Clang and GCC were still slightly faster there at 14.85 and 15.00 ns. At 255 blocks, the new code retired seven fewer instructions with essentially the same cycles and 0.24% more CPU time. The 256-block repeat measured 121.05 ns against 121.20 ns. Small timing changes reversed across runs.

## Sobel

The [previous row check](loops.asm#L786) computed the next output index and repeated the addition to test unsigned overflow. The [new check](loops.asm#L580) uses `ADDS` for both. When the carry is clear, `CCMP` checks separation of the tagged input and output ranges. A carry forces scalar execution. The [difference pass](../../src/arch/differences.h) preserves the paired loads, widening differences, halfword multiply-adds and final interleaves. This removes one instruction for each of the 62 interior rows. Preloading all source vectors in a separate pass did not improve the schedule in short trials.

## Measurement and reproduction

Other processes were running, with particularly high load in the middle of the suite. CPU time excludes time waiting to run, but clock speed, cache contention and core placement affect the results. Compare workers in the same run. Each warms up for three CPU seconds, then starts ten samples in sync with its peers. Each sample accumulates at least two CPU seconds from short batches where performance cores retired at least 99% of instructions. The [report](results.md) also includes all batches, the acceptance rate, a separate continuous control and a four-worker Q8 length sweep. The counters cover repeated calls on resident data. They exclude compilation and process startup.

Follow the [toolchain and fixture setup](../../benchmarks/native10/reproduce.md) on Apple Silicon. In a scratch checkout with both revisions available, run from the root.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before-compress 9d5240b
sh build/before-compress/build-macos.sh
sh build-macos.sh
python3 benchmarks/standard.py --smoke --previous build/before-compress/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
sh study/apple_packed/check.sh
sh study/apple_pair/check.sh
sh study/apple_compress/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
```

The [differential checks](check.sh) compare the complete output buffers against Clang at `-O0` for all 256 packing masks, lengths around both cutoffs, non-ASCII digits, overlapping buffers and a nine-row fallback. They also run all 256 Q8 prefixes and 13 guarded row widths. The assembly excerpts include worker hashes and line numbers from `otool -tvV`.

New logs go to `build/standard/batches`. A separate clean checkout built with `sh build-macos.sh` and `python3 benchmarks/standard.py --smoke --labels ftftlc` reproduced the [compiler and worker hashes](rebuild.json). Run `python3 study/apple_compress/verify.py` and `python3 study/windows/publish.py` to validate the published data offline.
