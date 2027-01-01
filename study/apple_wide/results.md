# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #20. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 316,970 of 554,419 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.9299 | 2.9407 | 6.1879 | 7.6314 | 8.2598 | 61.6% |
| Histogram | 3.4325 | 3.4324 | 4.1076 | 3.7954 | 3.8907 | 9.6% |
| FIR | 1.8520 | 1.8589 | 11.7156 | 2.3207 | 9.5852 | 20.2% |
| Heapsort | 11.6980 | 11.6866 | 12.5999 | 14.5866 | 14.9742 | 19.8% |
| Gzip | 62.7384 | 62.9066 | 185.9040 | 163.8684 | 152.4543 | 58.8% |
| Composite | 0.4645 | 0.4645 | 3.6402 | 1.2182 | 3.5700 | 61.9% |
| JSON scan | 4.1102 | 4.1329 | 14.4993 | 14.0138 | 16.7776 | 70.7% |
| Varints | 3.5915 | 3.5673 | 6.0901 | 4.1959 | 4.9031 | 14.4% |
| Lookup | 3.2339 | 3.3931 | 4.5729 | 4.3361 | 5.2962 | 25.4% |
| Fluid | 13.9486 | 13.9394 | 20.8377 | 17.6000 | 17.5072 | 20.3% |
| Q8 dot | 0.1153 | 0.1152 | 0.5328 | 0.1211 | 0.1205 | 4.3% |
| Sobel | 0.6280 | 0.6291 | 4.0423 | 3.8223 | 3.7456 | 83.2% |
| Block SAD | 0.1255 | 0.1257 | 0.1924 | 0.2881 | 0.1455 | 13.7% |
| NGINX hash | 1.7240 | 1.7496 | 4.3364 | 3.7407 | 4.0558 | 53.9% |
| NGINX escape | 1.0891 | 1.0901 | 4.5813 | 4.9846 | 5.3176 | 78.2% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.9% | 61.9% | 87.0% | 87.0% | 0.0% |
| Cycles | 61.8% | 61.8% | 87.0% | 87.0% | -0.1% |
| Instructions | 61.9% | 66.6% | 89.3% | 90.6% | 12.3% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,594 | 8,600 | 18,141 | 22,333 | 24,254 |
| Histogram | 10,095 | 10,074 | 12,080 | 11,136 | 11,401 |
| FIR | 5,461 | 5,461 | 34,508 | 6,820 | 28,053 |
| Heapsort | 35,365 | 35,443 | 38,167 | 44,228 | 45,442 |
| Gzip | 198,826 | 198,969 | 588,858 | 520,689 | 483,926 |
| Composite | 1,428 | 1,428 | 11,198 | 3,741 | 10,992 |
| JSON scan | 12,523 | 12,574 | 44,277 | 42,896 | 51,394 |
| Varints | 10,988 | 10,921 | 18,631 | 12,846 | 15,009 |
| Lookup | 9,670 | 10,111 | 13,706 | 12,976 | 15,926 |
| Fluid | 40,788 | 40,787 | 60,892 | 51,554 | 51,068 |
| Q8 dot | 347 | 347 | 1,602 | 363 | 362 |
| Sobel | 1,780 | 1,780 | 11,492 | 10,854 | 10,633 |
| Block SAD | 358 | 358 | 548 | 822 | 416 |
| NGINX hash | 5,031 | 5,095 | 12,640 | 10,907 | 11,845 |
| NGINX escape | 3,176 | 3,178 | 13,370 | 14,534 | 15,503 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,667 | 67,667 | 92,655 | 145,904 | 147,960 |
| Histogram | 69,530 | 69,528 | 82,176 | 82,093 | 90,289 |
| FIR | 26,850 | 26,851 | 249,047 | 37,818 | 232,701 |
| Heapsort | 168,991 | 168,996 | 176,090 | 169,214 | 206,649 |
| Gzip | 654,650 | 654,641 | 1,543,519 | 1,769,058 | 1,662,092 |
| Composite | 6,342 | 7,234 | 67,657 | 18,998 | 67,649 |
| JSON scan | 51,732 | 51,732 | 184,238 | 247,387 | 212,078 |
| Varints | 54,467 | 54,469 | 102,624 | 103,721 | 107,928 |
| Lookup | 49,275 | 51,380 | 67,033 | 64,817 | 73,724 |
| Fluid | 310,017 | 310,007 | 415,309 | 341,212 | 337,051 |
| Q8 dot | 1,274 | 1,275 | 10,005 | 2,832 | 2,836 |
| Sobel | 10,514 | 10,514 | 100,760 | 100,782 | 92,696 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,667 | 42,668 | 68,081 | 73,526 | 77,621 |
| NGINX escape | 17,670 | 17,672 | 123,551 | 98,963 | 131,453 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.60 | 0.49 | 0.70 | 0.75 | 0.68 |
| Histogram | 0.49 | 0.29 | 0.38 | 0.21 | 0.32 |
| FIR | 0.70 | 0.74 | 0.74 | 0.90 | 0.84 |
| Heapsort | 0.52 | 0.30 | 0.27 | 0.64 | 0.25 |
| Gzip | 0.73 | 0.49 | 0.61 | 0.62 | 0.53 |
| Composite | 0.90 | 0.80 | 0.82 | 0.89 | 0.57 |
| JSON scan | 0.42 | 0.59 | 0.69 | 0.78 | 0.67 |
| Varints | 0.69 | 0.36 | 0.84 | 0.70 | 0.91 |
| Lookup | 0.83 | 0.38 | 0.65 | 0.55 | 0.34 |
| Fluid | 0.54 | 0.47 | 0.50 | 0.58 | 0.56 |
| Q8 dot | 0.92 | 0.73 | 0.61 | 0.68 | 0.83 |
| Sobel | 0.77 | 0.50 | 0.64 | 0.37 | 0.44 |
| Block SAD | 0.91 | 0.67 | 0.79 | 0.65 | 0.98 |
| NGINX hash | 0.44 | 0.59 | 0.49 | 0.40 | 0.43 |
| NGINX escape | 0.61 | 0.62 | 0.66 | 0.79 | 0.52 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.944 | 99.946 | 99.952 | 99.944 | 99.947 |
| Histogram | 99.945 | 99.948 | 99.941 | 99.941 | 99.944 |
| FIR | 99.932 | 99.942 | 99.941 | 99.950 | 99.942 |
| Heapsort | 99.950 | 99.945 | 99.946 | 99.955 | 99.948 |
| Gzip | 99.951 | 99.948 | 99.958 | 99.954 | 99.952 |
| Composite | 99.957 | 99.958 | 99.947 | 99.958 | 99.944 |
| JSON scan | 99.946 | 99.952 | 99.949 | 99.954 | 99.963 |
| Varints | 99.959 | 99.957 | 99.969 | 99.954 | 99.953 |
| Lookup | 99.958 | 99.953 | 99.951 | 99.942 | 99.956 |
| Fluid | 99.941 | 99.941 | 99.941 | 99.941 | 99.945 |
| Q8 dot | 99.954 | 99.946 | 99.951 | 99.935 | 99.938 |
| Sobel | 99.957 | 99.954 | 99.950 | 99.944 | 99.948 |
| Block SAD | 99.961 | 99.960 | 99.952 | 99.967 | 99.962 |
| NGINX hash | 99.960 | 99.962 | 99.962 | 99.955 | 99.958 |
| NGINX escape | 99.951 | 99.949 | 99.943 | 99.956 | 99.950 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 53.1 | 55.8 | 56.3 | 54.5 | 54.6 |
| Histogram | 59.4 | 58.7 | 57.5 | 56.7 | 55.6 |
| FIR | 54.3 | 53.5 | 55.6 | 58.5 | 57.1 |
| Heapsort | 57.2 | 53.5 | 58.1 | 56.1 | 59.5 |
| Gzip | 59.8 | 58.1 | 58.3 | 59.1 | 58.4 |
| Composite | 58.1 | 58.9 | 57.5 | 61.0 | 58.2 |
| JSON scan | 57.7 | 56.5 | 55.8 | 56.2 | 58.7 |
| Varints | 58.3 | 60.2 | 59.8 | 55.1 | 56.4 |
| Lookup | 54.5 | 56.9 | 55.7 | 54.7 | 57.2 |
| Fluid | 56.8 | 55.7 | 58.6 | 56.2 | 58.5 |
| Q8 dot | 54.2 | 54.4 | 55.1 | 52.0 | 51.4 |
| Sobel | 59.1 | 56.6 | 58.9 | 55.4 | 55.2 |
| Block SAD | 62.9 | 63.6 | 61.6 | 63.2 | 64.0 |
| NGINX hash | 65.6 | 68.4 | 68.9 | 68.5 | 67.3 |
| NGINX escape | 63.7 | 65.1 | 64.4 | 65.4 | 65.7 |

## Changes from PR #20

Negative percentages indicate reductions from PR #20. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | -0.37% | -0.07% | 0.00% | 5/10 |
| Histogram | 0.00% | +0.21% | 0.00% | 4/10 |
| FIR | -0.37% | 0.00% | 0.00% | 6/10 |
| Heapsort | +0.10% | -0.22% | 0.00% | 5/10 |
| Gzip | -0.27% | -0.07% | 0.00% | 6/10 |
| Composite | 0.00% | +0.05% | -12.34% | 7/10 |
| JSON scan | -0.55% | -0.41% | 0.00% | 10/10 |
| Varints | +0.68% | +0.61% | 0.00% | 2/10 |
| Lookup | -4.69% | -4.37% | -4.10% | 10/10 |
| Fluid | +0.07% | 0.00% | 0.00% | 5/10 |
| Q8 dot | +0.11% | -0.04% | -0.01% | 4/10 |
| Sobel | -0.18% | +0.02% | 0.00% | 5/10 |
| Block SAD | -0.13% | -0.02% | 0.00% | 4/10 |
| NGINX hash | -1.46% | -1.26% | 0.00% | 10/10 |
| NGINX escape | -0.09% | -0.06% | -0.01% | 5/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 3.1914 | 3.1781 | 6.5778 | 8.1866 | 8.9296 |
| Histogram | 3.7011 | 3.6903 | 4.4544 | 4.1382 | 4.2254 |
| FIR | 1.9979 | 1.9934 | 12.6605 | 2.4840 | 10.1994 |
| Heapsort | 12.7045 | 12.7432 | 13.6205 | 15.5849 | 16.3348 |
| Gzip | 67.7508 | 67.8610 | 199.4320 | 176.2903 | 165.9558 |
| Composite | 0.5023 | 0.4952 | 4.0481 | 1.2920 | 3.9513 |
| JSON scan | 4.4075 | 4.4103 | 15.2820 | 14.7885 | 17.3465 |
| Varints | 3.8345 | 3.8292 | 6.3905 | 4.5585 | 5.3489 |
| Lookup | 3.4784 | 3.6189 | 4.8483 | 4.6978 | 5.6507 |
| Fluid | 15.1339 | 15.1204 | 22.3723 | 19.0027 | 18.8032 |
| Q8 dot | 0.1224 | 0.1226 | 0.5659 | 0.1319 | 0.1294 |
| Sobel | 0.6640 | 0.6645 | 4.3243 | 4.0874 | 4.0122 |
| Block SAD | 0.1331 | 0.1341 | 0.2076 | 0.3033 | 0.1555 |
| NGINX hash | 1.8511 | 1.8753 | 4.5711 | 4.0489 | 4.3844 |
| NGINX escape | 1.1774 | 1.1801 | 5.0079 | 5.3224 | 5.7370 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 54.1 | 53.5 | 50.9 | 52.3 | 54.4 |
| [Histogram](histogram.json.gz) | 57.4 | 58.6 | 57.3 | 57.3 | 58.7 |
| [FIR](fir.json.gz) | 59.2 | 58.6 | 60.0 | 59.3 | 56.5 |
| [Heapsort](heapsort.json.gz) | 58.0 | 55.9 | 56.5 | 53.8 | 57.5 |
| [Gzip](gzip.json.gz) | 58.7 | 58.4 | 59.1 | 57.4 | 58.4 |
| [Composite](composite.json.gz) | 54.5 | 54.6 | 55.4 | 53.5 | 56.7 |
| [JSON scan](structural.json.gz) | 56.0 | 57.6 | 54.5 | 55.6 | 53.4 |
| [Varints](varints.json.gz) | 57.2 | 54.9 | 55.1 | 56.3 | 55.0 |
| [Lookup](lookup.json.gz) | 56.1 | 55.4 | 57.6 | 57.0 | 55.6 |
| [Fluid](fluid.json.gz) | 59.1 | 58.5 | 58.0 | 56.3 | 59.0 |
| [Q8 dot](q8.json.gz) | 56.0 | 56.0 | 55.9 | 57.9 | 56.4 |
| [Sobel](sobel.json.gz) | 61.3 | 61.2 | 62.6 | 59.3 | 61.0 |
| [Block SAD](sad.json.gz) | 57.1 | 55.4 | 59.9 | 56.1 | 57.7 |
| [NGINX hash](nginx_hash.json.gz) | 61.7 | 60.8 | 58.5 | 60.0 | 59.5 |
| [NGINX escape](nginx_escape.json.gz) | 59.8 | 58.6 | 60.0 | 58.4 | 59.1 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #20 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 3.3176 | 3.4535 | 4.6714 | 4.4320 | 5.4309 | -3.93% | 52.6% |
| [Compositing](repeat/composite.json.gz) | 0.4877 | 0.4878 | 3.8377 | 1.2819 | 3.7609 | -0.04% | 65.4% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 1.2674 | 1.2183 | 2.8447 | 1.4738 | 3.3357 | +4.03% | 90.9% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 7.9937 | 8.0148 | 19.5545 | 20.3911 | 19.4064 | -0.26% | 94.7% |
