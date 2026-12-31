# Apple M4 Max performance cores · Q8 store scheduling

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 304,879 of 383,504 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.874% and the combined share was 99.973%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.7724 | 2.7691 | 5.9340 | 7.2542 | 7.8779 | 61.8% |
| Histogram | 3.3899 | 3.3969 | 4.0631 | 3.7554 | 3.8435 | 9.7% |
| FIR | 1.6695 | 1.6693 | 10.5990 | 2.0862 | 8.6065 | 20.0% |
| Heapsort | 11.8400 | 11.8070 | 12.8532 | 14.9176 | 15.2317 | 20.6% |
| Gzip | 66.5594 | 66.5939 | 196.3441 | 173.4829 | 160.2102 | 58.5% |
| Composite | 0.9291 | 0.9293 | 3.6748 | 1.2228 | 3.5891 | 24.0% |
| JSON scan | 4.0663 | 4.0132 | 14.2722 | 13.9814 | 16.5434 | 70.9% |
| Varints | 3.0910 | 3.0721 | 5.2203 | 3.5298 | 4.0709 | 12.4% |
| Lookup | 3.0562 | 3.0556 | 3.6655 | 3.4587 | 4.2310 | 11.6% |
| Fluid | 11.2824 | 11.2691 | 16.8235 | 14.2354 | 14.1085 | 20.0% |
| Q8 dot | 0.1198 | 0.1210 | 0.5437 | 0.1232 | 0.1230 | 2.6% |
| Sobel | 0.9743 | 0.9772 | 3.5029 | 3.2902 | 3.2315 | 69.9% |
| Block SAD | 0.1014 | 0.1014 | 0.1536 | 0.2303 | 0.1161 | 12.6% |
| NGINX hash | 2.4292 | 2.4245 | 3.2684 | 2.8318 | 3.0602 | 14.2% |
| NGINX escape | 1.8166 | 1.8202 | 3.5910 | 3.9100 | 4.1961 | 53.5% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 1.8% | 2.7% | 1.6% | 2.6% | 1.0% |
| Cycles | 1.8% | 2.6% | 1.5% | 2.3% | 0.8% |
| Instructions | 43.2% | 42.1% | 43.3% | 42.2% | -2.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,529 | 8,515 | 18,239 | 22,292 | 24,220 |
| Histogram | 10,054 | 10,052 | 12,049 | 11,104 | 11,380 |
| FIR | 5,425 | 5,422 | 34,385 | 6,778 | 27,956 |
| Heapsort | 34,902 | 34,898 | 37,967 | 44,053 | 44,979 |
| Gzip | 197,552 | 197,410 | 582,891 | 514,583 | 475,644 |
| Composite | 2,837 | 2,836 | 11,217 | 3,735 | 10,956 |
| JSON scan | 12,601 | 12,461 | 44,614 | 43,242 | 51,493 |
| Varints | 11,114 | 11,064 | 18,749 | 12,809 | 14,780 |
| Lookup | 11,420 | 11,468 | 13,671 | 12,930 | 15,875 |
| Fluid | 40,582 | 40,579 | 60,596 | 51,275 | 50,801 |
| Q8 dot | 353 | 356 | 1,600 | 362 | 361 |
| Sobel | 3,152 | 3,152 | 11,315 | 10,625 | 10,435 |
| Block SAD | 361 | 361 | 546 | 819 | 413 |
| NGINX hash | 9,365 | 9,364 | 12,605 | 10,917 | 11,807 |
| NGINX escape | 6,719 | 6,721 | 13,276 | 14,458 | 15,430 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,656 | 67,655 | 92,627 | 145,869 | 147,928 |
| Histogram | 69,515 | 69,514 | 82,161 | 82,074 | 90,275 |
| FIR | 26,838 | 26,838 | 248,968 | 37,804 | 232,635 |
| Heapsort | 168,917 | 168,921 | 176,015 | 169,122 | 206,546 |
| Gzip | 654,447 | 654,401 | 1,542,842 | 1,768,459 | 1,661,548 |
| Composite | 14,904 | 14,904 | 67,644 | 18,994 | 67,636 |
| JSON scan | 51,714 | 51,712 | 184,171 | 247,327 | 212,025 |
| Varints | 54,439 | 54,439 | 102,580 | 103,687 | 107,886 |
| Lookup | 58,972 | 58,972 | 66,993 | 64,775 | 73,675 |
| Fluid | 309,901 | 309,901 | 415,148 | 341,059 | 336,918 |
| Q8 dot | 1,639 | 1,607 | 10,005 | 2,832 | 2,836 |
| Sobel | 30,904 | 30,904 | 100,728 | 100,750 | 92,663 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 47,596 | 47,596 | 68,050 | 73,496 | 77,591 |
| NGINX escape | 44,159 | 44,159 | 123,509 | 98,925 | 131,408 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.24 | 0.32 | 0.54 | 0.21 | 0.19 |
| Histogram | 0.51 | 0.81 | 0.62 | 0.78 | 0.88 |
| FIR | 4.07 | 4.11 | 4.19 | 4.07 | 4.05 |
| Heapsort | 1.59 | 1.72 | 1.48 | 1.72 | 1.69 |
| Gzip | 0.37 | 0.39 | 0.41 | 0.31 | 0.42 |
| Composite | 0.96 | 1.02 | 0.96 | 0.91 | 1.01 |
| JSON scan | 1.97 | 2.28 | 2.54 | 1.89 | 2.42 |
| Varints | 1.49 | 1.93 | 2.11 | 1.44 | 0.97 |
| Lookup | 2.84 | 2.14 | 3.00 | 2.84 | 2.24 |
| Fluid | 0.98 | 0.97 | 1.00 | 0.98 | 1.00 |
| Q8 dot | 1.24 | 1.16 | 1.24 | 0.95 | 1.20 |
| Sobel | 1.97 | 2.13 | 1.65 | 1.74 | 1.73 |
| Block SAD | 2.19 | 2.23 | 2.21 | 2.23 | 2.25 |
| NGINX hash | 0.54 | 0.46 | 0.58 | 0.65 | 0.60 |
| NGINX escape | 0.43 | 0.49 | 0.53 | 0.70 | 0.55 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.907 | 99.919 | 99.916 | 99.908 | 99.906 |
| Histogram | 99.952 | 99.945 | 99.949 | 99.945 | 99.939 |
| FIR | 99.976 | 99.977 | 99.974 | 99.977 | 99.980 |
| Heapsort | 99.965 | 99.962 | 99.965 | 99.965 | 99.964 |
| Gzip | 99.917 | 99.925 | 99.923 | 99.923 | 99.923 |
| Composite | 99.929 | 99.936 | 99.934 | 99.935 | 99.927 |
| JSON scan | 99.934 | 99.937 | 99.940 | 99.942 | 99.936 |
| Varints | 99.993 | 99.994 | 99.992 | 99.994 | 99.992 |
| Lookup | 99.998 | 99.998 | 99.997 | 99.998 | 99.997 |
| Fluid | 99.996 | 99.997 | 99.997 | 99.997 | 99.997 |
| Q8 dot | 99.949 | 99.952 | 99.949 | 99.940 | 99.948 |
| Sobel | 99.997 | 99.997 | 99.996 | 99.997 | 99.998 |
| Block SAD | 99.997 | 99.998 | 99.998 | 99.998 | 99.997 |
| NGINX hash | 99.999 | 100.000 | 99.999 | 99.999 | 100.000 |
| NGINX escape | 99.999 | 100.000 | 100.000 | 100.000 | 100.000 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 98.1 | 98.3 | 98.2 | 98.2 | 98.1 |
| Histogram | 98.4 | 98.4 | 98.3 | 98.4 | 97.4 |
| FIR | 98.2 | 98.4 | 98.2 | 98.0 | 98.3 |
| Heapsort | 99.2 | 99.3 | 99.3 | 99.4 | 99.2 |
| Gzip | 98.6 | 98.6 | 98.6 | 98.7 | 98.7 |
| Composite | 98.3 | 98.3 | 98.3 | 98.4 | 98.5 |
| JSON scan | 97.4 | 97.5 | 97.7 | 97.3 | 97.7 |
| Varints | 99.3 | 99.3 | 99.3 | 99.3 | 99.4 |
| Lookup | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Fluid | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Q8 dot | 86.8 | 87.0 | 85.5 | 84.0 | 86.9 |
| Sobel | 99.5 | 99.6 | 99.5 | 99.5 | 99.5 |
| Block SAD | 99.7 | 99.7 | 99.6 | 99.7 | 99.6 |
| NGINX hash | 99.5 | 99.4 | 99.5 | 99.5 | 99.5 |
| NGINX escape | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 118.79 | 119.81 | 539.33 | 122.30 | 121.99 |
| 2 | 118.09 | 119.32 | 536.66 | 121.74 | 120.26 |
| 3 | 118.57 | 120.34 | 537.24 | 122.36 | 122.48 |
| 4 | 122.32 | 123.63 | 555.68 | 125.79 | 125.27 |
| 5 | 123.19 | 123.98 | 557.33 | 126.33 | 125.95 |
| 6 | 120.52 | 121.74 | 547.77 | 123.97 | 123.45 |
| 7 | 122.01 | 123.50 | 553.22 | 125.62 | 125.46 |
| 8 | 119.93 | 121.55 | 549.30 | 123.39 | 123.12 |
| 9 | 117.93 | 119.42 | 536.67 | 121.59 | 121.06 |
| 10 | 119.69 | 120.48 | 539.62 | 123.00 | 122.87 |
| P-core median | 119.81 | 121.02 | 543.69 | 123.20 | 122.99 |
| Median including migrations | 131.78 | 133.53 | 598.45 | 141.20 | 138.20 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 102.06 | 351.94 | 1.50 | 99.776 |
| Prior FTFTLC | 102.87 | 354.57 | 1.53 | 99.812 |
| FTLC | 462.89 | 1595.44 | 1.52 | 99.818 |
| Clang | 104.71 | 360.79 | 1.57 | 99.869 |
| GCC | 104.37 | 359.94 | 1.53 | 99.830 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 62.2 | 63.6 | 60.4 | 62.6 | 61.8 |
| [Histogram](histogram.json.gz) | 75.2 | 74.6 | 74.2 | 75.2 | 74.9 |
| [FIR](fir.json.gz) | 88.2 | 89.0 | 89.9 | 89.4 | 88.6 |
| [Heapsort](heapsort.json.gz) | 86.0 | 86.2 | 84.8 | 85.9 | 86.1 |
| [Gzip](gzip.json.gz) | 70.0 | 70.9 | 69.4 | 69.4 | 71.0 |
| [Composite](composite.json.gz) | 70.5 | 73.2 | 73.6 | 69.8 | 74.1 |
| [JSON scan](structural.json.gz) | 65.6 | 65.8 | 63.7 | 63.6 | 62.2 |
| [Varints](varints.json.gz) | 97.6 | 97.7 | 97.5 | 97.9 | 97.8 |
| [Lookup](lookup.json.gz) | 98.8 | 98.7 | 98.7 | 98.7 | 98.8 |
| [Fluid](fluid.json.gz) | 99.2 | 99.3 | 99.2 | 99.1 | 99.0 |
| [Q8 dot](q8.json.gz) | 46.5 | 47.9 | 46.5 | 49.1 | 46.9 |
| [Sobel](sobel.json.gz) | 99.4 | 99.5 | 99.5 | 99.5 | 99.5 |
| [Block SAD](sad.json.gz) | 99.1 | 99.2 | 99.4 | 99.2 | 99.4 |
| [NGINX hash](nginx_hash.json.gz) | 99.7 | 99.8 | 99.7 | 99.7 | 99.8 |
| [NGINX escape](nginx_escape.json.gz) | 99.8 | 99.8 | 99.7 | 99.6 | 99.7 |
