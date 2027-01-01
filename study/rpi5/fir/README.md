# Cached FIR on Raspberry Pi 5

## Independent archive validation

Across **94 independent windows** the optimized portable C build
took **51.375 ms** of median process CPU per 1.0005 seconds of RF. It
used 2.47% less CPU than installed NEON and 6.10% less than
the previous portable build. All **376,188,000 complex output samples**
matched bit-for-bit.
[Archive selection and validation details](independent.md) · [Results](independent.json)

## Portable C optimization

The [portable C follow-up](portable.md) reduced median CPU time to
**51.36 ms** per window and beat the installed NEON library by
1.29 ms with exact output parity. It supersedes the portable
code sequence and portable timings below.

## Initial optimization

The optimized vector branch took **47.67 ms** per 1.0005-second
window. It used 28.7% less CPU than its FTFTLC baseline and
9.7% less than the installed NEON library. The portable branch used
53.4% less than its own baseline and finished 2.07 ms behind
the installed library. All five builds produced identical output.

| Build | Six original, ms | Six archive, ms | Overall median, ms | Middle 50%, ms | Peak RSS, KiB |
|---|---:|---:|---:|---:|---:|
| Installed NEON | 52.801 | 52.734 | 52.760 | 52.677–52.844 | 55,856 |
| GNU vector before | 66.892 | 66.770 | 66.837 | 66.739–66.916 | 54,784 |
| GNU vector after | 47.728 | 47.618 | 47.667 | 47.580–47.741 | 54,784 |
| Portable C before | 117.682 | 117.416 | 117.570 | 117.311–117.727 | 54,784 |
| Portable C after | 54.873 | 54.724 | 54.833 | 54.679–54.910 | 54,784 |

There were 72 timed calls per build, six per input. The vector branch
saved 19.17 ms over its own baseline and 5.09 ms over the
installed library by overall medians. It beat the installed library on
all 12 per-window medians. These figures measure the cached FIR alone.

## What changed in AArch64 code generation

[PairSums](../../../src/arch/a64/pair_sums.h) runs in the tuned loop pipeline
at `-O3` on Linux Cortex-A76 targets. It recognizes the exact FP32 tree
`(x0 + x1) + (x2 + x3)`. For adjacent outputs it can reduce both vectors
together when both inputs are already available and no intervening memory
access or other side effect needs the separate stores. The low 64 bits hold
the two FP32 results. Extracting those bits involves no FP64 arithmetic.
The scheduler also places the two independent multiplies before their adds.

For the portable source the pass looks for an unrolled pair of four-lane
dot products with private zeroed accumulators, shared forward coefficients
and descending interleaved samples. It checks all offsets and uses of the
private arrays. Two vector loads cover exactly four complex samples.
Unzipping the upper load first gives lane order 1, 0, 3, 2. `REV64` matches
the taps to those lanes and restores the original order before reduction.
Each lane keeps its original sequence of multiplies and adds. The boundary
loop remains scalar. Neither transformation requires fast math or FMA.

Static counts from `llvm-objdump -Cd --no-show-raw-insn` cover the main
interior path from the in-bounds branch target or fall-through through the
output store, including address calculations there. They exclude loop control
and the short-input path. The installed library arranges its loop differently.

| Binary | PC range (hex, inclusive) | Instructions | Arithmetic and output |
|---|---|---:|---|
| Portable before | 4005d4–400858 | 162 | 48 scalar FMUL, 54 scalar FADD, stack temporaries, STP |
| Portable after | 4005d0–4006d4 | 66 | 12 vector FMUL, 12 vector FADD, 8 REV64, 2 FADDP, STR D |
| Vector before | 4005f8–400724 | 76 | 12 vector FMUL, 12 vector FADD, 16 lane moves, 6 scalar FADD, STP |
| Vector after | 4005f8–4006d4 | 56 | 12 vector FMUL, 12 vector FADD, 2 FADDP, STR D |
| Installed NEON | 890–97c | 60 | 12 vector FMUL, 12 vector FADD, 4 FADDP, lane insert, STR D |

The new vector reduction and store are

```asm
faddp v16.4s, v19.4s, v16.4s
faddp v16.4s, v16.4s, v16.4s
str   d16, [x7]
```

Both optimized versions use 3 coefficient `LDP Q` pairs, 12 sample
`LDUR Q` loads and 6 pairs of `UZP1/UZP2`. The installed library uses 6
`LD2` instructions. In a separate two-window pilot, explicit `LD2` variants
took 50.17 and 50.23 ms versus 47.50 ms for the selected vector sequence.
The pilot timings are excluded from the final table.

## Method and verification

The FIR C source came from readsb-dsp revision
`96fddb39f35ae1de228dfc2cef8b7477541fb290`. Its portable and GNU vector
branches were compiled separately with `-mcpu=rpi5 -O3`. The vector branch
uses that project's `vector.h` as a small substitute for `arm_neon.h`.
The installed NEON reference was a scratch copy of the shared library.
The original frozen FTFTLC driver and a fresh pre-change compiler emitted
identical binaries for each branch. The candidate was rebuilt from the
working tree and reproduced both measured binaries. The optimized
Stream1090 incremental executable also remained byte-identical across the
compiler change.

Each input has 2,401,200 UC8 complex samples at 2.4 MS/s. [runner.c](runner.c)
converts the bytes to floats and prepares the 102 taps once, with first
output index zero. It times only `rescue_fir_cached` using process CPU time.
Each process fills the output with four different sentinel patterns, once
before each call, and writes every result for byte comparison. The first call
is warm-up. Input conversion, setup, output and comparisons are outside the
timer. The five processes run serially, rotating the starting build for each
window and reversing order in round two.

All 12 input hashes matched the original manifests and were distinct.
Six windows were from the initial study and six came from the
[separate RF archive](../stream1090/independent.md). The latter are a subset
of that study, with four from November–December and two from October.
Each window generated 4,002,000 complex samples, for **48,024,000 complex
outputs** or 96,048,000 FP32 components across distinct windows.

All 120 included processes exited successfully. Within each group the
first process's four buffers were checked against one another and the other
four processes were compared against the entire 128,064,000-byte result.
Per-window SHA-256 digests also matched across both rounds. All 480 buffers
including warm-ups passed. No tolerance was applied.

The Pi used temporary RAM storage, private devices and networking, core 3,
nice 19, a 35% quota, a 1 GiB memory cap and a 240-second deadline per batch.
When other benchmarks appeared the replay paused. Only complete five-build
groups were retained. Incomplete groups restarted from the beginning.
The 20 discarded process records had the same output digests as the reruns.
All 73 files in the two Pi manifests verified locally and on the Pi before
the temporary directories were removed.
All five production services kept their PIDs, counters advanced, guard checks
passed and the installed library digest stayed unchanged.

[edges.c](edges.c) checks 25 starting indices, 49 input lengths from 0 to
128 and five output remainders for 6,125 calls per build. It compares all
prepared tables and entire output arrays including guard regions, and checks
rejection of a negative length and invalid phase. [check.c](check.c) also
compares 256 deterministic rounds against GCC with contraction disabled,
including cancellation, signed zeros, subnormals, mixed lanes, different
reduction trees, overlapping input/output and an intervening read.

## Offline reproduction

From this directory, provide a saved baseline compiler, a rebuilt
`ftftlc-rpi5` and the DSP checkout with its prepared
`experiments/ftftlc-pi5/.work/params.h`.

```sh
sh compile.sh "$BEFORE" "$AFTER" "$DSP"
llvm-objdump -Cd --no-show-raw-insn .work/replay/vector.after
```

Use a private scratch copy of `.work/replay` on AArch64 Linux with GCC,
a local copy of `_fir_cached.so` and archived 4,802,400-byte windows. Run
`sh verify.sh /path/to/windows/*.uc8` inside that isolated copy. The script
compares full buffers including warm-ups and prints process CPU seconds to
stderr. The recorded trial also used external resource limits, receiver
health checks and per-process RSS accounting. All raw data stays private.

| SHA-256 | Input or executable |
|---|---|
| `5a3e30ebd3afa5480152e833cf24307e88193442ea58d0a2573f1e7a90678c02` | FIR source |
| `9c030c50496cc3567b4ba3ed61cefb339911e17ff6288094824a7a9be99c15c6` | Prepared parameters |
| `62f67454779a52a6b794b3a334e3c732a1a0c2d96326ca9b3931fe605f9a3960` | Vector shim |
| `8daec27b9c48880b8b585b9c9c600cda65a4244a3fdef40d89a8abcede1aabc8` | Installed library copy |
| `90c54d90e894137124f3f86daa785198fecce7c37eed64ffd6d6ba99ef65dcc9` | Portable before |
| `e17b3454821d19956421e0712e1745f57b984408c7b7f7ba5ce50f06189e6c30` | Portable after |
| `b6d35fcc1a3d1fe60a21ed8d6bcd0662622b3a1b0179799bb3d0345cd5c55a99` | Vector before |
| `ea19325de137ed42241dd54f3ad422b76a965173c96a1c83f4bcb180ceadc4f3` | Vector after |
