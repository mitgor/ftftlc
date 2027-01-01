# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.3.0](https://github.com/mitgor/ftftlc/releases/tag/v0.3.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `2039588` had the lowest median CPU time on all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup was **1.84×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload.

In the [paired comparison](study/rpi5/results/latest/summary.md#effect-of-the-cortex-a76-optimizations) against `cab48ef`, median CPU time fell by 1.01% for histogram and 0.23% for full-size SAD. It rose by 0.17% for lookup and 0.64% for full-size Q8 dot. [Q8 checks on each core](study/rpi5/results/latest/summary.md#q8-on-individual-cores) showed fewer cycles at 16, 17 and 33 blocks on all four cores. The [length sweep](study/rpi5/results/latest/summary.md#effect-of-block-count) found the largest Q8 improvement at eight blocks (18.5%) and the largest slowdown at 29 blocks (4.6%). The [Cortex-A76 guide](study/rpi5/README.md#q8-boundaries-and-sad-tails) describes the tradeoffs.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 after 0.3.0

In the [latest standard run](benchmarks/apple/q8-eight/results.md), FTFTLC recorded lower median process CPU time, cycles and retired instructions than FTLC, Apple Clang and GCC on **all 15 workloads**. Performance cores retired 99.95% of the instructions in the selected samples. The [Q8 assembly study](benchmarks/apple/q8-eight/README.md) compares this build with [main at 00c2a23](https://github.com/mitgor/ftftlc/commit/00c2a2307395be53d546f62d13b524c7297ffc10).

| Q8 blocks | FTFTLC ns | Prior FTFTLC ns | Apple Clang ns | GCC ns |
|---|---:|---:|---:|---:|
| 8 | **4.213** | 4.438 | 4.309 | 4.402 |
| 31 | 16.230 | **16.114** | 16.312 | 16.481 |
| 256 (standard) | 101.70 | **101.60** | 107.66 | 106.55 |

At **eight blocks**, [paired loads at fixed offsets](benchmarks/apple/q8-eight/README.md#fixed-offset-loads) cut the median from 12.05 to 11.42 cycles. FTFTLC used 2.23% less CPU time than Clang and 4.29% less than GCC. At 31 blocks it still beat both, though CPU time rose 0.72% against the prior build. The [256-block loop](benchmarks/apple/q8-eight/README.md#longer-inputs) kept the same instructions and used 5.53% less CPU time than Clang and 4.56% less than GCC.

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

On the Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and estimated instruction count on **15 of 15 inputs** at plain `-O3` against FTLC, Clang and GCC. Block SAD was effectively tied with FTLC at 47.52 versus 47.72 ns. Build from source for these [Windows optimizations](study/windows/packed.md).

Times below come from the four-compiler run. Percentages come from a [separate comparison with PR #15](study/windows/results/summary.md#windows-byte-loops-before-and-after) on the same fixtures.

* **Q8** took 53.78 ns per 256 blocks. Keeping the signed correction constants and lane order in registers reduced CPU time by 8.82% and estimated instructions by 6.58%.
* **Sobel** took 0.2004 µs for both gradients of a 64 × 64 image. Starting the widening loads together and addressing the interleave table directly reduced CPU time by 5.22% and estimated instructions by 4.33%.
* **NGINX escaping** took 0.3888 µs per 8 KiB. Reusing the byte selectors and finishing complete vectors without a scalar tail reduced CPU time by 22.46% and estimated instructions by 28.06%. The constant table shrank from 1,024 to 448 bytes.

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
| Heapsort | **4.604** | 15.676 | 11.074 | 4.817 |
| FIR | **1.293** | 8.964 | 6.336 | 11.051 |
| Fluid | **13.423** | 18.571 | 20.676 | 19.199 |
| JSON scan | **3.012** | 9.675 | 7.264 | 7.068 |
| Lookup | **1.999** | 2.588 | 2.356 | 2.528 |
| Decimal | **1.900** | 6.234 | 4.962 | 5.687 |
| Histogram | **2.220** | 3.052 | 2.583 | 2.580 |
| Gzip | **70.481** | 130.208 | 119.617 | 106.377 |
| Composite | **0.681** | 3.871 | 1.469 | 3.686 |
| Varints | **2.113** | 4.073 | 3.303 | 5.142 |
| Q8 dot | **0.0538** | 0.2403 | 0.4891 | 0.3444 |
| Sobel | **0.2004** | 2.9660 | 2.9706 | 3.0935 |
| Block SAD | **0.0475** | 0.0477 | 0.4404 | 0.0949 |
| NGINX hash | **1.0950** | 2.9879 | 2.6329 | 2.7298 |
| NGINX escape | **0.3888** | 2.7112 | 2.8021 | 3.2097 |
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
