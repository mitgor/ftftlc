# Apple Silicon in FTFTLC 0.6.0

[Results](results.md) · [CPU time and instructions](comparison.svg) · [LZMA](lzma.svg) · [CSV](apple.csv) · [Disassembly](loops.asm)

On the M4 Max, locked FTFTLC recorded lower median CPU time, cycles and retired instructions than FTLC 0.6.2, Apple Clang and GCC on all 15 workloads. Geometric mean CPU speedups were 2.796×, 2.184× and 2.581× respectively.

**Fluid dynamics** took 8.640 µs in the five-worker suite, compared with 17.027 µs for Apple Clang. To isolate the compiler change, the two locked builds also ran side by side. The new loop reduced CPU time from 9.784 to 6.831 µs (−30.18%), cycles by 30.12% and retired instructions by 32.70%. The suite and the pair ran under different load. Even the same binary averaged about 3.02 versus 3.80 cycles per CPU nanosecond, calculated from the median cycles and time per call.

**LZMA decoding** retired 5.37% fewer instructions than PR #41 and used 0.58% less CPU time. The two-worker check found a similar 0.56% time reduction. **Encoding** retired 0.20% fewer instructions. Its time increased by 0.23% with six workers and fell by 0.66% with two. The sign changed and the differences are comparable with sample dispersion, so there is no clear encoding speedup. In the six-worker test locked FTFTLC took less CPU time than the three other compilers for both operations. FTLC and GCC retired fewer instructions on decode.

## Four cells per NEON vector

The [x64 work](../x64_fluid/README.md) showed where the compiler could separate interior rows from boundary rows, and how much extra work packed arithmetic can introduce when results must immediately be split again. On ARM64 the earlier loop used NEON to multiply four coefficients by a single cell's quotient. Each cell still waited on two scalar divides.

The [scatter pass](../../src/arch/scatter_slp.h) can now give each lane its own cell. It requires a fixed trip count divisible by four, consecutive floating-point fields, a known cell stride, disjoint input and output planes, unconditional stores and no live values leaving the loop. It skips this transformation with dynamic rounding. For the channel workload the resulting loop does the following.

1. Load groups of four fields from each of four cells. Two levels of `zip1` and `zip2` transpose these registers. The ninth field uses scalar loads so the last cell needs no padding.
2. Run the same arithmetic in each lane. Two `fdiv.4s` instructions cover the eight scalar divisions, without reciprocal estimates or a reordered reduction. Sign changes use a sign-bit mask.
3. Scatter all 36 values in original cell and field order. The backend can store a lane directly. On short interior rows the compiler unrolls groups under a code size limit, exposing constant column offsets. Boundary rows keep their wraparound logic.

The [assembly](loops.asm) compares the old 90-instruction inner loop for one cell with the first 226 instructions for four cells on the new interior path. These excerpts have different loop overheads. The hardware counters in the results cover all eight time steps including the edges.

## Reusing ARM64 flags in 7-Zip

The x64 pass turned unpredictable probability stores into conditional moves. The existing ARM64 path already used conditional selects. We looked for work those selects shared with nearby arithmetic.

* **Encoding** uses a cyclic index for the match tree. In the excerpt, `subs` gives both the difference and the unsigned condition used by `csel`. This removes a separate comparison before the prefetch.
* **Decoding** subtracts a bound and chooses the next code, range and probability. The [backend](../../src/arch/a64/codegen.cpp) can move an independent difference ahead of a select and reuse its flags when intervening instructions allow it. For an unsigned less-than condition, carry is set when the subtraction needs no borrow. One `adc w22, w24, w24` computes twice the old index plus that bit. The excerpt drops from 22 to 20 instructions. Decoding still depends on the next probability load, so a smaller instruction count need not produce a proportional time saving.

## Code size

Using `size -m` on the locked workers, the native worker’s `__text` section grew from 207,376 to 211,856 bytes (+2.16%). The SDK worker’s shrank from 62,304 to 62,080 bytes (−0.36%). The complete Mach-O files stayed at 265,584 and 116,976 bytes respectively. The native worker contains ten workloads, so this is a whole-worker comparison.

## Measurement and correctness

We compared the [merged PR #41](https://github.com/mitgor/ftftlc/commit/c314282ab5054286c0c3768f325160ccc679ed00) with [the release compiler](https://github.com/mitgor/ftftlc/commit/d455de2cae2031c46ade76e795b71c69fde042da). The previous locked native worker matches the [earlier Apple study](../apple_fluid/apple.json) byte for byte. The benchmark sources, SDK sources and peer compiler hashes match that study.

* The [standard suite](apple.json) runs five workers concurrently in rotating launch order. All use `-O3`. FTFTLC runs both plain and with `-lockcputype`. FTLC 0.6.2, Apple Clang 21.0.0 and GCC 16.2.0 add `-mcpu=native`. After three process CPU seconds of warmup, each worker collects ten samples of at least two CPU seconds each. [Sampling](../../benchmarks/apple/batches.py) accepts batches with at least 99% of instructions on performance cores. The Mac had concurrent load. No affinity or frequency was fixed. Process CPU time omits descheduling but can vary with clock speed and contention. The tables give medians per call and relative median absolute deviations.
* The [controls](control.json) repeat fluid with both locked workers together. They also run six SDK workers concurrently with all placements retained. The [additional pair](paired.json) repeats each SDK operation with just the two locked builds using the standard performance-core filter. A minimum batch of two calls takes longer than the usual 5 ms target. Both SDK runs are separate from the 15-workload aggregates.
* The [7-Zip 26.06 SDK method](../apple_fluid/README.md#7-zip-2606) uses the same portable C source path for every compiler, with native auto-vectorization enabled. One thread per worker processes 1,114,112 bytes at level 5 with a 1 MiB dictionary. Checks include exact compressed bytes, independent decompression and three additional round trips. These measurements exclude the 7z CLI, filesystem and multithreaded archive processing.
* The [regression checks](../apple_neon/check.sh) compare every output byte for 72 channel cases with Clang at `-O0 -ffp-contract=off`. They also cover all 16-bit weights, 32- and 64-bit [carry boundaries](carry.c), and check the emitted NEON divides and add-with-carry instructions.

## Reproduce

Follow the [build guide](../../docs/ftftlc.md#building-on-each-host) on Apple Silicon. Build commit `c314282` in a separate worktree and copy its native compiler to `build/before` in this checkout. Keep the upstream bootstrap at `build/ftlc-a64-macos`. Install GCC 16 and use Python 3.10 or later.

~~~sh
sh build-macos.sh
python3 study/prepare.py
sh study/apple_neon/check.sh
python3 study/cpu/check.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
python3 study/apple_fluid/measure.py
python3 study/apple_cells/paired.py
python3 study/apple_fluid/roundtrip.py
~~~

Fresh runs write `build/cpu/run.json`, `build/7z/control.json` and `build/7z/paired.json`. To verify the archived measurements run `python3 study/apple_fluid/report.py --cells`. Add `--write` to regenerate the tables, CSV and both charts from those archived samples.
