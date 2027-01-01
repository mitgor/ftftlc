# Apple M4 Max performance cores · Q8 at 256 blocks

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 308,045 of 439,473 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.890% and the combined share was 99.965%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.2776 | 3.2978 | 7.0165 | 8.5760 | 9.3248 | 61.8% |
| Histogram | 3.9120 | 3.9130 | 4.6927 | 4.3185 | 4.4238 | 9.4% |
| FIR | 2.0991 | 2.0943 | 13.2616 | 2.6167 | 10.7849 | 19.8% |
| Heapsort | 12.8935 | 12.8588 | 13.9728 | 16.1725 | 16.5761 | 20.3% |
| Gzip | 55.8131 | 55.8352 | 165.0564 | 146.1787 | 134.9830 | 58.7% |
| Composite | 0.4216 | 0.4218 | 3.3146 | 1.1065 | 3.2419 | 61.9% |
| JSON scan | 3.3806 | 3.3805 | 12.0028 | 11.6408 | 13.9567 | 71.0% |
| Varints | 3.0609 | 3.0352 | 5.0369 | 3.5048 | 4.0505 | 12.7% |
| Lookup | 3.0934 | 3.0984 | 3.7214 | 3.5266 | 4.3147 | 12.3% |
| Fluid | 13.6922 | 13.6817 | 20.3642 | 17.2760 | 17.1013 | 19.9% |
| Q8 dot | 0.1270 | 0.1274 | 0.5873 | 0.1331 | 0.1328 | 4.4% |
| Sobel | 0.6429 | 0.6416 | 4.1686 | 3.9275 | 3.8480 | 83.3% |
| Block SAD | 0.1254 | 0.1257 | 0.1917 | 0.2876 | 0.1455 | 13.8% |
| NGINX hash | 1.7871 | 1.7674 | 4.4092 | 3.8257 | 4.1358 | 53.3% |
| NGINX escape | 1.1235 | 1.1221 | 4.7380 | 5.1292 | 5.4773 | 78.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.3% | 4.6% | 4.1% | 4.4% | 0.3% |
| Cycles | 4.2% | 4.4% | 3.9% | 4.2% | 0.3% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,573 | 8,577 | 18,213 | 22,318 | 24,241 |
| Histogram | 10,058 | 10,059 | 12,051 | 11,111 | 11,376 |
| FIR | 5,445 | 5,441 | 34,426 | 6,795 | 27,980 |
| Heapsort | 35,050 | 35,028 | 37,928 | 44,035 | 45,057 |
| Gzip | 196,531 | 196,672 | 581,443 | 515,000 | 475,862 |
| Composite | 1,420 | 1,421 | 11,181 | 3,729 | 10,916 |
| JSON scan | 12,436 | 12,514 | 44,458 | 42,937 | 51,530 |
| Varints | 11,148 | 11,127 | 18,590 | 12,856 | 14,795 |
| Lookup | 11,372 | 11,356 | 13,650 | 12,931 | 15,814 |
| Fluid | 40,776 | 40,788 | 60,863 | 51,544 | 51,054 |
| Q8 dot | 346 | 347 | 1,599 | 362 | 361 |
| Sobel | 1,780 | 1,780 | 11,530 | 10,889 | 10,665 |
| Block SAD | 359 | 359 | 548 | 823 | 416 |
| NGINX hash | 5,111 | 5,057 | 12,657 | 10,971 | 11,867 |
| NGINX escape | 3,180 | 3,178 | 13,394 | 14,554 | 15,541 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,657 | 67,660 | 92,638 | 145,880 | 147,934 |
| Histogram | 69,517 | 69,517 | 82,159 | 82,078 | 90,274 |
| FIR | 26,843 | 26,843 | 249,001 | 37,810 | 232,659 |
| Heapsort | 168,920 | 168,924 | 176,010 | 169,128 | 206,555 |
| Gzip | 654,144 | 654,138 | 1,542,086 | 1,767,718 | 1,660,822 |
| Composite | 9,275 | 9,275 | 67,626 | 18,988 | 67,619 |
| JSON scan | 51,692 | 51,693 | 184,098 | 247,260 | 211,944 |
| Varints | 54,435 | 54,436 | 102,574 | 103,683 | 107,879 |
| Lookup | 54,840 | 54,841 | 66,991 | 64,774 | 73,673 |
| Fluid | 310,002 | 310,007 | 415,295 | 341,193 | 337,038 |
| Q8 dot | 1,274 | 1,274 | 10,003 | 2,831 | 2,835 |
| Sobel | 10,514 | 10,514 | 100,755 | 100,780 | 92,692 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,114 | 2,005 |
| NGINX hash | 42,672 | 42,670 | 68,085 | 73,533 | 77,626 |
| NGINX escape | 17,672 | 17,671 | 123,554 | 98,970 | 131,457 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.26 | 1.40 | 1.55 | 1.33 | 1.02 |
| Histogram | 0.42 | 0.67 | 0.51 | 0.42 | 0.51 |
| FIR | 0.85 | 0.81 | 0.66 | 0.66 | 0.80 |
| Heapsort | 0.59 | 0.67 | 0.35 | 0.47 | 0.46 |
| Gzip | 3.39 | 3.37 | 3.47 | 3.37 | 3.55 |
| Composite | 1.28 | 1.24 | 1.05 | 1.30 | 1.28 |
| JSON scan | 1.10 | 0.77 | 1.21 | 1.18 | 0.92 |
| Varints | 1.66 | 2.19 | 1.55 | 1.32 | 1.81 |
| Lookup | 0.30 | 0.82 | 0.51 | 0.46 | 0.74 |
| Fluid | 6.04 | 6.26 | 6.53 | 6.19 | 6.10 |
| Q8 dot | 1.71 | 1.48 | 1.53 | 1.43 | 1.79 |
| Sobel | 0.84 | 0.52 | 0.64 | 0.65 | 0.68 |
| Block SAD | 0.38 | 0.36 | 0.77 | 0.37 | 0.42 |
| NGINX hash | 1.10 | 0.45 | 0.54 | 0.57 | 0.64 |
| NGINX escape | 0.74 | 0.61 | 0.46 | 0.34 | 0.41 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.945 | 99.942 | 99.949 | 99.945 | 99.943 |
| Histogram | 99.945 | 99.946 | 99.947 | 99.937 | 99.941 |
| FIR | 99.953 | 99.953 | 99.957 | 99.955 | 99.963 |
| Heapsort | 99.961 | 99.963 | 99.964 | 99.963 | 99.960 |
| Gzip | 99.991 | 99.992 | 99.991 | 99.993 | 99.994 |
| Composite | 99.998 | 99.997 | 99.997 | 99.997 | 99.997 |
| JSON scan | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Varints | 99.996 | 99.994 | 99.994 | 99.995 | 99.994 |
| Lookup | 99.999 | 99.999 | 99.999 | 100.000 | 99.999 |
| Fluid | 99.961 | 99.959 | 99.961 | 99.956 | 99.962 |
| Q8 dot | 99.943 | 99.946 | 99.947 | 99.940 | 99.938 |
| Sobel | 99.955 | 99.951 | 99.950 | 99.947 | 99.944 |
| Block SAD | 99.951 | 99.953 | 99.946 | 99.950 | 99.947 |
| NGINX hash | 99.950 | 99.949 | 99.951 | 99.935 | 99.940 |
| NGINX escape | 99.938 | 99.938 | 99.935 | 99.942 | 99.942 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 94.2 | 94.1 | 95.3 | 93.9 | 94.8 |
| Histogram | 91.4 | 91.9 | 91.4 | 92.1 | 92.4 |
| FIR | 97.6 | 97.8 | 97.6 | 97.6 | 97.7 |
| Heapsort | 98.5 | 98.5 | 98.5 | 98.6 | 98.3 |
| Gzip | 98.0 | 98.0 | 98.2 | 98.1 | 98.3 |
| Composite | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| JSON scan | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Varints | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Lookup | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Fluid | 74.7 | 75.7 | 75.3 | 77.3 | 75.9 |
| Q8 dot | 97.2 | 97.1 | 97.1 | 97.2 | 97.2 |
| Sobel | 60.8 | 57.1 | 59.5 | 59.5 | 60.2 |
| Block SAD | 60.4 | 57.2 | 58.8 | 59.0 | 58.6 |
| NGINX hash | 55.2 | 57.3 | 58.0 | 52.4 | 55.7 |
| NGINX escape | 52.6 | 54.5 | 53.1 | 54.3 | 50.8 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 105.13 | 104.01 | 491.00 | 112.52 | 110.50 |
| 2 | 120.61 | 121.29 | 562.76 | 127.01 | 126.04 |
| 3 | 129.45 | 129.05 | 593.79 | 134.83 | 135.13 |
| 4 | 126.01 | 126.27 | 582.01 | 131.70 | 131.45 |
| 5 | 125.59 | 126.61 | 583.88 | 132.47 | 131.78 |
| 6 | 125.10 | 125.29 | 575.79 | 131.02 | 130.38 |
| 7 | 130.52 | 130.49 | 602.95 | 136.13 | 135.68 |
| 8 | 132.17 | 132.95 | 612.70 | 139.09 | 138.83 |
| 9 | 127.93 | 128.57 | 592.16 | 134.15 | 133.92 |
| 10 | 128.06 | 128.18 | 590.74 | 133.77 | 133.77 |
| P-core median | 126.97 | 127.40 | 587.31 | 133.12 | 132.78 |
| Median including migrations | 128.00 | 128.54 | 591.73 | 134.49 | 133.78 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 122.85 | 348.88 | 0.67 | 98.447 |
| Prior FTFTLC | 123.45 | 349.88 | 0.63 | 98.317 |
| FTLC | 565.90 | 1612.95 | 0.55 | 98.520 |
| Clang | 129.09 | 366.24 | 0.70 | 98.961 |
| GCC | 128.45 | 364.41 | 0.54 | 98.660 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.06 | 1.05 | 1.41 | 1.40 | 3.02 | 3.02 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.41 | 1.41 | 1.77 | 1.76 | 4.02 | 4.02 | 30.02 | 30.02 |
| [3](q8_3.json.gz) | 1.94 | 1.94 | 2.12 | 2.12 | 5.53 | 5.53 | 42.02 | 42.02 |
| [31](q8_31.json.gz) | 15.03 | 15.03 | 15.26 | 15.37 | 42.79 | 42.79 | 188.17 | 188.17 |
| [255](q8_255.json.gz) | 121.97 | 122.10 | 127.60 | 127.53 | 345.47 | 346.16 | 1281.24 | 1281.21 |
| [256](q8_256.json.gz) | 121.23 | 121.62 | 126.76 | 126.39 | 346.21 | 347.14 | 1274.18 | 1274.21 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.32 | 2.32 | 2.49 | 2.50 | 6.53 | 6.53 | 49.02 | 49.02 |
| [8](q8_8.json.gz) | 4.15 | 4.15 | 4.23 | 4.37 | 11.43 | 11.44 | 71.05 | 71.04 |
| [12](q8_12.json.gz) | 6.29 | 6.29 | 6.59 | 6.59 | 17.33 | 17.32 | 101.06 | 101.06 |
| [15](q8_15.json.gz) | 7.46 | 7.46 | 7.61 | 7.67 | 21.15 | 21.15 | 131.06 | 131.06 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the streamed remainder. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before streamed remainder | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 3.824 | 3.822 | 3.821 | 3.921 | 3.991 |
| [8](generations/q8_8.json.gz) | Cycles | 11.407 | 11.404 | 11.403 | 11.673 | 11.916 |
| [31](generations/q8_31.json.gz) | CPU ns | 13.110 | 13.115 | 13.238 | 13.295 | 13.410 |
| [31](generations/q8_31.json.gz) | Cycles | 42.639 | 42.636 | 43.034 | 43.240 | 43.608 |
| [256](generations/q8_256.json.gz) | CPU ns | 104.028 | 104.338 | 104.301 | 108.733 | 108.554 |
| [256](generations/q8_256.json.gz) | Cycles | 345.089 | 345.954 | 345.945 | 360.690 | 359.980 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 57.2 | 56.9 | 54.5 | 57.0 | 57.2 |
| [Histogram](histogram.json.gz) | 46.9 | 48.2 | 50.6 | 47.1 | 48.7 |
| [FIR](fir.json.gz) | 63.9 | 63.2 | 63.4 | 64.2 | 62.7 |
| [Heapsort](heapsort.json.gz) | 84.9 | 84.8 | 85.7 | 84.5 | 85.3 |
| [Gzip](gzip.json.gz) | 93.3 | 93.5 | 93.1 | 93.5 | 93.4 |
| [Composite](composite.json.gz) | 99.1 | 99.4 | 99.3 | 99.3 | 99.4 |
| [JSON scan](structural.json.gz) | 99.7 | 99.5 | 99.5 | 99.4 | 99.5 |
| [Varints](varints.json.gz) | 98.9 | 98.8 | 98.9 | 99.0 | 99.1 |
| [Lookup](lookup.json.gz) | 99.6 | 99.6 | 99.6 | 99.7 | 99.7 |
| [Fluid](fluid.json.gz) | 70.5 | 71.0 | 71.6 | 69.3 | 69.5 |
| [Q8 dot](q8.json.gz) | 79.0 | 78.8 | 78.4 | 81.3 | 80.0 |
| [Sobel](sobel.json.gz) | 59.0 | 60.3 | 61.0 | 59.6 | 58.5 |
| [Block SAD](sad.json.gz) | 55.3 | 53.8 | 57.0 | 54.6 | 55.6 |
| [NGINX hash](nginx_hash.json.gz) | 56.6 | 58.7 | 56.1 | 56.9 | 58.4 |
| [NGINX escape](nginx_escape.json.gz) | 59.3 | 59.0 | 60.2 | 57.9 | 57.8 |
