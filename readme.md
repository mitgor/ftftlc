# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.6.2](https://github.com/rysana-os/ftlc/tree/af021ce8d042e0b0b31d5b407c3276de04aacd6b). Its Raspberry Pi 5, Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.4.0](https://github.com/mitgor/ftftlc/releases/tag/v0.4.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/windows/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

**Source update** · [FTLC 0.6.2 integration](docs/ftftlc.md#upstream-integration) brings new ARM64 vector operations, compiler fixes, cache improvements and bundled C++ libraries. The 0.4.0 downloads and published timings still describe earlier builds based on FTLC 0.5.9. The 0.6.2 checks cover correctness and generated code.

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

On a [Raspberry Pi 5 Model B](study/rpi5/results/latest/summary.md), FTFTLC at `ed7110a` had the lowest median CPU time on all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup was **1.89×** over the best of GCC 12.2, Clang 19.1.7 and upstream FTLC 0.5.9 on each workload.

In [hardware counter trials](study/rpi5/results/latest/summary.md#dense-lookup-histogram-and-sad) against `98a1deb`, lookup used 0.36–3.39% fewer cycles across eight table occupancies. The 96-word single-bin histogram saved 18.71% and the 32-word two-bin histogram saved 4.99%. SAD saved 1.31% at four blocks and 1.74% at 26, with a 0.91% cost at 24. [Q8 dot](study/rpi5/results/latest/summary.md#q8-short-inputs-and-wide-loop-remainders) saved 0.53% at 21 blocks and 0.82% at 26. The [Cortex-A76 guide](study/rpi5/README.md#overlapping-probes-two-bin-counts-and-block-remainders) covers the other input sizes.

## Standard native benchmarks

The [standard suite](benchmarks/README.md#standard-native-suite) runs **15 workloads**. It combines the original ten with OpenCV Sobel, NGINX header hashing and URI escaping, llama.cpp Q8 dot products and FFmpeg block SAD. On Apple Silicon use `sh benchmarks/run.sh --native` to build and measure, or append `--smoke` for correctness checks.

### Apple M4 Max Q8 scheduling

The [Apple ARM64 loop](benchmarks/apple/q8-full-stream/README.md#assembly) carries two input blocks across each 16-result store. A separate final group stops the preload at the input boundary. In the [integrated 256-block test](benchmarks/apple/q8-full-stream/merged/results.md#paired-q8-cpu-time-in-ns-per-call), median CPU time fell from 120.32 to **120.10 ns**. The lead grew from 4.19% to **4.37% over Clang** and from 3.94% to **4.12% over GCC**. The [first run](benchmarks/apple/q8-full-stream/README.md#standard-workload) also showed a small reduction in CPU time and cycles, with 13 extra instructions per call.

| Q8 blocks | FTFTLC ns | Prior main ns | Clang ns | GCC ns |
|---:|---:|---:|---:|---:|
| 8 | 3.6299 | 3.6312 | 3.7793 | 3.8722 |
| 15 | 6.5867 | 6.5699 | 6.8032 | 6.8801 |
| 31 | 13.0185 | 13.0299 | 13.3064 | 13.4353 |
| 256 | 104.4394 | 104.6032 | 109.3251 | 109.0723 |

The table shows [four additional rounds](benchmarks/apple/q8-full-stream/results.md#rotating-worker-order) with rotating worker order. At 256 blocks, the new compiler beat prior main in all 40 CPU-time and cycle comparisons. CPU time fell 0.16% and cycles fell 0.21%. Compare within rows because CPU frequency changed across tests.

All three shorter lengths stayed ahead of Clang and GCC. Against prior main, eight and 31 blocks were within 0.1% on median CPU time. Fifteen blocks took 0.26% more CPU time in those rounds and 0.24% less in the [cleanup test](benchmarks/apple/q8-full-stream/results.md#q8-cleanup-groups). The [three-generation comparison](benchmarks/apple/q8-full-stream/results.md#three-ftftlc-generations) still measured a 1.50% saving against the compiler before the [standalone 15-block optimization](benchmarks/apple/q8-fifteen/README.md).

The [0.4.0 control](study/windows/results/release-macos.json) and [Apple build compared with 0.4.0](https://github.com/mitgor/ftftlc/commit/ebb4856fc572233397c0f1375a5fed0f84f1cc8e) include the same Q8 schedule. The [earlier comparison with PR #18](study/apple_groups/results.md) remains available.

## All 15 workloads on Windows and Apple Silicon

[Timing, instruction and cycle tables](study/windows/results/summary.md) · [Apple ARM64 assembly and reproduction](study/apple_adaptive/README.md) · [Windows x64 assembly](study/windows/README.md) · [Raw timing and variability CSV](study/windows/results/native.csv)

### Apple Silicon

On the M4 Max, FTFTLC had the lowest median process CPU time, cycles and retired instructions on **15 of 15 workloads** against FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2. At plain `-O3`, geometric mean CPU speedups were **2.04× over Clang**, **2.42× over GCC** and **2.75× over FTLC**. The [same run](study/apple_adaptive/results.md) included the merged PR #28 compiler as a control.

* **Lookup** took 1.588 µs per 2,048 queries versus 1.903 µs for PR #28 and 3.282 µs for Clang. [Reading eight independent keys together](study/apple_adaptive/README.md#key-value-lookup) and expanding the outer group to 256 queries saved 16.54% CPU time and 16.26% cycles. The signed native worker grew from 133,488 to 166,512 bytes.
* **Alpha compositing** took 0.375 µs per 2,048 pixels versus 0.374 µs for PR #28 and 0.981 µs for Clang. The standard span was effectively unchanged. With [output eight pixels into the background](study/apple_adaptive/results.md#output-8-pixels-into-the-background), four-pixel NEON groups reduced CPU time by 17.12% and retired instructions by 86.28%. This separate overlap test is excluded from the charts.
* **Varint decoding** took 3.92% more CPU time than PR #28 and 1.60% more in a [separate repeat](study/apple_adaptive/results.md#varint-timing-repeat). The identical decoder moved by 16 bytes.
* **Core placement** varied during the run. The performance-core filter retained 92.3% of batches. FTFTLC led all 15 tasks on [unfiltered CPU time](study/apple_adaptive/results.md#cpu-time-including-all-batches-in-µs) as well. Including migrations, lookup used 16.60% less CPU time than PR #28 and compositing used 0.24% more.

See the [Q8 remainder study](benchmarks/apple/q8-31/README.md), earlier [Q8 results at ten lengths](benchmarks/apple/q8-tail/README.md), [NGINX escaping and Sobel](study/apple_compress/README.md), [SAD scheduling](benchmarks/apple/sad/README.md) and [header hashing](benchmarks/apple/hash/README.md).

### Windows x64

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and the fewest estimated dynamic instructions on **15 of 15 workloads** against FTLC 0.5.9, Clang 23.1.8 and GCC 16.2 at plain `-O3`. Across the 15 per-workload ratios, the geometric mean CPU speedup was **3.59× over Clang**, **3.46× over GCC** and **3.55× over FTLC**. The closest result was block SAD at 47.7 ns for FTFTLC and 48.8 ns for FTLC.

* **Alpha compositing** took 0.0985 µs per 2,048 pixels versus 1.5157 µs for Clang and 3.8268 µs for GCC. The standard span was effectively unchanged against PR #29. The new four-pixel vector path cut CPU time by **50.60–66.01%** on five [short spans with a four-pixel remainder](study/windows/blend.md#effect-of-the-compiler-change). These additional tests are excluded from the 15-workload averages.
* **Lookup** took 1.3283 µs per 2,048 queries versus 2.3902 µs for Clang and 2.5689 µs for GCC. [Scheduling four independent hashes](study/windows/blend.md#key-value-lookup) and shortening the retry sequence reduced the function from 13,370 to 12,620 bytes. In the [paired comparison with PR #29](study/windows/results/summary.md#windows-compositing-and-lookup), the standard table took **5.74% less CPU time** despite a 12.37% increase in estimated instructions.

The [x64 NGINX study](study/windows/nginx/x64/README.md) compares Windows 11 and Ubuntu on WSL 2 on the same Ryzen. Across two rounds, FTFTLC throughput was within 0.8% of FTLC on Windows and 27–51% above a native Clang/Win32 build with a different runtime. The [round-by-round data](study/windows/nginx/x64/results.md#throughput-by-round) show substantial variation on two inputs. A native Linux Xeon reference is listed separately.

![NGINX throughput and server CPU time](study/windows/nginx/x64/servers.svg)

The earlier [Windows NGINX server study](study/windows/nginx/README.md) compares official NGINX 1.31.11 with two x64 builds made from the same upstream sources using FTFTLC and FTLC. Across three static HTTP workloads, the FTFTLC server handled **2.04–2.47×** the requests per second of the official x86 build. The builds differ in runtime, bitness and modules. Neither compiler consistently led the matched x64 pair. See the [server chart](study/windows/nginx/server.svg) and [trial variability](study/windows/nginx/results.md) separately from the hash and escape kernels.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the earlier [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

Each chart row has its own scale. The Windows data combine [ten native tasks](study/windows/results/windows.json) and [five byte workloads](study/windows/results/compute.json). Each M4 Max sample includes at least two CPU seconds from batches with 99% or more of their instructions on performance cores. The [Apple rebuild](study/apple_adaptive/rebuild.json) verified the driver and all three timed FTFTLC executables byte for byte.

![CPU time on Windows Ryzen and Apple M4 Max](study/windows/results/cpu_us.svg)

Each result is median process CPU time in **µs per complete task**. Lower is better. All four compilers built the same source at `-O3` and their workers ran concurrently. All 15 Apple measurements also ran a previous-build control. Each worker used three CPU seconds to warm up and ten samples of at least two CPU seconds each. Clocks, scheduling and branch predictability can change the ranking, especially for small gaps.

### Apple Silicon on M4 Max

<!-- apple-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **9.171** | 10.010 | 11.531 | 11.754 |
| FIR | **1.517** | 9.942 | 1.891 | 7.868 |
| Fluid | **10.374** | 15.423 | 13.044 | 12.935 |
| JSON scan | **3.149** | 11.266 | 10.846 | 13.016 |
| Lookup | **1.588** | 3.454 | 3.282 | 4.026 |
| Decimal | **2.229** | 4.693 | 5.765 | 6.258 |
| Histogram | **2.676** | 3.176 | 2.998 | 3.064 |
| Gzip | **53.580** | 157.287 | 139.407 | 128.810 |
| Composite | **0.375** | 3.016 | 0.981 | 2.957 |
| Varints | **2.906** | 4.719 | 3.270 | 3.749 |
| Q8 dot | **0.0912** | 0.4229 | 0.0978 | 0.0963 |
| Sobel | **0.5175** | 3.3855 | 3.1665 | 3.0987 |
| Block SAD | **0.0991** | 0.1514 | 0.2265 | 0.1146 |
| NGINX hash | **1.4494** | 3.5626 | 3.0778 | 3.3162 |
| NGINX escape | **0.9360** | 3.9720 | 4.2830 | 4.6103 |
<!-- apple-native -->

### Windows x64 on Ryzen 9 9950X3D

<!-- windows-native -->
| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.589** | 15.662 | 11.073 | 4.805 |
| FIR | **1.294** | 8.959 | 6.319 | 11.013 |
| Fluid | **13.423** | 18.488 | 20.600 | 19.196 |
| JSON scan | **2.999** | 9.692 | 7.248 | 7.061 |
| Lookup | **1.328** | 2.628 | 2.390 | 2.569 |
| Decimal | **1.892** | 6.273 | 4.981 | 5.705 |
| Histogram | **2.213** | 3.057 | 2.572 | 2.569 |
| Gzip | **70.369** | 130.561 | 119.161 | 106.525 |
| Composite | **0.099** | 4.007 | 1.516 | 3.827 |
| Varints | **2.137** | 4.098 | 3.335 | 5.178 |
| Q8 dot | **0.0539** | 0.2410 | 0.4904 | 0.3460 |
| Sobel | **0.2014** | 2.9732 | 2.9827 | 3.1336 |
| Block SAD | **0.0477** | 0.0488 | 0.4451 | 0.0959 |
| NGINX hash | **1.1120** | 3.0312 | 2.6637 | 2.7680 |
| NGINX escape | **0.3892** | 2.7231 | 2.8238 | 3.2197 |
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

The chart below shows the four [consumer and server workloads](benchmarks/extended/README.md) from the current [15-task run](study/apple_adaptive/results.md) on the M4 Max. The earlier eleven-target study used a separate worker and rotated the server tests. Its [original chart](benchmarks/extended/results/cpu.svg) and [timing data](benchmarks/extended/results/timings.csv) remain available.

![CPU microseconds per task for four workloads on Apple M4 Max](study/apple_adaptive/cpu.svg)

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

The build scripts fetch FTLC 0.6.2 if needed and verify the host bootstrap against [checksums.txt](checksums.txt). Use the script for your host from the checkout root. The optional second command compiles your own source.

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
