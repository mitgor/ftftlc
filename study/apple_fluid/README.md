# Apple Silicon fluid dynamics and 7-Zip

[All results](results.md) · [Standard chart](comparison.svg) · [LZMA chart](lzma.svg) · [CSV](apple.csv) · [Assembly](loops.asm)

The standard suite still contains 15 workloads. The 7-Zip section measures single-threaded LZMA encoding and decoding on the same M4 Max. It uses the SDK's C implementation, so it excludes command-line startup, archive handling, disk throughput and multithreaded compression.

## Findings

On the standard suite, locked FTFTLC recorded lower median CPU time, cycles and retired instructions than FTLC 0.6.2, Apple Clang and GCC on all 15 workloads. The geometric mean CPU speedup over native Apple Clang was **2.14×**. In the five-worker run, fluid took **11.975 µs** per call versus **16.538 µs** for Clang and **16.379 µs** for GCC.

| Same-session comparison | Previous locked | Current locked | CPU change | Cycle change | Instruction change |
|---|---:|---:|---:|---:|---:|
| Fluid, two workers | 12.293 µs | 11.236 µs | −8.60% | −8.60% | −34.67% |
| LZMA encode | 110.764 ms | 106.261 ms | −4.07% | −3.44% | −0.20% |
| LZMA decode | 16.471 ms | 12.606 ms | −23.46% | −23.46% | +20.17% |

The decoder retired more instructions but spent fewer cycles. Selecting the updated values instead of branching on the decoded bit is consistent with that result. The counters here do not isolate branch misses. Encoding had a smaller margin over GCC (2.35%), comparable to the timing variation of the individual builds. Plain FTFTLC and the locked build were within 0.3% of each other on both SDK operations.

## Fluid dynamics

The [D2Q9 channel](../../benchmarks/native10/fluid.c) advances 256 cells through eight time steps. Each cell has one stationary population and four opposing pairs. The [existing vectorizer](../cycles/README.md#arm64-fluid-simulation) packs those pairs across lanes. The new [ARM64 changes](../../src/arch/scatter_slp.h) target the work around the packed arithmetic.

* **Select a loop once per row.** The compiler converts the pure address branches to selects. Where four or more addresses use row-invariant comparisons, a single test can select a copy of the loop with those comparisons resolved. The original loop handles rows that need a boundary check. The interior copy factors the constant stride out of the row and column sum, then hoists the row contribution. The horizontal wrap still depends on the column.
* **Build the direction vectors with lane multiplies.** The old code duplicated each velocity and inserted the exceptional lanes. For a common quotient and constant multiples, `fmul.4s` now multiplies an invariant coefficient vector by a scalar lane. Zero coefficients participate in real multiplies. A sign mask implements explicit negation so the operation also flips the sign of a NaN. Neither the order of the density reduction nor the two divisions changes.
* **Leave successive cells independent.** In development, carrying the next cell's reduction and divisions around the loop reduced instructions but increased cycles on the M4 Max. Apple uses the interior specialization directly. The Cortex-A76 scheduling policy remains separate.

The [disassembly](loops.asm) shows 90 instructions from entry through the back edge of the new interior loop. The old 158-instruction region includes alternatives for opposite boundary cases, so those static lengths cannot measure the runtime saving. The hardware counters include the edges and all eight time steps.

The [differential test](channel.c) runs the unchanged kernel on 12 initial conditions for zero, one, two, seven, eight and seventeen steps. The test compares every output byte with Clang at `-O0 -ffp-contract=off`. The two standard floating-point checks also remain active, with an absolute tolerance of 10⁻⁶ and a separate mass check.

## 7-Zip 26.06

The source archive is [7-Zip 26.06](https://github.com/ip7z/7zip/tree/26.06). The [runner](measure.py) checks its SHA-256 before extraction. It builds the existing [worker](worker.c) with the original `LzmaEnc.c`, `LzmaDec.c` and `LzFind.c`. The [generator](generate.cpp) uses the upstream `Bench.cpp` classes and `GenerateLz(32, 0)`. All toolchains receive `-DZ7_ST -U__aarch64__ -U__AARCH64EL__` to select the same portable C path, because the bootstrap lacks the ARM NEON header needed by the SDK. The compiler targets remain native ARM64 and auto-vectorization is enabled.

Each encode uses compression level 5, a 1 MiB dictionary and 1,114,112 uncompressed bytes. The 451,050-byte result includes five property bytes. The worker encodes without an end marker. The runner verifies the compressed bytes against a pinned hash and reconstructs the LZMA-alone header with the known size for independent Python decompression. Each decoder must consume the full payload, report the expected status and reconstruct every byte. Additional [untimed tests](roundtrip.py) cover periodic, dictionary-distance and pseudorandom input.

**Encoding.** The [paired descent pass](../../src/arch/a64/descent.h) recognizes two arms that store a link and read one of two adjacent children. It hints the child line while comparing bytes, reuses earlier byte loads on paths without intervening effects and selects the addresses. Only the chosen store and load execute, in that order. This matters when a link points into the same pair or the unselected address is inaccessible. The [inliner](../../src/ir/inline.cpp) also allows small, infrequently called loop helpers to expose caller locals for promotion within its budget.

**Decoding.** For unsigned comparisons against a product containing a loaded weight, [if-conversion](../../src/ir/ifconvert.cpp) can lower both updates to a single store. The matched arms must contain only bounded integer arithmetic and one ordinary store each to the same address. In the excerpt, one `cmp` feeds the range, code, index and probability selections. A single `strh` writes the weight. Performing arithmetic from both paths can retire more instructions while saving cycles on unpredictable branches. A decision feeding the next dependent lookup can benefit from branch prediction, so the pass checks for that recurrence.

The [tree](../apple_neon/descent.c) and [weight](../apple_neon/weight_update.c) tests cover aliases, protected pages, volatile links, reversed conditions, extra stores, equality and wraparound.

## Measurement

All compilers use `-O3`. The charts compare FTFTLC with `-lockcputype` against FTLC 0.6.2, Apple Clang 21.0.0 and GCC 16.2.0 with `-mcpu=native`. Results also show plain FTFTLC. The [previous compiler](https://github.com/mitgor/ftftlc/commit/09b7a11fd4acc47592eec41def1048b90c63260a) is the merged PR #39 baseline. Its locked standard worker matches the [previous Apple study](../apple_fir/apple.json) byte for byte.

Each worker warms up for three process CPU seconds and accumulates ten samples of at least two CPU seconds each. Input preparation, compilation and verification are outside the timed interval. CPU time measures user plus system execution of the process. It excludes time descheduled, while frequency, migration and shared resources still affect results. No frequency or affinity was fixed. The [CSV](apple.csv) also gives median wall time per call. Medians use per-invocation values within each sample. MAD is median absolute deviation relative to the median.

* The [standard measurements](apple.json) run five workers together with rotating launch order. [Apple sampling](../../benchmarks/apple/batches.py) synchronizes intervals and accepts batches with at least 99% of instructions on performance cores. The Mac had concurrent load. Between 49.7% and 65.9% of batches qualified, depending on the worker. See the retention and dispersion table before interpreting small differences.
* The [controls](control.json) rerun the previous and current locked fluid workers together using the same filter. Use this pair to assess the change in the compiler. Comparing separate sessions would also measure changes in load.
* A single LZMA call lasts longer than the regular 5 ms placement batches. Both LZMA operations instead use the suite's [whole-process sampler](../../benchmarks/native10/run.py) and include all core placements. Six workers run concurrently. The tables give the performance-core instruction fraction for each. Compare the compilers within an operation. The two operations and the separate fluid control are excluded from all 15-workload aggregates.

## Reproduce

Use the [source build instructions](../../docs/ftftlc.md#building-on-each-host) and Python 3.10 or later. Build the previous commit in a separate worktree and copy its native compiler to `build/before`. Keep the FTLC 0.6.2 bootstrap at `build/ftlc-a64-macos`. The SDK runner can also use an existing matching archive at `build/7z/src.tar.gz`.

~~~sh
sh build-macos.sh
python3 study/prepare.py
sh study/apple_neon/check.sh
python3 study/cpu/check.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
python3 study/apple_fluid/measure.py
python3 study/apple_fluid/roundtrip.py
~~~

Fresh measurements are written to `build/cpu/run.json` and `build/7z/control.json`. To verify the archived results, run `python3 study/apple_fluid/report.py`. Add `--write` to regenerate the charts, CSV and tables from the archive.
