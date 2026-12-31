# Apple Silicon byte arithmetic and application workloads

[All 15 workloads on Windows and Apple Silicon](../../study/windows/results/summary.md) · [Windows x64 assembly and AVX2 comparison](../../study/windows/bytes.md) · [Q8 and SAD analysis](blocks.md) · [Standard native suite](../README.md#standard-native-suite) · [Earlier assembly comparison](assembly.md) · [C kernels](kernels.c) · [C++ kernels](kernels.cpp) · [Independent references](fixtures.py)

## M4 Max performance-core run

The [latest standard run](../apple/hash/results.md) measures all 15 workloads with at least 99% P-core instructions in each selected batch. The [NGINX hash study](../apple/hash/README.md) compares the packed input loads and final partial group against the prior four-byte loop and the scalar Clang and GCC implementations.

In the [Q8 study](../apple/q8/README.md), FTFTLC stored each group of four results earlier. The lead in median CPU time rose from 1.77% to 2.75% against Clang and from 1.61% to 2.59% against GCC.

The [earlier URI run](../apple/results.md) qualified entire two-second intervals. The [NGINX escape study](../apple/README.md) compares the packed byte expansion loop with the previous FTFTLC, Apple Clang and GCC assembly. The measurements below predate that change.

## Earlier M4 Max block reduction run

[Median CPU time, cycles, variability and scheduling](results/blocks.md) · [Raw samples and hashes](results/blocks.json) · [Measured assembly](results/asm/blocks.asm)

The five application kernels are part of the 15-task standard suite. This follow-up compares them with the [first tuned compiler](https://github.com/mitgor/ftftlc/commit/c13fd532fd427a6f0800f95fa899fc8d70b8da92) and the other compilers in the same run. Times are median process µs per call at `-O3`. The Mac was heavily loaded. All Q8 instructions and most SAD instructions ran on efficiency cores. Compare compilers within a row.

| Workload | FTFTLC | Prior FTFTLC | Clang | GCC | Time saved vs faster of Clang and GCC |
|---|---:|---:|---:|---:|---:|
| llama.cpp Q8 | 0.3333 | 0.3422 | 0.5269 | 0.4035 | 17.4% |
| OpenCV Sobel | 3.9393 | 3.9368 | 12.9839 | 12.8874 | 69.4% |
| FFmpeg block SAD | 0.3059 | 0.4084 | 0.6633 | 0.3906 | 21.7% |
| NGINX hash | 7.5523 | 7.5857 | 12.8149 | 12.9110 | 41.1% |
| NGINX escape | 14.6251 | 14.7253 | 14.8341 | 17.4866 | 1.4% |

NGINX escaping was effectively tied with Clang. The 1.4% difference was smaller than the 4.8% median absolute deviation for FTFTLC.

The [intermediate run](results/paired.md) used the same control and mostly performance cores. The [block study](blocks.md) explains why the time changes vary with core placement. The historical results below use their own matched controls.

## First tuning run

[Tables](results/tuned.md) · [Raw samples and hashes](results/tuned.json)

The first tuned Apple ARM64 build had the lowest median process CPU time of the five compilers on all five workloads in the M4 Max run. Against the faster of Apple Clang 21 and GCC 16.2, FTFTLC used **69.7% less time for Sobel**, **14.2% less for NGINX header hashing** and **9.0% less for URI escaping**. Q8 and SAD led by 3.0% and 4.6%. The [assembly study](assembly.md) explains the smaller margins and why the SAD loop stayed unchanged.

## First study, before the current tuning

[Original tables](results/summary.md) · [Original raw samples](results/apple.json)

On the M4 Max, the first byte reduction pass used **76.1% less process CPU time** for 256 quantized dot products and **29.7% less** for 32 image block comparisons than [the previous compiler](https://github.com/mitgor/ftftlc/commit/b74e4a827d623bb9607af54f5b68daeead07cf83). The measurements cover small CPU kernels on resident data. They cannot establish inference throughput, video frame rates or HTTP requests per second.

| Task | Prior FTFTLC (µs) | First pass (µs) | Change in retired instructions |
|---|---:|---:|---:|
| Q8 dot | 0.5648 | 0.1347 | −64.0% |
| Sobel | 3.4805 | 3.5071 | <0.1% |
| Block SAD | 0.1851 | 0.1302 | −37.6% |
| NGINX header hash | 3.9709 | 3.9175 | <0.1% |
| NGINX URI escape | 4.7260 | 4.7322 | <0.1% |

GCC and Clang still led Q8 at 0.1282 and 0.1303 µs. FTFTLC had the lowest median time on block SAD, where GCC retired fewer instructions. Sobel and both NGINX changes are smaller than the observed median absolute deviations. Their instruction counts barely moved. The first pass targeted reductions, while those tasks write gradients, update a dependent hash or produce variable-length output.

## What runs

We screened non-fork GitHub repositories with over 40,000 stars in [C](https://github.com/search?q=language%3Ac+stars%3A%3E40000+fork%3Afalse&type=repositories&s=stars&o=desc) and [C++](https://github.com/search?q=language%3Ac%2B%2B+stars%3A%3E40000+fork%3Afalse&type=repositories&s=stars&o=desc). Stars measure interest. We selected three projects with distinct CPU-bound loops that fit the compiler and added NGINX separately for server work. These are independent implementations of the algorithms with fixed workloads, without upstream dependencies or hand-written SIMD.

| Project and algorithm | One call | Independent check |
|---|---|---|
| llama.cpp [Q8_0 dot product](https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-cpu/arch/arm/quants.c) in C++ | 256 pairs of [32 signed bytes](https://github.com/ggml-org/llama.cpp/blob/master/ggml/src/ggml-common.h). Return each integer sum before applying block scales. | Python signed unpacking and integer sums |
| OpenCV [Sobel derivatives](https://github.com/opencv/opencv/blob/4.x/modules/imgproc/src/deriv.cpp) in C++ | Both unnormalized 3×3 derivatives for 62×62 interior pixels of a 64×64 grayscale image | Direct convolution with two nine-element masks |
| FFmpeg [pixel SAD](https://github.com/FFmpeg/FFmpeg/blob/master/libavutil/pixelutils.c) in C | Sum absolute differences for 32 pairs of packed 16×16 byte blocks | Python absolute differences followed by block sums |
| NGINX [ngx_hash_key_lc](https://github.com/nginx/nginx/blob/master/src/core/ngx_hash.c) in C | Lowercase 512 length-prefixed HTTP field names and compute each [base-31 hash](https://github.com/nginx/nginx/blob/master/src/core/ngx_hash.h) modulo 2⁶⁴ | Python byte lowercasing and explicit polynomial powers |
| NGINX [ngx_escape_uri](https://github.com/nginx/nginx/blob/master/src/core/ngx_string.c) in C | Percent-encode 8 KiB in URI component mode with uppercase hex. Input includes every byte value, reserved characters and UTF-8. | Python `quote_from_bytes(safe="")`, length and all output bytes |

NGINX measures only CPU work on bytes already in memory. There is no socket, HTTP parser, TLS, disk access or upstream server in the kernels. The two tasks exercise different costs, so the report keeps them separate.

## Apple Silicon and Linux

[Fedora Asahi Remix](https://asahilinux.org/fedora/) lists M1 and M2 Macs. The [NixOS Apple Silicon module](https://github.com/nix-community/nixos-apple-silicon) also builds on Asahi's kernel and m1n1. The [Asahi boot guide](https://github.com/AsahiLinux/docs/blob/main/docs/alt/boot-process-guide.md) describes the bootloader, device trees and kernel integration. The relevant interface for ordinary compiled programs is the OS CPU feature contract.

* **macOS ARM64.** [LLVM's Apple CPU definitions](https://github.com/llvm/llvm-project/blob/main/llvm/lib/Target/AArch64/AArch64Processors.td) map M1 to A14, which includes [Armv8.4-A dot products](https://github.com/llvm/llvm-project/blob/main/llvm/lib/Target/AArch64/AArch64Features.td). Apple Clang 21 defined `__ARM_FEATURE_DOTPROD` for `-mcpu=apple-m1` through `apple-m4`. Its Int8 matrix multiply macro was absent for M1. On the test M4 Max, [Apple's capability query](https://developer.apple.com/documentation/kernel/1387446-sysctlbyname/determining_instruction_set_characteristics) `sysctl -n hw.optional.arm.FEAT_DotProd` returned 1. FTFTLC enables dot products for its Apple Silicon target by default. Use `-march=armv8-a+nodotprod` for a control.
* **Linux ARM64.** The same binary format also runs on older ARMv8 systems. Linux advertises [HWCAP_ASIMDDP](https://docs.kernel.org/arch/arm64/elf_hwcaps.html) as [bit 20 of AT_HWCAP](https://github.com/torvalds/linux/blob/master/arch/arm64/include/uapi/asm/hwcap.h). FTFTLC leaves dot products off by default. Use `-march=armv8-a+dotprod` only when the deployment CPU supports it. The compiler option is a target promise, with no runtime dispatch. The benchmark checks the local capability before accepting `--dotprod`. The last explicit extension in one option wins.

Linux verification ran on an ARM64 Linux VM on the Mac (OrbStack, GCC 15 container). The regression executable contained zero dot instructions with the default ARMv8-A target, 14 with `+dotprod`, and zero with `+dotprod+nodotprod`. All three passed. All five benchmark oracles passed with FTFTLC and GCC in both Linux modes. The published timings are native macOS only. We did not install or time bare-metal Asahi Linux.

## Compiler changes

The [byte reducer](../../src/arch/a64/vectorize_bytes.h) recognizes a 32-bit add recurrence over two contiguous byte loads of equal signedness. It checks induction, addresses and escaping values. Existing trip guards and scalar remainders handle short or incomplete vectors. The matcher rejects mixed extensions, stores and 64-bit dot accumulators. The [Arm intrinsics reference](https://arm-software.github.io/acle/neon_intrinsics/advsimd.html) describes how `SDOT` and `UDOT` accumulate four groups of four byte products into four words. Each product fits in 32 bits and the final low word is invariant under regrouping modulo 2³². A wider result could lose carries.

Long loops use two independent accumulators. A fixed 32-byte dot feeds two instructions into one accumulator to avoid extra moves and a vector addition. The first Apple build used this sequence for Q8. It remains in the [fallback for short or overlapping inputs](results/asm/ftftlc.asm#L93).

```asm
movi.2d v16, #0000000000000000
ldp     q17, q18, [x10]
ldr     q19, [x10, #0x2000]
sdot.4s v16, v17, v19
ldr     q17, [x10, #0x2010]
sdot.4s v16, v18, v17
addv.4s s16, v16
fmov    w10, s16
```

The [SAD vectorizer](../../src/ir/vectorize.cpp) uses `UABD` to form absolute byte differences and `UDOT` with a vector of ones to sum them. Plain byte sums skip the subtraction. A single `ADDV` reduces the four words. The existing widening path handles 64-bit sums. [Regression checks](check.c) cover lengths 0–257, alignment offsets 0–15, identical inputs, near-wrap initial values, long inputs, mixed extensions, multiple reductions and nonzero starting indices.

## Reproduce

For the latest five-way comparison, follow the [control build and disassembly steps](blocks.md#reproduce). To include the original ten workloads as well, run `sh benchmarks/run.sh --native` from the repository root. The standard commands below compare four compilers.

From the checkout root, use Python 3.10+ with assertions enabled. The smoke run needs only FTFTLC. The full default run also needs upstream FTLC from the build, Clang and GCC (`gcc-16` on macOS, overridable with `GCC`). Both C and C++ frontends must be installed.

```sh
sh build-macos.sh
sh benchmarks/compute/check-macos.sh
python3 benchmarks/compute/bench.py --smoke --labels ftftlc
python3 benchmarks/compute/bench.py
python3 benchmarks/compute/summary.py build/compute/run.json
# Verify the published source hashes, fixtures, sample durations and tables
python3 benchmarks/compute/summary.py
```

For native Linux, run `sh build-linux.sh` and the same benchmark command without `--previous`. Add `--dotprod` for capable ARM64 systems. Linux uses the worker process CPU clock and records zeros for unavailable hardware counters. The report omits those metrics.

The [runner](bench.py) reuses the [native10 measurement loop](../native10/run.py) with separate workers and data under `build/compute`. A volatile dispatch table keeps repeated calls observable. The controller checks all output words and the return count before and after timing, and the sum of return counts after each batch. Each compiler gets one worker, rotating launch order by workload, three CPU seconds of warm-up and ten samples of at least two CPU seconds each. Smoke runs are for correctness only.

Apple Clang 21.0.0, GCC 16.2.0, upstream FTLC 0.5.9 and both FTFTLC revisions used `-O3`. The raw file includes compiler and worker hashes. Timings include amortized batch control and exclude fixture generation, startup and validation. In the first tuning run FTFTLC spent 79.7–98.8% of wall time on CPU, with 90.2–99.6% of instructions on performance cores. Small differences may reflect placement, clocks, input order or system load.
