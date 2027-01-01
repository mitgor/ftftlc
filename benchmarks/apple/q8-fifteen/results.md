# Apple M4 Max performance cores · Q8 standalone 15-block inputs

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 303,136 of 361,990 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.899% and the combined share was 99.986%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.2028 | 2.2102 | 4.7188 | 5.7103 | 6.2243 | 61.4% |
| Histogram | 2.6038 | 2.6035 | 3.1200 | 2.8779 | 2.9509 | 9.5% |
| FIR | 1.5820 | 1.5883 | 10.2732 | 1.9814 | 8.2229 | 20.2% |
| Heapsort | 10.1528 | 10.0957 | 10.8318 | 12.5422 | 12.9377 | 19.1% |
| Gzip | 50.8694 | 50.7310 | 149.3111 | 133.0071 | 121.9775 | 58.3% |
| Composite | 0.3873 | 0.3868 | 3.0862 | 1.0101 | 3.0167 | 61.7% |
| JSON scan | 3.3060 | 3.2998 | 11.6805 | 11.3057 | 13.4832 | 70.8% |
| Varints | 3.1553 | 3.2076 | 5.2714 | 3.6547 | 4.1736 | 13.7% |
| Lookup | 2.5029 | 2.5317 | 3.6429 | 3.4486 | 4.2154 | 27.4% |
| Fluid | 12.2900 | 12.3061 | 18.2773 | 15.5031 | 15.3641 | 20.0% |
| Q8 dot | 0.0890 | 0.0893 | 0.4099 | 0.0945 | 0.0933 | 4.6% |
| Sobel | 0.5945 | 0.5910 | 3.8164 | 3.6226 | 3.5275 | 83.1% |
| Block SAD | 0.1134 | 0.1134 | 0.1734 | 0.2603 | 0.1312 | 13.6% |
| NGINX hash | 1.6963 | 1.7050 | 4.2585 | 3.7008 | 3.9811 | 54.2% |
| NGINX escape | 1.1041 | 1.1038 | 4.6497 | 5.0333 | 5.3800 | 78.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 5.5% | 5.9% | 4.3% | 4.6% | 0.4% |
| Cycles | 4.7% | 4.7% | 4.2% | 4.2% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,523 | 8,560 | 18,326 | 22,159 | 24,150 |
| Histogram | 10,067 | 10,067 | 12,062 | 11,122 | 11,394 |
| FIR | 5,436 | 5,439 | 34,553 | 6,774 | 27,992 |
| Heapsort | 35,451 | 35,378 | 37,932 | 44,007 | 45,262 |
| Gzip | 196,293 | 196,321 | 579,427 | 514,063 | 473,808 |
| Composite | 1,420 | 1,420 | 11,229 | 3,732 | 10,942 |
| JSON scan | 12,520 | 12,521 | 44,388 | 42,885 | 51,242 |
| Varints | 11,304 | 11,443 | 18,626 | 12,840 | 14,709 |
| Lookup | 9,373 | 9,452 | 13,689 | 12,965 | 15,853 |
| Fluid | 40,672 | 40,680 | 60,705 | 51,403 | 50,925 |
| Q8 dot | 345 | 345 | 1,597 | 362 | 361 |
| Sobel | 1,775 | 1,775 | 11,313 | 10,627 | 10,433 |
| Block SAD | 357 | 357 | 546 | 820 | 413 |
| NGINX hash | 5,036 | 5,071 | 12,657 | 10,971 | 11,854 |
| NGINX escape | 3,178 | 3,178 | 13,369 | 14,523 | 15,506 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,643 | 67,642 | 92,603 | 145,837 | 147,888 |
| Histogram | 69,508 | 69,508 | 82,152 | 82,067 | 90,264 |
| FIR | 26,836 | 26,836 | 248,956 | 37,800 | 232,624 |
| Heapsort | 168,883 | 168,882 | 175,975 | 169,083 | 206,501 |
| Gzip | 654,065 | 654,062 | 1,541,848 | 1,767,544 | 1,660,648 |
| Composite | 6,338 | 6,338 | 67,623 | 18,988 | 67,616 |
| JSON scan | 51,693 | 51,693 | 184,099 | 247,260 | 211,945 |
| Varints | 54,436 | 54,437 | 102,576 | 103,684 | 107,881 |
| Lookup | 49,243 | 49,243 | 66,990 | 64,774 | 73,673 |
| Fluid | 309,935 | 309,935 | 415,194 | 341,102 | 336,957 |
| Q8 dot | 1,273 | 1,273 | 10,000 | 2,830 | 2,834 |
| Sobel | 10,510 | 10,510 | 100,730 | 100,753 | 92,665 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,668 | 42,669 | 68,080 | 73,527 | 77,624 |
| NGINX escape | 17,670 | 17,671 | 123,547 | 98,969 | 131,454 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.61 | 0.57 | 0.40 | 0.34 | 0.44 |
| Histogram | 0.91 | 0.84 | 0.91 | 0.99 | 1.15 |
| FIR | 1.97 | 1.57 | 1.65 | 1.94 | 1.88 |
| Heapsort | 1.32 | 1.15 | 1.38 | 1.34 | 1.64 |
| Gzip | 1.05 | 1.17 | 0.52 | 0.90 | 0.85 |
| Composite | 0.95 | 1.08 | 0.86 | 0.54 | 0.52 |
| JSON scan | 0.60 | 0.70 | 0.60 | 0.73 | 0.70 |
| Varints | 2.26 | 2.20 | 1.53 | 1.86 | 1.60 |
| Lookup | 0.94 | 1.66 | 1.57 | 1.42 | 1.45 |
| Fluid | 3.65 | 3.54 | 3.49 | 3.71 | 3.69 |
| Q8 dot | 0.43 | 0.34 | 0.26 | 0.53 | 0.71 |
| Sobel | 0.51 | 1.72 | 1.83 | 1.76 | 1.67 |
| Block SAD | 2.78 | 2.79 | 2.69 | 2.78 | 2.74 |
| NGINX hash | 1.29 | 1.52 | 1.34 | 1.21 | 1.43 |
| NGINX escape | 0.63 | 0.49 | 0.79 | 0.62 | 0.64 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.998 | 99.999 | 99.999 | 99.999 | 99.999 |
| Histogram | 99.979 | 99.978 | 99.979 | 99.978 | 99.980 |
| FIR | 99.991 | 99.991 | 99.991 | 99.991 | 99.992 |
| Heapsort | 99.993 | 99.994 | 99.993 | 99.993 | 99.995 |
| Gzip | 99.996 | 99.996 | 99.996 | 99.997 | 99.997 |
| Composite | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| JSON scan | 99.997 | 99.997 | 99.997 | 99.997 | 99.996 |
| Varints | 99.997 | 99.997 | 99.997 | 99.997 | 99.998 |
| Lookup | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Fluid | 99.976 | 99.977 | 99.975 | 99.975 | 99.978 |
| Q8 dot | 99.999 | 100.000 | 100.000 | 99.999 | 99.999 |
| Sobel | 99.994 | 99.993 | 99.994 | 99.993 | 99.993 |
| Block SAD | 99.992 | 99.990 | 99.990 | 99.989 | 99.991 |
| NGINX hash | 99.953 | 99.944 | 99.958 | 99.944 | 99.948 |
| NGINX escape | 99.946 | 99.946 | 99.942 | 99.949 | 99.947 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Histogram | 97.2 | 96.3 | 96.8 | 96.5 | 97.1 |
| FIR | 99.4 | 99.4 | 99.5 | 99.4 | 99.5 |
| Heapsort | 99.5 | 99.6 | 99.5 | 99.6 | 99.5 |
| Gzip | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Composite | 99.4 | 99.2 | 99.3 | 99.4 | 99.2 |
| JSON scan | 99.1 | 99.1 | 98.8 | 99.1 | 99.3 |
| Varints | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Lookup | 98.9 | 99.1 | 98.9 | 99.2 | 98.9 |
| Fluid | 99.3 | 99.3 | 99.3 | 99.2 | 99.3 |
| Q8 dot | 99.3 | 99.3 | 99.3 | 99.4 | 99.3 |
| Sobel | 99.0 | 99.0 | 98.7 | 98.9 | 98.8 |
| Block SAD | 99.5 | 99.5 | 99.5 | 99.6 | 99.5 |
| NGINX hash | 68.6 | 70.2 | 71.7 | 66.5 | 69.4 |
| NGINX escape | 53.7 | 53.9 | 54.8 | 53.4 | 55.8 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 88.39 | 88.33 | 408.15 | 92.36 | 92.27 |
| 2 | 89.02 | 88.96 | 411.33 | 93.42 | 92.45 |
| 3 | 88.93 | 88.58 | 409.52 | 93.55 | 92.21 |
| 4 | 88.52 | 89.05 | 409.83 | 93.45 | 92.86 |
| 5 | 88.94 | 89.39 | 412.98 | 94.33 | 93.80 |
| 6 | 90.12 | 89.22 | 410.03 | 95.03 | 93.94 |
| 7 | 88.67 | 89.75 | 409.52 | 95.05 | 93.22 |
| 8 | 89.94 | 89.46 | 415.99 | 94.76 | 93.99 |
| 9 | 89.13 | 89.39 | 409.23 | 94.87 | 93.99 |
| 10 | 89.71 | 90.27 | 411.40 | 94.94 | 93.37 |
| P-core median | 88.98 | 89.30 | 409.93 | 94.54 | 93.30 |
| Median including migrations | 89.00 | 89.30 | 409.93 | 94.62 | 93.30 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 140.72 | 348.09 | 1.25 | 98.073 |
| Prior FTFTLC | 140.16 | 347.32 | 1.16 | 98.383 |
| FTLC | 648.48 | 1605.90 | 1.16 | 98.336 |
| Clang | 147.21 | 364.57 | 0.93 | 99.041 |
| GCC | 146.60 | 362.20 | 1.17 | 98.673 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.11 | 1.12 | 1.49 | 1.49 | 3.01 | 3.01 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.47 | 1.47 | 1.84 | 1.84 | 4.01 | 4.01 | 30.01 | 30.01 |
| [3](q8_3.json.gz) | 2.06 | 2.06 | 2.24 | 2.24 | 5.52 | 5.51 | 42.01 | 42.01 |
| [31](q8_31.json.gz) | 16.80 | 16.80 | 17.17 | 17.32 | 42.33 | 42.37 | 185.09 | 185.09 |
| [255](q8_255.json.gz) | 138.99 | 139.00 | 144.90 | 144.86 | 344.15 | 344.26 | 1277.86 | 1277.83 |
| [256](q8_256.json.gz) | 133.85 | 133.98 | 139.97 | 139.61 | 345.40 | 345.38 | 1273.80 | 1273.78 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.34 | 2.49 | 2.70 | 2.70 | 6.12 | 6.53 | 51.02 | 49.02 |
| [8](q8_8.json.gz) | 4.02 | 4.02 | 4.14 | 4.25 | 11.27 | 11.26 | 71.03 | 69.03 |
| [12](q8_12.json.gz) | 6.15 | 6.16 | 6.41 | 6.50 | 17.15 | 17.16 | 100.05 | 98.05 |
| [15](q8_15.json.gz) | 7.62 | 7.70 | 7.84 | 7.94 | 20.87 | 21.12 | 103.07 | 128.07 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the eight-block load change. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before eight-block loads | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 4.469 | 4.480 | 4.510 | 4.644 | 4.776 |
| [8](generations/q8_8.json.gz) | Cycles | 11.321 | 11.328 | 11.389 | 11.703 | 12.061 |
| [15](generations/q8_15.json.gz) | CPU ns | 8.358 | 8.433 | 8.493 | 8.671 | 8.722 |
| [15](generations/q8_15.json.gz) | Cycles | 20.926 | 21.155 | 21.233 | 21.571 | 21.786 |
| [31](generations/q8_31.json.gz) | CPU ns | 16.749 | 16.859 | 16.836 | 17.241 | 17.362 |
| [31](generations/q8_31.json.gz) | Cycles | 42.459 | 42.724 | 42.617 | 43.425 | 43.783 |
| [256](generations/q8_256.json.gz) | CPU ns | 139.489 | 139.839 | 139.326 | 146.022 | 145.622 |
| [256](generations/q8_256.json.gz) | Cycles | 346.469 | 346.222 | 346.304 | 362.419 | 361.387 |

## Rotating worker order

Four [additional rounds](pairs/run.json) rotate submission order. Each round has ten synchronized samples per worker. The combined rows use all 40 sample averages for each length and compiler.

| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---:|---|---|---:|---:|---:|---:|
| [8](pairs/q8_8_0.json.gz) | ftftlc | CPU ns | 3.8974 | 3.8989 | 4.0205 | 4.1375 |
| [8](pairs/q8_8_0.json.gz) | ftftlc | Cycles | 11.3176 | 11.3184 | 11.6736 | 12.0184 |
| [8](pairs/q8_8_1.json.gz) | previous | CPU ns | 3.9027 | 3.8966 | 4.0349 | 4.1417 |
| [8](pairs/q8_8_1.json.gz) | previous | Cycles | 11.3264 | 11.3340 | 11.7228 | 12.0325 |
| [8](pairs/q8_8_2.json.gz) | clang | CPU ns | 3.9244 | 3.9146 | 4.0464 | 4.1695 |
| [8](pairs/q8_8_2.json.gz) | clang | Cycles | 11.3299 | 11.3345 | 11.7471 | 12.0632 |
| [8](pairs/q8_8_3.json.gz) | gcc | CPU ns | 4.1063 | 4.1061 | 4.2563 | 4.3956 |
| [8](pairs/q8_8_3.json.gz) | gcc | Cycles | 11.3256 | 11.3244 | 11.7633 | 12.0851 |
| 8 | All orders | CPU ns | 3.9103 | 3.9120 | 4.0432 | 4.1612 |
| 8 | All orders | Cycles | 11.3247 | 11.3297 | 11.7200 | 12.0543 |
| [15](pairs/q8_15_0.json.gz) | ftftlc | CPU ns | 7.2632 | 7.3466 | 7.4939 | 7.5634 |
| [15](pairs/q8_15_0.json.gz) | ftftlc | Cycles | 20.9264 | 21.1560 | 21.6017 | 21.8402 |
| [15](pairs/q8_15_1.json.gz) | previous | CPU ns | 7.2245 | 7.2960 | 7.4552 | 7.5663 |
| [15](pairs/q8_15_1.json.gz) | previous | Cycles | 20.9377 | 21.1415 | 21.5083 | 21.8528 |
| [15](pairs/q8_15_2.json.gz) | clang | CPU ns | 7.1525 | 7.2318 | 7.3771 | 7.4619 |
| [15](pairs/q8_15_2.json.gz) | clang | Cycles | 20.9515 | 21.1478 | 21.5786 | 21.7888 |
| [15](pairs/q8_15_3.json.gz) | gcc | CPU ns | 7.7950 | 7.8797 | 8.0964 | 8.1453 |
| [15](pairs/q8_15_3.json.gz) | gcc | Cycles | 20.9493 | 21.1715 | 21.5781 | 21.8056 |
| 15 | All orders | CPU ns | 7.2460 | 7.3198 | 7.4794 | 7.5649 |
| 15 | All orders | Cycles | 20.9405 | 21.1514 | 21.5802 | 21.8252 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | CPU ns | 14.6847 | 14.7344 | 14.9638 | 15.0898 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | Cycles | 42.6152 | 42.8368 | 43.4313 | 43.7884 |
| [31](pairs/q8_31_1.json.gz) | previous | CPU ns | 14.6689 | 14.8237 | 15.0312 | 15.1132 |
| [31](pairs/q8_31_1.json.gz) | previous | Cycles | 42.5109 | 42.9637 | 43.3824 | 43.7543 |
| [31](pairs/q8_31_2.json.gz) | clang | CPU ns | 14.9855 | 15.0663 | 15.3175 | 15.4680 |
| [31](pairs/q8_31_2.json.gz) | clang | Cycles | 42.6162 | 42.9044 | 43.4747 | 43.8257 |
| [31](pairs/q8_31_3.json.gz) | gcc | CPU ns | 16.1974 | 16.2487 | 16.4845 | 16.6240 |
| [31](pairs/q8_31_3.json.gz) | gcc | Cycles | 42.6862 | 42.8819 | 43.4367 | 43.8058 |
| 31 | All orders | CPU ns | 14.7923 | 14.8668 | 15.1180 | 15.2453 |
| 31 | All orders | Cycles | 42.6117 | 42.8899 | 43.4236 | 43.7910 |

## Rejected four-block preload

The [earlier build](https://github.com/mitgor/ftftlc/commit/2036a655288d6eb19f28561a6e2fcae8e29004c7) loaded four A blocks before joining the shared code. Only this table uses that build as FTFTLC. Four [additional rounds](preload/run.json) rotate submission order. Each round has ten synchronized samples per worker. The combined rows use all 40 sample averages for each length and compiler.

| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---:|---|---|---:|---:|---:|---:|
| [8](preload/q8_8_0.json.gz) | ftftlc | CPU ns | 4.1090 | 4.1046 | 4.2490 | 4.3939 |
| [8](preload/q8_8_0.json.gz) | ftftlc | Cycles | 11.2763 | 11.2673 | 11.6337 | 12.0181 |
| [8](preload/q8_8_1.json.gz) | previous | CPU ns | 3.4246 | 3.4080 | 3.5520 | 3.5930 |
| [8](preload/q8_8_1.json.gz) | previous | Cycles | 11.2557 | 11.2595 | 11.6076 | 11.9336 |
| [8](preload/q8_8_2.json.gz) | clang | CPU ns | 3.1248 | 3.1505 | 3.3129 | 3.3537 |
| [8](preload/q8_8_2.json.gz) | clang | Cycles | 11.2999 | 11.2895 | 11.7146 | 12.0703 |
| [8](preload/q8_8_3.json.gz) | gcc | CPU ns | 3.0130 | 3.0116 | 3.1381 | 3.2037 |
| [8](preload/q8_8_3.json.gz) | gcc | Cycles | 11.2991 | 11.2842 | 11.6614 | 11.9488 |
| 8 | All orders | CPU ns | 3.2100 | 3.2350 | 3.3756 | 3.4273 |
| 8 | All orders | Cycles | 11.2845 | 11.2720 | 11.6559 | 11.9844 |
| [15](preload/q8_15_0.json.gz) | ftftlc | CPU ns | 7.0274 | 7.1366 | 7.2624 | 7.3306 |
| [15](preload/q8_15_0.json.gz) | ftftlc | Cycles | 20.7949 | 21.0970 | 21.4327 | 21.6649 |
| [15](preload/q8_15_1.json.gz) | previous | CPU ns | 5.8516 | 5.9159 | 6.2104 | 6.1771 |
| [15](preload/q8_15_1.json.gz) | previous | Cycles | 20.7808 | 21.1072 | 21.7221 | 21.7615 |
| [15](preload/q8_15_2.json.gz) | clang | CPU ns | 5.4945 | 5.6502 | 5.8336 | 5.8638 |
| [15](preload/q8_15_2.json.gz) | clang | Cycles | 20.8219 | 21.1614 | 21.6014 | 21.7613 |
| [15](preload/q8_15_3.json.gz) | gcc | CPU ns | 5.4497 | 5.5387 | 5.6571 | 5.7291 |
| [15](preload/q8_15_3.json.gz) | gcc | Cycles | 20.8177 | 21.1334 | 21.3567 | 21.7203 |
| 15 | All orders | CPU ns | 5.5947 | 5.7489 | 6.0499 | 6.0369 |
| 15 | All orders | Cycles | 20.8044 | 21.1251 | 21.4985 | 21.7346 |
| [31](preload/q8_31_0.json.gz) | ftftlc | CPU ns | 11.6548 | 11.5695 | 11.9952 | 12.0407 |
| [31](preload/q8_31_0.json.gz) | ftftlc | Cycles | 43.1833 | 42.4804 | 43.5513 | 43.9038 |
| [31](preload/q8_31_1.json.gz) | previous | CPU ns | 11.5616 | 11.5361 | 11.9938 | 12.0329 |
| [31](preload/q8_31_1.json.gz) | previous | Cycles | 43.2030 | 42.4375 | 43.3912 | 43.8003 |
| [31](preload/q8_31_2.json.gz) | clang | CPU ns | 11.2166 | 11.0816 | 11.5747 | 11.6096 |
| [31](preload/q8_31_2.json.gz) | clang | Cycles | 43.2448 | 42.4402 | 43.5273 | 43.8264 |
| [31](preload/q8_31_3.json.gz) | gcc | CPU ns | 11.1855 | 10.9953 | 11.3992 | 11.4220 |
| [31](preload/q8_31_3.json.gz) | gcc | Cycles | 43.2470 | 42.5089 | 43.5626 | 43.8754 |
| 31 | All orders | CPU ns | 11.4148 | 11.3338 | 11.8467 | 11.7402 |
| 31 | All orders | Cycles | 43.2320 | 42.4635 | 43.5308 | 43.8374 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.4 | 99.3 | 99.1 | 99.2 | 99.3 |
| [Histogram](histogram.json.gz) | 49.4 | 49.5 | 49.6 | 49.5 | 49.4 |
| [FIR](fir.json.gz) | 97.6 | 97.6 | 97.5 | 97.8 | 97.2 |
| [Heapsort](heapsort.json.gz) | 99.1 | 98.9 | 98.8 | 98.9 | 99.1 |
| [Gzip](gzip.json.gz) | 99.1 | 99.1 | 99.0 | 99.0 | 99.1 |
| [Composite](composite.json.gz) | 98.8 | 98.7 | 98.8 | 98.3 | 98.8 |
| [JSON scan](structural.json.gz) | 98.1 | 98.5 | 97.7 | 97.8 | 97.8 |
| [Varints](varints.json.gz) | 98.9 | 99.3 | 98.9 | 99.4 | 99.1 |
| [Lookup](lookup.json.gz) | 98.1 | 98.4 | 98.6 | 98.5 | 97.9 |
| [Fluid](fluid.json.gz) | 92.3 | 91.5 | 91.1 | 91.8 | 91.2 |
| [Q8 dot](q8.json.gz) | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| [Sobel](sobel.json.gz) | 96.8 | 97.0 | 97.5 | 97.9 | 97.6 |
| [Block SAD](sad.json.gz) | 98.3 | 97.9 | 98.3 | 98.0 | 97.9 |
| [NGINX hash](nginx_hash.json.gz) | 57.7 | 59.1 | 57.6 | 58.7 | 56.7 |
| [NGINX escape](nginx_escape.json.gz) | 55.7 | 54.9 | 55.0 | 53.3 | 53.1 |
