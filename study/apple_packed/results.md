# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #8. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 323,413 of 651,985 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6923 | 2.6845 | 5.6413 | 6.9403 | 7.5493 | 61.2% |
| Histogram | 3.2722 | 3.2775 | 3.9317 | 3.6309 | 3.7160 | 9.9% |
| FIR | 1.7042 | 1.7023 | 10.7745 | 2.1324 | 8.8009 | 20.1% |
| Heapsort | 11.1797 | 11.1655 | 12.0479 | 13.9176 | 14.3909 | 19.7% |
| Gzip | 62.1607 | 62.1109 | 183.8613 | 161.6793 | 150.7974 | 58.8% |
| Composite | 0.9252 | 0.9245 | 3.6292 | 1.2150 | 3.5758 | 23.9% |
| JSON scan | 4.0301 | 4.0254 | 14.3504 | 13.8570 | 16.5691 | 70.9% |
| Varints | 3.5408 | 3.5021 | 5.9705 | 4.1267 | 4.7825 | 14.2% |
| Lookup | 3.6359 | 3.6231 | 4.3812 | 4.1538 | 5.0848 | 12.5% |
| Fluid | 13.2013 | 13.2078 | 19.6864 | 16.7005 | 16.5357 | 20.2% |
| Q8 dot | 0.1145 | 0.1142 | 0.5190 | 0.1174 | 0.1171 | 2.2% |
| Sobel | 0.6015 | 0.6751 | 3.8442 | 3.6137 | 3.5389 | 83.0% |
| Block SAD | 0.1129 | 0.1139 | 0.1723 | 0.2583 | 0.1308 | 13.6% |
| NGINX hash | 1.5857 | 1.5922 | 3.9796 | 3.4566 | 3.7414 | 54.1% |
| NGINX escape | 1.8248 | 2.1942 | 4.3460 | 4.7166 | 5.0268 | 61.3% |

## NGINX escape

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 53.5% | 61.3% | 56.4% | 63.7% | 16.8% |
| Cycles | 53.5% | 61.4% | 56.4% | 63.7% | 16.9% |
| Instructions | 55.4% | 57.4% | 66.4% | 68.0% | 4.6% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,633 | 8,636 | 18,158 | 22,319 | 24,243 |
| Histogram | 10,054 | 10,051 | 12,080 | 11,136 | 11,403 |
| FIR | 5,459 | 5,459 | 34,527 | 6,823 | 28,059 |
| Heapsort | 35,606 | 35,559 | 38,274 | 44,414 | 45,767 |
| Gzip | 199,885 | 200,008 | 590,669 | 521,204 | 484,326 |
| Composite | 2,845 | 2,845 | 11,221 | 3,746 | 11,015 |
| JSON scan | 12,521 | 12,523 | 44,329 | 42,910 | 51,447 |
| Varints | 11,103 | 10,927 | 18,688 | 12,869 | 14,890 |
| Lookup | 11,337 | 11,332 | 13,707 | 12,990 | 15,900 |
| Fluid | 40,855 | 40,843 | 60,962 | 51,624 | 51,148 |
| Q8 dot | 353 | 353 | 1,600 | 362 | 361 |
| Sobel | 1,798 | 2,018 | 11,484 | 10,853 | 10,603 |
| Block SAD | 359 | 362 | 548 | 822 | 416 |
| NGINX hash | 5,031 | 5,059 | 12,670 | 11,000 | 11,887 |
| NGINX escape | 5,612 | 6,751 | 13,386 | 14,519 | 15,478 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,666 | 67,664 | 92,647 | 145,897 | 147,951 |
| Histogram | 69,529 | 69,528 | 82,175 | 82,094 | 90,288 |
| FIR | 26,850 | 26,849 | 249,057 | 37,818 | 232,701 |
| Heapsort | 169,010 | 168,992 | 176,108 | 169,227 | 206,675 |
| Gzip | 654,670 | 654,626 | 1,543,558 | 1,769,044 | 1,662,065 |
| Composite | 14,910 | 14,909 | 67,664 | 19,001 | 67,656 |
| JSON scan | 51,739 | 51,738 | 184,253 | 247,411 | 212,103 |
| Varints | 54,469 | 54,468 | 102,629 | 103,724 | 107,927 |
| Lookup | 59,006 | 59,003 | 67,032 | 64,814 | 73,718 |
| Fluid | 310,063 | 310,062 | 415,385 | 341,245 | 337,109 |
| Q8 dot | 1,638 | 1,639 | 10,003 | 2,831 | 2,835 |
| Sobel | 11,503 | 13,176 | 100,764 | 100,785 | 92,696 |
| Block SAD | 1,719 | 1,720 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,669 | 42,670 | 68,083 | 73,526 | 77,624 |
| NGINX escape | 42,127 | 44,178 | 123,550 | 98,970 | 131,453 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.46 | 0.35 | 0.66 | 0.62 | 0.43 |
| Histogram | 0.37 | 0.35 | 0.40 | 0.22 | 0.30 |
| FIR | 0.93 | 0.97 | 0.97 | 0.76 | 0.66 |
| Heapsort | 0.16 | 0.28 | 0.43 | 0.49 | 0.27 |
| Gzip | 0.80 | 0.52 | 0.95 | 0.83 | 0.89 |
| Composite | 0.60 | 0.85 | 0.91 | 0.52 | 0.64 |
| JSON scan | 1.38 | 1.51 | 1.31 | 2.28 | 1.65 |
| Varints | 0.49 | 0.71 | 0.76 | 0.97 | 0.78 |
| Lookup | 0.16 | 0.28 | 0.28 | 0.33 | 0.05 |
| Fluid | 0.48 | 0.51 | 0.46 | 0.58 | 0.56 |
| Q8 dot | 0.88 | 1.04 | 0.90 | 0.92 | 0.88 |
| Sobel | 1.43 | 1.16 | 1.19 | 1.36 | 1.11 |
| Block SAD | 0.76 | 0.81 | 0.72 | 0.67 | 0.71 |
| NGINX hash | 0.56 | 0.39 | 0.58 | 0.40 | 0.51 |
| NGINX escape | 0.55 | 0.40 | 0.58 | 0.33 | 0.40 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.959 | 99.957 | 99.966 | 99.958 | 99.956 |
| Histogram | 99.946 | 99.950 | 99.942 | 99.941 | 99.945 |
| FIR | 99.938 | 99.938 | 99.935 | 99.936 | 99.943 |
| Heapsort | 99.934 | 99.936 | 99.938 | 99.949 | 99.930 |
| Gzip | 99.954 | 99.952 | 99.962 | 99.960 | 99.955 |
| Composite | 99.941 | 99.941 | 99.937 | 99.943 | 99.936 |
| JSON scan | 99.936 | 99.933 | 99.943 | 99.945 | 99.945 |
| Varints | 99.956 | 99.954 | 99.960 | 99.947 | 99.950 |
| Lookup | 99.955 | 99.962 | 99.967 | 99.957 | 99.964 |
| Fluid | 99.931 | 99.935 | 99.937 | 99.931 | 99.937 |
| Q8 dot | 99.959 | 99.952 | 99.953 | 99.950 | 99.948 |
| Sobel | 99.958 | 99.954 | 99.948 | 99.950 | 99.944 |
| Block SAD | 99.901 | 99.909 | 99.890 | 99.910 | 99.900 |
| NGINX hash | 99.920 | 99.920 | 99.918 | 99.907 | 99.914 |
| NGINX escape | 99.923 | 99.927 | 99.915 | 99.924 | 99.928 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 56.0 | 59.0 | 61.6 | 58.1 | 59.4 |
| Histogram | 54.6 | 55.9 | 58.2 | 54.8 | 57.4 |
| FIR | 57.6 | 59.3 | 53.7 | 55.0 | 57.9 |
| Heapsort | 51.3 | 53.9 | 53.2 | 54.5 | 50.1 |
| Gzip | 52.9 | 56.5 | 56.4 | 56.6 | 57.9 |
| Composite | 47.3 | 49.5 | 48.3 | 49.9 | 47.4 |
| JSON scan | 46.8 | 46.3 | 49.0 | 49.9 | 49.0 |
| Varints | 54.9 | 50.2 | 53.8 | 49.5 | 51.4 |
| Lookup | 51.2 | 50.1 | 53.2 | 50.2 | 51.4 |
| Fluid | 55.3 | 55.3 | 53.6 | 52.7 | 54.1 |
| Q8 dot | 78.6 | 75.1 | 80.2 | 74.3 | 74.2 |
| Sobel | 70.5 | 69.6 | 69.1 | 64.2 | 69.0 |
| Block SAD | 55.7 | 53.7 | 50.3 | 53.9 | 52.8 |
| NGINX hash | 58.5 | 57.5 | 58.2 | 56.2 | 57.2 |
| NGINX escape | 61.5 | 61.4 | 59.0 | 62.8 | 63.2 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.9752 | 2.9569 | 6.0553 | 7.6067 | 8.3283 |
| Histogram | 3.5578 | 3.5584 | 4.2693 | 3.9760 | 4.0551 |
| FIR | 1.9521 | 1.9441 | 12.3808 | 2.4306 | 9.9275 |
| Heapsort | 12.5162 | 12.5548 | 13.5630 | 15.4446 | 16.3609 |
| Gzip | 67.4124 | 67.3492 | 199.4935 | 176.8328 | 165.8192 |
| Composite | 1.0024 | 1.0037 | 4.0566 | 1.3080 | 3.9960 |
| JSON scan | 4.4255 | 4.4067 | 15.2983 | 14.6970 | 17.1728 |
| Varints | 3.8248 | 3.8048 | 6.3193 | 4.5552 | 5.2843 |
| Lookup | 4.0290 | 4.0525 | 4.7753 | 4.6361 | 5.5330 |
| Fluid | 15.7748 | 15.6991 | 23.1571 | 19.6611 | 19.3631 |
| Q8 dot | 0.1213 | 0.1207 | 0.5496 | 0.1268 | 0.1262 |
| Sobel | 0.6612 | 0.7441 | 4.2988 | 4.0572 | 3.9990 |
| Block SAD | 0.1207 | 0.1218 | 0.1873 | 0.2758 | 0.1409 |
| NGINX hash | 1.7585 | 1.7570 | 4.3331 | 3.8598 | 4.1660 |
| NGINX escape | 2.0380 | 2.4341 | 4.8822 | 5.1708 | 5.5766 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 113.95 | 112.95 | 515.96 | 116.80 | 116.70 |
| 2 | 115.76 | 115.24 | 524.51 | 118.81 | 118.27 |
| 3 | 115.40 | 115.57 | 525.00 | 118.80 | 118.35 |
| 4 | 115.20 | 115.33 | 521.74 | 118.20 | 117.90 |
| 5 | 116.30 | 116.44 | 528.08 | 119.45 | 119.12 |
| 6 | 112.01 | 110.96 | 505.31 | 114.92 | 114.13 |
| 7 | 114.75 | 113.89 | 518.22 | 117.27 | 117.16 |
| 8 | 114.34 | 114.54 | 519.74 | 117.57 | 117.03 |
| 9 | 110.85 | 110.28 | 500.03 | 113.53 | 113.66 |
| 10 | 113.39 | 113.75 | 515.15 | 116.75 | 116.21 |
| P-core median | 114.54 | 114.22 | 518.98 | 117.42 | 117.09 |
| Median including migrations | 121.27 | 120.66 | 549.61 | 126.79 | 126.21 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 122.64 | 359.90 | 1.27 | 96.627 |
| Prior FTFTLC | 122.36 | 359.21 | 0.92 | 97.034 |
| FTLC | 555.24 | 1630.37 | 0.83 | 96.799 |
| Clang | 127.32 | 372.97 | 0.48 | 97.773 |
| GCC | 126.17 | 368.83 | 0.92 | 97.116 |

## Short dot-product regression test

This [separate test](short.c) calls a function with a maximum of 15 blocks once for each length 1 through 15. Each reported unit covers 15 calls and 120 dot products. The standard Q8 benchmark always uses 256 blocks. All ten intervals in [this control](short.json) are included, regardless of core placement.

| Driver | CPU ns | Cycles | Instructions | P-core instructions |
|---|---:|---:|---:|---:|
| PR #8 | 79.72 | 229.3 | 1,987.8 | 89.83% |
| FTFTLC | 68.47 | 196.0 | 1,333.8 | 88.16% |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 57.4 | 57.9 | 55.8 | 55.8 | 57.6 |
| [Histogram](histogram.json.gz) | 56.6 | 57.0 | 57.0 | 57.9 | 58.0 |
| [FIR](fir.json.gz) | 46.8 | 47.4 | 48.2 | 45.2 | 45.7 |
| [Heapsort](heapsort.json.gz) | 48.1 | 48.3 | 47.3 | 45.6 | 48.4 |
| [Gzip](gzip.json.gz) | 56.2 | 57.2 | 55.6 | 55.2 | 56.4 |
| [Composite](composite.json.gz) | 50.5 | 50.6 | 51.4 | 48.7 | 52.4 |
| [JSON scan](structural.json.gz) | 48.1 | 48.1 | 45.6 | 46.4 | 44.0 |
| [Varints](varints.json.gz) | 53.5 | 52.7 | 53.8 | 53.9 | 54.1 |
| [Lookup](lookup.json.gz) | 56.2 | 56.6 | 56.8 | 56.9 | 56.9 |
| [Fluid](fluid.json.gz) | 43.1 | 44.5 | 43.3 | 42.1 | 41.9 |
| [Q8 dot](q8.json.gz) | 61.5 | 58.8 | 61.2 | 62.9 | 60.0 |
| [Sobel](sobel.json.gz) | 47.4 | 46.8 | 49.1 | 46.3 | 45.3 |
| [Block SAD](sad.json.gz) | 43.8 | 42.9 | 43.5 | 41.6 | 42.5 |
| [NGINX hash](nginx_hash.json.gz) | 44.7 | 46.2 | 44.4 | 44.8 | 45.7 |
| [NGINX escape](nginx_escape.json.gz) | 44.5 | 45.0 | 45.7 | 42.3 | 42.7 |
