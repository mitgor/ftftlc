# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_release/run.json) · [Windows instruction traces](trace.json)

Both hosts ran the FTFTLC 0.3.0 compiler on 15 unchanged workloads. The first ten tasks use one worker and the other five use separate C and C++ workers. All 15 Apple tasks ran alongside the PR #12 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_release/README.md) includes the raw batches, timing including migrations, and the control build. All 15 Windows workloads were rerun on the Ryzen 9 9950X3D. The [x64 assembly study](../packed.md) explains the separate comparison with PR #11. FTFTLC selected AVX-512 VNNI at runtime for Q8 on this CPU. See the [Q8 comparison](#windows-q8-instruction-sets) for alternative target flags.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_release/results.md) · [Final Apple rebuild](../../apple_release/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.598** | 15.600 | 11.055 | 4.790 |
| FIR | **1.293** | 8.969 | 6.307 | 11.031 |
| Fluid | **13.397** | 18.487 | 20.649 | 19.136 |
| JSON scan | **3.000** | 9.689 | 7.273 | 7.057 |
| Lookup | **2.004** | 2.581 | 2.353 | 2.521 |
| Decimal | **1.901** | 6.244 | 4.957 | 5.687 |
| Histogram | **2.213** | 3.059 | 2.574 | 2.575 |
| Gzip | **70.533** | 129.521 | 119.168 | 106.259 |
| Composite | **0.682** | 3.861 | 1.468 | 3.686 |
| Varints | **2.105** | 4.057 | 3.309 | 5.155 |
| Q8 dot | **0.0679** | 0.2381 | 0.4858 | 0.3401 |
| Sobel | **0.2728** | 2.8983 | 2.9182 | 2.9723 |
| Block SAD | **0.0475** | 0.0476 | 0.4430 | 0.0949 |
| NGINX hash | **1.0907** | 2.9845 | 2.6220 | 2.7214 |
| NGINX escape | **1.4773** | 2.6674 | 2.7805 | 3.1537 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.577** | 12.604 | 14.636 | 14.920 |
| FIR | **1.840** | 11.679 | 2.309 | 9.495 |
| Fluid | **14.079** | 21.019 | 17.780 | 17.655 |
| JSON scan | **3.988** | 14.380 | 13.986 | 16.511 |
| Lookup | **3.865** | 4.548 | 4.310 | 5.300 |
| Decimal | **2.985** | 6.344 | 7.766 | 8.437 |
| Histogram | **3.469** | 4.133 | 3.810 | 3.904 |
| Gzip | **61.801** | 182.075 | 161.141 | 148.902 |
| Composite | **0.951** | 3.760 | 1.254 | 3.678 |
| Varints | **3.587** | 6.119 | 4.167 | 4.886 |
| Q8 dot | **0.1279** | 0.5821 | 0.1319 | 0.1320 |
| Sobel | **0.6492** | 4.2072 | 3.9519 | 3.8907 |
| Block SAD | **0.1229** | 0.1882 | 0.2815 | 0.1424 |
| NGINX hash | **1.7169** | 4.2370 | 3.6637 | 3.9768 |
| NGINX escape | **1.7582** | 4.6061 | 4.9994 | 5.3298 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,251** | 192,705 | 199,113 | 197,439 |
| FIR | **21,003** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,999** | 420,267 | 513,665 | 439,027 |
| JSON scan | **60,057** | 301,194 | 309,227 | 266,232 |
| Lookup | **63,116** | 81,983 | 72,270 | 81,127 |
| Decimal | **67,622** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,925** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,900** | 2,372,639 | 2,154,773 | 2,148,494 |
| Composite | **16,447** | 100,380 | 34,889 | 94,245 |
| Varints | **73,140** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **1,390** | 6,926 | 8,983 | 10,779 |
| Sobel | **8,232** | 112,448 | 102,345 | 104,257 |
| Block SAD | **838** | 1,487 | 11,731 | 2,390 |
| NGINX hash | **44,399** | 87,981 | 83,264 | 91,059 |
| NGINX escape | **42,150** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,951** | 176,051 | 169,166 | 206,598 |
| FIR | **26,848** | 249,035 | 37,815 | 232,685 |
| Fluid | **309,978** | 415,251 | 341,161 | 337,008 |
| JSON scan | **51,713** | 184,175 | 247,337 | 212,042 |
| Lookup | **58,995** | 67,017 | 64,799 | 73,704 |
| Decimal | **67,664** | 92,653 | 145,898 | 147,957 |
| Histogram | **69,523** | 82,170 | 82,085 | 90,284 |
| Gzip | **654,392** | 1,542,828 | 1,768,348 | 1,661,417 |
| Composite | **14,905** | 67,644 | 18,995 | 67,639 |
| Varints | **54,455** | 102,610 | 103,708 | 107,911 |
| Q8 dot | **1,269** | 10,004 | 2,832 | 2,835 |
| Sobel | **10,572** | 100,747 | 100,768 | 92,682 |
| Block SAD | **1,719** | 3,408 | 4,113 | 2,004 |
| NGINX hash | **42,667** | 68,073 | 73,517 | 77,615 |
| NGINX escape | **40,077** | 123,534 | 98,952 | 131,436 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,714** | 67,120 | 47,444 | 20,643 |
| FIR | **5,548** | 38,401 | 27,103 | 47,326 |
| Fluid | **57,400** | 79,456 | 88,641 | 82,171 |
| JSON scan | **12,891** | 41,565 | 31,176 | 30,283 |
| Lookup | **8,575** | 11,102 | 10,091 | 10,832 |
| Decimal | **8,147** | 26,746 | 21,277 | 24,359 |
| Histogram | **9,505** | 13,123 | 11,035 | 11,038 |
| Gzip | **302,654** | 557,333 | 511,790 | 455,897 |
| Composite | **2,923** | 16,573 | 6,290 | 15,816 |
| Varints | **9,027** | 17,418 | 14,173 | 22,122 |
| Q8 dot | **292** | 1,022 | 2,082 | 1,465 |
| Sobel | **1,169** | 12,426 | 12,501 | 12,739 |
| Block SAD | **204** | 205 | 1,899 | 407 |
| NGINX hash | **4,678** | 12,781 | 11,251 | 11,685 |
| NGINX escape | **6,343** | 11,430 | 11,888 | 13,549 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,047** | 38,062 | 44,148 | 45,109 |
| FIR | **5,450** | 34,487 | 6,821 | 28,028 |
| Fluid | **40,754** | 60,796 | 51,486 | 51,012 |
| JSON scan | **12,476** | 44,804 | 43,870 | 51,706 |
| Lookup | **11,607** | 13,664 | 12,940 | 15,914 |
| Decimal | **8,578** | 18,234 | 22,313 | 24,264 |
| Histogram | **10,134** | 12,073 | 11,125 | 11,402 |
| Gzip | **198,325** | 584,359 | 516,584 | 478,483 |
| Composite | **2,839** | 11,215 | 3,737 | 10,965 |
| Varints | **10,960** | 18,711 | 12,749 | 14,876 |
| Q8 dot | **353** | 1,601 | 363 | 361 |
| Sobel | **1,773** | 11,453 | 10,788 | 10,585 |
| Block SAD | **359** | 548 | 820 | 415 |
| NGINX hash | **5,122** | 12,634 | 10,918 | 11,835 |
| NGINX escape | **5,095** | 13,313 | 14,487 | 15,418 |

## Apple compiler change

The PR #12 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_release/results.md) also includes timings with all migrations and a continuous Q8 control. High system load affects cycle counts and clock speed.

| Workload | PR #12 µs | New µs | Change | PR #12 cycles | New cycles | PR #12 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 11.5960 | 11.5775 | -0.16% | 35,095 | 35,047 | 168,955 | 168,951 |
| FIR | 1.8439 | 1.8404 | -0.19% | 5,455 | 5,450 | 26,849 | 26,848 |
| Fluid | 14.0727 | 14.0790 | +0.04% | 40,746 | 40,754 | 309,972 | 309,978 |
| JSON scan | 4.0153 | 3.9883 | -0.67% | 12,516 | 12,476 | 51,717 | 51,713 |
| Lookup | 3.8654 | 3.8653 | -0.00% | 11,604 | 11,607 | 58,993 | 58,995 |
| Decimal | 2.9946 | 2.9846 | -0.33% | 8,573 | 8,578 | 67,665 | 67,664 |
| Histogram | 3.4683 | 3.4693 | +0.03% | 10,134 | 10,134 | 69,524 | 69,523 |
| Gzip | 61.6886 | 61.8007 | +0.18% | 198,302 | 198,325 | 654,403 | 654,392 |
| Composite | 0.9524 | 0.9511 | -0.14% | 2,838 | 2,839 | 14,905 | 14,905 |
| Varints | 3.6028 | 3.5870 | -0.44% | 11,035 | 10,960 | 54,455 | 54,455 |
| Q8 dot | 0.1285 | 0.1279 | -0.46% | 353 | 353 | 1,597 | 1,269 |
| Sobel | 0.6500 | 0.6492 | -0.12% | 1,777 | 1,773 | 10,944 | 10,572 |
| Block SAD | 0.1231 | 0.1229 | -0.17% | 359 | 359 | 1,719 | 1,719 |
| NGINX hash | 1.7126 | 1.7169 | +0.26% | 5,097 | 5,122 | 42,667 | 42,667 |
| NGINX escape | 1.7950 | 1.7582 | -2.05% | 5,192 | 5,095 | 41,101 | 40,077 |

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

In a [separate run](byte-control.json), the PR #11 and new FTFTLC workers ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

| Workload | PR #11 µs | New µs | CPU time change | PR #11 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1005 | 0.0669 | -33.4% | 1,952 | 1,383 |
| Sobel | 0.2890 | 0.2688 | -7.0% | 8,652 | 8,222 |
| Block SAD | 0.0464 | 0.0464 | +0.0% | 843 | 839 |
| NGINX hash | 1.0811 | 1.0856 | +0.4% | 44,404 | 44,399 |
| NGINX escape | 1.5112 | 1.4417 | -4.6% | 46,788 | 42,146 |

We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #11 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.0811 | 0.3% | 1.0856 | 0.5% | +0.4% |
| NGINX hash | Repeat | 1.0799 | 0.3% | 1.0820 | 0.2% | +0.2% |
| NGINX escape | First | 1.5112 | 0.5% | 1.4417 | 0.2% | -4.6% |
| NGINX escape | Repeat | 1.5060 | 0.2% | 1.4423 | 0.3% | -4.2% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC still dispatched to AVX-512 VNNI for Q8. The next comparison enables both widths of VNNI for Clang and GCC. See the [x64 assembly study](../packed.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.0683** | 0.2388 | 0.1963 | 0.2460 |
| Sobel | **0.2736** | 2.9025 | 2.8663 | 3.0299 |
| Block SAD | **0.0478** | 0.0480 | 0.1905 | 0.0478 |
| NGINX hash | **1.0902** | 2.9794 | 2.6236 | 2.7159 |
| NGINX escape | **1.5016** | 2.6748 | 2.7751 | 2.9868 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | 0.50 | 0.49 | **0.30** | 0.51 |
| Sobel | 0.38 | **0.19** | 0.37 | 0.57 |
| Block SAD | **0.16** | 0.17 | 0.34 | 0.31 |
| NGINX hash | 0.48 | 0.43 | 0.26 | **0.24** |
| NGINX escape | 0.36 | 0.36 | 0.37 | **0.35** |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **1,388** | 6,932 | 4,372 | 5,653 |
| Sobel | **8,229** | 112,442 | 102,153 | 104,257 |
| Block SAD | **836** | 1,489 | 4,381 | 1,111 |
| NGINX hash | **44,401** | 87,978 | 83,264 | 91,571 |
| NGINX escape | **42,152** | 119,536 | 119,538 | 131,690 |

## Windows Q8 instruction sets

An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with the 256-bit AVX-VNNI and AVX2 paths. Clang and GCC could use both AVX-VNNI and AVX-512 VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.

| Driver | Flags | CPU ns | MAD | Estimated instructions |
|---|---|---:|---:|---:|
| FTFTLC | `-O3` | 69.15 | 0.33% | 1,385 |
| FTFTLC | `-O3 -mno-avx512f` | 103.82 | 0.46% | 1,956 |
| FTFTLC | `-O3 -mno-avxvnni` | 137.03 | 0.26% | 2,977 |
| Clang | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 186.91 | 0.38% | 3,860 |
| GCC | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 248.50 | 0.74% | 6,165 |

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
