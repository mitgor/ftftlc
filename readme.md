# FTFTLC

**Faster Than Faster Than Light** is an experimental C23 and C++23 compiler fork of [FTLC 0.5.9](https://github.com/rysana-os/ftlc/tree/299d60406e75694077feeba827a2e2b1acdf859a). Its Apple Silicon, Windows x64 and 32-bit code generation paths optimize packed data, variable-length fields, bounded byte comparisons and CRC loops.

[Build](#build) · [Benchmark methods](benchmarks/README.md) · [Native results CSV](study/cycles/results/native.csv) · [Cross-platform results](benchmarks/extended/results/suite.csv) · [Platform guides](#documentation)

## CPU time and cycles on Apple Silicon and Windows

[All ten workloads and charts](study/cycles/results/summary.md) · [Assembly and timing study](study/cycles/README.md) · [Reproduce the measurements](study/cycles/README.md#reproduce)

FTFTLC now packs four opposing pairs of fluid populations into ARM64 NEON vectors, decodes variable-length integers with constant shifts on both targets and reuses the winning child value in x64 heapsort. The ten benchmark sources and standard inputs are unchanged.

Each number below is **median process CPU time in µs per complete task**. Lower is better. All five compilers built the same worker at `-O3` and ran together on each host. The prior column is [FTFTLC at 8296fde](https://github.com/mitgor/ftftlc/commit/8296fdea08c0977ee8e0e023dc547236d0ac611e), rebuilt and measured alongside the new version.

| Host and workload | FTFTLC | Prior | FTLC | Clang | GCC | Change vs prior |
|---|---:|---:|---:|---:|---:|---:|
| M4 Max fluid simulation | **15.076** | 22.522 | 22.226 | 18.916 | 18.538 | −33.1% |
| M4 Max varints | **3.843** | 4.603 | 6.418 | 4.467 | 5.158 | −16.5% |
| Ryzen 9 9950X3D heapsort | 11.264 | 15.631 | 15.680 | 11.063 | **4.807** | −27.9% |
| Ryzen 9 9950X3D varints | **2.129** | 2.209 | 4.117 | 3.328 | 5.190 | −3.6% |

Fluid simulation on Apple fell from **67,909 to 45,564 cycles**. Varints fell from **14,262 to 11,877 cycles**. Windows reports process cycle accounting units. Each worker warms up for three CPU seconds and measures at least twenty more. The [full results](study/cycles/results/native.csv) include elapsed time, sample variability, scheduling share and instructions. Input order, core placement and competing load can change these comparisons.

![CPU time and cycles across ten tasks on Apple Silicon](study/cycles/results/apple.svg)

[Windows chart, timing tables and input sensitivity](study/cycles/results/summary.md#ryzen-9-9950x3d)

## Earlier native benchmarks on Apple Silicon and Windows

[Compare CPU time and instructions](benchmarks/native10/results/summary.md) · [Assembly and timing analysis](benchmarks/native10/README.md) · [Reproduce the measurements](benchmarks/native10/reproduce.md)

FTFTLC now blends four pixels at a time, simplifies packed byte loads and turns eligible byte tests into a membership table. The original nine inputs and kernels are unchanged. A tenth test simulates liquid flow in a channel with a D2Q9 two-relaxation-time lattice Boltzmann solver.

The table shows reductions against the previous FTFTLC build in the first concurrent run. All five versions ran together on each host. Each worker warmed up for three CPU seconds and then used at least 20 CPU seconds for measurement. Windows instruction counts come from separate DynamoRIO runs.

| Task | M4 Max instructions | M4 Max CPU time | Ryzen 9 9950X3D instructions | Ryzen CPU time |
|---|---:|---:|---:|---:|
| Alpha compositing | −78.0% | −82.0% | −83.6% | −82.4% |
| JSON structural scan | −16.0% | −8.0% | −40.2% | −16.4% |
| Varint decoding | −21.3% | −26.7% | −32.1% | −46.2% |

The Mac was heavily loaded. FIR, gzip and composite spent substantial time on efficiency cores. [Repeat runs](benchmarks/native10/results/summary.md#apple-repeats-for-mixed-and-efficiency-core-runs) show how placement changes the timings. With 96% of FTFTLC instructions on performance cores, the repeat took **0.893 µs** per 2,048 pixels against **1.184 µs** for Clang and **3.621 µs** for the prior fork. Apple varint decoding retired 22% fewer instructions than Clang while using about 2% more cycles. [The counter breakdown](benchmarks/native10/README.md#what-the-apple-counters-show) explains why.

![CPU time and dynamic instructions for ten tasks on Apple Silicon](benchmarks/native10/results/apple.svg)

[Windows chart and tables](benchmarks/native10/results/summary.md#ryzen-9-9950x3d)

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

## Gzip instruction counts

This separate [phase-by-phase benchmark](benchmarks/results/instructions.csv) measures encoding and decoding in distinct batches on Apple Silicon. Its native counts can differ slightly from the sustained test, which alternates encoding and decoding. Each number covers **four encodes and four decodes** with the same unchanged [IR960 gzip codec](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). All compilers use `-O3`. Lower is better. Compare compilers within a row. Different architectures perform different amounts of work per instruction.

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

Run the following from the source root. The build downloads and checks the corresponding upstream FTLC bootstrap against [checksums.txt](checksums.txt). The reference host is Apple Silicon macOS. The script also has Linux x86-64 and AArch64 bootstrap paths.

```sh
sh build.sh
build/ftftlc --version
printf 'int main(void) { return 0; }\n' > build/hello.c
build/ftftlc -O3 build/hello.c -o build/hello
build/hello
```

- **`build/ftftlc`** compiles native programs. On Apple Silicon the default build includes the speed profile.
- **`build/ftftlc-ilp32`** emits LLVM IR for IA-32 and embedded targets. It supports a restricted freestanding integer subset. Use a matching `llc`, linker and target startup code to produce a binary.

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
| [Native benchmarks](benchmarks/native10/README.md) | Apple Silicon and Windows x64, assembly, CPU timing, input sensitivity and fluid dynamics |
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
