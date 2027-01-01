# Apple M4 Max · RGBA compositing and key-value lookup

[All 15 results](results.md) · [Disassembly](loops.asm) · [CPU and instruction charts](../windows/results/summary.md) · [Measurements](run.json) · [Rebuild check](rebuild.json)

The [ARM64 changes](https://github.com/mitgor/ftftlc/commit/2dedd62f7bc7b2811d4a798c6adfd3908a9eebd6) build on the [merge of PR #16](https://github.com/mitgor/ftftlc/commit/00c2a2307395be53d546f62d13b524c7297ffc10). Both FTFTLC builds, FTLC 0.5.9, Apple Clang 21.0.0 and GNU GCC 16.2.0 compiled the unchanged C and C++ workers with plain `-O3`. All 15 workloads ran on the same M4 Max.

FTFTLC led FTLC, Clang and GCC in median CPU time, cycles and retired instructions on all 15 inputs. It also led on CPU time when every recorded batch was included. Some margins were small. Heapsort retired 168,884 instructions against 169,084 for Clang, a difference of 0.12%.

## Results against PR #16

Median process CPU time per complete task. The last column counts samples with lower CPU time than PR #16.

| Task | PR #16 µs | FTFTLC µs | FTLC µs | Clang µs | GCC µs | Lower CPU time |
|---|---:|---:|---:|---:|---:|---:|
| Alpha compositing | 0.8805 | 0.4418 | 3.5032 | 1.1542 | 3.4518 | 10/10 |
| Key-value lookup | 3.4980 | 3.4978 | 4.1530 | 3.9429 | 4.8147 | 2/10 |
| JSON scan | 3.7237 | 3.7391 | 13.0375 | 12.7437 | 15.2172 | 2/10 |
| Varint decoding | 3.3382 | 3.3806 | 5.6659 | 3.9208 | 4.5074 | 2/10 |

Compositing used 49.83% less CPU time, 49.78% fewer cycles and 37.75% fewer retired instructions than PR #16.

Lookup retired 7.00% fewer instructions. Its CPU time was effectively tied with PR #16 at 3.498 µs, and it used 0.56% more cycles. It won only two of ten paired samples against PR #16, but all ten against Clang. Varint took 1.27% more CPU time than PR #16 with essentially the same instruction count.

![Four consumer and server tasks from the 15-workload run](cpu.svg)

The chart uses the standard suite's native worker. The [original four-workload chart](../../benchmarks/extended/results/cpu.svg) used a different worker and timing order. The PR #16 control in this run gives a direct comparison. The compiler changes target compositing and lookup. The JSON scanner and varint decoder already include earlier optimizations. The two FTFTLC builds produced identical disassembly for the C and C++ application workers. Small timing differences there include scheduling effects.

## Alpha compositing

The [previous loop](loops.asm#L224) split each RGBA pixel across halfword lanes with shifts and masks. The [new loop](loops.asm#L39) broadcasts alpha to all four bytes with `TBL`, then uses `UMULL` and `UMLAL` on both halves of the vector. The weighted sum is at most 65,025. For a sum `t`, `URSHR` gives `(t + 128) >> 8`. Adding that term to `t` with `RADDHN` and `RADDHN2` performs the last rounding step and packs the bytes. The result is opaque.

This takes **18 instructions per four pixels** in the vector loop, down from 29 including loop control. Over 512 iterations that saves 5,632 instructions before setup costs. The [compiler](../../src/arch/rgba.h) reuses the widening arithmetic from Cortex-A76 with a single vector per iteration on Apple Silicon. At most three pixels remain for the scalar tail. An overlap check protects the original load and store order.

## Key-value lookup

The [first probe](loops.asm#L111) now loads a query and advances its cursor in one instruction. The payload store advances a separate destination pointer. The [range guard](loops.asm#L99) keeps the indexed loop for queries whose biased 32-bit subscript could wrap.

The [previous retries](loops.asm#L312) each depended on the preceding masked offset. With a matching power-of-two mask, [eight retry sites](loops.asm#L147) can compute byte offsets from the same origin. Here the origin is `hash >> 19`. At retry `j`, the offset is `(origin + 8*j) & 0x1ff8`. The low three bits disappear under the mask, and the eighth miss advances the origin by 64 bytes. Each load remains conditional on the previous mismatch. A matching key or an empty slot still ends the search. [Cortex-A76](../../src/arch/a64/record.h) uses the updated 46-retry schedule after integration.

## Measurement and reproduction

Five single-threaded workers ran concurrently per workload. The controller rotated launch order and synchronized each sample start. After a three-CPU-second warm-up, each process contributed ten samples of at least two CPU seconds each. A sample accumulates short batches with at least 99% of instructions retired on performance cores. The [report](results.md) includes all-batch medians and retention rates. The compressed logs include rejected batches. Process CPU time excludes time waiting to run. Frequency, core placement and shared caches still affect results. Small differences on these hot inputs need repeat measurements.

Background activity temporarily kept all five gzip workers on efficiency cores. Only 27–28% of their batches met the performance-core threshold. All five still completed ten qualifying samples each. FTFTLC also led on median CPU time with all gzip batches included. This run measures hot, resident data under concurrent load. Use same-run comparisons when interpreting the absolute times.

From a clean checkout of this branch on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, run the following from the repository root.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before-blend 00c2a2307395be53d546f62d13b524c7297ffc10
sh build/before-blend/build-macos.sh
sh build-macos.sh
python3 study/prepare.py
python3 benchmarks/standard.py --smoke --previous build/before-blend/build/ftftlc
sh study/apple_extended/check.sh
python3 benchmarks/apple/batches.py
```

[Checks](check.sh) cover all 16,777,216 alpha and channel combinations, 7,224 length, alignment and alias cases at each of three optimization levels, and lookup collisions, wraparound and overlapping outputs. The standard runner verifies every batch return sum and checks all defined outputs before and after timing.

The new batch logs land in `build/standard/batches`. To verify the archived logs, run `python3 study/apple_extended/verify.py` and `python3 study/apple_extended/chart.py`. The combined publisher `python3 study/windows/publish.py` also checks the Windows results, both charts, the CSV and the README tables. The [rebuild manifest](rebuild.json) comes from an independent clean build with `python3 benchmarks/standard.py --smoke --labels ftftlc`.
