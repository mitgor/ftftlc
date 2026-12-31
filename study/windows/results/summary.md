# Four compilers on two native hosts

[Method and assembly](../README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](apple.json) · [Windows instruction traces](trace.json)

Each result is a median per task at `-O3`. The lowest median is bold. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.582** | 15.632 | 11.074 | 4.819 |
| FIR | **1.289** | 8.946 | 6.304 | 11.020 |
| Fluid | **13.410** | 18.563 | 20.596 | 19.101 |
| JSON scan | **3.002** | 9.686 | 7.278 | 7.037 |
| Lookup | **2.049** | 2.575 | 2.351 | 2.521 |
| Decimal | **2.948** | 6.191 | 4.933 | 5.642 |
| Histogram | **2.224** | 3.064 | 2.580 | 2.578 |
| Gzip | **70.488** | 130.285 | 119.675 | 106.462 |
| Composite | **0.683** | 3.868 | 1.466 | 3.685 |
| Varints | **2.118** | 4.065 | 3.296 | 5.129 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | 12.624 | **12.611** | 14.513 | 15.243 |
| FIR | **1.794** | 11.415 | 2.237 | 9.149 |
| Fluid | **14.053** | 20.752 | 17.590 | 17.302 |
| JSON scan | 13.725 | 14.335 | **13.665** | 16.350 |
| Lookup | 4.411 | 4.438 | **4.256** | 5.178 |
| Decimal | **5.911** | 5.944 | 7.239 | 7.946 |
| Histogram | **3.321** | 3.971 | 3.696 | 3.780 |
| Gzip | **69.628** | 189.542 | 167.074 | 157.326 |
| Composite | **0.926** | 3.670 | 1.214 | 3.592 |
| Varints | **3.605** | 5.996 | 4.186 | 4.765 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,246** | 192,707 | 199,113 | 197,439 |
| FIR | **20,996** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,995** | 420,271 | 513,665 | 439,027 |
| JSON scan | **60,053** | 301,201 | 309,227 | 266,234 |
| Lookup | 72,858 | 81,983 | **72,270** | 81,127 |
| Decimal | **92,573** | 172,017 | 187,993 | 169,978 |
| Histogram | **36,924** | 69,687 | 57,460 | 57,463 |
| Gzip | **1,411,893** | 2,372,641 | 2,154,773 | 2,148,494 |
| Composite | **16,447** | 100,374 | 34,889 | 94,245 |
| Varints | **73,138** | 135,801 | 154,525 | 151,456 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | 176,121 | 176,121 | **169,235** | 206,690 |
| FIR | **26,853** | 249,070 | 37,824 | 232,710 |
| Fluid | **310,084** | 415,385 | 341,300 | 337,179 |
| JSON scan | **154,750** | 184,258 | 247,374 | 212,142 |
| Lookup | 67,037 | 67,032 | **64,813** | 73,722 |
| Decimal | 92,653 | **92,652** | 145,899 | 147,952 |
| Histogram | **69,526** | 82,176 | 82,086 | 90,284 |
| Gzip | **687,190** | 1,543,867 | 1,769,006 | 1,662,435 |
| Composite | **14,906** | 67,651 | 18,998 | 67,646 |
| Varints | **54,473** | 102,634 | 103,728 | 107,934 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,694** | 67,211 | 47,488 | 20,642 |
| FIR | **5,549** | 38,357 | 27,098 | 47,242 |
| Fluid | **57,469** | 79,539 | 88,484 | 82,211 |
| JSON scan | **12,877** | 41,485 | 31,193 | 30,245 |
| Lookup | **8,799** | 11,075 | 10,085 | 10,815 |
| Decimal | **12,660** | 26,568 | 21,141 | 24,229 |
| Histogram | **9,531** | 13,158 | 11,055 | 11,066 |
| Gzip | **303,197** | 559,683 | 513,445 | 456,644 |
| Composite | **2,926** | 16,595 | 6,294 | 15,815 |
| Varints | **9,100** | 17,445 | 14,172 | 22,078 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | 39,690 | **39,640** | 45,681 | 47,960 |
| FIR | **5,651** | 36,006 | 7,059 | 28,802 |
| Fluid | **43,507** | 64,340 | 54,243 | 53,717 |
| JSON scan | 42,784 | 44,807 | **42,657** | 51,333 |
| Lookup | 14,001 | 14,125 | **13,535** | 16,313 |
| Decimal | **18,633** | 18,642 | 22,743 | 24,877 |
| Histogram | **10,349** | 12,417 | 11,537 | 11,755 |
| Gzip | **222,412** | 605,516 | 534,774 | 504,285 |
| Composite | **2,907** | 11,566 | 3,802 | 11,338 |
| Varints | **11,423** | 19,064 | 13,299 | 15,199 |

## Additional Windows inputs

[Order and size checks](windows-extra.json) and [distribution and threshold checks](probes.json) use the same executables. Values are median CPU µs. The 1,024-element check uses a different array from the main heapsort row. Lookup suffixes count occupied slots out of 1,024.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| varints-shuffled | **1.979** | 4.053 | 3.201 | 5.030 |
| varints-grouped | **1.971** | 3.993 | 3.209 | 4.705 |
| heap-1024 | **4.637** | 15.681 | 11.236 | 4.843 |
| heap-4096 | **45.212** | 72.557 | 54.042 | 116.235 |
| structural-shuffled | **2.114** | 10.435 | 6.311 | 5.939 |
| structural-grouped | **2.115** | 7.866 | 6.600 | 6.027 |
| lookup-256 | **0.856** | 1.211 | 0.968 | 1.151 |
| lookup-896 | **9.895** | 10.462 | 9.975 | 13.069 |
| heap-1536 | **7.342** | 24.215 | 17.590 | 7.691 |
| heap-1537 | **7.342** | 24.449 | 17.598 | 7.677 |
| heap-2816 | **23.056** | 47.725 | 34.601 | 23.524 |
| heap-2817 | **23.327** | 47.897 | 34.395 | 23.979 |

### Additional heapsort instructions

Estimated dynamic instructions per sort from [three paired traces](heap-trace.json) of each timed executable. The numeric suffix is the array length.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| heap-1024 | **167,957** | 193,542 | 199,994 | 198,318 |
| heap-1536 | **267,210** | 308,747 | 318,409 | 316,283 |
| heap-1537 | **267,434** | 308,991 | 318,679 | 316,526 |
| heap-2816 | **538,089** | 615,857 | 633,638 | 630,859 |
| heap-2817 | **538,667** | 616,449 | 634,263 | 631,399 |
| heap-4096 | **825,546** | 938,607 | 964,499 | 961,703 |
