# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.2](https://github.com/mitgor/ftftlc/releases/tag/v0.2.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Latest M4 Max performance-core run

FTFTLC used less median process CPU time than Apple Clang 21 and GCC 16.2 on [all 15 workloads](benchmarks/apple/sad/results.md) at `-O3`. Each timed batch included in the comparison retired at least 99% of its instructions on performance cores. macOS controlled placement.

The [FFmpeg SAD study](benchmarks/apple/sad/README.md) measured **115.09 ns per 32 blocks**, down from 115.86 ns. Loading two pairs per plane in each 64-byte region and reversing the pair order on the second plane saved 0.9% in cycles with the same loop instruction count. The CPU-time lead rose from 56.0% to 56.3% over Clang and from 12.9% to 13.5% over GCC.

In the previous run for [NGINX header hashing](benchmarks/apple/hash/README.md), FTFTLC took **1.4878 µs per 512 names**, down 15.5% from the prior four-byte loop at 1.7614 µs. The lead grew from 45.1% to 53.7% against Clang and from 49.3% to 57.1% against GCC. The new loop reads four bytes with one load and finishes longer fields with an overlapping word inside the field. It retired 7.5% more instructions and used 14.8% fewer cycles. The cross-platform tables below preserve the earlier build and timing method.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_neon/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On an Apple M4 Max, FTFTLC recorded the **lowest median process CPU time, cycles and retired instructions on all 15 workloads** against FTLC, Apple Clang 21 and GCC 16.2 at `-O3`. All ten intervals per worker are included. The [earlier performance-core study](benchmarks/apple/results.md) used a different selection rule and predates these changes.

* **Sobel** took 0.6867 µs for both gradients of a 64 × 64 image, down 36.3% from the previous FTFTLC. The new NEON loop computes four shared differences for 16 pixels at a time.
* **NGINX hashing** took 1.9079 µs for 512 field names, down 37.2%. The ARM64 backend uses four weighted lookup tables and one multiply-add per four bytes. This increased the size of the C worker.
* **Q8** took 0.1196 µs per 256 blocks versus 0.1222 µs for both Clang and GCC. The 0.49% CPU-time change from the previous FTFTLC is within sample variation. In a separate [alternating test](study/apple_neon/README.md#q8-scheduling), earlier stores reduced cycles in all ten pairs.

The [separate performance-core study](benchmarks/apple/q8/README.md) measured the same Q8 schedule with a different sampling rule. It found a [1.00% CPU-time reduction](benchmarks/apple/q8/results.md#paired-q8-cpu-time-in-ns-per-call) and a [0.79% reduction in a continuous control](benchmarks/apple/q8/results.md#continuous-q8-control). Compare each result with its own control.

See the [assembly and control measurements](study/apple_neon/README.md), [URI escape study](benchmarks/apple/README.md) and [ARM64 target settings](benchmarks/compute/README.md#apple-silicon-and-linux).

### Windows x64

On the Ryzen 9 9950X3D, FTFTLC recorded the **lowest median process CPU time and lowest estimated instruction count on all 15 workloads** at plain `-O3`. Block SAD was within 1% of FTLC. The [x64 assembly study](study/windows/simd.md) covers the compiler changes since PR #7. The ten-task FTFTLC executable is still byte-identical to 0.2.

* **Sobel** took 0.3659 µs for both gradients of a 64 × 64 image. The AVX2 pass reuses four differences across the two outputs.
* **Q8** took 0.1374 µs for 256 blocks. In a separate [comparison with PR #7](study/windows/results/summary.md#windows-byte-loops-before-and-after), CPU time fell 9.6% even though the instruction estimate rose about 21%. The inner loop halved the number of input loads.
* **NGINX escaping** took 1.6379 µs per 8 KiB. The quieter of two comparisons with PR #7 measured a 27.1% reduction in CPU time. Four table lookups select the packed output bytes and lengths. The compiler retains the original loop for overlap and the final bytes.

FTFTLC and FTLC require AVX2 and BMI2 on x64. With [the same features enabled for Clang and GCC](study/windows/results/summary.md#windows-avx2-comparison), FTFTLC used 87.7% less CPU time on Sobel, 30.9% less on Q8 and 41.3% less on escaping than the faster of the two. Block SAD was effectively tied with GCC. These results apply to the resident inputs in the suite.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). The Apple data come from the [ten-task](study/apple_neon/ten.json) and [five-task](study/apple_neon/five.json) reruns on the M4 Max. The [final Apple rebuild](study/apple_neon/rebuild.json) verified the hashes of all three timed FTFTLC executables.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. The five additional Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.825** | 12.704 | 14.634 | 15.109 |
| FIR | **1.903** | 12.067 | 2.370 | 9.721 |
| Fluid | **13.966** | 20.889 | 17.701 | 17.499 |
| JSON scan | **4.190** | 14.443 | 14.015 | 16.832 |
| Lookup | **3.922** | 4.673 | 4.402 | 5.400 |
| Decimal | **2.893** | 6.101 | 7.576 | 8.158 |
| Histogram | **3.589** | 4.252 | 3.937 | 4.024 |
| Gzip | **67.479** | 199.194 | 175.485 | 162.823 |
| Composite | **0.991** | 3.944 | 1.312 | 3.847 |
| Varints | **3.581** | 6.029 | 4.194 | 4.857 |
| Q8 dot | **0.1196** | 0.5404 | 0.1222 | 0.1222 |
| Sobel | **0.6867** | 3.8792 | 3.6827 | 3.6053 |
| Block SAD | **0.1244** | 0.1886 | 0.2813 | 0.1422 |
| NGINX hash | **1.9079** | 4.0958 | 3.5455 | 3.8293 |
| NGINX escape | **2.3009** | 4.5469 | 4.8801 | 5.2431 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.633** | 15.747 | 11.157 | 4.822 |
| FIR | **1.303** | 8.990 | 6.380 | 11.087 |
| Fluid | **13.569** | 18.757 | 20.919 | 19.336 |
| JSON scan | **3.047** | 9.826 | 7.359 | 7.160 |
| Lookup | **2.012** | 2.591 | 2.362 | 2.537 |
| Decimal | **1.910** | 6.304 | 5.007 | 5.746 |
| Histogram | **2.244** | 3.097 | 2.611 | 2.604 |
| Gzip | **71.626** | 132.630 | 121.153 | 108.331 |
| Composite | **0.690** | 3.911 | 1.487 | 3.728 |
| Varints | **2.124** | 4.125 | 3.334 | 5.197 |
| Q8 dot | **0.1374** | 0.2419 | 0.4916 | 0.3486 |
| Sobel | **0.3659** | 3.0061 | 3.0369 | 3.1715 |
| Block SAD | **0.0491** | 0.0494 | 0.4484 | 0.0983 |
| NGINX hash | **1.0982** | 2.9991 | 2.6422 | 2.7471 |
| NGINX escape | **1.6379** | 2.6789 | 2.7959 | 3.1833 |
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
