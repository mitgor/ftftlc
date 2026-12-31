# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](apple.json) · [Windows instruction traces](trace.json)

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
