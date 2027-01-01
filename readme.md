# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.3.0](https://github.com/mitgor/ftftlc/releases/tag/v0.3.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `5945a47` had the lowest median CPU time on all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup was **1.85×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload.

In the [three-way Q8 comparison](study/rpi5/results/latest/summary.md#q8-at-20-to-30-blocks-and-nearby-lengths), every length from 20 through 30 blocks took fewer cycles than both earlier builds. The reduction ranged from 2.86% to 6.45% against `2d20763` and from 0.55% to 3.54% against `cab48ef`, before the regression. In the [full-size paired comparison](study/rpi5/results/latest/summary.md#effect-of-the-cortex-a76-optimizations), median CPU time fell by 0.68% for Q8 dot and 0.52% for histogram. SAD was flat and lookup took 0.48% longer. The [Cortex-A76 guide](study/rpi5/README.md#q8-at-20-to-30-blocks) describes the short-input tradeoffs.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 after 0.3.0

In the [Q8 remainder study](benchmarks/apple/q8-31/results.md), FTFTLC recorded lower median process CPU time, cycles and retired instructions than FTLC, Apple Clang and GCC on **all 15 workloads**. Performance cores retired 99.988% of the instructions in the selected samples. The [Q8 study](benchmarks/apple/q8-31/README.md) includes ten lengths and a [three-generation comparison](benchmarks/apple/q8-31/results.md#three-ftftlc-generations).

| Q8 blocks | FTFTLC ns | Prior FTFTLC ns | Apple Clang ns | GCC ns |
|---|---:|---:|---:|---:|
| 8 | **4.225** | 4.244 | 4.347 | 4.471 |
| 31 | **15.273** | 15.430 | 15.483 | 15.577 |
| 256 (standard) | 97.59 | **96.46** | 103.35 | 102.08 |

At **31 blocks**, [streaming the longest remainder](benchmarks/apple/q8-31/README.md#the-31-block-path) removed 28 instructions per call. FTFTLC's CPU-time advantage widened from 0.34% to 1.36% over Clang and from 0.94% to 1.95% over GCC. Eight blocks held at 11.43 cycles. The unchanged 256-block loop kept its lead over both compilers. Its median CPU time rose 1.17% against the prior build in this run and fell 0.67% in the [continuous repeat](benchmarks/apple/q8-31/results.md#continuous-q8-control).

The Apple comparison below measures [the integrated build](https://github.com/mitgor/ftftlc/commit/5c5f9e661c66ccddd4cb6c652c719c810c2bc8a9) against PR #18. It includes the Q8 remainder change and the new compositing and lookup schedules.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_groups/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On the M4 Max, FTFTLC recorded the lowest median process CPU time on **15 of 15 workloads**, the fewest cycles on **15 of 15** and the fewest retired instructions on **15 of 15** against FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. The [full run](study/apple_groups/results.md) measured the PR #18 build alongside all four compilers at `-O3`.

* **Alpha compositing** took 0.3629 µs per 2,048 pixels versus 0.3640 µs for PR #18 and 0.9564 µs for Clang. The [paired NEON loads and stores](study/apple_groups/README.md#alpha-compositing) reduced retired instructions by 22.04%. The 0.29% time difference was smaller than the median absolute deviation for either build.
* **Lookup** took 2.5798 µs per 2,048 queries versus 2.9547 µs for PR #18 and 3.3235 µs for Clang. [Grouping eight queries](study/apple_groups/README.md#key-value-lookup) reduced CPU time by 12.69% and cycles by 13.54%.
* **Core placement** varied during the run. The [unfiltered medians](study/apple_groups/results.md#cpu-time-including-all-batches-in-µs) include batches where workers migrated to efficiency cores.

See the [Q8 remainder study](benchmarks/apple/q8-31/README.md), earlier [Q8 results at ten lengths](benchmarks/apple/q8-tail/README.md), [NGINX escaping and Sobel](study/apple_compress/README.md), [SAD scheduling](benchmarks/apple/sad/README.md) and [header hashing](benchmarks/apple/hash/README.md).

### Windows x64

On the Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and estimated instruction count on **15 of 15 workloads** against FTLC 0.5.9, Clang 23.1.8 and GCC 16.2 at plain `-O3`. Block SAD was effectively tied with FTLC at 47.58 versus 47.85 ns. Build from source for the [Windows x64 changes](study/windows/blend.md).

* **Alpha compositing** took 0.2185 µs per 2,048 pixels versus 1.4899 µs for Clang and 3.7589 µs for GCC. The AVX2 loop blends eight pixels in 23 instructions with exact integer rounding.
* **Lookup** took 1.7906 µs per 2,048 queries versus 2.3528 µs for Clang and 2.5328 µs for GCC. Four independent retry offsets shorten the address dependency chain while preserving the exit checks.

In a [separate comparison with PR #17](study/windows/results/summary.md#windows-compositing-and-lookup), CPU time fell by 68.56% for compositing and 10.73% for standard lookup. Estimated instructions fell by 63.73% and 0.96%, respectively. The [earlier byte loop study](study/windows/packed.md) covers Q8, Sobel and NGINX escaping. Their executables are unchanged.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the earlier [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [final Apple rebuild](study/apple_groups/rebuild.json) verified the hashes of all three timed FTFTLC executables.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **8.973** | 9.677 | 11.209 | 11.502 |
| FIR | **1.474** | 9.676 | 1.838 | 7.638 |
| Fluid | **15.011** | 22.433 | 18.960 | 18.779 |
| JSON scan | **3.191** | 11.296 | 10.980 | 12.962 |
| Lookup | **2.580** | 3.504 | 3.324 | 4.064 |
| Decimal | **2.294** | 4.797 | 5.869 | 6.383 |
| Histogram | **2.749** | 3.288 | 3.054 | 3.161 |
| Gzip | **49.738** | 147.268 | 130.252 | 119.884 |
| Composite | **0.363** | 2.877 | 0.956 | 2.813 |
| Varints | **2.891** | 4.830 | 3.331 | 3.751 |
| Q8 dot | **0.0984** | 0.4542 | 0.1027 | 0.1025 |
| Sobel | **0.6891** | 4.4099 | 4.1500 | 4.0778 |
| Block SAD | **0.1393** | 0.2132 | 0.3199 | 0.1618 |
| NGINX hash | **1.9642** | 4.8484 | 4.1953 | 4.5448 |
| NGINX escape | **1.1608** | 4.8571 | 5.2828 | 5.6394 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.592** | 15.674 | 11.048 | 4.800 |
| FIR | **1.292** | 8.972 | 6.313 | 11.037 |
| Fluid | **13.417** | 18.571 | 20.646 | 19.191 |
| JSON scan | **3.009** | 9.682 | 7.265 | 7.054 |
| Lookup | **1.791** | 2.599 | 2.353 | 2.533 |
| Decimal | **1.898** | 6.243 | 4.956 | 5.683 |
| Histogram | **2.213** | 3.055 | 2.577 | 2.574 |
| Gzip | **71.048** | 129.895 | 119.825 | 106.638 |
| Composite | **0.218** | 3.926 | 1.490 | 3.759 |
| Varints | **2.103** | 4.089 | 3.291 | 5.110 |
| Q8 dot | **0.0537** | 0.2395 | 0.4922 | 0.3444 |
| Sobel | **0.2002** | 2.9574 | 2.9779 | 3.1162 |
| Block SAD | **0.0476** | 0.0478 | 0.4294 | 0.0949 |
| NGINX hash | **1.0985** | 2.9904 | 2.6320 | 2.7374 |
| NGINX escape | **0.3870** | 2.7080 | 2.8056 | 3.2046 |
<!-- windows-native -->

[See dynamic instructions on both hosts](study/windows/results/instructions.svg) and [download all measurements](study/windows/results/native.csv), including wall time, variability, scheduling share and Apple performance-core share. Windows cycle units come from the OS. Its instruction counts come from separate DynamoRIO runs. The Mac had substantial concurrent load. See the [additional Windows inputs](study/windows/results/summary.md#additional-windows-inputs) for heap size, key distribution and input order effects.

The [previous native studies](study/cycles/README.md) preserve the earlier compiler comparisons and raw measurements.

## Earlier cross-platform benchmarks

![CPU microseconds per workload for FTFTLC, FTLC, Clang and GCC on Apple Silicon](benchmarks/results/cpu.svg)

On the M4 Max, FTFTLC used **1.360 µs** per FIR block and **2.509 µs** per byte histogram. Clang used **1.635 µs** and **2.771 µs** for the same tasks. The [ARM64 study](study/word_loops/README.md) shows how the compiler reuses input windows, handles overlapping buffers and trades code and stack space for throughput.

[Download the interactive dashboard](https://github.com/mitgor/ftftlc/raw/refs/heads/main/benchmarks/extended/results/dashboard.html) and open it locally to switch between CPU time, elapsed time and instructions. It works offline. [Browse all 396 results](benchmarks/extended/results/suite.csv) or [read the measurements by target](benchmarks/extended/results/summary.md).

Each native workload runs for **at least 23 CPU seconds per compiler**. The first three seconds warm up the worker. The chart reports median CPU time per complete task across ten two-second samples. Thin marks show the middle 50% of those samples. A warm-up gives the CPU time to adjust its clock. Frequency can still change with load and temperature.

In this earlier suite, physical CPU times come from an Apple M4 Max. The other ten configurations use guest instruction counts, with timing fields left empty. All nine workloads use the same inputs across compilers. The [methodology](benchmarks/README.md) explains the correctness checks and how to reproduce a run.

### Consumer and server workloads

The chart below shows the four [consumer and server workloads](benchmarks/extended/README.md) from the current [15-task run](study/apple_groups/results.md) on the M4 Max. The earlier eleven-target study used a separate worker and rotated the server tests. Its [original chart](benchmarks/extended/results/cpu.svg) and [timing data](benchmarks/extended/results/timings.csv) remain available.

![CPU microseconds per task for four workloads on Apple M4 Max](study/apple_groups/cpu.svg)

## ESP32 LX6 and ESP32-S3 LX7

On each Xtensa target, the new fast profile uses **193,824 instructions for FIR** and **86,317 for histogram**, down 56.02% and 32.20% from the previous build. FTFTLC led the five original workloads by instruction count. GCC led the four new ones. The [assembly study](study/lx_words/README.md) explains the hardware loops, register use, code sizes and limits of the estimated cycles.

## ESP32-C3 instruction counts

The [RV32IMC study](study/c3_words/README.md) compares all five workloads at `-O3`. FTFTLC executed **195,868 instructions for FIR** and **106,790 for histogram**, down 35.13% and 10.32% from the previous build. All nine workloads used fewer instructions than the FTLC exporter baseline, Clang and GCC. The study also reports linked sizes and modeled cycles. Physical C3 timing remains unmeasured.

## Earlier cross-platform gzip instruction counts

This separate [phase-by-phase benchmark](benchmarks/results/instructions.csv) measures encoding and decoding in distinct batches on Apple Silicon. It predates the new Apple CRC and inlining changes. For current native figures, see the [15-task report](study/windows/results/summary.md#dynamic-instructions). Each number covers **four encodes and four decodes** with the same unchanged [IR960 gzip codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). All compilers use `-O3`. Lower is better. Compare compilers within a row. Different architectures perform different amounts of work per instruction.

<!-- benchmark:start -->
| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 686,184 | 1,541,437 | 1,767,151 | 1,660,262 |
| Intel 80386 | 853,771 | 2,664,073 | 2,825,818 | 2,558,275 |
| Intel 80486 | 853,771 | 2,664,073 | 2,825,818 | 2,592,474 |
| Intel Pentium P5 | 853,771 | 2,664,073 | 2,825,818 | 2,549,294 |
| ESP32 · Xtensa LX6 | 853,946 | 2,657,303 | 2,579,303 | 2,253,962 |
| ESP32-S3 · Xtensa LX7 | 853,946 | 2,657,303 | 2,579,303 | 2,231,382 |
| ESP32-C3 · RV32IMC | 855,220 | 2,290,942 | 2,296,095 | 2,160,090 |
| Nordic nRF51 · Cortex-M0 | 1,218,143 | 3,000,864 | 2,726,155 | 2,783,830 |
| Nordic nRF52 · Cortex-M4 | 878,740 | 2,049,103 | 1,552,542 | 1,871,117 |
| nRF5340 application / nRF54L15 · M33 DSP | 878,740 | 2,044,873 | 1,552,542 | 1,870,406 |
| nRF5340 network · M33 no DSP | 878,740 | 2,020,084 | 1,558,528 | 1,876,392 |
<!-- benchmark:end -->

¹ **FTLC on Apple Silicon** is the unmodified upstream release. **FTLC on IA-32 and MCUs** is an experimental baseline using the FTLC frontend and the same ILP32 exporter and LLVM backend with the added target passes disabled. Upstream FTLC has no direct backend for those ten configurations. The [CSV](benchmarks/results/instructions.csv) calls this baseline `ftlc+exporter`.

Apple counts are rounded medians of hardware instructions retired by a native worker. The other rows count executed guest instructions from QEMU or Unicorn traces. The four 4 KiB inputs cover repeated text, compiler source, a compiler binary and seeded noise. Every build reproduced the reference compressed bytes and decoded the original inputs. These results describe one single-block fixed-Huffman gzip implementation. They do not predict general application speed or elapsed time.

## Build

[Release 0.3.0](https://github.com/mitgor/ftftlc/releases/tag/v0.3.0) includes the native compiler and ILP32 exporter for all four hosts. The macOS and Linux archives also include the Raspberry Pi 5 compiler. See the [release notes](docs/releases/0.3.0.md) for commands and platform requirements. Verify your download against `SHA256SUMS`. The drivers report the upstream-based version `0.5.9-ftftlc.3`.

The build scripts fetch FTLC 0.5.9 if needed and verify the host bootstrap against [checksums.txt](checksums.txt). Use the script for your host from the checkout root. The optional second command compiles your own source.

| Host | Build FTFTLC | Compile a C program |
|---|---|---|
| Apple Silicon macOS | `sh build-macos.sh` | `build/ftftlc -O3 hello.c -o hello` |
| Linux x86-64 or ARM64 | `sh build-linux.sh` | `build/ftftlc -O3 hello.c -o hello` |
| Windows x64 PowerShell | `./build-windows.ps1` | `./build/ftftlc.exe -O3 hello.c -o hello.exe` |

The x64 bootstrap requires AVX2 and BMI2. [Build options and examples](docs/ftftlc.md) cover local bootstrap files and compiling in one command. On macOS and Linux, `sh build.sh` selects the native host automatically and also builds `build/ftftlc-ilp32` for IA-32 and embedded targets. On Windows use `./build-windows.ps1 -ExportILP32` to include the exporter. The exporter supports a restricted freestanding integer subset. Use a matching `llc`, linker and target startup code to produce a binary.

```sh
build/ftftlc-ilp32 -S -O3 --emit-ia32=i486 build/hello.c > build/i486.ll
build/ftftlc-ilp32 -S -O3 --emit-mcu-fast=esp32s3 build/hello.c > build/s3.ll
```

[Build and target options](docs/ftftlc.md) cover all eleven benchmark configurations, smaller profiles and how the exporter works.

## Documentation

| Guide | What it covers |
|---|---|
| [Benchmark protocol](benchmarks/README.md) | Reproduce the original five workloads and verify the charts |
| [Consumer and server study](benchmarks/extended/README.md) | Four additional tasks, workload research and combined results across eleven targets |
| [Native benchmarks](study/windows/README.md) | Apple Silicon and Windows x64, assembly, CPU timing, input sensitivity and fluid dynamics |
| [Apple Silicon lookup and decimal](study/apple_probe/README.md) | ARM64 probe loops, delimiter handling, table occupancy and measured time |
| [Apple Silicon heapsort, JSON and gzip](study/apple_scan/README.md) | ARM64 conditional selects, NEON masks, CRC initialization and a paired timing test |
| [Apple Silicon FIR and histogram](study/word_loops/README.md) | NEON vectorization, independent counters, code size and native timings |
| [Apple Silicon gzip](study/arm64/README.md) | ARM64 instruction selection, packed stores and native timing |
| [80386, 80486 and Pentium](study/x86/README.md) | IA-32 assembly, string operations, pairing and cycle estimates |
| [ESP32 LX6 and ESP32-S3 LX7](study/lx_words/README.md) | Nine workloads, FIR register reuse, histogram updates and cycle estimates |
| [Xtensa gzip profiles](study/lx/README.md) | Xtensa hardware loops, shifts and CRC scheduling |
| [ESP32-C3 FIR and histogram](study/c3_words/README.md) | Five workloads, RV32IMC disassembly, estimated cycles and code size |
| [ESP32-C3 gzip profiles](study/rv32/README.md) | RISC-V compressed instructions, table sizes and linker relaxation |
| [Nordic Bluetooth](study/nordic/README.md) | Cortex-M0, M4 and M33 with and without DSP |
| [Research history](study/README.md) | Earlier experiments and intermediate compiler configurations |

The platform studies retain their original labels and measurements from before the rename. In those reports “FTLC” can mean an earlier experimental build. The comparisons above identify the controls explicitly.

## Origin and license

This independent fork preserves the [upstream license and runtime notices](LICENSE). FTLC and its logo are trademarks of Rysana, Inc. The [IR960](https://github.com/mitgor/ir960) benchmark is fetched from a pinned revision during reproduction. No gzip source changes are required.
