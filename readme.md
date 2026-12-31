# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.2](https://github.com/mitgor/ftftlc/releases/tag/v0.2.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Latest M4 Max performance-core run

FTFTLC led Apple Clang 21 and GCC 16.2 in median process CPU time, cycles and retired instructions on [all 15 workloads](benchmarks/apple/sobel/results.md) at `-O3`. Each selected batch retired at least 99% of its instructions on performance cores. macOS controlled placement.

The [OpenCV Sobel study](benchmarks/apple/sobel/README.md) measured **670.92 ns per image** against 678.18 ns for the previous FTFTLC in the same run. Moving the NEON multiplier outside the row loop, sharing the input end address and reordering the vertical subtraction saved 185 instructions and 1.11% of cycles per image. The CPU-time saving rose from 83.47% to 83.65% against Clang and from 83.12% to 83.30% against GCC. All ten paired samples favored the new build.

The cross-platform comparison below uses the earlier Apple run. System load varied between runs, so use the paired controls to compare compiler changes.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_packed/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On an Apple M4 Max, FTFTLC recorded the lowest median process CPU time, cycle count and retired instruction count on **15 of 15 workloads** against FTLC, Apple Clang and GNU GCC at `-O3`. The [five-way study](study/apple_packed/results.md) includes a separate PR #8 control, all measured batches, and results including core migrations.

* **Sobel** took 0.6015 µs for both gradients of a 64 × 64 image, down 10.9% from PR #8. Fused halfword multiply-accumulates and one overlap check for three neighboring rows reduced the instruction count by 12.7%.
* **NGINX escaping** took 1.8248 µs per 8 KiB, down 16.8%. Two unaligned word loads supply eight table indices. The compiler adds packed lengths directly when it can rule out a carry.
* **Q8** took 0.1145 µs per 256 blocks versus 0.1174 µs for Clang and 0.1171 µs for GCC. The 0.29% increase from PR #8 was within timing variation. In the separate [short-loop test](study/apple_packed/results.md#short-dot-product-regression-test) covering lengths 1 through 15, CPU time fell 14.1%.

See the [SAD load scheduling study](benchmarks/apple/sad/README.md), [earlier header hash study](benchmarks/apple/hash/README.md), [Q8 store scheduling](benchmarks/apple/q8/README.md), [URI escape study](benchmarks/apple/README.md) and [ARM64 target settings](benchmarks/compute/README.md#apple-silicon-and-linux).

### Windows x64

On the Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time on **15 of 15 workloads** and the lowest estimated instruction count on **15 of 15** at plain `-O3` against FTLC, Clang and GCC. Block SAD was effectively tied with FTLC at 47.7 ns. The ten-task FTFTLC executable is byte-identical to 0.2.

These times come from the four-compiler run. The percentages compare FTFTLC directly with the [PR #9 build in a separate run](study/windows/results/summary.md#windows-byte-loops-before-and-after).

* **Q8** took 0.1016 µs per 256 blocks. The AVX-VNNI path reduced CPU time by 24.4% and instructions by 34.1%.
* **Sobel** took 0.2941 µs for both gradients of a 64 × 64 image. Processing 32 pixels at once reduced CPU time by 16.5%.
* **NGINX escaping** took 1.5488 µs per 8 KiB. Pairing output lengths reduced CPU time by 4.9% in the first comparison and 5.1% on repeat.

FTFTLC and FTLC require AVX2 and BMI2 on x64. FTFTLC checks for AVX-VNNI at startup when needed. The [Q8 comparison](study/windows/results/summary.md#windows-q8-instruction-sets) enabled AVX-VNNI for Clang and GCC and timed the same FTFTLC worker alongside its AVX2 fallback. See the [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) and [x64 assembly study](study/windows/packed.md) for instruction selection and tradeoffs.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [final Apple rebuild](study/apple_packed/rebuild.json) verified the hashes of all three timed FTFTLC executables.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.180** | 12.048 | 13.918 | 14.391 |
| FIR | **1.704** | 10.775 | 2.132 | 8.801 |
| Fluid | **13.201** | 19.686 | 16.700 | 16.536 |
| JSON scan | **4.030** | 14.350 | 13.857 | 16.569 |
| Lookup | **3.636** | 4.381 | 4.154 | 5.085 |
| Decimal | **2.692** | 5.641 | 6.940 | 7.549 |
| Histogram | **3.272** | 3.932 | 3.631 | 3.716 |
| Gzip | **62.161** | 183.861 | 161.679 | 150.797 |
| Composite | **0.925** | 3.629 | 1.215 | 3.576 |
| Varints | **3.541** | 5.971 | 4.127 | 4.782 |
| Q8 dot | **0.1145** | 0.5190 | 0.1174 | 0.1171 |
| Sobel | **0.6015** | 3.8442 | 3.6137 | 3.5389 |
| Block SAD | **0.1129** | 0.1723 | 0.2583 | 0.1308 |
| NGINX hash | **1.5857** | 3.9796 | 3.4566 | 3.7414 |
| NGINX escape | **1.8248** | 4.3460 | 4.7166 | 5.0268 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.601** | 15.619 | 11.063 | 4.810 |
| FIR | **1.294** | 8.971 | 6.311 | 11.029 |
| Fluid | **13.447** | 18.547 | 20.704 | 19.193 |
| JSON scan | **3.013** | 9.687 | 7.283 | 7.072 |
| Lookup | **1.995** | 2.581 | 2.353 | 2.525 |
| Decimal | **1.904** | 6.248 | 4.971 | 5.697 |
| Histogram | **2.221** | 3.071 | 2.588 | 2.587 |
| Gzip | **70.557** | 130.324 | 119.422 | 106.109 |
| Composite | **0.683** | 3.868 | 1.467 | 3.700 |
| Varints | **2.106** | 4.078 | 3.311 | 5.140 |
| Q8 dot | **0.1016** | 0.2356 | 0.4807 | 0.3390 |
| Sobel | **0.2941** | 2.8998 | 2.9131 | 3.0308 |
| Block SAD | **0.0477** | 0.0477 | 0.4279 | 0.0950 |
| NGINX hash | **1.0880** | 2.9846 | 2.6322 | 2.7233 |
| NGINX escape | **1.5488** | 2.6657 | 2.7702 | 3.1589 |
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

The [extended benchmark](benchmarks/extended/README.md) adds pixel compositing, JSON structure scanning, varint decoding and key-value lookups. The four additions run across the same eleven targets. Server timings use a second pass with rotating compiler order because the host was busy. The [timing data](benchmarks/extended/results/timings.csv) retain both runs.

![CPU microseconds per task for the four new workloads on Apple M4 Max](benchmarks/extended/results/cpu.svg)

## ESP32 LX6 and ESP32-S3 LX7

On each Xtensa target, the new fast profile uses **193,824 instructions for FIR** and **86,317 for histogram**, down 56.02% and 32.20% from the previous build. FTFTLC led the five original workloads by instruction count. GCC led the four new ones. The [assembly study](study/lx_words/README.md) explains the hardware loops, register use, code sizes and limits of the estimated cycles.

## ESP32-C3 instruction counts

The [RV32IMC study](study/c3_words/README.md) compares all five workloads at `-O3`. FTFTLC executed **195,868 instructions for FIR** and **106,790 for histogram**, down 35.13% and 10.32% from the previous build. All nine workloads used fewer instructions than the FTLC exporter baseline, Clang and GCC. The study also reports linked sizes and modeled cycles. Physical C3 timing remains unmeasured.

## Earlier cross-platform gzip instruction counts

This separate [phase-by-phase benchmark](benchmarks/results/instructions.csv) measures encoding and decoding in distinct batches on Apple Silicon. It predates the new Apple CRC and inlining changes. For current native figures, see the [ten-task report](study/windows/results/summary.md#dynamic-instructions). Each number covers **four encodes and four decodes** with the same unchanged [IR960 gzip codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). All compilers use `-O3`. Lower is better. Compare compilers within a row. Different architectures perform different amounts of work per instruction.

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

[Release 0.2](https://github.com/mitgor/ftftlc/releases/tag/v0.2.0) includes the native compiler and ILP32 exporter for all four hosts. Verify your download against `SHA256SUMS`. Both tools report the upstream-based version `0.5.9-ftftlc.2`.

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
