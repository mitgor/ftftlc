# OpenCV Sobel on the Apple M4 Max

[All 15 results](results.md) · [Paired samples](results.md#paired-opencv-sobel-cpu-time-in-ns-per-call) · [Measured assembly](loops.asm) · [Counters and hashes](run.json)

The [C++ kernel](../../compute/kernels.cpp) computes both unnormalized 3×3 Sobel derivatives for the 62×62 interior of a 64×64 grayscale image. One call reads a resident 4 KiB image and produces 7,688 interleaved 32-bit words. The measurements cover this arithmetic and memory traffic. They exclude image decoding, border handling and OpenCV library dispatch.

## Results

The new build took **670.92 ns per image**, down from 678.18 ns for [prior FTFTLC](https://github.com/mitgor/ftftlc/commit/2ca40f0ffba2489692b4fc759d6b7ee9daa428d2). Apple Clang 21 took 4,102.51 ns and GCC 16.2 took 4,016.41 ns. Against these same workers the CPU-time saving rose from 83.47% to 83.65% over Clang and from 83.12% to 83.30% over GCC.

| Median per image | Prior FTFTLC | New FTFTLC | Reduction |
|---|---:|---:|---:|
| Process CPU time (ns) | 678.18 | 670.92 | 1.07% |
| Cycles | 1,799.08 | 1,779.10 | 1.11% |
| Retired instructions | 11,503.24 | 11,318.23 | 1.61% |

All ten [paired samples](results.md#paired-opencv-sobel-cpu-time-in-ns-per-call) favored the new build. Time savings ranged from 0.28% to 1.28% and cycle savings from 1.06% to 1.19%. Median absolute deviation in CPU time was 0.62% for the new build and 0.89% for the control. Including every batch, the median was 714.93 ns against 727.64 ns. The independent [continuous control](results.md#continuous-opencv-sobel-control) also favored the new build at 693.11 ns against 701.84 ns, a 1.24% reduction.

The workers received about two thirds of wall time as process CPU time during the selected Sobel samples. System load and frequency varied between studies. Compare the builds measured together here, especially for a change this small.

## Which loops run

[Apple Clang 21](loops.asm#L463) emits a [four-pixel vector loop](loops.asm#L574). Its [range test](loops.asm#L505) explains why that loop stays idle. Write `p` for the address of the first horizontal result in the row. The horizontal and vertical stores have stride eight and start four bytes apart. Clang compares their enclosing byte ranges, including the gaps.

| Register | Address |
|---|---|
| x19 | p |
| x20 | p + 492 |
| x23 | p + 4 |
| x24 | p + 496 |

Both comparisons, `x19 < x24` and `x23 < x20`, are true for every row. The [conditional branch on w4](loops.asm#L561) therefore takes the scalar path whenever control reaches it. The [25-instruction loop](loops.asm#L637) processes one pixel. Counting the executed checks, setup and loop bodies gives 100,726 instructions per image before worker overhead.

[GCC 16.2](loops.asm#L690) goes straight to a 24-instruction scalar loop with eight byte loads, two shifted additions, two word stores and one back edge per pixel. Its row loop executes 1,494 instructions including 62 trips through the pixel loop.

FTFTLC recognizes two consecutive stores through the same advancing cursor. It checks the combined destination span against the input rows, so the two output streams can stay interleaved. Both FTFTLC versions run the wide path for this fixture.

## Scheduling the two gradients

For each pixel, define four signed differences between opposite neighbors.

```text
A = top right    − bottom left
B = bottom right − top left
C = middle right − middle left
D = bottom center − top center

dx = A + B + 2C
dy = B − A + 2D
```

Both FTFTLC builds compute each difference once using `USUBL` and `USUBL2`. The [previous loop](loops.asm#L309) evaluated `dy` as `(B + 2D) − A`. The [new loop](loops.asm#L77) forms `B − A` before adding the doubled center difference. The subtraction can start as soon as the diagonal differences are ready. It no longer depends on the multiply-accumulate for the center pixels. The two multiply-accumulates now produce the inputs to `ZIP1` and `ZIP2` directly.

```asm
add.8h  v24, v21, v19   // B + A
mla.8h  v24, v23, v16   // dx, with every lane of v16 equal to 2
sub.8h  v19, v21, v19   // B - A
mla.8h  v19, v25, v16   // dy
zip1.8h v21, v24, v19   // interleave dx and dy before widening
```

The [compiler change](https://github.com/mitgor/ftftlc/commit/a9b24995d947f10ed54368569803e5ab3d39c405) also removes three instructions from each row.

* [Prior FTFTLC](loops.asm#L246) masked the input pointer and added the span twice, once for the overlap check and again to test the top-byte boundary. The [new guard](loops.asm#L17) reuses the same end address in `x7` for both comparisons.
* The old loop created the [multiplier](loops.asm#L252) on each row. The [new setup](loops.asm#L6) places `MOVI.8H` before the row loop. The compiler looks for an unconditional incoming edge from a dominating block and a back edge dominated by the header. Without that loop structure the multiplier stays local.

| Instructions per wide row | Prior FTFTLC | New FTFTLC |
|---|---:|---:|
| Vector loads | 32 | 32 |
| Widening subtractions | 32 | 32 |
| Halfword adds and subtracts | 16 | 16 |
| Halfword multiply-accumulates | 16 | 16 |
| Interleave and sign extension | 48 | 48 |
| Paired stores | 16 | 16 |
| Multiplier setup | 1 | 0 |
| Other row setup, guards and loop control | 24 | 22 |
| Total | 185 | 182 |

The 62 rows save 186 instructions. Moving one `MOVI` to the entry path brings the net saving to **185 instructions per image**, from 11,479 to 11,294. The counters also include the indirect call, batch loop and worker overhead. The C++ worker file stayed at 67,440 bytes. This experiment measures the combined changes. The counters cannot assign a separate speedup to each one.

## Correctness

The [matcher](../../../src/arch/differences.h) works on coefficients and memory accesses. When an output contains a positive unit term and a doubled term, the unit term seeds the sum. Negative terms come next, followed by the remaining positive terms. Other outputs keep the original ordering. Each difference is between −255 and 255, so both gradients fit in ±1,020. More generally, the [window analysis](../../../src/arch/byte_window.h) limits the absolute sum of byte weights to 128 per output, giving a bound of 32,640 even after regrouping.

Groups start at columns 1, 17, 33 and 47. Repeating columns 47 and 48 keeps the last input load inside the row. The wide path checks for cursor wrap and compares the 496 output bytes against a 192-byte span covering all three input rows. The span must fit below the 56-bit address boundary after masking the top byte. When a check fails, the scalar loop preserves the original read and write order. The AVX2 path keeps its original arithmetic.

The [edge tests](../../compute/edges.cpp) cover overlapping and unaligned buffers, high weights, and a 33-pixel case with multiple doubled differences where only one output has a positive unit term. [Code generation checks](../../compute/check-macos.sh) check the multiplier placement and subtraction order. They compare full output buffers from both DotProd configurations of FTFTLC against unoptimized Clang.

## Measurement

The control compiler matches the SHA-256 of FTFTLC in the [preceding study](../../../study/apple_packed/run.json). Its C++ worker rebuilt under the original filename also matched that archive byte for byte. The measured control is named `previous` and has the same instruction listing. The new native and C workers match the preceding study byte for byte, so differences in their timings reflect run variation.

After the [Windows changes were merged into the test branch](https://github.com/mitgor/ftftlc/commit/43aa971ebf32e6111d8156eb126d9c22684a1fa1), a [fresh smoke run](rebuild.json) verified the combined tree. The compiler executable changed. All 15 worker binaries (three per compiler) matched the timed binaries byte for byte and passed their reference checks.

Five workers ran concurrently at `-O3` on a busy M4 Max. macOS selected the cores. The [controller](../batches.py) warmed each worker for three process CPU seconds and synchronized the start of each of ten samples. It targeted five milliseconds per batch, counting batches with at least 99% of instructions on performance cores until each sample reached two CPU seconds. The tables report the median of the ten ratios of CPU time to calls. All batches, including migrations, are [archived](results.md#batches-retained).

Workers check their entire defined output against the [reference](../../compute/fixtures.py) before and after timing and verify the return sum for every batch. The [continuous control](results.md#continuous-opencv-sobel-control) uses the same five binaries and includes all ten intervals regardless of core placement.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite). Build the [prior compiler](https://github.com/mitgor/ftftlc/commit/2ca40f0ffba2489692b4fc759d6b7ee9daa428d2) in a separate worktree.

```sh
git worktree add --detach build/sobel-control 2ca40f0
sh build/sobel-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/sobel-control/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py --sobel
python3 benchmarks/apple/batch_report.py --sobel --local
for cc in ftftlc previous clang gcc; do
    otool -tvV "build/standard/cpp/$cc" > "build/standard/batches/$cc.asm"
done
```

Local results go to `build/standard/batches/`. On any host, run `python3 benchmarks/apple/batch_report.py --sobel` to validate the archived data and reproduce the tables.
