# Apple M4 Max performance cores · Q8 after integration

[Method and assembly](../README.md) · [Sample counters and hashes](run.json)

The 750 samples include 300,862 of 306,888 timed batches. Every included batch ran at least 99% of its instructions on P cores. The lowest share in a two-second sample was 99.918% and the combined share was 99.997%.

## Median CPU time per call in µs

Savings use the faster of Clang and GCC as the denominator. Negative values mean FTFTLC took longer.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | Savings |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.6354 | 2.6362 | 5.5978 | 6.8476 | 7.4366 | 61.5% |
| Histogram | 2.9150 | 2.9173 | 3.4959 | 3.2202 | 3.2976 | 9.5% |
| FIR | 1.5419 | 1.5436 | 9.8105 | 1.9238 | 7.9626 | 19.9% |
| Heapsort | 8.9505 | 8.9874 | 9.6712 | 11.2089 | 11.4690 | 20.1% |
| Gzip | 49.7837 | 49.5189 | 146.9317 | 129.6685 | 119.3286 | 58.3% |
| Composite | 0.3688 | 0.3697 | 2.9329 | 0.9684 | 2.8645 | 61.9% |
| JSON scan | 3.1454 | 3.1554 | 11.1515 | 10.8561 | 12.9760 | 71.0% |
| Varints | 2.8374 | 2.9108 | 4.7709 | 3.3142 | 3.7666 | 14.4% |
| Lookup | 1.8787 | 2.0534 | 3.4701 | 3.2876 | 4.0244 | 42.9% |
| Fluid | 10.6336 | 10.6464 | 15.7690 | 13.3691 | 13.2250 | 19.6% |
| Q8 dot | 0.1201 | 0.1203 | 0.5544 | 0.1256 | 0.1253 | 4.1% |
| Sobel | 0.5034 | 0.5096 | 3.3643 | 3.1237 | 3.0618 | 83.6% |
| Block SAD | 0.0939 | 0.0938 | 0.1432 | 0.2148 | 0.1087 | 13.6% |
| NGINX hash | 1.3929 | 1.4116 | 3.3974 | 2.9367 | 3.1753 | 52.6% |
| NGINX escape | 0.8563 | 0.8621 | 3.6406 | 3.8953 | 4.2295 | 78.0% |

## Q8 dot

The first four columns compare the two FTFTLC builds with Clang and GCC in the same run. Positive percentages mean FTFTLC used less of the indicated resource.

| Metric | Prior vs Clang | New vs Clang | Prior vs GCC | New vs GCC | New vs prior |
|---|---:|---:|---:|---:|---:|
| CPU time | 4.2% | 4.4% | 3.9% | 4.1% | 0.2% |
| Cycles | 4.4% | 4.5% | 4.1% | 4.2% | 0.1% |
| Instructions | 55.0% | 54.5% | 55.1% | 54.6% | -1.0% |

## Median cycles per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 8,553 | 8,562 | 18,132 | 22,284 | 24,169 |
| Histogram | 10,038 | 10,038 | 12,031 | 11,086 | 11,352 |
| FIR | 5,420 | 5,422 | 34,374 | 6,770 | 27,942 |
| Heapsort | 34,995 | 35,184 | 37,875 | 43,915 | 44,951 |
| Gzip | 196,189 | 195,112 | 579,076 | 511,077 | 470,053 |
| Composite | 1,418 | 1,423 | 11,212 | 3,733 | 10,948 |
| JSON scan | 12,383 | 12,441 | 43,947 | 42,772 | 51,090 |
| Varints | 11,039 | 11,318 | 18,630 | 12,820 | 14,639 |
| Lookup | 7,401 | 8,085 | 13,671 | 12,936 | 15,839 |
| Fluid | 40,641 | 40,625 | 60,636 | 51,301 | 50,841 |
| Q8 dot | 346 | 346 | 1,599 | 362 | 361 |
| Sobel | 1,778 | 1,780 | 11,482 | 10,818 | 10,646 |
| Block SAD | 358 | 358 | 547 | 820 | 414 |
| NGINX hash | 5,047 | 5,124 | 12,617 | 10,875 | 11,841 |
| NGINX escape | 3,167 | 3,167 | 13,313 | 14,423 | 15,420 |

## Median retired instructions per call

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 67,650 | 67,650 | 92,618 | 145,858 | 147,911 |
| Histogram | 69,505 | 69,505 | 82,148 | 82,063 | 90,260 |
| FIR | 26,835 | 26,835 | 248,950 | 37,800 | 232,619 |
| Heapsort | 168,873 | 168,873 | 175,965 | 169,069 | 206,486 |
| Gzip | 654,039 | 654,040 | 1,541,795 | 1,767,494 | 1,660,594 |
| Composite | 6,114 | 6,140 | 67,622 | 18,987 | 67,615 |
| JSON scan | 51,691 | 51,691 | 184,091 | 247,253 | 211,935 |
| Varints | 54,433 | 54,433 | 102,571 | 103,681 | 107,877 |
| Lookup | 41,853 | 42,238 | 66,988 | 64,771 | 73,670 |
| Fluid | 309,894 | 309,895 | 415,138 | 341,052 | 336,909 |
| Q8 dot | 1,287 | 1,274 | 10,003 | 2,831 | 2,835 |
| Sobel | 10,505 | 10,509 | 100,725 | 100,749 | 92,661 |
| Block SAD | 1,718 | 1,718 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 42,656 | 42,656 | 68,050 | 73,495 | 77,591 |
| NGINX escape | 17,661 | 17,661 | 123,509 | 98,924 | 131,408 |

## Median absolute deviation as a percentage of median CPU time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.98 | 3.01 | 2.73 | 2.93 | 3.07 |
| Histogram | 2.37 | 2.45 | 2.44 | 2.40 | 2.42 |
| FIR | 0.26 | 0.29 | 0.25 | 0.32 | 0.18 |
| Heapsort | 0.41 | 0.55 | 0.37 | 0.32 | 0.40 |
| Gzip | 0.06 | 0.02 | 0.08 | 0.08 | 0.13 |
| Composite | 0.46 | 1.10 | 1.04 | 0.48 | 0.75 |
| JSON scan | 0.29 | 0.44 | 0.79 | 0.48 | 0.36 |
| Varints | 1.18 | 0.87 | 0.29 | 0.56 | 0.31 |
| Lookup | 1.03 | 1.66 | 0.29 | 0.15 | 0.12 |
| Fluid | 0.31 | 0.44 | 0.66 | 0.41 | 0.35 |
| Q8 dot | 1.29 | 1.31 | 1.02 | 1.13 | 1.12 |
| Sobel | 0.84 | 0.40 | 0.71 | 0.62 | 0.59 |
| Block SAD | 0.53 | 0.68 | 0.45 | 0.91 | 0.93 |
| NGINX hash | 0.36 | 1.10 | 0.79 | 0.88 | 0.71 |
| NGINX escape | 0.65 | 0.72 | 0.68 | 0.36 | 0.85 |

## Percentage of instructions on P cores

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.992 | 99.992 | 99.992 | 99.992 | 99.991 |
| Histogram | 99.998 | 99.998 | 99.997 | 99.998 | 99.999 |
| FIR | 99.999 | 100.000 | 99.999 | 99.999 | 100.000 |
| Heapsort | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Gzip | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Composite | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| JSON scan | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Varints | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Lookup | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Fluid | 99.999 | 99.999 | 99.999 | 99.999 | 100.000 |
| Q8 dot | 99.954 | 99.949 | 99.957 | 99.949 | 99.956 |
| Sobel | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| Block SAD | 99.999 | 99.999 | 100.000 | 99.999 | 99.999 |
| NGINX hash | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |
| NGINX escape | 100.000 | 100.000 | 100.000 | 100.000 | 100.000 |

## Process CPU time as a percentage of wall time

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 99.5 | 99.5 | 99.5 | 99.5 | 99.5 |
| Histogram | 99.6 | 99.5 | 99.6 | 99.6 | 99.6 |
| FIR | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Heapsort | 99.7 | 99.7 | 99.7 | 99.8 | 99.7 |
| Gzip | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| Composite | 99.8 | 99.8 | 99.7 | 99.8 | 99.7 |
| JSON scan | 99.8 | 99.8 | 99.8 | 99.8 | 99.7 |
| Varints | 99.8 | 99.8 | 99.8 | 99.8 | 99.8 |
| Lookup | 99.8 | 99.8 | 99.8 | 99.7 | 99.7 |
| Fluid | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Q8 dot | 94.7 | 94.0 | 94.6 | 95.4 | 94.2 |
| Sobel | 99.7 | 99.7 | 99.7 | 99.7 | 99.7 |
| Block SAD | 99.6 | 99.7 | 99.7 | 99.7 | 99.7 |
| NGINX hash | 99.8 | 99.8 | 99.7 | 99.8 | 99.8 |
| NGINX escape | 99.8 | 99.8 | 99.7 | 99.7 | 99.7 |

## Paired Q8 CPU time in ns per call

Workers began each numbered sample together. Each call computes 256 signed 32-byte dot products.

| Sample | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| 1 | 119.72 | 120.02 | 549.87 | 124.92 | 124.67 |
| 2 | 124.18 | 124.26 | 575.94 | 129.68 | 129.22 |
| 3 | 121.66 | 122.20 | 565.02 | 127.97 | 126.98 |
| 4 | 122.59 | 122.75 | 566.48 | 128.31 | 128.15 |
| 5 | 122.04 | 121.96 | 564.82 | 127.85 | 127.34 |
| 6 | 120.48 | 120.61 | 557.61 | 126.25 | 125.84 |
| 7 | 119.11 | 119.20 | 551.27 | 124.64 | 124.20 |
| 8 | 119.00 | 119.14 | 550.64 | 124.71 | 124.29 |
| 9 | 118.49 | 118.54 | 548.32 | 123.97 | 123.72 |
| 10 | 118.57 | 118.82 | 549.25 | 124.35 | 123.98 |
| P-core median | 120.10 | 120.32 | 554.44 | 125.58 | 125.26 |
| Median including migrations | 122.60 | 122.88 | 566.03 | 129.05 | 128.51 |

## Batches retained (%)

The workload links contain the complete compressed JSON records in chronological order.

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| [Decimal](decimal.json.gz) | 99.4 | 99.2 | 98.8 | 98.9 | 99.2 |
| [Histogram](histogram.json.gz) | 99.6 | 99.7 | 99.7 | 99.6 | 99.6 |
| [FIR](fir.json.gz) | 99.9 | 99.9 | 100.0 | 100.0 | 100.0 |
| [Heapsort](heapsort.json.gz) | 99.7 | 99.7 | 99.7 | 99.8 | 99.6 |
| [Gzip](gzip.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Composite](composite.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [JSON scan](structural.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Varints](varints.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Lookup](lookup.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [Fluid](fluid.json.gz) | 99.8 | 99.6 | 99.8 | 99.7 | 99.7 |
| [Q8 dot](q8.json.gz) | 77.8 | 78.7 | 78.7 | 79.8 | 78.0 |
| [Sobel](sobel.json.gz) | 100.0 | 99.9 | 100.0 | 100.0 | 100.0 |
| [Block SAD](sad.json.gz) | 99.6 | 99.5 | 99.5 | 99.5 | 99.4 |
| [NGINX hash](nginx_hash.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
| [NGINX escape](nginx_escape.json.gz) | 100.0 | 100.0 | 100.0 | 100.0 | 100.0 |
