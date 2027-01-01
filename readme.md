# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.4.0](https://github.com/mitgor/ftftlc/releases/tag/v0.4.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `4e449ba` had the lowest median CPU time on all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup was **1.86×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload.

The [paired run](study/rpi5/results/latest/summary.md#effect-of-the-cortex-a76-optimizations) showed 0.85% fewer cycles for lookup and 0.41% fewer for full-size block SAD. On [four-bin inputs](study/rpi5/results/latest/summary.md#four-bin-histogram-and-full-size-sad), histogram fell from 25,353 to 4,269 cycles per call. [Three-block Q8](study/rpi5/results/latest/summary.md#q8-triples-and-other-block-counts) returned from 14 to 13 cycles. The [Cortex-A76 guide](study/rpi5/README.md#four-bin-histograms-and-short-q8) covers the other input sizes and tradeoffs.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 scheduling

[Starting six blocks from the second input early](benchmarks/apple/q8-short-loads/README.md#eight-block-load-order) fixed the previous eight-block CPU-time regression. In [four rounds with rotating worker order](benchmarks/apple/q8-short-loads/results.md#rotating-worker-order), median CPU time fell **0.84%** and cycles fell **0.77%** against prior main. CPU-time savings grew from 2.79% to 3.60% against Clang and from 5.00% to 5.80% against GCC.

| Q8 blocks | FTFTLC ns | Prior FTFTLC ns | Apple Clang ns | GCC ns |
|---|---:|---:|---:|---:|
| 8 | **3.478** | 3.507 | 3.608 | 3.692 |
| 31 | **13.431** | 13.430 | 13.708 | 13.826 |
| 256 (standard) | **115.64** | 115.63 | 121.01 | 120.61 |

The 31- and 256-block paths retained their previous loop instructions. Their CPU times were within 0.02% of prior main in these comparisons. The short rows use 40 samples per compiler. The 256-block row uses ten samples from the [integrated 15-workload run](benchmarks/apple/q8-short-loads/merged/results.md). The [separate Q8 study](benchmarks/apple/q8-short-loads/results.md) isolates the change from the lookup and compositing work.

In the integrated run FTFTLC recorded the lowest median process CPU time, cycles and retired instructions on **all 15 workloads** against FTLC, Apple Clang and GCC. Performance cores retired 99.961% of included instructions.

The [0.4.0 control](study/windows/results/release-macos.json) and [Apple build compared with 0.4.0](https://github.com/mitgor/ftftlc/commit/ebb4856fc572233397c0f1375a5fed0f84f1cc8e) include the same Q8 schedule. The [earlier comparison with PR #18](study/apple_groups/results.md) remains available.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_wide/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On the M4 Max, FTFTLC recorded the lowest median process CPU time on **15 of 15 workloads**, the fewest cycles on **15 of 15** and the fewest retired instructions on **15 of 15** against FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. The [full run](study/apple_wide/results.md) also measured FTFTLC 0.4.0 alongside all four compilers at `-O3`.

* **Lookup** took 3.2339 µs per 2,048 queries versus 3.3931 µs for 0.4.0 and 4.3361 µs for Clang. [Loading keys and values together in groups of 16 queries](study/apple_wide/README.md#key-value-lookup) reduced CPU time by 4.69%, cycles by 4.37% and instructions by 4.10% against 0.4.0. A separate [25%-full table](study/apple_wide/results.md#separate-repeat-and-table-occupancy) took 4.03% more CPU time than 0.4.0.
* **Alpha compositing** took 0.4645 µs per 2,048 pixels on both FTFTLC builds versus 1.2182 µs for Clang. [Streaming NEON loads and stores](study/apple_wide/README.md#alpha-compositing) cut retired instructions by 12.34% with effectively unchanged CPU time.
* **Core placement** varied during the run. The [unfiltered medians](study/apple_wide/results.md#cpu-time-including-all-batches-in-µs) include batches where workers migrated to efficiency cores. Compare timings within this run because CPU frequency and system load differed from earlier studies.

See the [Q8 remainder study](benchmarks/apple/q8-31/README.md), earlier [Q8 results at ten lengths](benchmarks/apple/q8-tail/README.md), [NGINX escaping and Sobel](study/apple_compress/README.md), [SAD scheduling](benchmarks/apple/sad/README.md) and [header hashing](benchmarks/apple/hash/README.md).

### Windows x64

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and estimated instruction count on **15 of 15 workloads** against FTLC 0.5.9, Clang 23.1.8 and GCC 16.2 at plain `-O3` in the first run. The heapsort gap to GCC was only 0.6%, well within the sample variation. [Repeat measurements](study/windows/results/summary.md#windows-timing-variability) cover all workloads where any compiler's relative median absolute deviation exceeded 5%. FTFTLC retained the lowest median in all nine repeats. Block SAD was close at 47.7 ns versus 48.0 ns for FTLC.

* **Alpha compositing** took 0.1089 µs per 2,048 pixels versus 1.5254 µs for Clang and 3.8388 µs for GCC. The [wide loop](study/windows/blend.md#alpha-compositing) blends 32 pixels in 42 instructions on this processor.
* **Lookup** took 1.7463 µs per 2,048 queries versus 2.3859 µs for Clang and 2.5570 µs for GCC. [Grouping 16 queries](study/windows/blend.md#key-value-lookup) reduces loop overhead at the cost of 1,782 more bytes in the lookup function.

In a [separate comparison with PR #19](study/windows/results/summary.md#windows-compositing-and-lookup), CPU time fell by 51.37% for compositing and 3.76% for standard lookup. Estimated instructions fell by 53.73% and 12.95%, respectively. The [earlier byte loop study](study/windows/packed.md) covers Q8, Sobel and NGINX escaping. Their executables are unchanged.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the earlier [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [Apple rebuild](study/apple_wide/rebuild.json) verified the driver and all three timed FTFTLC executables byte for byte.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.698** | 12.600 | 14.587 | 14.974 |
| FIR | **1.852** | 11.716 | 2.321 | 9.585 |
| Fluid | **13.949** | 20.838 | 17.600 | 17.507 |
| JSON scan | **4.110** | 14.499 | 14.014 | 16.778 |
| Lookup | **3.234** | 4.573 | 4.336 | 5.296 |
| Decimal | **2.930** | 6.188 | 7.631 | 8.260 |
| Histogram | **3.433** | 4.108 | 3.795 | 3.891 |
| Gzip | **62.738** | 185.904 | 163.868 | 152.454 |
| Composite | **0.465** | 3.640 | 1.218 | 3.570 |
| Varints | **3.591** | 6.090 | 4.196 | 4.903 |
| Q8 dot | **0.1153** | 0.5328 | 0.1211 | 0.1205 |
| Sobel | **0.6280** | 4.0423 | 3.8223 | 3.7456 |
| Block SAD | **0.1255** | 0.1924 | 0.2881 | 0.1455 |
| NGINX hash | **1.7240** | 4.3364 | 3.7407 | 4.0558 |
| NGINX escape | **1.0891** | 4.5813 | 4.9846 | 5.3176 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **7.559** | 14.583 | 12.349 | 7.606 |
| FIR | **1.428** | 14.588 | 8.464 | 17.315 |
| Fluid | **18.823** | 22.905 | 27.619 | 25.765 |
| JSON scan | **3.153** | 9.986 | 7.344 | 7.168 |
| Lookup | **1.746** | 2.611 | 2.386 | 2.557 |
| Decimal | **3.189** | 8.692 | 8.001 | 7.959 |
| Histogram | **2.229** | 3.092 | 2.601 | 2.591 |
| Gzip | **71.034** | 131.130 | 120.431 | 107.138 |
| Composite | **0.109** | 4.022 | 1.525 | 3.839 |
| Varints | **3.438** | 6.029 | 5.425 | 6.840 |
| Q8 dot | **0.0707** | 0.3160 | 0.5632 | 0.4603 |
| Sobel | **0.2768** | 4.7067 | 4.3576 | 4.9626 |
| Block SAD | **0.0613** | 0.0677 | 0.6350 | 0.1178 |
| NGINX hash | **1.2152** | 3.5850 | 2.8327 | 2.9802 |
| NGINX escape | **0.3881** | 2.7257 | 2.8290 | 3.2108 |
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

The chart below shows the four [consumer and server workloads](benchmarks/extended/README.md) from the current [15-task run](study/apple_wide/results.md) on the M4 Max. The earlier eleven-target study used a separate worker and rotated the server tests. Its [original chart](benchmarks/extended/results/cpu.svg) and [timing data](benchmarks/extended/results/timings.csv) remain available.

![CPU microseconds per task for four workloads on Apple M4 Max](study/apple_wide/cpu.svg)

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

[Release 0.4.0](https://github.com/mitgor/ftftlc/releases/tag/v0.4.0) includes the native compiler and ILP32 exporter for all four hosts. The macOS and Linux archives also include the Raspberry Pi 5 compiler. See the [release notes](docs/releases/0.4.0.md) for commands and platform requirements. Verify your download against `SHA256SUMS`. The drivers report the upstream-based version `0.5.9-ftftlc.4`.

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
