# Apple Silicon · longer lookup groups and overlapping RGBA buffers

[All 15 results](results.md) · [CPU chart](../windows/results/cpu_us.svg) · [Instruction chart](../windows/results/instructions.svg) · [Sample manifest](run.json) · [Disassembly](loops.asm)

The [new ARM64 compiler](https://github.com/mitgor/ftftlc/commit/cc500a74627369d6eeb9b254764e4935256fbb61) builds on the [Windows x64 study](../windows/blend.md). The control is the [merge of PR #26](https://github.com/mitgor/ftftlc/commit/79b7e52b3a5ec0add337f11e778ced9fdaa18ddc). Both ran with upstream FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2 on an M4 Max using plain `-O3` and unchanged workload sources.

FTFTLC led FTLC, Clang and GCC on **all 15 workloads** in median process CPU time, cycles and retired instructions. Geometric mean CPU speedups were **2.02× over Clang**, **2.39× over GCC** and **2.71× over FTLC**. Against PR #26 the geometric mean speedup was 1.006×.

| Task, µs per call | FTFTLC | PR #26 | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Lookup | 2.5655 | 2.7852 | 4.7897 | 4.5264 | 5.5351 |
| Alpha compositing | 0.5971 | 0.6008 | 4.7036 | 1.5665 | 4.6190 |

| Change from PR #26 | CPU time | Cycles | Retired instructions |
|---|---:|---:|---:|
| Lookup, 2,048 queries | -7.89% | -8.02% | -0.92% |
| Alpha compositing, 2,048 pixels | -0.62% | -0.39% | -0.43% |
| Foreground as output | +0.02% | +0.00% | -0.42% |
| Output 16 pixels into background | -71.14% | -71.15% | -90.97% |

Negative percentages mean lower cost. The two overlap tests use separate two-worker runs and are excluded from the geometric means. In the [separate five-worker repeat](results.md#separate-repeat-and-table-occupancy), lookup changed by -9.97% and compositing by +0.15% in CPU time. The 25% and 87.5% full tables changed by +0.23% and -0.76%, respectively. The main run retained 48.4% of the batches under the performance-core rule.

Lookup saved time on the standard input in both runs. The smaller changes at other occupancies show that the result depends on the query stream. For standard compositing the time differences changed sign between runs. The clearest gain came from the separate forward-overlap case, where CPU time fell from 3.3414 to 0.9644 µs because a previously scalar case now runs on NEON.

## Key-value lookup

The [record pass](../../src/arch/a64/record.h) now groups 128 queries when a packed table has at least 256 slots. This gives each position in a longer stream a distinct first-probe branch. Smaller eligible tables keep 64-query groups. For packed tables of at least 64 slots, one range test covers up to 16 retries, as on Windows. The shorter sequence remains available on smaller tables.

The [first probe](loops.asm#L562) loads a 32-bit query, hashes it and fetches one naturally aligned pair. The low word is the key. An empty record and a hit both select the payload in the high word, including a nonzero payload in an empty record.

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

With 1,024 slots the last safe start for a 16-record retry sequence is 1,007. The range test uses `cmp w7, #0x3ef`. Offsets from 8 through 128 bytes share one address calculation. Each load still follows the prior key test, and each store precedes the next query load. Outside the safe range a single masked step handles wraparound. The compact path handles insufficient alignment, possible unsigned index overflow and leftover queries. Batches of 64–127 queries now use that compact loop throughout on the larger layout.

## Alpha compositing

The [NEON loop](../../src/arch/rgba.h) processes eight 16-pixel groups per branch. Each group has two post-indexed four-register loads, 44 arithmetic and shuffle instructions and one post-indexed store. The main loop takes **378 instructions per 128 pixels**, down from two trips of 190. Over 2,048 pixels that saves 32 instructions inside the loop before changes to the entry guard. The 16-pixel and four-pixel cleanup loops remain. The scalar tail handles up to three pixels.

An exploratory split-channel version used `LD4` and `ST4` and formed only the three color channels. It ran slower in a local timing check, so the [emitted loop](loops.asm#L44) retains the packed multiply and rounded division sequence. The short experiment is excluded from all tables.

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

The Windows overlap test transfers to ARM64 because each group reads both planes before writing and completes that store before the next group reads. For **each** plane, only a positive forward gap smaller than the group width can overwrite a later input within the same group. The compiler strips top-byte tags for comparison only and checks the unsigned gap minus one against 63, or against 15 for spans of four to 15 pixels. Zero distance and backward offsets pass. Hazardous overlaps retain scalar order.

The [forward overlap check](forward.c) writes 16 pixels into the background. Every output becomes an input 16 pixels later. The [independent calculation](forward.py) checks this dependency in scalar order. The [foreground-in-place check](../apple_cursor/inplace.c) is different because the first call makes all pixels opaque. Both tests restore input once per batch. These timings are separate from the main comparison.

## Code size

| ARM64 region | PR #26 instructions | New instructions | Additional bytes |
|---|---:|---:|---:|
| Compositing | 338 | 532 | 776 |
| Lookup | 4,212 | 10,932 | 26,880 |

Static counts include guards, retries and cleanup. The signed native worker grew from 100,464 to 133,488 bytes including alignment and signing overhead. The extra code can cost instruction-cache capacity in applications with other hot code. The resident 2,048-query test does not measure that effect or short-batch performance.

## Measurement and correctness

Five concurrent single-threaded workers ran with rotating launch order. After three CPU seconds of warmup, each worker collected ten synchronized intervals of at least two CPU seconds each. The [sampler](../../benchmarks/apple/batches.py) counts batches with at least 99% of instructions retired on performance cores. [Process counters](../../benchmarks/suite/counters.c) capture user plus system CPU time, cycles and retired instructions. CPU time excludes time waiting to run. Frequency, core placement and contention can still affect it. Compare compilers within a row. The [results](results.md) also include all batches, the acceptance rate, a separate repeat and two additional table densities.

* [Per-channel checks](../apple_extended/check.sh) cover all 16,777,216 alpha and channel combinations and 7,224 RGBA cases at each level.
* [Forward aliases](../windows/blend_edges.c) cover 31,570 whole-buffer comparisons per optimization level with both input planes.
* [Lookup checks](../apple_groups/check.c) cover 42,120 inputs per level. [Additional worker checks](check.py) exercise 576 cases spanning the new guard, 127/128/129 queries, 255/256/257 queries and collision chains through 1,023 retries.
* The [independent build](rebuild.json) reproduces the measured driver and all three FTFTLC workers byte for byte. The [integrated build](integrated.json) after the [concurrent Pi 5 changes](https://github.com/mitgor/ftftlc/commit/4f48d06) also produced the same three workers. Smoke timings are excluded.

## Reproduce

From the repository root on Apple Silicon with Apple Clang, GNU GCC 16 and Python 3.10 or later, build the two revisions. Use a fresh build directory.

```sh
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
mkdir -p build
git worktree add --detach build/before 79b7e52b3a5ec0add337f11e778ced9fdaa18ddc
git worktree add --detach build/after cc500a74627369d6eeb9b254764e4935256fbb61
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
python3 study/apple_spans/check.py
for opt in -O2 -O3 -Os; do
    build/ftftlc "$opt" study/windows/blend_edges.c -o build/edges
    build/edges
done
python3 benchmarks/apple/batches.py
python3 study/apple_groups/repeat.py
python3 study/apple_cursor/inplace.py
python3 study/apple_spans/forward.py
```

Fresh measurements stay in `build/standard/{batches,repeat,alias,forward}`. Verify the committed samples and graphics on any host with the following commands.

```sh
python3 study/apple_extended/verify.py --spans
python3 study/apple_extended/chart.py --spans
python3 study/windows/publish.py
```
