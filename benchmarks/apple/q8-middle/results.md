# Apple M4 Max performance cores · Q8 short inputs and cleanup

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 307,679 of 443,740 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.892% and the combined share was 99.963%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6353 | 2.6205 | 5.5237 | 6.7864 | 7.3820 | 61.2% |
| Histogram | 3.7806 | 3.7803 | 4.5245 | 4.1745 | 4.2703 | 9.4% |
| FIR | 2.0054 | 2.0009 | 12.7383 | 2.4970 | 10.3452 | 19.7% |
| Heapsort | 11.7381 | 11.7684 | 12.6369 | 14.6551 | 15.0319 | 19.9% |
| Gzip | 61.0291 | 60.9940 | 179.8470 | 159.2160 | 147.2951 | 58.6% |
| Composite | 0.9875 | 0.9881 | 3.9042 | 1.3002 | 3.8139 | 24.1% |
| JSON scan | 4.1812 | 4.2450 | 14.8371 | 14.4076 | 17.1629 | 71.0% |
| Varints | 3.9553 | 3.8886 | 6.6431 | 4.5910 | 5.3546 | 13.8% |
| Lookup | 4.2539 | 4.2544 | 5.0797 | 4.8088 | 5.8978 | 11.5% |
| Fluid | 15.3288 | 15.3748 | 22.8504 | 19.3882 | 19.2029 | 20.2% |
| Q8 dot | 0.0999 | 0.1000 | 0.4571 | 0.1054 | 0.1043 | 4.2% |
| Sobel | 0.7112 | 0.7096 | 4.5848 | 4.3211 | 4.2347 | 83.2% |
| Block SAD | 0.1408 | 0.1409 | 0.2148 | 0.3215 | 0.1629 | 13.6% |
| NGINX hash | 1.9211 | 1.9214 | 4.7689 | 4.1450 | 4.4779 | 53.7% |
| NGINX escape | 1.2320 | 1.2259 | 5.2290 | 5.6438 | 6.0209 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 5.2% | 5.2% | 4.2% | 4.2% | 0.0% |
| Cycles | 4.2% | 4.1% | 3.8% | 3.8% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.0% | -0.2% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,602 | 8,585 | 18,054 | 22,162 | 24,137 |
| Histogram | 10,045 | 10,045 | 12,032 | 11,092 | 11,358 |
| FIR | 5,432 | 5,428 | 34,393 | 6,768 | 27,965 |
| Heapsort | 35,279 | 35,316 | 38,010 | 44,160 | 45,240 |
| Gzip | 198,241 | 198,289 | 583,199 | 516,296 | 478,111 |
| Composite | 2,835 | 2,834 | 11,212 | 3,733 | 10,947 |
| JSON scan | 12,427 | 12,592 | 43,946 | 42,662 | 51,270 |
| Varints | 11,074 | 10,881 | 18,653 | 12,822 | 14,886 |
| Lookup | 11,531 | 11,521 | 13,755 | 13,020 | 15,942 |
| Fluid | 40,868 | 40,839 | 60,998 | 51,623 | 51,162 |
| Q8 dot | 347 | 347 | 1,596 | 362 | 360 |
| Sobel | 1,781 | 1,782 | 11,515 | 10,855 | 10,636 |
| Block SAD | 359 | 359 | 548 | 823 | 416 |
| NGINX hash | 5,080 | 5,091 | 12,642 | 10,979 | 11,878 |
| NGINX escape | 3,182 | 3,182 | 13,498 | 14,592 | 15,542 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,644 | 67,644 | 92,606 | 145,842 | 147,894 |
| Histogram | 69,511 | 69,513 | 82,156 | 82,075 | 90,270 |
| FIR | 26,839 | 26,839 | 248,973 | 37,805 | 232,638 |
| Heapsort | 168,913 | 168,913 | 176,009 | 169,118 | 206,542 |
| Gzip | 654,254 | 654,231 | 1,542,454 | 1,767,978 | 1,661,097 |
| Composite | 14,902 | 14,902 | 67,634 | 18,991 | 67,628 |
| JSON scan | 51,702 | 51,702 | 184,131 | 247,297 | 211,986 |
| Varints | 54,456 | 54,453 | 102,605 | 103,706 | 107,906 |
| Lookup | 59,010 | 59,012 | 67,039 | 64,820 | 73,729 |
| Fluid | 310,046 | 310,029 | 415,361 | 341,236 | 337,102 |
| Q8 dot | 1,274 | 1,272 | 10,000 | 2,831 | 2,835 |
| Sobel | 10,516 | 10,517 | 100,763 | 100,785 | 92,698 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,114 | 2,005 |
| NGINX hash | 42,674 | 42,676 | 68,091 | 73,537 | 77,635 |
| NGINX escape | 17,677 | 17,677 | 123,565 | 98,982 | 131,472 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 4.80 | 4.97 | 5.18 | 4.89 | 4.88 |
| Histogram | 2.09 | 2.05 | 2.19 | 2.07 | 2.19 |
| FIR | 3.00 | 2.99 | 2.89 | 3.02 | 2.93 |
| Heapsort | 12.58 | 12.48 | 12.40 | 12.57 | 12.71 |
| Gzip | 2.45 | 2.32 | 2.78 | 2.60 | 2.65 |
| Composite | 0.79 | 0.83 | 0.64 | 0.76 | 0.76 |
| JSON scan | 3.46 | 3.49 | 4.05 | 3.89 | 3.19 |
| Varints | 2.85 | 2.38 | 2.54 | 2.89 | 3.08 |
| Lookup | 1.14 | 0.71 | 0.92 | 0.96 | 0.96 |
| Fluid | 1.17 | 0.78 | 0.90 | 0.88 | 0.84 |
| Q8 dot | 2.08 | 2.09 | 1.47 | 1.48 | 1.80 |
| Sobel | 1.14 | 1.27 | 1.50 | 1.71 | 1.40 |
| Block SAD | 0.45 | 0.42 | 0.64 | 0.85 | 0.50 |
| NGINX hash | 0.37 | 0.91 | 0.67 | 0.56 | 0.48 |
| NGINX escape | 1.31 | 1.16 | 0.75 | 1.09 | 1.22 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 100.000 | 100.000 | 99.999 | 100.000 | 99.999 |
| Histogram | 99.993 | 99.992 | 99.994 | 99.994 | 99.993 |
| FIR | 99.984 | 99.984 | 99.985 | 99.985 | 99.987 |
| Heapsort | 99.971 | 99.973 | 99.973 | 99.975 | 99.975 |
| Gzip | 99.976 | 99.978 | 99.974 | 99.978 | 99.977 |
| Composite | 99.970 | 99.967 | 99.964 | 99.973 | 99.966 |
| JSON scan | 99.973 | 99.973 | 99.975 | 99.970 | 99.971 |
| Varints | 99.946 | 99.953 | 99.953 | 99.952 | 99.950 |
| Lookup | 99.938 | 99.938 | 99.942 | 99.936 | 99.935 |
| Fluid | 99.925 | 99.928 | 99.927 | 99.931 | 99.931 |
| Q8 dot | 99.998 | 99.999 | 99.998 | 99.998 | 99.999 |
| Sobel | 99.938 | 99.934 | 99.931 | 99.936 | 99.932 |
| Block SAD | 99.955 | 99.956 | 99.951 | 99.949 | 99.950 |
| NGINX hash | 99.935 | 99.940 | 99.938 | 99.933 | 99.934 |
| NGINX escape | 99.937 | 99.933 | 99.934 | 99.944 | 99.935 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Histogram | 95.1 | 95.5 | 94.4 | 94.4 | 95.1 |
| FIR | 98.0 | 98.2 | 98.3 | 98.2 | 98.1 |
| Heapsort | 96.8 | 96.7 | 96.9 | 96.9 | 96.4 |
| Gzip | 99.2 | 99.3 | 99.1 | 99.3 | 99.2 |
| Composite | 99.2 | 99.1 | 99.1 | 99.2 | 99.1 |
| JSON scan | 98.7 | 98.9 | 98.7 | 98.8 | 98.8 |
| Varints | 98.4 | 98.4 | 98.6 | 98.4 | 98.3 |
| Lookup | 54.1 | 50.9 | 50.6 | 50.9 | 47.2 |
| Fluid | 51.9 | 53.0 | 54.5 | 52.1 | 51.4 |
| Q8 dot | 99.3 | 99.2 | 99.3 | 99.2 | 98.9 |
| Sobel | 61.7 | 61.7 | 61.3 | 61.2 | 58.6 |
| Block SAD | 63.6 | 64.3 | 64.0 | 62.3 | 62.5 |
| NGINX hash | 65.4 | 67.4 | 65.5 | 67.6 | 65.7 |
| NGINX escape | 60.3 | 56.1 | 57.5 | 57.9 | 57.9 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 99.26 | 98.16 | 456.51 | 104.66 | 103.94 |
| 2 | 98.59 | 99.11 | 453.92 | 105.02 | 102.47 |
| 3 | 97.48 | 97.11 | 450.75 | 103.26 | 102.46 |
| 4 | 100.13 | 100.33 | 457.28 | 105.56 | 104.05 |
| 5 | 99.74 | 98.35 | 450.04 | 104.51 | 104.64 |
| 6 | 98.24 | 99.63 | 456.94 | 105.32 | 103.72 |
| 7 | 103.68 | 102.35 | 464.43 | 108.03 | 108.21 |
| 8 | 107.89 | 107.55 | 495.27 | 112.40 | 111.47 |
| 9 | 106.35 | 106.24 | 489.64 | 110.18 | 110.41 |
| 10 | 104.63 | 104.70 | 480.75 | 108.99 | 108.75 |
| P-core median | 99.93 | 99.98 | 457.11 | 105.44 | 104.34 |
| Median including migrations | 99.93 | 100.20 | 457.84 | 105.57 | 104.40 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 139.90 | 354.41 | 1.15 | 97.041 |
| Prior FTFTLC | 139.63 | 353.21 | 1.01 | 97.126 |
| FTLC | 643.65 | 1628.14 | 1.17 | 96.805 |
| Clang | 147.49 | 372.64 | 1.36 | 98.022 |
| GCC | 146.95 | 369.46 | 1.31 | 97.226 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.17 | 1.17 | 1.55 | 1.56 | 3.02 | 3.02 | 23.01 | 23.01 |
| [2](q8_2.json.gz) | 1.56 | 2.34 | 1.95 | 1.95 | 4.02 | 6.03 | 31.02 | 42.02 |
| [3](q8_3.json.gz) | 2.14 | 2.38 | 2.39 | 2.39 | 5.43 | 6.04 | 43.02 | 53.03 |
| [31](q8_31.json.gz) | 17.30 | 17.26 | 16.94 | 17.06 | 44.22 | 44.27 | 199.19 | 206.20 |
| [255](q8_255.json.gz) | 129.97 | 130.30 | 135.78 | 135.27 | 347.29 | 347.44 | 1292.57 | 1299.64 |
| [256](q8_256.json.gz) | 127.70 | 127.65 | 133.34 | 132.77 | 348.36 | 348.10 | 1275.59 | 1273.47 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 3.03 | 3.03 | 2.66 | 2.66 | 8.05 | 8.05 | 47.04 | 48.04 |
| [8](q8_8.json.gz) | 5.42 | 5.18 | 4.52 | 4.65 | 14.08 | 13.45 | 68.05 | 70.05 |
| [12](q8_12.json.gz) | 6.83 | 7.40 | 6.68 | 6.68 | 18.52 | 20.11 | 87.05 | 92.06 |
| [15](q8_15.json.gz) | 6.60 | 7.05 | 6.46 | 6.54 | 21.90 | 23.42 | 114.03 | 121.03 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 100.0 | 99.9 | 100.0 | 100.0 | 100.0 |
| [Histogram](histogram.json.gz) | 97.2 | 97.4 | 97.0 | 97.4 | 97.2 |
| [FIR](fir.json.gz) | 95.0 | 94.3 | 94.9 | 94.0 | 94.7 |
| [Heapsort](heapsort.json.gz) | 82.4 | 82.1 | 82.3 | 80.8 | 82.2 |
| [Gzip](gzip.json.gz) | 93.8 | 93.9 | 93.9 | 93.8 | 94.6 |
| [Composite](composite.json.gz) | 91.2 | 90.6 | 91.9 | 90.8 | 91.5 |
| [JSON scan](structural.json.gz) | 86.6 | 85.7 | 83.6 | 83.9 | 83.1 |
| [Varints](varints.json.gz) | 74.6 | 74.9 | 74.5 | 76.4 | 76.6 |
| [Lookup](lookup.json.gz) | 53.2 | 54.5 | 54.6 | 53.7 | 52.7 |
| [Fluid](fluid.json.gz) | 55.2 | 56.2 | 55.3 | 54.9 | 53.0 |
| [Q8 dot](q8.json.gz) | 98.3 | 98.0 | 98.1 | 98.1 | 98.2 |
| [Sobel](sobel.json.gz) | 48.5 | 47.3 | 49.4 | 47.9 | 47.4 |
| [Block SAD](sad.json.gz) | 55.7 | 55.3 | 56.1 | 53.9 | 54.1 |
| [NGINX hash](nginx_hash.json.gz) | 54.3 | 53.4 | 53.6 | 53.8 | 53.7 |
| [NGINX escape](nginx_escape.json.gz) | 49.4 | 48.9 | 49.6 | 47.6 | 47.3 |
