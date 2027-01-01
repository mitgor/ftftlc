# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #12. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 312,443 of 486,712 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.9846 | 2.9946 | 6.3441 | 7.7663 | 8.4369 | 61.6% |
| Histogram | 3.4693 | 3.4683 | 4.1332 | 3.8102 | 3.9044 | 8.9% |
| FIR | 1.8404 | 1.8439 | 11.6785 | 2.3088 | 9.4953 | 20.3% |
| Heapsort | 11.5775 | 11.5960 | 12.6039 | 14.6364 | 14.9198 | 20.9% |
| Gzip | 61.8007 | 61.6886 | 182.0750 | 161.1411 | 148.9019 | 58.5% |
| Composite | 0.9511 | 0.9524 | 3.7596 | 1.2540 | 3.6777 | 24.2% |
| JSON scan | 3.9883 | 4.0153 | 14.3798 | 13.9859 | 16.5113 | 71.5% |
| Varints | 3.5870 | 3.6028 | 6.1191 | 4.1671 | 4.8862 | 13.9% |
| Lookup | 3.8653 | 3.8654 | 4.5482 | 4.3099 | 5.2997 | 10.3% |
| Fluid | 14.0790 | 14.0727 | 21.0195 | 17.7797 | 17.6545 | 20.3% |
| Q8 dot | 0.1279 | 0.1285 | 0.5821 | 0.1319 | 0.1320 | 3.0% |
| Sobel | 0.6492 | 0.6500 | 4.2072 | 3.9519 | 3.8907 | 83.3% |
| Block SAD | 0.1229 | 0.1231 | 0.1882 | 0.2815 | 0.1424 | 13.7% |
| NGINX hash | 1.7169 | 1.7126 | 4.2370 | 3.6637 | 3.9768 | 53.1% |
| NGINX escape | 1.7582 | 1.7950 | 4.6061 | 4.9994 | 5.3298 | 64.8% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 2.5% | 3.0% | 2.6% | 3.1% | 0.5% |
| Cycles | 2.7% | 2.7% | 2.4% | 2.4% | 0.0% |
| Instructions | 43.6% | 55.2% | 43.7% | 55.2% | 20.5% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,578 | 8,573 | 18,234 | 22,313 | 24,264 |
| Histogram | 10,134 | 10,134 | 12,073 | 11,125 | 11,402 |
| FIR | 5,450 | 5,455 | 34,487 | 6,821 | 28,028 |
| Heapsort | 35,047 | 35,095 | 38,062 | 44,148 | 45,109 |
| Gzip | 198,325 | 198,302 | 584,359 | 516,584 | 478,483 |
| Composite | 2,839 | 2,838 | 11,215 | 3,737 | 10,965 |
| JSON scan | 12,476 | 12,516 | 44,804 | 43,870 | 51,706 |
| Varints | 10,960 | 11,035 | 18,711 | 12,749 | 14,876 |
| Lookup | 11,607 | 11,604 | 13,664 | 12,940 | 15,914 |
| Fluid | 40,754 | 40,746 | 60,796 | 51,486 | 51,012 |
| Q8 dot | 353 | 353 | 1,601 | 363 | 361 |
| Sobel | 1,773 | 1,777 | 11,453 | 10,788 | 10,585 |
| Block SAD | 359 | 359 | 548 | 820 | 415 |
| NGINX hash | 5,122 | 5,097 | 12,634 | 10,918 | 11,835 |
| NGINX escape | 5,095 | 5,192 | 13,313 | 14,487 | 15,418 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,664 | 67,665 | 92,653 | 145,898 | 147,957 |
| Histogram | 69,523 | 69,524 | 82,170 | 82,085 | 90,284 |
| FIR | 26,848 | 26,849 | 249,035 | 37,815 | 232,685 |
| Heapsort | 168,951 | 168,955 | 176,051 | 169,166 | 206,598 |
| Gzip | 654,392 | 654,403 | 1,542,828 | 1,768,348 | 1,661,417 |
| Composite | 14,905 | 14,905 | 67,644 | 18,995 | 67,639 |
| JSON scan | 51,713 | 51,717 | 184,175 | 247,337 | 212,042 |
| Varints | 54,455 | 54,455 | 102,610 | 103,708 | 107,911 |
| Lookup | 58,995 | 58,993 | 67,017 | 64,799 | 73,704 |
| Fluid | 309,978 | 309,972 | 415,251 | 341,161 | 337,008 |
| Q8 dot | 1,269 | 1,597 | 10,004 | 2,832 | 2,835 |
| Sobel | 10,572 | 10,944 | 100,747 | 100,768 | 92,682 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,004 |
| NGINX hash | 42,667 | 42,667 | 68,073 | 73,517 | 77,615 |
| NGINX escape | 40,077 | 41,101 | 123,534 | 98,952 | 131,436 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.40 | 0.51 | 0.22 | 0.44 | 0.42 |
| Histogram | 0.51 | 0.52 | 0.56 | 0.49 | 0.55 |
| FIR | 1.62 | 1.76 | 1.69 | 1.84 | 1.75 |
| Heapsort | 1.12 | 1.27 | 1.11 | 0.92 | 1.26 |
| Gzip | 0.83 | 0.91 | 0.77 | 0.98 | 0.90 |
| Composite | 0.53 | 0.65 | 0.66 | 0.62 | 0.66 |
| JSON scan | 0.71 | 0.91 | 1.07 | 1.14 | 0.58 |
| Varints | 0.76 | 0.47 | 0.70 | 0.64 | 1.01 |
| Lookup | 0.53 | 0.69 | 0.46 | 0.57 | 0.42 |
| Fluid | 0.76 | 0.73 | 0.72 | 0.61 | 0.56 |
| Q8 dot | 0.95 | 0.69 | 0.88 | 1.03 | 1.04 |
| Sobel | 0.62 | 0.45 | 0.52 | 0.59 | 0.40 |
| Block SAD | 0.35 | 0.21 | 0.12 | 0.26 | 0.23 |
| NGINX hash | 1.14 | 0.58 | 0.26 | 0.37 | 0.52 |
| NGINX escape | 1.20 | 1.32 | 1.11 | 1.18 | 1.15 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.956 | 99.954 | 99.961 | 99.959 | 99.957 |
| Histogram | 99.961 | 99.963 | 99.959 | 99.952 | 99.955 |
| FIR | 99.957 | 99.957 | 99.949 | 99.953 | 99.963 |
| Heapsort | 99.952 | 99.949 | 99.952 | 99.953 | 99.945 |
| Gzip | 99.931 | 99.933 | 99.940 | 99.940 | 99.932 |
| Composite | 99.959 | 99.960 | 99.953 | 99.964 | 99.953 |
| JSON scan | 99.950 | 99.945 | 99.957 | 99.957 | 99.963 |
| Varints | 99.948 | 99.953 | 99.956 | 99.940 | 99.945 |
| Lookup | 99.951 | 99.951 | 99.953 | 99.948 | 99.956 |
| Fluid | 99.942 | 99.948 | 99.944 | 99.940 | 99.945 |
| Q8 dot | 99.947 | 99.941 | 99.943 | 99.930 | 99.942 |
| Sobel | 99.947 | 99.946 | 99.942 | 99.944 | 99.940 |
| Block SAD | 99.941 | 99.938 | 99.929 | 99.942 | 99.935 |
| NGINX hash | 99.943 | 99.940 | 99.945 | 99.938 | 99.941 |
| NGINX escape | 99.953 | 99.952 | 99.953 | 99.962 | 99.959 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 58.9 | 57.0 | 58.5 | 59.0 | 57.8 |
| Histogram | 63.1 | 62.3 | 65.3 | 62.9 | 62.1 |
| FIR | 67.2 | 67.1 | 64.9 | 68.0 | 70.1 |
| Heapsort | 91.7 | 91.6 | 91.1 | 90.9 | 91.4 |
| Gzip | 95.1 | 95.7 | 95.9 | 96.4 | 95.4 |
| Composite | 95.8 | 95.7 | 95.9 | 95.5 | 95.1 |
| JSON scan | 96.3 | 96.8 | 96.9 | 97.0 | 97.2 |
| Varints | 97.0 | 96.6 | 96.7 | 96.4 | 96.7 |
| Lookup | 96.2 | 96.4 | 96.4 | 96.1 | 96.7 |
| Fluid | 97.8 | 97.9 | 97.9 | 97.8 | 97.6 |
| Q8 dot | 56.4 | 56.9 | 56.1 | 53.1 | 54.2 |
| Sobel | 98.3 | 98.1 | 97.8 | 98.2 | 98.2 |
| Block SAD | 98.2 | 98.2 | 98.2 | 98.0 | 98.2 |
| NGINX hash | 97.5 | 97.5 | 97.6 | 97.7 | 97.6 |
| NGINX escape | 97.7 | 97.9 | 97.8 | 97.8 | 97.6 |

## Changes from PR #12

A negative percentage means FTFTLC used less of that resource. The last column counts samples in which the new compiler used less CPU time than PR #12. Both workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Q8 dot | -0.46% | +0.02% | -20.54% | 7/10 |
| Sobel | -0.12% | -0.19% | -3.40% | 9/10 |
| NGINX escape | -2.05% | -1.87% | -2.49% | 10/10 |
| Block SAD | -0.17% | +0.01% | -0.00% | 7/10 |
| NGINX hash | +0.26% | +0.50% | +0.00% | 3/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 3.2268 | 3.2396 | 6.7000 | 8.2871 | 9.1270 |
| Histogram | 3.7789 | 3.7626 | 4.4994 | 4.1642 | 4.2565 |
| FIR | 2.0142 | 2.0259 | 12.8009 | 2.5133 | 10.2302 |
| Heapsort | 12.2477 | 12.2783 | 13.2498 | 15.2507 | 15.7409 |
| Gzip | 65.0195 | 64.5626 | 190.7164 | 169.3959 | 157.4046 |
| Composite | 0.9967 | 0.9973 | 4.0070 | 1.3055 | 3.9321 |
| JSON scan | 4.1971 | 4.2466 | 14.7852 | 14.4835 | 16.8645 |
| Varints | 3.7427 | 3.7671 | 6.3073 | 4.3807 | 5.1483 |
| Lookup | 4.0146 | 4.0233 | 4.6924 | 4.5023 | 5.4615 |
| Fluid | 14.6097 | 14.6891 | 21.8589 | 18.5146 | 18.3395 |
| Q8 dot | 0.1387 | 0.1387 | 0.6252 | 0.1476 | 0.1441 |
| Sobel | 0.6720 | 0.6717 | 4.3823 | 4.1256 | 4.0500 |
| Block SAD | 0.1263 | 0.1260 | 0.1936 | 0.2883 | 0.1461 |
| NGINX hash | 1.7804 | 1.7786 | 4.3787 | 3.8462 | 4.1491 |
| NGINX escape | 1.8709 | 1.9086 | 4.8755 | 5.2292 | 5.5805 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 128.10 | 128.02 | 581.02 | 131.42 | 132.08 |
| 2 | 128.93 | 129.10 | 587.22 | 133.71 | 132.13 |
| 3 | 131.21 | 131.26 | 596.61 | 135.48 | 134.76 |
| 4 | 127.73 | 129.27 | 583.20 | 132.12 | 132.94 |
| 5 | 129.83 | 129.41 | 587.60 | 133.44 | 133.50 |
| 6 | 128.35 | 129.01 | 585.09 | 132.30 | 131.85 |
| 7 | 126.51 | 126.66 | 576.93 | 130.72 | 130.43 |
| 8 | 125.54 | 125.57 | 567.63 | 128.60 | 128.60 |
| 9 | 127.18 | 127.65 | 579.33 | 131.60 | 130.76 |
| 10 | 126.39 | 125.56 | 570.55 | 129.42 | 129.70 |
| P-core median | 127.92 | 128.51 | 582.11 | 131.86 | 131.96 |
| Median including migrations | 138.67 | 138.69 | 625.16 | 147.63 | 144.15 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 112.84 | 351.83 | 3.72 | 99.835 |
| Prior FTFTLC | 112.69 | 351.63 | 3.70 | 99.826 |
| FTLC | 512.22 | 1597.05 | 3.57 | 99.861 |
| Clang | 115.75 | 361.04 | 3.85 | 99.900 |
| GCC | 115.45 | 360.24 | 3.89 | 99.834 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 59.0 | 60.0 | 57.2 | 59.9 | 59.0 |
| [Histogram](histogram.json.gz) | 61.7 | 62.7 | 62.1 | 63.5 | 62.6 |
| [FIR](fir.json.gz) | 61.1 | 60.1 | 60.2 | 59.8 | 60.0 |
| [Heapsort](heapsort.json.gz) | 66.8 | 68.1 | 68.2 | 65.1 | 68.2 |
| [Gzip](gzip.json.gz) | 66.5 | 66.3 | 64.8 | 65.6 | 66.3 |
| [Composite](composite.json.gz) | 63.7 | 64.5 | 65.4 | 62.6 | 65.9 |
| [JSON scan](structural.json.gz) | 66.1 | 66.2 | 65.9 | 64.4 | 63.4 |
| [Varints](varints.json.gz) | 62.3 | 61.9 | 61.3 | 62.9 | 63.3 |
| [Lookup](lookup.json.gz) | 67.1 | 66.1 | 65.8 | 67.4 | 66.4 |
| [Fluid](fluid.json.gz) | 70.4 | 71.2 | 70.3 | 69.0 | 69.6 |
| [Q8 dot](q8.json.gz) | 50.7 | 48.2 | 50.2 | 52.0 | 49.9 |
| [Sobel](sobel.json.gz) | 66.6 | 67.3 | 68.2 | 68.1 | 67.7 |
| [Block SAD](sad.json.gz) | 68.3 | 69.2 | 69.4 | 68.2 | 68.7 |
| [NGINX hash](nginx_hash.json.gz) | 67.8 | 68.3 | 66.8 | 67.9 | 67.6 |
| [NGINX escape](nginx_escape.json.gz) | 73.1 | 74.2 | 73.7 | 72.4 | 73.3 |
