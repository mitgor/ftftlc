# Apple M4 Max performance cores · Q8 single block and load order

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 313,321 of 450,808 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.902% and the combined share was 99.967%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6250 | 2.6251 | 5.5220 | 6.7815 | 7.4130 | 61.3% |
| Histogram | 3.1860 | 3.1971 | 3.8247 | 3.5285 | 3.6125 | 9.7% |
| FIR | 1.7182 | 1.7240 | 10.9110 | 2.1549 | 8.8538 | 20.3% |
| Heapsort | 11.0565 | 11.0511 | 11.9336 | 13.8360 | 14.1723 | 20.1% |
| Gzip | 61.0239 | 61.0190 | 180.0473 | 158.8073 | 147.7108 | 58.7% |
| Composite | 0.9079 | 0.9082 | 3.5882 | 1.1956 | 3.5027 | 24.1% |
| JSON scan | 3.8512 | 3.8263 | 13.7186 | 13.2469 | 15.7502 | 70.9% |
| Varints | 3.3846 | 3.3527 | 5.6847 | 3.9232 | 4.5482 | 13.7% |
| Lookup | 3.6468 | 3.6506 | 4.3070 | 4.0822 | 5.0167 | 10.7% |
| Fluid | 13.4454 | 13.4446 | 20.0673 | 16.9929 | 16.8344 | 20.1% |
| Q8 dot | 0.1077 | 0.1093 | 0.4975 | 0.1128 | 0.1123 | 4.1% |
| Sobel | 0.6254 | 0.6249 | 4.0204 | 3.7909 | 3.7267 | 83.2% |
| Block SAD | 0.1192 | 0.1190 | 0.1825 | 0.2726 | 0.1380 | 13.6% |
| NGINX hash | 1.7036 | 1.6943 | 4.2353 | 3.6495 | 3.9593 | 53.3% |
| NGINX escape | 1.7490 | 1.7511 | 4.5618 | 4.9684 | 5.3050 | 64.8% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 3.2% | 4.5% | 2.7% | 4.1% | 1.4% |
| Cycles | 2.7% | 4.3% | 2.4% | 4.0% | 1.6% |
| Instructions | 55.2% | 55.1% | 55.2% | 55.2% | -0.2% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,618 | 8,620 | 18,113 | 22,265 | 24,250 |
| Histogram | 10,088 | 10,094 | 12,080 | 11,133 | 11,403 |
| FIR | 5,456 | 5,458 | 34,483 | 6,824 | 28,025 |
| Heapsort | 35,422 | 35,318 | 38,124 | 44,186 | 45,334 |
| Gzip | 197,834 | 197,620 | 584,105 | 515,674 | 477,339 |
| Composite | 2,832 | 2,833 | 11,195 | 3,730 | 10,919 |
| JSON scan | 12,517 | 12,481 | 44,700 | 43,039 | 51,486 |
| Varints | 11,115 | 11,002 | 18,470 | 12,753 | 14,736 |
| Lookup | 11,518 | 11,521 | 13,630 | 12,894 | 15,878 |
| Fluid | 40,637 | 40,640 | 60,651 | 51,354 | 50,882 |
| Q8 dot | 347 | 353 | 1,600 | 363 | 362 |
| Sobel | 1,773 | 1,773 | 11,425 | 10,765 | 10,574 |
| Block SAD | 359 | 359 | 548 | 820 | 415 |
| NGINX hash | 5,108 | 5,097 | 12,643 | 10,966 | 11,848 |
| NGINX escape | 5,100 | 5,110 | 13,326 | 14,505 | 15,499 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,664 | 67,663 | 92,651 | 145,890 | 147,959 |
| Histogram | 69,526 | 69,528 | 82,177 | 82,091 | 90,285 |
| FIR | 26,847 | 26,847 | 249,032 | 37,816 | 232,679 |
| Heapsort | 168,954 | 168,955 | 176,055 | 169,171 | 206,603 |
| Gzip | 654,375 | 654,348 | 1,542,730 | 1,768,335 | 1,661,405 |
| Composite | 14,901 | 14,901 | 67,630 | 18,991 | 67,625 |
| JSON scan | 51,699 | 51,698 | 184,121 | 247,282 | 211,970 |
| Varints | 54,441 | 54,439 | 102,581 | 103,690 | 107,887 |
| Lookup | 58,980 | 58,980 | 67,001 | 64,784 | 73,686 |
| Fluid | 309,931 | 309,929 | 415,180 | 341,097 | 336,952 |
| Q8 dot | 1,271 | 1,269 | 10,004 | 2,832 | 2,835 |
| Sobel | 10,571 | 10,571 | 100,741 | 100,765 | 92,674 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,112 | 2,004 |
| NGINX hash | 42,670 | 42,670 | 68,079 | 73,523 | 77,622 |
| NGINX escape | 40,080 | 40,080 | 123,544 | 98,961 | 131,449 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.40 | 0.65 | 0.57 | 0.65 | 0.73 |
| Histogram | 1.13 | 1.02 | 1.06 | 0.62 | 0.97 |
| FIR | 1.08 | 1.07 | 0.65 | 0.87 | 0.92 |
| Heapsort | 0.31 | 0.17 | 0.33 | 0.15 | 0.18 |
| Gzip | 0.62 | 0.49 | 0.65 | 0.70 | 0.55 |
| Composite | 0.97 | 1.01 | 1.31 | 0.93 | 0.98 |
| JSON scan | 1.96 | 1.64 | 2.84 | 2.15 | 2.24 |
| Varints | 1.99 | 1.65 | 1.08 | 0.92 | 1.22 |
| Lookup | 2.22 | 2.28 | 1.82 | 1.77 | 1.89 |
| Fluid | 3.13 | 3.21 | 3.06 | 3.14 | 3.24 |
| Q8 dot | 0.47 | 0.40 | 0.38 | 0.38 | 0.16 |
| Sobel | 1.33 | 1.31 | 1.27 | 1.65 | 1.74 |
| Block SAD | 1.04 | 1.46 | 0.94 | 1.15 | 0.96 |
| NGINX hash | 1.25 | 1.26 | 1.51 | 0.97 | 1.16 |
| NGINX escape | 0.14 | 0.26 | 0.28 | 0.10 | 0.16 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.953 | 99.959 | 99.967 | 99.961 | 99.954 |
| Histogram | 99.960 | 99.958 | 99.960 | 99.956 | 99.952 |
| FIR | 99.961 | 99.965 | 99.956 | 99.960 | 99.969 |
| Heapsort | 99.961 | 99.959 | 99.964 | 99.969 | 99.960 |
| Gzip | 99.965 | 99.967 | 99.962 | 99.963 | 99.968 |
| Composite | 99.981 | 99.981 | 99.982 | 99.979 | 99.981 |
| JSON scan | 99.990 | 99.989 | 99.987 | 99.990 | 99.988 |
| Varints | 99.985 | 99.990 | 99.990 | 99.989 | 99.989 |
| Lookup | 99.978 | 99.977 | 99.976 | 99.976 | 99.977 |
| Fluid | 99.983 | 99.982 | 99.984 | 99.979 | 99.981 |
| Q8 dot | 99.952 | 99.952 | 99.954 | 99.942 | 99.951 |
| Sobel | 99.961 | 99.961 | 99.961 | 99.963 | 99.961 |
| Block SAD | 99.961 | 99.957 | 99.953 | 99.959 | 99.954 |
| NGINX hash | 99.962 | 99.962 | 99.968 | 99.962 | 99.960 |
| NGINX escape | 99.956 | 99.957 | 99.956 | 99.967 | 99.962 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 55.1 | 56.4 | 57.7 | 59.0 | 54.6 |
| Histogram | 59.0 | 57.6 | 54.4 | 58.0 | 57.6 |
| FIR | 58.4 | 60.0 | 58.2 | 57.2 | 60.7 |
| Heapsort | 62.4 | 61.4 | 61.6 | 63.3 | 61.3 |
| Gzip | 77.5 | 77.2 | 76.5 | 76.1 | 79.2 |
| Composite | 99.5 | 99.5 | 99.5 | 99.4 | 99.5 |
| JSON scan | 99.5 | 99.5 | 99.5 | 99.4 | 99.5 |
| Varints | 99.6 | 99.6 | 99.7 | 99.6 | 99.6 |
| Lookup | 99.4 | 99.4 | 99.4 | 99.3 | 99.4 |
| Fluid | 99.0 | 99.0 | 99.0 | 99.0 | 99.0 |
| Q8 dot | 57.6 | 60.0 | 56.9 | 54.9 | 58.0 |
| Sobel | 98.2 | 98.4 | 98.1 | 98.0 | 98.0 |
| Block SAD | 81.9 | 80.5 | 82.0 | 78.0 | 81.3 |
| NGINX hash | 50.7 | 51.6 | 51.8 | 51.2 | 49.0 |
| NGINX escape | 53.1 | 52.4 | 54.1 | 56.0 | 57.5 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 107.74 | 109.21 | 495.61 | 112.85 | 112.45 |
| 2 | 107.34 | 108.85 | 492.72 | 112.25 | 111.82 |
| 3 | 107.60 | 109.15 | 497.49 | 112.84 | 112.08 |
| 4 | 108.54 | 110.97 | 501.46 | 113.36 | 113.29 |
| 5 | 108.35 | 110.50 | 499.12 | 113.38 | 112.14 |
| 6 | 107.71 | 109.35 | 497.60 | 113.08 | 112.31 |
| 7 | 108.62 | 110.68 | 502.70 | 113.77 | 113.31 |
| 8 | 107.81 | 109.73 | 499.09 | 112.64 | 112.37 |
| 9 | 106.93 | 108.38 | 494.65 | 111.42 | 111.45 |
| 10 | 107.10 | 109.02 | 495.69 | 112.50 | 112.28 |
| P-core median | 107.73 | 109.28 | 497.54 | 112.84 | 112.29 |
| Median including migrations | 118.26 | 120.97 | 546.27 | 128.02 | 125.07 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 122.07 | 352.05 | 1.29 | 97.302 |
| Prior FTFTLC | 123.52 | 357.64 | 1.05 | 97.336 |
| FTLC | 560.97 | 1622.04 | 1.10 | 97.509 |
| Clang | 127.86 | 370.57 | 0.67 | 98.317 |
| GCC | 126.87 | 366.86 | 1.16 | 97.907 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.02 | 2.04 | 1.36 | 1.36 | 3.01 | 6.03 | 23.01 | 36.02 |
| [2](q8_2.json.gz) | 2.07 | 2.07 | 1.73 | 1.73 | 6.03 | 6.03 | 42.02 | 40.02 |
| [3](q8_3.json.gz) | 2.11 | 2.11 | 2.11 | 2.11 | 6.03 | 6.03 | 53.02 | 51.02 |
| [31](q8_31.json.gz) | 16.14 | 15.83 | 15.14 | 15.26 | 46.30 | 45.35 | 209.18 | 207.17 |
| [255](q8_255.json.gz) | 121.27 | 123.05 | 126.38 | 126.00 | 346.53 | 351.53 | 1306.17 | 1304.19 |
| [256](q8_256.json.gz) | 120.81 | 122.80 | 126.11 | 125.94 | 346.89 | 352.57 | 1271.06 | 1269.12 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 54.8 | 55.7 | 52.3 | 53.8 | 53.1 |
| [Histogram](histogram.json.gz) | 58.7 | 57.1 | 58.2 | 59.8 | 57.6 |
| [FIR](fir.json.gz) | 61.3 | 62.0 | 62.8 | 61.3 | 61.5 |
| [Heapsort](heapsort.json.gz) | 62.7 | 61.8 | 63.4 | 62.6 | 64.4 |
| [Gzip](gzip.json.gz) | 76.9 | 76.9 | 74.2 | 74.9 | 75.7 |
| [Composite](composite.json.gz) | 97.7 | 97.0 | 97.6 | 97.3 | 97.8 |
| [JSON scan](structural.json.gz) | 98.5 | 98.7 | 98.4 | 98.6 | 98.3 |
| [Varints](varints.json.gz) | 99.1 | 99.3 | 99.1 | 99.4 | 99.3 |
| [Lookup](lookup.json.gz) | 91.7 | 92.3 | 92.0 | 92.4 | 90.8 |
| [Fluid](fluid.json.gz) | 94.2 | 94.8 | 93.6 | 94.3 | 94.5 |
| [Q8 dot](q8.json.gz) | 52.8 | 52.4 | 53.7 | 54.8 | 52.2 |
| [Sobel](sobel.json.gz) | 68.1 | 68.1 | 70.5 | 68.9 | 68.9 |
| [Block SAD](sad.json.gz) | 62.4 | 61.3 | 63.2 | 62.0 | 61.6 |
| [NGINX hash](nginx_hash.json.gz) | 63.7 | 62.7 | 62.9 | 64.0 | 60.5 |
| [NGINX escape](nginx_escape.json.gz) | 62.6 | 63.2 | 62.0 | 60.8 | 60.7 |
