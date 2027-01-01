# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #16. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 311,584 of 511,518 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.3490 | 2.3478 | 4.9515 | 6.0717 | 6.5731 | 61.3% |
| Histogram | 2.7723 | 2.7409 | 3.2846 | 3.0592 | 3.1677 | 9.4% |
| FIR | 1.4911 | 1.4902 | 9.6663 | 1.8616 | 7.7106 | 19.9% |
| Heapsort | 9.5091 | 9.5184 | 10.3115 | 11.9013 | 12.2015 | 20.1% |
| Gzip | 51.8462 | 52.0074 | 153.2595 | 136.3205 | 125.4831 | 58.7% |
| Composite | 0.4418 | 0.8805 | 3.5032 | 1.1542 | 3.4518 | 61.7% |
| JSON scan | 3.7391 | 3.7237 | 13.0375 | 12.7437 | 15.2172 | 70.7% |
| Varints | 3.3806 | 3.3382 | 5.6659 | 3.9208 | 4.5074 | 13.8% |
| Lookup | 3.4978 | 3.4980 | 4.1530 | 3.9429 | 4.8147 | 11.3% |
| Fluid | 12.7801 | 12.7955 | 19.0779 | 16.1377 | 15.9318 | 19.8% |
| Q8 dot | 0.1016 | 0.1031 | 0.4722 | 0.1092 | 0.1074 | 5.4% |
| Sobel | 0.6132 | 0.6140 | 3.9500 | 3.7403 | 3.6420 | 83.2% |
| Block SAD | 0.1260 | 0.1257 | 0.1920 | 0.2873 | 0.1459 | 13.7% |
| NGINX hash | 1.7723 | 1.7626 | 4.3725 | 3.7878 | 4.1039 | 53.2% |
| NGINX escape | 1.1289 | 1.1298 | 4.7728 | 5.1703 | 5.5063 | 78.2% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 23.7% | 61.7% | 74.5% | 87.2% | 49.8% |
| Cycles | 24.1% | 61.9% | 74.1% | 87.0% | 49.8% |
| Instructions | 21.5% | 51.2% | 78.0% | 86.3% | 37.8% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,606 | 8,578 | 18,256 | 22,273 | 24,204 |
| Histogram | 10,060 | 10,054 | 12,045 | 11,119 | 11,398 |
| FIR | 5,450 | 5,454 | 35,007 | 6,808 | 28,163 |
| Heapsort | 35,050 | 34,986 | 37,975 | 44,030 | 45,005 |
| Gzip | 196,632 | 197,437 | 582,016 | 515,748 | 475,823 |
| Composite | 1,424 | 2,835 | 11,200 | 3,732 | 10,948 |
| JSON scan | 12,593 | 12,491 | 44,065 | 42,912 | 51,141 |
| Varints | 10,987 | 10,948 | 18,629 | 12,847 | 14,733 |
| Lookup | 11,600 | 11,535 | 13,658 | 12,939 | 15,833 |
| Fluid | 40,701 | 40,700 | 60,735 | 51,439 | 50,959 |
| Q8 dot | 346 | 346 | 1,599 | 362 | 361 |
| Sobel | 1,780 | 1,780 | 11,464 | 10,814 | 10,588 |
| Block SAD | 358 | 358 | 548 | 822 | 416 |
| NGINX hash | 5,113 | 5,079 | 12,654 | 10,944 | 11,860 |
| NGINX escape | 3,179 | 3,179 | 13,385 | 14,534 | 15,533 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,644 | 67,644 | 92,606 | 145,840 | 147,893 |
| Histogram | 69,502 | 69,501 | 82,143 | 82,060 | 90,256 |
| FIR | 26,835 | 26,836 | 248,953 | 37,800 | 232,621 |
| Heapsort | 168,884 | 168,883 | 175,975 | 169,084 | 206,502 |
| Gzip | 654,257 | 654,251 | 1,542,424 | 1,768,037 | 1,661,088 |
| Composite | 9,276 | 14,902 | 67,637 | 18,992 | 67,631 |
| JSON scan | 51,703 | 51,704 | 184,136 | 247,296 | 211,986 |
| Varints | 54,443 | 54,444 | 102,587 | 103,695 | 107,893 |
| Lookup | 54,853 | 58,983 | 67,006 | 64,787 | 73,690 |
| Fluid | 309,944 | 309,949 | 415,213 | 341,115 | 336,973 |
| Q8 dot | 1,274 | 1,274 | 10,001 | 2,831 | 2,835 |
| Sobel | 10,514 | 10,514 | 100,755 | 100,777 | 92,692 |
| Block SAD | 1,719 | 1,719 | 3,408 | 4,113 | 2,005 |
| NGINX hash | 42,669 | 42,670 | 68,084 | 73,528 | 77,628 |
| NGINX escape | 17,671 | 17,671 | 123,548 | 98,968 | 131,459 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.77 | 0.83 | 0.93 | 0.83 | 0.76 |
| Histogram | 3.28 | 3.14 | 3.37 | 3.43 | 2.57 |
| FIR | 0.63 | 0.87 | 1.77 | 1.00 | 0.81 |
| Heapsort | 2.57 | 1.63 | 3.03 | 3.44 | 2.14 |
| Gzip | 3.96 | 3.67 | 4.03 | 4.21 | 4.12 |
| Composite | 0.51 | 0.54 | 0.59 | 0.78 | 0.65 |
| JSON scan | 1.55 | 1.15 | 0.74 | 0.73 | 1.03 |
| Varints | 1.30 | 0.61 | 0.64 | 0.31 | 0.55 |
| Lookup | 1.81 | 2.61 | 2.73 | 2.86 | 2.61 |
| Fluid | 1.13 | 1.04 | 1.22 | 1.35 | 1.04 |
| Q8 dot | 4.66 | 5.10 | 4.81 | 4.43 | 3.78 |
| Sobel | 2.53 | 2.79 | 2.91 | 3.04 | 3.37 |
| Block SAD | 0.58 | 0.46 | 0.77 | 0.91 | 0.63 |
| NGINX hash | 0.51 | 0.50 | 0.47 | 0.45 | 0.38 |
| NGINX escape | 0.96 | 0.68 | 0.75 | 0.71 | 0.68 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.998 | 99.997 | 99.998 | 99.997 | 99.998 |
| Histogram | 99.996 | 99.996 | 99.997 | 99.996 | 99.996 |
| FIR | 99.994 | 99.994 | 99.994 | 99.995 | 99.994 |
| Heapsort | 99.994 | 99.994 | 99.994 | 99.995 | 99.994 |
| Gzip | 99.975 | 99.975 | 99.976 | 99.978 | 99.978 |
| Composite | 99.963 | 99.962 | 99.959 | 99.966 | 99.960 |
| JSON scan | 99.959 | 99.959 | 99.957 | 99.963 | 99.964 |
| Varints | 99.957 | 99.958 | 99.959 | 99.952 | 99.953 |
| Lookup | 99.963 | 99.962 | 99.957 | 99.961 | 99.960 |
| Fluid | 99.968 | 99.964 | 99.965 | 99.968 | 99.965 |
| Q8 dot | 99.987 | 99.988 | 99.985 | 99.984 | 99.984 |
| Sobel | 99.944 | 99.946 | 99.940 | 99.938 | 99.933 |
| Block SAD | 99.943 | 99.944 | 99.937 | 99.944 | 99.939 |
| NGINX hash | 99.943 | 99.941 | 99.948 | 99.932 | 99.931 |
| NGINX escape | 99.929 | 99.916 | 99.923 | 99.932 | 99.922 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 98.9 | 98.8 | 99.0 | 98.9 | 99.0 |
| Histogram | 99.1 | 99.0 | 99.2 | 98.9 | 99.0 |
| FIR | 99.2 | 99.0 | 99.3 | 99.0 | 98.9 |
| Heapsort | 99.3 | 98.9 | 99.3 | 99.3 | 99.2 |
| Gzip | 93.9 | 94.1 | 94.6 | 94.2 | 94.5 |
| Composite | 97.7 | 97.7 | 97.7 | 97.8 | 97.7 |
| JSON scan | 97.3 | 96.7 | 97.4 | 97.2 | 97.3 |
| Varints | 97.6 | 97.9 | 97.5 | 97.7 | 97.5 |
| Lookup | 94.9 | 95.7 | 94.8 | 95.0 | 94.7 |
| Fluid | 92.6 | 91.4 | 92.2 | 92.0 | 92.7 |
| Q8 dot | 97.3 | 97.9 | 97.4 | 97.7 | 97.3 |
| Sobel | 65.5 | 67.2 | 64.9 | 64.9 | 62.6 |
| Block SAD | 62.2 | 60.9 | 61.3 | 59.6 | 60.4 |
| NGINX hash | 57.6 | 53.7 | 54.9 | 54.7 | 55.6 |
| NGINX escape | 51.9 | 54.0 | 54.8 | 56.3 | 56.0 |

## Changes from PR #16

Negative percentages indicate reductions from PR #16. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | +0.05% | +0.32% | 0.00% | 3/10 |
| Histogram | +1.15% | +0.05% | 0.00% | 4/10 |
| FIR | +0.06% | -0.07% | 0.00% | 3/10 |
| Heapsort | -0.10% | +0.18% | 0.00% | 7/10 |
| Gzip | -0.31% | -0.41% | 0.00% | 9/10 |
| Composite | -49.83% | -49.78% | -37.75% | 10/10 |
| JSON scan | +0.42% | +0.82% | 0.00% | 2/10 |
| Varints | +1.27% | +0.36% | 0.00% | 2/10 |
| Lookup | -0.01% | +0.56% | -7.00% | 2/10 |
| Fluid | -0.12% | 0.00% | 0.00% | 9/10 |
| Q8 dot | -1.44% | -0.05% | 0.00% | 9/10 |
| Sobel | -0.14% | 0.00% | 0.00% | 4/10 |
| Block SAD | +0.20% | -0.02% | 0.00% | 4/10 |
| NGINX hash | +0.55% | +0.66% | 0.00% | 0/10 |
| NGINX escape | -0.08% | +0.01% | 0.00% | 8/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.3620 | 2.3648 | 4.9658 | 6.0846 | 6.5993 |
| Histogram | 2.8262 | 2.8233 | 3.3934 | 3.1466 | 3.2363 |
| FIR | 1.4984 | 1.4921 | 9.7646 | 1.8703 | 7.7135 |
| Heapsort | 9.5535 | 9.5688 | 10.3820 | 12.0525 | 12.2211 |
| Gzip | 61.8469 | 62.1465 | 181.4649 | 161.6039 | 151.1875 |
| Composite | 0.4649 | 0.9323 | 3.7983 | 1.2216 | 3.7251 |
| JSON scan | 4.0185 | 3.9714 | 13.9643 | 13.5313 | 15.8856 |
| Varints | 3.5767 | 3.5438 | 5.9400 | 4.2437 | 4.9066 |
| Lookup | 3.7559 | 3.8498 | 4.5425 | 4.3569 | 5.2402 |
| Fluid | 15.1083 | 15.4032 | 22.6456 | 19.0917 | 19.1719 |
| Q8 dot | 0.1020 | 0.1035 | 0.4747 | 0.1100 | 0.1080 |
| Sobel | 0.6625 | 0.6616 | 4.3156 | 4.0939 | 4.0315 |
| Block SAD | 0.1329 | 0.1329 | 0.2067 | 0.3027 | 0.1560 |
| NGINX hash | 1.8929 | 1.8815 | 4.6210 | 4.1017 | 4.4183 |
| NGINX escape | 1.2108 | 1.2124 | 5.1351 | 5.4741 | 5.8729 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 97.2 | 97.4 | 97.6 | 97.5 | 97.5 |
| [Histogram](histogram.json.gz) | 98.1 | 97.6 | 97.5 | 98.0 | 98.1 |
| [FIR](fir.json.gz) | 97.6 | 97.2 | 97.1 | 97.0 | 97.0 |
| [Heapsort](heapsort.json.gz) | 98.4 | 98.3 | 97.9 | 98.4 | 98.2 |
| [Gzip](gzip.json.gz) | 27.7 | 27.8 | 27.4 | 27.2 | 27.7 |
| [Composite](composite.json.gz) | 67.3 | 66.8 | 67.2 | 65.8 | 68.8 |
| [JSON scan](structural.json.gz) | 70.3 | 69.4 | 68.1 | 68.0 | 67.1 |
| [Varints](varints.json.gz) | 61.8 | 62.1 | 61.6 | 63.8 | 63.1 |
| [Lookup](lookup.json.gz) | 63.5 | 64.6 | 61.4 | 64.8 | 61.2 |
| [Fluid](fluid.json.gz) | 56.3 | 55.4 | 54.2 | 53.8 | 49.7 |
| [Q8 dot](q8.json.gz) | 91.5 | 90.9 | 90.7 | 91.5 | 90.3 |
| [Sobel](sobel.json.gz) | 50.2 | 50.7 | 52.1 | 51.4 | 51.1 |
| [Block SAD](sad.json.gz) | 50.6 | 48.4 | 51.5 | 49.3 | 48.7 |
| [NGINX hash](nginx_hash.json.gz) | 55.5 | 54.7 | 54.1 | 55.8 | 54.8 |
| [NGINX escape](nginx_escape.json.gz) | 54.7 | 54.6 | 56.0 | 54.1 | 52.7 |
