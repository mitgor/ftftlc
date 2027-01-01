# llama.cpp Q8 on the Apple M4 Max

[All 15 results](results.md) · [Q8 by block count](results.md#q8-by-block-count) · [Measured assembly](loops.asm) · [Standard counters and hashes](run.json) · [Prefix counters and hashes](lengths.json)

The [C++ kernel](../../compute/kernels.cpp) computes the integer part of a Q8_0 dot product. Each output is the sum of 32 signed byte products. A standard call reads two 8 KiB planes and writes 256 independent 32-bit results. The test excludes scale factors, model inference and token generation.

## Results

On the standard input FTFTLC used **120.83 ns** per call, 3.19% less CPU time than Apple Clang and 2.53% less than GCC. The [prior compiler](../../../study/apple_pair/README.md) took **120.84 ns**. The change in the lead over each compiler was under 0.01 percentage point.

| Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| CPU ns | 120.83 | 120.84 | 124.81 | 123.97 |
| Cycles | 352.94 | 352.84 | 362.65 | 361.72 |
| Instructions | 1,597.51 | 1,597.44 | 2,831.66 | 2,835.68 |

The two FTFTLC builds split the [ten paired samples](results.md#paired-q8-cpu-time-in-ns-per-call) five to five. Both had about 2% median absolute deviation in CPU time. Including every batch, FTFTLC took 131.23 ns against 130.96 ns previously. The full-size results show no reliable gain from rescheduling the loads.

The [continuous repeat](results.md#continuous-q8-control) measured 111.06 ns against 111.15 ns previously. The four-worker full-size repeat measured 97.72 ns against 97.71 ns. Other work was running on the Mac. Compare compilers within a row because processor frequency and scheduling changed between runs.

The clearest improvement came at **three blocks**. Median CPU time fell from 2.19 ns to 1.88 ns (14.25% using unrounded medians), cycles from 7.01 to 6.01 and instructions from 65 to 51. Clang and GCC both measured 1.88 ns. Both still led on the one-, two- and 31-block inputs. At 255 blocks, FTFTLC saved 15 instructions over the prior build and led Clang and GCC, with little change in timing against the prior build.

Across the [15 standard workloads](results.md), FTFTLC recorded lower median CPU time, cycles and retired instructions than FTLC, Clang and GCC on every workload. The additional lengths are separate probes of the cleanup paths.

## What the processors execute

All three compilers use two NEON `SDOT` instructions per result. Each accumulates four groups of four signed byte products into four word lanes. The differences are how often the loop advances, how many loads it issues and where it reduces the lanes.

| Work in the inner loops for 256 blocks | FTFTLC and prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|
| Trips | 8 | 256 | 256 |
| Instructions per trip | 197 | 11 | 11 |
| Load instructions | 512 | 768 | 768 |
| 16-byte input vectors | 1,024 | 1,024 | 1,024 |
| Signed dot products | 512 | 512 | 512 |
| Horizontal reductions | 192 ADDP | 256 ADDV | 256 ADDV |
| Stores | 64 | 256 | 256 |
| Total loop instructions | 1,576 | 2,816 | 2,816 |

Counts above exclude dispatch, guards and the worker's repeat loop. [Clang](loops.asm#L551) and [GCC](loops.asm#L576) use one paired load from the first plane and two single loads from the second. Both accumulate into a single vector, reduce with `ADDV` and write one word. Clang uses a post-indexed `ST1` lane store and a countdown. GCC uses `STR S` and compares its output cursor to an end pointer.

[FTFTLC](loops.asm#L12) advances two input pointers by 1,024 bytes each and an output pointer by 128 bytes per trip. Eight groups of four results fit the paired-load offsets through 992 bytes. Each group now starts with eight `LDP` instructions before the four `MOVI` clears. [Prior FTFTLC](loops.asm#L289) cleared the accumulators first. The new order gives the loads more time before their first use. Both schedules start four independent dot products before using their high halves. Three `ADDP` instructions combine them into one vector for `STR Q`.

The instruction saving over Clang and GCC is much larger than the cycle saving. Pairing halves the number of load instructions relative to four separate loads, but it leaves the 16 KiB input traffic unchanged. In exploratory trials, doubling the unroll factor needed extra address arithmetic. Folding the output advance into a store saved eight instructions per call but cost about two cycles. Neither change is in this build.

## How the last three blocks changed

The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) uses this cleanup for signed or unsigned 32-byte dots only when distinct global arrays and the count bound prove the accesses fit. An unknown overlap still needs the existing runtime checks and scalar fallback. The standard 256-block input skips cleanup entirely.

After full groups of 32 and [quartets](loops.asm#L217), let `q = n & ~3` and `e = n & ~1`. The two input cursors point at block `q`. When no quartet ran, the cursors retain their initial values.

* If `q != e`, blocks `q` and `q + 1` both exist. The [pair](loops.asm#L250) loads exactly 64 bytes per plane. Four dot products make two accumulators. The first `ADDP` halves each accumulator. The second uses that vector twice, producing `[sum0, sum1, sum0, sum1]`. A single `STR D` writes only the low eight bytes.
* If `e < n`, exactly one block remains at `e`. The [single result](loops.asm#L265) goes from `ADDV` directly to `STR S`. The [old loop](loops.asm#L525) copied the word to a general-purpose register and tested the back edge after every block. The new path preserves raw integer bits, including negative values, without floating-point arithmetic.

The pair saves repeated address generation and loop control at the expense of an extra remainder check. The new Q8 region in the worker is 13 instructions larger. It never pads a short input or overwrites a neighboring result.

## Measurement

The [standard runner](../../standard.py) built five workers per source set at `-O3` and verified their outputs. The prior compiler is the [PR #11 merge](https://github.com/mitgor/ftftlc/commit/b8d0262e6b1c39b9ca797888a0187cc353ae218c). Its compiler hash and the standard source and fixture hashes match the [previous study](../../../study/apple_pair/run.json). The new native and C workers also match that study byte for byte.

The [batch controller](../batches.py) runs the five workers concurrently. Each warms up for three process CPU seconds. Workers synchronize at the start of each of ten samples. Batches target 5 ms, and a sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. Every timed batch, including migrations, is archived. Workers verify the output before and after timing and check the return sum for every batch. The [continuous control](results.md#continuous-q8-control) includes all ten intervals regardless of placement.

The [prefix check](../q8_lengths.py) runs the exact FTFTLC executable at every length from 1 through 256 and compares every output byte with the independent reference. Only the count field and expected output length change. The two planes stay 8 KiB apart. A separate four-worker run uses the same batch rule for six lengths. The 256-block repeat provides a second comparison with the full input. These runs are outside the 15 standard results.

## Reproduce

From the checkout root on Apple Silicon, follow the [native prerequisites](../../README.md#standard-native-suite). Build the prior driver in a separate worktree.

```sh
git worktree add --detach build/q8-baseline b8d0262
sh build/q8-baseline/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-baseline/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/batch_report.py --q8-loads --local
otool -tvV build/standard/cpp/ftftlc
```

Local measurements go to `build/standard/batches/`. Run `python3 benchmarks/apple/batch_report.py --q8-loads` on any host to check the archived hashes, reconstruct samples from the compressed records and verify the tables.
