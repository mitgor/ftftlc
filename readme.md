# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.6.2](https://github.com/rysana-os/ftlc/tree/af021ce8d042e0b0b31d5b407c3276de04aacd6b). Its Raspberry Pi 5, Apple Silicon, Windows x64, Linux x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Download 0.5.0](https://github.com/mitgor/ftftlc/releases/tag/v0.5.0) · [Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/release05/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

[Release notes](docs/releases/0.5.0.md) · [FTLC 0.6.2 integration](docs/ftftlc.md#upstream-integration) · [Checksums](https://github.com/mitgor/ftftlc/releases/download/v0.5.0/SHA256SUMS)

## CPU tuning in source builds

Use `-mtune=native` to tune cache decisions or `-lockcputype` to specialize for the selected CPU. A locked binary may require instructions unavailable on another machine. [Export a profile or run calibration](study/cpu/README.md).

The [original profile comparison](study/cpu/results.md) found that locking cut M4 Max lookup time by 3.29% and grew that worker by 82,560 bytes. The suite-wide change was under 0.2% on either host. [Chart of changes from plain `-O3`](study/cpu/comparison.svg) · [Working sets from 4 KiB to 256 MiB](study/cpu/calibration.md)

## Apple Silicon with native targets

On the Apple M4 Max, locked FTFTLC recorded lower median **CPU time, cycles and retired instructions on all 15 workloads** than FTLC 0.6.2, Apple Clang and GCC. Geometric mean CPU speedups were **2.73×**, **2.14×** and **2.53×** respectively. FTFTLC used `-O3 -lockcputype`. The three peers used `-O3 -mcpu=native`. Plain FTFTLC also gets the new ARM64 optimizations.

| Median CPU time | Default | Locked | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2.0 |
|---|---:|---:|---:|---:|---:|
| Fluid, 8 steps | **11.957 µs** | 11.975 µs | 19.530 µs | 16.538 µs | 16.379 µs |
| 7-Zip LZMA encode | 106.531 ms | **106.261 ms** | 111.105 ms | 109.418 ms | 108.813 ms |
| 7-Zip LZMA decode | **12.598 ms** | 12.606 ms | 16.549 ms | 13.285 ms | 16.653 ms |

Moving boundary checks outside the inner loop and using NEON lane multiplies cut fluid CPU time by **8.60%** and retired instructions by **34.67%** in a separate side-by-side run against the previous locked build. LZMA encoding and decoding used **4.07%** and **23.46%** less CPU time, respectively. Decoding retired 20.17% more instructions.

The standard suite filters batches by performance-core residency. The separate 7-Zip SDK runs include all core placements, use one thread per worker and process 1.0625 MiB per call. They are excluded from the 15-workload averages. The Mac had concurrent load. See the report for dispersion and batch retention.

[All 15 results and 7-Zip](study/apple_fluid/results.md) · [Assembly and controls](study/apple_fluid/README.md) · [CSV](study/apple_fluid/apple.csv) · [Earlier FIR and varints](study/apple_fir/README.md)

<details>
<summary>Apple Silicon CPU time and instructions with native targets</summary>

![Locked FTFTLC and the three native comparison builds on Apple Silicon](study/apple_fluid/comparison.svg)

</details>

<details>
<summary>Single-threaded 7-Zip LZMA CPU time</summary>

![LZMA encoding and decoding on the Apple M4 Max](study/apple_fluid/lzma.svg)

</details>

## Windows and Linux x64 with native targets

We ran all 15 workloads on a Ryzen 9 9950X3D under Windows 11 and Ubuntu 24.04 on WSL 2. Every compiler used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Clang and GCC added `-march=native`. Speedups are geometric means of per-workload CPU time ratios. A win means a lower median than all three other compilers.

| System | vs FTLC 0.6.2 | vs Clang | vs GCC | CPU wins | Instruction wins |
|---|---:|---:|---:|---:|---:|
| [Windows 11](study/x64_fluid/windows.md) | 3.97× | 2.36× | 3.27× | 15/15 | 14/15 |
| [Linux on WSL 2](study/x64_fluid/linux.md) | 3.92× | 2.49× | 3.57× | 15/15 | 14/15 |

The new x64 code separates interior cells from boundary cases and replaces eligible range-decoder branches with conditional moves. The 7-Zip rows measure the single-threaded LZMA SDK on a 1.0625 MiB buffer. These extra measurements are outside the 15-workload averages.

| System | Median CPU time | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---|---:|---:|---:|---:|---:|
| Windows 11 | Fluid, 8 steps (µs) | **11.685** | 11.732 | 18.551 | 15.193 | 14.745 |
| Windows 11 | 7-Zip encode (ms) | **87.891** | 88.216 | 89.193 | 89.193 | 92.685 |
| Windows 11 | 7-Zip decode (ms) | 9.404 | **9.390** | 13.992 | 14.189 | 13.793 |
| Linux on WSL 2 | Fluid, 8 steps (µs) | 11.915 | **11.910** | 18.987 | 15.674 | 15.153 |
| Linux on WSL 2 | 7-Zip encode (ms) | 92.705 | **92.466** | 94.801 | 98.388 | 101.318 |
| Linux on WSL 2 | 7-Zip decode (ms) | **9.596** | 9.597 | 14.300 | 14.446 | 14.500 |

Windows instruction estimates come from separate DynamoRIO runs. Linux user-mode counts come from hardware counters in WSL 2. Compare results within each system. The first Windows pass had heavy background load, so the table uses the complete repeat on identical binaries. Both passes are available in the Windows report.

[Methods and assembly](study/x64_fluid/README.md) · [Windows CSV](study/x64_fluid/windows.csv) · [Linux CSV](study/x64_fluid/linux.csv) · [Earlier FIR and varint study](study/x64_pair/README.md)

<details>
<summary>Windows 11 CPU time and instructions</summary>

![FTFTLC, FTLC 0.6.2, Clang and GCC on Windows 11](study/x64_fluid/windows.svg)

![LZMA CPU time on Windows 11](study/x64_fluid/windows-lzma.svg)

</details>

<details>
<summary>Linux on WSL 2 CPU time and instructions</summary>

![FTFTLC, FTLC 0.6.2, Clang and GCC on Linux on WSL 2](study/x64_fluid/linux.svg)

![LZMA CPU time on Linux on WSL 2](study/x64_fluid/linux-lzma.svg)

</details>

## Earlier Apple Silicon comparison with default targets

On an Apple M4 Max, the updated compiler recorded the lowest median **CPU time, cycles and retired instructions on all 15 workloads**. At `-O3` the geometric mean CPU speedup was **2.60×** over FTLC 0.6.2, **2.03×** over Apple Clang 21 and **2.40×** over GCC 16.2. All 15 CPU-time wins held when including batches with core migrations.

| Task | FTFTLC | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Heapsort, 1,024 keys | **8.936 µs** | 10.026 µs | 11.526 µs | 11.788 µs |
| Block SAD, 32 blocks | **99.12 ns** | 152.09 ns | 227.36 ns | 114.84 ns |

The heap loop checks for both children together and uses one comparison to select the key, index and next child position. The NEON SAD loop streams four vectors from one input at once. In a [separate comparison with 0.5.0](study/apple_descent/results.md#changes-from-050), heapsort saved 1.73% CPU time and 10.77% instructions. SAD saved 7.91% instructions with essentially unchanged CPU time.

[All 15 results](study/apple_descent/results.md) · [Assembly and methodology](study/apple_descent/README.md) · [CSV](study/apple_descent/apple.csv)

<details>
<summary>Apple M4 Max CPU time and instructions by workload</summary>

![Apple M4 Max measurements for each of the four compilers](study/apple_descent/comparison.svg)

</details>

## Earlier Windows x64 comparison with default targets

On a Ryzen 9 9950X3D, FTFTLC recorded the lowest median process CPU time and estimated instruction count on **15 of 15** unchanged workloads. At plain `-O3`, the geometric mean speedup in CPU time was **3.69×** over FTLC 0.6.2, **3.79×** over Clang and **3.65×** over GCC. FTFTLC can select AVX-512 at runtime. Clang and GCC used their default targets.

| Task | FTFTLC | FTLC 0.6.2 | Clang 23.1.8 | GCC 16.2.0 |
|---|---:|---:|---:|---:|
| Heapsort, 1,024 keys | **3.874 µs** | 16.098 µs | 11.127 µs | 4.823 µs |
| Block SAD, 32 blocks | **24.57 ns** | 48.23 ns | 432.03 ns | 95.70 ns |

Heapsort now handles a single remaining child directly. In a [separate comparison with the previous Windows build](study/windows/leaf/results.md#changes-from-pr-33), it used 3.80% less CPU time. The AVX-512 SAD loop shrank from 429 to 381 bytes with essentially unchanged CPU time.

[All 15 results](study/windows/leaf/results.md) · [Assembly and methodology](study/windows/leaf/README.md) · [CSV](study/windows/leaf/windows.csv) · [Earlier Windows results](study/windows/descent/results.md)

<details>
<summary>Windows x64 CPU time and instructions by workload</summary>

![Windows x64 measurements for each of the four compilers](study/windows/leaf/comparison.svg)

</details>

## Standard native benchmarks

[All 15 workloads](study/release05/results.md) · [Measurements and reproduction](study/release05/README.md) · [CPU chart](study/release05/cpu_us.svg) · [Instruction chart](study/release05/instructions.svg)

FTFTLC 0.5.0, upstream FTLC 0.6.2, Clang and GCC compiled the [same workloads](benchmarks/README.md#standard-native-suite) at `-O3`. All four compilers also used `-mcpu=cortex-a76` on the Pi. The first two columns count FTFTLC wins. Speedups compare process CPU time per call. A value of 2× means FTFTLC used half as much CPU time.

<!-- release05 -->
| Host | Fastest CPU time | Fewest instructions | vs FTLC 0.6.2 | vs Clang | vs GCC | vs best rival |
|---|---:|---:|---:|---:|---:|---:|
| Apple M4 Max | 15/15 | 15/15 | 2.59× | 2.03× | 2.40× | 1.87× |
| Ryzen 9 9950X3D | 15/15 | 15/15 | 3.47× | 3.58× | 3.44× | 2.73× |
| Raspberry Pi 5 | 15/15 | 14/15 | 2.47× | 2.13× | 2.33× | 1.89× |
<!-- release05 -->

Each speedup is the geometric mean across 15 tasks. The last column compares FTFTLC with the fastest other compiler on **each** task. Windows heapsort and block SAD were [within 1% of their closest rivals](study/release05/results.md#closest-comparisons). Treat those results as practical ties. GCC used fewer instructions on [Pi block SAD](study/release05/README.md#pi-5-throughput).

![Median CPU time for all four compilers on Apple Silicon, Windows x64 and Raspberry Pi 5](study/release05/cpu_us.svg)

Each worker warmed up for three CPU seconds and ran ten samples of at least two CPU seconds each. The four workers ran concurrently on each host. Apple timings use performance-core batches. The [CSV](study/release05/native.csv) includes unfiltered Apple timings, wall time and variability. Windows uses separate DynamoRIO instruction estimates. Apple and Pi use hardware counters.

<details>
<summary>Compare instructions per call across all three hosts</summary>

![Instructions per task for FTFTLC, FTLC 0.6.2, Clang and GCC](study/release05/instructions.svg)

</details>

## Raspberry Pi 5

On the Pi running 64-bit Linux, on Apple Silicon macOS or on Linux x86-64, run `sh build.sh --rpi5` and then `build/ftftlc-rpi5 -O3 hello.c -o hello`. Run the resulting ARM64 Linux executable on the Pi. The [Cortex-A76 guide](study/rpi5/README.md) covers the native driver, NEON scheduling, feature overrides and all 15 correctness checks.

In the [Pi 5 tuning run](study/rpi5/results/latest/summary.md), FTFTLC led all 15 workloads at `-O3 -mcpu=cortex-a76`. Its geometric mean speedup over the fastest of GCC, Clang and FTLC 0.6.2 on each workload was **1.89×**. The [counter trials](study/rpi5/README.md#masked-retries-and-short-histograms) cover lookup density, histogram ranges, SAD and Q8 dot.

## Earlier architecture studies

The [Apple and Windows comparison](study/windows/results/summary.md) and [Pi 5 study](study/rpi5/results/overlap/summary.md) used FTLC 0.5.9. Their charts and raw data remain available for those builds.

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

### Compositing and lookup

The [Apple Silicon study](study/apple_adaptive/README.md) examines overlapping pixels and independent queries. The [Windows x64 study](study/windows/blend.md) covers four-pixel spans and scheduling independent hash operations. Both include additional input sizes and alias checks.

### NGINX servers

The [x64 NGINX study](study/windows/nginx/x64/README.md) compares Windows 11 and Ubuntu on WSL 2 on the same Ryzen. Across two rounds, FTFTLC throughput was within 0.8% of FTLC on Windows and 27–51% above a native Clang/Win32 build with a different runtime. The [round-by-round data](study/windows/nginx/x64/results.md#throughput-by-round) show substantial variation on two inputs. A native Linux Xeon reference is listed separately.

![NGINX throughput and server CPU time](study/windows/nginx/x64/servers.svg)

The earlier [Windows NGINX server study](study/windows/nginx/README.md) compares official NGINX 1.31.11 with two x64 builds made from the same upstream sources using FTFTLC and FTLC. Across three static HTTP workloads, the FTFTLC server handled **2.04–2.47×** the requests per second of the official x86 build. The builds differ in runtime, bitness and modules. Neither compiler consistently led the matched x64 pair. See the [server chart](study/windows/nginx/server.svg) and [trial variability](study/windows/nginx/results.md) separately from the hash and escape kernels.

FTFTLC and FTLC require AVX2 and BMI2 on x64. This Ryzen also supports the AVX-512 paths that FTFTLC selects at runtime. See the earlier [Zen 5 comparison](study/windows/results/summary.md#windows-zen-5-comparison) for Clang and GCC with `-march=znver5` and an additional FTFTLC worker forced to AVX2. The [Q8 instruction set comparison](study/windows/results/summary.md#windows-q8-instruction-sets) measures all three FTFTLC paths. The [five-task AVX2 comparison](study/windows/results/summary.md#windows-avx2-comparison) enables AVX2 and BMI2 for Clang and GCC.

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

[Release 0.5.0](https://github.com/mitgor/ftftlc/releases/tag/v0.5.0) includes the native compiler and ILP32 exporter for all four hosts. The macOS and Linux archives also include the Raspberry Pi 5 compiler. See the [release notes](docs/releases/0.4.0.md) for commands and platform requirements. Verify your download against `SHA256SUMS`. The drivers report the upstream-based version `0.5.9-ftftlc.4`.

The build scripts fetch FTLC 0.6.2 if needed and verify the host bootstrap against [checksums.txt](checksums.txt). Use the script for your host from the checkout root. The optional second command compiles your own source.

| Host | Build FTFTLC | Compile a C program |
|---|---|---|
| Apple Silicon macOS | `sh build-macos.sh` | `build/ftftlc -O3 hello.c -o hello` |
| Linux x86-64 or ARM64 | `sh build-linux.sh` | `build/ftftlc -O3 hello.c -o hello` |
| Windows x64 PowerShell | `./build-windows.ps1` | `./build/ftftlc.exe -O3 hello.c -o hello.exe` |

The x64 bootstrap requires AVX2 and BMI2. [Build options and examples](docs/ftftlc.md) cover local bootstrap files and compiling in one command. On macOS and Linux, `sh build.sh` selects the native host automatically and also builds `build/ftftlc-ilp32` for IA-32 and embedded targets. On Windows use `./build-windows.ps1 -ExportILP32` to include the exporter. The exporter supports a restricted freestanding integer subset. Use a matching `llc`, linker and target startup code to produce a binary.

```sh
printf 'int square(int x) { return x * x; }\n' > build/square.c
build/ftftlc-ilp32 -S -O3 --emit-ia32=i486 build/square.c > build/i486.ll
build/ftftlc-ilp32 -S -O3 --emit-mcu-fast=esp32s3 build/square.c > build/s3.ll
```

[Build and target options](docs/ftftlc.md) cover all eleven benchmark configurations, smaller profiles and how the exporter works.

## Documentation

| Guide | What it covers |
|---|---|
| [Benchmark protocol](benchmarks/README.md) | Reproduce the original five workloads and verify the charts |
| [Consumer and server study](benchmarks/extended/README.md) | Four additional tasks, workload research and combined results across eleven targets |
| [Release benchmarks](study/release05/README.md) | 15 workloads on Apple Silicon, Windows x64 and Raspberry Pi 5 |
| [Earlier native benchmarks](study/windows/README.md) | Apple Silicon and Windows x64, assembly, CPU timing, input sensitivity and fluid dynamics |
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
