# Apple M4 Max lookup and alpha compositing

[All 15 results](results.md) · [CPU times](../windows/results/cpu_us.svg) · [Retired instructions](../windows/results/instructions.svg) · [Raw samples](run.json) · [Assembly](loops.asm)

The [measured compiler](https://github.com/mitgor/ftftlc/commit/7c8d1788d37cc57a8aafce2132cd95cf3cd786bc) builds on the [PR #28 merge](https://github.com/mitgor/ftftlc/commit/b3c11e35d116094cb406bf58a309e70c641a3c16). All five workers used the unchanged benchmark sources at plain `-O3` on the same Mac. The two FTFTLC builds ran together with FTLC, Apple Clang and GNU GCC. Compare medians within a run because background activity and core placement can change between runs.

FTFTLC had the lowest median process CPU time on **15 of 15 workloads**, the fewest cycles on 15 and the fewest retired instructions on 15 against the three comparison compilers. Geometric mean CPU speedups were **2.04× over Clang**, **2.42× over GCC** and **2.75× over FTLC**. Against PR #28 the geometric mean speedup was 1.011×.

| Task, µs per call | FTFTLC | PR #28 | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Lookup | 1.5879 | 1.9025 | 3.4537 | 3.2820 | 4.0260 |
| Alpha compositing | 0.3750 | 0.3738 | 3.0156 | 0.9808 | 2.9574 |

| Change from PR #28 | CPU time | Cycles | Retired instructions |
|---|---:|---:|---:|
| Lookup, 2,048 queries | -16.54% | -16.26% | -0.61% |
| Alpha compositing, 2,048 pixels | +0.32% | -0.10% | -0.07% |
| Foreground as output | -0.10% | -0.01% | -0.07% |
| Output 8 pixels into background | -17.12% | -16.85% | -86.28% |

Negative percentages mean lower cost. The two overlap tests use separate two-worker runs and are excluded from the geometric means. In the [separate five-worker repeat](results.md#separate-repeat-and-table-occupancy), lookup changed by -15.21% and compositing by +0.17% in CPU time. The 25% and 87.5% full tables changed by -26.11% and -1.79%, respectively. The main run retained 92.3% of the batches under the performance-core rule.

Standard lookup beat the control in all ten intervals. Standard compositing was faster in five. The improvement for overlapping buffers comes from using four-pixel NEON groups on inputs that previously ran in scalar order. The remaining dependence between groups limits the benefit of retiring fewer instructions.

Varint decoding took 3.92% more CPU time than PR #28 in the main run and 1.60% more in a [separate repeat](results.md#varint-timing-repeat). The [decoder](varints.asm) moved from address `0x1000063e0` to `0x1000063d0`. All 316 code bytes matched. An alignment effect is possible, but the experiment does not isolate it. The FTFTLC worker retained 99.2% of its batches in the main run and 53.4% in the repeat. Its relative median absolute deviations were 1.43% and 1.18%, respectively. The charts use the main run.

## Key-value lookup

The [Windows loop](../windows/blend.md#key-value-lookup) brings four independent query keys into registers at a time. On this M4 Max, short trials across three table occupancies favored eight. The [Apple lowering](../../src/arch/a64/record.h) now groups 256 queries for packed tables of at least 256 slots. Within a group it reads eight keys, probes and writes those eight results in order, then reads the next eight keys. There is one outer loop test per 256 results and one collision check per probe.

The [first batch](loops.asm#L566) uses four paired 32-bit loads. The multiply, shift and first record load can start after the first pair.

```asm
ldp  w14, w7, [x13]
mul  w6, w14, w8
lsr  w6, w6, #22
ldr  x5, [x0, w6, uxtw #3]
ldp  w4, w3, [x13, #0x8]
ldp  w19, w20, [x13, #0x10]
ldp  w21, w22, [x13, #0x18]
cmp  w5, #0
ccmp w5, w14, #0x4, ne
```

The first 64 keys fit the paired-load displacement range. Later batches use individual fixed-offset loads. A hit or an empty slot selects the high word of the same record. On collision the existing guard allows 16 fixed-offset retries when they fit and a masked step near the wrap boundary.

Only the query words can move ahead of earlier result stores. If output leads the query stream by 1–31 bytes, a store might change a later key in this batch, so the compiler uses the original loop. A lead of 32 bytes can modify the following batch, whose loads still follow all eight stores. Exact in-place and backward writes cannot affect the next key. The same guard handles top-byte tags by clearing them only for the comparison. Table accesses stay in order because output may also overwrite records. Short streams, tails, misaligned tables and possible index wrap use the compact loop.

## Alpha compositing

PR #28 showed that the safe vector width depends on the distance to the next overwritten input. The [NEON dispatch](../../src/arch/rgba.h) computes unsigned `output - input - 1` for each input plane, ignoring address tags for the comparison. The [smaller distance](loops.asm#L15) limits the group size. Subtracting one puts zero and backward gaps at the high end of the unsigned range.

| Nearest positive gap | Code selected for spans with enough pixels |
|---|---|
| 1–15 bytes | Scalar order |
| 16–63 bytes | Four-pixel NEON groups |
| 64 bytes or more, or no positive gap | 128-pixel main loop, then 16 and four pixels |

A conditional select sets the bound of both wide loops to zero if the gap is too small. The four-pixel loop keeps the original bound rounded down to four. Each group loads both inputs, computes the exact integer blend, and stores the result before the next group reads. The final zero to three pixels run in scalar order.

The [forward test](../windows/forward.c) uses the same eight-pixel gap as the Windows experiment. Each result becomes a background input eight iterations later. The [driver](forward.py) computes the reference in scalar order and checks the output. The [in-place test](../apple_cursor/inplace.c) overwrites the foreground. Both include one input restoration per batch and use two workers. Neither contributes to the 15-workload aggregates.

## Code size

| ARM64 region | PR #28 static instructions | Current | Byte change |
|---|---:|---:|---:|
| Compositing | 532 | 528 | −16 |
| Lookup | 10,932 | 21,792 | +43,440 |

The signed native worker grew from 133,488 to 166,512 bytes including alignment and signing overhead. The [disassembly](loops.asm) includes the cold retries and scalar tails. Replicating the retry blocks gives the branch predictor more distinct sites but increases instruction-cache pressure. Streams below 256 queries now stay in the compact loop. The 2,048-query timings do not establish a speedup for shorter streams.

## Measurement and correctness

Each single-threaded worker warmed up for three CPU seconds, then collected ten synchronized intervals of at least two CPU seconds each. Five workers ran concurrently with rotating launch order. A batch qualifies if at least 99% of its instructions retired on performance cores. [The report](results.md) includes unfiltered times, retention rates, CPU cycles and instructions. The separate repeat uses the same binaries. Compiler defaults for target features differ.

* [Channel and buffer checks](../apple_extended/check.sh) cover all 16,777,216 channel triples and 7,224 RGBA cases at each optimization level.
* [Forward overlap checks](../windows/blend_edges.c) cover 31,570 whole-buffer comparisons per level at distances from both input planes.
* [Worker checks](check.py) exercise 768 probe, wrap and boundary cases. [Additional tests](edges.c) cover 6,048 cases per level with live aliases into records, future keys, the next batch and the scalar tail.
* The [independent build](rebuild.json) reproduces the timed driver and all three FTFTLC workers. The [integrated build](integrated.json) at [6ab8111](https://github.com/mitgor/ftftlc/commit/6ab8111423959bf2f598dd668509f19038d1cd47) after the [concurrent Pi 5 update](https://github.com/mitgor/ftftlc/commit/98a1deb) reproduces the same three workers. Both smoke runs are excluded.

## Reproduce

From the repository root on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, build the two revisions. Use a fresh build directory.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before b3c11e35d116094cb406bf58a309e70c641a3c16
git worktree add --detach build/after 7c8d1788d37cc57a8aafce2132cd95cf3cd786bc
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
sh study/apple_adaptive/check.sh
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
python3 study/apple_cursor/inplace.py
python3 study/apple_adaptive/forward.py
python3 study/apple_adaptive/varints.py
```

Fresh measurements stay in `build/standard/{batches,repeat,alias,forward,varints}`. Verify the committed samples and graphics on any host with the following commands.

```sh
python3 study/apple_extended/verify.py --adaptive
python3 study/apple_extended/chart.py --adaptive
python3 study/windows/publish.py
```
