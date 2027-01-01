# Apple M4 Max performance cores · Q8 fixed-offset loads

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 316,460 of 552,835 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.883% and the combined share was 99.952%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6879 | 2.7015 | 5.5859 | 6.8484 | 7.4999 | 60.8% |
| Histogram | 3.0700 | 3.0702 | 3.6300 | 3.3863 | 3.5003 | 9.3% |
| FIR | 1.6947 | 1.6895 | 10.7553 | 2.1133 | 8.6985 | 19.8% |
| Heapsort | 10.7380 | 10.7561 | 11.5649 | 13.4451 | 13.7382 | 20.1% |
| Gzip | 61.8352 | 62.1473 | 182.7357 | 161.0713 | 149.1303 | 58.5% |
| Composite | 0.9912 | 0.9935 | 3.9080 | 1.3076 | 3.8349 | 24.2% |
| JSON scan | 4.3602 | 4.3317 | 15.2467 | 14.8112 | 17.7342 | 70.6% |
| Varints | 3.8453 | 3.8603 | 6.5424 | 4.4872 | 5.2475 | 14.3% |
| Lookup | 4.0117 | 4.0294 | 4.7957 | 4.5419 | 5.5700 | 11.7% |
| Fluid | 14.8598 | 14.8629 | 22.1612 | 18.7851 | 18.5813 | 20.0% |
| Q8 dot | 0.1017 | 0.1016 | 0.4667 | 0.1077 | 0.1066 | 4.6% |
| Sobel | 0.6719 | 0.6697 | 4.3597 | 4.1224 | 4.0264 | 83.3% |
| Block SAD | 0.1328 | 0.1329 | 0.2024 | 0.3034 | 0.1537 | 13.6% |
| NGINX hash | 1.8545 | 1.8547 | 4.6382 | 3.9989 | 4.3468 | 53.6% |
| NGINX escape | 1.1774 | 1.1789 | 4.9647 | 5.3979 | 5.7605 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 5.6% | 5.5% | 4.7% | 4.6% | -0.1% |
| Cycles | 4.3% | 4.2% | 4.0% | 3.9% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,597 | 8,604 | 18,090 | 22,192 | 24,185 |
| Histogram | 10,045 | 10,044 | 12,039 | 11,098 | 11,374 |
| FIR | 5,445 | 5,446 | 34,475 | 6,793 | 27,985 |
| Heapsort | 35,206 | 35,265 | 37,947 | 44,099 | 45,135 |
| Gzip | 197,510 | 197,756 | 583,943 | 515,822 | 477,088 |
| Composite | 2,841 | 2,842 | 11,220 | 3,740 | 11,002 |
| JSON scan | 12,599 | 12,524 | 44,121 | 42,683 | 51,301 |
| Varints | 10,986 | 11,024 | 18,641 | 12,852 | 14,950 |
| Lookup | 11,459 | 11,469 | 13,697 | 12,983 | 15,905 |
| Fluid | 40,847 | 40,816 | 60,927 | 51,589 | 51,110 |
| Q8 dot | 346 | 346 | 1,597 | 362 | 361 |
| Sobel | 1,780 | 1,781 | 11,542 | 10,887 | 10,673 |
| Block SAD | 358 | 358 | 548 | 823 | 416 |
| NGINX hash | 5,037 | 5,061 | 12,649 | 10,914 | 11,849 |
| NGINX escape | 3,177 | 3,177 | 13,388 | 14,564 | 15,524 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,651 | 67,650 | 92,619 | 145,857 | 147,910 |
| Histogram | 69,509 | 69,509 | 82,153 | 82,069 | 90,266 |
| FIR | 26,840 | 26,839 | 248,980 | 37,806 | 232,644 |
| Heapsort | 168,918 | 168,919 | 176,009 | 169,124 | 206,545 |
| Gzip | 654,286 | 654,275 | 1,542,480 | 1,768,140 | 1,661,210 |
| Composite | 14,907 | 14,908 | 67,655 | 18,998 | 67,651 |
| JSON scan | 51,728 | 51,731 | 184,211 | 247,372 | 212,072 |
| Varints | 54,467 | 54,464 | 102,624 | 103,721 | 107,922 |
| Lookup | 59,005 | 59,004 | 67,028 | 64,814 | 73,720 |
| Fluid | 310,029 | 310,018 | 415,319 | 341,221 | 337,064 |
| Q8 dot | 1,274 | 1,274 | 10,001 | 2,831 | 2,835 |
| Sobel | 10,514 | 10,515 | 100,762 | 100,782 | 92,694 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,114 | 2,005 |
| NGINX hash | 42,670 | 42,670 | 68,084 | 73,529 | 77,625 |
| NGINX escape | 17,672 | 17,672 | 123,558 | 98,972 | 131,462 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.19 | 0.95 | 1.71 | 2.09 | 0.92 |
| Histogram | 0.76 | 0.55 | 0.79 | 0.92 | 0.62 |
| FIR | 1.52 | 1.58 | 1.01 | 1.39 | 1.25 |
| Heapsort | 2.73 | 3.48 | 2.70 | 3.00 | 2.74 |
| Gzip | 1.10 | 1.49 | 0.95 | 1.12 | 1.13 |
| Composite | 0.93 | 0.93 | 0.87 | 0.62 | 0.87 |
| JSON scan | 1.16 | 1.20 | 1.33 | 1.35 | 1.12 |
| Varints | 1.58 | 1.55 | 1.50 | 1.04 | 1.42 |
| Lookup | 0.82 | 1.20 | 0.80 | 0.67 | 0.83 |
| Fluid | 0.77 | 1.03 | 0.83 | 1.27 | 0.92 |
| Q8 dot | 5.13 | 6.08 | 6.66 | 5.70 | 6.58 |
| Sobel | 0.36 | 0.69 | 0.54 | 0.21 | 0.26 |
| Block SAD | 0.93 | 1.03 | 0.75 | 1.00 | 0.85 |
| NGINX hash | 0.65 | 0.69 | 0.90 | 0.55 | 0.89 |
| NGINX escape | 0.48 | 0.70 | 0.70 | 0.52 | 0.76 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.966 | 99.961 | 99.966 | 99.964 | 99.964 |
| Histogram | 99.962 | 99.960 | 99.960 | 99.959 | 99.959 |
| FIR | 99.954 | 99.956 | 99.950 | 99.953 | 99.960 |
| Heapsort | 99.956 | 99.960 | 99.962 | 99.961 | 99.956 |
| Gzip | 99.968 | 99.970 | 99.974 | 99.972 | 99.969 |
| Composite | 99.934 | 99.929 | 99.924 | 99.939 | 99.916 |
| JSON scan | 99.941 | 99.938 | 99.950 | 99.950 | 99.953 |
| Varints | 99.934 | 99.940 | 99.941 | 99.928 | 99.933 |
| Lookup | 99.938 | 99.940 | 99.946 | 99.932 | 99.938 |
| Fluid | 99.939 | 99.940 | 99.945 | 99.943 | 99.944 |
| Q8 dot | 99.964 | 99.964 | 99.967 | 99.952 | 99.964 |
| Sobel | 99.958 | 99.956 | 99.950 | 99.948 | 99.950 |
| Block SAD | 99.959 | 99.958 | 99.954 | 99.956 | 99.955 |
| NGINX hash | 99.954 | 99.957 | 99.957 | 99.943 | 99.950 |
| NGINX escape | 99.950 | 99.950 | 99.951 | 99.953 | 99.951 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 98.8 | 98.9 | 98.8 | 98.8 | 98.7 |
| Histogram | 96.9 | 96.9 | 96.9 | 97.1 | 97.0 |
| FIR | 93.7 | 94.1 | 94.5 | 94.9 | 94.8 |
| Heapsort | 96.0 | 95.9 | 95.9 | 95.8 | 95.3 |
| Gzip | 91.8 | 92.8 | 92.1 | 92.4 | 91.8 |
| Composite | 60.8 | 57.0 | 57.3 | 56.9 | 59.0 |
| JSON scan | 58.6 | 56.6 | 60.7 | 59.5 | 59.5 |
| Varints | 56.0 | 60.0 | 57.6 | 60.2 | 55.4 |
| Lookup | 51.2 | 54.6 | 56.4 | 50.9 | 53.0 |
| Fluid | 62.0 | 61.9 | 63.5 | 60.8 | 61.6 |
| Q8 dot | 94.0 | 94.5 | 93.9 | 93.7 | 93.4 |
| Sobel | 63.8 | 62.0 | 63.7 | 62.8 | 65.6 |
| Block SAD | 64.0 | 67.1 | 66.4 | 66.8 | 65.3 |
| NGINX hash | 73.0 | 71.3 | 73.0 | 70.4 | 70.1 |
| NGINX escape | 73.6 | 73.0 | 73.6 | 74.3 | 74.4 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 89.36 | 89.38 | 412.56 | 93.52 | 92.97 |
| 2 | 93.01 | 92.69 | 428.84 | 98.77 | 97.68 |
| 3 | 96.61 | 96.89 | 447.03 | 102.55 | 101.76 |
| 4 | 100.10 | 99.92 | 455.47 | 104.50 | 103.16 |
| 5 | 101.45 | 101.35 | 467.05 | 107.18 | 106.02 |
| 6 | 101.95 | 101.84 | 466.40 | 108.14 | 107.08 |
| 7 | 107.05 | 107.32 | 497.77 | 114.60 | 113.23 |
| 8 | 105.60 | 108.31 | 498.45 | 113.93 | 114.14 |
| 9 | 107.79 | 108.22 | 497.89 | 113.65 | 113.89 |
| 10 | 108.38 | 108.45 | 499.03 | 115.01 | 114.66 |
| P-core median | 101.70 | 101.60 | 466.72 | 107.66 | 106.55 |
| Median including migrations | 112.31 | 110.33 | 515.13 | 121.33 | 118.85 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 132.32 | 349.17 | 0.51 | 98.567 |
| Prior FTFTLC | 131.85 | 348.79 | 0.80 | 98.642 |
| FTLC | 611.43 | 1609.05 | 1.17 | 98.425 |
| Clang | 137.93 | 365.90 | 0.74 | 99.039 |
| GCC | 137.68 | 363.86 | 0.81 | 98.619 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.11 | 1.11 | 1.47 | 1.47 | 3.01 | 3.01 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.47 | 1.47 | 1.84 | 1.84 | 4.02 | 4.02 | 30.02 | 30.02 |
| [3](q8_3.json.gz) | 2.04 | 2.04 | 2.22 | 2.23 | 5.53 | 5.53 | 42.02 | 42.02 |
| [31](q8_31.json.gz) | 16.23 | 16.11 | 16.31 | 16.48 | 43.19 | 42.91 | 216.17 | 208.17 |
| [255](q8_255.json.gz) | 115.13 | 114.99 | 119.71 | 119.50 | 345.88 | 345.54 | 1308.87 | 1300.84 |
| [256](q8_256.json.gz) | 121.62 | 121.64 | 126.84 | 126.49 | 346.39 | 346.43 | 1273.80 | 1273.82 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.36 | 2.91 | 2.55 | 2.55 | 6.53 | 8.03 | 49.02 | 46.02 |
| [8](q8_8.json.gz) | 4.21 | 4.44 | 4.31 | 4.40 | 11.42 | 12.05 | 71.04 | 72.03 |
| [12](q8_12.json.gz) | 6.35 | 6.26 | 6.62 | 6.66 | 17.32 | 17.08 | 101.05 | 96.05 |
| [15](q8_15.json.gz) | 7.88 | 7.88 | 8.00 | 8.10 | 21.17 | 21.16 | 131.07 | 123.06 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 75.1 | 75.5 | 74.7 | 74.8 | 75.0 |
| [Histogram](histogram.json.gz) | 65.5 | 66.9 | 67.6 | 67.8 | 67.2 |
| [FIR](fir.json.gz) | 58.4 | 59.0 | 59.6 | 57.0 | 56.4 |
| [Heapsort](heapsort.json.gz) | 64.7 | 67.6 | 65.2 | 63.7 | 65.9 |
| [Gzip](gzip.json.gz) | 52.9 | 53.4 | 53.2 | 50.2 | 51.9 |
| [Composite](composite.json.gz) | 45.5 | 45.3 | 51.2 | 46.3 | 49.0 |
| [JSON scan](structural.json.gz) | 51.5 | 50.5 | 49.2 | 50.1 | 46.8 |
| [Varints](varints.json.gz) | 50.3 | 52.7 | 49.1 | 53.6 | 53.1 |
| [Lookup](lookup.json.gz) | 57.4 | 56.7 | 56.7 | 55.3 | 56.1 |
| [Fluid](fluid.json.gz) | 57.6 | 60.1 | 57.1 | 58.5 | 57.6 |
| [Q8 dot](q8.json.gz) | 57.5 | 59.1 | 57.9 | 59.0 | 58.8 |
| [Sobel](sobel.json.gz) | 54.7 | 55.7 | 56.6 | 54.9 | 54.5 |
| [Block SAD](sad.json.gz) | 57.8 | 58.6 | 57.8 | 55.9 | 58.0 |
| [NGINX hash](nginx_hash.json.gz) | 58.0 | 56.4 | 57.2 | 55.3 | 57.2 |
| [NGINX escape](nginx_escape.json.gz) | 60.7 | 61.5 | 61.9 | 61.3 | 60.6 |
