# Gzip benchmark protocol

The [main table](../readme.md#gzip-instruction-counts) compares compiler output on eleven target configurations. The [CSV](results/instructions.csv) gives encode, decode and combined instruction counts for each of the 44 builds. Its last column is `100 × (1 − FTFTLC instructions / comparison instructions)` for the same target. Positive values mean FTFTLC used fewer instructions.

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

**Stock FTLC cannot directly emit these targets.** The `base` rows in the raw files use the same FTLC-derived frontend and LLVM IR exporter as FTFTLC, with the added target passes off. The switches are `--emit-ia32-base` and `--emit-mcu-base=<cpu>`. This measures the effect of the optimizations with code generation available on both sides. The CSV identifies that baseline as `ftlc+exporter`. The [target guide](../docs/ftftlc.md) lists FTFTLC profile switches. The two compiler paths share the LLVM machine selector, target feature set and linker. ESP32-C3 uses linker relaxation for both paths.

[The cross-target runner](cross.py) counts linked codec instructions from entry through return. Hardware instruction counters were not read on these ten targets. The [IA-32 replay](../study/ia32/replay.cpp) counts a repeated string instruction once, retaining its iteration count separately for cycle modeling. The [MCU tracer](../study/mcu/trace.py) counts guest PC transitions. Xtensa tracing uses one instruction per translation block with chaining disabled. The common startup and verification harness lies outside the counted region. The previous architecture studies include sensitivity estimates for cycles, linked sizes and disassemblies.

## Reproduce

From the repository root, verify the checked-in table and CSV with Python 3.10 or later. This check uses only the standard library and does not compile programs or run emulators.

```sh
python3 benchmarks/report.py
```

For the full reference setup use Apple Silicon macOS with Xcode command line tools, Homebrew, Python 3.12 and enough disk space for the cross-toolchains. GNU GCC must be a real GCC executable. Use `GCC=/path/to/gcc` if it is not named `gcc-16`.

```sh
brew install gcc llvm lld python@3.12
python3.12 -m venv build/venv
. build/venv/bin/activate
python3 -m pip install -r study/requirements.txt
sh benchmarks/run.sh
```

The script builds both compilers, fetches the pinned IR960 checkout and Espressif tools, then uses local cross-GCC installations or privately unpacks Homebrew bottles. Homebrew versions can change. Each raw results file records tool versions. The full run replaces the local results and regenerates the top-level table and CSV. Local compiler products, emulator logs and downloaded tools stay in `build/`.

After setup, a single rerun can use `python3 benchmarks/apple.py` or `python3 benchmarks/cross.py esp32s3`. Other CPU keys are in the CSV. Use `python3 benchmarks/report.py --write` to refresh the summaries. The [historical studies](../study/README.md) keep their original result sets and variant names for comparison.
