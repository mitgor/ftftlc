# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #28. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 302,595 of 327,896 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.2291 | 2.2353 | 4.6927 | 5.7650 | 6.2578 | 61.3% |
| Histogram | 2.6760 | 2.6725 | 3.1760 | 2.9981 | 3.0639 | 10.7% |
| FIR | 1.5169 | 1.5154 | 9.9421 | 1.8906 | 7.8685 | 19.8% |
| Heapsort | 9.1707 | 9.1213 | 10.0103 | 11.5315 | 11.7543 | 20.5% |
| Gzip | 53.5796 | 53.7445 | 157.2871 | 139.4072 | 128.8104 | 58.4% |
| Composite | 0.3750 | 0.3738 | 3.0156 | 0.9808 | 2.9574 | 61.8% |
| JSON scan | 3.1487 | 3.1631 | 11.2665 | 10.8461 | 13.0164 | 71.0% |
| Varints | 2.9056 | 2.7960 | 4.7192 | 3.2701 | 3.7494 | 11.1% |
| Lookup | 1.5879 | 1.9025 | 3.4537 | 3.2820 | 4.0260 | 51.6% |
| Fluid | 10.3738 | 10.3849 | 15.4226 | 13.0441 | 12.9348 | 19.8% |
| Q8 dot | 0.0912 | 0.0915 | 0.4229 | 0.0978 | 0.0963 | 5.2% |
| Sobel | 0.5175 | 0.5173 | 3.3855 | 3.1665 | 3.0987 | 83.3% |
| Block SAD | 0.0991 | 0.0994 | 0.1514 | 0.2265 | 0.1146 | 13.5% |
| NGINX hash | 1.4494 | 1.4707 | 3.5626 | 3.0778 | 3.3162 | 52.9% |
| NGINX escape | 0.9360 | 0.9312 | 3.9720 | 4.2830 | 4.6103 | 78.1% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.9% | 61.8% | 87.4% | 87.3% | -0.3% |
| Cycles | 61.9% | 62.0% | 87.0% | 87.0% | 0.1% |
| Instructions | 67.8% | 67.8% | 91.0% | 91.0% | 0.1% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,509 | 8,539 | 18,069 | 22,253 | 24,165 |
| Histogram | 10,041 | 10,028 | 12,036 | 11,096 | 11,382 |
| FIR | 5,442 | 5,446 | 34,886 | 6,802 | 28,137 |
| Heapsort | 34,912 | 35,009 | 37,931 | 44,009 | 44,994 |
| Gzip | 196,363 | 197,152 | 580,427 | 514,605 | 475,123 |
| Composite | 1,420 | 1,421 | 11,232 | 3,732 | 10,953 |
| JSON scan | 12,426 | 12,480 | 44,458 | 42,889 | 51,440 |
| Varints | 11,444 | 11,022 | 18,590 | 12,858 | 14,730 |
| Lookup | 6,262 | 7,478 | 13,643 | 12,925 | 15,879 |
| Fluid | 40,596 | 40,598 | 60,588 | 51,263 | 50,806 |
| Q8 dot | 345 | 345 | 1,597 | 362 | 361 |
| Sobel | 1,779 | 1,781 | 11,406 | 10,684 | 10,516 |
| Block SAD | 358 | 358 | 547 | 820 | 414 |
| NGINX hash | 5,145 | 5,141 | 12,636 | 10,911 | 11,817 |
| NGINX escape | 3,166 | 3,167 | 13,344 | 14,474 | 15,432 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,641 | 67,641 | 92,600 | 145,833 | 147,884 |
| Histogram | 69,500 | 69,500 | 82,141 | 82,058 | 90,254 |
| FIR | 26,834 | 26,835 | 248,948 | 37,799 | 232,617 |
| Heapsort | 168,875 | 168,874 | 175,967 | 169,072 | 206,487 |
| Gzip | 654,154 | 654,152 | 1,542,133 | 1,767,809 | 1,660,900 |
| Composite | 6,110 | 6,114 | 67,623 | 18,988 | 67,616 |
| JSON scan | 51,690 | 51,691 | 184,090 | 247,251 | 211,934 |
| Varints | 54,433 | 54,433 | 102,570 | 103,680 | 107,876 |
| Lookup | 41,599 | 41,854 | 66,988 | 64,771 | 73,671 |
| Fluid | 309,893 | 309,893 | 415,133 | 341,048 | 336,906 |
| Q8 dot | 1,286 | 1,286 | 10,000 | 2,830 | 2,834 |
| Sobel | 10,506 | 10,506 | 100,729 | 100,751 | 92,665 |
| Block SAD | 1,718 | 1,718 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,657 | 42,657 | 68,053 | 73,498 | 77,593 |
| NGINX escape | 17,663 | 17,663 | 123,514 | 98,931 | 131,417 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 1.31 | 1.06 | 1.12 | 1.01 | 1.04 |
| Histogram | 0.57 | 1.00 | 0.66 | 0.71 | 1.06 |
| FIR | 0.56 | 0.52 | 0.96 | 0.82 | 0.59 |
| Heapsort | 0.35 | 0.41 | 1.05 | 1.11 | 0.71 |
| Gzip | 3.81 | 3.90 | 4.40 | 4.61 | 4.45 |
| Composite | 1.62 | 1.61 | 2.15 | 1.22 | 2.41 |
| JSON scan | 0.18 | 0.21 | 0.24 | 0.73 | 0.19 |
| Varints | 1.43 | 1.38 | 0.36 | 0.31 | 0.76 |
| Lookup | 0.13 | 0.38 | 0.30 | 0.27 | 0.34 |
| Fluid | 0.50 | 0.34 | 0.32 | 0.24 | 0.12 |
| Q8 dot | 1.74 | 1.07 | 1.29 | 2.19 | 1.36 |
| Sobel | 1.62 | 1.19 | 1.58 | 1.92 | 1.99 |
| Block SAD | 3.97 | 3.90 | 4.29 | 3.53 | 4.52 |
| NGINX hash | 1.80 | 1.80 | 3.27 | 2.64 | 2.45 |
| NGINX escape | 0.73 | 0.66 | 0.74 | 0.91 | 0.75 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.999 | 99.999 | 99.998 | 99.997 | 99.999 |
| Histogram | 99.999 | 99.999 | 99.999 | 99.999 | 100.000 |
| FIR | 100.000 | 99.999 | 99.999 | 100.000 | 99.999 |
| Heapsort | 99.999 | 99.999 | 99.999 | 99.998 | 99.998 |
| Gzip | 99.997 | 99.997 | 99.997 | 99.997 | 99.995 |
| Composite | 99.999 | 99.999 | 99.999 | 99.999 | 99.998 |
| JSON scan | 100.000 | 100.000 | 99.999 | 100.000 | 100.000 |
| Varints | 99.995 | 99.996 | 99.995 | 99.993 | 99.996 |
| Lookup | 99.999 | 99.999 | 99.999 | 100.000 | 99.999 |
| Fluid | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Q8 dot | 99.999 | 99.998 | 99.999 | 99.999 | 99.998 |
| Sobel | 99.993 | 99.995 | 99.994 | 99.993 | 99.994 |
| Block SAD | 99.991 | 99.990 | 99.991 | 99.993 | 99.991 |
| NGINX hash | 99.998 | 99.997 | 99.998 | 99.997 | 99.998 |
| NGINX escape | 99.995 | 99.994 | 99.995 | 99.995 | 99.995 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 98.7 | 98.4 | 98.7 | 98.4 | 98.6 |
| Histogram | 99.6 | 99.5 | 99.5 | 99.6 | 99.6 |
| FIR | 99.2 | 99.2 | 99.2 | 99.3 | 99.2 |
| Heapsort | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Gzip | 98.2 | 97.6 | 98.2 | 98.2 | 97.9 |
| Composite | 99.1 | 98.9 | 99.1 | 99.1 | 98.6 |
| JSON scan | 99.3 | 99.3 | 99.0 | 99.3 | 99.5 |
| Varints | 99.6 | 99.6 | 99.6 | 99.6 | 99.6 |
| Lookup | 99.2 | 98.9 | 99.2 | 99.1 | 99.1 |
| Fluid | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Q8 dot | 98.8 | 98.9 | 99.1 | 99.0 | 98.9 |
| Sobel | 97.7 | 97.5 | 97.5 | 96.5 | 97.4 |
| Block SAD | 98.4 | 98.4 | 98.3 | 98.5 | 98.5 |
| NGINX hash | 98.7 | 98.5 | 98.6 | 98.8 | 98.7 |
| NGINX escape | 98.0 | 98.3 | 98.2 | 98.3 | 98.3 |

## Changes from PR #28

Negative percentages indicate reductions from PR #28. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | -0.28% | -0.36% | 0.00% | 8/10 |
| Histogram | +0.13% | +0.14% | 0.00% | 2/10 |
| FIR | +0.10% | -0.07% | 0.00% | 5/10 |
| Heapsort | +0.54% | -0.28% | 0.00% | 2/10 |
| Gzip | -0.31% | -0.40% | 0.00% | 9/10 |
| Composite | +0.32% | -0.10% | -0.07% | 5/10 |
| JSON scan | -0.46% | -0.43% | 0.00% | 6/10 |
| Varints | +3.92% | +3.82% | 0.00% | 1/10 |
| Lookup | -16.54% | -16.26% | -0.61% | 10/10 |
| Fluid | -0.11% | 0.00% | 0.00% | 6/10 |
| Q8 dot | -0.29% | -0.03% | 0.00% | 5/10 |
| Sobel | +0.04% | -0.11% | 0.00% | 4/10 |
| Block SAD | -0.30% | -0.05% | 0.00% | 5/10 |
| NGINX hash | -1.45% | +0.08% | 0.00% | 8/10 |
| NGINX escape | +0.52% | -0.04% | 0.00% | 2/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.2291 | 2.2353 | 4.6927 | 5.7650 | 6.2578 |
| Histogram | 2.6760 | 2.6725 | 3.1777 | 2.9981 | 3.0639 |
| FIR | 1.5169 | 1.5211 | 9.9421 | 1.8906 | 7.8690 |
| Heapsort | 9.1727 | 9.1222 | 10.0103 | 11.5315 | 11.7584 |
| Gzip | 53.6417 | 54.0731 | 158.6862 | 140.7278 | 129.9801 |
| Composite | 0.3753 | 0.3744 | 3.0160 | 0.9808 | 2.9586 |
| JSON scan | 3.1524 | 3.1641 | 11.2748 | 10.8483 | 13.0164 |
| Varints | 2.9056 | 2.8055 | 4.7192 | 3.2701 | 3.7503 |
| Lookup | 1.5887 | 1.9049 | 3.4537 | 3.2820 | 4.0317 |
| Fluid | 10.3738 | 10.3849 | 15.4226 | 13.0441 | 12.9348 |
| Q8 dot | 0.0931 | 0.0923 | 0.4243 | 0.1002 | 0.0997 |
| Sobel | 0.5225 | 0.5217 | 3.4213 | 3.2080 | 3.1427 |
| Block SAD | 0.1012 | 0.1016 | 0.1551 | 0.2320 | 0.1174 |
| NGINX hash | 1.4500 | 1.4708 | 3.5626 | 3.0780 | 3.3162 |
| NGINX escape | 0.9397 | 0.9327 | 3.9800 | 4.2889 | 4.6151 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 86.3 | 84.9 | 80.9 | 81.4 | 84.3 |
| [Histogram](histogram.json.gz) | 99.5 | 99.7 | 99.8 | 99.8 | 99.7 |
| [FIR](fir.json.gz) | 99.1 | 98.6 | 99.0 | 99.0 | 98.5 |
| [Heapsort](heapsort.json.gz) | 99.7 | 99.7 | 99.8 | 99.7 | 99.7 |
| [Gzip](gzip.json.gz) | 88.7 | 89.4 | 89.7 | 84.6 | 85.6 |
| [Composite](composite.json.gz) | 90.3 | 91.6 | 91.9 | 91.6 | 92.2 |
| [JSON scan](structural.json.gz) | 99.1 | 99.4 | 98.9 | 98.6 | 98.4 |
| [Varints](varints.json.gz) | 99.2 | 99.0 | 99.1 | 99.3 | 99.1 |
| [Lookup](lookup.json.gz) | 98.4 | 99.0 | 98.8 | 99.0 | 98.8 |
| [Fluid](fluid.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Q8 dot](q8.json.gz) | 87.4 | 87.0 | 90.1 | 87.7 | 87.6 |
| [Sobel](sobel.json.gz) | 86.4 | 82.7 | 84.9 | 84.7 | 83.2 |
| [Block SAD](sad.json.gz) | 80.0 | 81.6 | 82.2 | 79.3 | 80.7 |
| [NGINX hash](nginx_hash.json.gz) | 85.0 | 85.4 | 84.0 | 86.5 | 86.5 |
| [NGINX escape](nginx_escape.json.gz) | 97.1 | 96.8 | 97.1 | 96.9 | 96.8 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #28 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 1.6929 | 1.9967 | 3.6834 | 3.4889 | 4.2941 | -15.21% | 98.5% |
| [Compositing](repeat/composite.json.gz) | 0.3883 | 0.3877 | 3.1052 | 1.0197 | 3.0332 | +0.17% | 88.7% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 0.7716 | 1.0443 | 2.3763 | 1.2454 | 2.7925 | -26.11% | 97.8% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 5.8874 | 5.9944 | 15.5671 | 16.3947 | 15.6165 | -1.79% | 95.6% |

## Foreground as output

This [separate check](../apple_cursor/inplace.c) uses the unchanged compositing function with its original input and writes the result over the foreground. Each batch includes one input restore. The first call produces opaque pixels, so later calls preserve them. Only the two FTFTLC builds ran together. These [batches](alias/composite.json.gz) are excluded from the standard charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #28 | 0.3748 | 0.3748 | 1,421 | 6,106 |
| FTFTLC | 0.3744 | 0.3750 | 1,421 | 6,102 |

## Output 8 pixels into the background

The [extra check](../windows/forward.c) uses the unchanged kernel and standard 2,048 pixels. Each output becomes the background input 8 pixels later. The [driver](forward.py) reconstructs that dependency in scalar order and checks the output. Each batch includes one input restore. The [two-worker measurements](forward/run.json) and [raw batches](forward/composite.json.gz) are separate from the main charts.

| Build | CPU µs | CPU µs including migrations | Cycles | Instructions |
|---|---:|---:|---:|---:|
| PR #28 | 2.6618 | 2.6618 | 10,343 | 67,638 |
| FTFTLC | 2.2061 | 2.2061 | 8,601 | 9,281 |

## Varint timing repeat

The [316-byte decoder](varints.asm) moved by 16 bytes. Its machine code was identical. The [additional run](varints/run.json) uses the same five executables and fixtures. The charts retain the first measurement. [Raw repeat batches](varints/varints.json.gz).

| Run | FTFTLC µs | PR #28 µs | FTLC µs | Clang µs | GCC µs | Time change |
|---|---:|---:|---:|---:|---:|
| Main | 2.9056 | 2.7960 | 4.7192 | 3.2701 | 3.7494 | +3.92% |
| Repeat | 3.5107 | 3.4555 | 5.8924 | 4.0249 | 4.7423 | +1.60% |
