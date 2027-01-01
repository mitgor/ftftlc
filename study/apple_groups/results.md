# Apple Silicon · M4 Max

[Assembly and method](README.md) · [Raw samples](run.json) · [Rebuild check](rebuild.json) · [Windows comparison](../windows/results/summary.md)

All 15 workloads used plain `-O3`. Prior FTFTLC is the merge of PR #18. Each of the 750 samples includes at least two CPU seconds from batches with at least 99% of instructions on performance cores. The controller accepted 303,345 of 365,538 batches in chronological order. The table below also reports CPU time including migrations.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.2939 | 2.2920 | 4.7968 | 5.8694 | 6.3835 | 60.9% |
| Histogram | 2.7491 | 2.7666 | 3.2882 | 3.0542 | 3.1607 | 10.0% |
| FIR | 1.4742 | 1.4702 | 9.6759 | 1.8377 | 7.6378 | 19.8% |
| Heapsort | 8.9733 | 9.0264 | 9.6765 | 11.2088 | 11.5019 | 19.9% |
| Gzip | 49.7379 | 49.7511 | 147.2679 | 130.2525 | 119.8841 | 58.5% |
| Composite | 0.3629 | 0.3640 | 2.8773 | 0.9564 | 2.8130 | 62.0% |
| JSON scan | 3.1905 | 3.1872 | 11.2957 | 10.9800 | 12.9618 | 70.9% |
| Varints | 2.8909 | 2.8558 | 4.8296 | 3.3310 | 3.7512 | 13.2% |
| Lookup | 2.5798 | 2.9547 | 3.5044 | 3.3235 | 4.0642 | 22.4% |
| Fluid | 15.0105 | 15.0049 | 22.4327 | 18.9601 | 18.7786 | 20.1% |
| Q8 dot | 0.0984 | 0.0984 | 0.4542 | 0.1027 | 0.1025 | 4.0% |
| Sobel | 0.6891 | 0.6892 | 4.4099 | 4.1500 | 4.0778 | 83.1% |
| Block SAD | 0.1393 | 0.1394 | 0.2132 | 0.3199 | 0.1618 | 13.9% |
| NGINX hash | 1.9642 | 1.9460 | 4.8484 | 4.1953 | 4.5448 | 53.2% |
| NGINX escape | 1.1608 | 1.1620 | 4.8571 | 5.2828 | 5.6394 | 78.0% |

## Composite

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 61.9% | 62.0% | 87.1% | 87.1% | 0.3% |
| Cycles | 62.0% | 62.0% | 87.0% | 87.1% | 0.0% |
| Instructions | 51.2% | 61.9% | 86.3% | 89.3% | 22.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,620 | 8,591 | 18,130 | 22,210 | 24,187 |
| Histogram | 10,078 | 10,075 | 12,054 | 11,131 | 11,414 |
| FIR | 5,451 | 5,453 | 34,912 | 6,808 | 28,127 |
| Heapsort | 35,207 | 35,338 | 37,971 | 44,061 | 45,195 |
| Gzip | 195,804 | 195,723 | 579,429 | 512,624 | 471,942 |
| Composite | 1,420 | 1,420 | 11,232 | 3,736 | 10,962 |
| JSON scan | 12,543 | 12,570 | 44,176 | 42,895 | 50,981 |
| Varints | 11,262 | 11,008 | 18,724 | 12,880 | 14,567 |
| Lookup | 9,994 | 11,560 | 13,682 | 12,962 | 15,900 |
| Fluid | 40,738 | 40,743 | 60,823 | 51,476 | 51,000 |
| Q8 dot | 346 | 346 | 1,597 | 361 | 360 |
| Sobel | 1,780 | 1,779 | 11,404 | 10,727 | 10,530 |
| Block SAD | 358 | 358 | 547 | 821 | 415 |
| NGINX hash | 5,113 | 5,059 | 12,617 | 10,932 | 11,824 |
| NGINX escape | 3,167 | 3,167 | 13,244 | 14,439 | 15,417 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,643 | 67,643 | 92,606 | 145,839 | 147,890 |
| Histogram | 69,503 | 69,503 | 82,145 | 82,061 | 90,258 |
| FIR | 26,835 | 26,835 | 248,952 | 37,800 | 232,619 |
| Heapsort | 168,881 | 168,880 | 175,971 | 169,075 | 206,493 |
| Gzip | 654,097 | 654,078 | 1,541,941 | 1,767,600 | 1,660,690 |
| Composite | 7,231 | 9,275 | 67,626 | 18,988 | 67,619 |
| JSON scan | 51,695 | 51,694 | 184,104 | 247,266 | 211,957 |
| Varints | 54,437 | 54,438 | 102,578 | 103,686 | 107,881 |
| Lookup | 51,351 | 54,843 | 66,993 | 64,776 | 73,676 |
| Fluid | 309,979 | 309,987 | 415,269 | 341,164 | 337,023 |
| Q8 dot | 1,273 | 1,273 | 10,000 | 2,831 | 2,835 |
| Sobel | 10,513 | 10,512 | 100,748 | 100,769 | 92,681 |
| Block SAD | 1,719 | 1,719 | 3,407 | 4,112 | 2,004 |
| NGINX hash | 42,663 | 42,664 | 68,069 | 73,515 | 77,611 |
| NGINX escape | 17,666 | 17,666 | 123,528 | 98,944 | 131,427 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.61 | 0.67 | 0.81 | 1.02 | 0.23 |
| Histogram | 0.58 | 0.92 | 0.58 | 0.87 | 0.62 |
| FIR | 0.70 | 0.51 | 0.41 | 0.77 | 0.49 |
| Heapsort | 0.26 | 0.35 | 0.23 | 0.31 | 0.13 |
| Gzip | 0.07 | 0.08 | 0.07 | 0.10 | 0.18 |
| Composite | 0.54 | 0.52 | 0.54 | 0.57 | 0.70 |
| JSON scan | 0.54 | 0.23 | 1.00 | 1.26 | 1.23 |
| Varints | 0.99 | 1.72 | 1.07 | 0.86 | 0.61 |
| Lookup | 2.62 | 0.54 | 0.56 | 0.31 | 0.42 |
| Fluid | 1.51 | 1.61 | 1.47 | 1.65 | 1.35 |
| Q8 dot | 1.53 | 1.27 | 1.53 | 1.36 | 1.51 |
| Sobel | 1.83 | 1.79 | 1.61 | 1.54 | 1.30 |
| Block SAD | 0.56 | 0.51 | 0.51 | 0.36 | 0.49 |
| NGINX hash | 1.15 | 1.06 | 1.39 | 1.35 | 1.08 |
| NGINX escape | 0.81 | 0.65 | 0.41 | 0.69 | 0.91 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 100.000 | 99.999 | 99.999 | 100.000 | 99.999 |
| Histogram | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| FIR | 99.999 | 100.000 | 100.000 | 100.000 | 100.000 |
| Heapsort | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Gzip | 100.000 | 100.000 | 99.999 | 100.000 | 100.000 |
| Composite | 99.998 | 99.998 | 99.998 | 99.999 | 99.999 |
| JSON scan | 99.996 | 99.996 | 99.996 | 99.997 | 99.996 |
| Varints | 99.998 | 99.997 | 99.997 | 99.997 | 99.997 |
| Lookup | 99.994 | 99.995 | 99.995 | 99.994 | 99.994 |
| Fluid | 99.939 | 99.939 | 99.948 | 99.945 | 99.942 |
| Q8 dot | 99.999 | 99.999 | 99.999 | 99.999 | 99.999 |
| Sobel | 99.941 | 99.946 | 99.938 | 99.939 | 99.942 |
| Block SAD | 99.951 | 99.959 | 99.952 | 99.955 | 99.950 |
| NGINX hash | 99.969 | 99.963 | 99.964 | 99.955 | 99.964 |
| NGINX escape | 99.962 | 99.964 | 99.964 | 99.968 | 99.969 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Histogram | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| FIR | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Heapsort | 99.7 | 99.7 | 99.7 | 99.6 | 99.7 |
| Gzip | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Composite | 99.5 | 99.3 | 99.3 | 99.3 | 99.0 |
| JSON scan | 99.2 | 99.4 | 99.3 | 99.3 | 99.4 |
| Varints | 99.7 | 99.7 | 99.7 | 99.6 | 99.6 |
| Lookup | 98.1 | 98.5 | 98.2 | 98.3 | 98.3 |
| Fluid | 97.4 | 97.3 | 97.3 | 97.2 | 97.5 |
| Q8 dot | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Sobel | 94.5 | 94.4 | 94.5 | 94.3 | 93.5 |
| Block SAD | 93.4 | 92.7 | 92.9 | 92.2 | 92.8 |
| NGINX hash | 98.2 | 98.0 | 98.0 | 98.0 | 98.0 |
| NGINX escape | 98.8 | 98.8 | 98.8 | 98.8 | 98.8 |

## Changes from PR #18

Negative percentages indicate reductions from PR #18. The last column counts paired samples where the new build used less CPU time. All five workers started each numbered sample together.

| Workload | CPU time | Cycles | Retired instructions | Lower CPU time |
|---|---:|---:|---:|---:|
| Decimal | +0.08% | +0.34% | 0.00% | 6/10 |
| Histogram | -0.63% | +0.04% | 0.00% | 8/10 |
| FIR | +0.28% | -0.02% | 0.00% | 5/10 |
| Heapsort | -0.59% | -0.37% | 0.00% | 8/10 |
| Gzip | -0.03% | +0.04% | 0.00% | 5/10 |
| Composite | -0.29% | -0.03% | -22.04% | 6/10 |
| JSON scan | +0.11% | -0.21% | 0.00% | 7/10 |
| Varints | +1.23% | +2.30% | 0.00% | 1/10 |
| Lookup | -12.69% | -13.54% | -6.37% | 10/10 |
| Fluid | +0.04% | -0.01% | 0.00% | 6/10 |
| Q8 dot | -0.01% | +0.14% | 0.00% | 5/10 |
| Sobel | 0.00% | +0.06% | 0.00% | 4/10 |
| Block SAD | -0.09% | +0.03% | +0.01% | 4/10 |
| NGINX hash | +0.94% | +1.07% | 0.00% | 0/10 |
| NGINX escape | -0.10% | 0.00% | 0.00% | 5/10 |

## CPU time including all batches in µs

Each sample includes every recorded batch up to that worker’s stopping point. Time spent waiting at the synchronization barrier is excluded.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.2949 | 2.2925 | 4.7968 | 5.8694 | 6.3836 |
| Histogram | 2.7551 | 2.7774 | 3.2969 | 3.0545 | 3.1657 |
| FIR | 1.4742 | 1.4702 | 9.6766 | 1.8377 | 7.6391 |
| Heapsort | 8.9733 | 9.0287 | 9.6779 | 11.2262 | 11.5172 |
| Gzip | 49.7379 | 49.7511 | 147.2862 | 130.2651 | 119.8841 |
| Composite | 0.3629 | 0.3640 | 2.8776 | 0.9565 | 2.8130 |
| JSON scan | 3.1909 | 3.1987 | 11.3129 | 11.0190 | 12.9934 |
| Varints | 2.8953 | 2.8677 | 4.8296 | 3.3369 | 3.7663 |
| Lookup | 2.6131 | 2.9892 | 3.5234 | 3.3403 | 4.0858 |
| Fluid | 15.2279 | 15.2543 | 22.6546 | 19.2166 | 19.0310 |
| Q8 dot | 0.0985 | 0.0984 | 0.4542 | 0.1027 | 0.1025 |
| Sobel | 0.7128 | 0.7105 | 4.6635 | 4.3788 | 4.2902 |
| Block SAD | 0.1474 | 0.1467 | 0.2298 | 0.3335 | 0.1710 |
| NGINX hash | 2.0848 | 2.0496 | 5.0484 | 4.4964 | 4.8118 |
| NGINX escape | 1.1791 | 1.1842 | 4.9378 | 5.3522 | 5.7337 |

## Batches retained (%)

Each workload links to its compressed JSON log, including excluded batches. The column order within each raw record is in the `fields` array of [run.json](run.json).

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.7 | 99.7 | 99.6 | 99.7 | 99.6 |
| [Histogram](histogram.json.gz) | 99.6 | 99.6 | 99.9 | 99.6 | 99.7 |
| [FIR](fir.json.gz) | 99.9 | 99.9 | 99.9 | 99.9 | 99.9 |
| [Heapsort](heapsort.json.gz) | 99.4 | 99.4 | 99.3 | 99.4 | 99.4 |
| [Gzip](gzip.json.gz) | 100.0 | 99.9 | 99.9 | 99.9 | 100.0 |
| [Composite](composite.json.gz) | 98.3 | 98.5 | 98.4 | 97.6 | 98.7 |
| [JSON scan](structural.json.gz) | 98.1 | 97.9 | 97.8 | 98.0 | 97.9 |
| [Varints](varints.json.gz) | 98.5 | 98.4 | 98.4 | 98.4 | 98.5 |
| [Lookup](lookup.json.gz) | 94.1 | 92.7 | 93.1 | 94.0 | 93.4 |
| [Fluid](fluid.json.gz) | 82.2 | 82.4 | 81.5 | 82.7 | 81.1 |
| [Q8 dot](q8.json.gz) | 99.6 | 99.7 | 99.7 | 99.7 | 99.6 |
| [Sobel](sobel.json.gz) | 54.7 | 52.7 | 54.4 | 54.5 | 53.1 |
| [Block SAD](sad.json.gz) | 44.5 | 47.8 | 50.1 | 46.2 | 46.8 |
| [NGINX hash](nginx_hash.json.gz) | 66.6 | 66.8 | 66.3 | 66.8 | 66.6 |
| [NGINX escape](nginx_escape.json.gz) | 87.0 | 86.2 | 87.2 | 85.8 | 86.1 |

## Separate repeat and table occupancy

These [additional samples](repeat/run.json) use the original five executables and the same timing protocol. They are excluded from the main tables. Each row links to the compressed batch log. The standard lookup has 75% hits. Both [additional fixtures](../windows/probes.py) have 50% hits. All three query 1,024 slots 2,048 times. Compare builds within each row.

| Input | FTFTLC µs | PR #18 µs | FTLC µs | Clang µs | GCC µs | Time change | FTFTLC batches retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Lookup, 75% full](repeat/lookup.json.gz) | 2.5586 | 2.9427 | 3.4738 | 3.2868 | 4.0252 | -13.05% | 99.7% |
| [Compositing](repeat/composite.json.gz) | 0.4109 | 0.4090 | 3.2716 | 1.0759 | 3.1972 | +0.46% | 97.1% |
| [Lookup, 25% full](repeat/lookup-256.json.gz) | 0.9939 | 1.2183 | 2.2548 | 1.1840 | 2.6227 | -18.42% | 99.6% |
| [Lookup, 87.5% full](repeat/lookup-896.json.gz) | 6.2008 | 6.4017 | 15.1681 | 15.8358 | 15.1221 | -3.14% | 100.0% |
