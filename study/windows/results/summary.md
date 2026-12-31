# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_packed/run.json) · [Windows instruction traces](trace.json)

The first ten tasks use the original worker. The five additional tasks use separate C and C++ workers. All 15 Apple tasks ran alongside the PR #8 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_packed/README.md) includes the raw batches, timing including migrations, and the control build. All 15 Windows workloads were rerun on the Ryzen 9 9950X3D. The [x64 assembly study](../simd.md) explains the separate comparison with PR #7.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_packed/results.md) · [Final Apple rebuild](../../apple_packed/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.633** | 15.747 | 11.157 | 4.822 |
| FIR | **1.303** | 8.990 | 6.380 | 11.087 |
| Fluid | **13.569** | 18.757 | 20.919 | 19.336 |
| JSON scan | **3.047** | 9.826 | 7.359 | 7.160 |
| Lookup | **2.012** | 2.591 | 2.362 | 2.537 |
| Decimal | **1.910** | 6.304 | 5.007 | 5.746 |
| Histogram | **2.244** | 3.097 | 2.611 | 2.604 |
| Gzip | **71.626** | 132.630 | 121.153 | 108.331 |
| Composite | **0.690** | 3.911 | 1.487 | 3.728 |
| Varints | **2.124** | 4.125 | 3.334 | 5.197 |
| Q8 dot | **0.1374** | 0.2419 | 0.4916 | 0.3486 |
| Sobel | **0.3659** | 3.0061 | 3.0369 | 3.1715 |
| Block SAD | **0.0491** | 0.0494 | 0.4484 | 0.0983 |
| NGINX hash | **1.0982** | 2.9991 | 2.6422 | 2.7471 |
| NGINX escape | **1.6379** | 2.6789 | 2.7959 | 3.1833 |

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
| Heapsort | **167,246** | 192,710 | 199,113 | 197,439 |
| FIR | **20,989** | 285,624 | 174,541 | 383,549 |
| Fluid | **354,994** | 420,282 | 513,665 | 439,027 |
| JSON scan | **60,058** | 301,198 | 309,227 | 266,234 |
| Lookup | **63,116** | 81,980 | 72,270 | 81,127 |
| Decimal | **67,625** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,923** | 69,683 | 57,460 | 57,463 |
| Gzip | **1,411,899** | 2,372,635 | 2,154,773 | 2,148,494 |
| Composite | **16,447** | 100,377 | 34,889 | 94,243 |
| Varints | **73,134** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **2,983** | 6,925 | 8,971 | 10,779 |
| Sobel | **11,013** | 112,444 | 102,345 | 104,257 |
| Block SAD | **839** | 1,488 | 11,731 | 2,390 |
| NGINX hash | **44,404** | 87,980 | 83,264 | 91,057 |
| NGINX escape | **49,257** | 119,535 | 119,538 | 139,882 |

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
| Heapsort | **19,941** | 67,690 | 47,894 | 20,807 |
| FIR | **5,587** | 38,621 | 27,335 | 47,532 |
| Fluid | **58,326** | 80,566 | 89,790 | 83,345 |
| JSON scan | **13,057** | 42,213 | 31,576 | 30,716 |
| Lookup | **8,617** | 11,160 | 10,126 | 10,875 |
| Decimal | **8,234** | 27,025 | 21,495 | 24,607 |
| Histogram | **9,629** | 13,289 | 11,183 | 11,196 |
| Gzip | **307,439** | 568,495 | 520,648 | 464,244 |
| Composite | **2,956** | 16,771 | 6,362 | 15,990 |
| Varints | **9,117** | 17,628 | 14,274 | 22,259 |
| Q8 dot | **592** | 1,047 | 2,123 | 1,502 |
| Sobel | **1,573** | 12,931 | 12,983 | 13,596 |
| Block SAD | **211** | 212 | 1,921 | 421 |
| NGINX hash | **4,706** | 12,893 | 11,350 | 11,776 |
| NGINX escape | **7,021** | 11,485 | 11,998 | 13,625 |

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

In a [separate run](byte-control.json), the PR #7 and new FTFTLC workers ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../simd.md) for each change.

| Workload | PR #7 µs | New µs | CPU time change | PR #7 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1540 | 0.1392 | -9.6% | 2,466 | 2,979 |
| Sobel | 0.4369 | 0.3671 | -16.0% | 16,029 | 11,013 |
| Block SAD | 0.0489 | 0.0491 | +0.4% | 845 | 842 |
| NGINX hash | 1.3276 | 1.3560 | +2.1% | 44,403 | 44,403 |
| NGINX escape | 4.4848 | 2.5065 | -44.1% | 103,167 | 49,252 |

Other processes were busy during the NGINX measurements. We [repeated both](nginx-repeat.json) on the same binaries. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #7 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.3276 | 15.0% | 1.3560 | 16.0% | +2.1% |
| NGINX hash | Repeat | 1.1005 | 0.7% | 1.0987 | 0.8% | -0.2% |
| NGINX escape | First | 4.4848 | 6.1% | 2.5065 | 7.2% | -44.1% |
| NGINX escape | Repeat | 2.2164 | 0.3% | 1.6156 | 0.5% | -27.1% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). See the [x64 assembly study](../simd.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.1350** | 0.2388 | 0.1955 | 0.2458 |
| Sobel | **0.3539** | 2.9070 | 2.8772 | 3.0422 |
| Block SAD | **0.0479** | 0.0482 | 0.1917 | 0.0481 |
| NGINX hash | **1.0970** | 3.0058 | 2.6438 | 2.7373 |
| NGINX escape | **1.6374** | 2.6883 | 2.7918 | 3.0148 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | 0.31 | 0.63 | 0.23 | **0.22** |
| Sobel | 0.30 | 0.54 | **0.21** | 0.45 |
| Block SAD | **0.19** | 0.32 | 0.56 | 0.28 |
| NGINX hash | 0.57 | 0.31 | 0.52 | **0.24** |
| NGINX escape | 0.41 | 0.30 | **0.21** | 0.37 |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **2,980** | 6,929 | 4,372 | 5,653 |
| Sobel | **11,012** | 112,445 | 102,153 | 104,257 |
| Block SAD | **845** | 1,497 | 4,381 | 1,111 |
| NGINX hash | **44,404** | 87,995 | 83,264 | 91,571 |
| NGINX escape | **49,258** | 119,534 | 119,538 | 131,690 |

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
