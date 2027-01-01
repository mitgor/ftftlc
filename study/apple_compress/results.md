# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #14. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 309,542 of 416,682 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.2997 | 2.3142 | 4.8110 | 5.9498 | 6.4514 | 61.3% |
| Histogram | 2.7762 | 2.7933 | 3.3608 | 3.1071 | 3.2052 | 10.7% |
| FIR | 1.6485 | 1.6466 | 10.6619 | 2.0449 | 8.4797 | 19.4% |
| Heapsort | 11.0015 | 10.9954 | 11.8242 | 13.7143 | 14.1333 | 19.8% |
| Gzip | 60.6185 | 60.5846 | 178.6213 | 157.9032 | 146.7860 | 58.7% |
| Composite | 0.9026 | 0.9019 | 3.5613 | 1.1888 | 3.4874 | 24.1% |
| JSON scan | 3.9081 | 3.8975 | 13.9468 | 13.4404 | 16.1287 | 70.9% |
| Varints | 3.4239 | 3.3940 | 5.8285 | 4.0227 | 4.6916 | 14.9% |
| Lookup | 3.4565 | 3.4601 | 4.1712 | 3.9434 | 4.8410 | 12.3% |
| Fluid | 12.9103 | 12.9101 | 19.2706 | 16.3052 | 16.1635 | 20.1% |
| Q8 dot | 0.1037 | 0.1035 | 0.4651 | 0.1082 | 0.1073 | 3.3% |
| Sobel | 0.5643 | 0.5628 | 3.6139 | 3.4007 | 3.3437 | 83.1% |
| Block SAD | 0.1105 | 0.1105 | 0.1689 | 0.2530 | 0.1277 | 13.5% |
| NGINX hash | 1.5704 | 1.5729 | 3.9027 | 3.3793 | 3.6611 | 53.5% |
| NGINX escape | 1.0374 | 1.6619 | 4.3331 | 4.7493 | 5.0526 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.3% | 4.2% | 3.5% | 3.3% | -0.2% |
| Cycles | 2.6% | 2.7% | 2.3% | 2.4% | 0.0% |
| Instructions | 55.2% | 55.1% | 55.2% | 55.2% | -0.2% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,558 | 8,594 | 18,118 | 22,271 | 24,200 |
| Histogram | 10,039 | 10,029 | 12,043 | 11,110 | 11,375 |
| FIR | 5,458 | 5,459 | 34,582 | 6,808 | 28,086 |
| Heapsort | 35,504 | 35,516 | 38,152 | 44,224 | 45,605 |
| Gzip | 199,347 | 199,313 | 587,507 | 519,674 | 481,747 |
| Composite | 2,840 | 2,840 | 11,214 | 3,739 | 10,993 |
| JSON scan | 12,488 | 12,508 | 44,571 | 43,244 | 51,624 |
| Varints | 10,951 | 10,850 | 18,626 | 12,862 | 14,974 |
| Lookup | 11,317 | 11,273 | 13,635 | 12,864 | 15,787 |
| Fluid | 40,642 | 40,636 | 60,658 | 51,339 | 50,881 |
| Q8 dot | 352 | 352 | 1,596 | 361 | 360 |
| Sobel | 1,774 | 1,771 | 11,351 | 10,674 | 10,490 |
| Block SAD | 358 | 358 | 547 | 819 | 413 |
| NGINX hash | 5,027 | 5,095 | 12,601 | 10,899 | 11,815 |
| NGINX escape | 3,165 | 5,072 | 13,288 | 14,534 | 15,438 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,642 | 67,642 | 92,602 | 145,836 | 147,888 |
| Histogram | 69,502 | 69,501 | 82,143 | 82,060 | 90,255 |
| FIR | 26,846 | 26,846 | 249,029 | 37,812 | 232,680 |
| Heapsort | 168,981 | 168,975 | 176,074 | 169,191 | 206,628 |
| Gzip | 654,600 | 654,558 | 1,543,346 | 1,768,906 | 1,661,987 |
| Composite | 14,906 | 14,906 | 67,653 | 18,996 | 67,646 |
| JSON scan | 51,721 | 51,721 | 184,192 | 247,352 | 212,055 |
| Varints | 54,460 | 54,459 | 102,615 | 103,713 | 107,916 |
| Lookup | 58,998 | 58,996 | 67,019 | 64,806 | 73,707 |
| Fluid | 309,926 | 309,924 | 415,186 | 341,088 | 336,950 |
| Q8 dot | 1,271 | 1,269 | 10,000 | 2,831 | 2,835 |
| Sobel | 10,512 | 10,570 | 100,731 | 100,754 | 92,667 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,661 | 42,661 | 68,057 | 73,504 | 77,600 |
| NGINX escape | 17,666 | 40,071 | 123,519 | 98,935 | 131,419 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.23 | 0.83 | 1.30 | 1.08 | 1.04 |
| Histogram | 2.67 | 3.02 | 3.43 | 3.12 | 3.34 |
| FIR | 1.46 | 1.16 | 0.96 | 1.28 | 0.82 |
| Heapsort | 0.36 | 0.51 | 0.35 | 0.58 | 0.57 |
| Gzip | 0.26 | 0.33 | 0.30 | 0.34 | 0.44 |
| Composite | 0.30 | 0.37 | 0.34 | 0.48 | 0.40 |
| JSON scan | 0.95 | 0.74 | 0.67 | 0.54 | 0.88 |
| Varints | 0.81 | 0.97 | 0.78 | 0.94 | 1.12 |
| Lookup | 1.67 | 1.60 | 1.03 | 0.83 | 0.90 |
| Fluid | 0.94 | 0.94 | 0.91 | 0.91 | 0.90 |
| Q8 dot | 3.62 | 3.37 | 3.19 | 3.87 | 4.20 |
| Sobel | 2.98 | 3.04 | 2.77 | 3.24 | 3.30 |
| Block SAD | 0.63 | 0.67 | 0.64 | 0.59 | 0.60 |
| NGINX hash | 2.27 | 2.06 | 2.07 | 2.24 | 2.42 |
| NGINX escape | 1.29 | 1.21 | 1.52 | 1.93 | 1.50 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.999 | 99.999 | 99.999 | 100.000 | 99.999 |
| Histogram | 99.992 | 99.990 | 99.988 | 99.990 | 99.990 |
| FIR | 99.943 | 99.944 | 99.936 | 99.947 | 99.945 |
| Heapsort | 99.937 | 99.945 | 99.945 | 99.951 | 99.935 |
| Gzip | 99.960 | 99.957 | 99.965 | 99.965 | 99.964 |
| Composite | 99.966 | 99.965 | 99.954 | 99.965 | 99.956 |
| JSON scan | 99.971 | 99.966 | 99.972 | 99.975 | 99.978 |
| Varints | 99.971 | 99.974 | 99.978 | 99.967 | 99.963 |
| Lookup | 99.967 | 99.967 | 99.969 | 99.966 | 99.970 |
| Fluid | 99.981 | 99.982 | 99.980 | 99.981 | 99.980 |
| Q8 dot | 99.987 | 99.984 | 99.987 | 99.988 | 99.992 |
| Sobel | 99.990 | 99.990 | 99.992 | 99.991 | 99.990 |
| Block SAD | 99.988 | 99.988 | 99.990 | 99.988 | 99.986 |
| NGINX hash | 99.986 | 99.982 | 99.981 | 99.980 | 99.980 |
| NGINX escape | 99.981 | 99.980 | 99.979 | 99.984 | 99.985 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Histogram | 99.2 | 98.9 | 99.2 | 99.2 | 99.2 |
| FIR | 75.6 | 75.4 | 75.1 | 76.3 | 75.7 |
| Heapsort | 57.7 | 55.3 | 55.6 | 59.9 | 55.6 |
| Gzip | 55.6 | 60.5 | 59.1 | 57.9 | 56.4 |
| Composite | 59.7 | 57.6 | 55.8 | 54.7 | 57.4 |
| JSON scan | 61.2 | 58.9 | 58.7 | 60.0 | 58.3 |
| Varints | 62.3 | 60.9 | 62.7 | 59.9 | 61.3 |
| Lookup | 65.5 | 65.6 | 67.9 | 64.9 | 66.2 |
| Fluid | 99.5 | 99.4 | 99.4 | 99.5 | 99.5 |
| Q8 dot | 98.9 | 98.8 | 98.4 | 99.1 | 99.0 |
| Sobel | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Block SAD | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| NGINX hash | 99.4 | 99.5 | 99.5 | 99.4 | 99.4 |
| NGINX escape | 99.2 | 99.2 | 99.2 | 99.2 | 99.2 |

## Changes from PR #14

A negative percentage means FTFTLC used less of that resource. The last column counts samples in which the new compiler used less CPU time than PR #14. Both workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Q8 dot | +0.17% | -0.04% | +0.16% | 7/10 |
| Sobel | +0.26% | +0.22% | -0.55% | 2/10 |
| NGINX escape | -37.58% | -37.59% | -55.91% | 10/10 |
| Block SAD | +0.00% | -0.01% | -0.00% | 6/10 |
| NGINX hash | -0.16% | -1.33% | +0.00% | 8/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.3009 | 2.3168 | 4.8110 | 5.9534 | 6.4563 |
| Histogram | 2.7762 | 2.7935 | 3.3761 | 3.1071 | 3.2085 |
| FIR | 1.7849 | 1.7767 | 11.4083 | 2.2154 | 9.0756 |
| Heapsort | 12.2264 | 12.3320 | 13.0957 | 14.8459 | 15.7998 |
| Gzip | 67.6704 | 67.7267 | 197.0492 | 176.1768 | 166.4790 |
| Composite | 1.0006 | 0.9991 | 4.0693 | 1.2992 | 4.0084 |
| JSON scan | 4.2751 | 4.2800 | 14.8344 | 14.3044 | 16.8522 |
| Varints | 3.6725 | 3.6768 | 6.1490 | 4.3953 | 5.1458 |
| Lookup | 3.7426 | 3.7756 | 4.4418 | 4.3307 | 5.1615 |
| Fluid | 12.9223 | 12.9144 | 19.2770 | 16.3156 | 16.1663 |
| Q8 dot | 0.1048 | 0.1050 | 0.4712 | 0.1105 | 0.1096 |
| Sobel | 0.5644 | 0.5630 | 3.6154 | 3.4030 | 3.3442 |
| Block SAD | 0.1105 | 0.1105 | 0.1689 | 0.2531 | 0.1277 |
| NGINX hash | 1.5877 | 1.5921 | 3.9464 | 3.4394 | 3.7055 |
| NGINX escape | 1.0439 | 1.6872 | 4.3918 | 4.7787 | 5.0988 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 100.15 | 100.59 | 454.66 | 104.19 | 102.96 |
| 2 | 101.47 | 100.93 | 448.90 | 105.60 | 103.58 |
| 3 | 98.54 | 98.87 | 438.52 | 101.60 | 101.34 |
| 4 | 96.42 | 97.03 | 438.66 | 102.37 | 100.99 |
| 5 | 100.45 | 100.54 | 451.59 | 104.44 | 103.65 |
| 6 | 110.19 | 110.26 | 505.57 | 115.39 | 115.48 |
| 7 | 105.87 | 107.00 | 476.76 | 110.80 | 111.70 |
| 8 | 106.57 | 106.98 | 480.26 | 112.56 | 111.84 |
| 9 | 107.65 | 106.07 | 479.52 | 110.85 | 110.87 |
| 10 | 109.75 | 108.24 | 475.45 | 113.98 | 112.90 |
| P-core median | 103.67 | 103.50 | 465.06 | 108.20 | 107.26 |
| Median including migrations | 104.85 | 104.99 | 471.20 | 110.54 | 109.64 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 131.22 | 356.96 | 0.88 | 97.302 |
| Prior FTFTLC | 129.98 | 356.02 | 1.45 | 97.940 |
| FTLC | 592.99 | 1618.82 | 1.32 | 97.618 |
| Clang | 135.65 | 366.57 | 1.18 | 98.571 |
| GCC | 134.45 | 366.12 | 0.80 | 97.861 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 2.04 | 2.05 | 1.37 | 1.37 | 6.02 | 6.02 | 36.01 | 36.01 |
| [2](q8_2.json.gz) | 1.97 | 1.96 | 1.64 | 1.64 | 6.02 | 6.02 | 40.02 | 40.02 |
| [3](q8_3.json.gz) | 2.06 | 2.06 | 2.06 | 2.05 | 6.03 | 6.03 | 51.02 | 51.02 |
| [31](q8_31.json.gz) | 15.06 | 15.75 | 14.85 | 15.00 | 44.06 | 45.94 | 204.18 | 207.18 |
| [255](q8_255.json.gz) | 119.46 | 119.17 | 122.45 | 122.49 | 351.57 | 351.59 | 1297.20 | 1304.21 |
| [256](q8_256.json.gz) | 121.05 | 121.20 | 124.67 | 124.49 | 352.71 | 352.61 | 1271.32 | 1269.28 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.7 | 99.7 | 99.6 | 99.6 | 99.6 |
| [Histogram](histogram.json.gz) | 96.4 | 96.8 | 96.1 | 96.8 | 96.5 |
| [FIR](fir.json.gz) | 61.7 | 61.6 | 62.1 | 62.4 | 60.3 |
| [Heapsort](heapsort.json.gz) | 55.4 | 54.3 | 54.5 | 54.8 | 53.4 |
| [Gzip](gzip.json.gz) | 54.4 | 55.1 | 55.2 | 54.3 | 54.4 |
| [Composite](composite.json.gz) | 53.3 | 54.6 | 56.4 | 53.1 | 56.4 |
| [JSON scan](structural.json.gz) | 62.2 | 61.9 | 61.8 | 61.9 | 58.7 |
| [Varints](varints.json.gz) | 62.3 | 62.4 | 60.7 | 62.0 | 62.3 |
| [Lookup](lookup.json.gz) | 68.3 | 69.6 | 70.2 | 68.1 | 67.8 |
| [Fluid](fluid.json.gz) | 97.6 | 97.5 | 97.6 | 97.5 | 97.1 |
| [Q8 dot](q8.json.gz) | 97.2 | 97.4 | 97.4 | 97.6 | 97.2 |
| [Sobel](sobel.json.gz) | 98.6 | 98.5 | 98.7 | 98.5 | 98.7 |
| [Block SAD](sad.json.gz) | 99.3 | 99.5 | 99.4 | 99.3 | 99.3 |
| [NGINX hash](nginx_hash.json.gz) | 94.0 | 94.3 | 94.2 | 94.3 | 94.9 |
| [NGINX escape](nginx_escape.json.gz) | 96.6 | 95.8 | 95.1 | 95.7 | 96.1 |
