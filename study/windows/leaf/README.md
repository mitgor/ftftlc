# Windows x64 after the Apple Silicon pass

[All 15 results](results.md) · [Chart](comparison.svg) · [CSV](windows.csv) · [Disassembly](loops.asm) · [Compiler commit](https://github.com/mitgor/ftftlc/commit/137ee23a1c506d39cc04164d6a9f3d4d81393cc4)

On this Ryzen 9 9950X3D, FTFTLC recorded the lowest median CPU time and estimated instruction count on all 15 workloads. Against the [previous Windows build](../descent/README.md), **heapsort used 3.80% less CPU time** in a separate two-worker run. The [additional heap inputs](results.md#additional-heap-inputs) used 3.06% and 1.53% less time. Block SAD took 24.21 ns versus 24.24 ns, effectively unchanged. Its AVX-512 loop shrank by 48 bytes.

## One child means one last comparison

The [Apple Silicon work](../../apple_descent/README.md) uses the flags from comparing the next child index with `last = bound - 1` to distinguish a missing pair from a single child. On Ryzen, [the previous x64 loop](loops.asm#L1-L47) already checked for a pair, but sent the single child back through a complete guarded descent.

The [tree transformation](../../../src/arch/selected_load.h) now makes the smaller heap the fall-through path. It keeps both adjacent loads together while the left index is below `last`. At the bottom of the loop, one comparison serves two branches.

```asm
leal  0x1(%r11,%r11), %ecx
cmpl  %eax, %ecx
jb    0x40a980                 # another pair
je    0x40a9b3                 # exactly one child
```

[At equality](loops.asm#L70-L81), the only valid child has index `bound - 1`. Its own left child would have index `2 * bound - 1`, which is outside the heap. This calculation cannot wrap on the bounded path because the entry guard proves a positive bound of at most 2,304. That removes both the check for a right sibling and the back edge after the last store. Above the cutoff the existing conditional moves and prefetches remain in use. The [GCC loop](loops.asm#L243-L267) checks the right index separately.

In short trials, computing both possible next indices before the key comparison, as on Apple Silicon, cost extra instructions on x64. Increasing the branch cutoff also hurt larger random heaps. We kept the single scaled `lea` and the existing cutoff. The standard test sorts the same 1,024 keys repeatedly. Branch prediction on changing input can differ.

## Shorter addresses for block SAD

The [previous AVX-512 loop](loops.asm#L83-L161) streamed two 8 KiB planes with one cursor. The first `vpsadbw` used displacement +8,192. An EVEX full-vector load encodes a short displacement as a signed byte times 64, so the positive limit is 8,128. Every second-plane operand needed a four-byte displacement.

The [new loop](loops.asm#L163-L241) moves the cursor to the second plane. The first load now uses −8,192, exactly representable as −128 × 64. The other plane starts at zero.

```asm
vmovdqu64 -0x2000(%r9), %zmm16
vpsadbw   (%r9), %zmm16, %zmm16
vmovdqu64 -0x1fc0(%r9), %zmm17
vpsadbw   0x40(%r9), %zmm17, %zmm17
```

The [shared displacement calculation](../../../src/ir/x86_vops.h) shifts the cursor only when both planes fit and the gap is a multiple of 64. The [emitter](../../../src/arch/x64/codegen.cpp) packs the first two sums with `vshufps` before loading the last pair. Each quartet still reads 2,048 bytes and runs 58 instructions, including the loop branch. The body spans **381 bytes** (`401595` to `401712`, end exclusive), down from **429 bytes** (`40159a` to `401747`). This 11.2% saving concerns the loop body alone.

The [batch pass](../../../src/arch/x64/batch.h) can also omit a second capacity comparison when a prior unsigned check already bounds the row count for distinct static arrays. Rounding the count down to a multiple of four cannot increase it. Dynamic inputs retain their size and overlap checks. Feature dispatch, the AVX2 path and scalar tails remain available.

[Clang](loops.asm#L269-L281) advances eight bytes with two pairs of four-byte loads. [GCC](loops.asm#L283-L358) and [FTLC](loops.asm#L360) reduce a block at a time. These instruction choices reflect default targets. FTFTLC detects AVX-512 support at runtime, so the four-way results include differences in ISA selection.

## Measurement

The [manifest](run.json) records tool, binary, source and fixture hashes. The host ran Windows 11 on a Ryzen 9 9950X3D. All 15 workloads used plain `-O3` with FTFTLC, FTLC 0.6.2, LLVM MinGW Clang 23.1.8 and GCC 16.2.0. The `benchmarks/` Git tree stayed at `26985dff10e831e7be479c8afe9be6542c40f0ae`.

Four single-threaded workers ran concurrently in rotating launch order. Each warmed up for three process CPU seconds and collected ten samples of at least two CPU seconds each. The runner verified output before and after timing. We report the median of process time per call. Windows `GetProcessTimes` sums user and kernel CPU time. Competing work can affect clock speed and cache availability. The CSV also records wall time, median absolute deviation and `QueryProcessCycleTime` units, which can differ from physical core cycles.

The [instruction estimates](trace.json) come from a separate DynamoRIO pass over the timed executables. Each estimate is the median of three differences between 288 and 32 calls, divided by 256. The [control run](control.json) timed previous and current FTFTLC workers together. The key `release` in that file identifies the prior build from merged PR #34. Its x64 workers matched the [PR #33 hashes](../descent/run.json) exactly, so the comparison uses those archived instruction traces. Two additional heap inputs used four workers and stay outside the standard suite.

The standard SAD instruction estimates rose from 489 to 497 despite the shorter setup. Each estimate subtracts totals from separate processes, including runtime startup. With only 256 calls between totals, 2,048 extra instructions during startup can move the estimate by eight per call. We kept the standard numbers in the chart and ran [longer traces](results.md#longer-instruction-traces) on the same binaries. Across five pairs separated by 65,536 calls, the medians were **491 before and 489 after**. That matches the removed compare and branch in the entry guard. The longer heapsort traces show about 51 fewer instructions per sort, a small change relative to 143,588. The timing gain is consistent with a change in branch behavior or layout. These traces cannot isolate the cause.

## Correctness and reproduction

* The [small-heap test](../heap_bounds.c) sorts every permutation through eight elements with a protected page after the heap. The [reference suite](../verify.c) covers ordered, duplicate, extreme and random keys, including lengths 2,303 through 2,305.
* The [offset test](../sad_offsets.c) covers gaps of 112, 113, 240 and 241 cache lines plus an unaligned 8,193-byte gap. For a quartet of 256-byte reductions, the last displacement is 15 lines beyond the gap. Only 113 and 240 need and permit rebasing.
* The [protected-page SAD test](../sad_bounds.c) covers 64-, 128- and 256-byte rows, every remainder and both extremes of byte differences. The [Windows checks](../check_bytes.py) run it with default dispatch and with five features disabled individually.

Use the [Windows tool layout](../README.md#reproduce) and [fixture setup](../../release05/README.md#windows) from the repository root. Place the FTLC 0.6.2 bootstrap at `./ftlc.exe`. Build commit `283ee59` in a separate checkout with that bootstrap and copy its driver here as `./before.exe`. The control checks the resulting workers against the archived hashes before measuring.

```powershell
$env:FTLC_NOCACHE='1'
./build-windows.ps1 -Bootstrap ./ftlc.exe
$env:FTLC_VERIFY_IR='1'
./benchmarks/native10/count.ps1
python benchmarks/standard.py --smoke
python benchmarks/standard.py
python study/windows/trace_compute.py
python study/windows/descent/control.py --leaf
python study/windows/leaf/long_trace.py
python study/windows/check_bytes.py
foreach ($opt in '-O2','-O3','-Os','-mno-avx512f') {
    ./build/ftftlc.exe -O3 $opt study/windows/verify.c -o build/verify.exe
    ./build/verify.exe
}
```

The runner writes `run.json`, `compute-trace.json`, `control.json` and `long-trace.json` under `build/standard`. The archived trace is named `trace.json`. To verify these tables, hashes and charts from the repository root, run `python3 study/windows/descent/publish.py --leaf`. Add `--write` to regenerate the reports. The assembly excerpts use `llvm-objdump -d --no-show-raw-insn` in AT&T syntax.
