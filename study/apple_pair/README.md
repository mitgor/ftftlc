# ARM64 dot products, image gradients and escaping on M4 Max

[All 15 results](results.md) · [Disassembly](loops.asm) · [Paired samples](run.json) · [Windows and Apple charts](../windows/results/summary.md)

We compared the current macOS compiler with the [PR #10 merge](https://github.com/mitgor/ftftlc/commit/a38be545b29ccc093eacc9223121fb31e7301c86), FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. Each compiled the same standard sources at `-O3`. The [Windows experiments](../windows/packed.md) suggested three changes worth testing on ARM64. Amortize loop control over more independent dot products, test row overlap with one difference and advance pointers through an expansion loop.

## Results

FTFTLC recorded the lowest median process CPU time, cycles and retired instructions against the three other compilers on all 15 tasks. Each row below compares the two FTFTLC builds in the same run. Negative percentages indicate a reduction.

| Task | PR #10 ns | FTFTLC ns | CPU time change | Cycle change | Instruction change |
|---|---:|---:|---:|---:|---:|
| Q8 × 256 | 93.26 | 92.83 | −0.47% | −0.26% | −2.50% |
| Sobel | 489.39 | 481.70 | −1.57% | −1.03% | −4.84% |
| NGINX escaping | 1,549.62 | 1,453.03 | −6.23% | −7.05% | −2.43% |

SAD and header hashing changed by less than 0.2% in CPU time. The ten original tasks varied by at most 0.34%. The C and C++ workers each remained 67,440 bytes. The [full report](results.md#changes-from-pr-10) includes cycles, retired instructions and the number of paired samples favoring the new build.

The [continuous Q8 repeat](results.md#continuous-q8-control) measured 93.31 ns against 93.70 ns for PR #10. Including migrations in the original run gave 93.09 ns against 93.28 ns. The point estimates favor the larger group, but the differences are smaller than the variation in the main run.

The [separate Sobel comparison](results.md#additional-inputs-and-sobel-control) measured 472.06 ns for PR #10, 467.36 ns with the intervening scheduling change and 465.59 ns with the new guard. Compared with that middle build, the guard reduced instructions by 3.28% and cycles by 0.06%. Its 0.38% CPU-time change is within the observed timing variation. Most of the cycle saving since PR #10 came from scheduling.

## Q8 dot products

The [earlier loop](loops.asm#L265) computed 16 independent 32-byte dots per iteration. The [new loop](loops.asm#L11) computes 32 when separate global arrays and an upper bound prove every read and write fits. Each input plane advances by 1,024 bytes. The last paired Q-register load starts at offset 992, close to the largest positive scaled offset of 1,008. The eight groups of four reuse the same vector registers. Each group uses eight paired loads, four zero initializations, eight signed dot products, three pairwise reductions and one vector store. The compiler also accepts unsigned byte products.

For 256 results the body executes eight times. Three pointer increments, one compare and one branch per iteration now account for 40 instructions, down from 80. Both versions consume 16 KiB, execute 512 dot products and store 1 KiB. That limits the gain from reducing loop overhead. [Clang](loops.asm#L447) and [GCC](loops.asm#L470) also have native `SDOT`. Each reduces and stores one result per trip. Their separate loads from the second plane and extra horizontal reductions raise the instruction count much more than the cycle count.

The [cleanup loop](loops.asm#L210) handles four results per trip before the original loop processes zero to three blocks. A 31-block input previously took one 16-block trip followed by 15 individual results. It now takes seven four-block trips and three individual results. At 255 blocks, seven large trips leave the same 31-block remainder. The [two additional inputs](results.md#additional-inputs-and-sobel-control) exercise this path separately. The standard fixture always has 256 blocks. At 31 and 255 blocks, the cleanup path reduced retired instructions by 20.72% and 5.72% respectively. Both CPU-time changes were under 0.05%.

The [selector](../../src/arch/a64/byte_windows.h) keeps the existing guarded path when it cannot prove capacity and disjointness. It checks that the original 32-bit block offset cannot wrap. For a known maximum below 16 the existing compact loop remains available. The larger body and cleanup add 130 instructions of static code in the disassembled Q8 region. Both the previous and current C++ Mach-O workers occupy 67,440 bytes.

## Sobel

The [intervening scheduling change](../../benchmarks/apple/sobel/README.md) moved the multiplier outside the row loop and arranged for the vertical multiply-accumulate to feed the interleave directly. The new [row test](../../src/arch/differences.h) applies the Windows overlap calculation to tagged Apple pointers.

Let the interval enclosing the three input rows have base `p` and length `s`. For an output at `d` of length `m`, overlapping byte intervals have a displacement between `1 − m` and `s − 1` inclusive. Adding `m − 1` maps that interval to unsigned values below `s + m − 1`. On ARM64 the compiler keeps the low 56 bits after the addition. This removes any difference between top-byte tags and also handles wraparound. The total span is far smaller than 2⁵⁶. A destination in a gap between rows can conservatively select the original loop.

For the 62 interior positions, output length is 496 bytes. The input spans two row strides plus 64 bytes. The [setup](loops.asm#L503) computes twice the stride plus 559 once, when the stride is available before entering the outer loop. The [row loop](loops.asm#L513) adds a bias of 495 and masks once. The existing output-index overflow test still runs.

```asm
sub  x7, x8, x13
add  x7, x7, #0x1ef
and  x7, x7, #0xffffffffffffff
```

[Clang](loops.asm#L1049) emits a vector body along with a range test for the two interleaved output streams. Their enclosing ranges overlap, so the scalar body runs on this input. [GCC](loops.asm#L1220) uses a scalar pixel loop. FTFTLC checks the combined destination against the inputs and interleaves the two gradients in registers.

## NGINX URI escaping

The [new loop](loops.asm#L1309) uses one post-indexed 64-bit load for eight bytes. The [previous loop](loops.asm#L1396) used two word loads and an input counter. The new loop extracts four indices from each half, looks up eight packed words and keeps the output pointer in a register. Each table word contains up to three payload bytes and a length in the high byte. The [address selector](../../src/arch/a64/codegen.cpp) lets an immediate right shift fold into an add when a store is the sole consumer of the address.

```asm
add  w4, w19, w20
add  x3, x6, x19, lsr #24
str  w19, [x6]
str  w20, [x3]
add  x6, x6, x4, lsr #24
```

Both store addresses depend on the same initial pointer. Only the last add feeds the next pair. A seven-bit final digit bounds each payload below 2²³, so adding two packed words cannot carry into their length field. Other alphabets keep independent length extraction. The compiler converts the final pointer back to a byte count once on exit. The [expansion pass](../../src/arch/byte_tables.h) retains the alias and overflow checks and leaves at least three input bytes for the scalar finish, which overwrites any excess payload bytes within the output. [Clang](loops.asm#L1606) and [GCC](loops.asm#L1682) branch on each byte's bitmap membership and fetch the two digits separately when needed.

## Measurement and reproduction

The five workers ran concurrently on one physical Apple M4 Max. Each warmed up for three process CPU seconds. The [standard controller](../../benchmarks/apple/batches.py) synchronized the start of ten samples per task. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. The [results](results.md) report all 750 samples, the fraction retained, CPU time including migrations, scheduling share and timing variability. macOS chose the cores. Other processes were active on this machine. Process CPU time excludes time descheduled and remains sensitive to frequency and cache contention. Compare builds timed together. The original ten tasks have identical FTFTLC instruction listings in both builds.

The [continuous Q8 run](control.json) and [additional cases](extra.json) include every interval with no core filter. They use the same warmup and ten two-second measurements. Each diagnostic Q8 input changes the block count in a scratch copy of the input and truncates the reference to the requested result count. The standard fixtures and sources remain unchanged.

From the repository root, follow the [native prerequisites](../../benchmarks/README.md#standard-native-suite), then run these commands.

```sh
git worktree add --detach build/before-pair a38be54
git worktree add --detach build/sobel-base 481a137
sh build/before-pair/build-macos.sh
sh build/sobel-base/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/before-pair/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
sh study/apple_packed/check.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 study/apple_pair/extra.py build/sobel-base/build/ftftlc
sh build-macos.sh
python3 benchmarks/standard.py --smoke --labels ftftlc
```

The main logs and control are in `build/standard/batches`. The extra measurements and final smoke test are in `build/standard/extra.json` and `build/standard/smoke.json`. To verify the committed results offline, run `python3 study/apple_pair/verify.py` and `python3 study/windows/publish.py`.

The [additional checks](check.sh) compare signed and unsigned dots with unoptimized Clang for every length through an odd limit, test misaligned planes and canaries, and exercise an [input tag](tagged.cpp) with potentially overlapping output. The [diagnostic runner](extra.py) checks all 256 nonempty lengths on the actual timed Q8 worker. The [rebuild](rebuild.json) records the final driver and three worker hashes.
