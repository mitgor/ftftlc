# Apple M4 Max results

[Assembly and method](README.md) · [CSV](apple.csv) · [Raw counters](raw/run.json) · [All batches](raw/) · [Release control](control/run.json)

All four compilers built the same 15 workloads at `-O3`. Each ratio divides the rival median by the FTFTLC median. The geometric mean gives each task equal weight. The last column uses the best rival for each task and metric.

| Metric | FTFTLC wins | vs FTLC 0.6.2 | vs Apple Clang 21 | vs GCC 16.2 | vs best rival |
|---|---:|---:|---:|---:|---:|
| CPU time | 15/15 | 2.60× | 2.03× | 2.40× | 1.87× |
| Cycles | 15/15 | 2.60× | 2.03× | 2.40× | 1.87× |
| Instructions | 15/15 | 2.82× | 2.28× | 2.76× | 2.02× |

![CPU time and retired instructions](comparison.svg)

## Changes from 0.5.0

A separate two-worker run compared the release and current executables. Negative values mean a reduction. The last three inputs are additional checks outside the standard suite. See the [control CSV](control.csv) for absolute counts and dispersion.

| Task | 0.5.0 ns | Current ns | CPU change | Cycle change | Instruction change | CPU change including migrations |
|---|---:|---:|---:|---:|---:|---:|
| Heapsort | 11,269.67 | 11,075.25 | -1.73% | -1.85% | -10.77% | -2.43% |
| Block SAD | 119.48 | 119.42 | -0.05% | -0.17% | -7.91% | -0.03% |
| Heap, 4,096 keys | 59,901.45 | 58,179.35 | -2.87% | -2.88% | -11.95% | -3.88% |
| SAD, 4 blocks | 15.00 | 14.95 | -0.34% | -0.43% | -7.26% | -0.60% |
| SAD, 31 blocks | 117.56 | 117.42 | -0.12% | -0.35% | -6.98% | +0.36% |

## Standard suite

Bold marks the lowest unrounded median. Each worker warmed up for three CPU seconds, then collected ten samples of at least two CPU seconds each. The CSV includes all-batch CPU time, the fraction of retained batches, wall time and median absolute deviation. Small timing differences can reverse with scheduling or frequency changes.

### Process CPU time in µs per call

| Workload | FTFTLC | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Decimal | **2.2701** | 4.7085 | 5.7771 | 6.3041 |
| Histogram | **2.8433** | 3.4145 | 3.1676 | 3.2685 |
| FIR | **1.4479** | 9.4107 | 1.8078 | 7.4784 |
| Heapsort | **8.9359** | 10.0262 | 11.5264 | 11.7878 |
| Gzip | **63.4376** | 171.8116 | 153.5810 | 142.1329 |
| Alpha blend | **0.4512** | 3.2747 | 1.1842 | 3.4751 |
| JSON scan | **3.9383** | 13.2832 | 13.4241 | 16.0791 |
| Varints | **3.5762** | 6.1196 | 4.1667 | 4.8860 |
| Lookup | **1.9662** | 4.3131 | 4.0938 | 5.0476 |
| Fluid dynamics | **12.2908** | 18.3530 | 15.5213 | 15.3963 |
| Q8 dot | **0.1071** | 0.2598 | 0.1127 | 0.1119 |
| Sobel | **0.5184** | 3.5787 | 3.1831 | 3.1267 |
| Block SAD | **0.0991** | 0.1521 | 0.2274 | 0.1148 |
| NGINX hash | **1.7648** | 4.0292 | 3.5056 | 3.7782 |
| NGINX escape | **1.0385** | 4.3174 | 4.7476 | 5.0759 |

### CPU cycles per call

| Workload | FTFTLC | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Decimal | **8,554** | 18,261 | 22,183 | 24,185 |
| Histogram | **10,046** | 12,044 | 11,097 | 11,379 |
| FIR | **5,453** | 34,984 | 6,806 | 28,102 |
| Heapsort | **34,109** | 38,244 | 44,006 | 45,041 |
| Gzip | **213,417** | 578,545 | 516,497 | 478,026 |
| Alpha blend | **1,422** | 10,334 | 3,738 | 10,981 |
| JSON scan | **12,586** | 42,485 | 42,871 | 51,484 |
| Varints | **10,940** | 18,766 | 12,796 | 14,957 |
| Lookup | **6,240** | 13,623 | 12,896 | 15,904 |
| Fluid dynamics | **40,618** | 60,647 | 51,320 | 50,854 |
| Q8 dot | **345** | 840 | 361 | 360 |
| Sobel | **1,779** | 12,069 | 10,731 | 10,543 |
| Block SAD | **356** | 547 | 818 | 413 |
| NGINX hash | **5,520** | 12,640 | 10,953 | 11,848 |
| NGINX escape | **3,175** | 13,195 | 14,509 | 15,514 |

### Retired instructions per call

| Workload | FTFTLC | FTLC 0.6.2 | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Decimal | **67,641** | 92,600 | 145,834 | 147,885 |
| Histogram | **69,521** | 82,142 | 82,059 | 90,256 |
| FIR | **26,835** | 248,948 | 37,799 | 232,616 |
| Heapsort | **150,521** | 175,785 | 169,078 | 206,497 |
| Gzip | **778,176** | 1,497,339 | 1,768,322 | 1,661,387 |
| Alpha blend | **6,112** | 67,648 | 18,995 | 67,640 |
| JSON scan | **51,719** | 180,906 | 247,345 | 212,043 |
| Varints | **54,456** | 102,610 | 103,710 | 107,910 |
| Lookup | **41,609** | 67,007 | 64,788 | 73,692 |
| Fluid dynamics | **309,909** | 415,159 | 341,076 | 336,932 |
| Q8 dot | **1,290** | 6,163 | 2,831 | 2,835 |
| Sobel | **10,508** | 112,077 | 100,749 | 92,662 |
| Block SAD | **1,582** | 3,409 | 4,111 | 2,004 |
| NGINX hash | **42,668** | 68,077 | 73,518 | 77,618 |
| NGINX escape | **17,669** | 107,160 | 98,957 | 131,447 |
