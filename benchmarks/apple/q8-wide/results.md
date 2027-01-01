# Apple M4 Max performance cores · Q8 four-register transfers

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 300,809 of 306,821 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.920% and the combined share was 99.995%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.2469 | 2.2447 | 4.7892 | 5.7986 | 6.3066 | 61.3% |
| Histogram | 2.7237 | 2.7306 | 3.2417 | 3.0210 | 3.1143 | 9.8% |
| FIR | 1.5115 | 1.5086 | 9.8426 | 1.8845 | 7.8201 | 19.8% |
| Heapsort | 9.0642 | 9.0610 | 9.7731 | 11.3579 | 11.6005 | 20.2% |
| Gzip | 49.9806 | 50.0642 | 146.9623 | 130.3688 | 119.9978 | 58.3% |
| Composite | 0.7823 | 0.7832 | 3.1108 | 1.0343 | 3.0601 | 24.4% |
| JSON scan | 3.3071 | 3.2917 | 11.6498 | 11.2677 | 13.5234 | 70.7% |
| Varints | 3.1842 | 3.1801 | 5.4311 | 3.7287 | 4.3079 | 14.6% |
| Lookup | 2.9478 | 2.9377 | 3.5345 | 3.3307 | 4.0861 | 11.5% |
| Fluid | 11.2512 | 11.2565 | 16.7214 | 14.1464 | 14.0159 | 19.7% |
| Q8 dot | 0.0943 | 0.0945 | 0.4299 | 0.0992 | 0.0980 | 3.8% |
| Sobel | 0.5364 | 0.5357 | 3.4671 | 3.2827 | 3.2042 | 83.3% |
| Block SAD | 0.1022 | 0.1023 | 0.1561 | 0.2340 | 0.1179 | 13.3% |
| NGINX hash | 1.4705 | 1.4832 | 3.6777 | 3.1777 | 3.4483 | 53.7% |
| NGINX escape | 1.6506 | 1.6470 | 4.2132 | 4.5924 | 4.8962 | 64.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.7% | 4.9% | 3.6% | 3.8% | 0.2% |
| Cycles | 2.9% | 3.0% | 2.6% | 2.6% | 0.0% |
| Instructions | 43.6% | 55.2% | 43.7% | 55.3% | 20.5% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,576 | 8,569 | 18,382 | 22,217 | 24,172 |
| Histogram | 10,059 | 10,053 | 12,044 | 11,113 | 11,423 |
| FIR | 5,448 | 5,446 | 34,945 | 6,801 | 28,120 |
| Heapsort | 35,209 | 35,202 | 37,910 | 44,063 | 45,046 |
| Gzip | 196,340 | 196,570 | 577,185 | 511,820 | 471,353 |
| Composite | 2,837 | 2,837 | 11,207 | 3,735 | 10,976 |
| JSON scan | 12,521 | 12,483 | 44,220 | 42,679 | 51,121 |
| Varints | 11,058 | 11,023 | 18,680 | 12,706 | 14,742 |
| Lookup | 11,444 | 11,392 | 13,688 | 12,920 | 15,860 |
| Fluid | 40,645 | 40,654 | 60,683 | 51,359 | 50,873 |
| Q8 dot | 352 | 352 | 1,597 | 363 | 361 |
| Sobel | 1,778 | 1,779 | 11,414 | 10,730 | 10,532 |
| Block SAD | 358 | 358 | 546 | 819 | 413 |
| NGINX hash | 5,036 | 5,087 | 12,614 | 10,918 | 11,815 |
| NGINX escape | 5,209 | 5,188 | 13,283 | 14,458 | 15,422 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,642 | 67,642 | 92,602 | 145,836 | 147,888 |
| Histogram | 69,501 | 69,501 | 82,143 | 82,059 | 90,255 |
| FIR | 26,835 | 26,835 | 248,950 | 37,800 | 232,619 |
| Heapsort | 168,878 | 168,877 | 175,970 | 169,076 | 206,492 |
| Gzip | 654,059 | 654,064 | 1,541,854 | 1,767,557 | 1,660,652 |
| Composite | 14,900 | 14,900 | 67,627 | 18,989 | 67,621 |
| JSON scan | 51,695 | 51,694 | 184,104 | 247,266 | 211,951 |
| Varints | 54,440 | 54,439 | 102,582 | 103,689 | 107,887 |
| Lookup | 58,971 | 58,971 | 66,990 | 64,774 | 73,674 |
| Fluid | 309,904 | 309,905 | 415,152 | 341,064 | 336,922 |
| Q8 dot | 1,268 | 1,596 | 10,000 | 2,830 | 2,834 |
| Sobel | 10,942 | 10,942 | 100,729 | 100,752 | 92,664 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,659 | 42,659 | 68,055 | 73,500 | 77,596 |
| NGINX escape | 41,093 | 41,093 | 123,516 | 98,933 | 131,418 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.30 | 0.40 | 0.45 | 0.47 | 0.34 |
| Histogram | 0.37 | 0.29 | 0.72 | 0.51 | 0.23 |
| FIR | 1.42 | 1.47 | 1.13 | 0.90 | 0.93 |
| Heapsort | 0.84 | 1.07 | 0.66 | 0.79 | 0.87 |
| Gzip | 0.26 | 0.29 | 0.35 | 0.22 | 0.17 |
| Composite | 1.87 | 1.03 | 1.32 | 1.15 | 1.15 |
| JSON scan | 0.76 | 0.49 | 1.20 | 0.53 | 1.19 |
| Varints | 1.91 | 1.80 | 1.60 | 1.83 | 1.10 |
| Lookup | 0.28 | 0.41 | 0.85 | 0.59 | 0.72 |
| Fluid | 0.73 | 0.69 | 0.56 | 0.30 | 0.58 |
| Q8 dot | 1.23 | 0.97 | 0.70 | 0.74 | 0.44 |
| Sobel | 0.90 | 0.76 | 0.84 | 0.78 | 0.74 |
| Block SAD | 1.86 | 1.78 | 2.43 | 2.05 | 2.06 |
| NGINX hash | 1.23 | 1.26 | 1.40 | 1.38 | 1.29 |
| NGINX escape | 4.74 | 4.39 | 5.49 | 5.13 | 4.56 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.998 | 99.999 | 99.998 | 99.998 | 99.997 |
| Histogram | 99.999 | 99.999 | 99.999 | 99.998 | 99.999 |
| FIR | 99.999 | 99.998 | 99.999 | 99.998 | 99.998 |
| Heapsort | 99.998 | 99.999 | 99.998 | 99.998 | 99.998 |
| Gzip | 99.997 | 99.998 | 99.998 | 99.998 | 99.999 |
| Composite | 99.995 | 99.994 | 99.996 | 99.994 | 99.994 |
| JSON scan | 99.996 | 99.997 | 99.995 | 99.997 | 99.996 |
| Varints | 99.976 | 99.986 | 99.982 | 99.982 | 99.984 |
| Lookup | 99.997 | 99.996 | 99.996 | 99.997 | 99.996 |
| Fluid | 99.999 | 99.998 | 99.999 | 99.998 | 99.998 |
| Q8 dot | 99.999 | 100.000 | 99.999 | 99.999 | 100.000 |
| Sobel | 99.997 | 99.997 | 99.996 | 99.997 | 99.996 |
| Block SAD | 99.995 | 99.995 | 99.995 | 99.995 | 99.995 |
| NGINX hash | 99.996 | 99.997 | 99.996 | 99.998 | 99.997 |
| NGINX escape | 99.985 | 99.984 | 99.985 | 99.988 | 99.980 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.5 | 99.6 | 99.6 | 99.5 | 99.6 |
| Histogram | 99.6 | 99.5 | 99.6 | 99.6 | 99.5 |
| FIR | 99.6 | 99.5 | 99.5 | 99.6 | 99.5 |
| Heapsort | 99.2 | 98.9 | 99.0 | 99.1 | 99.0 |
| Gzip | 99.4 | 99.5 | 99.5 | 99.5 | 99.5 |
| Composite | 99.4 | 99.4 | 99.4 | 99.4 | 99.4 |
| JSON scan | 98.6 | 98.7 | 98.9 | 98.7 | 98.6 |
| Varints | 98.3 | 98.2 | 98.4 | 98.4 | 98.2 |
| Lookup | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Fluid | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Q8 dot | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Sobel | 99.1 | 99.2 | 99.2 | 99.0 | 99.2 |
| Block SAD | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| NGINX hash | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| NGINX escape | 97.9 | 98.0 | 98.1 | 98.1 | 98.1 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 92.91 | 93.66 | 420.98 | 97.40 | 96.26 |
| 2 | 92.65 | 92.35 | 429.94 | 99.29 | 99.34 |
| 3 | 93.39 | 92.59 | 424.30 | 99.04 | 97.48 |
| 4 | 96.47 | 95.24 | 434.30 | 99.99 | 99.03 |
| 5 | 93.88 | 93.74 | 430.12 | 98.99 | 97.92 |
| 6 | 96.29 | 95.86 | 436.79 | 99.80 | 99.00 |
| 7 | 93.51 | 94.18 | 428.29 | 98.27 | 97.82 |
| 8 | 94.75 | 95.50 | 421.28 | 99.72 | 97.65 |
| 9 | 97.34 | 97.47 | 429.82 | 100.81 | 98.06 |
| 10 | 94.76 | 94.77 | 429.98 | 98.10 | 98.25 |
| P-core median | 94.32 | 94.48 | 429.88 | 99.16 | 97.99 |
| Median including migrations | 94.31 | 94.72 | 429.88 | 99.29 | 97.99 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 107.07 | 351.47 | 1.73 | 99.886 |
| Prior FTFTLC | 107.04 | 351.13 | 1.77 | 99.837 |
| FTLC | 486.13 | 1595.10 | 1.92 | 99.783 |
| Clang | 109.97 | 360.65 | 2.20 | 99.864 |
| GCC | 109.70 | 359.92 | 2.13 | 99.816 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.69 | 1.40 | 1.12 | 1.12 | 6.01 | 5.01 | 36.01 | 36.01 |
| [2](q8_2.json.gz) | 1.65 | 1.66 | 1.38 | 1.38 | 6.01 | 6.01 | 40.01 | 40.01 |
| [3](q8_3.json.gz) | 1.81 | 1.80 | 1.80 | 1.80 | 6.02 | 6.02 | 51.01 | 51.01 |
| [31](q8_31.json.gz) | 15.74 | 15.71 | 15.50 | 15.68 | 44.14 | 44.11 | 249.17 | 249.18 |
| [255](q8_255.json.gz) | 127.59 | 127.21 | 130.81 | 129.94 | 352.77 | 351.84 | 1346.32 | 1633.29 |
| [256](q8_256.json.gz) | 123.62 | 123.40 | 126.92 | 126.59 | 352.69 | 352.54 | 1269.24 | 1597.25 |

## Gzip after integration

The [rebuilt workers](recheck/rebuild.json) ran a separate [five-way repeat](recheck/repeat.json) under the same P-core rule. The [raw batches](recheck/gzip.json.gz) include migrations.

| Gzip | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| CPU µs | 66.54 | 66.89 | 195.86 | 172.77 | 160.15 |
| Cycles | 199,206.59 | 199,385.43 | 588,529.56 | 519,551.12 | 482,584.48 |
| Instructions | 654,575.28 | 654,550.89 | 1,543,362.51 | 1,768,773.87 | 1,661,996.12 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.5 | 99.3 | 99.2 | 99.4 | 99.2 |
| [Histogram](histogram.json.gz) | 99.3 | 99.5 | 99.6 | 99.5 | 99.4 |
| [FIR](fir.json.gz) | 99.4 | 99.5 | 99.5 | 99.5 | 99.5 |
| [Heapsort](heapsort.json.gz) | 98.1 | 98.6 | 98.5 | 97.7 | 98.4 |
| [Gzip](gzip.json.gz) | 99.2 | 99.3 | 99.1 | 99.1 | 99.0 |
| [Composite](composite.json.gz) | 99.0 | 98.9 | 99.1 | 99.0 | 99.3 |
| [JSON scan](structural.json.gz) | 97.4 | 97.9 | 97.8 | 97.0 | 97.6 |
| [Varints](varints.json.gz) | 92.6 | 93.5 | 93.0 | 92.8 | 93.8 |
| [Lookup](lookup.json.gz) | 98.9 | 98.6 | 98.6 | 98.8 | 98.7 |
| [Fluid](fluid.json.gz) | 99.8 | 99.8 | 99.7 | 99.7 | 99.8 |
| [Q8 dot](q8.json.gz) | 99.7 | 99.6 | 99.7 | 99.7 | 99.7 |
| [Sobel](sobel.json.gz) | 97.6 | 97.5 | 97.6 | 97.7 | 97.7 |
| [Block SAD](sad.json.gz) | 99.0 | 98.9 | 99.1 | 99.1 | 99.2 |
| [NGINX hash](nginx_hash.json.gz) | 99.3 | 99.5 | 99.3 | 99.5 | 99.4 |
| [NGINX escape](nginx_escape.json.gz) | 92.5 | 92.5 | 92.3 | 91.4 | 90.9 |
