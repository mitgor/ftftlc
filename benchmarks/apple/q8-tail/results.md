# Apple M4 Max performance cores · Q8 eight- and 31-block paths

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 312,135 of 448,107 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.901% and the combined share was 99.972%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.8220 | 2.8291 | 5.9712 | 7.3003 | 7.9369 | 61.3% |
| Histogram | 3.3151 | 3.3139 | 3.9627 | 3.6511 | 3.7467 | 9.2% |
| FIR | 1.7700 | 1.7702 | 11.1843 | 2.2155 | 9.0977 | 20.1% |
| Heapsort | 11.0718 | 11.0258 | 11.8895 | 13.8114 | 14.1921 | 19.8% |
| Gzip | 61.5583 | 61.6338 | 181.4292 | 160.8254 | 149.3154 | 58.8% |
| Composite | 0.9110 | 0.9116 | 3.5913 | 1.2010 | 3.5218 | 24.1% |
| JSON scan | 3.9640 | 3.9521 | 13.9598 | 13.5001 | 16.1673 | 70.6% |
| Varints | 3.5060 | 3.4767 | 5.9454 | 4.1106 | 4.7386 | 14.7% |
| Lookup | 3.6907 | 3.6927 | 4.3872 | 4.1514 | 5.0938 | 11.1% |
| Fluid | 13.2160 | 13.2383 | 19.7407 | 16.7015 | 16.5586 | 20.2% |
| Q8 dot | 0.1175 | 0.1176 | 0.5406 | 0.1226 | 0.1222 | 3.9% |
| Sobel | 0.5337 | 0.5337 | 3.4011 | 3.1928 | 3.1352 | 83.0% |
| Block SAD | 0.0973 | 0.0974 | 0.1489 | 0.2231 | 0.1125 | 13.5% |
| NGINX hash | 1.4113 | 1.4151 | 3.4222 | 2.9503 | 3.2062 | 52.2% |
| NGINX escape | 0.8651 | 0.8650 | 3.6392 | 3.9492 | 4.2511 | 78.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.1% | 4.2% | 3.8% | 3.9% | 0.1% |
| Cycles | 4.0% | 4.2% | 3.7% | 3.9% | 0.2% |
| Instructions | 55.0% | 55.0% | 55.0% | 55.1% | 0.1% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,598 | 8,599 | 18,160 | 22,302 | 24,232 |
| Histogram | 10,079 | 10,080 | 12,073 | 11,125 | 11,398 |
| FIR | 5,456 | 5,457 | 34,494 | 6,826 | 28,037 |
| Heapsort | 35,329 | 35,270 | 38,127 | 44,212 | 45,417 |
| Gzip | 199,786 | 199,801 | 588,224 | 520,600 | 483,680 |
| Composite | 2,841 | 2,841 | 11,219 | 3,742 | 10,989 |
| JSON scan | 12,620 | 12,572 | 44,334 | 43,175 | 51,573 |
| Varints | 10,986 | 10,884 | 18,669 | 12,871 | 14,855 |
| Lookup | 11,512 | 11,517 | 13,666 | 12,939 | 15,870 |
| Fluid | 40,749 | 40,752 | 60,806 | 51,480 | 51,008 |
| Q8 dot | 347 | 348 | 1,601 | 362 | 361 |
| Sobel | 1,776 | 1,776 | 11,336 | 10,657 | 10,453 |
| Block SAD | 357 | 358 | 546 | 818 | 413 |
| NGINX hash | 5,144 | 5,140 | 12,638 | 10,927 | 11,839 |
| NGINX escape | 3,171 | 3,171 | 13,275 | 14,477 | 15,473 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,659 | 67,660 | 92,638 | 145,883 | 147,938 |
| Histogram | 69,523 | 69,524 | 82,173 | 82,086 | 90,283 |
| FIR | 26,847 | 26,847 | 249,027 | 37,815 | 232,685 |
| Heapsort | 168,968 | 168,962 | 176,058 | 169,181 | 206,611 |
| Gzip | 654,585 | 654,600 | 1,543,317 | 1,768,899 | 1,661,911 |
| Composite | 14,907 | 14,906 | 67,654 | 18,998 | 67,645 |
| JSON scan | 51,721 | 51,719 | 184,192 | 247,348 | 212,057 |
| Varints | 54,463 | 54,461 | 102,617 | 103,716 | 107,919 |
| Lookup | 58,993 | 58,995 | 67,015 | 64,799 | 73,703 |
| Fluid | 309,958 | 309,962 | 415,237 | 341,143 | 336,994 |
| Q8 dot | 1,274 | 1,275 | 10,004 | 2,832 | 2,835 |
| Sobel | 10,510 | 10,512 | 100,731 | 100,753 | 92,666 |
| Block SAD | 1,718 | 1,718 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,656 | 42,658 | 68,051 | 73,497 | 77,592 |
| NGINX escape | 17,662 | 17,664 | 123,511 | 98,927 | 131,410 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.44 | 0.45 | 0.19 | 0.43 | 0.37 |
| Histogram | 0.65 | 0.63 | 0.71 | 0.43 | 0.72 |
| FIR | 0.29 | 0.40 | 0.50 | 0.54 | 0.45 |
| Heapsort | 0.44 | 0.32 | 0.58 | 0.63 | 0.29 |
| Gzip | 0.25 | 0.34 | 0.38 | 0.37 | 0.25 |
| Composite | 0.59 | 0.42 | 0.40 | 0.44 | 0.49 |
| JSON scan | 0.57 | 0.52 | 0.84 | 0.52 | 0.52 |
| Varints | 0.53 | 0.76 | 0.62 | 0.53 | 1.00 |
| Lookup | 0.74 | 0.70 | 0.34 | 0.41 | 0.40 |
| Fluid | 1.74 | 1.70 | 1.71 | 1.66 | 1.70 |
| Q8 dot | 0.49 | 0.66 | 0.75 | 0.56 | 0.72 |
| Sobel | 4.46 | 4.16 | 3.35 | 3.74 | 3.49 |
| Block SAD | 0.14 | 0.12 | 0.12 | 0.17 | 0.14 |
| NGINX hash | 0.60 | 0.82 | 0.71 | 0.35 | 0.36 |
| NGINX escape | 0.59 | 0.21 | 0.44 | 0.34 | 0.13 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.967 | 99.970 | 99.973 | 99.967 | 99.966 |
| Histogram | 99.970 | 99.968 | 99.961 | 99.962 | 99.960 |
| FIR | 99.963 | 99.963 | 99.959 | 99.962 | 99.966 |
| Heapsort | 99.948 | 99.960 | 99.964 | 99.965 | 99.959 |
| Gzip | 99.957 | 99.955 | 99.968 | 99.965 | 99.961 |
| Composite | 99.964 | 99.967 | 99.949 | 99.964 | 99.954 |
| JSON scan | 99.960 | 99.962 | 99.968 | 99.963 | 99.970 |
| Varints | 99.959 | 99.964 | 99.965 | 99.954 | 99.950 |
| Lookup | 99.944 | 99.948 | 99.948 | 99.941 | 99.952 |
| Fluid | 99.952 | 99.946 | 99.952 | 99.952 | 99.948 |
| Q8 dot | 99.964 | 99.961 | 99.966 | 99.952 | 99.961 |
| Sobel | 99.995 | 99.995 | 99.995 | 99.994 | 99.995 |
| Block SAD | 99.998 | 99.999 | 99.998 | 99.998 | 99.998 |
| NGINX hash | 100.000 | 100.000 | 100.000 | 100.000 | 99.999 |
| NGINX escape | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 63.6 | 61.5 | 61.2 | 60.6 | 61.0 |
| Histogram | 61.0 | 62.9 | 60.2 | 60.2 | 60.3 |
| FIR | 63.2 | 64.3 | 64.8 | 64.4 | 63.5 |
| Heapsort | 63.2 | 63.4 | 64.6 | 63.3 | 59.9 |
| Gzip | 65.9 | 65.1 | 64.0 | 64.7 | 63.7 |
| Composite | 70.4 | 72.1 | 71.2 | 70.2 | 68.6 |
| JSON scan | 78.3 | 78.8 | 81.0 | 79.6 | 81.6 |
| Varints | 82.9 | 82.1 | 83.5 | 83.4 | 82.5 |
| Lookup | 97.5 | 97.5 | 97.8 | 97.3 | 97.5 |
| Fluid | 99.0 | 99.0 | 99.0 | 99.0 | 99.0 |
| Q8 dot | 54.9 | 57.5 | 57.9 | 51.8 | 55.0 |
| Sobel | 99.6 | 99.5 | 99.5 | 99.5 | 99.5 |
| Block SAD | 99.6 | 99.7 | 99.7 | 99.7 | 99.7 |
| NGINX hash | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| NGINX escape | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 116.10 | 116.70 | 536.62 | 122.01 | 121.00 |
| 2 | 117.45 | 117.76 | 540.24 | 123.22 | 122.56 |
| 3 | 116.10 | 116.67 | 534.32 | 121.71 | 121.37 |
| 4 | 116.99 | 117.27 | 540.90 | 122.34 | 121.89 |
| 5 | 117.20 | 116.97 | 539.81 | 122.29 | 121.70 |
| 6 | 117.96 | 118.24 | 543.69 | 122.77 | 123.12 |
| 7 | 118.10 | 118.58 | 544.72 | 123.73 | 123.29 |
| 8 | 119.73 | 119.65 | 548.33 | 125.23 | 124.70 |
| 9 | 118.91 | 118.67 | 548.13 | 123.66 | 123.62 |
| 10 | 117.46 | 117.36 | 534.79 | 121.84 | 121.89 |
| P-core median | 117.46 | 117.56 | 540.57 | 122.56 | 122.23 |
| Median including migrations | 126.68 | 126.91 | 583.53 | 136.33 | 134.01 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 96.24 | 345.81 | 0.30 | 99.968 |
| Prior FTFTLC | 96.29 | 346.51 | 0.19 | 99.974 |
| FTLC | 442.93 | 1595.28 | 0.25 | 99.966 |
| Clang | 100.47 | 360.89 | 0.23 | 99.981 |
| GCC | 100.11 | 359.80 | 0.27 | 99.976 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 0.80 | 0.81 | 1.06 | 1.07 | 3.01 | 3.02 | 21.00 | 23.00 |
| [2](q8_2.json.gz) | 1.08 | 1.09 | 1.35 | 1.34 | 4.01 | 4.02 | 30.00 | 31.00 |
| [3](q8_3.json.gz) | 1.48 | 1.48 | 1.63 | 1.64 | 5.52 | 5.42 | 42.01 | 43.01 |
| [31](q8_31.json.gz) | 11.38 | 11.71 | 11.73 | 11.80 | 42.80 | 44.19 | 208.05 | 199.05 |
| [255](q8_255.json.gz) | 90.71 | 90.99 | 96.50 | 96.22 | 345.60 | 346.24 | 1300.37 | 1291.37 |
| [256](q8_256.json.gz) | 90.94 | 91.63 | 96.82 | 96.54 | 346.11 | 346.84 | 1273.36 | 1274.37 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.11 | 2.12 | 1.90 | 1.90 | 8.02 | 8.02 | 46.01 | 47.01 |
| [8](q8_8.json.gz) | 3.20 | 3.71 | 3.14 | 3.20 | 12.05 | 14.03 | 72.01 | 68.01 |
| [12](q8_12.json.gz) | 4.47 | 4.86 | 4.83 | 4.79 | 17.07 | 18.54 | 96.02 | 87.02 |
| [15](q8_15.json.gz) | 5.70 | 5.83 | 5.83 | 5.88 | 21.16 | 21.91 | 123.02 | 114.02 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 65.7 | 66.6 | 65.5 | 62.8 | 63.7 |
| [Histogram](histogram.json.gz) | 66.7 | 65.9 | 65.2 | 67.0 | 65.6 |
| [FIR](fir.json.gz) | 64.2 | 63.3 | 64.0 | 62.2 | 62.2 |
| [Heapsort](heapsort.json.gz) | 62.6 | 62.6 | 63.4 | 60.2 | 64.1 |
| [Gzip](gzip.json.gz) | 62.2 | 63.5 | 61.5 | 62.4 | 60.8 |
| [Composite](composite.json.gz) | 58.5 | 59.2 | 59.9 | 58.6 | 60.1 |
| [JSON scan](structural.json.gz) | 61.8 | 63.9 | 61.9 | 60.8 | 60.4 |
| [Varints](varints.json.gz) | 56.6 | 58.6 | 56.8 | 57.4 | 58.9 |
| [Lookup](lookup.json.gz) | 64.4 | 65.4 | 65.3 | 64.9 | 64.5 |
| [Fluid](fluid.json.gz) | 82.6 | 82.8 | 81.5 | 81.6 | 81.1 |
| [Q8 dot](q8.json.gz) | 56.7 | 57.3 | 55.9 | 57.8 | 57.1 |
| [Sobel](sobel.json.gz) | 98.6 | 98.5 | 98.9 | 98.3 | 98.6 |
| [Block SAD](sad.json.gz) | 99.6 | 99.5 | 99.5 | 99.5 | 99.5 |
| [NGINX hash](nginx_hash.json.gz) | 99.9 | 99.9 | 100.0 | 99.9 | 99.9 |
| [NGINX escape](nginx_escape.json.gz) | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
