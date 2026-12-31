# Apple M4 Max performance-core results

[Method and assembly](README.md) · [All measured intervals](performance.json)

On macOS-27.2.1-arm64-arm-64bit-Mach-O, 750 intervals were used for the tables. The lowest P-core instruction share among them was 99.001% and the combined share was 99.749%. Of 2000 recorded intervals, 1058 fell below 99% and 192 were extra qualifying intervals from concurrent reruns.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings | Rounds |
|---|---:|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6656 | 2.6448 | 5.5696 | 6.7252 | 7.3250 | 60.4% | 6 |
| Histogram | 2.7217 | 2.7206 | 3.2543 | 3.0074 | 3.0974 | 9.5% | 1 |
| FIR | 1.4342 | 1.4366 | 9.2234 | 1.7817 | 7.4205 | 19.5% | 1 |
| Heapsort | 8.8725 | 8.8699 | 9.6530 | 11.2072 | 11.3537 | 20.8% | 1 |
| Gzip | 49.9590 | 49.9660 | 147.0645 | 130.4094 | 120.1031 | 58.4% | 1 |
| Composite | 0.7211 | 0.7204 | 2.8514 | 0.9488 | 2.7852 | 24.0% | 1 |
| JSON scan | 3.1949 | 3.1643 | 11.3500 | 11.0577 | 13.1084 | 71.1% | 1 |
| Varints | 2.8114 | 2.7933 | 4.7207 | 3.2305 | 3.7403 | 13.0% | 1 |
| Lookup | 2.9489 | 2.9536 | 3.4728 | 3.2880 | 4.0486 | 10.3% | 1 |
| Fluid | 10.3248 | 10.3265 | 15.4180 | 13.0413 | 12.9230 | 20.1% | 1 |
| Q8 dot | 0.0919 | 0.0918 | 0.4132 | 0.0940 | 0.0933 | 1.6% | 2 |
| Sobel | 1.1240 | 1.1410 | 4.1251 | 3.8541 | 3.8209 | 70.6% | 8 |
| Block SAD | 0.1165 | 0.1159 | 0.1762 | 0.2637 | 0.1338 | 12.9% | 5 |
| NGINX hash | 3.0878 | 3.0970 | 4.1933 | 3.5215 | 3.8722 | 12.3% | 7 |
| NGINX escape | 2.2545 | 4.3687 | 4.4636 | 4.8003 | 5.1555 | 53.0% | 3 |

## NGINX escape

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 9.0% | 53.0% | 15.3% | 56.3% | 48.4% |
| Cycles | 9.2% | 53.1% | 15.5% | 56.4% | 48.4% |
| Instructions | 8.3% | 55.4% | 30.9% | 66.4% | 51.3% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,688 | 8,670 | 18,337 | 22,255 | 24,289 |
| Histogram | 10,053 | 10,047 | 12,040 | 11,108 | 11,403 |
| FIR | 5,417 | 5,427 | 34,936 | 6,750 | 28,091 |
| Heapsort | 34,890 | 34,845 | 37,930 | 44,031 | 44,607 |
| Gzip | 196,314 | 196,308 | 577,634 | 512,192 | 471,936 |
| Composite | 2,831 | 2,829 | 11,190 | 3,727 | 10,940 |
| JSON scan | 12,555 | 12,435 | 44,568 | 43,411 | 51,466 |
| Varints | 11,037 | 10,982 | 18,559 | 12,696 | 14,708 |
| Lookup | 11,580 | 11,594 | 13,637 | 12,916 | 15,888 |
| Fluid | 40,569 | 40,566 | 60,574 | 51,252 | 50,764 |
| Q8 dot | 356 | 355 | 1,600 | 363 | 361 |
| Sobel | 3,176 | 3,176 | 11,450 | 10,765 | 10,600 |
| Block SAD | 362 | 362 | 550 | 821 | 415 |
| NGINX hash | 9,411 | 9,404 | 12,653 | 11,033 | 11,913 |
| NGINX escape | 6,762 | 13,103 | 13,396 | 14,430 | 15,501 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,652 | 67,648 | 92,611 | 145,853 | 147,904 |
| Histogram | 69,496 | 69,496 | 82,137 | 82,052 | 90,248 |
| FIR | 26,832 | 26,832 | 248,930 | 37,795 | 232,599 |
| Heapsort | 168,860 | 168,861 | 175,950 | 169,048 | 206,464 |
| Gzip | 653,990 | 653,989 | 1,541,651 | 1,767,311 | 1,660,435 |
| Composite | 14,898 | 14,898 | 67,620 | 18,986 | 67,611 |
| JSON scan | 51,689 | 51,689 | 184,088 | 247,243 | 211,923 |
| Varints | 54,431 | 54,431 | 102,567 | 103,677 | 107,873 |
| Lookup | 58,965 | 58,965 | 66,984 | 64,765 | 73,663 |
| Fluid | 309,875 | 309,875 | 415,111 | 341,020 | 336,879 |
| Q8 dot | 1,606 | 1,606 | 9,999 | 2,830 | 2,834 |
| Sobel | 30,905 | 30,905 | 100,728 | 100,751 | 92,663 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 47,595 | 47,595 | 68,050 | 73,498 | 77,590 |
| NGINX escape | 44,157 | 90,736 | 123,509 | 98,919 | 131,402 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.86 | 1.84 | 1.95 | 1.93 | 1.76 |
| Histogram | 0.56 | 0.83 | 0.40 | 0.53 | 0.71 |
| FIR | 0.49 | 0.55 | 0.45 | 0.38 | 0.55 |
| Heapsort | 0.13 | 0.21 | 0.15 | 0.11 | 0.29 |
| Gzip | 0.13 | 0.13 | 0.17 | 0.20 | 0.18 |
| Composite | 0.04 | 0.10 | 0.18 | 0.06 | 0.24 |
| JSON scan | 0.14 | 0.16 | 0.28 | 0.59 | 0.20 |
| Varints | 0.34 | 0.17 | 0.29 | 0.18 | 0.26 |
| Lookup | 0.37 | 0.35 | 0.20 | 0.15 | 0.14 |
| Fluid | 0.04 | 0.04 | 0.06 | 0.04 | 0.05 |
| Q8 dot | 0.69 | 0.24 | 0.54 | 0.53 | 0.49 |
| Sobel | 1.72 | 1.55 | 2.01 | 1.35 | 2.22 |
| Block SAD | 0.55 | 0.71 | 0.79 | 1.01 | 0.19 |
| NGINX hash | 0.77 | 0.68 | 0.90 | 0.48 | 1.16 |
| NGINX escape | 0.58 | 0.80 | 0.53 | 0.71 | 0.48 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.430 | 99.500 | 99.642 | 99.551 | 99.510 |
| Histogram | 99.919 | 99.924 | 99.923 | 99.951 | 99.957 |
| FIR | 99.993 | 99.978 | 99.985 | 99.981 | 99.986 |
| Heapsort | 99.946 | 99.949 | 99.938 | 99.935 | 99.947 |
| Gzip | 99.940 | 99.960 | 99.965 | 99.954 | 99.972 |
| Composite | 99.878 | 99.916 | 99.944 | 99.911 | 99.924 |
| JSON scan | 99.956 | 99.967 | 99.960 | 99.951 | 99.920 |
| Varints | 99.910 | 99.907 | 99.944 | 99.951 | 99.971 |
| Lookup | 99.947 | 99.941 | 99.904 | 99.927 | 99.922 |
| Fluid | 99.983 | 99.987 | 99.979 | 99.964 | 99.997 |
| Q8 dot | 99.985 | 99.993 | 99.989 | 99.915 | 99.901 |
| Sobel | 99.339 | 99.306 | 99.398 | 99.372 | 99.406 |
| Block SAD | 99.199 | 99.218 | 99.192 | 99.228 | 99.326 |
| NGINX hash | 99.220 | 99.247 | 99.213 | 99.159 | 99.204 |
| NGINX escape | 99.428 | 99.279 | 99.304 | 99.282 | 99.246 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 98.8 | 98.9 | 99.3 | 99.0 | 99.2 |
| Histogram | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| FIR | 99.8 | 99.8 | 99.9 | 99.8 | 99.8 |
| Heapsort | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| Gzip | 99.8 | 99.8 | 99.9 | 99.8 | 99.8 |
| Composite | 99.4 | 99.5 | 99.4 | 99.4 | 99.5 |
| JSON scan | 99.7 | 99.7 | 99.7 | 99.8 | 99.7 |
| Varints | 99.7 | 99.7 | 99.7 | 99.7 | 99.8 |
| Lookup | 99.7 | 99.7 | 99.7 | 99.7 | 99.8 |
| Fluid | 99.9 | 99.9 | 99.9 | 99.9 | 99.9 |
| Q8 dot | 99.7 | 99.7 | 99.7 | 99.3 | 99.3 |
| Sobel | 92.9 | 87.8 | 95.1 | 87.8 | 91.4 |
| Block SAD | 66.7 | 64.6 | 62.7 | 67.4 | 69.1 |
| NGINX hash | 51.0 | 54.4 | 52.3 | 46.7 | 49.4 |
| NGINX escape | 58.0 | 58.1 | 57.2 | 56.7 | 57.3 |
