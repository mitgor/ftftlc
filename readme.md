# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.3.0](https://github.com/mitgor/ftftlc/releases/tag/v0.3.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `c29a8c4` recorded the lowest median CPU time on 15 of 15 workloads at `-O3 -mcpu=cortex-a76`. The geometric mean speedup was **1.81×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload. In a separate [paired comparison](study/rpi5/results/latest/summary.md#effect-of-the-cortex-a76-optimizations) against `3d0c618`, [Cortex-A76 tuning](study/rpi5/README.md#short-inputs-and-cortex-a76-scheduling) reduced median CPU time by 5.6% for lookup, 0.4% for histogram, 0.9% for block SAD and 1.8% for Q8 dot. All seven [previously slower short inputs](study/rpi5/results/latest/summary.md#short-inputs-against-the-pre-regression-build) used fewer cycles than the pre-regression build.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 after 0.3.0

In the [latest standard run](benchmarks/apple/q8-middle/results.md), FTFTLC recorded lower median process CPU time, cycles and retired instructions than FTLC, Apple Clang and GCC on **all 15 workloads**. The [Q8 assembly study](benchmarks/apple/q8-middle/README.md) compares this build with [main after PR #15](https://github.com/mitgor/ftftlc/commit/3d0c618d47437f431a88fa7300d4323a087e67d2).

* At **256 blocks**, FTFTLC measured **99.93 ns**, against 105.44 ns for Clang and 104.34 ns for GCC. Prior FTFTLC took 99.98 ns. The full loop retained the [staggered loads](benchmarks/apple/q8-ahead/README.md) and [16-block entry point](study/apple_compress/README.md#q8).
* At **two blocks**, a direct pair reduced the median from 6.03 to **4.02 cycles**, against 5.03 cycles for both Clang and GCC. One block held at 3.02 cycles. At three blocks, CPU time fell by 10.09% from prior FTFTLC.
* At **31 blocks**, FTFTLC still took 2.15% longer than Clang and 1.40% longer than GCC. The [cleanup measurements](benchmarks/apple/q8-middle/results.md#q8-cleanup-groups) show a 4.67% slowdown at eight blocks versus prior FTFTLC and gains at 12 and 15. All 256 nonempty prefixes passed verification.

The Windows and Apple comparison below uses the separate PR #15 Apple measurements.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_compress/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On the Apple M4 Max, FTFTLC recorded the lowest median process CPU time, cycles and retired instructions on **15 of 15 workloads** against FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2 at `-O3`. The [five-way run](study/apple_compress/results.md) includes the PR #14 build as a control. Other work was running on this Mac, so compare the concurrent builds within this run. The report also includes unfiltered results.

* **NGINX escaping** took 1.0374 µs per 8 KiB versus 1.6619 µs for PR #14. [NEON table lookups](study/apple_compress/README.md#nginx-escaping) reduced CPU time by 37.58%, cycles by 37.59% and retired instructions by 55.91%. The packing table costs 8 KiB.
* **Q8** took 103.67 ns per 256 blocks versus 108.20 ns for Clang and 107.26 ns for GCC. The [new entry point](study/apple_compress/README.md#q8) shortens cleanup for some [other lengths](study/apple_compress/results.md#q8-by-block-count). At 256 blocks PR #14 took 103.50 ns.
* **Sobel** took 0.5643 µs for both gradients of a 64 × 64 image. The [row check](study/apple_compress/README.md#sobel) reduced retired instructions by 0.55%. The 0.26% increase in median CPU time was smaller than the variation between samples.

See the [SAD load scheduling study](benchmarks/apple/sad/README.md), [earlier header hash study](benchmarks/apple/hash/README.md), [Q8 store scheduling](benchmarks/apple/q8/README.md), [URI escape study](benchmarks/apple/README.md) and [ARM64 target settings](benchmarks/compute/README.md#apple-silicon-and-linux).

### Windows x64

On the Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and estimated instruction count on **15 of 15 inputs** at plain `-O3` against FTLC, Clang and GCC. Block SAD was effectively tied with FTLC at 47.57 versus 47.72 ns. Build from source for the [Windows optimizations after 0.3.0](study/windows/packed.md).

Times below come from the four-compiler run. Percentages come from a [separate comparison with 0.3.0](study/windows/results/summary.md#windows-byte-loops-before-and-after) on the same fixtures.

* **Q8** took 58.64 ns per 256 blocks. One permutation orders the eight partial dot products before the final addition. This cut CPU time by 14.14% and estimated instructions by 4.28%.
* **Sobel** took 0.2101 µs for both gradients of a 64 × 64 image. Sharing 32-lane differences and interleaving the gradients before widening cut CPU time by 24.33% and estimated instructions by 30.83%.
* **NGINX escaping** took 0.5032 µs per 8 KiB. A 64-byte lookup and masked stores cut CPU time by 66.65% and estimated instructions by 81.53%.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [final Apple rebuild](study/apple_compress/rebuild.json) verified the hashes of all three timed FTFTLC executables.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.001** | 11.824 | 13.714 | 14.133 |
| FIR | **1.648** | 10.662 | 2.045 | 8.480 |
| Fluid | **12.910** | 19.271 | 16.305 | 16.163 |
| JSON scan | **3.908** | 13.947 | 13.440 | 16.129 |
| Lookup | **3.457** | 4.171 | 3.943 | 4.841 |
| Decimal | **2.300** | 4.811 | 5.950 | 6.451 |
| Histogram | **2.776** | 3.361 | 3.107 | 3.205 |
| Gzip | **60.618** | 178.621 | 157.903 | 146.786 |
| Composite | **0.903** | 3.561 | 1.189 | 3.487 |
| Varints | **3.424** | 5.828 | 4.023 | 4.692 |
| Q8 dot | **0.1037** | 0.4651 | 0.1082 | 0.1073 |
| Sobel | **0.5643** | 3.6139 | 3.4007 | 3.3437 |
| Block SAD | **0.1105** | 0.1689 | 0.2530 | 0.1277 |
| NGINX hash | **1.5704** | 3.9027 | 3.3793 | 3.6611 |
| NGINX escape | **1.0374** | 4.3331 | 4.7493 | 5.0526 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.592** | 15.639 | 11.055 | 4.791 |
| FIR | **1.301** | 9.069 | 6.402 | 11.176 |
| Fluid | **13.394** | 18.535 | 20.671 | 19.199 |
| JSON scan | **3.008** | 9.660 | 7.227 | 7.066 |
| Lookup | **2.005** | 2.598 | 2.356 | 2.527 |
| Decimal | **1.900** | 6.238 | 4.967 | 5.692 |
| Histogram | **2.214** | 3.061 | 2.576 | 2.572 |
| Gzip | **70.540** | 130.840 | 119.793 | 106.786 |
| Composite | **0.695** | 3.925 | 1.479 | 3.771 |
| Varints | **2.110** | 4.066 | 3.308 | 5.148 |
| Q8 dot | **0.0586** | 0.2393 | 0.4871 | 0.3438 |
| Sobel | **0.2101** | 2.9400 | 2.9644 | 3.1139 |
| Block SAD | **0.0476** | 0.0477 | 0.4376 | 0.0945 |
| NGINX hash | **1.0966** | 2.9831 | 2.6263 | 2.7367 |
| NGINX escape | **0.5032** | 2.7139 | 2.8007 | 3.2122 |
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
