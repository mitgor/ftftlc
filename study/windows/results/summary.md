# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_packed/run.json) · [Windows instruction traces](trace.json)

The first ten Windows tasks use the original worker, which is byte-identical across PR #9 and this change. The five additional tasks use separate C and C++ workers. All 15 Apple tasks ran alongside the PR #8 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_packed/README.md) includes the raw batches, timing including migrations, and the control build. All 15 Windows workloads were rerun on the Ryzen 9 9950X3D. The [x64 assembly study](../packed.md) explains the separate comparison with PR #9. FTFTLC selected AVX-VNNI at runtime for Q8 on this CPU. See the [Q8 comparison](#windows-q8-instruction-sets) for alternative target flags.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_packed/results.md) · [Final Apple rebuild](../../apple_packed/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.601** | 15.619 | 11.063 | 4.810 |
| FIR | **1.294** | 8.971 | 6.311 | 11.029 |
| Fluid | **13.447** | 18.547 | 20.704 | 19.193 |
| JSON scan | **3.013** | 9.687 | 7.283 | 7.072 |
| Lookup | **1.995** | 2.581 | 2.353 | 2.525 |
| Decimal | **1.904** | 6.248 | 4.971 | 5.697 |
| Histogram | **2.221** | 3.071 | 2.588 | 2.587 |
| Gzip | **70.557** | 130.324 | 119.422 | 106.109 |
| Composite | **0.683** | 3.868 | 1.467 | 3.700 |
| Varints | **2.106** | 4.078 | 3.311 | 5.140 |
| Q8 dot | **0.1016** | 0.2356 | 0.4807 | 0.3390 |
| Sobel | **0.2941** | 2.8998 | 2.9131 | 3.0308 |
| Block SAD | **0.0477** | 0.0477 | 0.4279 | 0.0950 |
| NGINX hash | **1.0880** | 2.9846 | 2.6322 | 2.7233 |
| NGINX escape | **1.5488** | 2.6657 | 2.7702 | 3.1589 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.180** | 12.048 | 13.918 | 14.391 |
| FIR | **1.704** | 10.775 | 2.132 | 8.801 |
| Fluid | **13.201** | 19.686 | 16.700 | 16.536 |
| JSON scan | **4.030** | 14.350 | 13.857 | 16.569 |
| Lookup | **3.636** | 4.381 | 4.154 | 5.085 |
| Decimal | **2.692** | 5.641 | 6.940 | 7.549 |
| Histogram | **3.272** | 3.932 | 3.631 | 3.716 |
| Gzip | **62.161** | 183.861 | 161.679 | 150.797 |
| Composite | **0.925** | 3.629 | 1.215 | 3.576 |
| Varints | **3.541** | 5.971 | 4.127 | 4.782 |
| Q8 dot | **0.1145** | 0.5190 | 0.1174 | 0.1171 |
| Sobel | **0.6015** | 3.8442 | 3.6137 | 3.5389 |
| Block SAD | **0.1129** | 0.1723 | 0.2583 | 0.1308 |
| NGINX hash | **1.5857** | 3.9796 | 3.4566 | 3.7414 |
| NGINX escape | **1.8248** | 4.3460 | 4.7166 | 5.0268 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,241** | 192,707 | 199,113 | 197,439 |
| FIR | **21,001** | 285,619 | 174,541 | 383,549 |
| Fluid | **354,996** | 420,273 | 513,665 | 439,027 |
| JSON scan | **60,056** | 301,198 | 309,227 | 266,234 |
| Lookup | **63,115** | 81,980 | 72,270 | 81,127 |
| Decimal | **67,628** | 172,019 | 187,993 | 169,978 |
| Histogram | **36,923** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,891** | 2,372,640 | 2,154,773 | 2,148,494 |
| Composite | **16,445** | 100,370 | 34,889 | 94,245 |
| Varints | **73,139** | 135,797 | 154,525 | 151,456 |
| Q8 dot | **1,958** | 6,927 | 8,983 | 10,779 |
| Sobel | **8,726** | 112,445 | 102,345 | 104,257 |
| Block SAD | **845** | 1,489 | 11,731 | 2,390 |
| NGINX hash | **44,402** | 87,976 | 83,264 | 91,059 |
| NGINX escape | **46,797** | 119,539 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **169,010** | 176,108 | 169,227 | 206,675 |
| FIR | **26,850** | 249,057 | 37,818 | 232,701 |
| Fluid | **310,063** | 415,385 | 341,245 | 337,109 |
| JSON scan | **51,739** | 184,253 | 247,411 | 212,103 |
| Lookup | **59,006** | 67,032 | 64,814 | 73,718 |
| Decimal | **67,666** | 92,647 | 145,897 | 147,951 |
| Histogram | **69,529** | 82,175 | 82,094 | 90,288 |
| Gzip | **654,670** | 1,543,558 | 1,769,044 | 1,662,065 |
| Composite | **14,910** | 67,664 | 19,001 | 67,656 |
| Varints | **54,469** | 102,629 | 103,724 | 107,927 |
| Q8 dot | **1,638** | 10,003 | 2,831 | 2,835 |
| Sobel | **11,503** | 100,764 | 100,785 | 92,696 |
| Block SAD | **1,719** | 3,408 | 4,113 | 2,005 |
| NGINX hash | **42,669** | 68,083 | 73,526 | 77,624 |
| NGINX escape | **42,127** | 123,550 | 98,970 | 131,453 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,687** | 67,095 | 47,495 | 20,620 |
| FIR | **5,550** | 38,396 | 27,112 | 47,346 |
| Fluid | **57,580** | 79,570 | 88,909 | 82,390 |
| JSON scan | **12,903** | 41,560 | 31,265 | 30,312 |
| Lookup | **8,578** | 11,095 | 10,090 | 10,829 |
| Decimal | **8,155** | 26,793 | 21,349 | 24,443 |
| Histogram | **9,522** | 13,177 | 11,082 | 11,068 |
| Gzip | **302,314** | 558,937 | 512,495 | 456,717 |
| Composite | **2,928** | 16,614 | 6,296 | 15,823 |
| Varints | **9,043** | 17,450 | 14,180 | 22,078 |
| Q8 dot | **436** | 1,013 | 2,068 | 1,454 |
| Sobel | **1,262** | 12,429 | 12,483 | 13,078 |
| Block SAD | **204** | 205 | 1,843 | 407 |
| NGINX hash | **4,676** | 12,794 | 11,263 | 11,688 |
| NGINX escape | **6,644** | 11,445 | 11,852 | 13,544 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,606** | 38,274 | 44,414 | 45,767 |
| FIR | **5,459** | 34,527 | 6,823 | 28,059 |
| Fluid | **40,855** | 60,962 | 51,624 | 51,148 |
| JSON scan | **12,521** | 44,329 | 42,910 | 51,447 |
| Lookup | **11,337** | 13,707 | 12,990 | 15,900 |
| Decimal | **8,633** | 18,158 | 22,319 | 24,243 |
| Histogram | **10,054** | 12,080 | 11,136 | 11,403 |
| Gzip | **199,885** | 590,669 | 521,204 | 484,326 |
| Composite | **2,845** | 11,221 | 3,746 | 11,015 |
| Varints | **11,103** | 18,688 | 12,869 | 14,890 |
| Q8 dot | **353** | 1,600 | 362 | 361 |
| Sobel | **1,798** | 11,484 | 10,853 | 10,603 |
| Block SAD | **359** | 548 | 822 | 416 |
| NGINX hash | **5,031** | 12,670 | 11,000 | 11,887 |
| NGINX escape | **5,612** | 13,386 | 14,519 | 15,478 |

## Apple compiler change

The PR #8 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The ten original tasks have identical FTFTLC instruction listings, so their small differences show timing variation.

| Workload | PR #8 µs | New µs | Change | PR #8 cycles | New cycles | PR #8 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 11.1655 | 11.1797 | +0.13% | 35,559 | 35,606 | 168,992 | 169,010 |
| FIR | 1.7023 | 1.7042 | +0.11% | 5,459 | 5,459 | 26,849 | 26,850 |
| Fluid | 13.2078 | 13.2013 | -0.05% | 40,843 | 40,855 | 310,062 | 310,063 |
| JSON scan | 4.0254 | 4.0301 | +0.12% | 12,523 | 12,521 | 51,738 | 51,739 |
| Lookup | 3.6231 | 3.6359 | +0.35% | 11,332 | 11,337 | 59,003 | 59,006 |
| Decimal | 2.6845 | 2.6923 | +0.29% | 8,636 | 8,633 | 67,664 | 67,666 |
| Histogram | 3.2775 | 3.2722 | -0.16% | 10,051 | 10,054 | 69,528 | 69,529 |
| Gzip | 62.1109 | 62.1607 | +0.08% | 200,008 | 199,885 | 654,626 | 654,670 |
| Composite | 0.9245 | 0.9252 | +0.07% | 2,845 | 2,845 | 14,909 | 14,910 |
| Varints | 3.5021 | 3.5408 | +1.10% | 10,927 | 11,103 | 54,468 | 54,469 |
| Q8 dot | 0.1142 | 0.1145 | +0.29% | 353 | 353 | 1,639 | 1,638 |
| Sobel | 0.6751 | 0.6015 | -10.89% | 2,018 | 1,798 | 13,176 | 11,503 |
| Block SAD | 0.1139 | 0.1129 | -0.87% | 362 | 359 | 1,720 | 1,719 |
| NGINX hash | 1.5922 | 1.5857 | -0.41% | 5,059 | 5,031 | 42,670 | 42,669 |
| NGINX escape | 2.1942 | 1.8248 | -16.83% | 6,751 | 5,612 | 44,178 | 42,127 |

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

In a [separate run](byte-control.json), the PR #9 and new FTFTLC workers ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

| Workload | PR #9 µs | New µs | CPU time change | PR #9 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1323 | 0.1000 | -24.4% | 2,972 | 1,957 |
| Sobel | 0.3480 | 0.2905 | -16.5% | 11,011 | 8,726 |
| Block SAD | 0.0465 | 0.0465 | -0.0% | 829 | 843 |
| NGINX hash | 1.0823 | 1.0828 | +0.0% | 44,413 | 44,403 |
| NGINX escape | 1.5883 | 1.5111 | -4.9% | 49,258 | 46,794 |

We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #9 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.0823 | 0.3% | 1.0828 | 0.2% | +0.0% |
| NGINX hash | Repeat | 1.0814 | 0.1% | 1.0788 | 0.5% | -0.2% |
| NGINX escape | First | 1.5883 | 0.4% | 1.5111 | 0.4% | -4.9% |
| NGINX escape | Repeat | 1.5910 | 0.2% | 1.5102 | 0.4% | -5.1% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC still dispatched to AVX-VNNI for Q8. The next comparison tests Clang and GCC with AVX-VNNI enabled. See the [x64 assembly study](../packed.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.1016** | 0.2373 | 0.1950 | 0.2447 |
| Sobel | **0.2941** | 2.8999 | 2.8718 | 3.0576 |
| Block SAD | **0.0477** | 0.0479 | 0.1901 | 0.0478 |
| NGINX hash | **1.0956** | 2.9816 | 2.6196 | 2.7253 |
| NGINX escape | **1.5692** | 2.6694 | 2.7706 | 2.9863 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | 0.49 | 0.34 | **0.11** | 0.28 |
| Sobel | **0.20** | 0.42 | 0.36 | 0.26 |
| Block SAD | **0.13** | 0.43 | 0.18 | 0.44 |
| NGINX hash | 0.55 | **0.24** | 0.55 | 0.33 |
| NGINX escape | **0.24** | 0.67 | 0.31 | 0.36 |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **1,958** | 6,931 | 4,372 | 5,653 |
| Sobel | **8,721** | 112,444 | 102,153 | 104,257 |
| Block SAD | **836** | 1,488 | 4,381 | 1,111 |
| NGINX hash | **44,403** | 87,974 | 83,264 | 91,571 |
| NGINX escape | **46,800** | 119,534 | 119,538 | 131,690 |

## Windows Q8 instruction sets

An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with its AVX2 fallback. Clang and GCC could use AVX-VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.

| Driver | Flags | CPU ns | MAD | Estimated instructions |
|---|---|---:|---:|---:|
| FTFTLC | `-O3` | 101.97 | 0.27% | 1,956 |
| FTFTLC | `-O3 -mno-avxvnni` | 134.91 | 0.34% | 2,975 |
| Clang | `-O3 -mavx2 -mbmi2 -mavxvnni` | 195.49 | 0.65% | 4,372 |
| GCC | `-O3 -mavx2 -mbmi2 -mavxvnni` | 244.97 | 0.24% | 6,165 |

## Windows compiler change

In a [separate two-process run](control.json), the pre-0.2 and 0.2 FTFTLC workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.

* Lookup went from 2.025 to 1.971 µs (-2.67% CPU time).
* Decimal went from 2.925 to 1.863 µs (-36.31% CPU time).

## Additional Windows inputs

These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. The FTFTLC ten-task executable is byte-identical across the two studies. The Clang executable changed.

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
