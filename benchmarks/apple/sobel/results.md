# Apple M4 Max performance cores · OpenCV Sobel halfword accumulation

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 316,046 of 563,759 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.834% and the combined share was 99.952%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.5657 | 2.5589 | 5.4044 | 6.5680 | 7.1757 | 60.9% |
| Histogram | 3.0276 | 3.0344 | 3.6142 | 3.3499 | 3.4389 | 9.6% |
| FIR | 1.7293 | 1.7295 | 10.9613 | 2.1598 | 8.8888 | 19.9% |
| Heapsort | 11.9930 | 11.9944 | 12.9218 | 14.9457 | 15.4166 | 19.8% |
| Gzip | 67.6659 | 67.6145 | 199.1626 | 176.5046 | 163.8343 | 58.7% |
| Composite | 1.0024 | 1.0021 | 3.9517 | 1.3211 | 3.8817 | 24.1% |
| JSON scan | 4.2210 | 4.1735 | 14.7500 | 14.3512 | 17.1770 | 70.6% |
| Varints | 3.7087 | 3.7316 | 6.3498 | 4.3516 | 5.0706 | 14.8% |
| Lookup | 3.9066 | 3.9148 | 4.6565 | 4.4164 | 5.4012 | 11.5% |
| Fluid | 14.6199 | 14.6292 | 21.7908 | 18.4532 | 18.3024 | 20.1% |
| Q8 dot | 0.0979 | 0.0983 | 0.4448 | 0.1029 | 0.1011 | 3.1% |
| Sobel | 0.6709 | 0.6782 | 4.3615 | 4.1025 | 4.0164 | 83.3% |
| Block SAD | 0.1338 | 0.1339 | 0.2049 | 0.3066 | 0.1549 | 13.6% |
| NGINX hash | 1.8294 | 1.8241 | 4.5389 | 3.9384 | 4.2549 | 53.5% |
| NGINX escape | 2.0029 | 2.0083 | 4.7910 | 5.2066 | 5.5600 | 61.5% |

## Sobel

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 83.5% | 83.6% | 83.1% | 83.3% | 1.1% |
| Cycles | 83.5% | 83.7% | 83.2% | 83.4% | 1.1% |
| Instructions | 88.6% | 88.8% | 87.6% | 87.8% | 1.6% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,600 | 8,610 | 18,283 | 22,201 | 24,224 |
| Histogram | 10,062 | 10,102 | 12,053 | 11,119 | 11,386 |
| FIR | 5,433 | 5,431 | 34,435 | 6,776 | 27,987 |
| Heapsort | 35,471 | 35,459 | 38,180 | 44,268 | 45,629 |
| Gzip | 199,675 | 200,054 | 589,843 | 521,305 | 484,910 |
| Composite | 2,843 | 2,843 | 11,214 | 3,743 | 11,039 |
| JSON scan | 12,613 | 12,520 | 44,037 | 42,771 | 51,416 |
| Varints | 10,955 | 10,983 | 18,722 | 12,863 | 14,907 |
| Lookup | 11,552 | 11,546 | 13,782 | 13,064 | 16,018 |
| Fluid | 40,915 | 40,902 | 61,033 | 51,701 | 51,207 |
| Q8 dot | 353 | 353 | 1,599 | 363 | 362 |
| Sobel | 1,779 | 1,799 | 11,555 | 10,901 | 10,689 |
| Block SAD | 359 | 359 | 548 | 823 | 416 |
| NGINX hash | 5,090 | 5,097 | 12,653 | 10,958 | 11,859 |
| NGINX escape | 5,604 | 5,610 | 13,407 | 14,559 | 15,518 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,656 | 67,656 | 92,628 | 145,874 | 147,928 |
| Histogram | 69,509 | 69,509 | 82,154 | 82,070 | 90,268 |
| FIR | 26,841 | 26,840 | 248,988 | 37,806 | 232,647 |
| Heapsort | 168,982 | 168,981 | 176,087 | 169,202 | 206,642 |
| Gzip | 654,553 | 654,573 | 1,543,470 | 1,768,916 | 1,661,965 |
| Composite | 14,907 | 14,908 | 67,657 | 18,999 | 67,655 |
| JSON scan | 51,735 | 51,735 | 184,236 | 247,411 | 212,102 |
| Varints | 54,473 | 54,469 | 102,632 | 103,728 | 107,935 |
| Lookup | 59,029 | 59,024 | 67,052 | 64,844 | 73,749 |
| Fluid | 310,094 | 310,083 | 415,412 | 341,301 | 337,140 |
| Q8 dot | 1,638 | 1,638 | 10,001 | 2,831 | 2,835 |
| Sobel | 11,318 | 11,503 | 100,765 | 100,787 | 92,701 |
| Block SAD | 1,720 | 1,720 | 3,408 | 4,114 | 2,005 |
| NGINX hash | 42,672 | 42,674 | 68,087 | 73,534 | 77,627 |
| NGINX escape | 42,131 | 42,131 | 123,555 | 98,973 | 131,458 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.64 | 0.41 | 1.16 | 0.34 | 0.51 |
| Histogram | 1.46 | 1.23 | 1.61 | 1.45 | 1.39 |
| FIR | 2.97 | 3.14 | 2.97 | 3.25 | 3.19 |
| Heapsort | 2.62 | 2.17 | 2.34 | 2.79 | 2.63 |
| Gzip | 1.12 | 1.34 | 1.01 | 1.38 | 1.35 |
| Composite | 0.54 | 0.52 | 0.54 | 0.44 | 0.49 |
| JSON scan | 0.71 | 0.81 | 0.70 | 0.57 | 0.68 |
| Varints | 0.73 | 0.34 | 0.49 | 0.88 | 0.91 |
| Lookup | 0.85 | 0.97 | 0.67 | 0.93 | 0.83 |
| Fluid | 1.02 | 0.89 | 1.25 | 1.29 | 1.01 |
| Q8 dot | 2.37 | 2.25 | 2.19 | 2.84 | 1.65 |
| Sobel | 0.62 | 0.89 | 0.95 | 0.66 | 0.61 |
| Block SAD | 0.75 | 0.80 | 0.84 | 0.91 | 0.79 |
| NGINX hash | 0.51 | 0.78 | 0.76 | 0.92 | 0.61 |
| NGINX escape | 1.17 | 1.16 | 1.37 | 1.32 | 1.44 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.949 | 99.949 | 99.954 | 99.947 | 99.943 |
| Histogram | 99.972 | 99.967 | 99.970 | 99.968 | 99.967 |
| FIR | 99.955 | 99.953 | 99.951 | 99.959 | 99.955 |
| Heapsort | 99.944 | 99.938 | 99.945 | 99.949 | 99.931 |
| Gzip | 99.945 | 99.946 | 99.950 | 99.946 | 99.941 |
| Composite | 99.953 | 99.955 | 99.943 | 99.954 | 99.937 |
| JSON scan | 99.935 | 99.934 | 99.943 | 99.942 | 99.952 |
| Varints | 99.948 | 99.951 | 99.957 | 99.939 | 99.938 |
| Lookup | 99.934 | 99.935 | 99.935 | 99.926 | 99.937 |
| Fluid | 99.930 | 99.931 | 99.942 | 99.934 | 99.933 |
| Q8 dot | 99.976 | 99.978 | 99.979 | 99.976 | 99.977 |
| Sobel | 99.957 | 99.954 | 99.953 | 99.953 | 99.949 |
| Block SAD | 99.957 | 99.961 | 99.956 | 99.952 | 99.950 |
| NGINX hash | 99.955 | 99.953 | 99.962 | 99.951 | 99.952 |
| NGINX escape | 99.952 | 99.955 | 99.952 | 99.958 | 99.956 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 77.6 | 76.0 | 77.9 | 76.1 | 76.4 |
| Histogram | 79.1 | 79.3 | 80.1 | 77.2 | 77.8 |
| FIR | 85.4 | 84.3 | 85.2 | 85.7 | 85.0 |
| Heapsort | 64.6 | 66.6 | 65.3 | 66.6 | 64.4 |
| Gzip | 72.9 | 74.3 | 74.3 | 73.0 | 73.5 |
| Composite | 66.0 | 66.7 | 64.7 | 66.5 | 64.0 |
| JSON scan | 61.7 | 61.3 | 63.5 | 63.2 | 63.4 |
| Varints | 62.7 | 65.4 | 68.0 | 66.0 | 67.0 |
| Lookup | 61.5 | 61.5 | 59.1 | 58.2 | 61.1 |
| Fluid | 61.0 | 56.3 | 58.9 | 58.6 | 60.4 |
| Q8 dot | 97.5 | 97.4 | 97.8 | 97.4 | 97.3 |
| Sobel | 66.4 | 67.5 | 65.4 | 68.0 | 65.7 |
| Block SAD | 79.7 | 80.8 | 78.9 | 77.6 | 78.0 |
| NGINX hash | 76.8 | 77.5 | 76.0 | 74.2 | 75.7 |
| NGINX escape | 64.1 | 62.7 | 64.9 | 64.8 | 63.6 |

## Paired OpenCV Sobel CPU time in ns per call

Workers began each numbered sample together. Each call writes both gradients for the 62×62 interior of a 64×64 image.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 668.18 | 671.46 | 4318.13 | 4070.53 | 4003.09 |
| 2 | 666.69 | 674.88 | 4350.23 | 4109.59 | 3999.21 |
| 3 | 669.08 | 671.24 | 4330.21 | 4095.42 | 4001.37 |
| 4 | 675.03 | 682.00 | 4383.03 | 4140.31 | 4048.39 |
| 5 | 672.75 | 681.48 | 4372.75 | 4086.12 | 4018.22 |
| 6 | 667.34 | 674.37 | 4320.26 | 4082.58 | 3983.79 |
| 7 | 663.15 | 669.21 | 4313.25 | 4080.17 | 4014.60 |
| 8 | 681.89 | 687.62 | 4442.86 | 4170.32 | 4063.11 |
| 9 | 681.56 | 690.34 | 4440.46 | 4180.67 | 4106.98 |
| 10 | 681.61 | 683.55 | 4403.48 | 4159.33 | 4054.41 |
| P-core median | 670.92 | 678.18 | 4361.49 | 4102.51 | 4016.41 |
| Median including migrations | 714.93 | 727.64 | 4714.41 | 4451.24 | 4377.75 |

## Continuous OpenCV Sobel control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 693.11 | 1807.67 | 1.45 | 97.119 |
| Prior FTFTLC | 701.84 | 1825.40 | 1.49 | 97.261 |
| FTLC | 4487.34 | 11687.62 | 1.37 | 97.499 |
| Clang | 4247.07 | 11048.19 | 1.60 | 97.231 |
| GCC | 4147.92 | 10789.39 | 1.35 | 97.749 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 77.7 | 76.6 | 74.6 | 76.1 | 76.4 |
| [Histogram](histogram.json.gz) | 69.0 | 70.5 | 68.8 | 69.7 | 69.1 |
| [FIR](fir.json.gz) | 62.0 | 62.3 | 64.0 | 61.0 | 59.9 |
| [Heapsort](heapsort.json.gz) | 54.0 | 53.9 | 53.4 | 51.5 | 52.4 |
| [Gzip](gzip.json.gz) | 55.7 | 54.7 | 52.7 | 53.5 | 54.0 |
| [Composite](composite.json.gz) | 45.3 | 47.6 | 48.1 | 46.7 | 46.7 |
| [JSON scan](structural.json.gz) | 42.9 | 43.1 | 41.6 | 39.5 | 38.8 |
| [Varints](varints.json.gz) | 47.0 | 48.4 | 46.6 | 48.4 | 46.8 |
| [Lookup](lookup.json.gz) | 53.2 | 53.4 | 53.6 | 53.0 | 51.3 |
| [Fluid](fluid.json.gz) | 55.5 | 55.3 | 54.6 | 53.9 | 54.1 |
| [Q8 dot](q8.json.gz) | 85.2 | 84.4 | 84.4 | 85.5 | 84.2 |
| [Sobel](sobel.json.gz) | 58.2 | 56.2 | 58.5 | 57.4 | 56.5 |
| [Block SAD](sad.json.gz) | 55.4 | 54.8 | 57.0 | 53.1 | 54.6 |
| [NGINX hash](nginx_hash.json.gz) | 56.5 | 57.1 | 55.3 | 56.3 | 55.7 |
| [NGINX escape](nginx_escape.json.gz) | 60.0 | 59.4 | 61.0 | 58.4 | 60.1 |
