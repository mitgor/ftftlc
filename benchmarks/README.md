# Compiler benchmark protocol

## Standard native suite

[Apple performance-core results](apple/q8-full-stream/merged/results.md) · [Q8 at 256 blocks](apple/q8-full-stream/README.md) · [Q8 at 15 blocks](apple/q8-fifteen/README.md) · [Q8 eight-block loads](apple/q8-short-loads/README.md) · [Q8 throughput](apple/q8-throughput/README.md) · [Q8 at 31 blocks](apple/q8-31/README.md) · [ARM64 compositing and lookup](../study/apple_groups/README.md) · [Q8 fixed-offset loads](apple/q8-eight/README.md) · [Q8 at eight and 31 blocks](apple/q8-tail/README.md) · [Q8 short inputs and cleanup](apple/q8-middle/README.md) · [Q8 load order and single block](apple/q8-ahead/README.md) · [Apple 0.3.0 results](../study/apple_release/results.md) · [Q8 at 256 blocks](apple/q8-wide/README.md) · [Q8 loads and cleanup](apple/q8-loads/README.md) · [OpenCV Sobel assembly](apple/sobel/README.md) · [FFmpeg SAD assembly](apple/sad/README.md) · [NGINX hash assembly](apple/hash/README.md) · [Q8 assembly](apple/q8/README.md) · [All 15 results on Windows and Apple Silicon](../study/windows/results/summary.md) · [Windows compositing and lookup](../study/windows/blend.md) · [Earlier Windows byte loops and AVX2 comparison](../study/windows/packed.md) · [Timing and instruction CSV](../study/windows/results/native.csv) · [Apple compute measurements](compute/README.md) · [Release 0.2 methodology](../study/windows/README.md#measurement)

The [standard runner](standard.py) measures 15 tasks by default. It runs the [original ten](native10/README.md) together with the five [application kernels](compute/README.md) using the same controller, three CPU seconds of warm-up and ten samples of at least two CPU seconds per compiler and task. The C and C++ workers retain their independent reference outputs. Every measured batch checks the return sum and each worker checks all defined output bytes before and after timing.

| Tasks | Worker | Input per call |
|---|---|---|
| `decimal`, `histogram`, `fir`, `heapsort`, `gzip` | [C](native10/worker.c) | Fixed parser, byte count, filter, sort and codec cases described below |
| `composite`, `structural`, `varints`, `lookup`, `fluid` | [C](native10/worker.c) | [Consumer and server cases](extended/README.md) and a 16×16 channel simulation |
| `q8` | [C++](compute/kernels.cpp) | llama.cpp integer dot products for 256 pairs of 32-byte blocks |
| `sobel` | [C++](compute/kernels.cpp) | OpenCV horizontal and vertical derivatives on a 64×64 grayscale image |
| `sad` | [C](compute/kernels.c) | FFmpeg absolute differences for 32 pairs of 16×16 blocks |
| `nginx_hash`, `nginx_escape` | [C](compute/kernels.c) | 512 header names or 8 KiB of URI component data |

On Apple Silicon, use Python 3.10+, Apple Clang and GNU GCC with both C and C++ frontends. Set `GCC` if the GNU binary is not named `gcc-16`. Run from the checkout root.

```sh
# Build, prepare the pinned codec fixtures and validate all 15 tasks
sh benchmarks/run.sh --native --smoke
# Use the prepared build for the complete sustained native run
python3 benchmarks/standard.py
# Time just the five application kernels
python3 benchmarks/standard.py --names q8 sobel sad nginx_hash nginx_escape
```

On [Raspberry Pi 5](../study/rpi5/README.md) with 64-bit Linux, use `sh benchmarks/run.sh --native --rpi5 --smoke --labels ftftlc gcc` to check all 15 workloads with `-O3 -mcpu=cortex-a76`. For the [four-compiler comparison](../study/rpi5/results/latest/summary.md), run `python3 benchmarks/standard.py --rpi5 --perf`. Omit `--perf` if Linux disallows hardware counters. The option measures user cycles and retired instructions per worker and rejects multiplexed samples.

The standard run writes `build/standard/run.json` and `build/standard/summary.md`. A smoke run only writes `smoke.json` as its report. Use `--labels ftftlc clang` to select compilers or `--previous PATH` to add a control. The four default compilers are FTFTLC, FTLC, Clang and GCC at `-O3`. On Linux run `sh build-linux.sh` and `python3 study/prepare.py` before invoking the Python runner. On Windows follow the [native toolchain and fixture setup](native10/reproduce.md#windows-x64). The timing table uses process CPU time on each host. Linux lacks the Apple hardware counts and Windows records process cycle units separately.

The [Q8 full-loop study](apple/q8-full-stream/README.md#reproduce) checks every length from 1 through 256 and times six prefixes plus four cleanup cases. Use `--pairs --include-fifteen --include-full` with `benchmarks/apple/q8_lengths.py` to rotate worker order over four rounds at 8, 15, 31 and 256 blocks. The separate `--before` comparison with `--include-fifteen` includes the compiler from before the [standalone 15-block change](apple/q8-fifteen/README.md). Run `python3 benchmarks/apple/batch_report.py --q8-full-stream` to verify the archived samples, assembly and all 15 results.

For the [OpenCV Sobel performance-core run](apple/sobel/README.md#reproduce), include the prior compiler in the smoke test, then run `python3 benchmarks/apple/batches.py`, `python3 benchmarks/apple/q8_control.py --sobel` and `python3 benchmarks/apple/batch_report.py --sobel --local`. In the last two commands use `--sad` for the [FFmpeg SAD load order study](apple/sad/README.md#reproduce), `--hash` for the [NGINX hash study](apple/hash/README.md#reproduce) or omit the selector for [Q8](apple/q8/README.md#reproduce). The workers synchronize at each sample. Every included batch must retire at least 99% of its instructions on P cores. The controller accumulates at least two CPU seconds per sample and records all batches under `build/standard/batches/`.

To reproduce the [earlier URI escape run](apple/README.md#reproduce), add a previous compiler to the smoke test and run `python3 benchmarks/apple/measure.py` followed by `python3 benchmarks/apple/publish.py --local`. The controller requires 99% or more of retired instructions on P cores in each selected interval. It saves all attempts in `build/standard/performance.json` and writes the verified summary to `build/standard/performance.md`.

The full `sh benchmarks/run.sh` also runs the historical single-worker and emulated benchmarks below. Their published workload counts and protocols stay separate from the native suite.

## Historical cross-target results

[All nine workloads](extended/results/summary.md) · [Core results](results/summary.md) · [Downloadable dashboard](https://github.com/mitgor/ftftlc/raw/refs/heads/main/benchmarks/extended/results/dashboard.html) · [Combined CSV](extended/results/suite.csv) · [Native samples](results/sustained.json) · [Guest instruction counts](results/kernels.json)

FTFTLC, upstream FTLC or its export baseline, Clang and GCC compile the same C at `-O3`. The [consumer and server extension](extended/README.md) adds four tasks to the five described here. **Nine workloads × eleven configurations × four compilers = 396 comparisons.** Each row describes a fixed amount of work. Compare compilers within a row. A byte histogram and a gzip round trip process the same number of input bytes but do different work, so we report them separately and avoid a single overall score.

![Sustained CPU time on the native reference machine](results/cpu.svg)

## Workloads

| Operation | One timed unit | What it exercises | Independent check |
|---|---|---|---|
| Gzip round trip | Encode and immediately decode each of four 4 KiB inputs | Match finding, variable-width fields, CRC and overlap | Pinned member hashes, zlib and original data |
| Decimal parsing | Parse 2,048 comma-terminated unsigned fields with varying widths | Byte extraction, branches, multiply and accumulate | Compare every integer with the generated list |
| Byte histogram | Clear 256 bins and count all 16,384 bytes | Indexed loads, increments and stores | Compare every bin with Python Counter |
| 16-tap FIR filter | Produce 4,080 rounded samples from 4,096 unsigned 16-bit samples | Integer multiply-adds, regular memory access and vectorization | Recompute each output with Python integer arithmetic |
| Heapsort | Convert 1,024 signed keys to unsigned order and sort them | Comparisons, irregular access and data-dependent control flow | Compare the full result with Python sorted |

[The four extra kernels](suite/kernels.c) use 32-bit words and deterministic [runtime fixtures](suite/inputs.py). The filter coefficients sum to 256 and the filter rounds before shifting. Heapsort flips the sign bit while copying the input to a fresh working array. Every iteration starts from the same unsorted keys. The parser accepts the generated valid fields only. These are small, hot-data tests. They do not measure file I/O, cold caches, memory bandwidth at large working-set sizes or a full application.

## What the M4 Max run shows

- **FIR filtering** took 1.360 µs with FTFTLC and 1.635 µs with Clang. The [FTFTLC loop](results/asm/ftftlc-fir.asm) multiplies four adjacent samples at once and shares each loaded vector across as many as four groups of outputs. Its median instruction count fell from 248,913 to 26,832 per block.
- **Byte counting** took 2.509 µs with FTFTLC, 2.771 µs with Clang, 2.852 µs with GCC and 2.984 µs with FTLC. The [new histogram](results/asm/ftftlc-histogram.asm) uses three extra arrays of counters and requires 3 KiB of stack. The [ARM64 study](../study/word_loops/README.md) compares both routines to their earlier versions and reports the code-size costs.
- **Decimal parsing** took 4.313 µs with FTFTLC and 4.292 µs with FTLC. Both retired about 92,584 instructions. Their times were within 1% in this run. Repeat the full suite before drawing conclusions from gaps this small.

## What transfers to other processors

The [decimal parser](results/summary.md#decimal-parsing) uses fewer instructions with FTFTLC than with the export baseline on all ten guest targets. FTFTLC also beats both Clang and GCC on the three IA-32 targets and all three ESP32 targets. Clang leads on the four Nordic configurations. For the [filter](results/summary.md#16-tap-fir-filter), FTFTLC now leads on all three ESP32 targets. See the [LX6 and LX7 study](../study/lx_words/README.md) for instruction traces, cycle estimates and linked sizes.

The two 80386 listings show why it helps to test different operations on the same input representation.

- **Parsing** takes 90,521 instructions with [FTFTLC](results/asm/i386-ftftlc.asm) and 190,447 with the [export baseline](results/asm/i386-base.asm). FTFTLC reads the requested byte directly with `movzx ebp, byte ptr [esi + edi]`. The baseline aligns the index, loads a full word and computes a variable shift for every byte.
- **Histogramming** takes 69,653 instructions with FTFTLC and 58,019 with the baseline. Here the loop needs all four bytes. The baseline uses `movzx` on `bl` and `bh` to get the first two. FTFTLC uses copies, a shift and masks. That costs three extra instructions per word, or 12,288 over the block. The shorter initialization with `rep stosd` only partially offsets this cost. The count treats `rep stosd` as one instruction even though it writes 256 words.

## Sustained timing on physical Apple Silicon

[The native runner](suite/native_run.py) starts one resident [worker](suite/worker.c) per compiler and workload. It passes input through a pipe before measurement, makes calls through volatile function pointers, checks the sum of return values in every batch, and compares the complete output before and after timing. The worker does not recompile, allocate its test buffers or print a result for each iteration.

1. Warm up on the same operation for at least **three seconds of process CPU time**. Use this pilot to adapt the batch size. Exclude it from all reported medians.
2. Run **ten consecutive samples**, each covering at least two CPU seconds. A controller polls between batches and adjusts the number of iterations. The worker stays alive. One compiler and one task therefore receive at least 23 CPU seconds. The 20 native runs require at least 460 CPU seconds in total.
3. Divide each sample's CPU nanoseconds, wall nanoseconds and retired instructions by its own iteration count. Report medians and the 25th and 75th percentiles using inclusive linear interpolation. More iterations in a fast build do not change the unit of comparison.
4. Rotate compiler order across the four added kernels so each compiler occupies each position once. Run gzip last. The order and all samples are in [sustained.json](results/sustained.json). No samples are discarded after the warm-up.

[CPU time](suite/counters.c) is the worker's user plus system CPU time from macOS process resource counters, converted with the Mach timebase. It includes the loop, indirect calls and worker-side pipe operations. **Elapsed time** uses the controller's monotonic clock and includes waits, communication and scheduling. The CSV gives microseconds per work unit, total measured seconds, iterations and the share of instructions counted on performance cores. The raw data also retain cycle counts. The ten adjacent samples describe variation within a sustained run, not independent trials or a confidence interval.

The method draws on the [Google Benchmark user guide](https://github.com/google/benchmark/blob/main/docs/user_guide.md) for warm-up, repeated samples and timers, its [guidance on variance](https://github.com/google/benchmark/blob/main/docs/reducing_variance.md) for frequency and system noise, and the [Apple process resource counters](https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/resource.h). The three-second and twenty-second thresholds are choices for this suite. The script leaves frequency scaling, power policy and core assignment under OS control. For close results, repeat the full suite on an otherwise idle machine at a consistent power setting and inspect the raw distributions before drawing conclusions.

### Reading the dashboard

Save [dashboard.html](extended/results/dashboard.html) and open it in a browser. All chart data are embedded. Each row has its own zero-based scale shared by its four compilers. For physical hardware, choose CPU time, elapsed time or retired instructions. The guest targets expose only dynamic instruction counts. Emulator speed depends on the host and would be misleading as device CPU time. The [cross-target runner](suite/guest_run.py) compares the same four new kernels with their full expected outputs. Gzip uses the existing per-target round-trip traces. As before, the guest FTLC column uses the shared exporter with added target passes off. The exporter baseline is labeled explicitly in the CSV.

## Gzip detail and separate phase benchmark

The [separate gzip table](../readme.md#gzip-instruction-counts) compares compiler output on eleven target configurations. The [phase CSV](results/instructions.csv) gives encode, decode and combined instruction counts for each of the 44 builds. Its last column is `100 × (1 − FTFTLC instructions / comparison instructions)` for the same target. Positive values mean FTFTLC used fewer instructions.

## Inputs and checks

[Preparation](../study/prepare.py) pins [IR960 revision 34ad679](https://github.com/mitgor/ir960/tree/34ad6790870142b133899958ed8d2f70cf93d54b) and copies `ports/rtems/gzip/codec.c` unchanged. Its SHA-256 is `3e03e97062da46361bb7331dd9da3f17a05bb2d4010c7a6d752167cbe1a99b75`. Four 4,096-byte inputs yield these single-block, fixed-Huffman gzip members.

| Input | Compressed bytes |
|---|---:|
| Repeated text | 80 |
| Compiler source | 1,784 |
| Compiler binary | 1,293 |
| Deterministic noise | 4,337 |

All variants verify the [reference input and member hashes](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/results.json), decoded bytes and independent zlib decompression. The counts include checksum setup and processing. The results are workload-specific. For example, a shorter CPU instruction sequence can take more time when it incurs more memory stalls.

## Comparison builds

All four compiler paths use `-O3`. Each backend receives the same source and corpus for that platform. GCC and Clang compile the C directly.

| Target and raw data | GCC | Clang | Counting method |
|---|---|---|---|
| [Apple M4 Max](results/apple.json) | GNU 16.2.0 | Apple 21.0.0 | Native macOS process counters |
| [80386](results/i386.json), [80486](results/i486.json), [Pentium](results/pentium.json) | i686-elf 16.2.0 | LLVM 23.1.8 | Unicorn plus REP normalization |
| [ESP32](results/esp32.json), [ESP32-S3](results/esp32s3.json) | Espressif 14.2.0 | Espressif 18.1.2 | Espressif QEMU |
| [ESP32-C3](results/rv32imc.json) | Espressif 14.2.0 | LLVM 23.1.8 | Unicorn with RV32IMC |
| [M0](results/m0.json), [M4](results/m4.json), [M33](results/m33.json), [M33 without DSP](results/m33net.json) | arm-none-eabi 16.2.0 | LLVM 23.1.8 | Unicorn with Thumb |

### Native Apple Silicon

[The native comparison](apple.py) uses the upstream FTLC 0.5.9 release, the native speed build of FTFTLC, Apple Clang and GNU GCC. All compile the [same worker](../study/apple/driver.c). The benchmark warms the processes, uses all 24 permutations of compiler order, reverses order for decode and alternates the starting phase. One phase runs 4,096 codec calls, or 1,024 corpus passes. The [counter harness](../study/apple/native.py) records retired instructions including worker overhead. The round-trip result is the median of paired sums divided by 1,024 and rounded to the nearest instruction. Separate direction medians need not sum to that number. Native results can vary slightly across runs.

### IA-32 and embedded CPUs

The [ESP32-C3 assembly study](../study/c3_words/README.md) contains all five workloads for RV32IMC, with previous-build comparisons, linked bytes and cycle estimates. Its histogram loop uses four byte loads per word and has the smallest instruction lead over Clang and GCC. The extra loads make the result sensitive to memory latency.

**Stock FTLC cannot directly emit these targets.** The `base` rows in the raw files use the same FTLC-derived frontend and LLVM IR exporter as FTFTLC, with the added target passes off. The switches are `--emit-ia32-base` and `--emit-mcu-base=<cpu>`. This measures the effect of the optimizations with code generation available on both sides. The CSV identifies that baseline as `ftlc+exporter`. The [target guide](../docs/ftftlc.md) lists FTFTLC profile switches. The two compiler paths share the LLVM machine selector, target feature set and linker. ESP32-C3 uses linker relaxation for both paths.

[The cross-target runner](cross.py) counts linked codec instructions from entry through return. Hardware instruction counters were not read on these ten targets. The [IA-32 replay](../study/ia32/replay.cpp) counts a repeated string instruction once, retaining its iteration count separately for cycle modeling. The [MCU tracer](../study/mcu/trace.py) counts guest PC transitions. Xtensa tracing uses one instruction per translation block with chaining disabled. The common startup and verification harness lies outside the counted region. The previous architecture studies include sensitivity estimates for cycles, linked sizes and disassemblies.

## Reproduce

From the repository root, verify the checked-in table and CSV with Python 3.10 or later. This check uses only the standard library and does not compile programs or run emulators.

```sh
python3 benchmarks/report.py
python3 benchmarks/suite/report_suite.py
python3 benchmarks/extended/summary.py
python3 benchmarks/compute/summary.py
python3 study/lx_words/report.py
```

For the full reference setup use Apple Silicon macOS with Xcode command line tools, Homebrew, Python 3.12 and enough disk space for the cross-toolchains. GNU GCC must be a real GCC executable. Use `GCC=/path/to/gcc` if it is not named `gcc-16`.

```sh
brew install gcc llvm lld python@3.12
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh benchmarks/run.sh
```

The script builds both FTFTLC drivers, fetches the pinned IR960 checkout and Espressif tools, then uses local cross-GCC installations or privately unpacks Homebrew bottles. Homebrew versions can change. Each raw results file records tool versions. The full run replaces the local results and regenerates the top-level table and CSV. Local compiler products, emulator logs and downloaded tools stay in `build/`.

After setup, a single rerun can use `python3 benchmarks/apple.py` or `python3 benchmarks/cross.py esp32s3`. Other CPU keys are in the CSV. Use `python3 benchmarks/report.py --write` to refresh the summaries. The [historical studies](../study/README.md) keep their original result sets and variant names for comparison.

The [extension instructions](extended/README.md#reproduction) cover the four new workloads and regeneration of the nine-task dashboard. The core runner below maintains the five-task series separately.

### Short checks and targeted reruns

After setup, run the following from the repository root with the virtual environment active.

```sh
# Compile all four native programs and validate all five workloads without publishing timings.
python3 benchmarks/suite/native_run.py --smoke

# Perform all twenty sustained runs, then measure the additional kernels on the guest targets.
python3 benchmarks/suite/native_run.py
python3 benchmarks/suite/guest_run.py
python3 benchmarks/suite/report_suite.py --write
python3 benchmarks/suite/report_suite.py
```

The smoke check writes temporary data under `build/suite/`. A full native pass replaces `results/sustained.json`. The guest runner accepts target keys for diagnostics, for example `python3 benchmarks/suite/guest_run.py m0 esp32s3`. A partial run writes only into `build/suite/`. Rebuild all targets to refresh `results/kernels.json`. The report checks source and input hashes, compiler versions, warm-up and sample durations, and generated artifacts. The original gzip phase benchmark stays available for encode-only and decode-only analysis.
