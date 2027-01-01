# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #18. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 304,842 of 573,856 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.1853 | 3.1756 | 6.7497 | 8.2937 | 9.0083 | 61.6% |
| Histogram | 3.9544 | 3.9521 | 4.7199 | 4.3529 | 4.4514 | 9.2% |
| FIR | 2.1019 | 2.1029 | 13.3019 | 2.6230 | 10.8205 | 19.9% |
| Heapsort | 12.4880 | 12.4987 | 13.6116 | 15.7906 | 16.1150 | 20.9% |
| Gzip | 56.0859 | 56.0295 | 166.7507 | 146.9753 | 136.2702 | 58.8% |
| Composite | 0.4482 | 0.4480 | 3.5283 | 1.1775 | 3.4592 | 61.9% |
| JSON scan | 3.6984 | 3.6682 | 13.1341 | 12.6285 | 15.1373 | 70.7% |
| Varints | 3.4721 | 3.4453 | 5.8348 | 3.9858 | 4.6312 | 12.9% |
| Lookup | 2.5415 | 2.9323 | 3.5017 | 3.3040 | 4.0563 | 23.1% |
| Fluid | 10.6885 | 10.6813 | 15.7973 | 13.4031 | 13.2712 | 19.5% |
| Q8 dot | 0.1320 | 0.1318 | 0.6077 | 0.1376 | 0.1374 | 3.9% |
| Sobel | 0.5340 | 0.5350 | 3.5148 | 3.3118 | 3.2611 | 83.6% |
| Block SAD | 0.0995 | 0.0992 | 0.1518 | 0.2254 | 0.1142 | 12.9% |
| NGINX hash | 1.4731 | 1.4798 | 3.5789 | 3.1093 | 3.3242 | 52.6% |
| NGINX escape | 0.8848 | 0.8888 | 3.8197 | 4.0496 | 4.3943 | 78.2% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 62.0% | 61.9% | 87.0% | 87.0% | 0.0% |
| Cycles | 61.9% | 61.9% | 87.0% | 87.0% | 0.0% |
| Instructions | 51.2% | 61.9% | 86.3% | 89.3% | 22.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,578 | 8,548 | 18,147 | 22,325 | 24,245 |
| Histogram | 10,089 | 10,091 | 12,051 | 11,103 | 11,373 |
| FIR | 5,437 | 5,441 | 34,406 | 6,785 | 27,974 |
| Heapsort | 34,818 | 34,873 | 37,922 | 44,003 | 44,899 |
| Gzip | 196,987 | 196,737 | 585,908 | 516,316 | 477,741 |
| Composite | 1,421 | 1,421 | 11,196 | 3,733 | 10,950 |
| JSON scan | 12,481 | 12,428 | 44,453 | 43,023 | 51,324 |
| Varints | 11,108 | 10,896 | 18,609 | 12,706 | 14,827 |
| Lookup | 9,906 | 11,451 | 13,658 | 12,921 | 15,813 |
| Fluid | 40,659 | 40,687 | 60,669 | 51,383 | 50,872 |
| Q8 dot | 347 | 347 | 1,600 | 362 | 361 |
| Sobel | 1,780 | 1,781 | 11,449 | 10,784 | 10,573 |
| Block SAD | 357 | 357 | 547 | 818 | 413 |
| NGINX hash | 5,042 | 5,085 | 12,613 | 10,908 | 11,830 |
| NGINX escape | 3,167 | 3,167 | 13,440 | 14,542 | 15,502 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,664 | 67,659 | 92,641 | 145,883 | 147,943 |
| Histogram | 69,512 | 69,512 | 82,156 | 82,072 | 90,269 |
| FIR | 26,840 | 26,840 | 248,980 | 37,807 | 232,646 |
| Heapsort | 168,905 | 168,904 | 175,999 | 169,112 | 206,531 |
| Gzip | 654,275 | 654,221 | 1,542,435 | 1,768,070 | 1,661,154 |
| Composite | 7,232 | 9,276 | 67,635 | 18,991 | 67,628 |
| JSON scan | 51,702 | 51,702 | 184,136 | 247,294 | 211,983 |
| Varints | 54,444 | 54,447 | 102,592 | 103,697 | 107,894 |
| Lookup | 51,351 | 54,842 | 66,992 | 64,776 | 73,676 |
| Fluid | 309,897 | 309,898 | 415,143 | 341,054 | 336,912 |
| Q8 dot | 1,274 | 1,274 | 10,004 | 2,832 | 2,835 |
| Sobel | 10,509 | 10,509 | 100,727 | 100,750 | 92,662 |
| Block SAD | 1,718 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,656 | 42,656 | 68,051 | 73,497 | 77,592 |
| NGINX escape | 17,662 | 17,662 | 123,510 | 98,925 | 131,408 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.29 | 1.38 | 1.29 | 1.57 | 1.23 |
| Histogram | 0.31 | 0.25 | 0.18 | 0.44 | 0.28 |
| FIR | 0.34 | 0.34 | 0.28 | 0.54 | 0.51 |
| Heapsort | 0.45 | 0.40 | 0.44 | 0.37 | 0.51 |
| Gzip | 3.96 | 3.69 | 3.73 | 3.86 | 3.78 |
| Composite | 3.36 | 3.40 | 3.24 | 3.32 | 3.50 |
| JSON scan | 1.32 | 2.40 | 1.47 | 1.38 | 1.88 |
| Varints | 1.93 | 1.50 | 1.64 | 1.82 | 1.81 |
| Lookup | 2.12 | 0.72 | 0.25 | 0.34 | 0.67 |
| Fluid | 0.55 | 1.07 | 0.42 | 0.87 | 0.75 |
| Q8 dot | 0.22 | 0.36 | 0.51 | 0.20 | 0.32 |
| Sobel | 0.79 | 1.20 | 0.68 | 0.70 | 0.86 |
| Block SAD | 2.36 | 2.01 | 2.59 | 2.14 | 2.50 |
| NGINX hash | 1.25 | 1.84 | 1.30 | 0.56 | 1.40 |
| NGINX escape | 1.04 | 0.63 | 0.96 | 0.85 | 0.45 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.941 | 99.945 | 99.949 | 99.943 | 99.942 |
| Histogram | 99.962 | 99.957 | 99.958 | 99.955 | 99.957 |
| FIR | 99.959 | 99.953 | 99.956 | 99.955 | 99.960 |
| Heapsort | 99.962 | 99.965 | 99.965 | 99.967 | 99.962 |
| Gzip | 99.980 | 99.982 | 99.981 | 99.979 | 99.982 |
| Composite | 99.980 | 99.980 | 99.979 | 99.979 | 99.978 |
| JSON scan | 99.986 | 99.985 | 99.986 | 99.986 | 99.987 |
| Varints | 99.979 | 99.976 | 99.978 | 99.977 | 99.977 |
| Lookup | 99.995 | 99.996 | 99.996 | 99.995 | 99.994 |
| Fluid | 100.000 | 100.000 | 99.999 | 99.999 | 99.999 |
| Q8 dot | 99.953 | 99.956 | 99.957 | 99.942 | 99.954 |
| Sobel | 99.999 | 99.998 | 99.999 | 99.999 | 99.999 |
| Block SAD | 99.994 | 99.995 | 99.995 | 99.994 | 99.994 |
| NGINX hash | 99.999 | 99.999 | 99.998 | 99.998 | 99.999 |
| NGINX escape | 100.000 | 100.000 | 100.000 | 100.000 | 99.999 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 76.2 | 76.8 | 78.9 | 77.6 | 75.4 |
| Histogram | 97.8 | 97.7 | 97.7 | 97.5 | 97.6 |
| FIR | 99.0 | 98.8 | 99.0 | 99.1 | 99.0 |
| Heapsort | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Gzip | 99.3 | 99.3 | 99.3 | 99.3 | 99.2 |
| Composite | 98.0 | 98.0 | 98.2 | 97.7 | 98.0 |
| JSON scan | 97.8 | 98.1 | 98.3 | 98.2 | 98.3 |
| Varints | 99.3 | 99.3 | 99.3 | 99.3 | 99.3 |
| Lookup | 99.1 | 99.1 | 99.1 | 99.1 | 99.1 |
| Fluid | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Q8 dot | 66.0 | 64.7 | 65.0 | 65.6 | 64.3 |
| Sobel | 98.7 | 98.9 | 98.8 | 98.8 | 98.6 |
| Block SAD | 99.2 | 99.1 | 99.2 | 99.2 | 99.2 |
| NGINX hash | 99.7 | 99.6 | 99.7 | 99.7 | 99.6 |
| NGINX escape | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |

## Changes from PR #18

Negative percentages indicate reductions from PR #18. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | +0.31% | +0.34% | +0.01% | 2/10 |
| Histogram | +0.06% | -0.02% | 0.00% | 3/10 |
| FIR | -0.05% | -0.07% | 0.00% | 5/10 |
| Heapsort | -0.09% | -0.16% | 0.00% | 6/10 |
| Gzip | +0.10% | +0.13% | +0.01% | 2/10 |
| Composite | +0.04% | 0.00% | -22.04% | 8/10 |
| JSON scan | +0.82% | +0.43% | 0.00% | 3/10 |
| Varints | +0.78% | +1.95% | -0.01% | 1/10 |
| Lookup | -13.33% | -13.49% | -6.37% | 10/10 |
| Fluid | +0.07% | -0.07% | 0.00% | 3/10 |
| Q8 dot | +0.16% | 0.00% | 0.00% | 5/10 |
| Sobel | -0.17% | -0.07% | 0.00% | 7/10 |
| Block SAD | +0.29% | +0.05% | 0.00% | 4/10 |
| NGINX hash | -0.46% | -0.85% | 0.00% | 7/10 |
| NGINX escape | -0.46% | -0.02% | 0.00% | 5/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 3.4762 | 3.4436 | 7.1354 | 8.9711 | 9.7979 |
| Histogram | 4.1914 | 4.1757 | 5.0429 | 4.6457 | 4.7319 |
| FIR | 2.2233 | 2.2240 | 14.1140 | 2.7569 | 11.3120 |
| Heapsort | 12.7790 | 12.7434 | 13.8847 | 16.0086 | 16.4132 |
| Gzip | 56.3205 | 56.2055 | 167.2555 | 147.5047 | 136.8579 |
| Composite | 0.4597 | 0.4585 | 3.6571 | 1.2114 | 3.5690 |
| JSON scan | 3.7146 | 3.6780 | 13.1565 | 12.6413 | 15.1564 |
| Varints | 3.5036 | 3.4667 | 5.8561 | 4.0188 | 4.6751 |
| Lookup | 2.5444 | 2.9471 | 3.5089 | 3.3196 | 4.0642 |
| Fluid | 10.6885 | 10.6813 | 15.8033 | 13.4074 | 13.2799 |
| Q8 dot | 0.1401 | 0.1407 | 0.6487 | 0.1532 | 0.1496 |
| Sobel | 0.5347 | 0.5393 | 3.5183 | 3.3164 | 3.2634 |
| Block SAD | 0.0998 | 0.0997 | 0.1525 | 0.2267 | 0.1147 |
| NGINX hash | 1.4767 | 1.4886 | 3.5902 | 3.1106 | 3.3242 |
| NGINX escape | 0.8848 | 0.8888 | 3.8197 | 4.0496 | 4.3943 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 54.5 | 56.6 | 56.1 | 55.0 | 54.4 |
| [Histogram](histogram.json.gz) | 68.6 | 66.2 | 68.4 | 69.0 | 69.8 |
| [FIR](fir.json.gz) | 73.2 | 72.2 | 72.7 | 71.9 | 71.7 |
| [Heapsort](heapsort.json.gz) | 86.4 | 86.5 | 87.6 | 85.9 | 87.1 |
| [Gzip](gzip.json.gz) | 92.4 | 91.8 | 92.0 | 91.7 | 92.2 |
| [Composite](composite.json.gz) | 88.9 | 89.3 | 89.8 | 89.2 | 90.0 |
| [JSON scan](structural.json.gz) | 90.4 | 90.7 | 89.6 | 89.1 | 89.4 |
| [Varints](varints.json.gz) | 94.8 | 94.6 | 93.6 | 95.0 | 95.6 |
| [Lookup](lookup.json.gz) | 9.0 | 9.0 | 9.0 | 9.0 | 9.0 |
| [Fluid](fluid.json.gz) | 99.7 | 99.6 | 99.8 | 99.6 | 99.6 |
| [Q8 dot](q8.json.gz) | 53.7 | 51.6 | 50.6 | 52.8 | 51.0 |
| [Sobel](sobel.json.gz) | 97.5 | 97.3 | 97.6 | 97.3 | 97.9 |
| [Block SAD](sad.json.gz) | 96.7 | 96.7 | 97.1 | 96.6 | 96.5 |
| [NGINX hash](nginx_hash.json.gz) | 99.1 | 99.0 | 99.1 | 99.1 | 99.1 |
| [NGINX escape](nginx_escape.json.gz) | 99.9 | 99.9 | 99.9 | 100.0 | 100.0 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #18 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 2.5586 | 2.9427 | 3.4738 | 3.2868 | 4.0252 | -13.05% | 99.7% |
| [Compositing](repeat/composite.json.gz) | 0.4109 | 0.4090 | 3.2716 | 1.0759 | 3.1972 | +0.46% | 97.1% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 0.9939 | 1.2183 | 2.2548 | 1.1840 | 2.6227 | -18.42% | 99.6% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 6.2008 | 6.4017 | 15.1681 | 15.8358 | 15.1221 | -3.14% | 100.0% |
