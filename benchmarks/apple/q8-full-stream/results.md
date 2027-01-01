# Apple M4 Max performance cores · Q8 carry across loop iterations

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 314,430 of 628,015 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.893% and the combined share was 99.936%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.5729 | 3.5736 | 7.5076 | 9.2542 | 10.0385 | 61.4% |
| Histogram | 4.1838 | 4.1853 | 5.0164 | 4.6156 | 4.7361 | 9.4% |
| FIR | 2.3013 | 2.2957 | 14.5482 | 2.8690 | 11.8479 | 19.8% |
| Heapsort | 14.4561 | 14.4189 | 15.4798 | 17.9759 | 18.4660 | 19.6% |
| Gzip | 69.2714 | 68.8433 | 204.0191 | 180.6017 | 168.1451 | 58.8% |
| Composite | 0.4952 | 0.4947 | 3.8777 | 1.2975 | 3.7983 | 61.8% |
| JSON scan | 4.8091 | 4.8365 | 17.1302 | 16.6948 | 19.7687 | 71.2% |
| Varints | 4.4797 | 4.5123 | 7.6599 | 5.2449 | 6.0864 | 14.6% |
| Lookup | 3.3162 | 3.2733 | 5.6986 | 5.3945 | 6.6395 | 38.5% |
| Fluid | 17.1294 | 17.1291 | 25.5592 | 21.6285 | 21.4833 | 20.3% |
| Q8 dot | 0.1507 | 0.1508 | 0.6985 | 0.1583 | 0.1577 | 4.4% |
| Sobel | 0.7969 | 0.7966 | 5.1082 | 4.8319 | 4.7096 | 83.1% |
| Block SAD | 0.1483 | 0.1480 | 0.2262 | 0.3397 | 0.1715 | 13.5% |
| NGINX hash | 2.0746 | 2.0707 | 5.0953 | 4.4062 | 4.7832 | 52.9% |
| NGINX escape | 1.3345 | 1.3323 | 5.6254 | 6.1348 | 6.5372 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.7% | 4.8% | 4.3% | 4.4% | 0.1% |
| Cycles | 4.4% | 4.6% | 4.2% | 4.3% | 0.1% |
| Instructions | 55.0% | 54.5% | 55.1% | 54.6% | -1.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,627 | 8,640 | 18,135 | 22,361 | 24,299 |
| Histogram | 10,116 | 10,116 | 12,101 | 11,154 | 11,423 |
| FIR | 5,467 | 5,469 | 34,563 | 6,827 | 28,086 |
| Heapsort | 35,584 | 35,613 | 38,229 | 44,305 | 45,745 |
| Gzip | 199,418 | 199,431 | 589,823 | 522,178 | 484,521 |
| Composite | 1,430 | 1,430 | 11,225 | 3,745 | 11,019 |
| JSON scan | 12,480 | 12,569 | 44,565 | 43,327 | 51,575 |
| Varints | 10,990 | 11,044 | 18,736 | 12,903 | 14,905 |
| Lookup | 7,944 | 7,921 | 13,754 | 13,022 | 15,979 |
| Fluid | 40,867 | 40,857 | 60,987 | 51,640 | 51,136 |
| Q8 dot | 346 | 347 | 1,602 | 363 | 362 |
| Sobel | 1,782 | 1,782 | 11,425 | 10,776 | 10,547 |
| Block SAD | 358 | 358 | 549 | 822 | 416 |
| NGINX hash | 5,134 | 5,131 | 12,619 | 10,902 | 11,841 |
| NGINX escape | 3,176 | 3,177 | 13,373 | 14,616 | 15,555 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,676 | 67,676 | 92,665 | 145,918 | 147,981 |
| Histogram | 69,540 | 69,542 | 82,192 | 82,106 | 90,302 |
| FIR | 26,855 | 26,856 | 249,088 | 37,827 | 232,726 |
| Heapsort | 169,003 | 169,011 | 176,102 | 169,229 | 206,669 |
| Gzip | 654,663 | 654,668 | 1,543,673 | 1,769,151 | 1,662,143 |
| Composite | 6,145 | 6,145 | 67,668 | 19,001 | 67,656 |
| JSON scan | 51,743 | 51,740 | 184,263 | 247,420 | 212,135 |
| Varints | 54,478 | 54,479 | 102,646 | 103,737 | 107,940 |
| Lookup | 42,281 | 42,276 | 67,058 | 64,837 | 73,750 |
| Fluid | 310,075 | 310,069 | 415,411 | 341,282 | 337,126 |
| Q8 dot | 1,288 | 1,275 | 10,006 | 2,832 | 2,836 |
| Sobel | 10,513 | 10,517 | 100,781 | 100,800 | 92,712 |
| Block SAD | 1,720 | 1,720 | 3,409 | 4,114 | 2,005 |
| NGINX hash | 42,668 | 42,668 | 68,079 | 73,525 | 77,621 |
| NGINX escape | 17,672 | 17,673 | 123,558 | 98,974 | 131,462 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.26 | 0.29 | 0.36 | 0.35 | 0.59 |
| Histogram | 0.33 | 0.39 | 0.41 | 0.28 | 0.33 |
| FIR | 1.03 | 1.03 | 0.97 | 0.72 | 0.96 |
| Heapsort | 1.31 | 2.18 | 1.58 | 1.60 | 1.91 |
| Gzip | 2.55 | 2.02 | 2.26 | 2.37 | 2.02 |
| Composite | 0.91 | 1.15 | 1.30 | 1.18 | 1.01 |
| JSON scan | 1.45 | 1.29 | 1.31 | 1.69 | 1.50 |
| Varints | 0.65 | 0.42 | 0.78 | 0.21 | 0.52 |
| Lookup | 0.93 | 1.17 | 0.70 | 0.83 | 0.61 |
| Fluid | 0.37 | 0.44 | 0.35 | 0.41 | 0.47 |
| Q8 dot | 0.74 | 1.00 | 0.83 | 0.66 | 0.90 |
| Sobel | 1.41 | 1.54 | 1.20 | 1.00 | 1.31 |
| Block SAD | 0.10 | 0.39 | 0.31 | 0.19 | 0.20 |
| NGINX hash | 0.50 | 0.46 | 0.43 | 0.38 | 0.42 |
| NGINX escape | 0.59 | 0.47 | 0.48 | 0.37 | 0.63 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.930 | 99.928 | 99.941 | 99.932 | 99.921 |
| Histogram | 99.930 | 99.931 | 99.930 | 99.918 | 99.919 |
| FIR | 99.930 | 99.935 | 99.931 | 99.932 | 99.936 |
| Heapsort | 99.929 | 99.928 | 99.932 | 99.939 | 99.929 |
| Gzip | 99.939 | 99.944 | 99.948 | 99.948 | 99.952 |
| Composite | 99.939 | 99.942 | 99.937 | 99.940 | 99.930 |
| JSON scan | 99.928 | 99.939 | 99.944 | 99.948 | 99.947 |
| Varints | 99.945 | 99.942 | 99.945 | 99.933 | 99.937 |
| Lookup | 99.952 | 99.949 | 99.946 | 99.943 | 99.950 |
| Fluid | 99.936 | 99.943 | 99.946 | 99.944 | 99.940 |
| Q8 dot | 99.940 | 99.942 | 99.946 | 99.926 | 99.940 |
| Sobel | 99.952 | 99.950 | 99.949 | 99.939 | 99.936 |
| Block SAD | 99.942 | 99.946 | 99.941 | 99.946 | 99.940 |
| NGINX hash | 99.934 | 99.932 | 99.933 | 99.919 | 99.926 |
| NGINX escape | 99.919 | 99.917 | 99.925 | 99.927 | 99.928 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 47.0 | 47.1 | 50.0 | 48.8 | 47.7 |
| Histogram | 47.1 | 46.8 | 45.4 | 45.1 | 46.2 |
| FIR | 49.2 | 48.8 | 46.3 | 45.5 | 47.5 |
| Heapsort | 48.3 | 46.6 | 50.8 | 50.3 | 43.6 |
| Gzip | 50.8 | 51.5 | 51.9 | 50.7 | 52.2 |
| Composite | 53.5 | 51.1 | 50.2 | 50.0 | 46.3 |
| JSON scan | 55.3 | 56.8 | 57.4 | 57.0 | 59.1 |
| Varints | 58.4 | 54.3 | 56.4 | 59.9 | 55.0 |
| Lookup | 55.1 | 55.2 | 53.7 | 54.5 | 54.4 |
| Fluid | 63.1 | 65.2 | 66.5 | 64.4 | 62.2 |
| Q8 dot | 56.2 | 57.1 | 58.1 | 54.5 | 54.5 |
| Sobel | 83.3 | 84.4 | 83.1 | 82.0 | 83.1 |
| Block SAD | 91.4 | 91.2 | 91.4 | 91.4 | 91.3 |
| NGINX hash | 97.7 | 97.7 | 97.6 | 97.5 | 97.6 |
| NGINX escape | 98.1 | 97.9 | 97.9 | 98.0 | 98.1 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 151.51 | 152.21 | 702.42 | 159.74 | 159.69 |
| 2 | 149.17 | 150.41 | 690.42 | 157.30 | 157.59 |
| 3 | 152.61 | 153.80 | 709.25 | 161.25 | 161.09 |
| 4 | 151.85 | 152.50 | 703.45 | 159.39 | 158.69 |
| 5 | 151.06 | 150.42 | 695.65 | 158.16 | 157.51 |
| 6 | 150.17 | 151.27 | 701.27 | 158.37 | 157.73 |
| 7 | 147.93 | 148.08 | 683.45 | 155.36 | 154.42 |
| 8 | 151.75 | 152.74 | 705.05 | 158.91 | 159.46 |
| 9 | 150.29 | 150.43 | 694.11 | 157.44 | 156.99 |
| 10 | 148.10 | 148.47 | 683.89 | 155.61 | 154.19 |
| P-core median | 150.68 | 150.85 | 698.46 | 158.26 | 157.66 |
| Median including migrations | 160.39 | 160.82 | 738.13 | 175.65 | 170.05 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 119.26 | 348.16 | 0.18 | 98.451 |
| Prior FTFTLC | 119.67 | 348.48 | 0.33 | 98.298 |
| FTLC | 553.35 | 1609.81 | 0.32 | 98.312 |
| Clang | 125.85 | 366.49 | 0.37 | 98.911 |
| GCC | 125.38 | 364.85 | 0.56 | 98.537 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 1.00 | 1.01 | 1.34 | 1.34 | 3.02 | 3.02 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.35 | 1.35 | 1.68 | 1.68 | 4.02 | 4.02 | 30.01 | 30.01 |
| [3](q8_3.json.gz) | 1.76 | 1.87 | 2.04 | 2.04 | 5.21 | 5.53 | 42.02 | 42.02 |
| [31](q8_31.json.gz) | 14.35 | 14.46 | 14.73 | 14.86 | 42.45 | 42.53 | 185.15 | 185.15 |
| [255](q8_255.json.gz) | 115.83 | 116.34 | 121.56 | 121.41 | 344.71 | 345.62 | 1291.31 | 1278.33 |
| [256](q8_256.json.gz) | 117.27 | 117.51 | 122.96 | 122.53 | 346.12 | 346.54 | 1287.34 | 1274.36 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 2.36 | 2.29 | 2.64 | 2.64 | 6.31 | 6.13 | 51.03 | 51.03 |
| [8](q8_8.json.gz) | 3.94 | 3.94 | 4.10 | 4.20 | 11.34 | 11.35 | 71.05 | 71.05 |
| [12](q8_12.json.gz) | 5.77 | 5.76 | 6.09 | 6.11 | 17.20 | 17.19 | 100.07 | 100.07 |
| [15](q8_15.json.gz) | 7.01 | 7.03 | 7.26 | 7.35 | 20.86 | 20.95 | 102.08 | 103.08 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the standalone 15-block change. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before standalone 15 | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 3.955 | 3.955 | 3.958 | 4.143 | 4.219 |
| [8](generations/q8_8.json.gz) | Cycles | 11.257 | 11.256 | 11.256 | 11.684 | 11.975 |
| [15](generations/q8_15.json.gz) | CPU ns | 7.832 | 7.808 | 7.951 | 8.092 | 8.237 |
| [15](generations/q8_15.json.gz) | Cycles | 20.815 | 20.801 | 21.128 | 21.518 | 21.860 |
| [31](generations/q8_31.json.gz) | CPU ns | 15.918 | 15.977 | 16.064 | 16.289 | 16.450 |
| [31](generations/q8_31.json.gz) | Cycles | 42.453 | 42.581 | 42.913 | 43.444 | 43.788 |
| [256](generations/q8_256.json.gz) | CPU ns | 126.170 | 126.242 | 126.253 | 132.461 | 131.926 |
| [256](generations/q8_256.json.gz) | Cycles | 346.544 | 346.843 | 346.816 | 362.930 | 361.903 |

## Rotating worker order

Four [additional rounds](pairs/run.json) rotate submission order. Each round has ten synchronized samples per worker. The combined rows use all 40 sample averages for each length and compiler.

| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---:|---|---|---:|---:|---:|---:|
| [8](pairs/q8_8_0.json.gz) | ftftlc | CPU ns | 4.5199 | 4.5183 | 4.7039 | 4.8416 |
| [8](pairs/q8_8_0.json.gz) | ftftlc | Cycles | 11.2750 | 11.2712 | 11.7473 | 12.0877 |
| [8](pairs/q8_8_1.json.gz) | previous | CPU ns | 3.5072 | 3.5070 | 3.6516 | 3.7275 |
| [8](pairs/q8_8_1.json.gz) | previous | Cycles | 11.2444 | 11.2406 | 11.6330 | 11.8892 |
| [8](pairs/q8_8_2.json.gz) | clang | CPU ns | 3.6285 | 3.6300 | 3.7786 | 3.8722 |
| [8](pairs/q8_8_2.json.gz) | clang | Cycles | 11.2484 | 11.2472 | 11.6664 | 11.9703 |
| [8](pairs/q8_8_3.json.gz) | gcc | CPU ns | 3.3624 | 3.3639 | 3.5258 | 3.5882 |
| [8](pairs/q8_8_3.json.gz) | gcc | Cycles | 11.2510 | 11.2511 | 11.6572 | 11.9304 |
| 8 | All orders | CPU ns | 3.6299 | 3.6312 | 3.7793 | 3.8722 |
| 8 | All orders | Cycles | 11.2492 | 11.2483 | 11.6857 | 11.9712 |
| [15](pairs/q8_15_0.json.gz) | ftftlc | CPU ns | 7.3683 | 7.3498 | 7.6284 | 7.7283 |
| [15](pairs/q8_15_0.json.gz) | ftftlc | Cycles | 20.8030 | 20.7528 | 21.5354 | 21.8451 |
| [15](pairs/q8_15_1.json.gz) | previous | CPU ns | 6.7031 | 6.6918 | 6.9110 | 7.0162 |
| [15](pairs/q8_15_1.json.gz) | previous | Cycles | 20.7940 | 20.7746 | 21.4716 | 21.7552 |
| [15](pairs/q8_15_2.json.gz) | clang | CPU ns | 6.2474 | 6.2391 | 6.4416 | 6.5722 |
| [15](pairs/q8_15_2.json.gz) | clang | Cycles | 20.7779 | 20.7413 | 21.4668 | 21.7884 |
| [15](pairs/q8_15_3.json.gz) | gcc | CPU ns | 6.3582 | 6.3573 | 6.6141 | 6.6935 |
| [15](pairs/q8_15_3.json.gz) | gcc | Cycles | 20.7699 | 20.7725 | 21.5779 | 21.7815 |
| 15 | All orders | CPU ns | 6.5867 | 6.5699 | 6.8032 | 6.8801 |
| 15 | All orders | Cycles | 20.7868 | 20.7588 | 21.5354 | 21.7692 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | CPU ns | 13.4441 | 13.4400 | 13.7359 | 13.8537 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | Cycles | 42.3019 | 42.3256 | 43.2503 | 43.6367 |
| [31](pairs/q8_31_1.json.gz) | previous | CPU ns | 12.8228 | 12.8452 | 13.1125 | 13.2355 |
| [31](pairs/q8_31_1.json.gz) | previous | Cycles | 42.2636 | 42.3315 | 43.2070 | 43.6210 |
| [31](pairs/q8_31_2.json.gz) | clang | CPU ns | 13.6765 | 13.6726 | 13.9835 | 14.1163 |
| [31](pairs/q8_31_2.json.gz) | clang | Cycles | 42.2905 | 42.3753 | 43.2349 | 43.6537 |
| [31](pairs/q8_31_3.json.gz) | gcc | CPU ns | 12.1059 | 12.1007 | 12.3684 | 12.4823 |
| [31](pairs/q8_31_3.json.gz) | gcc | Cycles | 42.2800 | 42.2949 | 43.2457 | 43.6219 |
| 31 | All orders | CPU ns | 13.0185 | 13.0299 | 13.3064 | 13.4353 |
| 31 | All orders | Cycles | 42.2748 | 42.3259 | 43.2268 | 43.6298 |
| [256](pairs/q8_256_0.json.gz) | ftftlc | CPU ns | 109.5252 | 110.3394 | 114.9608 | 114.8338 |
| [256](pairs/q8_256_0.json.gz) | ftftlc | Cycles | 344.2899 | 345.0272 | 360.6315 | 359.8287 |
| [256](pairs/q8_256_1.json.gz) | previous | CPU ns | 101.9695 | 102.0742 | 106.8048 | 106.5749 |
| [256](pairs/q8_256_1.json.gz) | previous | Cycles | 344.3165 | 345.0688 | 360.7938 | 359.9072 |
| [256](pairs/q8_256_2.json.gz) | clang | CPU ns | 104.4394 | 104.6032 | 109.3251 | 109.0723 |
| [256](pairs/q8_256_2.json.gz) | clang | Cycles | 344.3205 | 344.9756 | 360.6081 | 359.8393 |
| [256](pairs/q8_256_3.json.gz) | gcc | CPU ns | 104.3771 | 104.4994 | 109.3385 | 108.8536 |
| [256](pairs/q8_256_3.json.gz) | gcc | Cycles | 344.3672 | 345.0848 | 360.9437 | 360.1478 |
| 256 | All orders | CPU ns | 104.4394 | 104.6032 | 109.3251 | 109.0723 |
| 256 | All orders | Cycles | 344.3230 | 345.0361 | 360.6656 | 359.8993 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 45.9 | 45.9 | 43.1 | 44.1 | 44.6 |
| [Histogram](histogram.json.gz) | 46.9 | 47.0 | 47.8 | 47.2 | 47.1 |
| [FIR](fir.json.gz) | 50.0 | 48.7 | 49.3 | 47.3 | 48.8 |
| [Heapsort](heapsort.json.gz) | 50.1 | 50.2 | 50.1 | 47.5 | 50.7 |
| [Gzip](gzip.json.gz) | 55.9 | 56.5 | 56.1 | 55.4 | 55.3 |
| [Composite](composite.json.gz) | 54.4 | 54.6 | 57.5 | 53.9 | 57.8 |
| [JSON scan](structural.json.gz) | 49.7 | 49.4 | 47.9 | 48.4 | 47.8 |
| [Varints](varints.json.gz) | 49.6 | 47.7 | 47.5 | 49.2 | 50.6 |
| [Lookup](lookup.json.gz) | 52.4 | 52.7 | 50.9 | 52.2 | 50.6 |
| [Fluid](fluid.json.gz) | 54.0 | 54.8 | 53.1 | 52.1 | 52.4 |
| [Q8 dot](q8.json.gz) | 44.3 | 44.2 | 45.1 | 46.0 | 44.5 |
| [Sobel](sobel.json.gz) | 44.9 | 43.4 | 44.5 | 44.4 | 43.2 |
| [Block SAD](sad.json.gz) | 41.3 | 42.9 | 42.5 | 41.1 | 41.3 |
| [NGINX hash](nginx_hash.json.gz) | 55.5 | 55.2 | 53.6 | 55.3 | 55.2 |
| [NGINX escape](nginx_escape.json.gz) | 76.5 | 76.3 | 78.0 | 76.4 | 77.2 |
