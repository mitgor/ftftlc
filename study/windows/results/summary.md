# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_extended/run.json) · [Windows instruction traces](trace.json)

The 15 workloads are unchanged. The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/2dedd62f7bc7b2811d4a798c6adfd3908a9eebd6). Windows uses [the x64 update](https://github.com/mitgor/ftftlc/commit/1c001ae) built after PR #15. The first ten tasks use one worker and the other five use separate C and C++ workers. All 15 Apple tasks ran alongside the PR #16 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_extended/README.md) includes the raw batches, timing including migrations, and the control build. The Windows numbers come from the PR #16 run on the Ryzen 9 9950X3D. The [x64 assembly study](../packed.md) explains the separate comparison with PR #15. The Ryzen selected the wide paths for Q8, Sobel and NGINX escaping. See the [Zen 5 run](#windows-zen-5-comparison) for architecture-specific Clang and GCC flags. See the [Q8 comparison](#windows-q8-instruction-sets) for alternative target flags.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_extended/results.md) · [Final Apple rebuild](../../apple_extended/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.604** | 15.676 | 11.074 | 4.817 |
| FIR | **1.293** | 8.964 | 6.336 | 11.051 |
| Fluid | **13.423** | 18.571 | 20.676 | 19.199 |
| JSON scan | **3.012** | 9.675 | 7.264 | 7.068 |
| Lookup | **1.999** | 2.588 | 2.356 | 2.528 |
| Decimal | **1.900** | 6.234 | 4.962 | 5.687 |
| Histogram | **2.220** | 3.052 | 2.583 | 2.580 |
| Gzip | **70.481** | 130.208 | 119.617 | 106.377 |
| Composite | **0.681** | 3.871 | 1.469 | 3.686 |
| Varints | **2.113** | 4.073 | 3.303 | 5.142 |
| Q8 dot | **0.0538** | 0.2403 | 0.4891 | 0.3444 |
| Sobel | **0.2004** | 2.9660 | 2.9706 | 3.0935 |
| Block SAD | **0.0475** | 0.0477 | 0.4404 | 0.0949 |
| NGINX hash | **1.0950** | 2.9879 | 2.6329 | 2.7298 |
| NGINX escape | **0.3888** | 2.7112 | 2.8021 | 3.2097 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **9.509** | 10.311 | 11.901 | 12.201 |
| FIR | **1.491** | 9.666 | 1.862 | 7.711 |
| Fluid | **12.780** | 19.078 | 16.138 | 15.932 |
| JSON scan | **3.739** | 13.037 | 12.744 | 15.217 |
| Lookup | **3.498** | 4.153 | 3.943 | 4.815 |
| Decimal | **2.349** | 4.952 | 6.072 | 6.573 |
| Histogram | **2.772** | 3.285 | 3.059 | 3.168 |
| Gzip | **51.846** | 153.260 | 136.321 | 125.483 |
| Composite | **0.442** | 3.503 | 1.154 | 3.452 |
| Varints | **3.381** | 5.666 | 3.921 | 4.507 |
| Q8 dot | **0.1016** | 0.4722 | 0.1092 | 0.1074 |
| Sobel | **0.6132** | 3.9500 | 3.7403 | 3.6420 |
| Block SAD | **0.1260** | 0.1920 | 0.2873 | 0.1459 |
| NGINX hash | **1.7723** | 4.3725 | 3.7878 | 4.1039 |
| NGINX escape | **1.1289** | 4.7728 | 5.1703 | 5.5063 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,247** | 192,708 | 199,113 | 197,439 |
| FIR | **20,995** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,983** | 420,270 | 513,665 | 439,027 |
| JSON scan | **60,056** | 301,196 | 309,227 | 266,234 |
| Lookup | **63,114** | 81,982 | 72,270 | 81,127 |
| Decimal | **67,624** | 172,016 | 187,993 | 169,978 |
| Histogram | **36,928** | 69,683 | 57,460 | 57,463 |
| Gzip | **1,411,889** | 2,372,633 | 2,154,773 | 2,148,494 |
| Composite | **16,441** | 100,376 | 34,889 | 94,245 |
| Varints | **73,134** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **1,227** | 6,926 | 8,983 | 10,779 |
| Sobel | **5,437** | 112,445 | 102,345 | 104,257 |
| Block SAD | **842** | 1,493 | 11,731 | 2,390 |
| NGINX hash | **44,404** | 87,984 | 83,264 | 91,059 |
| NGINX escape | **5,600** | 119,544 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,884** | 175,975 | 169,084 | 206,502 |
| FIR | **26,835** | 248,953 | 37,800 | 232,621 |
| Fluid | **309,944** | 415,213 | 341,115 | 336,973 |
| JSON scan | **51,703** | 184,136 | 247,296 | 211,986 |
| Lookup | **54,853** | 67,006 | 64,787 | 73,690 |
| Decimal | **67,644** | 92,606 | 145,840 | 147,893 |
| Histogram | **69,502** | 82,143 | 82,060 | 90,256 |
| Gzip | **654,257** | 1,542,424 | 1,768,037 | 1,661,088 |
| Composite | **9,276** | 67,637 | 18,992 | 67,631 |
| Varints | **54,443** | 102,587 | 103,695 | 107,893 |
| Q8 dot | **1,274** | 10,001 | 2,831 | 2,835 |
| Sobel | **10,514** | 100,755 | 100,777 | 92,692 |
| Block SAD | **1,719** | 3,408 | 4,113 | 2,005 |
| NGINX hash | **42,669** | 68,084 | 73,528 | 77,628 |
| NGINX escape | **17,671** | 123,548 | 98,968 | 131,459 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,704** | 67,221 | 47,497 | 20,649 |
| FIR | **5,560** | 38,487 | 27,174 | 47,343 |
| Fluid | **57,567** | 79,705 | 88,797 | 82,333 |
| JSON scan | **12,899** | 41,623 | 31,178 | 30,333 |
| Lookup | **8,569** | 11,105 | 10,093 | 10,825 |
| Decimal | **8,144** | 26,759 | 21,292 | 24,409 |
| Histogram | **9,517** | 13,139 | 11,060 | 11,073 |
| Gzip | **302,687** | 558,764 | 513,194 | 456,330 |
| Composite | **2,925** | 16,590 | 6,293 | 15,809 |
| Varints | **9,060** | 17,495 | 14,171 | 22,011 |
| Q8 dot | **231** | 1,030 | 2,100 | 1,478 |
| Sobel | **859** | 12,717 | 12,750 | 13,247 |
| Block SAD | **204** | 205 | 1,885 | 407 |
| NGINX hash | **4,703** | 12,806 | 11,287 | 11,697 |
| NGINX escape | **1,663** | 11,616 | 12,053 | 13,756 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,050** | 37,975 | 44,030 | 45,005 |
| FIR | **5,450** | 35,007 | 6,808 | 28,163 |
| Fluid | **40,701** | 60,735 | 51,439 | 50,959 |
| JSON scan | **12,593** | 44,065 | 42,912 | 51,141 |
| Lookup | **11,600** | 13,658 | 12,939 | 15,833 |
| Decimal | **8,606** | 18,256 | 22,273 | 24,204 |
| Histogram | **10,060** | 12,045 | 11,119 | 11,398 |
| Gzip | **196,632** | 582,016 | 515,748 | 475,823 |
| Composite | **1,424** | 11,200 | 3,732 | 10,948 |
| Varints | **10,987** | 18,629 | 12,847 | 14,733 |
| Q8 dot | **346** | 1,599 | 362 | 361 |
| Sobel | **1,780** | 11,464 | 10,814 | 10,588 |
| Block SAD | **358** | 548 | 822 | 416 |
| NGINX hash | **5,113** | 12,654 | 10,944 | 11,860 |
| NGINX escape | **3,179** | 13,385 | 14,534 | 15,533 |

## Apple compiler change

The PR #16 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_extended/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #16 µs | New µs | Change | PR #16 cycles | New cycles | PR #16 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 9.5184 | 9.5091 | -0.10% | 34,986 | 35,050 | 168,883 | 168,884 |
| FIR | 1.4902 | 1.4911 | +0.06% | 5,454 | 5,450 | 26,836 | 26,835 |
| Fluid | 12.7955 | 12.7801 | -0.12% | 40,700 | 40,701 | 309,949 | 309,944 |
| JSON scan | 3.7237 | 3.7391 | +0.42% | 12,491 | 12,593 | 51,704 | 51,703 |
| Lookup | 3.4980 | 3.4978 | -0.01% | 11,535 | 11,600 | 58,983 | 54,853 |
| Decimal | 2.3478 | 2.3490 | +0.05% | 8,578 | 8,606 | 67,644 | 67,644 |
| Histogram | 2.7409 | 2.7723 | +1.15% | 10,054 | 10,060 | 69,501 | 69,502 |
| Gzip | 52.0074 | 51.8462 | -0.31% | 197,437 | 196,632 | 654,251 | 654,257 |
| Composite | 0.8805 | 0.4418 | -49.83% | 2,835 | 1,424 | 14,902 | 9,276 |
| Varints | 3.3382 | 3.3806 | +1.27% | 10,948 | 10,987 | 54,444 | 54,443 |
| Q8 dot | 0.1031 | 0.1016 | -1.44% | 346 | 346 | 1,274 | 1,274 |
| Sobel | 0.6140 | 0.6132 | -0.14% | 1,780 | 1,780 | 10,514 | 10,514 |
| Block SAD | 0.1257 | 0.1260 | +0.20% | 358 | 358 | 1,719 | 1,719 |
| NGINX hash | 1.7626 | 1.7723 | +0.55% | 5,079 | 5,113 | 42,670 | 42,669 |
| NGINX escape | 1.1298 | 1.1289 | -0.08% | 3,179 | 3,179 | 17,671 | 17,671 |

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

In a [separate run](byte-control.json), [PR #15](https://github.com/mitgor/ftftlc/commit/3d0c618) and the new build ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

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
