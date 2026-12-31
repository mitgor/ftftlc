# Apple M4 Max performance cores · NGINX header hashing

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 305,868 of 376,830 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.886% and the combined share was 99.974%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.8621 | 2.8515 | 6.0543 | 7.4001 | 8.0406 | 61.3% |
| Histogram | 3.4047 | 3.4091 | 4.0763 | 3.7616 | 3.8512 | 9.5% |
| FIR | 1.8330 | 1.8341 | 11.5877 | 2.2826 | 9.4215 | 19.7% |
| Heapsort | 10.9577 | 10.9276 | 11.8295 | 13.7240 | 14.0293 | 20.2% |
| Gzip | 56.4672 | 56.4874 | 167.2448 | 147.5807 | 136.6405 | 58.7% |
| Composite | 0.8529 | 0.8528 | 3.3677 | 1.1230 | 3.2934 | 24.1% |
| JSON scan | 3.5277 | 3.5570 | 12.5095 | 12.0354 | 14.4942 | 70.7% |
| Varints | 3.3046 | 3.3802 | 5.6844 | 3.9018 | 4.5271 | 15.3% |
| Lookup | 3.3249 | 3.3194 | 3.9467 | 3.7404 | 4.5998 | 11.1% |
| Fluid | 12.2900 | 12.2954 | 18.3518 | 15.5336 | 15.3927 | 20.2% |
| Q8 dot | 0.1231 | 0.1232 | 0.5588 | 0.1266 | 0.1263 | 2.6% |
| Sobel | 0.6686 | 0.6686 | 3.8453 | 3.6336 | 3.5731 | 81.3% |
| Block SAD | 0.1087 | 0.1087 | 0.1644 | 0.2465 | 0.1243 | 12.6% |
| NGINX hash | 1.4878 | 1.7614 | 3.7103 | 3.2106 | 3.4720 | 53.7% |
| NGINX escape | 1.9610 | 1.9613 | 3.8834 | 4.2230 | 4.4991 | 53.6% |

## NGINX hash

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 45.1% | 53.7% | 49.3% | 57.1% | 15.5% |
| Cycles | 45.3% | 53.4% | 49.5% | 56.9% | 14.8% |
| Instructions | 46.0% | 42.0% | 48.9% | 45.0% | -7.5% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,600 | 8,580 | 18,177 | 22,322 | 24,264 |
| Histogram | 10,092 | 10,094 | 12,084 | 11,137 | 11,406 |
| FIR | 5,457 | 5,458 | 34,505 | 6,811 | 28,042 |
| Heapsort | 35,262 | 35,216 | 38,085 | 44,197 | 45,207 |
| Gzip | 197,976 | 198,091 | 586,341 | 516,944 | 479,019 |
| Composite | 2,833 | 2,833 | 11,194 | 3,731 | 10,949 |
| JSON scan | 12,491 | 12,577 | 44,343 | 42,683 | 51,276 |
| Varints | 10,889 | 10,986 | 18,621 | 12,778 | 14,837 |
| Lookup | 11,383 | 11,396 | 13,648 | 12,910 | 15,850 |
| Fluid | 40,625 | 40,632 | 60,655 | 51,338 | 50,876 |
| Q8 dot | 353 | 353 | 1,600 | 362 | 361 |
| Sobel | 2,013 | 2,012 | 11,572 | 10,929 | 10,753 |
| Block SAD | 361 | 361 | 546 | 819 | 413 |
| NGINX hash | 5,087 | 5,969 | 12,624 | 10,915 | 11,814 |
| NGINX escape | 6,732 | 6,732 | 13,343 | 14,512 | 15,457 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,668 | 67,669 | 92,653 | 145,901 | 147,962 |
| Histogram | 69,529 | 69,530 | 82,178 | 82,093 | 90,291 |
| FIR | 26,850 | 26,850 | 249,041 | 37,819 | 232,690 |
| Heapsort | 168,949 | 168,948 | 176,039 | 169,156 | 206,590 |
| Gzip | 654,224 | 654,236 | 1,542,362 | 1,768,022 | 1,661,070 |
| Composite | 14,901 | 14,901 | 67,630 | 18,990 | 67,623 |
| JSON scan | 51,699 | 51,700 | 184,128 | 247,287 | 211,978 |
| Varints | 54,449 | 54,448 | 102,596 | 103,699 | 107,899 |
| Lookup | 58,974 | 58,974 | 66,995 | 64,778 | 73,679 |
| Fluid | 309,911 | 309,911 | 415,167 | 341,077 | 336,935 |
| Q8 dot | 1,639 | 1,639 | 10,004 | 2,832 | 2,836 |
| Sobel | 13,172 | 13,172 | 100,737 | 100,760 | 92,672 |
| Block SAD | 1,720 | 1,720 | 3,407 | 4,112 | 2,004 |
| NGINX hash | 42,662 | 39,692 | 68,061 | 73,506 | 77,601 |
| NGINX escape | 44,164 | 44,164 | 123,519 | 98,933 | 131,418 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.63 | 0.51 | 0.78 | 0.79 | 0.63 |
| Histogram | 0.68 | 0.57 | 0.71 | 0.49 | 0.58 |
| FIR | 0.31 | 0.51 | 0.26 | 0.11 | 0.41 |
| Heapsort | 1.35 | 1.18 | 1.07 | 1.22 | 1.31 |
| Gzip | 1.76 | 1.78 | 1.67 | 1.75 | 1.90 |
| Composite | 1.52 | 1.52 | 1.64 | 1.54 | 1.50 |
| JSON scan | 0.60 | 0.96 | 0.49 | 0.74 | 0.89 |
| Varints | 1.93 | 1.47 | 1.07 | 1.58 | 1.04 |
| Lookup | 1.06 | 1.36 | 1.44 | 1.38 | 1.15 |
| Fluid | 0.50 | 0.50 | 0.50 | 0.50 | 0.53 |
| Q8 dot | 0.59 | 0.55 | 0.53 | 0.63 | 0.64 |
| Sobel | 1.47 | 1.48 | 1.63 | 1.67 | 1.62 |
| Block SAD | 2.46 | 2.47 | 2.50 | 2.52 | 2.56 |
| NGINX hash | 1.36 | 1.82 | 1.50 | 1.41 | 1.43 |
| NGINX escape | 2.92 | 2.85 | 2.89 | 3.15 | 3.22 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.947 | 99.954 | 99.963 | 99.955 | 99.950 |
| Histogram | 99.951 | 99.954 | 99.947 | 99.944 | 99.951 |
| FIR | 99.944 | 99.952 | 99.949 | 99.951 | 99.959 |
| Heapsort | 99.934 | 99.939 | 99.937 | 99.937 | 99.934 |
| Gzip | 99.985 | 99.983 | 99.985 | 99.983 | 99.983 |
| Composite | 99.984 | 99.985 | 99.986 | 99.986 | 99.984 |
| JSON scan | 99.989 | 99.989 | 99.989 | 99.989 | 99.987 |
| Varints | 99.972 | 99.970 | 99.975 | 99.972 | 99.972 |
| Lookup | 99.997 | 99.996 | 99.996 | 99.997 | 99.996 |
| Fluid | 99.997 | 99.996 | 99.996 | 99.996 | 99.996 |
| Q8 dot | 99.960 | 99.952 | 99.958 | 99.942 | 99.955 |
| Sobel | 99.981 | 99.978 | 99.978 | 99.981 | 99.979 |
| Block SAD | 99.979 | 99.981 | 99.974 | 99.979 | 99.979 |
| NGINX hash | 99.988 | 99.989 | 99.987 | 99.987 | 99.984 |
| NGINX escape | 99.988 | 99.990 | 99.991 | 99.991 | 99.990 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 72.0 | 71.1 | 72.8 | 70.6 | 71.1 |
| Histogram | 78.4 | 75.5 | 74.9 | 74.6 | 75.2 |
| FIR | 90.2 | 90.1 | 90.1 | 91.5 | 91.3 |
| Heapsort | 98.9 | 98.9 | 98.9 | 98.9 | 98.8 |
| Gzip | 99.2 | 99.2 | 99.1 | 99.2 | 99.2 |
| Composite | 99.3 | 99.3 | 99.3 | 99.4 | 99.3 |
| JSON scan | 99.4 | 99.4 | 99.4 | 99.4 | 99.4 |
| Varints | 99.3 | 99.2 | 99.3 | 99.3 | 99.3 |
| Lookup | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Fluid | 99.6 | 99.5 | 99.5 | 99.5 | 99.5 |
| Q8 dot | 91.2 | 90.9 | 91.2 | 90.1 | 91.0 |
| Sobel | 99.0 | 98.8 | 98.8 | 98.9 | 98.9 |
| Block SAD | 98.6 | 98.3 | 98.3 | 98.4 | 98.5 |
| NGINX hash | 99.3 | 99.3 | 99.3 | 99.3 | 99.3 |
| NGINX escape | 99.0 | 99.0 | 98.6 | 98.8 | 99.0 |

## Paired NGINX hash CPU time in ns per call

Workers began each numbered sample together. Each call hashes 512 HTTP field names.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 1568.24 | 1823.46 | 3890.82 | 3374.87 | 3642.03 |
| 2 | 1523.12 | 1788.55 | 3782.45 | 3270.65 | 3539.87 |
| 3 | 1525.09 | 1795.47 | 3767.47 | 3253.66 | 3522.29 |
| 4 | 1474.17 | 1725.42 | 3656.21 | 3163.35 | 3422.73 |
| 5 | 1460.98 | 1721.09 | 3638.60 | 3144.08 | 3403.82 |
| 6 | 1481.24 | 1731.41 | 3674.00 | 3173.76 | 3437.36 |
| 7 | 1526.63 | 1797.24 | 3810.56 | 3295.10 | 3567.15 |
| 8 | 1490.77 | 1761.56 | 3723.26 | 3221.88 | 3484.69 |
| 9 | 1481.65 | 1761.17 | 3697.39 | 3199.40 | 3459.22 |
| 10 | 1484.83 | 1742.71 | 3675.55 | 3178.30 | 3444.50 |
| P-core median | 1487.80 | 1761.36 | 3710.33 | 3210.64 | 3471.96 |
| Median including migrations | 1497.56 | 1768.75 | 3727.27 | 3229.99 | 3493.73 |

## Continuous NGINX hash control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 1520.88 | 5106.51 | 5.87 | 98.224 |
| Prior FTFTLC | 1794.18 | 5973.35 | 4.55 | 97.855 |
| FTLC | 3795.24 | 12778.51 | 6.40 | 98.006 |
| Clang | 3354.35 | 11203.34 | 5.52 | 98.582 |
| GCC | 3587.73 | 12012.66 | 5.67 | 98.674 |

## Continuous NGINX hash by length control

Supplemental [round](control.json) with the same 512 names sorted by length. All ten intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 1576.57 | 5000.26 | 0.91 | 97.196 |
| Prior FTFTLC | 1667.03 | 5285.79 | 0.74 | 97.241 |
| FTLC | 4029.69 | 12810.12 | 0.55 | 96.747 |
| Clang | 3570.33 | 11298.29 | 1.07 | 97.243 |
| GCC | 3842.54 | 12216.69 | 0.65 | 97.124 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 59.3 | 58.7 | 56.4 | 58.3 | 57.8 |
| [Histogram](histogram.json.gz) | 59.8 | 58.7 | 58.3 | 58.9 | 59.3 |
| [FIR](fir.json.gz) | 60.2 | 62.3 | 62.2 | 60.4 | 60.9 |
| [Heapsort](heapsort.json.gz) | 86.3 | 85.6 | 87.1 | 84.5 | 89.1 |
| [Gzip](gzip.json.gz) | 96.6 | 96.6 | 96.1 | 96.0 | 96.3 |
| [Composite](composite.json.gz) | 97.0 | 96.9 | 97.1 | 96.4 | 97.4 |
| [JSON scan](structural.json.gz) | 97.5 | 97.9 | 97.4 | 97.3 | 97.6 |
| [Varints](varints.json.gz) | 94.1 | 93.8 | 93.0 | 94.3 | 94.1 |
| [Lookup](lookup.json.gz) | 98.7 | 98.8 | 98.6 | 99.1 | 98.6 |
| [Fluid](fluid.json.gz) | 99.1 | 99.4 | 99.0 | 99.1 | 99.2 |
| [Q8 dot](q8.json.gz) | 58.8 | 57.9 | 56.7 | 59.7 | 57.9 |
| [Sobel](sobel.json.gz) | 93.7 | 94.5 | 94.9 | 94.3 | 94.3 |
| [Block SAD](sad.json.gz) | 86.8 | 86.5 | 88.2 | 87.8 | 86.8 |
| [NGINX hash](nginx_hash.json.gz) | 97.4 | 97.7 | 97.2 | 98.1 | 97.8 |
| [NGINX escape](nginx_escape.json.gz) | 95.9 | 96.2 | 96.3 | 95.4 | 95.7 |
