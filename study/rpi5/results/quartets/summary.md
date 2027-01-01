# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.86×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.55× against FTLC, 2.12× against Clang, 2.31× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4834 | 13.8219 | 19.7659 | 19.7351 | FTLC (1.46×) |
| Histogram | 8.6025 | 11.6575 | 11.1220 | 11.4547 | Clang (1.29×) |
| FIR | 7.1813 | 31.8968 | 14.7608 | 34.3153 | Clang (2.06×) |
| Heapsort | 21.6179 | 28.4240 | 31.8635 | 57.1214 | FTLC (1.31×) |
| Gzip | 159.8462 | 351.8301 | 350.7226 | 359.4452 | Clang (2.19×) |
| Composite | 1.6291 | 10.5720 | 4.5130 | 11.0377 | Clang (2.77×) |
| JSON scan | 9.9695 | 31.8357 | 33.6404 | 30.4254 | GCC (3.05×) |
| Varints | 6.9780 | 11.9586 | 11.7095 | 12.8243 | Clang (1.68×) |
| Lookup | 6.5380 | 10.6690 | 11.6705 | 11.7574 | FTLC (1.63×) |
| Fluid | 46.4688 | 76.6680 | 66.7124 | 65.4603 | GCC (1.41×) |
| Q8 dot | 0.2297 | 2.1173 | 0.4132 | 0.3330 | GCC (1.45×) |
| Sobel | 2.8088 | 11.0656 | 11.1151 | 10.3511 | GCC (3.69×) |
| Block SAD | 0.2328 | 0.5595 | 0.8043 | 0.2899 | GCC (1.25×) |
| NGINX hash | 5.0461 | 9.9905 | 9.7625 | 10.4220 | Clang (1.93×) |
| NGINX escape | 5.6784 | 17.1562 | 13.0869 | 15.3397 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9617 → 6.9623 | 0.0% | 16,635.5 → 16,627.3 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 6.5656 → 6.5107 | -0.8% | 15,675.3 → 15,542.3 | -0.8% | 51,254.0 → 51,028.0 | -0.4% |
| Histogram | 8.5819 → 8.5801 | 0.0% | 20,510.0 → 20,488.6 | -0.1% | 67,190.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2328 → 0.2318 | -0.4% | 556.3 → 554.0 | -0.4% | 2,070.0 → 2,071.0 | 0.0% |
| Q8 dot | 0.2295 → 0.2299 | +0.2% | 548.5 → 548.9 | +0.1% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#four-bin-histograms-and-short-q8) · [Earlier grouped lookup and Q8 remainders](../groups/summary.md)

The starting compiler was built from `b4b19df` on main. The optimized compiler was built from `4e449ba`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

The last change affected only the C worker. The Pi reran the full 15-workload suite and the paired comparison at `4e449ba`. For the supplementary trials below, it reran every SAD case and kept the measurements of the native and C++ workers from `68731b0` after confirming identical executable hashes.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,644.85 → 16,601.96 | 41,375.07 → 41,375.07 | 32.06 → 32.04 | 0.25 → 0.13 |
| Lookup | 15,863.91 → 15,832.93 | 51,254.07 → 51,028.08 | 28.20 → 20.35 | 0.33 → 0.50 |
| Histogram | 20,438.61 → 20,499.63 | 67,190.08 → 67,197.08 | 1.45 → 1.71 | 0.31 → 0.46 |
| Block SAD | 556.72 → 553.09 | 2,070.00 → 2,071.00 | 0.00 → 0.00 | 0.02 → 0.01 |
| Q8 dot | 544.72 → 547.29 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 16,007.64 → 15,904.80 | 51,254.01 → 51,028.01 | 33.01 → 28.43 | 0.40 → 0.35 |
| Histogram | 20,498.03 → 20,530.09 | 67,190.01 → 67,197.01 | 1.53 → 1.89 | 0.46 → 0.45 |
| Block SAD | 556.94 → 554.57 | 2,070.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 548.33 → 548.39 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 15,875.20 → 15,741.29 | 23.82 → 21.12 | 0.45 → 0.34 |
| 1 | 15,975.63 → 15,846.85 | 30.13 → 24.60 | 0.36 → 0.39 |
| 2 | 15,955.60 → 15,461.40 | 27.43 → 11.25 | 0.27 → 0.27 |
| 3 | 15,778.79 → 15,514.29 | 22.16 → 13.14 | 0.30 → 0.26 |

## Four-bin histogram and full-size SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../groups/control.json) by SHA-256.

| Input | Earlier `088fad4` | Push `b4b19df` | Tuned `4e449ba` | vs earlier | vs push |
|---|---:|---:|---:|---:|---:|
| Four-bin histogram | 25,390.88 | 25,352.66 | 4,268.57 | -83.19% | -83.16% |
| SAD, 32 blocks | 554.54 | 556.45 | 554.75 | +0.04% | -0.30% |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 32 | 0 | 554.93 | 557.69 | 554.31 | -0.11% | -0.60% |
| 32 | 1 | 554.59 | 556.88 | 556.85 | +0.41% | -0.01% |
| 32 | 2 | 554.26 | 555.92 | 553.51 | -0.14% | -0.43% |
| 32 | 3 | 554.08 | 557.10 | 554.23 | +0.03% | -0.51% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`088fad4`), the push (`b4b19df`) and the grouped loop (`4e449ba`), in that order. The first two binary hashes match the [previous comparison](../groups/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 17,243.81 → 15,724.61 → 15,593.62 | 64.86 → 21.11 → 16.52 | 0.41 → 0.28 → 0.28 |
| 1 | 17,743.31 → 15,928.74 → 15,837.35 | 82.24 → 28.92 → 24.30 | 0.41 → 0.28 → 0.35 |
| 2 | 17,111.47 → 15,651.01 → 15,578.24 | 61.21 → 17.70 → 16.21 | 0.29 → 0.26 → 0.23 |
| 3 | 17,146.23 → 15,662.21 → 15,559.60 | 61.59 → 19.16 → 15.24 | 0.29 → 0.29 → 0.28 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 16,082.59 → 15,788.61 | 34.54 → 23.84 | 0.60 → 0.21 |
| 800 | 17,087.29 → 16,909.82 | 38.11 → 25.72 | 0.32 → 0.62 |
| 832 | 19,149.09 → 19,472.26 | 49.79 → 57.75 | 0.27 → 0.66 |
| 864 | 24,431.64 → 23,999.97 | 77.70 → 54.67 | 0.75 → 0.87 |
| 896 | 29,762.82 → 30,533.93 | 31.09 → 58.91 | 0.66 → 0.67 |
| 928 | 46,766.79 → 46,353.96 | 55.38 → 41.52 | 1.85 → 1.09 |
| 960 | 54,161.97 → 54,349.10 | 38.78 → 40.48 | 2.13 → 1.42 |
| 992 | 102,574.73 → 102,661.95 | 83.13 → 68.06 | 2.86 → 4.05 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,484 | 20,491 |
| 128 | 20,257 | 20,378 |
| 64 | 20,943 | 20,789 |
| 32 | 21,972 | 22,045 |
| 16 | 23,179 | 23,231 |
| 8 | 27,521 | 27,591 |
| 4 | 25,375 | 4,282 |
| 2 | 27,910 | 4,287 |
| 1 | 2,027 | 2,030 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|
| 31 | 294 → 294 (+0.1%) | 319 → 319 (+0.0%) | 356 → 356 (+0.2%) | 456 → 455 (-0.2%) | 740 → 739 (-0.1%) |
| 32 | 237 → 241 (+1.7%) | 330 → 333 (+1.0%) | 363 → 136 (-62.5%) | 467 → 137 (-70.7%) | 131 → 131 (-0.2%) |
| 64 | 390 → 395 (+1.4%) | 573 → 577 (+0.6%) | 656 → 168 (-74.4%) | 872 → 168 (-80.8%) | 147 → 147 (+0.1%) |
| 96 | 548 → 553 (+1.0%) | 813 → 821 (+1.0%) | 934 → 200 (-78.6%) | 1,258 → 200 (-84.1%) | 162 → 162 (+0.1%) |
| 127 | 759 → 763 (+0.4%) | 1,049 → 1,058 (+0.9%) | 1,207 → 472 (-60.9%) | 1,638 → 574 (-65.0%) | 824 → 822 (-0.2%) |
| 128 | 715 → 719 (+0.5%) | 1,059 → 1,063 (+0.4%) | 1,214 → 235 (-80.7%) | 1,284 → 234 (-81.8%) | 177 → 177 (+0.1%) |
| 191 | 1,089 → 1,087 (-0.2%) | 1,522 → 1,536 (+1.0%) | 1,756 → 545 (-68.9%) | 1,872 → 644 (-65.6%) | 854 → 852 (-0.2%) |
| 256 | 1,364 → 1,352 (-0.9%) | 2,000 → 2,016 (+0.8%) | 2,326 → 361 (-84.5%) | 2,131 → 361 (-83.1%) | 236 → 236 (-0.1%) |
| 384 | 1,978 → 1,969 (-0.5%) | 2,952 → 2,959 (+0.2%) | 3,471 → 493 (-85.8%) | 2,982 → 493 (-83.5%) | 294 → 294 (+0.1%) |
| 511 | 2,637 → 2,629 (-0.3%) | 3,896 → 3,904 (+0.2%) | 4,546 → 862 (-81.0%) | 4,012 → 971 (-75.8%) | 1,002 → 999 (-0.3%) |
| 512 | 2,599 → 2,588 (-0.4%) | 3,755 → 3,816 (+1.6%) | 3,632 → 622 (-82.9%) | 3,842 → 621 (-83.8%) | 353 → 353 (+0.1%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.2 | 24.2 | 0.0% |
| Block SAD | 2 | 43.7 | 43.8 | +0.3% |
| Block SAD | 3 | 63.1 | 63.3 | +0.4% |
| Block SAD | 4 | 76.5 | 76.6 | +0.2% |
| Block SAD | 5 | 100.9 | 100.6 | -0.3% |
| Block SAD | 6 | 122.6 | 122.6 | 0.0% |
| Block SAD | 7 | 144.6 | 144.6 | 0.0% |
| Block SAD | 8 | 144.9 | 144.0 | -0.6% |
| Block SAD | 9 | 170.6 | 169.3 | -0.7% |
| Block SAD | 10 | 192.5 | 191.4 | -0.5% |
| Block SAD | 11 | 214.3 | 213.8 | -0.2% |
| Block SAD | 12 | 219.7 | 218.9 | -0.3% |
| Block SAD | 13 | 243.0 | 243.4 | +0.2% |
| Block SAD | 14 | 266.6 | 265.4 | -0.4% |
| Block SAD | 15 | 287.8 | 287.1 | -0.2% |
| Block SAD | 16 | 283.6 | 279.3 | -1.5% |
| Block SAD | 17 | 309.3 | 310.1 | +0.3% |
| Block SAD | 18 | 329.9 | 328.7 | -0.4% |
| Block SAD | 19 | 352.4 | 350.8 | -0.4% |
| Block SAD | 20 | 356.2 | 354.2 | -0.6% |
| Block SAD | 21 | 382.3 | 379.8 | -0.7% |
| Block SAD | 22 | 405.5 | 402.3 | -0.8% |
| Block SAD | 23 | 426.5 | 423.8 | -0.6% |
| Block SAD | 24 | 418.8 | 415.7 | -0.8% |
| Block SAD | 25 | 448.7 | 445.5 | -0.7% |
| Block SAD | 26 | 471.4 | 469.2 | -0.5% |
| Block SAD | 27 | 490.8 | 488.3 | -0.5% |
| Block SAD | 28 | 493.0 | 489.4 | -0.7% |
| Block SAD | 29 | 519.5 | 516.2 | -0.6% |
| Block SAD | 30 | 542.2 | 540.8 | -0.3% |
| Block SAD | 31 | 565.1 | 561.3 | -0.7% |
| Block SAD | 32 | 556.0 | 554.6 | -0.3% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 14.0 | 13.0 | -7.1% |
| Q8 dot | 4 | 13.2 | 13.0 | -1.6% |
| Q8 dot | 5 | 18.0 | 18.0 | 0.0% |
| Q8 dot | 6 | 18.1 | 18.1 | 0.0% |
| Q8 dot | 7 | 20.2 | 20.1 | -0.7% |
| Q8 dot | 8 | 21.3 | 21.3 | 0.0% |
| Q8 dot | 9 | 25.2 | 25.1 | -0.5% |
| Q8 dot | 10 | 26.2 | 26.2 | -0.1% |
| Q8 dot | 11 | 28.3 | 28.3 | +0.1% |
| Q8 dot | 12 | 30.0 | 30.0 | 0.0% |
| Q8 dot | 13 | 34.0 | 34.1 | +0.4% |
| Q8 dot | 14 | 35.6 | 35.6 | +0.1% |
| Q8 dot | 15 | 37.8 | 38.9 | +2.7% |
| Q8 dot | 16 | 38.1 | 38.1 | 0.0% |
| Q8 dot | 17 | 41.2 | 41.2 | 0.0% |
| Q8 dot | 18 | 43.5 | 43.5 | -0.1% |
| Q8 dot | 19 | 46.1 | 45.6 | -1.1% |
| Q8 dot | 20 | 46.0 | 45.9 | -0.2% |
| Q8 dot | 21 | 49.2 | 49.3 | +0.1% |
| Q8 dot | 22 | 51.1 | 51.0 | -0.1% |
| Q8 dot | 23 | 53.6 | 53.3 | -0.6% |
| Q8 dot | 24 | 54.5 | 54.5 | 0.0% |
| Q8 dot | 25 | 59.0 | 58.4 | -0.9% |
| Q8 dot | 26 | 59.2 | 60.1 | +1.5% |
| Q8 dot | 27 | 61.1 | 61.6 | +0.8% |
| Q8 dot | 28 | 62.2 | 62.3 | +0.2% |
| Q8 dot | 29 | 64.9 | 65.4 | +0.7% |
| Q8 dot | 30 | 67.0 | 67.4 | +0.6% |
| Q8 dot | 31 | 69.5 | 69.5 | -0.1% |
| Q8 dot | 32 | 72.0 | 72.0 | 0.0% |
| Q8 dot | 33 | 75.6 | 75.1 | -0.6% |
| Q8 dot | 47 | 104.7 | 104.6 | 0.0% |
| Q8 dot | 63 | 135.1 | 134.8 | -0.2% |
| Q8 dot | 64 | 137.6 | 137.4 | -0.1% |
| Q8 dot | 128 | 267.6 | 268.3 | +0.3% |
| Q8 dot | 255 | 542.0 | 540.8 | -0.2% |
| Q8 dot | 256 | 547.4 | 546.7 | -0.1% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../groups/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 triples and other block counts

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `088fad4` and the starting worker from `b4b19df`. Their SHA-256 hashes match the [previous comparison](../groups/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.02 | 8.03 | 8.02 | -0.01% | -0.10% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | -0.00% | -0.00% |
| Q8 dot | 3 | 13.00 | 14.00 | 13.00 | +0.00% | -7.13% |
| Q8 dot | 4 | 13.01 | 13.23 | 13.00 | -0.01% | -1.74% |
| Q8 dot | 5 | 18.01 | 18.01 | 18.01 | +0.00% | +0.01% |
| Q8 dot | 6 | 18.35 | 18.10 | 18.10 | -1.35% | -0.00% |
| Q8 dot | 7 | 20.01 | 20.30 | 20.09 | +0.37% | -1.06% |
| Q8 dot | 8 | 21.26 | 21.25 | 21.26 | -0.02% | +0.03% |
| Q8 dot | 14 | 35.55 | 35.57 | 35.59 | +0.09% | +0.05% |
| Q8 dot | 16 | 37.96 | 38.14 | 38.13 | +0.44% | -0.03% |
| Q8 dot | 17 | 40.74 | 41.17 | 41.17 | +1.05% | -0.01% |
| Q8 dot | 20 | 47.48 | 45.93 | 45.92 | -3.30% | -0.03% |
| Q8 dot | 21 | 52.52 | 49.32 | 49.24 | -6.24% | -0.15% |
| Q8 dot | 22 | 52.63 | 51.09 | 51.07 | -2.97% | -0.04% |
| Q8 dot | 23 | 55.33 | 53.59 | 53.24 | -3.77% | -0.65% |
| Q8 dot | 24 | 55.14 | 54.47 | 54.49 | -1.19% | +0.03% |
| Q8 dot | 25 | 60.08 | 58.95 | 58.48 | -2.66% | -0.80% |
| Q8 dot | 26 | 60.27 | 59.26 | 60.16 | -0.18% | +1.51% |
| Q8 dot | 27 | 63.16 | 61.05 | 61.55 | -2.54% | +0.83% |
| Q8 dot | 28 | 63.83 | 62.23 | 62.28 | -2.43% | +0.08% |
| Q8 dot | 29 | 68.54 | 64.90 | 65.35 | -4.65% | +0.69% |
| Q8 dot | 30 | 69.14 | 66.99 | 67.37 | -2.56% | +0.56% |
| Q8 dot | 31 | 69.78 | 69.53 | 69.51 | -0.40% | -0.03% |
| Q8 dot | 32 | 71.70 | 72.00 | 71.99 | +0.40% | -0.03% |
| Q8 dot | 33 | 76.36 | 75.50 | 75.00 | -1.77% | -0.66% |
| Q8 dot | 256 | 548.75 | 549.15 | 548.82 | +0.01% | -0.06% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 8.02 | 8.02 | 8.03 | +0.13% | +0.13% |
| 1 | 1 | 8.02 | 8.01 | 8.02 | +0.04% | +0.08% |
| 1 | 2 | 8.02 | 8.02 | 8.03 | +0.01% | +0.09% |
| 1 | 3 | 8.02 | 8.02 | 8.02 | +0.02% | +0.01% |
| 2 | 0 | 9.50 | 9.50 | 9.50 | -0.03% | +0.00% |
| 2 | 1 | 9.50 | 9.50 | 9.50 | -0.02% | -0.03% |
| 2 | 2 | 9.50 | 9.50 | 9.50 | -0.01% | +0.00% |
| 2 | 3 | 9.50 | 9.50 | 9.50 | -0.01% | +0.00% |
| 3 | 0 | 13.00 | 14.01 | 13.00 | +0.00% | -7.17% |
| 3 | 1 | 13.01 | 14.01 | 13.00 | -0.04% | -7.15% |
| 3 | 2 | 13.00 | 14.00 | 13.00 | +0.00% | -7.15% |
| 3 | 3 | 13.00 | 14.00 | 13.00 | +0.00% | -7.14% |
| 4 | 0 | 13.00 | 13.26 | 13.00 | -0.01% | -1.93% |
| 4 | 1 | 13.00 | 13.38 | 13.00 | -0.01% | -2.82% |
| 4 | 2 | 13.00 | 13.24 | 13.00 | -0.01% | -1.76% |
| 4 | 3 | 13.00 | 13.31 | 13.00 | -0.01% | -2.34% |
| 6 | 0 | 18.31 | 18.10 | 18.09 | -1.21% | -0.08% |
| 6 | 1 | 18.30 | 18.09 | 18.10 | -1.11% | +0.05% |
| 6 | 2 | 18.41 | 18.09 | 18.09 | -1.76% | +0.02% |
| 6 | 3 | 18.16 | 18.09 | 18.09 | -0.35% | +0.00% |
| 7 | 0 | 20.02 | 20.29 | 20.09 | +0.34% | -0.99% |
| 7 | 1 | 20.01 | 20.24 | 20.09 | +0.39% | -0.76% |
| 7 | 2 | 20.01 | 20.35 | 20.08 | +0.37% | -1.31% |
| 7 | 3 | 20.01 | 20.17 | 20.08 | +0.35% | -0.44% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 24.2 | -15.0% |
| Block SAD | 3 | `7744d4a` | 75.1 | 63.3 | -15.7% |
| Block SAD | 4 | `6af77b5` | 79.2 | 76.6 | -3.3% |
| Block SAD | 8 | `7744d4a` | 146.9 | 144.0 | -2.0% |
| Block SAD | 16 | `6af77b5` | 281.7 | 280.4 | -0.5% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.1% |
| Q8 dot | 3 | `6af77b5` | 13.4 | 13.0 | -3.3% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.0 | -14.3% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.2 | -20.4% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 37.8 | -9.4% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.0% |
| Q8 dot | 17 | `7744d4a` | 44.7 | 41.2 | -8.0% |
| Q8 dot | 33 | `7744d4a` | 77.4 | 75.0 | -3.0% |

## Measurement conditions

* Raspberry Pi 5 Model B Rev 1.0, four Cortex-A76 cores, 16 KiB pages, Debian 12, `Linux-6.12.119+rpt-rpi-2712-aarch64-with-glibc2.36`.
* All compilers received `-O3 -mcpu=cortex-a76`. Each compiler chose its own code generation and runtime.
* FTFTLC reported `ftftlc 0.5.9-ftftlc.4 (a64-linux, experimental)`.
* FTLC reported `ftlc 0.5.9 (a64-linux, experimental)`.
* Clang reported `Debian clang version 19.1.7 (3~deb12u1)`.
* GCC reported `gcc (Debian 12.2.0-14+deb12u1) 12.2.0`.
* [Standard suite](../../../../benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +19 without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T16:18:37Z to 2027-01-01T16:26:37Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 55.6 to 68.3 °C. Of 96 readings, 0 had nonzero throttle flags.
