# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.4.0](https://github.com/mitgor/ftftlc/releases/tag/v0.4.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `37459f6` had the lowest median CPU time on all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup was **1.88×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload.

In [hardware counter trials](study/rpi5/results/latest/summary.md#dense-lookup-histogram-and-sad) against `4f48d06`, lookup used 1.03–3.16% fewer cycles across eight table occupancies. At 32 words, four- and eight-bin histograms saved 6.81% and 8.18%. SAD saved 0.46% at 24 blocks and 0.48% at 32, with a 1.15% cost at four. [Q8 dot](study/rpi5/results/latest/summary.md#q8-short-inputs-and-wide-loop-remainders) saved 0.63% at 22 blocks and 1.10% at 25, with a 0.82% cost at 26. The [Cortex-A76 guide](study/rpi5/README.md#lookup-hashes-short-histograms-and-vector-tails) covers the other input sizes.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 scheduling

[Sharing the streamed finish](benchmarks/apple/q8-fifteen/README.md#what-changed-in-the-assembly) cut the 15-block Q8 path from 128 to 103 instructions per call. Median process CPU time fell **1.01%** against prior main across four rounds. The new build used **1.59%** less CPU time than the build from before the regression in a separate [three-generation check](benchmarks/apple/q8-fifteen/results.md#three-ftftlc-generations). The new build beat prior main, Apple Clang and GCC at 15 blocks in all 40 [synchronized samples](benchmarks/apple/q8-fifteen/results.md#rotating-worker-order) on both CPU time and cycles.

| Q8 blocks | FTFTLC ns | Prior FTFTLC ns | Apple Clang ns | GCC ns |
|---|---:|---:|---:|---:|
| 8 | **3.910** | 3.912 | 4.043 | 4.161 |
| 15 | **7.246** | 7.320 | 7.479 | 7.565 |
| 31 | **14.792** | 14.867 | 15.118 | 15.245 |
| 256 (standard) | **88.98** | 89.30 | 94.54 | 93.30 |

The short rows pool four rounds with rotating worker order. At 15 blocks the CPU-time advantage grew from 2.13% to 3.12% over Clang and from 3.24% to 4.22% over GCC. Eight blocks stayed within 0.05% of prior main. At 31 blocks CPU time fell 0.50%. The 256-block row uses ten samples from the [standard run](benchmarks/apple/q8-fifteen/results.md), which isolates the Q8 change. Compare timings within each row because system load varied.

In a [second 15-workload run](benchmarks/apple/q8-fifteen/merged/results.md) that included the [lookup and RGBA changes](study/apple_cursor/README.md), FTFTLC again led FTLC, Clang and GCC in median CPU time, cycles and retired instructions on **all 15 workloads**. Performance cores retired 99.946% of the included instructions. Both FTFTLC builds used 345.77 cycles at 256 blocks. In that run FTFTLC took 0.42% more CPU time than prior main and 4.10% less than Clang.

The [final merge check](benchmarks/apple/q8-fifteen/README.md#final-merge-check) confirmed that the five compute workloads use the same binaries after PR #25. The other ten use the worker measured in the [PR #25 run](study/apple_runs/results.md).

The [0.4.0 control](study/windows/results/release-macos.json) and [Apple build compared with 0.4.0](https://github.com/mitgor/ftftlc/commit/ebb4856fc572233397c0f1375a5fed0f84f1cc8e) include the same Q8 schedule. The [earlier comparison with PR #18](study/apple_groups/results.md) remains available.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_spans/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On the M4 Max, FTFTLC recorded the lowest median process CPU time, cycles and retired instructions on **15 of 15 workloads** against FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. The [full run](study/apple_spans/results.md) included the merged PR #26 compiler alongside all four builds at plain `-O3`. Geometric mean CPU speedups were **2.02× over Clang**, **2.39× over GCC** and **2.71× over FTLC**.

* **Lookup** took 2.5655 µs per 2,048 queries versus 2.7852 µs for PR #26 and 4.5264 µs for Clang. [Larger groups and longer retry sequences](study/apple_spans/README.md#key-value-lookup) saved 7.89% CPU time, 8.02% cycles and 0.92% instructions against PR #26. A [repeat](study/apple_spans/results.md#separate-repeat-and-table-occupancy) measured a 9.97% time saving. The lookup function grew by 26,880 bytes.
* **Alpha compositing** took 0.5971 µs per 2,048 pixels versus 0.6008 µs for PR #26 and 1.5665 µs for Clang. The [128-pixel NEON loop](study/apple_spans/README.md#alpha-compositing) lowered CPU time by 0.62% and retired instructions by 0.43%. A repeat took 0.15% more CPU time. In the separate [forward overlap test](study/apple_spans/results.md#output-16-pixels-into-the-background), vectorization lowered CPU time by 71.14% from 3.3414 to 0.9644 µs.
* **Core placement** varied during the run. The performance-core filter retained 48.4% of batches. FTFTLC also led all 15 tasks by [unfiltered CPU time](study/apple_spans/results.md#cpu-time-including-all-batches-in-µs). Including migrations, lookup saved 7.47% CPU time and compositing saved 0.43% against PR #26. Compare timings within this run because frequency and load differed from earlier studies.

See the [Q8 remainder study](benchmarks/apple/q8-31/README.md), earlier [Q8 results at ten lengths](benchmarks/apple/q8-tail/README.md), [NGINX escaping and Sobel](study/apple_compress/README.md), [SAD scheduling](benchmarks/apple/sad/README.md) and [header hashing](benchmarks/apple/hash/README.md).

### Windows x64

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and the fewest estimated dynamic instructions on **15 of 15 workloads** against FTLC 0.5.9, Clang 23.1.8 and GCC 16.2 at plain `-O3`. Across the 15 per-workload ratios, the geometric mean CPU speedup was **3.58× over Clang**, **3.45× over GCC** and **3.53× over FTLC**. The CPU-time gap to FTLC on block SAD was under 1%.

* **Alpha compositing** took 0.0982 µs per 2,048 pixels versus 1.5129 µs for Clang and 3.8141 µs for GCC. The [AVX-512BW path](study/windows/blend.md#alpha-compositing) now processes 128 pixels per main iteration and keeps complete 16-pixel vectors on the wide path. Against PR #25, [short spans](study/windows/results/summary.md#short-spans) took 30.44% less CPU time at 48 pixels and 29.23% less at 112 pixels. At 64 pixels CPU time rose 2.80%. Standard compositing saved 1.77% of instructions with essentially unchanged time.
* **Lookup** took 1.3843 µs per 2,048 queries versus 2.3616 µs for Clang and 2.5337 µs for GCC. The [range check](study/windows/blend.md#key-value-lookup) covers up to 16 further records. In a [paired comparison with PR #25](study/windows/results/summary.md#windows-compositing-and-lookup), the CPU median fell 0.47% and estimated instructions fell 0.82%. The native worker grew from 89,600 to 94,208 bytes.

The [x64 NGINX study](study/windows/nginx/x64/README.md) compares Windows 11 and Ubuntu on WSL 2 on the same Ryzen. Across two rounds, FTFTLC throughput was within 0.8% of FTLC on Windows and 27–51% above a native Clang/Win32 build with a different runtime. The [round-by-round data](study/windows/nginx/x64/results.md#throughput-by-round) show substantial variation on two inputs. A native Linux Xeon reference is listed separately.

![NGINX throughput and server CPU time](study/windows/nginx/x64/servers.svg)

The earlier [Windows NGINX server study](study/windows/nginx/README.md) compares official NGINX 1.31.11 with two x64 builds made from the same upstream sources using FTFTLC and FTLC. Across three static HTTP workloads, the FTFTLC server handled **2.04–2.47×** the requests per second of the official x86 build. The builds differ in runtime, bitness and modules. Neither compiler consistently led the matched x64 pair. See the [server chart](study/windows/nginx/server.svg) and [trial variability](study/windows/nginx/results.md) separately from the hash and escape kernels.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the earlier [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [Apple rebuild](study/apple_spans/rebuild.json) verified the driver and all three timed FTFTLC executables byte for byte.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **14.714** | 15.847 | 18.371 | 18.943 |
| FIR | **2.375** | 15.093 | 2.973 | 12.290 |
| Fluid | **15.781** | 23.459 | 19.841 | 19.654 |
| JSON scan | **5.042** | 17.824 | 17.264 | 20.765 |
| Lookup | **2.566** | 4.790 | 4.526 | 5.535 |
| Decimal | **3.719** | 7.837 | 9.533 | 10.457 |
| Histogram | **4.399** | 5.241 | 4.811 | 4.950 |
| Gzip | **82.760** | 243.544 | 215.355 | 200.030 |
| Composite | **0.597** | 4.704 | 1.567 | 4.619 |
| Varints | **3.817** | 6.447 | 4.428 | 5.166 |
| Q8 dot | **0.1499** | 0.6913 | 0.1571 | 0.1569 |
| Sobel | **0.7331** | 4.7225 | 4.4772 | 4.3686 |
| Block SAD | **0.1489** | 0.2276 | 0.3406 | 0.1726 |
| NGINX hash | **2.1398** | 5.2836 | 4.5669 | 4.9620 |
| NGINX escape | **1.4199** | 5.9753 | 6.4782 | 6.9328 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.586** | 15.673 | 11.076 | 4.816 |
| FIR | **1.299** | 8.969 | 6.331 | 11.030 |
| Fluid | **13.403** | 18.579 | 20.652 | 19.227 |
| JSON scan | **3.013** | 9.695 | 7.276 | 7.079 |
| Lookup | **1.384** | 2.601 | 2.362 | 2.534 |
| Decimal | **1.905** | 6.256 | 4.990 | 5.724 |
| Histogram | **2.213** | 3.067 | 2.581 | 2.586 |
| Gzip | **70.469** | 130.591 | 119.474 | 106.482 |
| Composite | **0.098** | 3.986 | 1.513 | 3.814 |
| Varints | **2.091** | 4.089 | 3.309 | 5.122 |
| Q8 dot | **0.0536** | 0.2396 | 0.4893 | 0.3438 |
| Sobel | **0.1997** | 2.9579 | 2.9806 | 3.1433 |
| Block SAD | **0.0476** | 0.0479 | 0.4384 | 0.0948 |
| NGINX hash | **1.0972** | 2.9918 | 2.6263 | 2.7249 |
| NGINX escape | **0.3896** | 2.7060 | 2.7968 | 3.2210 |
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

The chart below shows the four [consumer and server workloads](benchmarks/extended/README.md) from the current [15-task run](study/apple_spans/results.md) on the M4 Max. The earlier eleven-target study used a separate worker and rotated the server tests. Its [original chart](benchmarks/extended/results/cpu.svg) and [timing data](benchmarks/extended/results/timings.csv) remain available.

![CPU microseconds per task for four workloads on Apple M4 Max](study/apple_spans/cpu.svg)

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
