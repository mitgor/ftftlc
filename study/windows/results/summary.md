# Four compilers on two native hosts

[Windows study](../README.md) · [NGINX x64 on Windows and WSL](../nginx/x64/README.md) · [Stock x86 comparison](../nginx/README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_adaptive/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/5d6175a1bd8b169c248541b1e9dfe1da17ac9fc5). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #27](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/7c8d1788d37cc57a8aafce2132cd95cf3cd786bc). All 15 Apple tasks ran alongside the PR #28 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_adaptive/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_adaptive/results.md) · [Final Apple rebuild](../../apple_adaptive/rebuild.json)

The [0.4.0 Windows smoke build](release.json) matches both current application workers. The [PR #27 smoke run](arm-sync.json) reproduced the [PR #26 workers](integrated.json), including the native control. The [macOS release build](release-macos.json) remains the control for the [earlier Apple run](../../apple_wide/results.md). Smoke timings are excluded.

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.599** | 15.705 | 11.086 | 4.811 |
| FIR | **1.298** | 8.984 | 6.344 | 11.056 |
| Fluid | **13.435** | 18.536 | 20.682 | 19.219 |
| JSON scan | **3.010** | 9.671 | 7.266 | 7.068 |
| Lookup | **1.398** | 2.604 | 2.378 | 2.545 |
| Decimal | **1.899** | 6.256 | 4.980 | 5.695 |
| Histogram | **2.216** | 3.069 | 2.577 | 2.576 |
| Gzip | **70.749** | 130.429 | 119.510 | 106.898 |
| Composite | **0.098** | 3.978 | 1.513 | 3.803 |
| Varints | **2.094** | 4.060 | 3.307 | 5.160 |
| Q8 dot | **0.0538** | 0.2398 | 0.4891 | 0.3447 |
| Sobel | **0.1997** | 2.9563 | 2.9702 | 3.0934 |
| Block SAD | **0.0476** | 0.0478 | 0.4403 | 0.0948 |
| NGINX hash | **1.0951** | 2.9842 | 2.6313 | 2.7262 |
| NGINX escape | **0.3883** | 2.7027 | 2.8032 | 3.1961 |

### macOS · Apple M4 Max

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


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,244** | 192,708 | 199,113 | 197,439 |
| FIR | **20,999** | 285,625 | 174,541 | 383,549 |
| Fluid | **354,996** | 420,272 | 513,665 | 439,027 |
| JSON scan | **60,057** | 301,195 | 309,227 | 266,234 |
| Lookup | **45,276** | 81,982 | 72,270 | 81,127 |
| Decimal | **67,625** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,927** | 69,687 | 57,460 | 57,463 |
| Gzip | **1,411,893** | 2,372,647 | 2,154,773 | 2,148,494 |
| Composite | **2,172** | 100,376 | 34,889 | 94,245 |
| Varints | **70,065** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **1,219** | 6,927 | 8,983 | 10,781 |
| Sobel | **5,443** | 112,444 | 102,345 | 104,257 |
| Block SAD | **844** | 1,487 | 11,731 | 2,390 |
| NGINX hash | **44,399** | 87,980 | 83,264 | 91,059 |
| NGINX escape | **5,594** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,875** | 175,967 | 169,072 | 206,487 |
| FIR | **26,834** | 248,948 | 37,799 | 232,617 |
| Fluid | **309,893** | 415,133 | 341,048 | 336,906 |
| JSON scan | **51,690** | 184,090 | 247,251 | 211,934 |
| Lookup | **41,599** | 66,988 | 64,771 | 73,671 |
| Decimal | **67,641** | 92,600 | 145,833 | 147,884 |
| Histogram | **69,500** | 82,141 | 82,058 | 90,254 |
| Gzip | **654,154** | 1,542,133 | 1,767,809 | 1,660,900 |
| Composite | **6,110** | 67,623 | 18,988 | 67,616 |
| Varints | **54,433** | 102,570 | 103,680 | 107,876 |
| Q8 dot | **1,286** | 10,000 | 2,830 | 2,834 |
| Sobel | **10,506** | 100,729 | 100,751 | 92,665 |
| Block SAD | **1,718** | 3,407 | 4,111 | 2,004 |
| NGINX hash | **42,657** | 68,053 | 73,498 | 77,593 |
| NGINX escape | **17,663** | 123,514 | 98,931 | 131,417 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,751** | 67,264 | 47,571 | 20,670 |
| FIR | **5,561** | 38,493 | 27,184 | 47,406 |
| Fluid | **57,597** | 79,547 | 88,654 | 82,389 |
| JSON scan | **12,909** | 41,531 | 31,115 | 30,324 |
| Lookup | **5,999** | 11,170 | 10,187 | 10,926 |
| Decimal | **8,154** | 26,881 | 21,370 | 24,466 |
| Histogram | **9,512** | 13,157 | 11,067 | 11,062 |
| Gzip | **303,127** | 558,948 | 512,184 | 457,089 |
| Composite | **421** | 17,113 | 6,496 | 16,322 |
| Varints | **8,971** | 17,484 | 14,166 | 22,119 |
| Q8 dot | **231** | 1,031 | 2,102 | 1,478 |
| Sobel | **858** | 12,697 | 12,748 | 13,256 |
| Block SAD | **204** | 205 | 1,885 | 407 |
| NGINX hash | **4,700** | 12,810 | 11,288 | 11,695 |
| NGINX escape | **1,666** | 11,602 | 12,032 | 13,717 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **34,912** | 37,931 | 44,009 | 44,994 |
| FIR | **5,442** | 34,886 | 6,802 | 28,137 |
| Fluid | **40,596** | 60,588 | 51,263 | 50,806 |
| JSON scan | **12,426** | 44,458 | 42,889 | 51,440 |
| Lookup | **6,262** | 13,643 | 12,925 | 15,879 |
| Decimal | **8,509** | 18,069 | 22,253 | 24,165 |
| Histogram | **10,041** | 12,036 | 11,096 | 11,382 |
| Gzip | **196,363** | 580,427 | 514,605 | 475,123 |
| Composite | **1,420** | 11,232 | 3,732 | 10,953 |
| Varints | **11,444** | 18,590 | 12,858 | 14,730 |
| Q8 dot | **345** | 1,597 | 362 | 361 |
| Sobel | **1,779** | 11,406 | 10,684 | 10,516 |
| Block SAD | **358** | 547 | 820 | 414 |
| NGINX hash | **5,145** | 12,636 | 10,911 | 11,817 |
| NGINX escape | **3,166** | 13,344 | 14,474 | 15,432 |

## Windows compositing and lookup

The [merged PR #27](https://github.com/mitgor/ftftlc/commit/23298a1) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.

The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).

| Workload | PR #27 µs | Current µs | Time change | PR #27 instructions | Current instructions | Count change |
|---|---:|---:|---:|---:|---:|---:|
| Composite | 0.0977 | 0.0977 | -0.02% | 2,177 | 2,172 | -0.20% |
| Lookup, 75% full | 1.3588 | 1.3739 | +1.11% | 45,204 | 45,278 | +0.16% |
| Lookup, 25% full | 0.6853 | 0.6698 | -2.26% | 21,732 | 21,747 | +0.07% |
| Lookup, 87.5% full | 4.2766 | 4.3015 | +0.58% | 154,422 | 154,940 | +0.34% |

### Foreground as output

This [separate comparison](inplace.json) uses the [same alias check as on Apple Silicon](../../apple_cursor/inplace.c) with the original compositing kernel. Each batch restores the input once. After the first call, pixels are opaque and later calls preserve them. These two-worker measurements are excluded from the 15-workload charts.

| Build | CPU µs | Estimated instructions |
|---|---:|---:|
| PR #27 | 0.09755 | 2,186 |
| FTFTLC | 0.09752 | 2,164 |

### Eight-pixel forward overlap

The [feedback test](../forward.c) places output eight pixels into the background. Each store supplies a later input. The [driver](../inplace.py) checks the result against a scalar recurrence. This [paired run](forward.json) is separate from the 15 workloads.

| Build | CPU µs | Estimated instructions |
|---|---:|---:|
| PR #27 | 3.83460 | 100,394 |
| FTFTLC | 1.25746 | 5,196 |

### Short spans

The [same native workers](spans.json) process [prefixes of both standard planes](../spans.py). The 64-pixel case checks the previous loop boundary. These two-worker runs are separate from the main charts.

| Pixels | PR #27 ns | FTFTLC ns | CPU time change |
|---:|---:|---:|---:|
| 48 | 4.258 | 4.228 | -0.71% |
| 64 | 4.743 | 4.474 | -5.67% |
| 112 | 6.208 | 6.047 | -2.60% |

## Windows timing variability

No workload exceeded the [repeat threshold](../repeat.py) of 5% relative median absolute deviation for any compiler. See the [per-compiler measurements](native.csv).

The [extra heapsort check](heapsort-check.json) measured 4.5885 µs for FTFTLC, 15.6220 µs for FTLC, 11.0412 µs for Clang, 4.7945 µs for GCC. The charts retain the first run.

## Apple compiler change

The PR #28 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_adaptive/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #28 µs | New µs | Change | PR #28 cycles | New cycles | PR #28 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 9.1213 | 9.1707 | +0.54% | 35,009 | 34,912 | 168,874 | 168,875 |
| FIR | 1.5154 | 1.5169 | +0.10% | 5,446 | 5,442 | 26,835 | 26,834 |
| Fluid | 10.3849 | 10.3738 | -0.11% | 40,598 | 40,596 | 309,893 | 309,893 |
| JSON scan | 3.1631 | 3.1487 | -0.46% | 12,480 | 12,426 | 51,691 | 51,690 |
| Lookup | 1.9025 | 1.5879 | -16.54% | 7,478 | 6,262 | 41,854 | 41,599 |
| Decimal | 2.2353 | 2.2291 | -0.28% | 8,539 | 8,509 | 67,641 | 67,641 |
| Histogram | 2.6725 | 2.6760 | +0.13% | 10,028 | 10,041 | 69,500 | 69,500 |
| Gzip | 53.7445 | 53.5796 | -0.31% | 197,152 | 196,363 | 654,152 | 654,154 |
| Composite | 0.3738 | 0.3750 | +0.32% | 1,421 | 1,420 | 6,114 | 6,110 |
| Varints | 2.7960 | 2.9056 | +3.92% | 11,022 | 11,444 | 54,433 | 54,433 |
| Q8 dot | 0.0915 | 0.0912 | -0.29% | 345 | 345 | 1,286 | 1,286 |
| Sobel | 0.5173 | 0.5175 | +0.04% | 1,781 | 1,779 | 10,506 | 10,506 |
| Block SAD | 0.0994 | 0.0991 | -0.30% | 358 | 358 | 1,718 | 1,718 |
| NGINX hash | 1.4707 | 1.4494 | -1.45% | 5,141 | 5,145 | 42,657 | 42,657 |
| NGINX escape | 0.9312 | 0.9360 | +0.52% | 3,167 | 3,166 | 17,663 | 17,663 |

## Earlier Apple comparison with PR #6

[PR #7 assembly study](../../apple_neon/README.md) · [Five workloads](../../apple_neon/five.json) · [Earlier rebuild](../../apple_neon/rebuild.json)

These five M4 Max workloads ran alongside the FTFTLC build from PR #6. Both columns use the same inputs and batch protocol. Negative percentages indicate lower process CPU time. The ten original workloads have identical FTFTLC executables across the two builds.

| Workload | Prior µs | New µs | Change | Prior cycles | New cycles | Prior instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Q8 dot | 0.1202 | 0.1196 | -0.49% | 355 | 353 | 1,606 | 1,638 |
| Sobel | 1.0778 | 0.6867 | -36.29% | 3,183 | 2,022 | 30,905 | 13,171 |
| Block SAD | 0.1249 | 0.1244 | -0.34% | 365 | 366 | 1,720 | 1,720 |
| NGINX hash | 3.0382 | 1.9079 | -37.20% | 9,395 | 5,923 | 47,599 | 39,690 |
| NGINX escape | 2.3050 | 2.3009 | -0.18% | 6,940 | 6,928 | 44,180 | 44,178 |

In a [separate alternating Q8 test](../../apple_neon/pairs.json), the previous and new binaries took turns. The following savings use the median of the ten within-pair changes.

* Cycles fell in 10 of 10 pairs. Median savings were 0.89%.
* CPU time fell in 8 of 10 pairs. Median savings were 1.58%.

## Windows byte loops before and after

The following byte loop, AVX2, Zen 5 and Q8 studies use the [PR #16 measurements](pr16-compute.json) and [traces](pr16-compute-trace.json). The C and C++ workers match the current Windows build byte for byte. The four-compiler tables above use fresh timings and traces.

In a [separate run](byte-control.json), [PR #15](https://github.com/mitgor/ftftlc/commit/3d0c618) and PR #16 ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

| Workload | PR #15 µs | New µs | CPU time change | PR #15 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.0584 | 0.0533 | -8.8% | 1,317 | 1,231 |
| Sobel | 0.2088 | 0.1979 | -5.2% | 5,690 | 5,444 |
| Block SAD | 0.0464 | 0.0464 | +0.1% | 842 | 842 |
| NGINX hash | 1.0867 | 1.0876 | +0.1% | 44,409 | 44,408 |
| NGINX escape | 0.4936 | 0.3827 | -22.5% | 7,785 | 5,600 |

We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #15 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.0867 | 0.3% | 1.0876 | 0.1% | +0.1% |
| NGINX hash | Repeat | 1.0865 | 0.4% | 1.0859 | 0.4% | -0.1% |
| NGINX escape | First | 0.4936 | 0.4% | 0.3827 | 0.4% | -22.5% |
| NGINX escape | Repeat | 0.7240 | 0.3% | 0.3799 | 0.6% | -47.5% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC retained runtime dispatch to AVX-512 for Q8, Sobel and NGINX escaping. The next comparison enables both widths of VNNI for Clang and GCC. See the [x64 assembly study](../packed.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.0539** | 0.2405 | 0.1977 | 0.2483 |
| Sobel | **0.2000** | 2.9652 | 2.9208 | 3.1059 |
| Block SAD | 0.0477 | 0.0480 | 0.1904 | **0.0477** |
| NGINX hash | **1.0970** | 2.9895 | 2.6226 | 2.7219 |
| NGINX escape | **0.3874** | 2.6978 | 2.7983 | 3.0442 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.14** | 0.42 | 0.45 | 0.28 |
| Sobel | 0.28 | **0.27** | 0.35 | 0.34 |
| Block SAD | 0.32 | 0.28 | **0.14** | 0.29 |
| NGINX hash | 0.45 | 0.40 | **0.35** | 0.38 |
| NGINX escape | **0.10** | 0.11 | 0.29 | 0.53 |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **1,230** | 6,935 | 4,372 | 5,653 |
| Sobel | **5,442** | 112,445 | 102,153 | 104,257 |
| Block SAD | **846** | 1,494 | 4,381 | 1,111 |
| NGINX hash | **44,403** | 87,974 | 83,264 | 91,571 |
| NGINX escape | **5,598** | 119,537 | 119,538 | 131,690 |

## Windows Zen 5 comparison

In this [separate run](zen5.json), Clang and GCC used `-O3 -march=znver5`. FTFTLC and FTLC used the unmodified plain `-O3` executables. A fifth worker used `-O3 -mno-avxvnni` to force the AVX2 fallback in FTFTLC. The [controller](../zen5.py) rechecked the inputs, driver hashes and output of each worker.

| Workload | Metric | FTFTLC | FTFTLC AVX2 | FTLC | Clang | GCC |
|---|---|---:|---:|---:|---:|---:|
| Q8 dot | CPU µs | 0.0543 | 0.1371 | 0.2421 | 0.1866 | 0.2488 |
| Q8 dot | MAD % | 0.23 | 0.24 | 0.12 | 0.25 | 0.36 |
| Q8 dot | Instructions | 1,228 | 2,979 | 6,924 | 3,356 | 6,165 |
| Sobel | CPU µs | 0.2015 | 0.2801 | 2.9877 | 2.8785 | 2.9522 |
| Sobel | MAD % | 0.19 | 0.14 | 0.26 | 0.35 | 0.41 |
| Sobel | Instructions | 5,440 | 8,228 | 112,442 | 100,608 | 104,257 |
| NGINX escape | CPU µs | 0.3901 | 1.5058 | 2.7143 | 2.6499 | 3.2149 |
| NGINX escape | MAD % | 0.43 | 0.56 | 0.22 | 0.32 | 0.25 |
| NGINX escape | Instructions | 5,600 | 42,163 | 119,542 | 108,315 | 131,686 |

## Windows Q8 instruction sets

An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with the 256-bit AVX-VNNI and AVX2 paths. Clang and GCC could use both AVX-VNNI and AVX-512 VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.

| Driver | Flags | CPU ns | MAD | Estimated instructions |
|---|---|---:|---:|---:|
| FTFTLC | `-O3` | 54.22 | 0.45% | 1,233 |
| FTFTLC | `-O3 -mno-avx512f` | 104.03 | 0.28% | 1,958 |
| FTFTLC | `-O3 -mno-avxvnni` | 137.59 | 0.21% | 2,982 |
| Clang | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 186.68 | 0.26% | 3,860 |
| GCC | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 248.43 | 0.44% | 6,165 |

## Windows compiler change

In a [separate two-process run](control.json), the pre-0.2 and 0.2 FTFTLC workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.

* Lookup went from 2.025 to 1.971 µs (-2.67% CPU time).
* Decimal went from 2.925 to 1.863 µs (-36.31% CPU time).

## Additional Windows inputs

These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. These data use the original archived executables. The release comparison above uses fresh builds.

[Order and size checks](windows-extra.json) and [distribution and threshold checks](probes.json) use the same executables. Values are median CPU µs. The 1,024-element check uses a different array from the main heapsort row. Lookup suffixes count occupied slots out of 1,024.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| varints-shuffled | **1.965** | 3.988 | 3.201 | 5.014 |
| varints-grouped | **1.954** | 3.998 | 3.192 | 4.685 |
| heap-1024 | **4.625** | 15.657 | 11.212 | 4.845 |
| heap-4096 | **45.152** | 72.090 | 54.040 | 114.923 |
| structural-shuffled | **2.107** | 10.408 | 6.274 | 5.899 |
| structural-grouped | **2.109** | 7.878 | 6.518 | 5.995 |
| lookup-256 | **0.826** | 1.213 | 0.969 | 1.148 |
| lookup-896 | **8.561** | 10.466 | 10.011 | 13.104 |
| heap-1536 | **7.368** | 24.164 | 17.607 | 7.680 |
| heap-1537 | **7.351** | 24.427 | 17.596 | 7.675 |
| heap-2816 | **22.856** | 47.591 | 34.595 | 23.972 |
| heap-2817 | **23.333** | 47.799 | 34.370 | 24.074 |

### Additional heapsort instructions

Estimated dynamic instructions per sort from [three paired traces](heap-trace.json) of each timed executable. The numeric suffix is the array length.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| heap-1024 | **167,958** | 193,542 | 199,994 | 198,318 |
| heap-1536 | **267,209** | 308,747 | 318,409 | 316,283 |
| heap-1537 | **267,433** | 308,990 | 318,679 | 316,526 |
| heap-2816 | **538,091** | 615,851 | 633,638 | 630,859 |
| heap-2817 | **538,672** | 616,446 | 634,263 | 631,399 |
| heap-4096 | **825,546** | 938,609 | 964,499 | 961,703 |
