# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.1](https://github.com/mitgor/ftftlc/releases/tag/v0.1.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple Silicon compute benchmarks

On the Apple M4 Max the final build used **17.4% less CPU time on Q8** and **21.7% less on SAD** than the faster of Apple Clang 21 and GCC 16.2. Against the previous FTFTLC build measured alongside it, the savings were 2.6% and 25.1%. These are medians in µs per call at `-O3` on resident inputs.

| Workload | FTFTLC | Prior FTFTLC | Clang | GCC | Time saved vs faster of Clang and GCC |
|---|---:|---:|---:|---:|---:|
| llama.cpp Q8 | 0.3333 | 0.3422 | 0.5269 | 0.4035 | 17.4% |
| OpenCV Sobel | 3.9393 | 3.9368 | 12.9839 | 12.8874 | 69.4% |
| FFmpeg block SAD | 0.3059 | 0.4084 | 0.6633 | 0.3906 | 21.7% |
| NGINX hash | 7.5523 | 7.5857 | 12.8149 | 12.9110 | 41.1% |
| NGINX escape | 14.6251 | 14.7253 | 14.8341 | 17.4866 | 1.4% |

NGINX escaping was effectively tied with Clang. The 1.4% difference was smaller than the 4.8% median absolute deviation for FTFTLC.

The Mac was heavily loaded. Q8 ran entirely on efficiency cores and SAD ran mostly on them. The [earlier paired-store trial](benchmarks/compute/results/paired.md) on predominantly performance cores showed a smaller Q8 lead. See the [assembly analysis](benchmarks/compute/blocks.md) and [full timing, variability and core placement](benchmarks/compute/results/blocks.md) before comparing different runs.

The ARM64 backend now emits NEON `SDOT` and `UDOT` for eligible byte reductions. [Apple and Linux target notes](benchmarks/compute/README.md#apple-silicon-and-linux) explain the defaults and Linux capability check.

## Earlier ten-workload results on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple assembly](study/apple_probe/README.md) · [Windows assembly](study/windows/README.md) · [Reproduce the measurements](study/windows/README.md#reproduce)

On the Apple M4 Max, FTFTLC recorded the **lowest median process CPU time, cycle count and retired instruction count on all ten original tasks**. Lookup took **2.979 µs** per 2,048 queries, 9.6% less CPU time than Apple Clang. Decimal conversion took **2.322 µs** per 2,048 values, 52.2% less than upstream FTLC and 60.9% less than Clang. The [ARM64 study](study/apple_probe/README.md) compares the previous compiler on the same machine and tests two other table occupancies. FTFTLC used 2.93% more CPU time than Clang at 25% occupancy and 33.85% less at 87.5%. The standard heapsort instruction count was within 0.13% of Clang’s.

On the Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time on **all ten original workloads** and the lowest estimated instruction count on **nine**. Clang used fewer instructions on lookup. These results apply to the repeated inputs and compiler defaults tested here.

* **Histogram** took 2.224 µs, 13.7% less CPU time than GCC and 13.8% less than Clang. The x64 loop loads four bytes directly and keeps their counter updates in order.
* **Gzip** took 70.488 µs, 33.8% less than GCC and 41.1% less than Clang. Processing eight checksum bytes together reduces serial lookups. The complete worker grew by 9.5 KiB.
* **Heapsort** took 4.582 µs for the standard 1,024 elements. At 4,096 elements the additional test took 45.212 µs, 16.3% less than Clang and 61.1% less than GCC. The compiler changes its child selection strategy as the heap shrinks. [All sizes and instruction counts](study/windows/results/summary.md#additional-windows-inputs) show how the gap changes with the input.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and ran concurrently. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **10.240** | 11.033 | 12.777 | 13.126 |
| FIR | **1.798** | 11.582 | 2.229 | 9.251 |
| Fluid | **13.181** | 19.499 | 16.570 | 16.449 |
| JSON scan | **3.668** | 12.612 | 12.144 | 14.649 |
| Lookup | **2.979** | 3.487 | 3.297 | 4.064 |
| Decimal | **2.322** | 4.858 | 5.945 | 6.457 |
| Histogram | **3.805** | 4.571 | 4.227 | 4.354 |
| Gzip | **59.411** | 172.888 | 153.126 | 142.701 |
| Composite | **0.926** | 3.724 | 1.214 | 3.712 |
| Varints | **3.378** | 5.663 | 4.005 | 4.599 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.582** | 15.632 | 11.074 | 4.819 |
| FIR | **1.289** | 8.946 | 6.304 | 11.020 |
| Fluid | **13.410** | 18.563 | 20.596 | 19.101 |
| JSON scan | **3.002** | 9.686 | 7.278 | 7.037 |
| Lookup | **2.049** | 2.575 | 2.351 | 2.521 |
| Decimal | **2.948** | 6.191 | 4.933 | 5.642 |
| Histogram | **2.224** | 3.064 | 2.580 | 2.578 |
| Gzip | **70.488** | 130.285 | 119.675 | 106.462 |
| Composite | **0.683** | 3.868 | 1.466 | 3.685 |
| Varints | **2.118** | 4.065 | 3.296 | 5.129 |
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

[Release 0.1](https://github.com/mitgor/ftftlc/releases/tag/v0.1.0) includes both tools for all four hosts. Its [measurements](https://github.com/mitgor/ftftlc/blob/v0.1.0/study/windows/results/summary.md) predate the latest Windows and Apple Silicon optimizations. Build from this checkout for the results above.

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
