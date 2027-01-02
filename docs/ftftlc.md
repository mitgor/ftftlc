# Using FTFTLC

## Release downloads

[FTFTLC 0.6.0](https://github.com/mitgor/ftftlc/releases/tag/v0.6.0) includes four host archives. Match the archive to the computer that runs the compiler. Compare its SHA-256 with the published `SHA256SUMS` before extracting it. Each package includes a native driver and a separate exporter. The drivers retain the upstream-based build identifier `0.6.2-ftftlc.2`.

## Upstream integration

The source build identifies itself as `0.6.2-ftftlc.2`. Its upstream base is [FTLC 0.6.2](https://github.com/rysana-os/ftlc/releases/tag/0.6.2) at [af021ce](https://github.com/rysana-os/ftlc/commit/af021ce8d042e0b0b31d5b407c3276de04aacd6b). The merge includes the intervening releases since 0.5.9.

| Area | What changed |
|---|---|
| Code generation | [0.5.10](changes/v0.5.10.md) improved ARM64 register allocation across calls, vectorized additional conversions and fixed an AVX2 unsigned comparison. [0.6.2](changes/v0.6.2.md) adds loop and constant evaluation optimizations. |
| C++ | [0.5.11](changes/v0.5.11.md) and [0.6.1](changes/v0.6.1.md) fix declaration parsing and copy construction with a braced argument. |
| Runtime | [0.6.0](changes/v0.6.0.md) introduced [experimental FTL libraries](ftl-libraries.md) including JSON, gzip and Zstandard. The current headers include upstream's HTTP and TLS resource limits. |
| Build cache | Related commands can share compiled functions. FTFTLC keeps its cache separate and includes resolved Linux ARM64 CPU features in the cache keys. To audit reuse, set `FTLC_CACHE=1` and `FTLC_CACHE_VERIFY=full` and compile twice. |

FTFTLC keeps its own drivers, ARM64 and x64 passes, Raspberry Pi 5 defaults, ILP32 exporter and release workflow. The upstream CUDA and TypeScript sources remain in the tree. The standard scripts do not build those tools. FTFTLC disables the upstream install and upgrade commands to prevent replacement of the fork.

The ARM64 backend uses a separate encoding bit for FTFTLC operations. This keeps dot products distinct from floating-point widening and keeps table lookups distinct from upstream intrinsics. The byte reducer handles counts, sums and products separately. The escape pass recognizes either a shifted mask or a shifted word, while retaining the table and overlap checks. On ARM64 with CRC support, the compiler recognizes the IEEE CRC table before loop vectorization and checks the consumer again after unrolling. This preserves hardware CRC instructions in gzip.

After building on macOS or Linux, run `sh study/upstream/check.sh` for the [language and library tests](../study/upstream/release.cpp) and [vector checks](../study/upstream/lanes.c). On Windows compile and run those same files with `build/ftftlc.exe -O3`. On macOS the script also checks for dot products and floating-point conversions in the same executable and reruns the test with dot products disabled.

The [0.5.0 benchmarks](../study/release05/results.md) compare the release with FTLC 0.6.2, Clang and GCC on three hosts. The [previous benchmarks](../study/windows/results/summary.md) record earlier compilers. Use the linked commits to reproduce those measurements, including the historical 0.5.9 Windows benchmark bootstrap. For new source builds use the commands below.

## Building on each host

The entry points below build the native driver and optionally pass compiler arguments through to it. Run the command for your system from the checkout root. Omit the arguments after the script name to build only. The first run downloads the host's FTLC 0.6.2 bootstrap and checks its SHA-256 against [checksums.txt](../checksums.txt). The resulting FTFTLC executable has its own hash.

```sh
# Apple Silicon macOS
sh build-macos.sh -O3 hello.c -o hello

# Linux on x86-64 or ARM64
sh build-linux.sh -O3 hello.c -o hello
```

The [macOS](../build-macos.sh) and [Linux](../build-linux.sh) scripts share [build.sh](../build.sh). Both produce `build/ftftlc` and the separate `build/ftftlc-ilp32` exporter. For offline use, place the verified bootstrap at `build/ftlc-a64-macos`, `build/ftlc-a64-linux` or `build/ftlc-x64-linux` before building.

```powershell
# Windows x64, from a 64-bit PowerShell session
./build-windows.ps1 -Compile @('-O3', 'hello.c', '-o', 'hello.exe')
./hello.exe
```

The [Windows script](../build-windows.ps1) produces the native driver `build/ftftlc.exe`. Run `./build-windows.ps1 -ExportILP32` to also build `build/ftftlc-ilp32.exe` with the same options used for the Windows release package. To use an existing upstream x64 Windows release, pass `-Bootstrap ./ftlc.exe`. It must match the pinned checksum. The default cache location for the downloaded bootstrap is `build/ftlc-x64-windows.exe`. The x64 host requires AVX2 and BMI2. The Windows build uses the experimental host runtime.

To test a build without a sample program, compile [the edge cases](../study/windows/verify.c) at `-O3` in place of `hello.c` and run the output. The [native study](../study/windows/README.md) details the Windows and Apple optimizations.

## CPU tuning in source builds

Use `-mtune=native` for local cache tuning or `-lockcputype` when every deployment machine supports the target instructions. A locked build can require CPU and OS features absent on another machine. The flag leaves thread scheduling to the OS. Both options are included in 0.6.0.

```sh
build/ftftlc --detect-cpu --export-profile=local.json
build/ftftlc -O3 -lockcputype -mcpu-profile=local.json hello.c -o hello
```

The [CPU profile guide](../study/cpu/README.md) covers Windows and Linux x64, Apple Silicon, named presets, calibration and [native performance](../study/cpu/results.md).

On Apple Silicon, `-O3` checks for mirrored eight- and sixteen-tap unsigned FIR coefficients before selecting a NEON loop with paired loads. For eligible base-128 decoders it uses ARM64 bitfield inserts and a separate exit for each encoded length. The [Apple native study](../study/apple_fir/README.md) compares both FTFTLC modes with FTLC 0.6.2, Apple Clang and GCC at `-O3 -mcpu=native`.

On Apple Silicon, `-O3` can group four adjacent cells into NEON lanes when a floating-point loop reads and writes separate planes. The compiler preserves scalar store order and specializes short interior rows. It can also reuse unsigned subtraction flags in conditional updates. The [Apple Silicon study](../study/apple_cells/README.md) covers all 15 standard workloads and separate 7-Zip LZMA tests. The [previous study](../study/apple_fluid/README.md) explains tree traversal and probability updates.

On Windows and Linux x64, source builds at `-O3` can process 32 unsigned FIR outputs at a time with two AVX-512 vectors. A runtime check for mirrored coefficients halves the multiplies in eligible 8- and 16-tap loops. Use `-mno-avx512f` to retain the AVX2 filter path. The default varint decoder uses separate exits for one through five bytes. With `-lockcputype` and an AVX-VNNI + BMI2 profile, the compiler can pack payload bits with `PEXT`. Use `-mno-bmi2` to disable that path. The [x64 study](../study/x64_pair/README.md) includes assembly, reordered inputs and comparisons with native Clang, GCC and FTLC 0.6.2 on Windows and Ubuntu under WSL 2.

The [x64 fluid and 7-Zip study](../study/x64_fluid/README.md) covers the next optimization pass. At `-O3`, the compiler can separate interior scatter rows from boundary rows, multiply four scaled copies of a quotient in parallel and replace eligible conditional probability stores with a single selected store. These optimizations are available with or without a CPU lock.

## Raspberry Pi 5

Build the [Pi 5 driver](../study/rpi5/README.md) with `sh build.sh --rpi5` on any of the three Unix hosts above. The compiler runs on the build host and targets 64-bit Linux on Cortex-A76. Use `build/ftftlc-rpi5 -O3 hello.c -o hello`. The usual Linux ARM64 driver also supports `build/ftftlc -O3 -mcpu=rpi5 hello.c -o hello`. The macOS and Linux downloads include the Pi 5 driver. Use `./ftftlc-rpi5` from the extracted directory.

## Native compiler

The [original Windows byte-loop optimizations](https://github.com/mitgor/ftftlc/blob/v0.3.0/study/windows/packed.md) ship in 0.3.0. At `-O3`, eligible loops use AVX2 for paired derivatives, signed byte dot products and absolute differences. The compiler can also group translated polynomial updates in fours and expand constant bitmap tests to byte lookups. A guarded path packs one- or three-byte output sequences into a table when the source and destination ranges are disjoint. For 32-byte signed dot products the Windows executable checks for AVX-VNNI at startup and selects a `VPDPBUSD` loop when available. On CPUs with both AVX-VNNI and AVX-512 VNNI, the compiler can process eight blocks per trip when the OS saves the full vector state. Use `-mno-avx512f` to omit this wider path or `-mno-avxvnni` to keep only the AVX2 path. All three handle signed inputs down to −128. The [Q8 comparison](../study/windows/results/summary.md#windows-q8-instruction-sets) measures all three paths on the same CPU.

Release 0.4.0 includes the [newer Windows x64 byte loops](../study/windows/packed.md). On CPUs with the wider dot product path, the compiler loads the signed-dot correction and lane order once per guarded loop. It can widen 32 adjacent pixel differences together and load the interleave indices directly with RIP-relative addressing. A 64-byte expansion loop also requires AVX-512 VBMI, VBMI2 and POPCNT. Its 448-byte table supplies the classification, digits, prefix and packing controls. Masked stores write exactly the selected output bytes. A full final vector can bypass scalar cleanup when only the final output cursor is live. Use `-mno-avx512f` to skip all three wide paths or `-mno-avx512vbmi2` to disable byte compression alone. The [Zen 5 comparison](../study/windows/results/summary.md#windows-zen-5-comparison) shows the default and forced AVX2 paths side by side.

The [0.5.0 x64 descent fix](../study/release05/README.md#windows-heapsort) keeps upstream prefetch hints on large trees and restores the branch path at 2,304 nodes or fewer.

After 0.5.0, the x64 backend [introduced a two-child loop and four-block AVX-512 SAD](../study/windows/descent/README.md). The [next Windows pass](../study/windows/leaf/README.md) handles an unpaired child directly and shortens the memory operands for SAD when both input planes fit the signed displacement range. The [15-workload comparison](../study/windows/leaf/results.md) includes timings, instruction estimates and a separate comparison against the previous Windows build.

The [Windows x64 blend](../study/windows/blend.md#alpha-compositing) processes 128 pixels per trip on the guarded AVX-512BW path, then 16 pixels at a time. The compiler centers the channels at load time and obtains the two sets of alpha weights directly from the foreground. AVX2 handles groups of eight and four, leaving at most three pixels for scalar cleanup. All three vector widths use saturating packing to set alpha to 255. In-place and backward writes are safe. The smallest positive distance from either input to the output limits the vector width. A gap of 16–31 bytes permits four pixels at a time, 32–63 bytes permits eight, and 64 bytes or more permits sixteen on a supported CPU. Closer forward overlaps retain scalar order.

The [Windows record pass](../study/windows/blend.md#key-value-lookup) groups 32 queries under a single loop test. As on [Apple Silicon](../study/apple_adaptive/README.md#key-value-lookup), the compiler checks the distance between query and output arrays before reading keys in batches. Windows uses four keys per batch. For multiply-and-shift hashes it schedules three independent indices alongside the first record load. Record reads stay in order with result stores. A guarded 64-bit load fetches the key and payload together. After a collision, one bounds check can cover 12 more records using constant displacements from the scaled index, or ten on tables smaller than 64 slots. A masked step handles wraparound.

Windows x64 at `-O3` can group guarded byte-to-integer updates for fixed radices and specialize small masked probe loops over pairs of 32-bit words. [Windows assembly and checks](../study/windows/README.md) cover the exit conditions, collision paths and code-size tradeoffs. The [native suite](../benchmarks/README.md#standard-native-suite) includes the ten original tasks and five additional C and C++ kernels.

The Apple Silicon build combines the ARM64 table, packed-field, helper-sharing and unrolling passes. Use `build/ftftlc --version` and `build/ftftlc help all` to inspect it. The compiler defines `__FTFTLC__` and keeps `__FTLC__` and the existing `FTLC_*` environment variables for compatibility. Its default cache lives in `$XDG_CACHE_HOME/ftftlc` or `~/.cache/ftftlc`. Update from this repository and rebuild. The upstream self-updater and tool installer are disabled to avoid replacing the fork.

```sh
printf '#include <stdio.h>\nint main(void) { puts(__VERSION__); }\n' > build/version.c
build/ftftlc -O3 build/version.c -o build/version
build/version
```

At `-O3` on Apple Silicon the compiler can vectorize a contiguous integer sum of products across neighboring outputs. It can also split a byte histogram across four counter arrays when it proves the full 256-bin initialization and checks the input range for overlap. The latter transformation adds 3 KiB of stack per invocation in the reference program, including calls that take the scalar path. For stack-constrained code, check the generated frame size. The [ARM64 study](../study/word_loops/README.md) includes the loop disassemblies, limits and results.

After 0.5.0, the Apple Silicon backend checks for both children before issuing adjacent heap loads. A single ARM64 comparison selects the key, index and next child position. For 256-byte sums of absolute differences with proven static capacity, a post-indexed NEON load advances one input while the second uses paired loads. See the [M4 Max assembly and measurements](../study/apple_descent/README.md) and the [15-workload results](../study/apple_descent/results.md).

The current macOS ARM64 build also recognizes bounded child selection, quoted byte scans and reflected IEEE CRC table initialization. The [Apple Silicon study](../study/apple_scan/README.md) shows the generated assembly, code size and results. The [lookup and decimal study](../study/apple_probe/README.md) covers scaled byte offsets in linear probing and guarded unrolling for radix accumulation. Build from source for these changes.

The [earlier M4 Max study](../study/apple_neon/README.md) covers three macOS ARM64 optimizations added after 0.2. The compiler shares vector differences across two bounded outputs, stores each group of four 32-byte dot products early, and groups translated polynomial byte updates into a single multiply-add. That build used 4 KiB of read-only weights for a shorter dependency chain.

The [Apple packed arithmetic study](../study/apple_packed/README.md) shows how the compiler folds doubling into halfword multiply-accumulates and combines range checks for symmetric rows. For 32-byte dot products, a length guard proving at most 15 blocks lets the compiler choose a four-result loop. The [standard measurements](../study/apple_packed/results.md) and short-loop diagnostic are reported separately.

For guarded polynomial loops, the [Apple ARM64 hash update](../benchmarks/apple/hash/README.md) at `-O3` reads four bytes in one unaligned load. It shares the scalar lookup table, stores three weighted tables and uses a final in-bounds word to finish one to four bytes without a scalar tail loop. This needs 3 KiB of weights and 20 bytes of powers in addition to the scalar table. Short fields keep the byte loop. If the compiler cannot prove the bounds or the loop exposes additional values, it retains a scalar exit.

The ARM64 byte reducer uses NEON dot products for matching signed or unsigned byte products, byte sums and absolute differences with 32-bit accumulation. Apple Silicon enables this by default. To disable it, pass `-march=armv8-a+nodotprod`. Linux ARM64 keeps its portable default. Pass `-march=armv8-a+dotprod` for deployments that provide `HWCAP_ASIMDDP`.

On Apple ARM64, `-O3` also vectorizes bounded byte windows, batches short dot reductions and simplifies byte classification in eligible loops. For signed and unsigned 32-byte dots with large, statically disjoint arrays and a proven count bound, the [Apple loop](../benchmarks/apple/q8-full-stream/README.md#assembly) produces 16 results per iteration. A [four-register NEON load](../benchmarks/apple/q8-wide/README.md) reads the first two blocks of one plane. Each iteration preloads the next pair before storing 16 results and carries the pair across the branch. A separate final group consumes the last pair without reading ahead. Inputs of 16 through 31 blocks go from the preload straight to this group.

One block takes a direct path. Two or three blocks start with a [direct pair](../benchmarks/apple/q8-middle/README.md#two-and-three-blocks) and share the last odd result with the cleanup path. If 15 blocks remain after the final group, the [longest remainder](../benchmarks/apple/q8-pairs/README.md#at-31-blocks) streams seven pairs per input plane and reads the last block separately. It still reduces the last three results together. A [standalone 15-block input](../benchmarks/apple/q8-fifteen/README.md#what-changed-in-the-assembly) loads the first pair of blocks from the original base and joins the same finish at the second pair. Other remainders and inputs of four through 14 blocks use [groups of eight, four, two and one](../benchmarks/apple/q8-middle/README.md#remainders-and-full-trips). The [eight-block group](../benchmarks/apple/q8-short-loads/README.md#eight-block-load-order) starts six blocks from the second plane and reads the last two after consuming the first pair. It uses four four-register loads and eight paired loads. Four blocks still use [fixed offsets](../benchmarks/apple/q8-eight/README.md#fixed-offset-loads) on both planes. Each group can exit immediately after the store. The [earlier cleanup code](../benchmarks/apple/q8-loads/README.md) handles quartets, a pair and an odd final sum without reading or writing beyond the requested length. The [original Q8 scheduling study](../benchmarks/apple/q8/README.md) compares register use, instruction count and cycles.

For long fixed-size absolute differences it pairs input loads and accumulates the alternating vectors independently. The [FFmpeg SAD study](../benchmarks/apple/sad/README.md) shows how the 256-byte path loads 64 bytes from each plane and reverses the order of the two load pairs on the second plane. It compares all three schedules on the same input. The [Q8 and SAD analysis](../benchmarks/compute/blocks.md) explains when distinct arrays allow a shorter overlap check and when the original loop must run. The [assembly comparison](../benchmarks/compute/assembly.md) shows the generated loops and their fallback conditions. The [compute study](../benchmarks/compute/README.md) covers target selection, generated instructions and reproducible C and C++ benchmarks.

In bounded byte windows with interleaved results, the Apple ARM64 backend can seed a gradient with a positive unit term and subtract before accumulating doubled differences. The [Sobel assembly study](../benchmarks/apple/sobel/README.md) shows how the compiler moves the NEON multiplier outside the row loop. The [range check pass](../study/apple_pair/README.md) also moves the range limit out of the loop when the stride is invariant. It tests a biased address difference modulo 2⁵⁶ to account for pointer tags. The [paired load schedule](../study/apple_release/README.md#sobel) pairs adjacent windows, moving the last pair back together to stay inside the row. The [row guard](../study/apple_compress/README.md#sobel) uses the carry flag from advancing the output index to check for unsigned overflow.

On macOS ARM64, `-O3` recognizes loops that copy a byte or emit a prefix and two digits selected by an immutable bitmap and alphabet. For disjoint buffers of at least 40 input bytes and at most eight distinct nonempty high-nibble rows, the [NEON expansion loop](../study/apple_compress/README.md#nginx-escaping) classifies 16 inputs at once. An 8 KiB table controls the placement of literals, prefixes and digits through two-register `TBL` operations. The packed scalar path handles the suffix and other bitmaps. It reads eight bytes with one unaligned load, extracts table indices directly from the 64-bit register and advances the output cursor in pairs. A seven-bit alphabet allows packed length addition. Other alphabets use independent lengths. A range check keeps overlapping buffers on the scalar path. The [URI escape study](../benchmarks/apple/README.md) explains the bounds checks and compares generated code with Apple Clang and GCC.

For eligible RGBA loops on Apple Silicon, the [packed NEON blend](../study/apple_adaptive/README.md#alpha-compositing) processes 128 pixels per main loop iteration in eight groups of 16. In each group, two four-register `LD1` loads and one `ST1` store advance the three pointers by 64 bytes when registers are consecutive. The cleanup loops handle 16 pixels and then four pixels at a time. The compiler compares the forward byte distances to both input planes. A positive gap of 16–63 bytes uses four-pixel NEON throughout. A gap of 1–15 bytes requires scalar iteration. Exact in-place and backward writes are safe. The last zero to three pixels use scalar code. The backend expands the four shuffle indices with two self-zips.

For eligible linear probes, [grouped lookup](../study/apple_adaptive/README.md#key-value-lookup) checks the loop bound once per 256 queries for packed tables of at least 256 slots, or every 64 queries for smaller groups. A single range test covers 16 constant-offset retries for packed tables with at least 64 slots. Smaller eligible tables keep 11 retries. The allocator tries to keep the first record and the retry results in the same register. Each still checks whether the preceding key ended the search. Near the end of the table, a masked step handles wraparound. When the aligned table and trailing queries occupy the same word array and the query index cannot wrap, the compiler can read a key and payload together. The compiler can read eight query words together when no store reaches a later key in that batch. A forward gap of 1–31 bytes selects the original loop. Record loads still follow all earlier stores. The original word accesses handle short groups, possible wrap and insufficient alignment.

The [standard native suite](../benchmarks/README.md#standard-native-suite) includes 15 workloads. On macOS, run `sh benchmarks/run.sh --native --smoke` to validate the build or omit `--smoke` to measure it. The [P-core study](../benchmarks/apple/q8-full-stream/merged/results.md) reports core placement, time, cycles and instructions for every workload.

The 0.6.0 packages passed native smoke tests on macOS ARM64, Windows x64, Linux x64 and Linux ARM64. The exporter emitted LLVM IR for each listed target on each host. The [0.6.0 measurements](../study/apple_cells/README.md) cover Apple Silicon. The [0.5.0 measurements](../study/release05/README.md) cover Windows x64, Apple Silicon and Raspberry Pi 5. The [inherited build notes](build.md) describe their target conventions. Inherited examples use the original compiler name and original release assets.

## Experimental ILP32 exporter

The [exporter](../src/arch/ia32/export.cpp) consumes optimized FTFTLC IR, reusing a 32-bit WASI frontend layout. It emits textual LLVM IR with target-specific assembly where pattern proofs apply. The selected processor must also be passed to the matching LLVM machine backend. Link the object with the correct ABI, startup code and linker script. The exporter is intended for freestanding little-endian integer kernels with 32-bit arguments, ordinary byte-addressable memory and naturally aligned word buffers. It does not supply a target SDK, board support package or a general C++ runtime for these processors.

| Processor | Option for the benchmark | Other profiles |
|---|---|---|
| 80386, 80486, Pentium | `--emit-ia32=i386`, `i486` or `pentium` | `--emit-ia32-small`, `--emit-ia32-tiny` |
| ESP32, ESP32-S3 | `--emit-mcu-fast=esp32` or `esp32s3` | `--emit-mcu-compact`, `--emit-mcu-size` |
| ESP32-C3 | `--emit-mcu-fast=rv32imc` | `--emit-mcu-compact`, `--emit-mcu-tiny` |
| nRF51, nRF52 | `--emit-mcu=m0` or `m4` | `--emit-mcu-small`, `--emit-mcu-tiny` |
| nRF5340 application, nRF54L15 main | `--emit-mcu=m33` | `--emit-mcu-small`, `--emit-mcu-tiny` |
| nRF5340 network | `--emit-mcu=m33net` | `--emit-mcu-small`, `--emit-mcu-tiny` |

Append `=<cpu>` to the other profile names. The Cortex-M33 network configuration disables DSP. The full benchmark harness needs more than 16 KiB of RAM, so the M0 result is a CPU comparison and cannot be deployed unchanged on a 16 KiB board.

### Example assembly generation

After [preparing the benchmark](../benchmarks/README.md), use the matching Espressif LLVM tools for Xtensa.

```sh
build/ftftlc-ilp32 -S -O3 --emit-mcu-fast=esp32s3 build/codec.c > build/s3.ll
build/mcu/esp-clang/bin/llc -O3 -mcpu=esp32s3 -relocation-model=static -filetype=asm build/s3.ll -o build/s3.s
```

For the 80486, use a standard LLVM installation with the X86 backend.

```sh
build/ftftlc-ilp32 -S -O3 --emit-ia32=i486 build/codec.c > build/i486.ll
"$(brew --prefix llvm)/bin/llc" -O3 -mcpu=i486 -relocation-model=static -filetype=asm build/i486.ll -o build/i486.s
```

See the [IA-32](../study/ia32/measure.py), [RV32IMC](../study/c3/measure.py) and [ARM and Xtensa](../study/mcu/compile.py) scripts for exact object generation and link flags.
