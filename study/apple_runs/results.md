# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #24. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 306,615 of 449,035 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.4045 | 3.3901 | 7.1631 | 8.7933 | 9.5613 | 61.3% |
| Histogram | 4.0352 | 4.0339 | 4.8221 | 4.4475 | 4.5686 | 9.3% |
| FIR | 2.1782 | 2.1847 | 13.8067 | 2.7363 | 11.2465 | 20.4% |
| Heapsort | 12.8154 | 12.8742 | 13.9660 | 16.1118 | 16.5255 | 20.5% |
| Gzip | 68.5187 | 68.6657 | 203.3345 | 179.6260 | 166.6297 | 58.9% |
| Composite | 0.5356 | 0.5360 | 4.2072 | 1.4016 | 4.1190 | 61.8% |
| JSON scan | 4.4516 | 4.4463 | 15.9274 | 15.4227 | 18.4017 | 71.1% |
| Varints | 4.1217 | 4.1200 | 6.9859 | 4.7633 | 5.5267 | 13.5% |
| Lookup | 2.9678 | 3.3986 | 5.0251 | 4.7536 | 5.8270 | 37.6% |
| Fluid | 15.9576 | 15.9517 | 23.8354 | 20.1494 | 19.9794 | 20.1% |
| Q8 dot | 0.1390 | 0.1396 | 0.6418 | 0.1462 | 0.1455 | 4.5% |
| Sobel | 0.7229 | 0.7240 | 4.6240 | 4.3580 | 4.2764 | 83.1% |
| Block SAD | 0.1400 | 0.1400 | 0.2143 | 0.3213 | 0.1620 | 13.6% |
| NGINX hash | 2.0158 | 2.0165 | 5.0298 | 4.3421 | 4.7107 | 53.6% |
| NGINX escape | 1.0242 | 1.0243 | 4.3429 | 4.6884 | 4.9844 | 78.2% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.8% | 61.8% | 87.0% | 87.0% | 0.1% |
| Cycles | 61.9% | 61.9% | 87.0% | 87.0% | 0.0% |
| Instructions | 66.7% | 67.7% | 90.6% | 90.9% | 3.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,617 | 8,606 | 18,205 | 22,344 | 24,250 |
| Histogram | 10,101 | 10,085 | 12,088 | 11,142 | 11,410 |
| FIR | 5,448 | 5,448 | 34,459 | 6,798 | 27,998 |
| Heapsort | 35,059 | 35,121 | 38,029 | 44,125 | 45,067 |
| Gzip | 197,028 | 197,326 | 582,882 | 515,993 | 477,332 |
| Composite | 1,424 | 1,425 | 11,220 | 3,738 | 10,963 |
| JSON scan | 12,530 | 12,544 | 44,558 | 43,476 | 51,756 |
| Varints | 11,066 | 10,988 | 18,611 | 12,776 | 14,747 |
| Lookup | 8,116 | 9,332 | 13,691 | 12,974 | 15,881 |
| Fluid | 40,677 | 40,686 | 60,730 | 51,396 | 50,931 |
| Q8 dot | 347 | 347 | 1,601 | 363 | 362 |
| Sobel | 1,775 | 1,775 | 11,386 | 10,726 | 10,532 |
| Block SAD | 357 | 357 | 547 | 820 | 413 |
| NGINX hash | 5,049 | 5,049 | 12,626 | 10,903 | 11,827 |
| NGINX escape | 3,165 | 3,165 | 13,377 | 14,511 | 15,422 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,668 | 67,667 | 92,651 | 145,903 | 147,962 |
| Histogram | 69,538 | 69,537 | 82,184 | 82,100 | 90,296 |
| FIR | 26,846 | 26,847 | 249,020 | 37,813 | 232,665 |
| Heapsort | 168,955 | 168,960 | 176,056 | 169,178 | 206,599 |
| Gzip | 654,399 | 654,425 | 1,542,924 | 1,768,494 | 1,661,570 |
| Composite | 6,142 | 6,335 | 67,648 | 18,997 | 67,642 |
| JSON scan | 51,736 | 51,729 | 184,255 | 247,399 | 212,110 |
| Varints | 54,453 | 54,453 | 102,604 | 103,704 | 107,905 |
| Lookup | 42,250 | 44,697 | 67,008 | 64,791 | 73,697 |
| Fluid | 309,966 | 309,969 | 415,245 | 341,148 | 336,999 |
| Q8 dot | 1,274 | 1,274 | 10,005 | 2,832 | 2,836 |
| Sobel | 10,511 | 10,511 | 100,739 | 100,763 | 92,675 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,112 | 2,004 |
| NGINX hash | 42,666 | 42,665 | 68,072 | 73,517 | 77,615 |
| NGINX escape | 17,663 | 17,664 | 123,519 | 98,934 | 131,419 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.38 | 0.44 | 0.59 | 0.65 | 0.34 |
| Histogram | 0.26 | 0.52 | 0.53 | 0.46 | 0.47 |
| FIR | 1.25 | 1.04 | 1.08 | 1.14 | 1.26 |
| Heapsort | 0.89 | 0.73 | 0.89 | 1.39 | 1.22 |
| Gzip | 1.37 | 1.25 | 1.03 | 1.38 | 1.34 |
| Composite | 0.52 | 0.44 | 0.74 | 0.65 | 0.47 |
| JSON scan | 1.34 | 1.12 | 1.46 | 1.17 | 1.28 |
| Varints | 1.68 | 2.68 | 1.91 | 2.01 | 2.02 |
| Lookup | 1.55 | 1.61 | 1.12 | 1.17 | 1.09 |
| Fluid | 3.66 | 3.74 | 3.69 | 3.66 | 3.66 |
| Q8 dot | 0.48 | 0.34 | 0.22 | 0.37 | 0.40 |
| Sobel | 1.37 | 1.49 | 1.84 | 1.70 | 1.71 |
| Block SAD | 0.65 | 0.63 | 0.64 | 0.65 | 0.67 |
| NGINX hash | 1.59 | 1.04 | 1.48 | 1.94 | 1.50 |
| NGINX escape | 5.99 | 6.13 | 6.48 | 6.11 | 6.19 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.930 | 99.930 | 99.938 | 99.936 | 99.934 |
| Histogram | 99.920 | 99.919 | 99.918 | 99.911 | 99.909 |
| FIR | 99.929 | 99.940 | 99.935 | 99.935 | 99.948 |
| Heapsort | 99.953 | 99.949 | 99.952 | 99.950 | 99.946 |
| Gzip | 99.946 | 99.948 | 99.945 | 99.948 | 99.947 |
| Composite | 99.942 | 99.940 | 99.940 | 99.948 | 99.942 |
| JSON scan | 99.942 | 99.945 | 99.942 | 99.950 | 99.950 |
| Varints | 99.944 | 99.946 | 99.948 | 99.950 | 99.947 |
| Lookup | 99.979 | 99.982 | 99.979 | 99.980 | 99.979 |
| Fluid | 99.971 | 99.967 | 99.967 | 99.972 | 99.970 |
| Q8 dot | 99.930 | 99.930 | 99.941 | 99.919 | 99.931 |
| Sobel | 99.984 | 99.981 | 99.984 | 99.977 | 99.982 |
| Block SAD | 99.983 | 99.989 | 99.984 | 99.987 | 99.984 |
| NGINX hash | 99.955 | 99.959 | 99.958 | 99.962 | 99.953 |
| NGINX escape | 99.987 | 99.988 | 99.987 | 99.989 | 99.988 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 70.6 | 71.0 | 71.4 | 70.9 | 70.8 |
| Histogram | 84.3 | 84.3 | 82.1 | 84.8 | 84.5 |
| FIR | 96.5 | 96.9 | 97.0 | 97.0 | 97.0 |
| Heapsort | 98.5 | 98.3 | 98.4 | 98.4 | 98.2 |
| Gzip | 98.7 | 98.8 | 98.7 | 98.7 | 98.7 |
| Composite | 97.1 | 97.2 | 97.3 | 97.3 | 96.9 |
| JSON scan | 80.8 | 78.5 | 81.2 | 80.1 | 79.9 |
| Varints | 98.3 | 98.4 | 98.4 | 98.4 | 98.3 |
| Lookup | 99.1 | 99.1 | 99.1 | 99.2 | 99.1 |
| Fluid | 98.8 | 98.7 | 98.7 | 98.7 | 98.8 |
| Q8 dot | 65.9 | 66.3 | 66.6 | 63.2 | 64.4 |
| Sobel | 98.9 | 98.8 | 98.9 | 98.7 | 98.8 |
| Block SAD | 99.5 | 99.5 | 99.4 | 99.4 | 99.4 |
| NGINX hash | 98.3 | 97.9 | 98.0 | 98.2 | 98.2 |
| NGINX escape | 97.1 | 97.4 | 97.8 | 97.4 | 97.7 |

## Changes from PR #24

Negative percentages indicate reductions from PR #24. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | +0.43% | +0.13% | 0.00% | 3/10 |
| Histogram | +0.03% | +0.16% | 0.00% | 5/10 |
| FIR | -0.30% | -0.01% | 0.00% | 2/10 |
| Heapsort | -0.46% | -0.18% | 0.00% | 8/10 |
| Gzip | -0.21% | -0.15% | 0.00% | 9/10 |
| Composite | -0.08% | -0.03% | -3.03% | 5/10 |
| JSON scan | +0.12% | -0.11% | +0.01% | 7/10 |
| Varints | +0.04% | +0.71% | 0.00% | 2/10 |
| Lookup | -12.68% | -13.03% | -5.48% | 10/10 |
| Fluid | +0.04% | -0.02% | 0.00% | 3/10 |
| Q8 dot | -0.40% | +0.01% | 0.00% | 7/10 |
| Sobel | -0.15% | -0.04% | 0.00% | 6/10 |
| Block SAD | -0.05% | +0.02% | 0.00% | 4/10 |
| NGINX hash | -0.04% | 0.00% | 0.00% | 5/10 |
| NGINX escape | -0.01% | 0.00% | 0.00% | 5/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 3.6183 | 3.5906 | 7.4534 | 9.2683 | 10.1490 |
| Histogram | 4.3761 | 4.3388 | 5.2125 | 4.8777 | 4.9813 |
| FIR | 2.3533 | 2.3659 | 15.0592 | 2.9217 | 11.8990 |
| Heapsort | 13.0749 | 13.1176 | 14.2177 | 16.4284 | 16.8610 |
| Gzip | 70.0266 | 70.2013 | 207.5667 | 183.6190 | 170.6324 |
| Composite | 0.5552 | 0.5544 | 4.4236 | 1.4464 | 4.3608 |
| JSON scan | 4.7357 | 4.7498 | 16.5679 | 16.1107 | 18.7521 |
| Varints | 4.2578 | 4.2622 | 7.1248 | 4.9649 | 5.7638 |
| Lookup | 2.9934 | 3.4137 | 5.0515 | 4.7875 | 5.8538 |
| Fluid | 15.9900 | 16.0207 | 23.9017 | 20.2129 | 20.0456 |
| Q8 dot | 0.1468 | 0.1470 | 0.6767 | 0.1595 | 0.1549 |
| Sobel | 0.7273 | 0.7285 | 4.6614 | 4.3956 | 4.3064 |
| Block SAD | 0.1402 | 0.1403 | 0.2146 | 0.3218 | 0.1623 |
| NGINX hash | 2.0320 | 2.0363 | 5.0654 | 4.3674 | 4.7497 |
| NGINX escape | 1.0634 | 1.0577 | 4.4931 | 4.8508 | 5.1724 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 53.3 | 53.5 | 50.7 | 52.1 | 52.6 |
| [Histogram](histogram.json.gz) | 46.1 | 47.9 | 47.9 | 48.1 | 48.1 |
| [FIR](fir.json.gz) | 56.5 | 55.7 | 56.7 | 57.3 | 56.4 |
| [Heapsort](heapsort.json.gz) | 77.8 | 77.9 | 77.4 | 76.2 | 78.2 |
| [Gzip](gzip.json.gz) | 81.6 | 81.7 | 80.4 | 81.2 | 82.5 |
| [Composite](composite.json.gz) | 66.2 | 65.6 | 67.9 | 64.8 | 68.0 |
| [JSON scan](structural.json.gz) | 53.7 | 54.6 | 51.2 | 52.4 | 50.5 |
| [Varints](varints.json.gz) | 69.2 | 71.2 | 70.2 | 72.6 | 71.9 |
| [Lookup](lookup.json.gz) | 93.7 | 93.5 | 93.1 | 93.0 | 93.0 |
| [Fluid](fluid.json.gz) | 90.0 | 89.3 | 89.4 | 88.4 | 88.2 |
| [Q8 dot](q8.json.gz) | 46.0 | 48.5 | 48.2 | 49.7 | 48.3 |
| [Sobel](sobel.json.gz) | 91.3 | 92.0 | 92.0 | 92.1 | 92.7 |
| [Block SAD](sad.json.gz) | 96.4 | 96.9 | 97.5 | 97.0 | 97.2 |
| [NGINX hash](nginx_hash.json.gz) | 83.4 | 82.5 | 81.7 | 83.5 | 83.6 |
| [NGINX escape](nginx_escape.json.gz) | 86.3 | 86.0 | 86.3 | 85.7 | 85.6 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #24 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 2.5873 | 2.9502 | 4.4268 | 4.1857 | 5.1292 | -12.30% | 89.7% |
| [Compositing](repeat/composite.json.gz) | 0.4825 | 0.4823 | 3.7686 | 1.2653 | 3.7099 | +0.04% | 88.1% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 1.5047 | 1.5430 | 3.4786 | 1.8065 | 4.0881 | -2.48% | 59.6% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 9.0610 | 9.3182 | 23.3707 | 24.4034 | 23.3286 | -2.76% | 46.9% |

## Foreground as output

This [separate check](../apple_cursor/inplace.c) uses the unchanged compositing function with its original input and writes the result over the foreground. Each batch includes one input restore. The first call produces opaque pixels, so later calls preserve them. Only the two FTFTLC builds ran together. These [batches](alias/composite.json.gz) are excluded from the standard charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #24 | 0.5699 | 0.5974 | 1,425 | 6,329 |
| FTFTLC | 0.5689 | 0.5964 | 1,424 | 6,137 |
