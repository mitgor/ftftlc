# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #26. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 315,889 of 652,532 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.7188 | 3.7246 | 7.8369 | 9.5331 | 10.4573 | 61.0% |
| Histogram | 4.3992 | 4.3968 | 5.2410 | 4.8107 | 4.9501 | 8.6% |
| FIR | 2.3749 | 2.3787 | 15.0928 | 2.9732 | 12.2896 | 20.1% |
| Heapsort | 14.7135 | 14.6813 | 15.8473 | 18.3714 | 18.9430 | 19.9% |
| Gzip | 82.7598 | 82.6611 | 243.5439 | 215.3549 | 200.0304 | 58.6% |
| Composite | 0.5971 | 0.6008 | 4.7036 | 1.5665 | 4.6190 | 61.9% |
| JSON scan | 5.0419 | 5.1097 | 17.8243 | 17.2643 | 20.7651 | 70.8% |
| Varints | 3.8169 | 3.7840 | 6.4468 | 4.4279 | 5.1664 | 13.8% |
| Lookup | 2.5655 | 2.7852 | 4.7897 | 4.5264 | 5.5351 | 43.3% |
| Fluid | 15.7810 | 15.7363 | 23.4590 | 19.8411 | 19.6540 | 19.7% |
| Q8 dot | 0.1499 | 0.1497 | 0.6913 | 0.1571 | 0.1569 | 4.5% |
| Sobel | 0.7331 | 0.7339 | 4.7225 | 4.4772 | 4.3686 | 83.2% |
| Block SAD | 0.1489 | 0.1490 | 0.2276 | 0.3406 | 0.1726 | 13.7% |
| NGINX hash | 2.1398 | 2.1499 | 5.2836 | 4.5669 | 4.9620 | 53.1% |
| NGINX escape | 1.4199 | 1.4225 | 5.9753 | 6.4782 | 6.9328 | 78.1% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.6% | 61.9% | 87.0% | 87.1% | 0.6% |
| Cycles | 61.8% | 62.0% | 87.1% | 87.1% | 0.4% |
| Instructions | 67.7% | 67.8% | 90.9% | 91.0% | 0.4% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,628 | 8,627 | 18,241 | 22,352 | 24,288 |
| Histogram | 10,148 | 10,148 | 12,104 | 11,159 | 11,428 |
| FIR | 5,465 | 5,468 | 34,559 | 6,826 | 28,080 |
| Heapsort | 35,544 | 35,495 | 38,253 | 44,327 | 45,801 |
| Gzip | 201,341 | 200,624 | 592,928 | 524,543 | 488,695 |
| Composite | 1,425 | 1,431 | 11,235 | 3,746 | 11,048 |
| JSON scan | 12,504 | 12,584 | 44,145 | 42,776 | 51,474 |
| Varints | 11,040 | 10,922 | 18,626 | 12,824 | 14,936 |
| Lookup | 7,348 | 7,988 | 13,733 | 12,994 | 15,944 |
| Fluid | 40,859 | 40,845 | 60,979 | 51,639 | 51,144 |
| Q8 dot | 347 | 347 | 1,603 | 363 | 362 |
| Sobel | 1,783 | 1,783 | 11,514 | 10,860 | 10,628 |
| Block SAD | 359 | 359 | 549 | 823 | 416 |
| NGINX hash | 5,107 | 5,134 | 12,659 | 10,936 | 11,866 |
| NGINX escape | 3,181 | 3,181 | 13,327 | 14,548 | 15,507 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,674 | 67,675 | 92,673 | 145,923 | 147,976 |
| Histogram | 69,541 | 69,538 | 82,191 | 82,107 | 90,303 |
| FIR | 26,855 | 26,855 | 249,075 | 37,826 | 232,725 |
| Heapsort | 169,020 | 169,009 | 176,109 | 169,234 | 206,688 |
| Gzip | 654,890 | 654,830 | 1,544,033 | 1,769,715 | 1,662,559 |
| Composite | 6,119 | 6,145 | 67,668 | 19,003 | 67,660 |
| JSON scan | 51,736 | 51,736 | 184,246 | 247,403 | 212,118 |
| Varints | 54,465 | 54,466 | 102,628 | 103,724 | 107,924 |
| Lookup | 41,884 | 42,272 | 67,041 | 64,823 | 73,735 |
| Fluid | 310,067 | 310,060 | 415,391 | 341,274 | 337,121 |
| Q8 dot | 1,275 | 1,275 | 10,006 | 2,832 | 2,836 |
| Sobel | 10,516 | 10,516 | 100,774 | 100,795 | 92,706 |
| Block SAD | 1,720 | 1,720 | 3,409 | 4,114 | 2,005 |
| NGINX hash | 42,677 | 42,678 | 68,098 | 73,542 | 77,641 |
| NGINX escape | 17,677 | 17,677 | 123,571 | 98,998 | 131,480 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.06 | 0.97 | 1.09 | 1.06 | 1.16 |
| Histogram | 0.95 | 0.99 | 1.11 | 1.32 | 1.27 |
| FIR | 0.83 | 0.93 | 0.86 | 0.80 | 0.96 |
| Heapsort | 0.46 | 0.57 | 0.57 | 0.52 | 0.40 |
| Gzip | 0.55 | 0.61 | 0.33 | 0.58 | 0.30 |
| Composite | 0.88 | 0.87 | 0.92 | 1.12 | 0.78 |
| JSON scan | 2.14 | 1.62 | 1.70 | 1.50 | 1.58 |
| Varints | 1.56 | 1.65 | 1.77 | 1.92 | 2.15 |
| Lookup | 1.06 | 1.90 | 1.15 | 1.10 | 0.84 |
| Fluid | 1.36 | 1.72 | 1.65 | 2.04 | 1.84 |
| Q8 dot | 1.24 | 0.96 | 0.83 | 1.30 | 0.87 |
| Sobel | 0.43 | 0.37 | 0.26 | 0.71 | 0.40 |
| Block SAD | 0.19 | 0.63 | 0.33 | 0.74 | 0.67 |
| NGINX hash | 0.25 | 0.46 | 0.36 | 0.40 | 0.47 |
| NGINX escape | 0.99 | 1.16 | 0.92 | 1.28 | 0.94 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.937 | 99.937 | 99.945 | 99.937 | 99.941 |
| Histogram | 99.934 | 99.937 | 99.924 | 99.917 | 99.923 |
| FIR | 99.933 | 99.933 | 99.931 | 99.935 | 99.941 |
| Heapsort | 99.916 | 99.925 | 99.928 | 99.933 | 99.914 |
| Gzip | 99.932 | 99.927 | 99.939 | 99.930 | 99.932 |
| Composite | 99.934 | 99.938 | 99.928 | 99.941 | 99.929 |
| JSON scan | 99.940 | 99.933 | 99.943 | 99.940 | 99.944 |
| Varints | 99.947 | 99.949 | 99.955 | 99.940 | 99.942 |
| Lookup | 99.942 | 99.949 | 99.941 | 99.940 | 99.947 |
| Fluid | 99.925 | 99.932 | 99.933 | 99.929 | 99.937 |
| Q8 dot | 99.943 | 99.943 | 99.940 | 99.921 | 99.936 |
| Sobel | 99.940 | 99.942 | 99.938 | 99.933 | 99.934 |
| Block SAD | 99.945 | 99.948 | 99.940 | 99.944 | 99.945 |
| NGINX hash | 99.944 | 99.951 | 99.954 | 99.944 | 99.944 |
| NGINX escape | 99.942 | 99.941 | 99.935 | 99.943 | 99.945 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 57.2 | 54.7 | 54.7 | 54.0 | 54.7 |
| Histogram | 55.0 | 55.6 | 55.5 | 54.3 | 53.4 |
| FIR | 55.7 | 52.9 | 52.9 | 55.4 | 55.9 |
| Heapsort | 47.7 | 46.4 | 48.4 | 46.0 | 43.7 |
| Gzip | 48.1 | 48.5 | 50.2 | 46.4 | 48.5 |
| Composite | 47.8 | 46.7 | 46.8 | 48.7 | 47.9 |
| JSON scan | 49.8 | 48.0 | 50.8 | 48.0 | 49.1 |
| Varints | 53.0 | 55.8 | 51.3 | 54.4 | 50.4 |
| Lookup | 46.4 | 48.3 | 48.1 | 48.7 | 50.3 |
| Fluid | 54.1 | 57.0 | 54.2 | 56.1 | 55.0 |
| Q8 dot | 53.6 | 55.9 | 56.1 | 52.5 | 52.9 |
| Sobel | 59.0 | 59.2 | 57.4 | 57.9 | 58.1 |
| Block SAD | 57.4 | 59.3 | 54.3 | 58.7 | 57.0 |
| NGINX hash | 65.3 | 64.5 | 66.7 | 65.0 | 63.2 |
| NGINX escape | 83.8 | 81.7 | 80.8 | 83.0 | 81.7 |

## Changes from PR #26

Negative percentages indicate reductions from PR #26. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | -0.16% | +0.01% | 0.00% | 6/10 |
| Histogram | +0.06% | 0.00% | 0.00% | 5/10 |
| FIR | -0.16% | -0.05% | 0.00% | 7/10 |
| Heapsort | +0.22% | +0.14% | +0.01% | 3/10 |
| Gzip | +0.12% | +0.36% | +0.01% | 2/10 |
| Composite | -0.62% | -0.39% | -0.43% | 9/10 |
| JSON scan | -1.33% | -0.63% | 0.00% | 10/10 |
| Varints | +0.87% | +1.09% | 0.00% | 1/10 |
| Lookup | -7.89% | -8.02% | -0.92% | 10/10 |
| Fluid | +0.28% | +0.03% | 0.00% | 4/10 |
| Q8 dot | +0.12% | -0.01% | 0.00% | 7/10 |
| Sobel | -0.10% | 0.00% | 0.00% | 4/10 |
| Block SAD | -0.04% | -0.04% | 0.00% | 6/10 |
| NGINX hash | -0.47% | -0.53% | 0.00% | 9/10 |
| NGINX escape | -0.18% | 0.00% | 0.00% | 2/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 4.0030 | 4.0044 | 8.1494 | 10.2176 | 11.2041 |
| Histogram | 4.7978 | 4.7914 | 5.7825 | 5.3392 | 5.4909 |
| FIR | 2.6048 | 2.5996 | 16.6011 | 3.2512 | 13.2887 |
| Heapsort | 16.0147 | 16.0241 | 17.1091 | 19.3375 | 20.6374 |
| Gzip | 89.3573 | 88.9766 | 259.9455 | 231.5304 | 220.0373 |
| Composite | 0.6285 | 0.6312 | 5.1231 | 1.6357 | 5.0543 |
| JSON scan | 5.4091 | 5.4396 | 18.5219 | 17.8837 | 20.9608 |
| Varints | 4.0454 | 3.9930 | 6.6965 | 4.7504 | 5.5523 |
| Lookup | 2.7612 | 2.9841 | 5.0304 | 4.8292 | 5.8499 |
| Fluid | 16.9857 | 16.9391 | 25.1406 | 21.1353 | 20.9790 |
| Q8 dot | 0.1576 | 0.1572 | 0.7255 | 0.1723 | 0.1669 |
| Sobel | 0.7720 | 0.7715 | 5.0552 | 4.7619 | 4.6637 |
| Block SAD | 0.1549 | 0.1548 | 0.2410 | 0.3509 | 0.1802 |
| NGINX hash | 2.2402 | 2.2617 | 5.4744 | 4.8860 | 5.2562 |
| NGINX escape | 1.5327 | 1.5344 | 6.4851 | 6.8889 | 7.4114 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 48.5 | 48.2 | 46.8 | 46.4 | 48.0 |
| [Histogram](histogram.json.gz) | 43.0 | 43.5 | 43.2 | 43.3 | 44.4 |
| [FIR](fir.json.gz) | 45.8 | 46.1 | 46.0 | 44.7 | 44.1 |
| [Heapsort](heapsort.json.gz) | 44.8 | 45.6 | 46.2 | 45.7 | 46.3 |
| [Gzip](gzip.json.gz) | 48.1 | 46.4 | 45.4 | 44.6 | 45.0 |
| [Composite](composite.json.gz) | 46.0 | 47.5 | 49.8 | 46.3 | 48.4 |
| [JSON scan](structural.json.gz) | 48.6 | 48.7 | 47.9 | 46.9 | 45.7 |
| [Varints](varints.json.gz) | 54.0 | 54.3 | 53.8 | 55.4 | 56.7 |
| [Lookup](lookup.json.gz) | 58.9 | 59.3 | 58.8 | 59.4 | 58.1 |
| [Fluid](fluid.json.gz) | 51.8 | 53.5 | 51.3 | 51.6 | 51.5 |
| [Q8 dot](q8.json.gz) | 46.3 | 47.6 | 45.4 | 48.3 | 45.9 |
| [Sobel](sobel.json.gz) | 49.8 | 50.5 | 51.7 | 50.4 | 50.1 |
| [Block SAD](sad.json.gz) | 49.8 | 49.5 | 49.7 | 49.0 | 47.6 |
| [NGINX hash](nginx_hash.json.gz) | 51.9 | 52.4 | 51.8 | 53.3 | 50.8 |
| [NGINX escape](nginx_escape.json.gz) | 43.8 | 44.3 | 45.2 | 43.9 | 43.9 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #26 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 3.1020 | 3.4456 | 5.6494 | 5.3474 | 6.5654 | -9.97% | 42.1% |
| [Compositing](repeat/composite.json.gz) | 0.5742 | 0.5733 | 4.5339 | 1.5060 | 4.4334 | +0.15% | 51.1% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 1.5133 | 1.5098 | 3.4869 | 1.8135 | 4.0885 | +0.23% | 77.9% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 9.2024 | 9.2728 | 23.7393 | 24.6063 | 23.4469 | -0.76% | 92.9% |

## Foreground as output

This [separate check](../apple_cursor/inplace.c) uses the unchanged compositing function with its original input and writes the result over the foreground. Each batch includes one input restore. The first call produces opaque pixels, so later calls preserve them. Only the two FTFTLC builds ran together. These [batches](alias/composite.json.gz) are excluded from the standard charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #26 | 0.5025 | 0.5025 | 1,419 | 6,133 |
| FTFTLC | 0.5027 | 0.5027 | 1,419 | 6,107 |

## Output 16 pixels into the background

The [extra check](forward.c) uses the unchanged kernel and standard 2,048 pixels. Each output becomes the background input 16 pixels later. The [driver](forward.py) reconstructs that dependency in scalar order and checks the output. Each batch includes one input restore. The [two-worker measurements](forward/run.json) and [raw batches](forward/composite.json.gz) are separate from the main charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #26 | 3.3414 | 3.3414 | 10,732 | 67,633 |
| FTFTLC | 0.9644 | 0.9644 | 3,096 | 6,108 |
