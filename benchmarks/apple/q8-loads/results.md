# Apple M4 Max performance cores · Q8 loads and cleanup

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 316,240 of 587,125 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.889% and the combined share was 99.954%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.2275 | 3.2178 | 6.7625 | 8.3066 | 9.0550 | 61.1% |
| Histogram | 3.9503 | 3.9487 | 4.7342 | 4.3667 | 4.4651 | 9.5% |
| FIR | 2.1425 | 2.1488 | 13.5463 | 2.6807 | 11.0532 | 20.1% |
| Heapsort | 12.9904 | 12.9953 | 14.0291 | 16.2686 | 16.6573 | 20.2% |
| Gzip | 72.0223 | 72.0877 | 212.8621 | 188.5220 | 175.0491 | 58.9% |
| Composite | 1.0654 | 1.0654 | 4.2098 | 1.4041 | 4.1417 | 24.1% |
| JSON scan | 4.5379 | 4.5372 | 16.0919 | 15.5925 | 18.6799 | 70.9% |
| Varints | 4.1272 | 4.1048 | 7.0173 | 4.7639 | 5.5730 | 13.4% |
| Lookup | 4.4027 | 4.4199 | 5.2122 | 4.9345 | 6.0570 | 10.8% |
| Fluid | 15.8582 | 15.8792 | 23.6362 | 20.0266 | 19.7956 | 19.9% |
| Q8 dot | 0.1208 | 0.1208 | 0.5488 | 0.1248 | 0.1240 | 2.5% |
| Sobel | 0.7192 | 0.7211 | 4.6692 | 4.4120 | 4.3191 | 83.3% |
| Block SAD | 0.1407 | 0.1407 | 0.2148 | 0.3215 | 0.1623 | 13.3% |
| NGINX hash | 1.7865 | 1.7717 | 4.4423 | 3.8543 | 4.1606 | 53.6% |
| NGINX escape | 1.8103 | 1.8142 | 4.6487 | 5.0562 | 5.3838 | 64.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 3.2% | 3.2% | 2.5% | 2.5% | 0.0% |
| Cycles | 2.7% | 2.7% | 2.5% | 2.4% | 0.0% |
| Instructions | 43.6% | 43.6% | 43.7% | 43.7% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,626 | 8,614 | 18,210 | 22,334 | 24,278 |
| Histogram | 10,095 | 10,096 | 12,082 | 11,142 | 11,407 |
| FIR | 5,459 | 5,462 | 34,519 | 6,817 | 28,057 |
| Heapsort | 35,081 | 35,068 | 38,125 | 44,266 | 45,123 |
| Gzip | 200,126 | 200,449 | 591,205 | 522,774 | 486,204 |
| Composite | 2,846 | 2,846 | 11,246 | 3,749 | 11,040 |
| JSON scan | 12,532 | 12,530 | 44,634 | 43,277 | 51,618 |
| Varints | 11,059 | 10,968 | 18,862 | 12,739 | 14,917 |
| Lookup | 11,603 | 11,605 | 13,740 | 13,035 | 15,957 |
| Fluid | 40,812 | 40,807 | 60,909 | 51,595 | 51,109 |
| Q8 dot | 353 | 353 | 1,602 | 363 | 362 |
| Sobel | 1,780 | 1,780 | 11,459 | 10,802 | 10,574 |
| Block SAD | 359 | 359 | 547 | 821 | 414 |
| NGINX hash | 5,066 | 5,046 | 12,625 | 10,956 | 11,832 |
| NGINX escape | 5,184 | 5,185 | 13,340 | 14,475 | 15,413 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,674 | 67,670 | 92,660 | 145,917 | 147,968 |
| Histogram | 69,530 | 69,531 | 82,178 | 82,097 | 90,290 |
| FIR | 26,850 | 26,852 | 249,056 | 37,821 | 232,702 |
| Heapsort | 168,991 | 168,989 | 176,091 | 169,213 | 206,641 |
| Gzip | 654,742 | 654,740 | 1,543,744 | 1,769,359 | 1,662,229 |
| Composite | 14,909 | 14,910 | 67,665 | 19,002 | 67,657 |
| JSON scan | 51,734 | 51,732 | 184,236 | 247,398 | 212,099 |
| Varints | 54,474 | 54,472 | 102,641 | 103,726 | 107,937 |
| Lookup | 59,013 | 59,013 | 67,038 | 64,822 | 73,725 |
| Fluid | 310,038 | 310,027 | 415,361 | 341,240 | 337,097 |
| Q8 dot | 1,598 | 1,597 | 10,005 | 2,832 | 2,836 |
| Sobel | 10,947 | 10,947 | 100,769 | 100,790 | 92,702 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,004 |
| NGINX hash | 42,662 | 42,663 | 68,063 | 73,508 | 77,604 |
| NGINX escape | 41,093 | 41,093 | 123,517 | 98,935 | 131,419 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.96 | 2.01 | 1.65 | 2.43 | 2.23 |
| Histogram | 0.73 | 0.53 | 0.47 | 0.72 | 0.55 |
| FIR | 0.47 | 0.51 | 0.56 | 0.48 | 0.60 |
| Heapsort | 0.52 | 0.56 | 0.76 | 1.07 | 0.61 |
| Gzip | 0.49 | 0.32 | 0.36 | 0.52 | 0.42 |
| Composite | 0.67 | 0.81 | 0.67 | 0.57 | 1.00 |
| JSON scan | 1.01 | 1.80 | 1.06 | 1.49 | 1.56 |
| Varints | 0.64 | 0.57 | 0.38 | 0.97 | 0.58 |
| Lookup | 1.28 | 1.18 | 0.89 | 0.91 | 1.14 |
| Fluid | 2.08 | 1.84 | 1.81 | 2.03 | 1.64 |
| Q8 dot | 2.01 | 2.01 | 1.91 | 2.04 | 2.00 |
| Sobel | 1.70 | 1.59 | 1.48 | 1.77 | 1.52 |
| Block SAD | 0.91 | 1.14 | 0.96 | 1.45 | 1.24 |
| NGINX hash | 1.97 | 2.14 | 2.45 | 2.53 | 2.56 |
| NGINX escape | 2.18 | 2.41 | 1.88 | 1.87 | 2.08 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.942 | 99.939 | 99.949 | 99.943 | 99.940 |
| Histogram | 99.958 | 99.963 | 99.955 | 99.946 | 99.957 |
| FIR | 99.953 | 99.950 | 99.944 | 99.953 | 99.954 |
| Heapsort | 99.962 | 99.956 | 99.964 | 99.965 | 99.955 |
| Gzip | 99.952 | 99.947 | 99.954 | 99.954 | 99.954 |
| Composite | 99.953 | 99.952 | 99.945 | 99.949 | 99.944 |
| JSON scan | 99.945 | 99.941 | 99.954 | 99.959 | 99.961 |
| Varints | 99.951 | 99.944 | 99.954 | 99.945 | 99.945 |
| Lookup | 99.954 | 99.955 | 99.951 | 99.950 | 99.953 |
| Fluid | 99.941 | 99.937 | 99.942 | 99.940 | 99.943 |
| Q8 dot | 99.940 | 99.947 | 99.948 | 99.927 | 99.940 |
| Sobel | 99.951 | 99.952 | 99.943 | 99.942 | 99.943 |
| Block SAD | 99.938 | 99.936 | 99.938 | 99.938 | 99.934 |
| NGINX hash | 99.977 | 99.976 | 99.975 | 99.975 | 99.973 |
| NGINX escape | 99.991 | 99.992 | 99.990 | 99.991 | 99.991 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 56.4 | 55.7 | 60.6 | 54.1 | 56.8 |
| Histogram | 62.8 | 61.8 | 61.5 | 57.0 | 61.4 |
| FIR | 63.7 | 67.1 | 67.3 | 65.2 | 67.2 |
| Heapsort | 82.7 | 85.5 | 85.7 | 83.3 | 83.2 |
| Gzip | 74.8 | 74.6 | 76.1 | 74.9 | 74.8 |
| Composite | 75.6 | 76.3 | 76.4 | 76.4 | 74.2 |
| JSON scan | 77.3 | 78.3 | 78.9 | 77.9 | 79.2 |
| Varints | 78.5 | 78.1 | 79.0 | 78.9 | 75.6 |
| Lookup | 76.8 | 74.2 | 77.6 | 76.7 | 76.2 |
| Fluid | 73.8 | 73.3 | 72.1 | 71.2 | 74.6 |
| Q8 dot | 61.5 | 64.7 | 60.7 | 57.6 | 60.2 |
| Sobel | 82.5 | 83.4 | 81.4 | 82.1 | 81.3 |
| Block SAD | 97.7 | 97.7 | 97.8 | 97.8 | 97.8 |
| NGINX hash | 98.8 | 98.8 | 98.8 | 98.8 | 98.9 |
| NGINX escape | 97.1 | 97.6 | 97.2 | 97.7 | 97.6 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 116.72 | 117.21 | 532.48 | 120.54 | 118.92 |
| 2 | 117.93 | 117.42 | 533.44 | 120.74 | 120.46 |
| 3 | 119.00 | 118.30 | 538.70 | 122.05 | 121.97 |
| 4 | 118.31 | 118.53 | 537.89 | 122.23 | 121.61 |
| 5 | 121.26 | 121.37 | 549.23 | 124.91 | 123.98 |
| 6 | 120.41 | 120.31 | 548.27 | 124.71 | 123.97 |
| 7 | 123.17 | 122.78 | 556.12 | 126.24 | 126.56 |
| 8 | 122.41 | 122.77 | 555.84 | 126.34 | 125.56 |
| 9 | 123.82 | 123.57 | 560.05 | 127.32 | 126.74 |
| 10 | 126.71 | 127.20 | 580.47 | 130.94 | 130.39 |
| P-core median | 120.83 | 120.84 | 548.75 | 124.81 | 123.97 |
| Median including migrations | 131.23 | 130.96 | 595.32 | 139.83 | 137.03 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 111.06 | 351.16 | 3.02 | 99.866 |
| Prior FTFTLC | 111.15 | 351.29 | 3.06 | 99.881 |
| FTLC | 504.55 | 1595.57 | 2.99 | 99.839 |
| Clang | 114.08 | 360.66 | 3.00 | 99.891 |
| GCC | 113.95 | 360.02 | 3.01 | 99.843 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.60 | 1.60 | 1.28 | 1.28 | 5.01 | 5.02 | 36.01 | 37.01 |
| [2](q8_2.json.gz) | 1.72 | 1.72 | 1.43 | 1.43 | 6.01 | 6.01 | 40.01 | 51.01 |
| [3](q8_3.json.gz) | 1.88 | 2.19 | 1.88 | 1.88 | 6.01 | 7.01 | 51.01 | 65.01 |
| [31](q8_31.json.gz) | 13.56 | 13.57 | 13.33 | 13.44 | 43.98 | 44.05 | 249.06 | 264.07 |
| [255](q8_255.json.gz) | 103.98 | 104.00 | 106.62 | 106.46 | 350.36 | 350.41 | 1632.53 | 1647.56 |
| [256](q8_256.json.gz) | 97.72 | 97.71 | 100.38 | 100.16 | 351.16 | 351.19 | 1596.45 | 1596.45 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 50.2 | 50.9 | 48.0 | 48.7 | 50.8 |
| [Histogram](histogram.json.gz) | 57.0 | 55.7 | 55.2 | 55.6 | 56.2 |
| [FIR](fir.json.gz) | 55.0 | 54.9 | 56.0 | 55.0 | 53.8 |
| [Heapsort](heapsort.json.gz) | 58.7 | 58.7 | 60.8 | 59.1 | 60.3 |
| [Gzip](gzip.json.gz) | 52.3 | 52.9 | 51.5 | 51.1 | 52.8 |
| [Composite](composite.json.gz) | 51.5 | 51.3 | 54.1 | 49.8 | 52.9 |
| [JSON scan](structural.json.gz) | 48.5 | 49.3 | 47.9 | 46.7 | 45.5 |
| [Varints](varints.json.gz) | 46.6 | 44.3 | 44.3 | 46.1 | 46.5 |
| [Lookup](lookup.json.gz) | 48.6 | 48.1 | 49.8 | 50.0 | 48.0 |
| [Fluid](fluid.json.gz) | 47.0 | 46.8 | 47.6 | 44.2 | 44.2 |
| [Q8 dot](q8.json.gz) | 46.7 | 46.6 | 46.3 | 48.5 | 45.9 |
| [Sobel](sobel.json.gz) | 43.4 | 43.5 | 44.2 | 46.0 | 44.4 |
| [Block SAD](sad.json.gz) | 67.0 | 67.0 | 67.8 | 66.3 | 67.3 |
| [NGINX hash](nginx_hash.json.gz) | 89.9 | 89.5 | 89.9 | 91.0 | 90.4 |
| [NGINX escape](nginx_escape.json.gz) | 92.7 | 92.9 | 93.0 | 90.7 | 92.1 |
