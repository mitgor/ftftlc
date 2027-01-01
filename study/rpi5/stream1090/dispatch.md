# Incremental Stream1090 dispatch on Raspberry Pi 5

The updated opt-in compiler used **89.395 ms of process CPU per 1.0005 seconds
of archived RF**. It saved **37.087 ms (29.3%)** against the previous opt-in build
and **15.921 ms (15.1%)** against the installed library. It used less CPU on
every window. The [previous trial](incremental.md) measured a 21.11 ms gap.
Rerunning those binaries together here put the gap at 21.165 ms.

| Incremental decoder | Median CPU, ms | Middle 50%, ms |
|---|---:|---:|
| Installed library, offline harness | 105.316 | 105.057–105.484 |
| Default FTFTLC | 147.219 | 147.012–147.404 |
| Previous lane masks | 126.481 | 126.117–127.047 |
| Previous lane masks plus narrow constant folding | 95.584 | 95.405–95.908 |
| Updated lane masks | **89.395** | 89.302–89.587 |

The [constant loop evaluator](../../../src/ir/constants.cpp) accounts for
30.898 ms of the difference between medians. The [dispatch and register
changes](../../../src/arch/a64/lane_mask.h) together saved another 6.189 ms.
All five builds peaked at 14.25 MiB reported RSS. The [pipeline](../../../src/ir/pipeline.cpp)
keeps the optimization behind `-O3 -mcpu=rpi5 -flane-masks`. Without that
flag the rebuilt incremental executable matched the frozen default byte for byte.
The decoder source, thresholds and chunking stayed fixed.

## AArch64 comparison

| Site | Previous FTFTLC | Updated FTFTLC |
|---|---|---|
| DF19 correction | Eight instructions repeated 108 times, including UXTB on the counter | MOV and MOVK form 0x78dbbf for EOR, the same constant as the installed library |
| Candidate key | Two indexed loads and two shifts by 59 on the path into the switch | One load and shift reused after the join |
| Upper switch subtree | Separate tests of adjacent formats | Comparisons against 16, 20 and 22 separate 16, 17–19, 20–21 and the default |
| Two groups of four lanes | Eight DUPs from four general registers and two weight vectors built from immediates | Two paired Q loads for four shared masks and two Q loads for weights |
| Return from candidate loop | Four stack loads and ten MOV/MOVKs, then another pointer reload to store time | Three stack loads and six MOV/MOVKs, then a direct store at offset 24 |
| Stack frame containing dispatch | 416 bytes | 320 bytes |

The constant evaluator accepts byte and halfword sign and zero extensions
within its existing bounded, side-effect-free loops. The compiler derives the
correction from the input code. Switch ranges merge only for adjacent keys
with the same successor and no profile weights. Value numbering reuses
unchanged loads. Nearby fields use an earlier address from the same block
when the displacement fits the instruction and every use is a memory address.
The instruction counts describe the generated code. No hardware counters
were sampled.

## Replay and parity

| Window | Events | Installed, ms | Previous, ms | Folding only, ms | Updated, ms |
|---|---:|---:|---:|---:|---:|
| 1 | 60 | 105.518 | 126.850 | 95.711 | 89.432 |
| 2 | 41 | 105.232 | 126.965 | 95.627 | 89.515 |
| 3 | 40 | 105.209 | 126.433 | 95.534 | 89.351 |
| 4 | 27 | 105.207 | 126.097 | 95.447 | 89.385 |
| 5 | 44 | 105.251 | 126.196 | 95.793 | 89.366 |
| 6 | 35 | 105.365 | 126.953 | 95.443 | 89.506 |

Two rounds rotated the build order across clips and reversed it in the
second round. Each process ran a warmup and three timed calls. The table
uses 36 timed calls per build and inclusive quartiles. All 60 processes
succeeded. Each final output matched the archived reference and the other
builds, including all 8 timestamp bytes and 14 payload bytes in order.

The [synthetic regression](check.c) matched GCC with and without lane masks
across 4,096 iterations. It covers both lane groups, overlapping memory,
large field offsets, all 64 dispatch keys and a wrapping byte counter.
The [I/Q test](iq.c) passed all 65,536 input pairs, tails and overlap cases.

A separate run emitted a count and every record after each call, including
warmup. The installed library, default, previous opt-in and updated opt-in
builds all matched the archived count and bytes on every pass. All 24
processes exited successfully. The 3,952 comparisons represent **247 events**
replayed four times on four builds. There were no missing, extra, reordered,
changed or retimed records.

## Scope and reproduction

These six clips contain **6.003 unique RF seconds** sampled at 2.4 MS/s.
They also informed pilot selection. Validate on a larger independent set
of archived captures before drawing conclusions about live performance.
The production receiver remained on the installed binaries. All five
service PIDs and the installed library hash were unchanged, counters advanced,
and both guards were clear after replay.

Use the [private replay workflow](README.md#reproduction-on-the-private-test-host)
with the pinned sources. For this comparison, run incremental only, keep
the same binary for each round and reverse the rotated order on round two.
Use one warmup and three measured calls per process. For the separate parity
run, emit the record count and the 22-byte records after every call in a
scratch copy of the harness. Check each pass against the archived output.
The updated executable has SHA-256
`e88926009f46f8a7823f759288e0f7a79761a39b13737f4d99b8fe0294b1b6bb`.

Local evidence in the ignored study directory includes the
compiler patch (`.work/dispatch/dispatch.patch`),
build hashes (`.work/dispatch/build.sha256`),
previous (`.work/dispatch/finalopt.s`) and updated (`.work/dispatch/best.s`)
disassemblies, timings (`.work/dispatch/main/out.jsonl`),
all-pass results (`.work/dispatch/all/outputs/out.jsonl`)
and verification log (`.work/dispatch/report.log`).
To repeat the byte comparisons locally, run `python3 validate.py "$READSB_DSP/experiments/ftftlc-pi5"`
from `.work/dispatch` with the original private archive available.
