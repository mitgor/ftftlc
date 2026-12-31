# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](apple.json) · [Windows instruction traces](trace.json)

The first ten tasks use the original worker. The five additional tasks use separate C and C++ workers. The Mac was heavily loaded for those five. Q8 ran on efficiency cores and SAD ran mostly on them. Compare compilers within each row. The [Apple study](../../../benchmarks/compute/blocks.md) includes an earlier trial on performance cores.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Apple compute samples](../../../benchmarks/compute/results/blocks.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.592** | 15.633 | 11.066 | 4.815 |
| FIR | **1.295** | 8.980 | 6.318 | 11.024 |
| Fluid | **13.377** | 18.603 | 20.674 | 19.172 |
| JSON scan | **3.011** | 9.678 | 7.265 | 7.074 |
| Lookup | **2.006** | 2.590 | 2.347 | 2.528 |
| Decimal | **1.903** | 6.240 | 4.977 | 5.707 |
| Histogram | **2.216** | 3.063 | 2.571 | 2.575 |
| Gzip | **70.513** | 130.587 | 119.360 | 106.205 |
| Composite | **0.682** | 3.871 | 1.468 | 3.691 |
| Varints | **2.109** | 4.080 | 3.306 | 5.152 |
| Q8 dot | **0.1479** | 0.2352 | 0.4791 | 0.3355 |
| Sobel | **0.4220** | 2.9073 | 2.9137 | 3.0641 |
| Block SAD | **0.0474** | 0.0477 | 0.4439 | 0.0948 |
| NGINX hash | **1.0912** | 2.9836 | 2.6231 | 2.7200 |
| NGINX escape | **2.2397** | 2.6691 | 2.7753 | 3.1645 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **10.240** | 11.033 | 12.777 | 13.126 |
| FIR | **1.798** | 11.582 | 2.229 | 9.251 |
| Fluid | **13.181** | 19.499 | 16.570 | 16.449 |
| JSON scan | **3.668** | 12.612 | 12.144 | 14.649 |
| Lookup | **2.979** | 3.487 | 3.297 | 4.064 |
| Decimal | **2.322** | 4.858 | 5.945 | 6.457 |
| Histogram | **3.805** | 4.571 | 4.227 | 4.354 |
| Gzip | **59.411** | 172.888 | 153.126 | 142.701 |
| Composite | **0.926** | 3.724 | 1.214 | 3.712 |
| Varints | **3.378** | 5.663 | 4.005 | 4.599 |
| Q8 dot | **0.3333** | 1.5202 | 0.5269 | 0.4035 |
| Sobel | **3.9393** | 14.3063 | 12.9839 | 12.8874 |
| Block SAD | **0.3059** | 0.5883 | 0.6633 | 0.3906 |
| NGINX hash | **7.5523** | 10.5277 | 12.8149 | 12.9110 |
| NGINX escape | **14.6251** | 18.6717 | 14.8341 | 17.4866 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,247** | 192,707 | 199,113 | 197,439 |
| FIR | **20,996** | 285,607 | 174,541 | 383,549 |
| Fluid | **354,995** | 420,269 | 513,665 | 439,027 |
| JSON scan | **60,056** | 301,192 | 309,227 | 266,234 |
| Lookup | **63,117** | 81,984 | 72,270 | 81,127 |
| Decimal | **67,621** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,923** | 69,679 | 57,460 | 57,463 |
| Gzip | **1,411,894** | 2,372,638 | 2,154,773 | 2,148,494 |
| Composite | **16,448** | 100,376 | 34,889 | 94,245 |
| Varints | **73,137** | 135,800 | 154,525 | 151,456 |
| Q8 dot | **2,458** | 6,931 | 8,971 | 10,779 |
| Sobel | **16,035** | 112,444 | 102,345 | 104,257 |
| Block SAD | **845** | 1,490 | 11,731 | 2,390 |
| NGINX hash | **44,407** | 87,978 | 83,264 | 91,059 |
| NGINX escape | **103,152** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,934** | 176,038 | 169,152 | 206,569 |
| FIR | **26,843** | 249,028 | 37,813 | 232,669 |
| Fluid | **309,983** | 415,259 | 341,144 | 337,000 |
| JSON scan | **51,701** | 184,127 | 247,281 | 211,964 |
| Lookup | **58,970** | 66,989 | 64,770 | 73,670 |
| Decimal | **67,652** | 92,628 | 145,865 | 147,910 |
| Histogram | **69,544** | 82,193 | 82,104 | 90,305 |
| Gzip | **654,576** | 1,543,321 | 1,768,772 | 1,661,934 |
| Composite | **14,908** | 67,658 | 18,999 | 67,658 |
| Varints | **54,455** | 102,612 | 103,705 | 107,911 |
| Q8 dot | **1,620** | 10,064 | 2,853 | 2,852 |
| Sobel | **31,067** | 101,336 | 101,303 | 93,203 |
| Block SAD | **1,732** | 3,431 | 4,139 | 2,019 |
| NGINX hash | **47,892** | 68,465 | 74,006 | 78,102 |
| NGINX escape | **91,345** | 124,281 | 99,521 | 132,125 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,703** | 67,199 | 47,503 | 20,660 |
| FIR | **5,555** | 38,467 | 27,159 | 47,376 |
| Fluid | **57,449** | 79,615 | 88,737 | 82,239 |
| JSON scan | **12,919** | 41,619 | 31,174 | 30,304 |
| Lookup | **8,586** | 11,113 | 10,107 | 10,840 |
| Decimal | **8,152** | 26,808 | 21,342 | 24,465 |
| Histogram | **9,496** | 13,141 | 11,052 | 11,049 |
| Gzip | **302,579** | 559,559 | 512,590 | 456,001 |
| Composite | **2,927** | 16,593 | 6,300 | 15,823 |
| Varints | **9,044** | 17,552 | 14,180 | 22,110 |
| Q8 dot | **634** | 1,008 | 2,056 | 1,445 |
| Sobel | **1,805** | 12,449 | 12,504 | 13,129 |
| Block SAD | **204** | 205 | 1,906 | 407 |
| NGINX hash | **4,678** | 12,801 | 11,273 | 11,684 |
| NGINX escape | **9,630** | 11,459 | 11,888 | 13,560 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,931** | 38,573 | 44,730 | 46,101 |
| FIR | **5,576** | 36,041 | 6,944 | 28,670 |
| Fluid | **41,102** | 61,201 | 51,871 | 51,262 |
| JSON scan | **12,689** | 44,266 | 42,563 | 51,247 |
| Lookup | **11,678** | 13,649 | 12,908 | 15,894 |
| Decimal | **8,756** | 18,486 | 22,488 | 24,432 |
| Histogram | **11,148** | 13,459 | 12,467 | 12,725 |
| Gzip | **204,576** | 596,604 | 531,940 | 495,151 |
| Composite | **2,900** | 11,595 | 3,824 | 11,413 |
| Varints | **11,048** | 18,667 | 12,952 | 14,845 |
| Q8 dot | **566** | 2,586 | 893 | 678 |
| Sobel | **6,735** | 24,501 | 22,138 | 22,101 |
| Block SAD | **538** | 1,036 | 1,162 | 681 |
| NGINX hash | **13,718** | 19,040 | 23,203 | 23,303 |
| NGINX escape | **25,149** | 32,033 | 25,379 | 29,884 |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). See the [x64 assembly study](../bytes.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.1489** | 0.2369 | 0.1944 | 0.2436 |
| Sobel | **0.4206** | 2.9066 | 2.8690 | 3.0515 |
| Block SAD | 0.0478 | **0.0478** | 0.1908 | 0.0480 |
| NGINX hash | **1.0860** | 2.9875 | 2.6254 | 2.7243 |
| NGINX escape | **2.2423** | 2.6713 | 2.7786 | 3.0105 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.18** | 0.22 | 0.26 | 0.32 |
| Sobel | 0.27 | **0.16** | 0.37 | 0.38 |
| Block SAD | 0.56 | 0.38 | **0.32** | 0.35 |
| NGINX hash | 0.22 | 0.42 | **0.20** | 0.26 |
| NGINX escape | 0.42 | 0.36 | 0.27 | **0.20** |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **2,458** | 6,929 | 4,372 | 5,653 |
| Sobel | **16,035** | 112,443 | 102,153 | 104,257 |
| Block SAD | **842** | 1,484 | 4,381 | 1,111 |
| NGINX hash | **44,411** | 87,980 | 83,264 | 91,571 |
| NGINX escape | **103,157** | 119,534 | 119,538 | 131,690 |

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
