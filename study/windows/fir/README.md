# FIR and varint decoding on Windows x64

[All 15 results](results.md) · [CPU time and instructions](comparison.svg) · [CSV](windows.csv) · [Disassembly](loops.asm) · [Earlier native comparison](../../cpu/results.md)

On the Ryzen 9 9950X3D, locked FTFTLC recorded lower median process CPU time than all three other compilers in **15 of 15** cases. It led on estimated instructions in **13 of 15**. Clang led FIR on instruction count and GCC led fluid dynamics. Histogram had the narrowest CPU margin at 0.98% versus Clang.

| Workload | Locked FTFTLC | Native Clang | CPU reduction | Locked instructions | Clang instructions |
|---|---:|---:|---:|---:|---:|
| FIR | 0.9676 µs | 1.2140 µs | 20.3% | 12,830 | 9,513 |
| Varints | 1.4839 µs | 1.8681 µs | 20.6% | 49,756 | 72,747 |

Plain FTFTLC also beat native Clang on both tasks, taking 0.9685 µs for FIR and 1.4709 µs for varints. The locked ten-kernel worker stayed at 91,648 bytes. The plain worker grew by 1,024 bytes to 92,672 bytes because it includes both vector widths.

In the [two-worker controls](results.md#same-session-controls), the new locked build reduced CPU time by 26.57% for FIR and 30.33% for varints compared with the previous locked worker. Estimated instructions fell from 20,838 to 12,830 for FIR and from 70,060 to 49,756 for varints across the two standard studies.

## FIR scheduling

The [unchanged filter](../../../benchmarks/suite/kernels.c) produces 4,080 unsigned 32-bit outputs with 16 runtime coefficients. Each output sums 16 low-word products, adds 128 and shifts right by eight. The compiler recognizes sliding windows with 2–16 taps. It makes no assumption about coefficient symmetry, sample range or alignment beyond what the scalar loads require.

| Main loop | Outputs per trip | Instructions in loop | Code bytes | Vector multiplies per 32 outputs |
|---|---:|---:|---:|---:|
| Previous locked FTFTLC | 32 | 155 | 882 | 64 |
| Locked FTFTLC | 32 | 92 | 679 | 32 |
| Native Clang | 16 | 37 | 295 | 32 |

The [loop excerpts](loops.asm) start at the backedge target and include the branch back to it. Setup and cleanup add work to the per-call totals.

* The old loop issued four YMM multiplies per tap. The [new emitter](../../../src/arch/x64/codegen.cpp) broadcasts one coefficient into ZMM26, multiplies two 64-byte windows with memory-source `vpmulld`, and distributes the products over four independent sums for each half in ZMM16–23. A tree of `vpaddd` instructions combines them before the bias, logical shift and two stores. Reassociation preserves addition modulo 2³².
* Clang hoists broadcasts and uses one ZMM output vector per iteration. It executes fewer instructions. FTFTLC pays for broadcasts inside the loop and 16 scalar outputs at the end of this input. The two independent output vectors and shorter addition chains offer more work that can execute concurrently. Timing and software instruction counts alone cannot isolate which scheduling difference matters most.
* The [range checks](../../../src/arch/x64/fir.h) cover the full input including the final tap, index wraparound and overlap with either source. Unsafe ranges and remainders retain the original scalar loop. The ZMM path uses the existing conservative feature gate, including OS vector-state support and VNNI, and requires a free high register bank. The AVX2 path remains available. A compatible locked build folds the feature test at compile time. Plain `-O3` can choose the same code at runtime.

## Varint exits

The [decoder](../../../benchmarks/extended/operations.c) consumes 7,264 bytes for 3,072 values. Its generator cycles through eight bit widths. The first byte terminates 1,158 values. A one-byte value previously required a copy, mask, speculative next position and jump to a shared store. The new Windows path uses the [split exits](../../../src/arch/base128.h) also used on Cortex-A76.

```asm
movzbl  (%rdi,%r9), %ecx
testb   $-0x80, %cl
je      one_byte
# Only a continuation needs the payload mask and another load.
andl    $0x7f, %ecx
```

Each of the five exits stores the completed value, advances the cursor by a constant and tests the loop bound. The fast region grows from 184 to 222 bytes. No subsequent byte is read across an output store. Short tails and a fifth continuation restart in the original recurrence. Clang unrolls four input bytes, using `bextr` and variable `shlx` shifts to carry the current decode state across the group.

With four workers, the same values shuffled once took 1.3465 µs for locked FTFTLC and 1.7345 µs for Clang. Grouped by encoded length, they took 1.5541 and 1.8059 µs respectively. Both tests repeat a fixed sequence after warmup. Fresh, unpredictable messages can behave differently. Compare compilers within an input because the original run had a different number of workers.

## Measurement and checks

We ran [2eae0c1](https://github.com/mitgor/ftftlc/commit/2eae0c18b4c9) on Windows 11 with an AMD Ryzen 9 9950X3D. The [runner](../../cpu/run_native.py) starts five workers together per workload and rotates launch order. It times the default and locked builds of the same FTFTLC compiler alongside FTLC 0.6.2, Clang 23.1.8 and GCC 16.2.0. All three comparison builds use `-O3 -march=native`. All source, input and reference hashes match the [previous study](../../cpu/raw/windows.json).

Each worker warms up for three seconds of process CPU time and collects ten samples of at least two CPU seconds each. We divide kernel plus user time from `GetProcessTimes` by completed calls in each sample and report the median. The [CSV](windows.csv) includes elapsed time, median absolute deviation and Windows process cycle units. These units can differ from physical cycles. Other workers can affect frequency, cache pressure and scheduling. Small differences in medians can change sign between runs.

The [separate count pass](../../cpu/count_windows.py) checks the exact timed executables and every output under DynamoRIO with trace formation disabled. Each estimate is the median of three differences in whole-process instructions for 288 and 32 calls, divided by 256. Short workloads are sensitive to harness noise. These are software counts, distinct from hardware retirement counters.

### Reproduce

Follow the [Windows setup](../../cpu/README.md#reproduce-the-comparison). Keep a copy of the compiler built from [the previous revision](https://github.com/mitgor/ftftlc/commit/07f407598e6a) as `before.exe` at the repository root for the controls.

```powershell
python study/cpu/check.py
python study/windows/check_bytes.py
python study/cpu/run_native.py --smoke
python study/cpu/run_native.py
python study/cpu/count_windows.py
python study/windows/fir/control.py
```

[Guard-page tests](bounds.c) cover five tap counts, wrapping products, shifts from zero to 31, all 32-output remainders, mixed and fixed varint lengths and truncated inputs. [The existing checks](../verify.c) include overlapping buffers.

Fresh measurements land in `build/cpu`. [The controls](control.py) verify the previous worker hash and reuse the freshly timed workers for the other builds. They reuse the [order diagnostic](../../../benchmarks/native10/order.py) without changing the standard fixtures. Run `python study/windows/fir/report.py` from the repository root to verify the archived measurements and derived files. Add `--write` to regenerate the tables, CSV and chart.
