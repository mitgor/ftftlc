# Portable C cached FIR on Raspberry Pi 5

The new portable build used **51.364 ms** of median process CPU
per RF window, saving **3.307 ms (6.0%)** over its previous build.
In this rerun the previous build was 2.022 ms behind installed NEON.
The new build was **1.286 ms ahead** (2.4% less CPU) with exact output parity.

| Build | Six original, ms | Six archive, ms | Overall median, ms | Middle 50%, ms | Peak RSS, KiB |
|---|---:|---:|---:|---:|---:|
| Installed NEON | 52.722 | 52.596 | 52.649 | 52.595–52.729 | 55,856 |
| Portable before | 54.737 | 54.620 | 54.671 | 54.599–54.760 | 54,784 |
| Portable after | 51.452 | 51.299 | 51.364 | 51.291–51.476 | 54,784 |

There were 72 timed calls per build. The new build beat installed NEON
on all 12 window medians, with savings from 1.100 to 1.382 ms. These
are repeat measurements on existing captures, including the two pilot
inputs. They measure the FIR alone.

## Generated AArch64 code

Both builds use the same portable C source with `-mcpu=rpi5 -O3 -U__ARM_NEON`.
The [compiler pass](../../../src/arch/a64/pair_sums.h) still checks the
unrolled dot products, offsets, local accumulators and adjacent output stores.
The input range and scalar boundary path stay the same.

| Interior path | PC range (hex, inclusive) | Instructions | Load and arithmetic details |
|---|---|---:|---|
| Previous portable | 4005d0–4006d4 | 66 | 12 UZP, 8 REV64, 12 FMUL, 12 FADD, 2 FADDP |
| New portable | 400644–400730 | 60 | 12 TBL, 12 FMUL, 14 FADD, 2 ZIP, 1 EXT |
| Installed NEON | 890–97c | 60 | 6 LD2, 12 FMUL, 12 FADD, 4 FADDP, lane insert |

The counts start after the bounds check and end with the output store.
The installed library has different loop control. Both portable versions
load the same data with three pairs of coefficient registers and twelve
unaligned sample vectors. Neither uses FMA or fast math.

* **Coefficient address.** For a sign-extended bank index the compiler
  folds the four-byte element size into the stride of 24 floats. One
  `SMADDL` computes the address using a 96-byte stride, replacing
  `SMULL` and a shifted `ADD`.
* **Sample order.** Two byte masks shared across the function expand
  each coefficient vector into `[c1,c1,c0,c0]` and `[c3,c3,c2,c2]` using
  `TBL`. Each multiply now consumes interleaved I/Q directly. This removes
  the sample unzips and tap reversals. The masks select register bytes and
  require no data-dependent memory accesses.
* **Rounding.** Each lane still adds six products in its original order.
  The two accumulators hold complex lanes `[1,0]` and `[3,2]`. The final
  instructions select `[0,2]` and `[1,3]`, add those pairs, move the second
  sum down and add again. The stored I and Q each evaluate
  `(x0 + x1) + (x2 + x3)`.

```asm
zip2 v19.2d, v20.2d, v18.2d
zip1 v18.2d, v20.2d, v18.2d
fadd v18.4s, v19.4s, v18.4s
ext  v19.16b, v18.16b, v18.16b, #8
fadd v18.4s, v18.4s, v19.4s
str  d18, [x6]
```

A two-window pilot compared this version (51.54 ms) with the same
reduction before stride folding (52.35 ms), moving coefficient shuffles
earlier (52.07 ms), and pairing more loads (53.18 ms). The final results
exclude pilot runs.

## Exact comparisons

The test reused six original and six [archive windows](../stream1090/independent.md)
from the [first FIR study](README.md). All twelve UC8 digests matched their
manifests. Each 1.0005-second window has 2,401,200 complex input samples and
4,002,000 complex output samples. The test covered **48,024,000 distinct
output positions** with 96,048,000 FP32 components.

Three builds ran serially. Starting order rotated by window and reversed
in round two. [runner.c](runner.c) measures only `rescue_fir_cached`
with the process CPU clock. Each process wrote four complete output buffers
after filling them with different sentinel bytes. Timing excludes the warm-up,
preparation, I/O and comparisons. The first process in each group had all
four buffers compared to one another. Each other process had its full
128,064,000 bytes compared against the first. All 72 processes exited
successfully and **all 288 buffers matched byte-for-byte**. Output hashes
also matched the previous study on every window. An independent Apple
Clang 21 build of the same C branch with contraction, loop vectorization
and SLP disabled reproduced the reference digests on all 48 local buffers.
Local timings do not enter the Pi comparison.

[edges.c](edges.c) compared 6,125 short, misaligned and tail cases plus
prepared tables and guard regions against the reference. [check.c](check.c)
matched GCC with contraction disabled on 256 deterministic rounds. The new
test selects each of the 24 taps individually and independently checks
both I and Q at 64 positions, including all five banks. Rebuilding the
GNU vector FIR and the optimized Stream1090 decoder produced byte-identical
executables across the change. Generic Armv8-A, Pi 5 size-optimized and
unoptimized FIR binaries also stayed byte-identical across the change.
The timing comparison covers only the FIR.

The replay ran on core 3 in temporary RAM storage with private devices and
networking, nice 19, a 35% quota, a 1 GiB limit and a 240-second deadline
per batch. When other benchmarks appeared the replay paused and restarted
any incomplete three-build comparison. The table excludes 4 partial-group
records. Their output hashes matched the reruns. Both Pi manifests were
verified locally and remotely before scratch cleanup. All five monitored
services retained their original PIDs, counters advanced, guard checks
passed and the installed library digest stayed unchanged.

## Reproduce the comparison

Follow the [build instructions](README.md#offline-reproduction) using the
previous portable compiler and the new build. Disassemble
`.work/replay/portable.before` and `.work/replay/portable.after` with
`llvm-objdump -Cd --no-show-raw-insn`. In the isolated AArch64 replay
directory run `sh verify.sh --portable /path/to/windows/*.uc8` with the
reference library copy and archived files. Use six files per batch to
repeat the trial order. The wrapper prints individual CPU seconds to stderr.
The recorded run additionally tracked RSS, hashes and receiver health.
No receiver access is required by the wrapper.

| Executable | SHA-256 |
|---|---|
| Previous portable | `e17b3454821d19956421e0712e1745f57b984408c7b7f7ba5ce50f06189e6c30` |
| New portable | `2d55c2c375d775cc47e027d88e97fe686c6f74b45c4c1924edba8782cd0e0f0c` |
| Installed library copy | `8daec27b9c48880b8b585b9c9c600cda65a4244a3fdef40d89a8abcede1aabc8` |
