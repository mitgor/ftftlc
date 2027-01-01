# Apple M4 Max performance cores · Q8 at eight and 31 blocks

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 314,519 of 517,388 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.903% and the combined share was 99.953%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.9162 | 2.9116 | 6.1374 | 7.5299 | 8.1665 | 61.3% |
| Histogram | 3.4167 | 3.4189 | 4.0835 | 3.7704 | 3.8622 | 9.4% |
| FIR | 1.8372 | 1.8425 | 11.6538 | 2.3049 | 9.4975 | 20.3% |
| Heapsort | 11.6169 | 11.6410 | 12.5659 | 14.4942 | 14.9633 | 19.9% |
| Gzip | 64.6241 | 64.5274 | 191.8443 | 169.1746 | 157.1331 | 58.9% |
| Composite | 0.4870 | 0.4863 | 3.8115 | 1.2740 | 3.7413 | 61.8% |
| JSON scan | 4.1878 | 4.2063 | 14.8383 | 14.3603 | 17.1839 | 70.8% |
| Varints | 3.6591 | 3.7008 | 6.2773 | 4.3122 | 5.0311 | 15.1% |
| Lookup | 3.3142 | 3.3155 | 4.5713 | 4.3327 | 5.3052 | 23.5% |
| Fluid | 14.0871 | 14.0785 | 21.0161 | 17.8116 | 17.6183 | 20.0% |
| Q8 dot | 0.1177 | 0.1183 | 0.5443 | 0.1239 | 0.1233 | 4.5% |
| Sobel | 0.6149 | 0.6147 | 3.9763 | 3.7431 | 3.6782 | 83.3% |
| Block SAD | 0.1207 | 0.1209 | 0.1849 | 0.2771 | 0.1400 | 13.8% |
| NGINX hash | 1.7040 | 1.7087 | 4.2282 | 3.6736 | 3.9750 | 53.6% |
| NGINX escape | 1.0736 | 1.0736 | 4.5122 | 4.9143 | 5.2289 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.5% | 5.0% | 4.1% | 4.5% | 0.5% |
| Cycles | 4.4% | 4.4% | 4.2% | 4.1% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,615 | 8,608 | 18,149 | 22,336 | 24,264 |
| Histogram | 10,105 | 10,102 | 12,090 | 11,143 | 11,414 |
| FIR | 5,456 | 5,457 | 34,495 | 6,828 | 28,047 |
| Heapsort | 35,398 | 35,438 | 38,183 | 44,247 | 45,592 |
| Gzip | 199,323 | 199,117 | 591,323 | 521,943 | 484,534 |
| Composite | 1,430 | 1,430 | 11,220 | 3,742 | 11,019 |
| JSON scan | 12,524 | 12,565 | 44,475 | 43,091 | 51,584 |
| Varints | 10,875 | 11,034 | 18,664 | 12,848 | 14,974 |
| Lookup | 9,923 | 9,928 | 13,674 | 12,947 | 15,869 |
| Fluid | 40,757 | 40,754 | 60,842 | 51,515 | 51,042 |
| Q8 dot | 346 | 346 | 1,601 | 362 | 361 |
| Sobel | 1,779 | 1,779 | 11,473 | 10,832 | 10,603 |
| Block SAD | 358 | 358 | 548 | 822 | 415 |
| NGINX hash | 5,069 | 5,078 | 12,634 | 10,943 | 11,839 |
| NGINX escape | 3,173 | 3,173 | 13,315 | 14,505 | 15,459 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,665 | 67,664 | 92,650 | 145,902 | 147,956 |
| Histogram | 69,531 | 69,530 | 82,179 | 82,094 | 90,291 |
| FIR | 26,847 | 26,848 | 249,031 | 37,816 | 232,692 |
| Heapsort | 168,971 | 168,970 | 176,067 | 169,199 | 206,636 |
| Gzip | 654,667 | 654,675 | 1,543,559 | 1,769,119 | 1,662,181 |
| Composite | 7,235 | 7,235 | 67,658 | 18,998 | 67,650 |
| JSON scan | 51,725 | 51,730 | 184,215 | 247,378 | 212,076 |
| Varints | 54,462 | 54,464 | 102,620 | 103,718 | 107,921 |
| Lookup | 51,374 | 51,375 | 67,026 | 64,811 | 73,715 |
| Fluid | 310,005 | 310,002 | 415,292 | 341,192 | 337,045 |
| Q8 dot | 1,274 | 1,274 | 10,004 | 2,831 | 2,835 |
| Sobel | 10,513 | 10,513 | 100,751 | 100,774 | 92,684 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,669 | 42,668 | 68,080 | 73,526 | 77,622 |
| NGINX escape | 17,668 | 17,668 | 123,536 | 98,954 | 131,439 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.57 | 0.61 | 0.89 | 0.63 | 0.52 |
| Histogram | 0.33 | 0.23 | 0.20 | 0.34 | 0.34 |
| FIR | 0.27 | 0.29 | 0.21 | 0.38 | 0.38 |
| Heapsort | 0.38 | 0.48 | 0.51 | 0.70 | 0.34 |
| Gzip | 0.65 | 0.52 | 0.52 | 0.72 | 1.11 |
| Composite | 0.32 | 0.29 | 0.34 | 0.11 | 0.26 |
| JSON scan | 0.67 | 0.65 | 0.57 | 0.30 | 0.44 |
| Varints | 1.18 | 1.04 | 1.02 | 0.87 | 0.68 |
| Lookup | 0.65 | 1.03 | 0.65 | 0.78 | 0.71 |
| Fluid | 0.44 | 0.57 | 0.64 | 0.57 | 0.55 |
| Q8 dot | 0.55 | 0.81 | 0.73 | 0.61 | 0.52 |
| Sobel | 0.29 | 0.27 | 0.30 | 0.24 | 0.37 |
| Block SAD | 0.44 | 0.42 | 0.51 | 0.24 | 0.43 |
| NGINX hash | 0.37 | 0.45 | 0.41 | 0.62 | 0.56 |
| NGINX escape | 0.94 | 0.83 | 0.47 | 0.65 | 0.64 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.942 | 99.944 | 99.960 | 99.945 | 99.946 |
| Histogram | 99.944 | 99.948 | 99.947 | 99.938 | 99.940 |
| FIR | 99.952 | 99.955 | 99.952 | 99.954 | 99.956 |
| Heapsort | 99.946 | 99.943 | 99.946 | 99.950 | 99.941 |
| Gzip | 99.944 | 99.946 | 99.954 | 99.953 | 99.950 |
| Composite | 99.958 | 99.958 | 99.947 | 99.958 | 99.946 |
| JSON scan | 99.950 | 99.949 | 99.959 | 99.958 | 99.960 |
| Varints | 99.958 | 99.963 | 99.969 | 99.959 | 99.960 |
| Lookup | 99.963 | 99.966 | 99.960 | 99.957 | 99.961 |
| Fluid | 99.953 | 99.951 | 99.953 | 99.957 | 99.956 |
| Q8 dot | 99.953 | 99.957 | 99.955 | 99.947 | 99.951 |
| Sobel | 99.965 | 99.963 | 99.959 | 99.955 | 99.956 |
| Block SAD | 99.965 | 99.963 | 99.962 | 99.965 | 99.960 |
| NGINX hash | 99.956 | 99.961 | 99.961 | 99.954 | 99.957 |
| NGINX escape | 99.938 | 99.935 | 99.934 | 99.942 | 99.943 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 48.4 | 51.5 | 52.2 | 51.2 | 50.2 |
| Histogram | 52.1 | 49.1 | 48.0 | 48.8 | 48.5 |
| FIR | 50.0 | 52.2 | 50.2 | 52.1 | 51.5 |
| Heapsort | 50.2 | 52.6 | 50.0 | 51.0 | 50.1 |
| Gzip | 54.4 | 55.1 | 55.4 | 54.4 | 54.5 |
| Composite | 65.9 | 64.8 | 63.8 | 66.9 | 63.6 |
| JSON scan | 69.5 | 68.3 | 70.9 | 69.1 | 71.6 |
| Varints | 70.4 | 69.4 | 72.0 | 69.3 | 69.7 |
| Lookup | 80.8 | 81.0 | 80.1 | 78.9 | 80.5 |
| Fluid | 81.4 | 80.4 | 80.9 | 80.6 | 80.2 |
| Q8 dot | 49.6 | 52.7 | 53.4 | 50.0 | 53.4 |
| Sobel | 78.5 | 78.2 | 76.8 | 76.8 | 77.3 |
| Block SAD | 84.8 | 85.0 | 84.7 | 86.8 | 85.7 |
| NGINX hash | 91.9 | 91.5 | 91.3 | 91.3 | 91.7 |
| NGINX escape | 97.7 | 97.7 | 97.5 | 97.3 | 97.6 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 117.21 | 116.96 | 540.93 | 123.12 | 122.60 |
| 2 | 116.90 | 116.97 | 539.74 | 123.19 | 122.77 |
| 3 | 117.04 | 116.76 | 538.21 | 122.36 | 121.89 |
| 4 | 117.10 | 117.24 | 541.82 | 122.80 | 122.78 |
| 5 | 117.90 | 118.26 | 542.98 | 123.68 | 123.36 |
| 6 | 117.53 | 118.26 | 545.63 | 124.11 | 123.63 |
| 7 | 118.14 | 118.50 | 546.57 | 124.21 | 123.28 |
| 8 | 119.13 | 118.67 | 551.36 | 124.64 | 124.16 |
| 9 | 118.86 | 119.16 | 550.52 | 125.07 | 124.08 |
| 10 | 119.99 | 120.02 | 555.21 | 125.80 | 125.34 |
| P-core median | 117.72 | 118.26 | 544.31 | 123.89 | 123.32 |
| Median including migrations | 124.48 | 125.53 | 576.97 | 133.80 | 131.36 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 120.33 | 346.17 | 0.90 | 99.498 |
| Prior FTFTLC | 120.34 | 345.86 | 1.01 | 99.462 |
| FTLC | 556.58 | 1599.23 | 0.90 | 99.501 |
| Clang | 126.14 | 362.60 | 1.42 | 99.571 |
| GCC | 125.43 | 360.96 | 1.21 | 99.553 |

## Q8 by block count

Separate [four-worker comparison](lengths.json) with the same P-core rule. The 256-block row repeats the full input. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](q8_1.json.gz) | 0.85 | 0.85 | 1.13 | 1.13 | 3.01 | 3.01 | 21.01 | 21.01 |
| [2](q8_2.json.gz) | 1.14 | 1.14 | 1.42 | 1.42 | 4.01 | 4.01 | 30.01 | 30.01 |
| [3](q8_3.json.gz) | 1.53 | 1.53 | 1.69 | 1.69 | 5.52 | 5.51 | 42.01 | 42.01 |
| [31](q8_31.json.gz) | 11.42 | 11.49 | 11.99 | 11.93 | 42.43 | 42.73 | 185.05 | 188.05 |
| [255](q8_255.json.gz) | 90.23 | 90.77 | 96.81 | 95.68 | 345.00 | 344.71 | 1277.41 | 1280.40 |
| [256](q8_256.json.gz) | 90.44 | 90.26 | 96.72 | 95.81 | 345.43 | 345.73 | 1273.39 | 1273.38 |

## Q8 cleanup groups

Supplemental [four-worker comparison](cleanup.json) with the same P-core rule. Times are median CPU ns per call.

| Blocks | FTFTLC | Prior FTFTLC | Clang | GCC | FTFTLC cycles | Prior cycles | FTFTLC instructions | Prior instructions |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](q8_4.json.gz) | 1.73 | 1.75 | 1.90 | 1.89 | 6.54 | 6.53 | 49.01 | 49.01 |
| [8](q8_8.json.gz) | 3.07 | 3.06 | 3.20 | 3.26 | 11.38 | 11.43 | 66.01 | 71.01 |
| [12](q8_12.json.gz) | 4.70 | 4.69 | 4.94 | 4.99 | 17.24 | 17.32 | 95.02 | 101.02 |
| [15](q8_15.json.gz) | 5.69 | 5.70 | 5.87 | 5.96 | 21.15 | 21.18 | 125.03 | 131.03 |

## Three FTFTLC generations

A [separate run](generations/run.json) includes the worker from before the midpoint preload. Each row uses ten synchronized samples per worker.

| Blocks | Median per call | FTFTLC | Prior FTFTLC | Before midpoint preload | Clang | GCC |
|---:|---|---:|---:|---:|---:|---:|
| [8](generations/q8_8.json.gz) | CPU ns | 3.119 | 3.115 | 3.096 | 3.259 | 3.336 |
| [8](generations/q8_8.json.gz) | Cycles | 11.398 | 11.420 | 11.423 | 11.732 | 11.963 |
| [31](generations/q8_31.json.gz) | CPU ns | 11.256 | 11.361 | 11.444 | 11.717 | 11.796 |
| [31](generations/q8_31.json.gz) | Cycles | 42.393 | 42.697 | 43.036 | 43.473 | 43.817 |
| [256](generations/q8_256.json.gz) | CPU ns | 93.069 | 92.876 | 93.539 | 99.344 | 97.850 |
| [256](generations/q8_256.json.gz) | Cycles | 345.663 | 345.599 | 346.769 | 363.445 | 361.453 |

## Rotating worker order

Four [additional rounds](pairs/run.json) rotate submission order. Each round has ten synchronized samples per worker. The combined rows use all 40 sample averages for each length and compiler.

| Blocks | First submitted | Median per call | FTFTLC | Prior FTFTLC | Clang | GCC |
|---:|---|---|---:|---:|---:|---:|
| [8](pairs/q8_8_0.json.gz) | ftftlc | CPU ns | 3.0462 | 3.0348 | 3.1233 | 3.2265 |
| [8](pairs/q8_8_0.json.gz) | ftftlc | Cycles | 11.3873 | 11.4340 | 11.5949 | 11.9627 |
| [8](pairs/q8_8_1.json.gz) | previous | CPU ns | 3.0018 | 3.0116 | 3.0827 | 3.1816 |
| [8](pairs/q8_8_1.json.gz) | previous | Cycles | 11.3757 | 11.4199 | 11.6574 | 11.9687 |
| [8](pairs/q8_8_2.json.gz) | clang | CPU ns | 3.0947 | 3.0970 | 3.2152 | 3.3244 |
| [8](pairs/q8_8_2.json.gz) | clang | Cycles | 11.3909 | 11.4221 | 11.6631 | 12.0421 |
| [8](pairs/q8_8_3.json.gz) | gcc | CPU ns | 3.1177 | 3.1076 | 3.2468 | 3.3742 |
| [8](pairs/q8_8_3.json.gz) | gcc | Cycles | 11.3884 | 11.4152 | 11.7589 | 12.1307 |
| 8 | All orders | CPU ns | 3.0551 | 3.0524 | 3.1457 | 3.2327 |
| 8 | All orders | Cycles | 11.3869 | 11.4221 | 11.6472 | 12.0306 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | CPU ns | 10.9431 | 10.9784 | 11.2686 | 11.3837 |
| [31](pairs/q8_31_0.json.gz) | ftftlc | Cycles | 42.4596 | 42.7952 | 43.5552 | 43.8846 |
| [31](pairs/q8_31_1.json.gz) | previous | CPU ns | 11.0757 | 11.2834 | 11.6129 | 11.5955 |
| [31](pairs/q8_31_1.json.gz) | previous | Cycles | 42.4123 | 42.7417 | 43.4810 | 43.8072 |
| [31](pairs/q8_31_2.json.gz) | clang | CPU ns | 11.5608 | 11.5416 | 11.8729 | 11.8961 |
| [31](pairs/q8_31_2.json.gz) | clang | Cycles | 42.4565 | 42.6862 | 43.4140 | 43.7722 |
| [31](pairs/q8_31_3.json.gz) | gcc | CPU ns | 10.9646 | 11.0211 | 11.3183 | 11.4033 |
| [31](pairs/q8_31_3.json.gz) | gcc | Cycles | 42.3708 | 42.6719 | 43.4083 | 43.7623 |
| 31 | All orders | CPU ns | 11.0280 | 11.1682 | 11.4846 | 11.5101 |
| 31 | All orders | Cycles | 42.4267 | 42.7130 | 43.4451 | 43.8029 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 59.6 | 59.2 | 58.0 | 57.9 | 58.3 |
| [Histogram](histogram.json.gz) | 56.4 | 58.0 | 57.8 | 57.9 | 58.2 |
| [FIR](fir.json.gz) | 61.1 | 61.1 | 62.0 | 60.2 | 59.7 |
| [Heapsort](heapsort.json.gz) | 59.3 | 59.3 | 58.2 | 57.2 | 58.5 |
| [Gzip](gzip.json.gz) | 59.3 | 59.5 | 59.4 | 60.4 | 60.2 |
| [Composite](composite.json.gz) | 60.4 | 59.4 | 60.8 | 58.9 | 62.1 |
| [JSON scan](structural.json.gz) | 60.3 | 62.0 | 59.5 | 60.6 | 58.3 |
| [Varints](varints.json.gz) | 65.6 | 63.0 | 65.1 | 65.1 | 64.6 |
| [Lookup](lookup.json.gz) | 62.7 | 62.1 | 63.0 | 63.0 | 60.4 |
| [Fluid](fluid.json.gz) | 61.6 | 62.2 | 62.1 | 59.4 | 60.7 |
| [Q8 dot](q8.json.gz) | 59.2 | 58.0 | 58.0 | 58.7 | 57.7 |
| [Sobel](sobel.json.gz) | 65.3 | 62.7 | 65.5 | 62.6 | 63.8 |
| [Block SAD](sad.json.gz) | 61.6 | 62.9 | 64.3 | 60.5 | 61.5 |
| [NGINX hash](nginx_hash.json.gz) | 57.7 | 57.5 | 57.0 | 58.7 | 57.2 |
| [NGINX escape](nginx_escape.json.gz) | 69.6 | 67.5 | 69.0 | 67.3 | 67.1 |
