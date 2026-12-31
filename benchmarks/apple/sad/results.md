# Apple M4 Max performance cores · FFmpeg SAD load scheduling

[Method and assembly](README.md) · [Sample counters and hashes](run.json)

The 750 samples include 320,176 of 597,507 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.884% and the combined share was 99.949%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.7461 | 2.7409 | 5.8336 | 7.1021 | 7.7345 | 61.3% |
| Histogram | 3.1531 | 3.1537 | 3.7726 | 3.4782 | 3.5617 | 9.3% |
| FIR | 1.7457 | 1.7443 | 11.0469 | 2.1790 | 8.9758 | 19.9% |
| Heapsort | 11.4330 | 11.4291 | 12.2939 | 14.2731 | 14.6609 | 19.9% |
| Gzip | 61.8838 | 61.9597 | 182.1981 | 161.3765 | 149.4335 | 58.6% |
| Composite | 0.9236 | 0.9238 | 3.6482 | 1.2172 | 3.5660 | 24.1% |
| JSON scan | 3.8978 | 3.8916 | 13.8721 | 13.4752 | 16.0516 | 71.1% |
| Varints | 3.4792 | 3.4795 | 5.9889 | 4.0355 | 4.6535 | 13.8% |
| Lookup | 3.5608 | 3.5659 | 4.2605 | 4.0319 | 4.9204 | 11.7% |
| Fluid | 13.2269 | 13.1963 | 19.7123 | 16.6632 | 16.5296 | 20.0% |
| Q8 dot | 0.1203 | 0.1201 | 0.5456 | 0.1232 | 0.1232 | 2.3% |
| Sobel | 0.6605 | 0.6586 | 3.7394 | 3.5430 | 3.4522 | 80.9% |
| Block SAD | 0.1151 | 0.1159 | 0.1756 | 0.2634 | 0.1331 | 13.5% |
| NGINX hash | 1.6343 | 1.6299 | 4.0642 | 3.5265 | 3.8130 | 53.7% |
| NGINX escape | 2.1833 | 2.1833 | 4.3405 | 4.6994 | 5.0157 | 53.5% |

## Block SAD

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 56.0% | 56.3% | 12.9% | 13.5% | 0.7% |
| Cycles | 56.0% | 56.3% | 12.9% | 13.6% | 0.9% |
| Instructions | 58.2% | 58.2% | 14.2% | 14.2% | 0.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,604 | 8,588 | 18,322 | 22,222 | 24,220 |
| Histogram | 10,055 | 10,052 | 12,051 | 11,108 | 11,377 |
| FIR | 5,442 | 5,441 | 34,443 | 6,797 | 27,999 |
| Heapsort | 35,342 | 35,345 | 38,043 | 44,199 | 45,299 |
| Gzip | 199,390 | 199,543 | 587,549 | 520,501 | 482,981 |
| Composite | 2,841 | 2,842 | 11,232 | 3,742 | 10,999 |
| JSON scan | 12,526 | 12,492 | 44,584 | 43,264 | 51,712 |
| Varints | 11,084 | 11,067 | 19,136 | 12,818 | 14,801 |
| Lookup | 11,444 | 11,424 | 13,682 | 12,908 | 15,823 |
| Fluid | 40,857 | 40,850 | 60,965 | 51,619 | 51,151 |
| Q8 dot | 353 | 352 | 1,599 | 362 | 361 |
| Sobel | 2,019 | 2,019 | 11,496 | 10,847 | 10,626 |
| Block SAD | 359 | 362 | 548 | 823 | 416 |
| NGINX hash | 5,081 | 5,068 | 12,654 | 10,968 | 11,867 |
| NGINX escape | 6,754 | 6,756 | 13,414 | 14,546 | 15,525 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,653 | 67,653 | 92,625 | 145,865 | 147,922 |
| Histogram | 69,514 | 69,514 | 82,159 | 82,075 | 90,271 |
| FIR | 26,845 | 26,844 | 249,004 | 37,813 | 232,663 |
| Heapsort | 168,935 | 168,934 | 176,028 | 169,147 | 206,560 |
| Gzip | 654,562 | 654,543 | 1,543,322 | 1,768,839 | 1,661,785 |
| Composite | 14,907 | 14,907 | 67,657 | 18,998 | 67,651 |
| JSON scan | 51,727 | 51,728 | 184,218 | 247,373 | 212,088 |
| Varints | 54,475 | 54,475 | 102,638 | 103,731 | 107,936 |
| Lookup | 59,005 | 59,002 | 67,031 | 64,809 | 73,714 |
| Fluid | 310,054 | 310,036 | 415,366 | 341,239 | 337,087 |
| Q8 dot | 1,639 | 1,639 | 10,003 | 2,831 | 2,835 |
| Sobel | 13,178 | 13,178 | 100,766 | 100,790 | 92,700 |
| Block SAD | 1,721 | 1,721 | 3,408 | 4,114 | 2,005 |
| NGINX hash | 42,673 | 42,672 | 68,086 | 73,530 | 77,628 |
| NGINX escape | 44,181 | 44,183 | 123,559 | 98,979 | 131,462 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 3.80 | 3.90 | 2.81 | 4.03 | 4.08 |
| Histogram | 0.66 | 0.87 | 0.67 | 0.92 | 0.76 |
| FIR | 0.76 | 0.90 | 0.62 | 0.84 | 0.65 |
| Heapsort | 1.16 | 1.23 | 0.71 | 0.99 | 1.14 |
| Gzip | 0.29 | 0.70 | 0.45 | 0.24 | 0.41 |
| Composite | 0.53 | 0.71 | 0.58 | 0.64 | 0.67 |
| JSON scan | 0.73 | 0.63 | 0.91 | 1.00 | 1.01 |
| Varints | 0.71 | 0.17 | 0.52 | 0.27 | 0.28 |
| Lookup | 0.58 | 0.47 | 0.62 | 0.58 | 0.77 |
| Fluid | 0.55 | 0.75 | 0.50 | 0.74 | 0.59 |
| Q8 dot | 2.03 | 2.06 | 1.83 | 2.05 | 1.91 |
| Sobel | 1.35 | 1.20 | 0.92 | 0.77 | 0.91 |
| Block SAD | 0.25 | 0.39 | 0.73 | 0.73 | 0.49 |
| NGINX hash | 0.38 | 0.35 | 0.38 | 0.26 | 0.34 |
| NGINX escape | 1.10 | 1.23 | 0.88 | 0.82 | 0.98 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.970 | 99.969 | 99.971 | 99.971 | 99.968 |
| Histogram | 99.951 | 99.954 | 99.947 | 99.948 | 99.950 |
| FIR | 99.945 | 99.943 | 99.951 | 99.947 | 99.949 |
| Heapsort | 99.952 | 99.953 | 99.946 | 99.953 | 99.949 |
| Gzip | 99.961 | 99.962 | 99.964 | 99.964 | 99.960 |
| Composite | 99.955 | 99.950 | 99.940 | 99.960 | 99.938 |
| JSON scan | 99.948 | 99.946 | 99.957 | 99.956 | 99.960 |
| Varints | 99.947 | 99.943 | 99.947 | 99.938 | 99.940 |
| Lookup | 99.956 | 99.956 | 99.952 | 99.955 | 99.961 |
| Fluid | 99.928 | 99.931 | 99.934 | 99.931 | 99.935 |
| Q8 dot | 99.947 | 99.947 | 99.950 | 99.939 | 99.942 |
| Sobel | 99.943 | 99.942 | 99.935 | 99.938 | 99.938 |
| Block SAD | 99.955 | 99.956 | 99.947 | 99.955 | 99.951 |
| NGINX hash | 99.960 | 99.961 | 99.966 | 99.957 | 99.960 |
| NGINX escape | 99.942 | 99.942 | 99.941 | 99.950 | 99.946 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 94.9 | 95.4 | 95.0 | 95.9 | 95.5 |
| Histogram | 91.3 | 90.4 | 90.4 | 90.3 | 90.0 |
| FIR | 82.7 | 84.0 | 85.8 | 82.9 | 85.2 |
| Heapsort | 86.4 | 87.5 | 84.4 | 87.2 | 86.9 |
| Gzip | 61.5 | 60.9 | 61.5 | 63.8 | 63.5 |
| Composite | 57.0 | 55.1 | 54.0 | 58.1 | 55.6 |
| JSON scan | 57.4 | 56.7 | 58.9 | 60.1 | 62.4 |
| Varints | 54.7 | 55.3 | 51.5 | 50.5 | 52.4 |
| Lookup | 54.1 | 57.6 | 55.9 | 57.0 | 56.4 |
| Fluid | 45.3 | 49.4 | 47.7 | 47.4 | 50.7 |
| Q8 dot | 82.4 | 83.2 | 82.6 | 79.4 | 82.2 |
| Sobel | 48.6 | 46.7 | 46.4 | 48.4 | 47.3 |
| Block SAD | 54.7 | 51.9 | 52.3 | 51.1 | 51.1 |
| NGINX hash | 48.2 | 50.6 | 51.7 | 50.6 | 51.2 |
| NGINX escape | 56.6 | 53.6 | 54.8 | 57.2 | 55.4 |

## Paired FFmpeg SAD CPU time in ns per call

Workers began each numbered sample together. Each call computes 32 sums of absolute differences for pairs of 16×16 byte blocks.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 113.04 | 114.02 | 173.00 | 259.13 | 130.51 |
| 2 | 115.26 | 115.81 | 175.98 | 264.44 | 133.27 |
| 3 | 114.86 | 115.91 | 175.29 | 263.38 | 133.28 |
| 4 | 115.05 | 115.98 | 175.82 | 263.43 | 133.04 |
| 5 | 115.44 | 115.93 | 175.90 | 264.56 | 133.10 |
| 6 | 113.86 | 115.10 | 173.53 | 261.21 | 131.69 |
| 7 | 114.21 | 115.36 | 174.05 | 260.92 | 131.99 |
| 8 | 115.12 | 114.99 | 173.83 | 261.16 | 132.54 |
| 9 | 115.30 | 116.28 | 176.63 | 265.07 | 133.84 |
| 10 | 116.73 | 117.42 | 178.38 | 266.90 | 135.15 |
| P-core median | 115.09 | 115.86 | 175.56 | 263.40 | 133.07 |
| Median including migrations | 123.70 | 125.24 | 194.25 | 281.73 | 144.13 |

## Continuous FFmpeg SAD control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 121.87 | 368.22 | 0.56 | 94.430 |
| Prior FTFTLC | 122.51 | 371.29 | 1.33 | 94.095 |
| FTLC | 187.57 | 566.59 | 0.87 | 95.551 |
| Clang | 276.94 | 840.09 | 1.16 | 93.820 |
| GCC | 141.47 | 428.77 | 0.64 | 94.773 |

## SAD load order

A separate [three-worker run](schedule.json.gz) uses the same P-core rule and fixtures. Each row gives the median of ten samples.

| Schedule | CPU ns | Cycles | Instructions | CPU MAD (%) | CPU ns including migrations |
|---|---:|---:|---:|---:|---:|
| 32 bytes, prior | 121.12 | 362.25 | 1720.41 | 1.01 | 131.20 |
| 64 bytes, both forward | 120.37 | 360.78 | 1720.35 | 0.90 | 129.84 |
| 64 bytes, second pair first on B | 119.77 | 359.10 | 1720.43 | 1.14 | 129.98 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 75.1 | 75.0 | 73.2 | 74.1 | 74.7 |
| [Histogram](histogram.json.gz) | 62.7 | 62.4 | 62.8 | 62.3 | 64.0 |
| [FIR](fir.json.gz) | 46.6 | 46.3 | 48.5 | 43.6 | 41.9 |
| [Heapsort](heapsort.json.gz) | 63.0 | 63.9 | 62.0 | 63.4 | 63.3 |
| [Gzip](gzip.json.gz) | 58.6 | 57.8 | 56.1 | 58.7 | 58.4 |
| [Composite](composite.json.gz) | 54.0 | 52.8 | 54.2 | 53.1 | 55.1 |
| [JSON scan](structural.json.gz) | 49.2 | 48.6 | 46.0 | 47.7 | 45.8 |
| [Varints](varints.json.gz) | 43.8 | 42.2 | 41.8 | 44.0 | 43.2 |
| [Lookup](lookup.json.gz) | 60.3 | 59.1 | 56.5 | 59.5 | 60.0 |
| [Fluid](fluid.json.gz) | 53.5 | 53.1 | 52.9 | 50.8 | 52.1 |
| [Q8 dot](q8.json.gz) | 56.1 | 54.9 | 54.8 | 57.2 | 55.8 |
| [Sobel](sobel.json.gz) | 46.7 | 48.4 | 48.8 | 49.0 | 48.1 |
| [Block SAD](sad.json.gz) | 54.8 | 52.5 | 53.4 | 52.6 | 52.4 |
| [NGINX hash](nginx_hash.json.gz) | 58.2 | 56.7 | 58.1 | 56.5 | 57.7 |
| [NGINX escape](nginx_escape.json.gz) | 48.7 | 48.1 | 47.6 | 46.6 | 47.5 |
