# Apple M4 Max performance cores · Q8 at 31 blocks

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 302,689 of 340,446 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.877% and the combined share was 99.988%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.3683 | 2.3707 | 4.9519 | 6.1066 | 6.6495 | 61.2% |
| Histogram | 2.8294 | 2.8249 | 3.3709 | 3.1588 | 3.2412 | 10.4% |
| FIR | 1.5426 | 1.5289 | 10.0559 | 1.9227 | 7.9731 | 19.8% |
| Heapsort | 9.2236 | 9.2489 | 10.0162 | 11.5702 | 11.8973 | 20.3% |
| Gzip | 50.6932 | 50.7793 | 149.9996 | 132.8412 | 122.3704 | 58.6% |
| Composite | 0.3884 | 0.3915 | 3.0872 | 1.0210 | 3.0459 | 62.0% |
| JSON scan | 3.2076 | 3.1942 | 11.3702 | 10.9780 | 13.2059 | 70.8% |
| Varints | 3.1405 | 3.0705 | 5.1662 | 3.6076 | 4.1524 | 12.9% |
| Lookup | 3.3150 | 3.3260 | 3.9044 | 3.6847 | 4.5313 | 10.0% |
| Fluid | 11.3230 | 11.3253 | 16.9007 | 14.3107 | 14.1800 | 20.1% |
| Q8 dot | 0.0976 | 0.0965 | 0.4501 | 0.1033 | 0.1021 | 4.4% |
| Sobel | 0.6012 | 0.6013 | 3.8333 | 3.6044 | 3.5339 | 83.0% |
| Block SAD | 0.1099 | 0.1099 | 0.1682 | 0.2520 | 0.1271 | 13.6% |
| NGINX hash | 1.8382 | 1.8200 | 4.5615 | 3.9556 | 4.2621 | 53.5% |
| NGINX escape | 1.1856 | 1.1840 | 4.9839 | 5.4087 | 5.7534 | 78.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 6.7% | 5.6% | 5.5% | 4.4% | -1.2% |
| Cycles | 4.2% | 4.3% | 4.0% | 4.1% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,565 | 8,568 | 18,130 | 22,246 | 24,184 |
| Histogram | 10,038 | 10,041 | 12,030 | 11,101 | 11,373 |
| FIR | 5,441 | 5,440 | 34,862 | 6,786 | 28,072 |
| Heapsort | 35,144 | 35,135 | 37,954 | 44,090 | 45,086 |
| Gzip | 196,526 | 196,779 | 580,703 | 515,166 | 475,152 |
| Composite | 1,421 | 1,420 | 11,216 | 3,734 | 10,952 |
| JSON scan | 12,449 | 12,426 | 44,242 | 42,719 | 51,153 |
| Varints | 11,102 | 10,991 | 18,626 | 12,868 | 14,860 |
| Lookup | 11,617 | 11,624 | 13,671 | 12,917 | 15,881 |
| Fluid | 40,589 | 40,591 | 60,626 | 51,295 | 50,835 |
| Q8 dot | 346 | 346 | 1,597 | 362 | 361 |
| Sobel | 1,775 | 1,775 | 11,314 | 10,639 | 10,433 |
| Block SAD | 357 | 357 | 546 | 819 | 413 |
| NGINX hash | 5,105 | 5,049 | 12,658 | 10,961 | 11,862 |
| NGINX escape | 3,177 | 3,178 | 13,391 | 14,542 | 15,520 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,643 | 67,643 | 92,606 | 145,838 | 147,890 |
| Histogram | 69,501 | 69,501 | 82,142 | 82,059 | 90,256 |
| FIR | 26,836 | 26,837 | 248,960 | 37,802 | 232,627 |
| Heapsort | 168,886 | 168,889 | 175,981 | 169,090 | 206,506 |
| Gzip | 654,068 | 654,070 | 1,541,869 | 1,767,563 | 1,660,658 |
| Composite | 9,275 | 9,275 | 67,624 | 18,988 | 67,617 |
| JSON scan | 51,692 | 51,692 | 184,096 | 247,258 | 211,941 |
| Varints | 54,441 | 54,441 | 102,584 | 103,689 | 107,888 |
| Lookup | 54,849 | 54,849 | 66,999 | 64,783 | 73,685 |
| Fluid | 309,904 | 309,905 | 415,155 | 341,064 | 336,923 |
| Q8 dot | 1,273 | 1,273 | 10,000 | 2,830 | 2,834 |
| Sobel | 10,510 | 10,510 | 100,733 | 100,756 | 92,669 |
| Block SAD | 1,718 | 1,718 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,672 | 42,672 | 68,089 | 73,534 | 77,631 |
| NGINX escape | 17,671 | 17,671 | 123,548 | 98,974 | 131,458 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.35 | 0.47 | 0.39 | 0.62 | 0.45 |
| Histogram | 1.57 | 0.75 | 1.04 | 1.55 | 0.96 |
| FIR | 0.87 | 1.02 | 0.71 | 1.02 | 1.24 |
| Heapsort | 1.57 | 1.50 | 1.52 | 1.27 | 1.47 |
| Gzip | 0.58 | 0.58 | 0.41 | 0.88 | 0.55 |
| Composite | 0.82 | 1.13 | 0.68 | 0.76 | 1.08 |
| JSON scan | 0.37 | 0.22 | 0.39 | 0.83 | 0.66 |
| Varints | 3.86 | 1.70 | 3.58 | 2.50 | 4.06 |
| Lookup | 4.64 | 4.26 | 4.38 | 4.39 | 4.21 |
| Fluid | 1.61 | 2.08 | 2.10 | 1.67 | 2.10 |
| Q8 dot | 1.65 | 1.86 | 2.78 | 2.43 | 2.57 |
| Sobel | 1.23 | 1.09 | 1.46 | 1.48 | 1.44 |
| Block SAD | 2.95 | 2.97 | 2.78 | 2.65 | 3.06 |
| NGINX hash | 1.90 | 1.77 | 1.33 | 1.08 | 1.38 |
| NGINX escape | 0.88 | 0.72 | 1.18 | 0.94 | 1.47 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.999 | 99.998 | 99.997 | 99.997 | 99.997 |
| Histogram | 99.996 | 99.995 | 99.996 | 99.995 | 99.996 |
| FIR | 99.995 | 99.996 | 99.997 | 99.995 | 99.996 |
| Heapsort | 99.997 | 99.996 | 99.996 | 99.994 | 99.996 |
| Gzip | 99.997 | 99.997 | 99.997 | 99.998 | 99.996 |
| Composite | 99.999 | 99.999 | 99.998 | 99.999 | 99.998 |
| JSON scan | 99.998 | 99.997 | 99.999 | 99.998 | 99.998 |
| Varints | 99.985 | 99.983 | 99.984 | 99.985 | 99.983 |
| Lookup | 99.990 | 99.990 | 99.987 | 99.988 | 99.988 |
| Fluid | 99.997 | 99.997 | 99.996 | 99.997 | 99.996 |
| Q8 dot | 99.999 | 99.998 | 99.998 | 99.999 | 99.999 |
| Sobel | 99.986 | 99.984 | 99.986 | 99.987 | 99.984 |
| Block SAD | 99.996 | 99.997 | 99.997 | 99.996 | 99.996 |
| NGINX hash | 99.941 | 99.936 | 99.942 | 99.924 | 99.929 |
| NGINX escape | 99.952 | 99.949 | 99.948 | 99.952 | 99.949 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Histogram | 99.5 | 99.5 | 99.6 | 99.5 | 99.6 |
| FIR | 98.8 | 98.6 | 99.1 | 98.5 | 99.1 |
| Heapsort | 99.6 | 99.6 | 99.6 | 99.6 | 99.5 |
| Gzip | 98.9 | 99.0 | 99.1 | 99.0 | 98.9 |
| Composite | 99.1 | 99.3 | 99.2 | 99.4 | 99.3 |
| JSON scan | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Varints | 99.5 | 99.5 | 99.5 | 99.5 | 99.4 |
| Lookup | 99.1 | 99.1 | 99.1 | 99.1 | 99.2 |
| Fluid | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Q8 dot | 99.2 | 99.1 | 98.9 | 99.1 | 99.1 |
| Sobel | 98.5 | 98.8 | 98.6 | 98.7 | 98.7 |
| Block SAD | 98.0 | 98.2 | 97.9 | 98.3 | 98.0 |
| NGINX hash | 62.8 | 65.7 | 66.5 | 63.2 | 61.9 |
| NGINX escape | 65.3 | 63.4 | 62.9 | 60.2 | 61.9 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 93.39 | 92.97 | 425.47 | 98.52 | 95.51 |
| 2 | 95.34 | 94.79 | 430.46 | 101.78 | 100.07 |
| 3 | 95.70 | 95.12 | 436.92 | 99.66 | 98.87 |
| 4 | 96.71 | 96.27 | 440.29 | 102.24 | 101.13 |
| 5 | 98.92 | 95.99 | 452.10 | 102.18 | 101.22 |
| 6 | 97.45 | 98.86 | 452.30 | 104.46 | 104.24 |
| 7 | 98.91 | 99.51 | 464.74 | 105.99 | 105.17 |
| 8 | 100.51 | 98.38 | 465.19 | 108.10 | 108.18 |
| 9 | 97.73 | 96.65 | 448.11 | 105.72 | 102.94 |
| 10 | 100.20 | 101.34 | 461.96 | 107.96 | 106.77 |
| P-core median | 97.59 | 96.46 | 450.11 | 103.35 | 102.08 |
| Median including migrations | 97.62 | 96.45 | 450.28 | 103.34 | 102.10 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 126.69 | 353.88 | 0.73 | 97.147 |
| Prior FTFTLC | 127.55 | 353.53 | 1.40 | 96.936 |
| FTLC | 585.50 | 1627.61 | 1.09 | 97.025 |
| Clang | 134.20 | 373.00 | 0.81 | 98.146 |
| GCC | 134.03 | 369.25 | 0.76 | 97.275 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.05 | 1.05 | 1.40 | 1.40 | 3.01 | 3.01 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.41 | 1.41 | 1.77 | 1.77 | 4.02 | 4.02 | 30.01 | 30.01 |
| [3](q8_3.json.gz) | 1.97 | 1.97 | 2.15 | 2.15 | 5.53 | 5.53 | 42.02 | 42.02 |
| [31](q8_31.json.gz) | 15.27 | 15.43 | 15.48 | 15.58 | 42.79 | 43.20 | 188.16 | 216.16 |
| [255](q8_255.json.gz) | 121.98 | 122.43 | 127.55 | 127.41 | 346.54 | 347.00 | 1281.41 | 1309.41 |
| [256](q8_256.json.gz) | 126.99 | 126.43 | 132.59 | 131.98 | 347.64 | 347.56 | 1274.54 | 1274.56 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.40 | 2.40 | 2.59 | 2.58 | 6.53 | 6.53 | 49.02 | 49.02 |
| [8](q8_8.json.gz) | 4.23 | 4.24 | 4.35 | 4.47 | 11.43 | 11.43 | 71.04 | 71.05 |
| [12](q8_12.json.gz) | 6.54 | 6.55 | 6.84 | 6.87 | 17.31 | 17.33 | 101.07 | 101.07 |
| [15](q8_15.json.gz) | 7.98 | 7.98 | 8.06 | 8.17 | 21.16 | 21.17 | 131.07 | 131.07 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the fixed-offset change. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before fixed offsets | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 4.467 | 4.471 | 4.710 | 4.536 | 4.690 |
| [8](generations/q8_8.json.gz) | Cycles | 11.415 | 11.414 | 12.042 | 11.610 | 11.999 |
| [31](generations/q8_31.json.gz) | CPU ns | 16.557 | 16.729 | 16.604 | 16.820 | 16.942 |
| [31](generations/q8_31.json.gz) | Cycles | 42.645 | 43.056 | 42.781 | 43.284 | 43.647 |
| [256](generations/q8_256.json.gz) | CPU ns | 124.691 | 124.624 | 124.609 | 129.980 | 129.748 |
| [256](generations/q8_256.json.gz) | Cycles | 346.097 | 346.139 | 346.086 | 360.937 | 360.151 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 98.9 | 98.6 | 98.7 | 99.0 | 99.0 |
| [Histogram](histogram.json.gz) | 98.0 | 98.0 | 97.8 | 98.4 | 98.1 |
| [FIR](fir.json.gz) | 98.2 | 98.7 | 98.3 | 98.7 | 98.2 |
| [Heapsort](heapsort.json.gz) | 99.2 | 99.1 | 99.1 | 98.9 | 99.2 |
| [Gzip](gzip.json.gz) | 98.0 | 98.1 | 98.0 | 97.9 | 97.9 |
| [Composite](composite.json.gz) | 98.8 | 98.8 | 98.9 | 98.4 | 98.6 |
| [JSON scan](structural.json.gz) | 99.4 | 99.3 | 99.3 | 99.4 | 99.0 |
| [Varints](varints.json.gz) | 96.8 | 96.1 | 96.0 | 97.0 | 96.9 |
| [Lookup](lookup.json.gz) | 97.0 | 96.3 | 96.4 | 96.9 | 96.3 |
| [Fluid](fluid.json.gz) | 99.3 | 99.3 | 99.2 | 99.1 | 99.2 |
| [Q8 dot](q8.json.gz) | 98.4 | 98.4 | 98.5 | 98.0 | 98.1 |
| [Sobel](sobel.json.gz) | 93.6 | 93.8 | 94.7 | 94.1 | 94.2 |
| [Block SAD](sad.json.gz) | 93.0 | 93.9 | 93.3 | 92.7 | 93.4 |
| [NGINX hash](nginx_hash.json.gz) | 59.3 | 60.4 | 59.5 | 60.4 | 59.6 |
| [NGINX escape](nginx_escape.json.gz) | 56.4 | 56.9 | 55.4 | 53.1 | 54.1 |
