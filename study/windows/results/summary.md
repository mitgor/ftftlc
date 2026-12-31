# Four compilers on two native hosts

[Method and assembly](../README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](apple.json) · [Windows instruction traces](trace.json)

Each result is a median per task at `-O3`. The lowest median is bold. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.628** | 15.614 | 11.054 | 4.794 |
| FIR | **1.294** | 8.949 | 6.321 | 11.029 |
| Fluid | **13.425** | 18.513 | 20.650 | 19.203 |
| JSON scan | **3.003** | 9.722 | 7.274 | 7.064 |
| Lookup | **2.047** | 2.584 | 2.353 | 2.525 |
| Decimal | **2.949** | 6.196 | 4.950 | 5.639 |
| Histogram | 3.049 | 3.048 | **2.561** | 2.567 |
| Gzip | 115.825 | 129.408 | 118.733 | **105.647** |
| Composite | **0.683** | 3.863 | 1.467 | 3.685 |
| Varints | **2.117** | 4.084 | 3.306 | 5.154 |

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
| Heapsort | **175,864** | 192,708 | 199,113 | 197,439 |
| FIR | **20,997** | 285,619 | 174,541 | 383,549 |
| Fluid | **354,994** | 420,270 | 513,665 | 439,027 |
| JSON scan | **60,057** | 301,195 | 309,227 | 266,234 |
| Lookup | 72,858 | 81,980 | **72,270** | 81,127 |
| Decimal | **92,576** | 172,019 | 187,993 | 169,978 |
| Histogram | 69,688 | 69,686 | **57,460** | 57,463 |
| Gzip | **1,718,678** | 2,372,641 | 2,154,773 | 2,148,494 |
| Composite | **16,445** | 100,376 | 34,889 | 94,245 |
| Varints | **73,136** | 135,796 | 154,525 | 151,456 |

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
| Heapsort | **19,863** | 67,082 | 47,448 | 20,636 |
| FIR | **5,552** | 38,392 | 27,128 | 47,263 |
| Fluid | **57,518** | 79,520 | 88,503 | 82,276 |
| JSON scan | **12,910** | 41,675 | 31,133 | 30,310 |
| Lookup | **8,798** | 11,088 | 10,090 | 10,829 |
| Decimal | **12,675** | 26,581 | 21,152 | 24,237 |
| Histogram | 13,074 | 13,089 | 11,011 | **11,008** |
| Gzip | 496,854 | 555,342 | 509,764 | **452,993** |
| Composite | **2,926** | 16,604 | 6,299 | 15,827 |
| Varints | **9,087** | 17,506 | 14,176 | 22,096 |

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
| varints-shuffled | **1.969** | 4.039 | 3.193 | 5.029 |
| varints-grouped | **1.968** | 4.000 | 3.197 | 4.694 |
| heap-1024 | **4.655** | 15.618 | 11.198 | 4.822 |
| heap-4096 | 58.423 | 72.394 | **53.945** | 114.286 |
| structural-shuffled | **2.111** | 10.412 | 6.267 | 5.905 |
| structural-grouped | **2.107** | 7.883 | 6.512 | 6.000 |
| lookup-256 | **0.858** | 1.213 | 0.972 | 1.154 |
| lookup-896 | **9.936** | 10.537 | 9.987 | 13.121 |
| heap-1536 | **7.411** | 24.170 | 17.556 | 7.690 |
| heap-1537 | **7.439** | 24.341 | 17.577 | 7.684 |
| heap-2816 | 40.584 | 47.591 | 34.500 | **23.166** |
| heap-2817 | 37.711 | 47.689 | 34.346 | **23.231** |
