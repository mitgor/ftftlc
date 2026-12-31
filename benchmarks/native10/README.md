# Ten C workloads on Apple Silicon and Windows x64

See the [0.2 comparison](../../study/windows/results/summary.md) for current results. The [standard suite](../README.md#standard-native-suite) includes these ten tasks and five application kernels. The measurements below preserve the original ten-task comparison.

[Tables and charts](results/summary.md) · [Per-operation CSV](results/native.csv) · [Apple samples](results/apple.json) · [Windows samples](results/windows.json) · [Windows instruction counts](results/trace.json)

All four compilers built the [same worker](worker.c) at `-O3` on each machine. A fifth build measures the [previous FTFTLC](https://github.com/mitgor/ftftlc/commit/9ffe706434315aae56d10de224352108bcfb6b36) under the same conditions. The [first five](../suite/kernels.c), the [four additional kernels](../extended/operations.c), the [pinned gzip implementation](../../study/prepare.py) and their existing fixture generators are unchanged. The new driver combines them with one new fluid simulation. There is no profile feedback or explicit target tuning in the worker build.

## Key results

* **Apple compositing.** Seven of ten original FTFTLC samples ran entirely on efficiency cores. In the [repeat](results/summary.md#apple-repeats-for-mixed-and-efficiency-core-runs) with 95.8% of its instructions on performance cores, FTFTLC took 0.893 µs for 2,048 pixels against 3.621 µs for the prior fork, 3.581 µs for FTLC, 1.184 µs for Clang and 3.523 µs for GCC. The repeat reduced FTFTLC CPU time by 75.3% and instruction count by 78.0% relative to the prior fork.
* **Apple decoding.** The new fork took 11.46 µs per JSON scan and 4.15 µs per varint stream. The previous build took 12.46 and 5.66 µs respectively. Clang remained slightly ahead on varints at 4.10 µs.
* **Ryzen.** Compositing fell from 3.882 to 0.684 µs. JSON fell from 9.759 to 8.163 µs, still behind GCC and Clang. Varints fell from 4.093 to 2.204 µs, ahead of the other builds.
* **Parallel load.** The one-worker checks used the same FTFTLC executable. On Ryzen, compositing took 0.669 µs alone and 0.684 µs alongside four other versions. On Apple the respective medians were 0.844 and 2.544 µs, but core placement changed dramatically between runs. The difference cannot all be assigned to four extra workers. [Solo and concurrent samples](results/summary.md#scheduling-and-input-order-checks) include elapsed times.

## How to read the measurements

A task is a full call on a fixed input. Gzip does four complete 4 KiB encode/decode pairs. Composite blends 2,048 pixels. JSON returns **structural byte offsets**, without building a syntax tree. Varints decodes 3,072 valid unsigned values. The test reuses resident inputs and buffers, making it a warm-cache compute comparison. It excludes launching the program and reading files. It does include call dispatch, the batch loop, and amortized communication. For large streaming jobs, cold data or end-to-end application latency, measure the application too.

* Each compiler has its own single-threaded worker. The five versions of a workload run together to expose them to approximately the same changing host load. Launch order rotates. Workers run independently, so the exact sample boundaries differ. There is no affinity or frequency lock. Comparing compilers **within one row** is more useful than comparing two rows run at different times.
* A batch of repeated calls targets 100 ms of process CPU time after calibration. Each worker warms up for at least **3 CPU seconds**, then takes **10 samples of at least 2 CPU seconds**. The report divides counter deltas by each sample's own repetition count and uses the median. MAD is median absolute deviation as a percentage of the median. Samples share a process and are not independent trials.
* Input and expected-output hashes are in the raw files. Every batch checks its return sum. Before and after timing, the controller verifies all defined output bytes, including gzip stream hashes and independent decompression. The floating-point tolerance is below. A failed check aborts the run.
* CPU time is user plus kernel time charged to that worker. It excludes time off CPU. Wall time uses the controller's monotonic clock and includes waits. CPU share here means the worker's total measured CPU time divided by measured wall time, as a fraction of **one** core. Scheduling delays, other tasks competing for shared resources, P/E core placement, power limits and clock changes can all affect observed performance. CPU time still includes on-core stalls. A warm-up cannot guarantee steady clocks.

### Counters and comparability

On the Apple M4 Max running macOS 27.2.1, the [snapshot helper](../suite/counters.c) reads `proc_pid_rusage(RUSAGE_INFO_V6)`. User and system ticks are converted using the Mach timebase. Instruction and cycle deltas come from the physical process counters. The fraction `ri_pinstructions / ri_instructions` describes the share retired on performance cores. [Apple XNU accounting](https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/kern/bsd_kern.c) and [Apple CPU metrics](https://developer.apple.com/documentation/xctest/xctcpumetric) explain these measurements. The compilers were FTFTLC and FTLC 0.5.9, Apple Clang 21.0.0 and GNU GCC 16.2.0.

On the Ryzen 9 9950X3D running Windows 11 build 26300, [GetProcessTimes](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-getprocesstimes) gives user and kernel time in 100 ns units. Its actual resolution can be much coarser. The long batches amortize this quantization. The CSV's Windows cycles are [QueryProcessCycleTime](https://learn.microsoft.com/en-us/windows/win32/api/realtimeapiset/nf-realtimeapiset-queryprocesscycletime) units. They can track a fixed-rate clock. Consequently Windows CPI and frequency fields are blank. This host used the experimental x64 builds, LLVM-MinGW Clang 23.1.8 and w64devkit GCC 16.2.0.

Windows **dynamic instructions** are estimates from separate [DynamoRIO](https://dynamorio.org/) runs on the same SHA-256-checked executables. The [client](count.c) counts original application instructions per executed basic block, including library code. The [controller](trace.py) takes the difference between 288 and 32 repetitions, divides by 256, and takes the median of three pairs. This cancels most startup and verification overhead. Residual runtime variation and instruction conventions such as repeated string operations limit precision. The zero instruction fields in Windows time samples mean unavailable. The report uses the separate traces. No timed process runs under DynamoRIO. Compare counts within each ISA and counting method.

## What changed in the compiler

### Four pixels per vector

The [loop matcher](../../src/arch/word_loops.h) proves the three channel expressions, their common alpha and complement, nearest rounding, opaque output, contiguous planes, and absence of escaping loop values. It matches the optimized expression graph without consulting function names or input data. The [vector path](../../src/arch/rgba.h) checks that the original 32-bit subscript cannot wrap and that the destination is disjoint from both input planes. Small counts, overlap and the final one to three pixels use the original scalar loop.

For one channel, `t = x*a + y*(255-a) + 128` is at most 65,153. The corrected value `t + (t >> 8)` fits in 16 bits. Red and blue share one set of halfword lanes. Green uses the other set alongside an unused alpha calculation. Apple emits this sequence in the vector loop, with registers abbreviated here.

```asm
ushr.4s  v21, v19, #24
shl.4s   v22, v21, #16
orr.16b  v21, v21, v22
eor.16b  v22, v21, v16
and.16b  v23, v19, v16
mul.8h   v23, v23, v21
and.16b  v24, v20, v16
mla.8h   v23, v24, v22
add.8h   v23, v23, v17
```

The loop uses two 128-bit input loads, two independent multiply/accumulate chains, exact shift-and-add rounding, `sri.8h` packing and one vector store. The observed 29-instruction loop covers four pixels. The Windows build uses `vpmullw`, `vpaddw` and packed shifts. The [regression program](regress.c) exercises 980 blend configurations including aliasing, unaligned vector addresses, extreme alpha values and tails.

### Byte extraction and membership tests

The [late IR pass](../../src/ir/prepare_codegen.cpp) narrows a packed word extraction only when every consumer masks away the upper bits. This covers the separate payload and continuation masks of variable-length encodings. ARM64 now uses `ldrb`, `and #127`, a variable left shift, `orr` and `tbnz #7`. The higher-bit negative test in the regression program checks that an additional wider use blocks narrowing. Windows also gains this optimization in decimal parsing and gzip.

For two short-circuit predicates with a shared success destination, the pass evaluates the supported integer expressions on all 256 possible input bytes. It pools a one-byte-per-entry membership table. This replaces a range check, a clamped variable shift into a 64-bit bitset and a second branch. The transformed path keeps quote handling, escapes and offset stores intact. The table costs 256 bytes before pooling and requires a dependent load. The change is a speed tradeoff at `-O3`.

## Fluid dynamics

[Fluid](fluid.c) performs eight steps on a 16 × 16 channel with nine single-precision populations per cell. It uses a two-relaxation-time lattice Boltzmann collision operator (D2Q9 TRT), periodic streamwise boundaries and halfway bounce-back walls. Even and odd components of opposite directions relax at 1.25 and 8/9 respectively. Their parameter product `(1/1.25 - 0.5) * (9/8 - 0.5)` is 3/16. The solver pushes populations to the next grid. The [independent reference](fixtures.py) instead pulls populations after double-precision collision. It checks all 2,304 final values within 1e-6 absolute error and total mass within 0.001 of 256.

This is a low-Mach, single-phase channel-flow kernel with 2,048 cell updates per call. It exercises arithmetic, division, stencil access and boundary handling. It does not model a free surface, turbulence at production scale, or large-grid memory bandwidth. For background see [D2Q9 bounce-back boundaries](https://arxiv.org/abs/1912.10938) and [recent research comparing TRT and its regularized variants](https://arxiv.org/abs/2602.06686). The implementation here uses standard TRT.

## Why shorter instruction traces can take longer

For an individual Apple sample the accounting identity is

```text
CPU ns/task = instructions/task × cycles/instruction ÷ cycles/CPU ns
```

The ratios in the CSV are medians of their own samples. Their product need not exactly reproduce a median time. A branch miss can consume cycles on discarded work. A cache miss or a chain of dependent operations can leave execution units waiting. Many independent instructions can overlap. A shift to efficiency cores can change both the number of cycles per instruction and the effective cycle rate. [Apple's CPU bottleneck guide](https://developer.apple.com/documentation/xcode/addressing-cpu-bottlenecks) explains the additional events needed to distinguish these causes.

### What the Apple counters show

The varint loop gives a direct example. FTFTLC retired **80,833 instructions** against Clang's **103,742**. The respective cycle counts were **13,646 and 13,388**. FTFTLC used about **0.169 cycles per instruction** and Clang used **0.129**. The extra cost per instruction offset the smaller count, even with similar effective cycle rates (3.32 and 3.26 cycles per CPU ns). The median times were 4.150 and 4.095 µs. A 1.3% difference is small relative to the variation on this busy machine.

Disassembly shows Clang still loading a word and extracting the byte with a variable right shift. Its terminal-byte branch is `tbz` to the store path. FTFTLC uses `ldrb` and `tbnz` to continue a value, then jumps back after resetting the state for a new value. The next payload shift depends on the preceding continuation and the accumulator depends on the prior OR. Removing extraction instructions shortens the trace but leaves those dependencies. This is a plausible explanation for the small time gap. The counters establish the CPI difference, without resolving the precise stall source.

The JSON result shows the same effect within FTFTLC. The table removed 16.0% of instructions while cutting CPU time by 8.0%. The median CPI rose from 0.240 to 0.265. Composite improved both instruction count and CPI in the initial run. The new fluid test remains an opportunity on Apple, where FTFTLC used 415,432 instructions and 20.34 µs against GCC's 337,125 and 16.74 µs. The Ryzen result went the other way, at 18.60 µs for FTFTLC and 19.26 µs for GCC.

### Evidence from unchanged binaries

* **Core placement on the Mac.** In the first four FTFTLC FIR samples, roughly 97% of instructions retired on performance cores, at about 3.1 cycles per CPU ns and 1.8 µs per task. Several later samples had zero instructions on performance cores, around 1.7–1.8 cycles per CPU ns and 6.7–7.0 µs per task. Instruction count barely moved. One 2 CPU-second sample took over 160 seconds of wall time. The median of that run falls between two very different operating conditions. The [repeat](results/apple-recheck.json) is reported separately.
* **Branch layout on Ryzen.** In the JSON scan FTFTLC loads the current byte, tests escape and quote states, then indexes the membership table outside strings. GCC still extracts bytes from words but branches around work for escaped bytes and duplicates the next iteration on several paths. It uses a register bit test for part of its punctuation set. GCC took 7.13 µs for 266,234 instructions, ahead of FTFTLC's 8.16 µs for 180,028 instructions. A dependent lookup and a different pattern of branches are plausible contributors.
* **Input sensitivity.** The [order probe](order.py) shuffles and groups the same strings in a valid JSON array. FTFTLC changed from 8.51 µs to 6.08 µs with approximately 169,950 instructions in both cases. GCC took 5.93 and 6.05 µs. With varints, grouping by encoded length did not produce a similar gain for FTFTLC. This experiment supports sensitivity to execution order. It cannot attribute a precise penalty to branch misses. It uses one run per ordering and does not isolate drift between them. [Probe measurements](results/order.json) · [Probe counts](results/order-counts.json)
* **Data dependencies on Ryzen.** For heapsort, FTFTLC selects the index of the larger child with `cmova`, then reloads the value using that index. GCC branches and carries the selected value forward in a register. The reload depends on the comparison and feeds the next tree step. FTFTLC's shorter trace took 15.56 µs against GCC's 4.79 µs on this repeated input. This makes the selected-value reload worth investigating in a future pass. Neither system collected branch-miss, cache-miss or execution-port events.

### Reproduce and inspect

[Build and measurement commands](reproduce.md) · [Report generator](report.py) · [Measurement controller](run.py) · [Original experiment and earlier platforms](../README.md)

All ten tests were rerun on the two native machines only. Historical embedded and legacy x86 results remain in their original reports. Compare the new fork against the prior build in this run to avoid mixing protocols.
