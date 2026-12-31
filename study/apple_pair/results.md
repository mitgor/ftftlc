# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #10. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 300,995 of 306,404 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.1867 | 2.1868 | 4.7598 | 5.6556 | 6.1491 | 61.3% |
| Histogram | 2.6384 | 2.6309 | 3.1475 | 2.9261 | 3.0197 | 9.8% |
| FIR | 1.4120 | 1.4074 | 9.2074 | 1.7577 | 7.2663 | 19.7% |
| Heapsort | 8.8159 | 8.8370 | 9.6067 | 11.1326 | 11.3340 | 20.8% |
| Gzip | 49.6951 | 49.6215 | 145.9553 | 129.3269 | 118.9310 | 58.2% |
| Composite | 0.7212 | 0.7200 | 2.8619 | 0.9490 | 2.7876 | 24.0% |
| JSON scan | 3.1402 | 3.1436 | 11.3286 | 10.9335 | 13.0232 | 71.3% |
| Varints | 2.8040 | 2.8069 | 4.6723 | 3.2443 | 3.7347 | 13.6% |
| Lookup | 2.9683 | 2.9713 | 3.4552 | 3.2748 | 4.0115 | 9.4% |
| Fluid | 10.3081 | 10.2966 | 15.3420 | 12.9943 | 12.8708 | 19.9% |
| Q8 dot | 0.0928 | 0.0933 | 0.4221 | 0.0969 | 0.0955 | 2.8% |
| Sobel | 0.4817 | 0.4894 | 3.1877 | 3.0065 | 2.9284 | 83.6% |
| Block SAD | 0.0913 | 0.0912 | 0.1394 | 0.2086 | 0.1053 | 13.3% |
| NGINX hash | 1.4227 | 1.4207 | 3.4699 | 3.0118 | 3.2355 | 52.8% |
| NGINX escape | 1.4530 | 1.5496 | 3.6814 | 4.0061 | 4.2768 | 63.7% |

## NGINX escape

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.3% | 63.7% | 63.8% | 66.0% | 6.2% |
| Cycles | 61.7% | 64.4% | 63.8% | 66.3% | 7.0% |
| Instructions | 57.4% | 58.5% | 68.0% | 68.7% | 2.4% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,540 | 8,523 | 18,635 | 22,208 | 24,155 |
| Histogram | 10,048 | 10,051 | 12,043 | 11,110 | 11,409 |
| FIR | 5,451 | 5,458 | 34,928 | 6,798 | 28,064 |
| Heapsort | 34,765 | 34,855 | 37,873 | 43,952 | 44,726 |
| Gzip | 195,919 | 195,921 | 575,888 | 510,949 | 469,925 |
| Composite | 2,830 | 2,831 | 11,210 | 3,727 | 10,916 |
| JSON scan | 12,395 | 12,414 | 44,657 | 43,168 | 51,331 |
| Varints | 11,043 | 11,065 | 18,474 | 12,787 | 14,712 |
| Lookup | 11,735 | 11,726 | 13,642 | 12,912 | 15,884 |
| Fluid | 40,586 | 40,584 | 60,583 | 51,252 | 50,782 |
| Q8 dot | 351 | 352 | 1,596 | 361 | 360 |
| Sobel | 1,780 | 1,799 | 11,455 | 10,765 | 10,604 |
| Block SAD | 358 | 358 | 546 | 818 | 413 |
| NGINX hash | 5,146 | 5,152 | 12,655 | 11,013 | 11,866 |
| NGINX escape | 5,197 | 5,590 | 13,318 | 14,613 | 15,440 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,641 | 67,641 | 92,601 | 145,834 | 147,884 |
| Histogram | 69,500 | 69,500 | 82,141 | 82,058 | 90,254 |
| FIR | 26,834 | 26,834 | 248,943 | 37,798 | 232,613 |
| Heapsort | 168,873 | 168,873 | 175,965 | 169,069 | 206,486 |
| Gzip | 654,048 | 654,042 | 1,541,809 | 1,767,496 | 1,660,595 |
| Composite | 14,899 | 14,899 | 67,622 | 18,987 | 67,615 |
| JSON scan | 51,691 | 51,691 | 184,092 | 247,254 | 211,936 |
| Varints | 54,433 | 54,433 | 102,571 | 103,681 | 107,877 |
| Lookup | 58,969 | 58,969 | 66,989 | 64,772 | 73,671 |
| Fluid | 309,893 | 309,893 | 415,135 | 341,048 | 336,906 |
| Q8 dot | 1,596 | 1,637 | 10,000 | 2,830 | 2,834 |
| Sobel | 10,941 | 11,497 | 100,725 | 100,748 | 92,661 |
| Block SAD | 1,718 | 1,718 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,659 | 42,659 | 68,053 | 73,499 | 77,595 |
| NGINX escape | 41,090 | 42,111 | 123,509 | 98,925 | 131,408 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.37 | 0.32 | 0.80 | 0.17 | 0.19 |
| Histogram | 0.61 | 0.31 | 0.86 | 0.48 | 0.59 |
| FIR | 0.23 | 0.29 | 0.20 | 0.68 | 0.44 |
| Heapsort | 0.27 | 0.58 | 0.18 | 0.23 | 0.28 |
| Gzip | 0.33 | 0.22 | 0.17 | 0.21 | 0.19 |
| Composite | 0.58 | 0.42 | 0.76 | 0.53 | 0.73 |
| JSON scan | 0.15 | 0.27 | 0.44 | 0.79 | 0.23 |
| Varints | 0.66 | 0.86 | 0.63 | 0.26 | 0.55 |
| Lookup | 0.43 | 0.32 | 0.17 | 0.11 | 0.05 |
| Fluid | 0.20 | 0.06 | 0.09 | 0.10 | 0.19 |
| Q8 dot | 1.57 | 1.71 | 1.36 | 1.58 | 1.06 |
| Sobel | 0.78 | 0.61 | 0.69 | 0.84 | 1.14 |
| Block SAD | 0.69 | 0.51 | 0.69 | 0.70 | 0.46 |
| NGINX hash | 3.45 | 2.97 | 4.19 | 3.10 | 3.67 |
| NGINX escape | 2.84 | 2.81 | 2.14 | 2.48 | 2.39 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Histogram | 100.000 | 100.000 | 99.999 | 100.000 | 99.999 |
| FIR | 99.999 | 100.000 | 99.999 | 99.999 | 99.999 |
| Heapsort | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Gzip | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Composite | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| JSON scan | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Varints | 99.999 | 100.000 | 100.000 | 100.000 | 100.000 |
| Lookup | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Fluid | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Q8 dot | 99.998 | 99.998 | 99.998 | 99.998 | 99.999 |
| Sobel | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Block SAD | 99.999 | 99.999 | 99.998 | 99.999 | 99.999 |
| NGINX hash | 99.987 | 99.983 | 99.985 | 99.979 | 99.983 |
| NGINX escape | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| Histogram | 98.9 | 98.6 | 98.8 | 98.9 | 98.8 |
| FIR | 99.7 | 99.7 | 99.6 | 99.7 | 99.7 |
| Heapsort | 99.4 | 99.5 | 99.3 | 99.5 | 99.4 |
| Gzip | 99.3 | 99.3 | 99.4 | 99.1 | 99.3 |
| Composite | 99.1 | 99.0 | 99.0 | 98.8 | 99.1 |
| JSON scan | 99.7 | 99.7 | 99.8 | 99.8 | 99.7 |
| Varints | 99.7 | 99.8 | 99.8 | 99.7 | 99.8 |
| Lookup | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Fluid | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| Q8 dot | 98.6 | 98.7 | 98.6 | 98.9 | 98.6 |
| Sobel | 99.7 | 99.7 | 99.6 | 99.7 | 99.7 |
| Block SAD | 98.9 | 99.0 | 98.9 | 98.8 | 98.5 |
| NGINX hash | 97.6 | 97.1 | 97.7 | 97.5 | 97.5 |
| NGINX escape | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |

## Changes from PR #10

A negative percentage means FTFTLC used less of that resource. The last column counts samples in which the new compiler used less CPU time than PR #10. Both workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Q8 dot | -0.47% | -0.26% | -2.50% | 8/10 |
| Sobel | -1.57% | -1.03% | -4.84% | 7/10 |
| NGINX escape | -6.23% | -7.05% | -2.43% | 10/10 |
| Block SAD | +0.07% | -0.01% | -0.00% | 3/10 |
| NGINX hash | +0.14% | -0.11% | -0.00% | 7/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.1879 | 2.1868 | 4.7600 | 5.6556 | 6.1491 |
| Histogram | 2.6384 | 2.6313 | 3.1479 | 2.9261 | 3.0198 |
| FIR | 1.4135 | 1.4078 | 9.2074 | 1.7591 | 7.2663 |
| Heapsort | 8.8159 | 8.8370 | 9.6067 | 11.1326 | 11.3340 |
| Gzip | 49.6951 | 49.6215 | 146.0307 | 129.3269 | 119.0804 |
| Composite | 0.7214 | 0.7200 | 2.8628 | 0.9495 | 2.7883 |
| JSON scan | 3.1402 | 3.1436 | 11.3286 | 10.9335 | 13.0232 |
| Varints | 2.8091 | 2.8069 | 4.6723 | 3.2443 | 3.7354 |
| Lookup | 2.9683 | 2.9713 | 3.4552 | 3.2748 | 4.0129 |
| Fluid | 10.3081 | 10.2966 | 15.3420 | 12.9943 | 12.8708 |
| Q8 dot | 0.0931 | 0.0933 | 0.4231 | 0.0969 | 0.0956 |
| Sobel | 0.4817 | 0.4901 | 3.1877 | 3.0068 | 2.9284 |
| Block SAD | 0.0913 | 0.0913 | 0.1394 | 0.2086 | 0.1053 |
| NGINX hash | 1.4271 | 1.4230 | 3.4789 | 3.0172 | 3.2388 |
| NGINX escape | 1.4530 | 1.5496 | 3.6814 | 4.0061 | 4.2768 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 94.37 | 94.60 | 426.95 | 97.29 | 96.55 |
| 2 | 92.51 | 92.81 | 420.28 | 95.26 | 95.03 |
| 3 | 93.15 | 93.47 | 423.58 | 95.81 | 95.47 |
| 4 | 98.40 | 99.94 | 451.41 | 101.19 | 100.62 |
| 5 | 91.46 | 91.40 | 413.73 | 94.28 | 93.57 |
| 6 | 92.43 | 92.47 | 420.69 | 95.48 | 94.54 |
| 7 | 97.15 | 97.31 | 441.71 | 99.89 | 99.61 |
| 8 | 100.04 | 100.69 | 453.43 | 102.31 | 102.32 |
| 9 | 92.28 | 90.50 | 415.49 | 96.81 | 95.62 |
| 10 | 91.28 | 93.06 | 418.92 | 97.00 | 94.94 |
| P-core median | 92.83 | 93.26 | 422.14 | 96.91 | 95.55 |
| Median including migrations | 93.09 | 93.28 | 423.06 | 96.91 | 95.56 |

## Continuous Q8 control

One [independent round](control.json) on the same binaries. All ten consecutive two-second intervals per worker are included.

| Compiler | CPU ns | Cycles | CPU MAD (%) | P-core instructions (%) |
|---|---:|---:|---:|---:|
| FTFTLC | 93.31 | 351.30 | 0.25 | 99.995 |
| Prior FTFTLC | 93.70 | 352.52 | 0.20 | 99.997 |
| FTLC | 424.23 | 1595.52 | 0.37 | 99.998 |
| Clang | 96.47 | 361.57 | 0.13 | 100.000 |
| GCC | 95.78 | 360.27 | 0.37 | 99.999 |

## Additional inputs and Sobel control

These [separate measurements](extra.json) include every interval regardless of placement. The Q8 cases use prefixes of both input planes from the standard fixture. The middle build is [481a137](https://github.com/mitgor/ftftlc/commit/481a137e1dacec9ae7ef86b7f3bfc13df21bfc4d), which already includes the Sobel scheduling change.

| Workload | Build | CPU ns | Cycles | Instructions | CPU MAD (%) | P-core instructions (%) |
|---|---|---:|---:|---:|---:|---:|
| Sobel | PR #10 | 472.06 | 1,794.91 | 11,496.2 | 0.60 | 99.575 |
| Sobel | 481a137 | 467.36 | 1,776.02 | 11,311.2 | 0.87 | 99.524 |
| Sobel | FTFTLC | 465.59 | 1,775.04 | 10,940.2 | 0.73 | 99.452 |
| Q8 × 31 | PR #10 | 11.19 | 44.01 | 333.0 | 0.37 | 99.993 |
| Q8 × 31 | FTFTLC | 11.18 | 43.97 | 264.0 | 0.36 | 99.994 |
| Q8 × 255 | PR #10 | 88.39 | 350.04 | 1,747.1 | 0.26 | 99.737 |
| Q8 × 255 | FTFTLC | 88.35 | 349.75 | 1,647.1 | 0.22 | 99.846 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.9 | 100.0 | 99.9 | 100.0 | 100.0 |
| [Histogram](histogram.json.gz) | 97.8 | 97.9 | 97.7 | 97.5 | 97.9 |
| [FIR](fir.json.gz) | 99.6 | 99.5 | 99.6 | 99.6 | 99.6 |
| [Heapsort](heapsort.json.gz) | 99.1 | 98.9 | 98.7 | 98.6 | 98.8 |
| [Gzip](gzip.json.gz) | 98.2 | 98.6 | 98.5 | 98.3 | 98.4 |
| [Composite](composite.json.gz) | 97.6 | 98.1 | 98.0 | 97.5 | 98.0 |
| [JSON scan](structural.json.gz) | 99.7 | 99.7 | 99.5 | 99.7 | 99.6 |
| [Varints](varints.json.gz) | 99.8 | 99.9 | 99.9 | 99.8 | 99.8 |
| [Lookup](lookup.json.gz) | 99.8 | 99.8 | 99.8 | 99.9 | 99.8 |
| [Fluid](fluid.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Q8 dot](q8.json.gz) | 96.3 | 97.1 | 96.7 | 96.7 | 96.6 |
| [Sobel](sobel.json.gz) | 99.5 | 99.5 | 99.6 | 99.5 | 99.4 |
| [Block SAD](sad.json.gz) | 97.1 | 97.7 | 97.4 | 97.9 | 97.3 |
| [NGINX hash](nginx_hash.json.gz) | 89.8 | 89.2 | 89.5 | 89.5 | 89.7 |
| [NGINX escape](nginx_escape.json.gz) | 99.8 | 99.8 | 99.8 | 99.8 | 99.9 |
