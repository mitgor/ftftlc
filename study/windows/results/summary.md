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
| Heapsort | **4.592** | 15.656 | 11.075 | 4.820 |
| FIR | **1.296** | 8.982 | 6.332 | 11.036 |
| Fluid | **13.431** | 18.608 | 20.718 | 19.214 |
| JSON scan | **3.006** | 9.713 | 7.250 | 7.044 |
| Lookup | **1.999** | 2.592 | 2.360 | 2.524 |
| Decimal | **1.901** | 6.250 | 4.970 | 5.694 |
| Histogram | **2.213** | 3.060 | 2.579 | 2.572 |
| Gzip | **70.463** | 130.685 | 119.521 | 106.482 |
| Composite | **0.682** | 3.862 | 1.466 | 3.688 |
| Varints | **2.106** | 4.084 | 3.302 | 5.119 |
| Q8 dot | **0.2354** | 0.2357 | 0.4794 | 0.3377 |
| Sobel | 2.8760 | **2.8715** | 2.8826 | 3.0266 |
| Block SAD | 0.0480 | **0.0480** | 0.4379 | 0.0954 |
| NGINX hash | 2.9346 | 2.9254 | **2.5784** | 2.6789 |
| NGINX escape | **2.6677** | 2.6759 | 2.7710 | 3.1697 |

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
| Heapsort | **167,247** | 192,714 | 199,113 | 197,439 |
| FIR | **20,999** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,994** | 420,268 | 513,665 | 439,027 |
| JSON scan | **60,058** | 301,199 | 309,227 | 266,234 |
| Lookup | **63,108** | 81,982 | 72,270 | 81,127 |
| Decimal | **67,627** | 172,017 | 187,993 | 169,978 |
| Histogram | **36,924** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,893** | 2,372,637 | 2,154,773 | 2,148,494 |
| Composite | **16,447** | 100,372 | 34,889 | 94,245 |
| Varints | **73,136** | 135,796 | 154,525 | 151,456 |
| Q8 dot | 6,931 | **6,924** | 8,983 | 10,779 |
| Sobel | 112,444 | 112,440 | **102,345** | 104,257 |
| Block SAD | **1,485** | 1,487 | 11,731 | 2,390 |
| NGINX hash | 87,988 | 87,986 | **83,264** | 91,059 |
| NGINX escape | **119,536** | 119,538 | 119,538 | 139,882 |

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
| Heapsort | **19,725** | 67,242 | 47,624 | 20,662 |
| FIR | **5,552** | 38,466 | 27,144 | 47,336 |
| Fluid | **57,681** | 79,799 | 88,989 | 82,451 |
| JSON scan | **12,895** | 41,687 | 31,124 | 30,276 |
| Lookup | **8,589** | 11,115 | 10,119 | 10,849 |
| Decimal | **8,148** | 26,791 | 21,349 | 24,417 |
| Histogram | **9,503** | 13,149 | 11,054 | 11,052 |
| Gzip | **302,550** | 559,925 | 512,706 | 456,369 |
| Composite | **2,927** | 16,594 | 6,304 | 15,846 |
| Varints | **9,041** | 17,511 | 14,177 | 21,983 |
| Q8 dot | **1,010** | 1,011 | 2,058 | 1,448 |
| Sobel | 12,316 | **12,315** | 12,369 | 12,977 |
| Block SAD | 206 | **206** | 1,878 | 409 |
| NGINX hash | 12,586 | 12,594 | **11,087** | 11,494 |
| NGINX escape | **11,467** | 11,478 | 11,893 | 13,566 |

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

## Windows compiler change

In a [separate two-process run](control.json), the previous and current workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.

* Lookup went from 2.025 to 1.971 µs (-2.67% CPU time).
* Decimal went from 2.925 to 1.863 µs (-36.31% CPU time).

## Additional Windows inputs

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
