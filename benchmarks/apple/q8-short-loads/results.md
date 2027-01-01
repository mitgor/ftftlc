# Apple M4 Max performance cores · Q8 eight-block load order

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 316,933 of 554,015 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.906% and the combined share was 99.950%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.9132 | 2.9164 | 6.1556 | 7.5466 | 8.2029 | 61.4% |
| Histogram | 3.4391 | 3.4314 | 4.1176 | 3.7917 | 3.8850 | 9.3% |
| FIR | 1.8064 | 1.8096 | 11.4259 | 2.2568 | 9.3129 | 20.0% |
| Heapsort | 11.2170 | 11.2292 | 12.0470 | 13.9569 | 14.3602 | 19.6% |
| Gzip | 64.4555 | 64.3915 | 191.2720 | 168.8631 | 156.8799 | 58.9% |
| Composite | 0.4713 | 0.4716 | 3.6920 | 1.2371 | 3.6324 | 61.9% |
| JSON scan | 4.0756 | 4.1220 | 14.4834 | 14.1308 | 16.7700 | 71.2% |
| Varints | 3.6119 | 3.6359 | 6.2453 | 4.2884 | 4.9880 | 15.8% |
| Lookup | 3.4522 | 3.4530 | 4.6798 | 4.4308 | 5.4419 | 22.1% |
| Fluid | 14.3670 | 14.3481 | 21.3957 | 18.1064 | 17.9304 | 19.9% |
| Q8 dot | 0.1186 | 0.1183 | 0.5483 | 0.1239 | 0.1241 | 4.3% |
| Sobel | 0.6253 | 0.6270 | 4.0361 | 3.8067 | 3.7293 | 83.2% |
| Block SAD | 0.1228 | 0.1227 | 0.1880 | 0.2816 | 0.1421 | 13.6% |
| NGINX hash | 1.7384 | 1.7567 | 4.3177 | 3.7403 | 4.0494 | 53.5% |
| NGINX escape | 1.0890 | 1.0906 | 4.5906 | 4.9866 | 5.3014 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.5% | 4.3% | 4.7% | 4.5% | -0.2% |
| Cycles | 4.4% | 4.5% | 4.2% | 4.2% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,582 | 8,592 | 18,147 | 22,295 | 24,242 |
| Histogram | 10,089 | 10,090 | 12,081 | 11,135 | 11,400 |
| FIR | 5,461 | 5,461 | 34,522 | 6,821 | 28,060 |
| Heapsort | 35,541 | 35,504 | 38,151 | 44,228 | 45,570 |
| Gzip | 198,595 | 198,535 | 590,391 | 520,370 | 482,949 |
| Composite | 1,428 | 1,428 | 11,210 | 3,743 | 10,996 |
| JSON scan | 12,501 | 12,624 | 44,425 | 43,074 | 51,488 |
| Varints | 10,853 | 10,873 | 18,672 | 12,815 | 14,922 |
| Lookup | 10,077 | 10,092 | 13,693 | 12,966 | 15,885 |
| Fluid | 40,787 | 40,795 | 60,892 | 51,541 | 51,091 |
| Q8 dot | 346 | 347 | 1,601 | 363 | 362 |
| Sobel | 1,779 | 1,779 | 11,494 | 10,846 | 10,626 |
| Block SAD | 358 | 358 | 548 | 822 | 416 |
| NGINX hash | 5,084 | 5,128 | 12,645 | 10,934 | 11,854 |
| NGINX escape | 3,172 | 3,172 | 13,339 | 14,510 | 15,477 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,666 | 67,668 | 92,651 | 145,906 | 147,959 |
| Histogram | 69,528 | 69,530 | 82,178 | 82,094 | 90,289 |
| FIR | 26,853 | 26,851 | 249,060 | 37,821 | 232,707 |
| Heapsort | 168,975 | 168,982 | 176,072 | 169,187 | 206,624 |
| Gzip | 654,602 | 654,606 | 1,543,499 | 1,769,054 | 1,662,025 |
| Composite | 7,235 | 7,235 | 67,657 | 18,999 | 67,651 |
| JSON scan | 51,729 | 51,731 | 184,222 | 247,377 | 212,091 |
| Varints | 54,468 | 54,469 | 102,634 | 103,724 | 107,931 |
| Lookup | 51,377 | 51,376 | 67,030 | 64,808 | 73,718 |
| Fluid | 310,020 | 310,022 | 415,319 | 341,209 | 337,064 |
| Q8 dot | 1,274 | 1,274 | 10,004 | 2,832 | 2,836 |
| Sobel | 10,514 | 10,513 | 100,754 | 100,779 | 92,688 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,668 | 42,669 | 68,083 | 73,525 | 77,624 |
| NGINX escape | 17,668 | 17,668 | 123,536 | 98,957 | 131,443 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.40 | 0.56 | 0.35 | 0.43 | 0.51 |
| Histogram | 0.52 | 0.61 | 0.68 | 0.73 | 0.63 |
| FIR | 0.31 | 0.44 | 0.58 | 0.43 | 0.46 |
| Heapsort | 0.31 | 0.48 | 0.25 | 0.34 | 0.34 |
| Gzip | 0.84 | 0.92 | 0.76 | 0.98 | 0.46 |
| Composite | 0.64 | 0.32 | 0.69 | 0.45 | 0.57 |
| JSON scan | 0.57 | 0.61 | 0.84 | 0.32 | 0.60 |
| Varints | 0.45 | 0.83 | 0.75 | 0.55 | 0.60 |
| Lookup | 0.75 | 0.66 | 0.51 | 0.53 | 0.51 |
| Fluid | 0.66 | 0.53 | 0.70 | 0.50 | 0.41 |
| Q8 dot | 0.50 | 0.31 | 0.26 | 0.52 | 0.38 |
| Sobel | 0.78 | 0.67 | 0.68 | 0.60 | 0.37 |
| Block SAD | 0.50 | 0.53 | 0.28 | 0.40 | 0.56 |
| NGINX hash | 0.51 | 0.54 | 0.39 | 0.39 | 0.53 |
| NGINX escape | 0.89 | 0.95 | 1.24 | 0.68 | 0.85 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.949 | 99.945 | 99.953 | 99.944 | 99.947 |
| Histogram | 99.945 | 99.943 | 99.942 | 99.935 | 99.942 |
| FIR | 99.945 | 99.943 | 99.941 | 99.944 | 99.949 |
| Heapsort | 99.948 | 99.947 | 99.950 | 99.950 | 99.948 |
| Gzip | 99.954 | 99.953 | 99.955 | 99.953 | 99.951 |
| Composite | 99.952 | 99.953 | 99.946 | 99.958 | 99.947 |
| JSON scan | 99.952 | 99.957 | 99.956 | 99.963 | 99.967 |
| Varints | 99.946 | 99.951 | 99.960 | 99.950 | 99.939 |
| Lookup | 99.953 | 99.954 | 99.947 | 99.942 | 99.947 |
| Fluid | 99.945 | 99.942 | 99.951 | 99.950 | 99.947 |
| Q8 dot | 99.949 | 99.944 | 99.955 | 99.933 | 99.945 |
| Sobel | 99.955 | 99.959 | 99.948 | 99.949 | 99.956 |
| Block SAD | 99.964 | 99.961 | 99.958 | 99.965 | 99.957 |
| NGINX hash | 99.958 | 99.957 | 99.962 | 99.947 | 99.949 |
| NGINX escape | 99.954 | 99.953 | 99.952 | 99.945 | 99.949 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 56.9 | 56.6 | 55.8 | 56.8 | 58.5 |
| Histogram | 57.7 | 58.7 | 61.3 | 55.2 | 57.3 |
| FIR | 54.0 | 57.0 | 57.0 | 57.1 | 56.4 |
| Heapsort | 55.9 | 62.1 | 57.0 | 57.2 | 56.6 |
| Gzip | 59.4 | 59.9 | 60.8 | 58.5 | 61.1 |
| Composite | 57.5 | 54.8 | 56.3 | 57.0 | 54.8 |
| JSON scan | 58.7 | 55.8 | 56.4 | 58.1 | 57.7 |
| Varints | 55.7 | 59.2 | 58.2 | 57.7 | 57.2 |
| Lookup | 56.5 | 60.2 | 59.1 | 56.3 | 57.2 |
| Fluid | 58.5 | 58.2 | 55.9 | 57.4 | 59.0 |
| Q8 dot | 57.9 | 54.3 | 54.3 | 51.8 | 53.0 |
| Sobel | 65.0 | 63.3 | 61.8 | 62.7 | 66.0 |
| Block SAD | 65.3 | 65.9 | 65.7 | 65.8 | 66.2 |
| NGINX hash | 67.3 | 67.8 | 68.0 | 63.8 | 67.9 |
| NGINX escape | 75.8 | 75.0 | 74.0 | 75.3 | 75.9 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 118.51 | 118.24 | 547.29 | 124.08 | 124.09 |
| 2 | 119.16 | 119.54 | 549.36 | 124.85 | 124.62 |
| 3 | 118.06 | 117.95 | 545.04 | 123.28 | 123.33 |
| 4 | 119.94 | 119.80 | 553.02 | 124.58 | 124.52 |
| 5 | 119.29 | 120.23 | 549.99 | 124.70 | 125.09 |
| 6 | 118.67 | 118.17 | 549.53 | 123.60 | 124.15 |
| 7 | 117.71 | 117.82 | 542.72 | 123.68 | 123.38 |
| 8 | 117.26 | 118.37 | 543.95 | 123.12 | 122.74 |
| 9 | 118.81 | 118.69 | 549.47 | 124.07 | 124.24 |
| 10 | 117.97 | 118.31 | 547.10 | 123.18 | 123.68 |
| P-core median | 118.59 | 118.34 | 548.32 | 123.88 | 124.12 |
| Median including migrations | 126.82 | 127.25 | 583.96 | 136.65 | 134.88 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 125.03 | 351.89 | 1.13 | 96.673 |
| Prior FTFTLC | 124.65 | 352.33 | 0.52 | 96.632 |
| FTLC | 578.23 | 1627.19 | 0.96 | 96.700 |
| Clang | 131.81 | 371.75 | 1.20 | 97.893 |
| GCC | 130.67 | 368.25 | 0.84 | 97.411 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.03 | 1.03 | 1.37 | 1.37 | 3.01 | 3.01 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.34 | 1.34 | 1.67 | 1.67 | 4.01 | 4.01 | 30.01 | 30.01 |
| [3](q8_3.json.gz) | 1.76 | 1.77 | 1.93 | 1.93 | 5.51 | 5.52 | 42.01 | 42.01 |
| [31](q8_31.json.gz) | 12.32 | 12.33 | 12.57 | 12.67 | 42.38 | 42.42 | 185.05 | 185.06 |
| [255](q8_255.json.gz) | 98.85 | 98.98 | 103.43 | 103.22 | 343.91 | 344.05 | 1277.42 | 1277.43 |
| [256](q8_256.json.gz) | 100.26 | 100.53 | 105.15 | 104.66 | 345.18 | 345.07 | 1273.61 | 1273.57 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 1.98 | 1.98 | 2.14 | 2.14 | 6.52 | 6.52 | 49.01 | 49.01 |
| [8](q8_8.json.gz) | 3.27 | 3.30 | 3.42 | 3.54 | 11.29 | 11.38 | 69.03 | 66.03 |
| [12](q8_12.json.gz) | 4.76 | 4.78 | 5.02 | 5.03 | 17.17 | 17.23 | 98.04 | 95.04 |
| [15](q8_15.json.gz) | 5.84 | 5.81 | 5.95 | 5.98 | 21.17 | 21.16 | 128.05 | 125.05 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the short streams. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before short streams | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 3.527 | 3.552 | 3.572 | 3.642 | 3.728 |
| [8](generations/q8_8.json.gz) | Cycles | 11.256 | 11.348 | 11.402 | 11.626 | 11.912 |
| [31](generations/q8_31.json.gz) | CPU ns | 14.414 | 14.421 | 14.503 | 14.713 | 14.848 |
| [31](generations/q8_31.json.gz) | Cycles | 42.387 | 42.384 | 42.644 | 43.274 | 43.666 |
| [256](generations/q8_256.json.gz) | CPU ns | 104.157 | 104.161 | 104.183 | 108.974 | 108.769 |
| [256](generations/q8_256.json.gz) | Cycles | 344.930 | 344.915 | 344.949 | 360.857 | 360.021 |

## Rotating worker order

Four [additional rounds](pairs/run.json) rotate submission order. Each round has ten synchronized samples per worker. The combined rows use all 40 sample averages for each length and compiler.

| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---:|---|---|---:|---:|---:|---:|
| [8](pairs/q8_8_0.json.gz) | ftftlc | CPU ns | 3.7349 | 3.7640 | 3.8815 | 3.9984 |
| [8](pairs/q8_8_0.json.gz) | ftftlc | Cycles | 11.2539 | 11.3445 | 11.6635 | 11.8688 |
| [8](pairs/q8_8_1.json.gz) | previous | CPU ns | 3.2012 | 3.2268 | 3.3051 | 3.3946 |
| [8](pairs/q8_8_1.json.gz) | previous | Cycles | 11.2501 | 11.3359 | 11.6090 | 11.8779 |
| [8](pairs/q8_8_2.json.gz) | clang | CPU ns | 3.3075 | 3.3313 | 3.3958 | 3.4858 |
| [8](pairs/q8_8_2.json.gz) | clang | Cycles | 11.2546 | 11.3414 | 11.5547 | 11.8779 |
| [8](pairs/q8_8_3.json.gz) | gcc | CPU ns | 3.5341 | 3.5617 | 3.6988 | 3.7393 |
| [8](pairs/q8_8_3.json.gz) | gcc | Cycles | 11.2454 | 11.3371 | 11.6772 | 11.9361 |
| 8 | All orders | CPU ns | 3.4778 | 3.5072 | 3.6077 | 3.6918 |
| 8 | All orders | Cycles | 11.2511 | 11.3384 | 11.6235 | 11.8926 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | CPU ns | 13.2450 | 13.2458 | 13.5380 | 13.6539 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | Cycles | 42.2836 | 42.2837 | 43.2028 | 43.5739 |
| [31](pairs/q8_31_1.json.gz) | previous | CPU ns | 13.3979 | 13.3942 | 13.6672 | 13.7864 |
| [31](pairs/q8_31_1.json.gz) | previous | Cycles | 42.3731 | 42.3649 | 43.2218 | 43.6032 |
| [31](pairs/q8_31_2.json.gz) | clang | CPU ns | 14.1229 | 14.1538 | 14.4203 | 14.5404 |
| [31](pairs/q8_31_2.json.gz) | clang | Cycles | 42.3011 | 42.3702 | 43.2143 | 43.5929 |
| [31](pairs/q8_31_3.json.gz) | gcc | CPU ns | 13.3486 | 13.3375 | 13.6216 | 13.7498 |
| [31](pairs/q8_31_3.json.gz) | gcc | Cycles | 42.3049 | 42.3014 | 43.1995 | 43.5879 |
| 31 | All orders | CPU ns | 13.4310 | 13.4296 | 13.7081 | 13.8265 |
| 31 | All orders | Cycles | 42.3021 | 42.3255 | 43.2090 | 43.5898 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 57.9 | 57.8 | 56.5 | 56.0 | 58.1 |
| [Histogram](histogram.json.gz) | 60.2 | 58.0 | 59.4 | 60.2 | 61.6 |
| [FIR](fir.json.gz) | 53.6 | 56.3 | 56.9 | 56.1 | 53.5 |
| [Heapsort](heapsort.json.gz) | 59.1 | 59.0 | 59.1 | 57.8 | 59.3 |
| [Gzip](gzip.json.gz) | 56.1 | 57.2 | 55.1 | 54.7 | 56.3 |
| [Composite](composite.json.gz) | 56.0 | 54.9 | 58.9 | 54.4 | 58.8 |
| [JSON scan](structural.json.gz) | 56.9 | 57.6 | 55.9 | 55.3 | 54.1 |
| [Varints](varints.json.gz) | 54.8 | 54.8 | 55.0 | 55.8 | 57.3 |
| [Lookup](lookup.json.gz) | 56.5 | 58.0 | 56.8 | 57.6 | 57.1 |
| [Fluid](fluid.json.gz) | 62.7 | 60.8 | 61.7 | 61.3 | 60.7 |
| [Q8 dot](q8.json.gz) | 52.7 | 51.2 | 53.6 | 53.5 | 53.0 |
| [Sobel](sobel.json.gz) | 57.8 | 57.6 | 58.2 | 56.7 | 58.3 |
| [Block SAD](sad.json.gz) | 61.7 | 60.6 | 60.6 | 58.9 | 60.1 |
| [NGINX hash](nginx_hash.json.gz) | 58.7 | 57.6 | 57.7 | 57.4 | 58.1 |
| [NGINX escape](nginx_escape.json.gz) | 57.3 | 58.1 | 59.9 | 54.0 | 55.2 |
