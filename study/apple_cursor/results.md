# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #22. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 316,960 of 552,254 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6960 | 2.7027 | 5.6250 | 6.9488 | 7.5632 | 61.2% |
| Histogram | 3.2437 | 3.2393 | 3.8680 | 3.5635 | 3.6528 | 9.0% |
| FIR | 1.8050 | 1.8057 | 11.3918 | 2.2497 | 9.2840 | 19.8% |
| Heapsort | 11.8851 | 11.8920 | 12.7955 | 14.8443 | 15.3065 | 19.9% |
| Gzip | 65.5022 | 65.3399 | 193.4376 | 171.1450 | 159.0852 | 58.8% |
| Composite | 0.4700 | 0.4710 | 3.6822 | 1.2281 | 3.6051 | 61.7% |
| JSON scan | 4.0219 | 4.0197 | 14.0741 | 13.6765 | 16.3362 | 70.6% |
| Varints | 3.6361 | 3.6776 | 6.1942 | 4.2531 | 4.9804 | 14.5% |
| Lookup | 3.0759 | 3.2083 | 4.5449 | 4.3057 | 5.2823 | 28.6% |
| Fluid | 13.9231 | 13.8972 | 20.7376 | 17.5503 | 17.4349 | 20.1% |
| Q8 dot | 0.1066 | 0.1070 | 0.4899 | 0.1132 | 0.1116 | 4.5% |
| Sobel | 0.6198 | 0.6215 | 4.0065 | 3.7781 | 3.7080 | 83.3% |
| Block SAD | 0.1244 | 0.1242 | 0.1899 | 0.2852 | 0.1443 | 13.8% |
| NGINX hash | 1.7983 | 1.7789 | 4.4211 | 3.8191 | 4.1438 | 52.9% |
| NGINX escape | 1.1247 | 1.1277 | 4.7265 | 5.1386 | 5.4876 | 78.1% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.7% | 61.7% | 86.9% | 87.0% | 0.2% |
| Cycles | 61.8% | 61.8% | 87.0% | 87.0% | 0.0% |
| Instructions | 66.6% | 66.7% | 90.6% | 90.6% | 0.1% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,606 | 8,605 | 18,089 | 22,304 | 24,267 |
| Histogram | 10,130 | 10,123 | 12,079 | 11,131 | 11,407 |
| FIR | 5,458 | 5,456 | 34,502 | 6,825 | 28,034 |
| Heapsort | 35,416 | 35,448 | 38,165 | 44,197 | 45,523 |
| Gzip | 198,942 | 198,269 | 588,966 | 520,039 | 481,875 |
| Composite | 1,428 | 1,428 | 11,213 | 3,739 | 10,988 |
| JSON scan | 12,523 | 12,565 | 44,048 | 42,588 | 51,120 |
| Varints | 10,898 | 11,050 | 18,635 | 12,800 | 14,973 |
| Lookup | 9,230 | 9,660 | 13,696 | 12,969 | 15,903 |
| Fluid | 40,777 | 40,797 | 60,879 | 51,529 | 51,076 |
| Q8 dot | 347 | 347 | 1,602 | 363 | 362 |
| Sobel | 1,780 | 1,780 | 11,507 | 10,851 | 10,631 |
| Block SAD | 358 | 358 | 548 | 822 | 416 |
| NGINX hash | 5,127 | 5,101 | 12,636 | 10,936 | 11,848 |
| NGINX escape | 3,173 | 3,172 | 13,323 | 14,502 | 15,468 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,664 | 67,664 | 92,645 | 145,893 | 147,951 |
| Histogram | 69,525 | 69,524 | 82,171 | 82,087 | 90,284 |
| FIR | 26,846 | 26,847 | 249,033 | 37,816 | 232,684 |
| Heapsort | 168,968 | 168,974 | 176,072 | 169,184 | 206,623 |
| Gzip | 654,619 | 654,570 | 1,543,352 | 1,768,978 | 1,661,988 |
| Composite | 6,335 | 6,341 | 67,652 | 18,997 | 67,647 |
| JSON scan | 51,728 | 51,727 | 184,212 | 247,375 | 212,067 |
| Varints | 54,466 | 54,466 | 102,620 | 103,718 | 107,926 |
| Lookup | 44,710 | 49,270 | 67,032 | 64,809 | 73,716 |
| Fluid | 310,003 | 310,012 | 415,296 | 341,191 | 337,056 |
| Q8 dot | 1,274 | 1,274 | 10,005 | 2,832 | 2,836 |
| Sobel | 10,514 | 10,514 | 100,758 | 100,779 | 92,691 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,668 | 42,669 | 68,079 | 73,525 | 77,623 |
| NGINX escape | 17,668 | 17,667 | 123,536 | 98,955 | 131,437 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.79 | 0.89 | 0.83 | 0.91 | 0.77 |
| Histogram | 0.37 | 0.26 | 0.34 | 0.24 | 0.38 |
| FIR | 1.60 | 1.46 | 1.69 | 1.45 | 1.62 |
| Heapsort | 0.12 | 0.36 | 0.23 | 0.13 | 0.19 |
| Gzip | 0.76 | 0.73 | 0.89 | 0.60 | 0.44 |
| Composite | 0.30 | 0.50 | 0.44 | 0.69 | 0.43 |
| JSON scan | 0.69 | 1.14 | 0.85 | 1.13 | 0.77 |
| Varints | 0.42 | 0.86 | 0.72 | 0.55 | 0.54 |
| Lookup | 0.95 | 0.94 | 0.74 | 0.65 | 0.77 |
| Fluid | 0.40 | 0.33 | 0.32 | 0.43 | 0.33 |
| Q8 dot | 3.96 | 3.54 | 4.02 | 3.38 | 3.95 |
| Sobel | 0.40 | 0.81 | 0.61 | 0.62 | 0.66 |
| Block SAD | 0.68 | 0.52 | 0.95 | 0.51 | 0.59 |
| NGINX hash | 1.07 | 0.92 | 0.74 | 0.67 | 0.85 |
| NGINX escape | 0.61 | 0.70 | 0.35 | 0.41 | 0.41 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.941 | 99.937 | 99.946 | 99.939 | 99.935 |
| Histogram | 99.949 | 99.944 | 99.940 | 99.938 | 99.934 |
| FIR | 99.946 | 99.945 | 99.936 | 99.947 | 99.950 |
| Heapsort | 99.942 | 99.945 | 99.947 | 99.952 | 99.941 |
| Gzip | 99.947 | 99.948 | 99.958 | 99.952 | 99.950 |
| Composite | 99.958 | 99.958 | 99.951 | 99.959 | 99.946 |
| JSON scan | 99.945 | 99.945 | 99.956 | 99.951 | 99.953 |
| Varints | 99.950 | 99.944 | 99.952 | 99.944 | 99.943 |
| Lookup | 99.960 | 99.955 | 99.952 | 99.946 | 99.953 |
| Fluid | 99.942 | 99.939 | 99.951 | 99.947 | 99.945 |
| Q8 dot | 99.939 | 99.940 | 99.936 | 99.923 | 99.936 |
| Sobel | 99.945 | 99.950 | 99.939 | 99.938 | 99.944 |
| Block SAD | 99.960 | 99.958 | 99.955 | 99.959 | 99.955 |
| NGINX hash | 99.952 | 99.953 | 99.957 | 99.943 | 99.949 |
| NGINX escape | 99.949 | 99.958 | 99.954 | 99.954 | 99.957 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 55.7 | 54.5 | 58.1 | 55.9 | 55.7 |
| Histogram | 53.6 | 54.9 | 52.0 | 54.2 | 53.6 |
| FIR | 49.2 | 51.3 | 51.6 | 51.0 | 50.9 |
| Heapsort | 52.7 | 51.6 | 52.2 | 54.4 | 53.0 |
| Gzip | 57.3 | 57.8 | 59.5 | 61.3 | 58.0 |
| Composite | 58.3 | 57.9 | 57.8 | 57.9 | 56.3 |
| JSON scan | 54.7 | 56.0 | 57.8 | 55.5 | 58.5 |
| Varints | 57.7 | 53.5 | 54.8 | 54.0 | 54.1 |
| Lookup | 54.5 | 54.3 | 55.5 | 54.7 | 55.0 |
| Fluid | 59.1 | 58.2 | 58.3 | 56.5 | 55.6 |
| Q8 dot | 62.1 | 59.9 | 59.6 | 60.3 | 61.9 |
| Sobel | 59.0 | 58.4 | 58.4 | 57.2 | 55.1 |
| Block SAD | 62.9 | 64.0 | 59.6 | 63.6 | 57.0 |
| NGINX hash | 60.3 | 61.2 | 62.9 | 59.0 | 59.5 |
| NGINX escape | 70.2 | 72.6 | 70.6 | 68.6 | 69.9 |

## Changes from PR #22

Negative percentages indicate reductions from PR #22. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | -0.25% | +0.02% | 0.00% | 7/10 |
| Histogram | +0.14% | +0.06% | 0.00% | 3/10 |
| FIR | -0.04% | +0.03% | 0.00% | 6/10 |
| Heapsort | -0.06% | -0.09% | 0.00% | 7/10 |
| Gzip | +0.25% | +0.34% | +0.01% | 0/10 |
| Composite | -0.20% | -0.01% | -0.10% | 4/10 |
| JSON scan | +0.05% | -0.33% | 0.00% | 6/10 |
| Varints | -1.13% | -1.38% | 0.00% | 8/10 |
| Lookup | -4.13% | -4.45% | -9.26% | 10/10 |
| Fluid | +0.19% | -0.05% | 0.00% | 5/10 |
| Q8 dot | -0.39% | -0.01% | 0.00% | 8/10 |
| Sobel | -0.27% | +0.01% | 0.00% | 7/10 |
| Block SAD | +0.14% | +0.01% | 0.00% | 5/10 |
| NGINX hash | +1.09% | +0.51% | 0.00% | 3/10 |
| NGINX escape | -0.27% | +0.03% | 0.00% | 4/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.8664 | 2.8734 | 5.9035 | 7.3808 | 8.0168 |
| Histogram | 3.5556 | 3.5662 | 4.2869 | 3.9665 | 4.0775 |
| FIR | 2.0029 | 1.9833 | 12.5858 | 2.4868 | 10.1727 |
| Heapsort | 13.0111 | 12.9469 | 13.9330 | 15.8665 | 16.6203 |
| Gzip | 70.5919 | 69.9369 | 206.2875 | 183.1677 | 172.8833 |
| Composite | 0.5034 | 0.5019 | 4.0262 | 1.3047 | 3.9495 |
| JSON scan | 4.3116 | 4.3332 | 14.8725 | 14.3716 | 16.8939 |
| Varints | 3.8476 | 3.8704 | 6.4588 | 4.5686 | 5.3586 |
| Lookup | 3.2558 | 3.4213 | 4.8232 | 4.6145 | 5.5850 |
| Fluid | 14.9111 | 15.0678 | 22.2670 | 18.8065 | 18.7163 |
| Q8 dot | 0.1129 | 0.1128 | 0.5216 | 0.1206 | 0.1190 |
| Sobel | 0.6582 | 0.6576 | 4.3280 | 4.0555 | 3.9985 |
| Block SAD | 0.1322 | 0.1333 | 0.2053 | 0.3010 | 0.1551 |
| NGINX hash | 1.9277 | 1.9122 | 4.6788 | 4.1517 | 4.4532 |
| NGINX escape | 1.2515 | 1.2497 | 5.2542 | 5.5687 | 6.0019 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 60.2 | 62.3 | 57.4 | 58.1 | 59.8 |
| [Histogram](histogram.json.gz) | 56.4 | 55.2 | 55.2 | 55.6 | 54.8 |
| [FIR](fir.json.gz) | 56.4 | 56.1 | 55.3 | 54.7 | 54.1 |
| [Heapsort](heapsort.json.gz) | 57.1 | 57.7 | 57.3 | 56.0 | 59.4 |
| [Gzip](gzip.json.gz) | 57.3 | 59.2 | 57.4 | 57.7 | 58.2 |
| [Composite](composite.json.gz) | 57.1 | 58.1 | 59.9 | 57.7 | 59.3 |
| [JSON scan](structural.json.gz) | 60.1 | 58.7 | 56.8 | 56.8 | 55.9 |
| [Varints](varints.json.gz) | 56.2 | 55.1 | 54.7 | 57.9 | 55.6 |
| [Lookup](lookup.json.gz) | 60.1 | 60.6 | 58.1 | 60.4 | 60.8 |
| [Fluid](fluid.json.gz) | 62.5 | 62.1 | 62.1 | 61.4 | 60.1 |
| [Q8 dot](q8.json.gz) | 51.7 | 51.7 | 52.3 | 55.2 | 52.2 |
| [Sobel](sobel.json.gz) | 59.7 | 59.4 | 58.4 | 58.7 | 57.4 |
| [Block SAD](sad.json.gz) | 56.6 | 57.3 | 59.9 | 56.7 | 55.2 |
| [NGINX hash](nginx_hash.json.gz) | 57.6 | 58.4 | 57.3 | 57.7 | 59.6 |
| [NGINX escape](nginx_escape.json.gz) | 57.1 | 57.9 | 57.0 | 54.4 | 55.7 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #22 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 3.2413 | 3.3708 | 4.6913 | 4.4282 | 5.4594 | -3.84% | 54.1% |
| [Compositing](repeat/composite.json.gz) | 0.5026 | 0.5020 | 3.9634 | 1.3198 | 3.8694 | +0.13% | 55.8% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 1.3472 | 1.3490 | 3.0233 | 1.5617 | 3.5563 | -0.14% | 73.9% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 7.8890 | 8.0832 | 19.8389 | 20.7079 | 19.7806 | -2.40% | 94.1% |

## Foreground as output

This [separate check](inplace.c) uses the unchanged compositing function with its original input and writes the result over the foreground. Each batch includes one input restore. The first call produces opaque pixels, so later calls preserve them. Only the two FTFTLC builds ran together. These [batches](alias/composite.json.gz) are excluded from the standard charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #22 | 3.1916 | 3.1916 | 10,591 | 67,634 |
| FTFTLC | 0.4213 | 0.4213 | 1,419 | 6,324 |
