# Apple M4 Max performance cores · Q8 after integration

[Method and assembly](../README.md) · [Sample counters and hashes](run.json)

The 750 samples include 313,390 of 522,857 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.873% and the combined share was 99.961%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.1204 | 3.1230 | 6.6029 | 8.0671 | 8.7663 | 61.3% |
| Histogram | 3.8432 | 3.8380 | 4.6014 | 4.2436 | 4.3521 | 9.4% |
| FIR | 2.0345 | 2.0381 | 12.9124 | 2.5346 | 10.4863 | 19.7% |
| Heapsort | 13.0750 | 13.0593 | 14.0630 | 16.3227 | 16.7367 | 19.9% |
| Gzip | 65.6894 | 65.6451 | 194.7559 | 171.9693 | 158.8214 | 58.6% |
| Composite | 0.5070 | 0.5069 | 3.9849 | 1.3328 | 3.9054 | 62.0% |
| JSON scan | 4.7066 | 4.6911 | 16.5568 | 16.0296 | 19.1965 | 70.6% |
| Varints | 4.1879 | 4.1004 | 7.0526 | 4.8643 | 5.6385 | 13.9% |
| Lookup | 3.6459 | 3.7954 | 5.3088 | 5.0222 | 6.1482 | 27.4% |
| Fluid | 16.0229 | 16.0337 | 23.9248 | 20.2480 | 20.1090 | 20.3% |
| Q8 dot | 0.1156 | 0.1156 | 0.5350 | 0.1210 | 0.1206 | 4.1% |
| Sobel | 0.7103 | 0.7091 | 4.5763 | 4.3310 | 4.2347 | 83.2% |
| Block SAD | 0.1391 | 0.1392 | 0.2131 | 0.3183 | 0.1607 | 13.4% |
| NGINX hash | 1.9512 | 1.9541 | 4.8362 | 4.1762 | 4.5376 | 53.3% |
| NGINX escape | 1.2254 | 1.2332 | 5.1684 | 5.6253 | 5.9967 | 78.2% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.4% | 4.4% | 4.1% | 4.1% | 0.0% |
| Cycles | 4.4% | 4.4% | 4.1% | 4.1% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,583 | 8,595 | 18,177 | 22,273 | 24,238 |
| Histogram | 10,094 | 10,095 | 12,083 | 11,140 | 11,413 |
| FIR | 5,442 | 5,443 | 34,441 | 6,788 | 28,008 |
| Heapsort | 35,327 | 35,309 | 38,032 | 44,112 | 45,247 |
| Gzip | 196,859 | 196,727 | 585,028 | 516,139 | 477,557 |
| Composite | 1,423 | 1,423 | 11,188 | 3,738 | 10,972 |
| JSON scan | 12,592 | 12,520 | 44,337 | 42,804 | 51,348 |
| Varints | 11,099 | 10,853 | 18,654 | 12,853 | 14,958 |
| Lookup | 9,429 | 9,811 | 13,707 | 13,001 | 15,897 |
| Fluid | 40,841 | 40,807 | 60,919 | 51,606 | 51,125 |
| Q8 dot | 345 | 345 | 1,596 | 361 | 360 |
| Sobel | 1,780 | 1,781 | 11,531 | 10,878 | 10,648 |
| Block SAD | 358 | 358 | 548 | 821 | 416 |
| NGINX hash | 5,096 | 5,103 | 12,644 | 10,929 | 11,849 |
| NGINX escape | 3,174 | 3,174 | 13,364 | 14,549 | 15,508 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,661 | 67,662 | 92,637 | 145,879 | 147,936 |
| Histogram | 69,530 | 69,531 | 82,178 | 82,095 | 90,292 |
| FIR | 26,845 | 26,845 | 249,006 | 37,812 | 232,672 |
| Heapsort | 168,939 | 168,923 | 176,024 | 169,131 | 206,572 |
| Gzip | 654,252 | 654,245 | 1,542,486 | 1,768,067 | 1,661,172 |
| Composite | 6,340 | 7,233 | 67,645 | 18,995 | 67,639 |
| JSON scan | 51,726 | 51,724 | 184,207 | 247,361 | 212,064 |
| Varints | 54,468 | 54,466 | 102,631 | 103,726 | 107,928 |
| Lookup | 49,275 | 51,378 | 67,033 | 64,816 | 73,724 |
| Fluid | 310,033 | 310,021 | 415,325 | 341,222 | 337,081 |
| Q8 dot | 1,274 | 1,274 | 10,001 | 2,831 | 2,835 |
| Sobel | 10,514 | 10,514 | 100,757 | 100,783 | 92,693 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,668 | 42,668 | 68,081 | 73,522 | 77,621 |
| NGINX escape | 17,669 | 17,669 | 123,542 | 98,961 | 131,447 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 5.81 | 5.18 | 5.49 | 5.96 | 6.15 |
| Histogram | 0.63 | 0.71 | 0.70 | 0.70 | 0.89 |
| FIR | 3.16 | 3.17 | 2.94 | 3.48 | 3.10 |
| Heapsort | 3.35 | 3.25 | 3.20 | 3.49 | 3.25 |
| Gzip | 3.83 | 3.76 | 3.78 | 3.74 | 3.59 |
| Composite | 5.37 | 5.40 | 5.22 | 5.39 | 5.59 |
| JSON scan | 0.95 | 1.00 | 0.49 | 0.97 | 0.55 |
| Varints | 0.37 | 0.48 | 0.44 | 0.36 | 0.43 |
| Lookup | 0.33 | 0.52 | 0.34 | 0.46 | 0.41 |
| Fluid | 0.23 | 0.27 | 0.30 | 0.16 | 0.30 |
| Q8 dot | 1.37 | 1.36 | 1.32 | 1.34 | 1.39 |
| Sobel | 0.35 | 0.53 | 0.34 | 0.31 | 0.48 |
| Block SAD | 0.69 | 0.48 | 0.64 | 0.44 | 0.38 |
| NGINX hash | 1.06 | 0.85 | 0.72 | 0.58 | 0.77 |
| NGINX escape | 0.70 | 0.33 | 0.71 | 0.70 | 0.48 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.962 | 99.959 | 99.973 | 99.968 | 99.965 |
| Histogram | 99.951 | 99.950 | 99.945 | 99.941 | 99.937 |
| FIR | 99.967 | 99.969 | 99.969 | 99.971 | 99.972 |
| Heapsort | 99.956 | 99.957 | 99.960 | 99.960 | 99.957 |
| Gzip | 99.972 | 99.975 | 99.970 | 99.975 | 99.971 |
| Composite | 99.972 | 99.965 | 99.967 | 99.973 | 99.965 |
| JSON scan | 99.955 | 99.953 | 99.964 | 99.968 | 99.967 |
| Varints | 99.951 | 99.952 | 99.956 | 99.949 | 99.945 |
| Lookup | 99.954 | 99.959 | 99.954 | 99.945 | 99.951 |
| Fluid | 99.936 | 99.940 | 99.946 | 99.944 | 99.944 |
| Q8 dot | 99.993 | 99.992 | 99.991 | 99.994 | 99.992 |
| Sobel | 99.954 | 99.953 | 99.946 | 99.943 | 99.950 |
| Block SAD | 99.958 | 99.962 | 99.964 | 99.964 | 99.961 |
| NGINX hash | 99.970 | 99.967 | 99.969 | 99.965 | 99.963 |
| NGINX escape | 99.968 | 99.963 | 99.963 | 99.967 | 99.966 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 73.1 | 75.0 | 77.7 | 75.6 | 72.3 |
| Histogram | 60.6 | 63.6 | 60.7 | 61.1 | 57.8 |
| FIR | 77.6 | 75.6 | 74.8 | 79.3 | 73.5 |
| Heapsort | 98.1 | 97.7 | 98.1 | 98.1 | 97.8 |
| Gzip | 99.3 | 99.4 | 99.4 | 99.4 | 99.3 |
| Composite | 76.0 | 80.8 | 77.9 | 77.7 | 77.4 |
| JSON scan | 60.2 | 59.3 | 60.0 | 64.2 | 66.1 |
| Varints | 59.9 | 62.0 | 59.1 | 57.5 | 57.2 |
| Lookup | 58.2 | 58.8 | 57.4 | 56.8 | 56.6 |
| Fluid | 56.8 | 55.6 | 58.5 | 56.9 | 55.5 |
| Q8 dot | 98.9 | 98.9 | 98.8 | 98.8 | 98.7 |
| Sobel | 59.3 | 59.1 | 59.2 | 58.5 | 59.3 |
| Block SAD | 62.1 | 61.1 | 63.2 | 64.4 | 63.1 |
| NGINX hash | 62.7 | 62.1 | 62.3 | 62.7 | 61.3 |
| NGINX escape | 62.9 | 62.0 | 61.5 | 64.1 | 64.3 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 128.52 | 128.72 | 595.52 | 134.38 | 134.41 |
| 2 | 117.72 | 117.91 | 544.52 | 123.11 | 122.83 |
| 3 | 114.60 | 114.54 | 529.69 | 119.78 | 119.51 |
| 4 | 114.80 | 114.89 | 531.23 | 120.30 | 119.72 |
| 5 | 116.33 | 116.31 | 538.53 | 121.73 | 121.30 |
| 6 | 118.95 | 119.05 | 552.07 | 124.92 | 124.24 |
| 7 | 114.25 | 114.28 | 528.77 | 119.49 | 119.12 |
| 8 | 108.29 | 108.23 | 500.75 | 113.20 | 113.02 |
| 9 | 114.96 | 114.95 | 531.47 | 120.21 | 119.92 |
| 10 | 117.42 | 117.42 | 542.87 | 122.73 | 122.46 |
| P-core median | 115.64 | 115.63 | 535.00 | 121.01 | 120.61 |
| Median including migrations | 115.78 | 115.72 | 535.44 | 121.07 | 120.74 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 61.7 | 62.1 | 62.6 | 63.5 | 62.4 |
| [Histogram](histogram.json.gz) | 58.0 | 58.4 | 58.9 | 58.1 | 58.3 |
| [FIR](fir.json.gz) | 72.3 | 72.6 | 74.1 | 72.3 | 69.6 |
| [Heapsort](heapsort.json.gz) | 74.1 | 73.0 | 71.4 | 70.2 | 72.1 |
| [Gzip](gzip.json.gz) | 94.1 | 93.9 | 93.4 | 93.7 | 94.7 |
| [Composite](composite.json.gz) | 64.3 | 67.0 | 67.4 | 62.5 | 66.1 |
| [JSON scan](structural.json.gz) | 54.1 | 54.3 | 51.4 | 52.5 | 49.6 |
| [Varints](varints.json.gz) | 49.9 | 48.8 | 48.6 | 51.1 | 50.0 |
| [Lookup](lookup.json.gz) | 47.2 | 46.9 | 46.5 | 47.7 | 45.6 |
| [Fluid](fluid.json.gz) | 50.6 | 52.0 | 51.8 | 49.8 | 49.2 |
| [Q8 dot](q8.json.gz) | 95.7 | 95.8 | 96.2 | 96.6 | 96.2 |
| [Sobel](sobel.json.gz) | 51.2 | 51.6 | 51.5 | 51.0 | 51.1 |
| [Block SAD](sad.json.gz) | 54.2 | 55.5 | 56.5 | 54.7 | 55.5 |
| [NGINX hash](nginx_hash.json.gz) | 58.1 | 57.6 | 57.3 | 56.7 | 57.2 |
| [NGINX escape](nginx_escape.json.gz) | 59.8 | 60.2 | 60.7 | 58.5 | 58.6 |
