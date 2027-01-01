# Apple M4 Max performance cores · Q8 after integration

[Method and assembly](../README.md) · [Sample counters and hashes](run.json)

The 750 samples include 316,554 of 590,491 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.893% and the combined share was 99.946%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 3.3989 | 3.4017 | 7.1500 | 8.7725 | 9.5857 | 61.3% |
| Histogram | 4.0611 | 4.0595 | 4.8581 | 4.4796 | 4.5945 | 9.3% |
| FIR | 2.1873 | 2.1871 | 13.8031 | 2.7341 | 11.2856 | 20.0% |
| Heapsort | 13.7473 | 13.7319 | 14.7657 | 17.1157 | 17.6318 | 19.7% |
| Gzip | 75.1342 | 74.9499 | 223.2270 | 197.5871 | 183.6665 | 59.1% |
| Composite | 0.5305 | 0.5299 | 4.1580 | 1.3903 | 4.0937 | 61.8% |
| JSON scan | 4.2767 | 4.2612 | 15.0657 | 14.7439 | 17.4729 | 71.0% |
| Varints | 3.7273 | 3.7291 | 6.3331 | 4.3671 | 5.0526 | 14.6% |
| Lookup | 3.1535 | 3.3083 | 4.7192 | 4.4730 | 5.4836 | 29.5% |
| Fluid | 14.7936 | 14.7994 | 22.0846 | 18.6247 | 18.5305 | 20.2% |
| Q8 dot | 0.1455 | 0.1449 | 0.6724 | 0.1518 | 0.1520 | 4.1% |
| Sobel | 0.6648 | 0.6636 | 4.3009 | 4.0463 | 3.9598 | 83.2% |
| Block SAD | 0.1281 | 0.1281 | 0.1963 | 0.2941 | 0.1489 | 14.0% |
| NGINX hash | 1.7757 | 1.8027 | 4.4496 | 3.8527 | 4.1743 | 53.9% |
| NGINX escape | 1.2075 | 1.2084 | 5.0826 | 5.5210 | 5.8837 | 78.1% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.5% | 4.1% | 4.7% | 4.3% | -0.4% |
| Cycles | 4.4% | 4.4% | 4.2% | 4.2% | 0.0% |
| Instructions | 55.0% | 55.0% | 55.1% | 55.1% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,613 | 8,611 | 18,245 | 22,313 | 24,270 |
| Histogram | 10,108 | 10,105 | 12,096 | 11,145 | 11,420 |
| FIR | 5,463 | 5,464 | 34,526 | 6,821 | 28,075 |
| Heapsort | 35,526 | 35,541 | 38,216 | 44,328 | 45,677 |
| Gzip | 199,975 | 199,516 | 590,781 | 523,429 | 486,761 |
| Composite | 1,430 | 1,430 | 11,230 | 3,744 | 11,025 |
| JSON scan | 12,556 | 12,534 | 44,360 | 43,303 | 51,505 |
| Varints | 10,997 | 10,989 | 18,691 | 12,845 | 14,884 |
| Lookup | 9,087 | 9,543 | 13,700 | 12,975 | 15,907 |
| Fluid | 40,815 | 40,807 | 60,913 | 51,594 | 51,100 |
| Q8 dot | 346 | 346 | 1,599 | 362 | 361 |
| Sobel | 1,783 | 1,783 | 11,557 | 10,919 | 10,681 |
| Block SAD | 359 | 359 | 549 | 823 | 416 |
| NGINX hash | 5,058 | 5,113 | 12,657 | 10,942 | 11,858 |
| NGINX escape | 3,177 | 3,177 | 13,349 | 14,540 | 15,523 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,668 | 67,671 | 92,659 | 145,908 | 147,963 |
| Histogram | 69,538 | 69,535 | 82,187 | 82,098 | 90,300 |
| FIR | 26,852 | 26,853 | 249,059 | 37,823 | 232,717 |
| Heapsort | 169,001 | 168,997 | 176,101 | 169,232 | 206,662 |
| Gzip | 654,729 | 654,685 | 1,543,814 | 1,769,445 | 1,662,341 |
| Composite | 6,336 | 6,342 | 67,659 | 19,000 | 67,655 |
| JSON scan | 51,726 | 51,725 | 184,206 | 247,362 | 212,068 |
| Varints | 54,466 | 54,465 | 102,625 | 103,722 | 107,924 |
| Lookup | 44,710 | 49,270 | 67,026 | 64,810 | 73,717 |
| Fluid | 310,022 | 310,011 | 415,321 | 341,216 | 337,061 |
| Q8 dot | 1,274 | 1,274 | 10,003 | 2,831 | 2,835 |
| Sobel | 10,516 | 10,516 | 100,769 | 100,791 | 92,704 |
| Block SAD | 1,720 | 1,720 | 3,409 | 4,114 | 2,005 |
| NGINX hash | 42,671 | 42,672 | 68,087 | 73,531 | 77,628 |
| NGINX escape | 17,671 | 17,672 | 123,550 | 98,969 | 131,456 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.71 | 1.47 | 2.18 | 1.63 | 1.66 |
| Histogram | 0.47 | 0.40 | 0.55 | 0.58 | 0.43 |
| FIR | 1.51 | 1.39 | 1.26 | 1.30 | 1.48 |
| Heapsort | 0.52 | 0.66 | 0.29 | 0.26 | 0.64 |
| Gzip | 1.20 | 1.31 | 0.80 | 1.29 | 1.17 |
| Composite | 2.19 | 2.16 | 2.62 | 2.21 | 2.09 |
| JSON scan | 1.16 | 1.25 | 1.15 | 0.93 | 1.01 |
| Varints | 0.37 | 0.48 | 0.72 | 0.32 | 0.31 |
| Lookup | 1.62 | 0.88 | 0.66 | 0.32 | 0.56 |
| Fluid | 1.40 | 0.70 | 0.75 | 1.25 | 0.95 |
| Q8 dot | 1.50 | 1.37 | 1.27 | 1.23 | 1.40 |
| Sobel | 0.71 | 0.64 | 0.71 | 0.62 | 0.36 |
| Block SAD | 0.47 | 0.63 | 0.69 | 0.30 | 0.50 |
| NGINX hash | 0.74 | 0.76 | 0.49 | 0.49 | 0.62 |
| NGINX escape | 1.63 | 1.55 | 1.00 | 1.53 | 1.47 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.932 | 99.934 | 99.940 | 99.932 | 99.934 |
| Histogram | 99.933 | 99.928 | 99.925 | 99.921 | 99.927 |
| FIR | 99.945 | 99.945 | 99.944 | 99.946 | 99.945 |
| Heapsort | 99.933 | 99.934 | 99.940 | 99.946 | 99.924 |
| Gzip | 99.950 | 99.949 | 99.954 | 99.949 | 99.953 |
| Composite | 99.955 | 99.951 | 99.944 | 99.955 | 99.940 |
| JSON scan | 99.953 | 99.954 | 99.962 | 99.961 | 99.973 |
| Varints | 99.956 | 99.952 | 99.959 | 99.944 | 99.951 |
| Lookup | 99.954 | 99.951 | 99.950 | 99.945 | 99.950 |
| Fluid | 99.938 | 99.940 | 99.941 | 99.942 | 99.940 |
| Q8 dot | 99.937 | 99.939 | 99.941 | 99.944 | 99.942 |
| Sobel | 99.953 | 99.951 | 99.950 | 99.949 | 99.947 |
| Block SAD | 99.953 | 99.954 | 99.948 | 99.957 | 99.950 |
| NGINX hash | 99.957 | 99.951 | 99.955 | 99.945 | 99.946 |
| NGINX escape | 99.951 | 99.953 | 99.951 | 99.956 | 99.950 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 61.3 | 62.6 | 62.7 | 63.4 | 59.5 |
| Histogram | 55.3 | 54.2 | 53.7 | 52.5 | 53.3 |
| FIR | 57.3 | 59.2 | 56.6 | 56.7 | 60.4 |
| Heapsort | 60.0 | 55.8 | 57.9 | 59.5 | 54.9 |
| Gzip | 58.4 | 57.7 | 57.5 | 56.3 | 56.2 |
| Composite | 55.4 | 56.1 | 55.4 | 56.3 | 54.2 |
| JSON scan | 56.8 | 57.2 | 55.9 | 57.3 | 63.3 |
| Varints | 60.2 | 56.4 | 57.6 | 55.9 | 56.9 |
| Lookup | 48.3 | 46.9 | 50.6 | 47.4 | 48.3 |
| Fluid | 48.0 | 50.2 | 47.2 | 50.0 | 47.6 |
| Q8 dot | 96.9 | 97.2 | 97.3 | 96.6 | 97.1 |
| Sobel | 50.3 | 50.9 | 50.4 | 52.9 | 49.8 |
| Block SAD | 56.3 | 55.6 | 56.6 | 60.5 | 58.4 |
| NGINX hash | 58.2 | 58.4 | 60.8 | 57.9 | 59.4 |
| NGINX escape | 61.1 | 63.6 | 62.5 | 62.3 | 60.1 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 145.89 | 146.72 | 678.24 | 153.49 | 152.96 |
| 2 | 146.22 | 144.72 | 679.04 | 153.34 | 153.23 |
| 3 | 143.25 | 143.17 | 665.11 | 150.32 | 149.16 |
| 4 | 147.62 | 147.03 | 671.76 | 151.29 | 152.92 |
| 5 | 146.76 | 146.78 | 682.22 | 153.74 | 153.40 |
| 6 | 148.22 | 148.69 | 684.77 | 155.28 | 154.93 |
| 7 | 145.18 | 145.13 | 673.10 | 152.22 | 151.08 |
| 8 | 141.19 | 141.23 | 656.35 | 148.77 | 148.01 |
| 9 | 139.40 | 140.05 | 645.41 | 146.16 | 146.35 |
| 10 | 137.60 | 137.90 | 638.62 | 144.71 | 143.77 |
| P-core median | 145.53 | 144.93 | 672.43 | 151.75 | 152.00 |
| Median including migrations | 150.74 | 150.81 | 695.99 | 162.79 | 159.73 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 44.8 | 44.9 | 42.7 | 43.8 | 44.4 |
| [Histogram](histogram.json.gz) | 54.6 | 52.3 | 53.6 | 54.7 | 53.4 |
| [FIR](fir.json.gz) | 53.2 | 53.9 | 55.2 | 52.6 | 52.5 |
| [Heapsort](heapsort.json.gz) | 50.5 | 50.4 | 50.4 | 48.2 | 50.6 |
| [Gzip](gzip.json.gz) | 51.2 | 49.0 | 47.3 | 47.1 | 47.8 |
| [Composite](composite.json.gz) | 52.8 | 51.8 | 54.2 | 51.2 | 53.4 |
| [JSON scan](structural.json.gz) | 58.0 | 59.0 | 56.5 | 56.8 | 56.8 |
| [Varints](varints.json.gz) | 54.0 | 54.2 | 53.9 | 54.9 | 54.3 |
| [Lookup](lookup.json.gz) | 59.3 | 57.6 | 58.9 | 58.3 | 57.9 |
| [Fluid](fluid.json.gz) | 56.1 | 57.4 | 55.9 | 54.2 | 54.8 |
| [Q8 dot](q8.json.gz) | 55.7 | 56.7 | 56.9 | 58.7 | 57.3 |
| [Sobel](sobel.json.gz) | 54.2 | 54.5 | 55.7 | 53.9 | 54.1 |
| [Block SAD](sad.json.gz) | 54.5 | 54.5 | 56.5 | 53.6 | 55.2 |
| [NGINX hash](nginx_hash.json.gz) | 55.9 | 55.6 | 55.8 | 55.6 | 56.1 |
| [NGINX escape](nginx_escape.json.gz) | 58.4 | 58.5 | 58.9 | 58.1 | 58.6 |
