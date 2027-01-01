# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.85×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.55× against FTLC, 2.11× against Clang, 2.30× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4424 | 13.7778 | 19.7047 | 19.6877 | FTLC (1.46×) |
| Histogram | 8.6115 | 11.6461 | 11.0609 | 11.4234 | Clang (1.28×) |
| FIR | 7.1675 | 31.7691 | 14.6917 | 34.3212 | Clang (2.05×) |
| Heapsort | 21.3796 | 28.2803 | 31.7534 | 56.4257 | FTLC (1.32×) |
| Gzip | 158.3576 | 351.1498 | 349.0070 | 358.6397 | Clang (2.20×) |
| Composite | 1.6216 | 10.5597 | 4.5051 | 11.0069 | Clang (2.78×) |
| JSON scan | 9.9564 | 31.7919 | 33.5561 | 30.3120 | GCC (3.04×) |
| Varints | 6.9640 | 11.9513 | 11.6714 | 12.8228 | Clang (1.68×) |
| Lookup | 6.8985 | 10.6437 | 11.2460 | 11.6883 | FTLC (1.54×) |
| Fluid | 46.2515 | 76.5119 | 66.6540 | 65.2326 | GCC (1.41×) |
| Q8 dot | 0.2285 | 2.1135 | 0.4110 | 0.3321 | GCC (1.45×) |
| Sobel | 2.8075 | 11.0279 | 11.0997 | 10.3260 | GCC (3.68×) |
| Block SAD | 0.2321 | 0.5588 | 0.8025 | 0.2888 | GCC (1.24×) |
| NGINX hash | 4.9578 | 9.9491 | 9.7472 | 10.3867 | Clang (1.97×) |
| NGINX escape | 5.6437 | 17.0750 | 12.9722 | 15.1766 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 0 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9583 → 6.9544 | -0.1% | 16,625.7 → 16,623.9 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 7.0120 → 7.1316 | +1.7% | 16,759.8 → 17,039.0 | +1.7% | 54,780.0 → 54,780.0 | 0.0% |
| Histogram | 8.5829 → 8.5895 | +0.1% | 20,513.8 → 20,527.7 | +0.1% | 67,187.0 → 67,189.0 | 0.0% |
| Block SAD | 0.2319 → 0.2316 | -0.1% | 554.2 → 553.5 | -0.1% | 2,070.0 → 2,070.0 | 0.0% |
| Q8 dot | 0.2286 → 0.2287 | 0.0% | 546.5 → 546.7 | 0.0% | 1,588.0 → 1,590.0 | +0.1% |

[Code generation and safeguards](../../README.md#q8-pairs-and-short-histograms) · [Earlier Q8 at 20 to 30 blocks](../halves/summary.md)

The starting compiler was built from `d2f060d` on main. The optimized compiler was built from `7b83fe5`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,608.29 → 16,613.24 | 41,375.07 → 41,375.07 | 32.04 → 32.06 | 0.18 → 0.20 |
| Lookup | 17,415.73 → 17,549.58 | 54,780.08 → 54,780.08 | 69.12 → 81.33 | 0.41 → 0.28 |
| Histogram | 20,545.36 → 20,534.21 | 67,187.08 → 67,189.08 | 1.45 → 1.66 | 0.51 → 0.47 |
| Block SAD | 556.83 → 553.08 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.02 → 0.01 |
| Q8 dot | 538.39 → 547.20 | 1,588.00 → 1,590.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 17,399.59 → 17,711.28 | 54,780.01 → 54,780.01 | 74.57 → 86.75 | 0.36 → 0.29 |
| Histogram | 20,511.77 → 20,533.98 | 67,187.01 → 67,189.01 | 1.46 → 1.37 | 0.35 → 0.38 |
| Block SAD | 554.54 → 553.75 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 544.44 → 546.08 | 1,588.00 → 1,590.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 16,988.50 → 17,438.54 | 53.57 → 72.14 | 0.34 → 0.40 |
| 1 | 17,682.33 → 17,202.46 | 86.73 → 61.66 | 0.29 → 0.37 |
| 2 | 17,250.49 → 17,375.02 | 67.14 → 73.23 | 0.23 → 0.23 |
| 3 | 17,371.87 → 17,345.33 | 72.94 → 71.50 | 0.25 → 0.23 |

## Isolating the lookup retry count

This [follow-up](lookup-verify.csv) used three workers on each core. The first is the pushed build. The second keeps the new histogram and restores the 48-retry loop. The third uses the new histogram and 58 retries. Each cell gives median user events per call in that order. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 16,906.01 → 17,040.47 → 16,897.98 | 51.26 → 55.54 → 51.39 | 0.32 → 0.39 → 0.31 |
| 1 | 17,358.93 → 17,134.46 → 17,162.28 | 69.97 → 61.51 → 61.20 | 0.31 → 0.29 → 0.32 |
| 2 | 16,904.14 → 16,820.24 → 16,912.86 | 53.10 → 49.62 → 53.22 | 0.22 → 0.26 → 0.23 |
| 3 | 16,880.68 → 16,883.32 → 16,902.82 | 52.53 → 50.96 → 51.90 | 0.21 → 0.25 → 0.26 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 17,829.24 → 17,599.15 | 85.65 → 80.75 | 0.57 → 0.42 |
| 800 | 18,854.65 → 19,294.97 | 94.86 → 107.36 | 0.42 → 0.42 |
| 832 | 20,047.59 → 21,259.49 | 71.55 → 127.80 | 0.65 → 0.42 |
| 864 | 26,268.28 → 25,189.63 | 141.10 → 95.23 | 0.25 → 0.62 |
| 896 | 32,760.95 → 31,818.07 | 149.99 → 104.87 | 0.80 → 0.54 |
| 928 | 48,731.95 → 48,189.51 | 157.88 → 139.39 | 0.76 → 1.14 |
| 960 | 55,512.42 → 55,532.31 | 112.42 → 117.28 | 2.15 → 1.49 |
| 992 | 103,562.27 → 101,095.92 | 182.39 → 79.44 | 3.67 → 2.63 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,449 | 20,558 |
| 128 | 20,218 | 20,437 |
| 64 | 20,812 | 20,812 |
| 32 | 21,879 | 21,834 |
| 16 | 23,000 | 23,009 |
| 8 | 27,351 | 27,643 |
| 4 | 25,421 | 25,613 |
| 2 | 28,032 | 28,147 |
| 1 | 28,069 | 28,912 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 8 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|
| 31 | 293 → 293 (+0.2%) | 317 → 319 (+0.5%) | 456 → 455 (-0.4%) | 737 → 741 (+0.6%) |
| 32 | 306 → 236 (-23.0%) | 328 → 330 (+0.8%) | 464 → 466 (+0.4%) | 764 → 665 (-13.0%) |
| 64 | 517 → 394 (-23.7%) | 574 → 575 (+0.3%) | 869 → 872 (+0.4%) | 1,443 → 871 (-39.6%) |
| 96 | 728 → 553 (-24.0%) | 813 → 823 (+1.2%) | 1,256 → 1,260 (+0.3%) | 2,131 → 1,106 (-48.1%) |
| 127 | 943 → 761 (-19.3%) | 1,047 → 1,056 (+0.8%) | 1,633 → 1,639 (+0.4%) | 2,769 → 1,724 (-37.7%) |
| 128 | 945 → 716 (-24.2%) | 1,056 → 1,063 (+0.6%) | 1,648 → 1,289 (-21.8%) | 2,810 → 1,338 (-52.4%) |
| 191 | 1,373 → 1,093 (-20.4%) | 1,520 → 1,537 (+1.1%) | 2,408 → 1,884 (-21.8%) | 4,156 → 2,162 (-48.0%) |
| 256 | 1,814 → 1,365 (-24.8%) | 1,996 → 2,023 (+1.4%) | 3,233 → 2,144 (-33.7%) | 5,531 → 2,157 (-61.0%) |
| 384 | 2,706 → 1,984 (-26.7%) | 2,953 → 2,998 (+1.5%) | 4,842 → 2,998 (-38.1%) | 8,185 → 3,091 (-62.2%) |
| 511 | 3,559 → 2,654 (-25.4%) | 3,840 → 4,001 (+4.2%) | 6,373 → 4,021 (-36.9%) | 10,982 → 4,398 (-60.0%) |
| 512 | 2,604 → 2,606 (+0.1%) | 3,797 → 3,777 (-0.5%) | 3,844 → 3,861 (+0.5%) | 3,885 → 3,873 (-0.3%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 26.6 | 26.6 | 0.0% |
| Block SAD | 2 | 47.5 | 47.5 | 0.0% |
| Block SAD | 3 | 68.8 | 68.8 | 0.0% |
| Block SAD | 4 | 78.6 | 76.8 | -2.3% |
| Block SAD | 5 | 102.5 | 101.7 | -0.7% |
| Block SAD | 6 | 124.8 | 123.5 | -1.1% |
| Block SAD | 7 | 146.6 | 145.7 | -0.6% |
| Block SAD | 8 | 145.1 | 145.0 | -0.1% |
| Block SAD | 9 | 171.4 | 170.9 | -0.3% |
| Block SAD | 10 | 193.9 | 193.7 | -0.1% |
| Block SAD | 11 | 215.6 | 215.9 | +0.2% |
| Block SAD | 12 | 218.3 | 217.0 | -0.6% |
| Block SAD | 13 | 243.8 | 243.3 | -0.2% |
| Block SAD | 14 | 265.5 | 264.8 | -0.3% |
| Block SAD | 15 | 287.9 | 288.8 | +0.3% |
| Block SAD | 16 | 281.5 | 280.8 | -0.2% |
| Block SAD | 17 | 309.3 | 309.0 | -0.1% |
| Block SAD | 18 | 331.3 | 330.6 | -0.2% |
| Block SAD | 19 | 352.8 | 353.2 | +0.1% |
| Block SAD | 20 | 354.8 | 354.5 | -0.1% |
| Block SAD | 21 | 381.7 | 380.6 | -0.3% |
| Block SAD | 22 | 402.5 | 403.2 | +0.2% |
| Block SAD | 23 | 425.6 | 424.6 | -0.2% |
| Block SAD | 24 | 418.3 | 417.5 | -0.2% |
| Block SAD | 25 | 446.4 | 447.3 | +0.2% |
| Block SAD | 26 | 468.8 | 468.3 | -0.1% |
| Block SAD | 27 | 492.1 | 490.5 | -0.3% |
| Block SAD | 28 | 490.6 | 490.8 | 0.0% |
| Block SAD | 29 | 517.3 | 519.0 | +0.3% |
| Block SAD | 30 | 539.1 | 540.9 | +0.3% |
| Block SAD | 31 | 563.0 | 562.1 | -0.2% |
| Block SAD | 32 | 554.6 | 552.9 | -0.3% |
| Q8 dot | 1 | 8.0 | 8.0 | +0.3% |
| Q8 dot | 2 | 11.0 | 9.5 | -13.7% |
| Q8 dot | 3 | 13.0 | 13.0 | 0.0% |
| Q8 dot | 4 | 13.0 | 13.0 | 0.0% |
| Q8 dot | 5 | 18.0 | 18.0 | -0.1% |
| Q8 dot | 6 | 20.0 | 18.3 | -8.6% |
| Q8 dot | 7 | 22.0 | 20.0 | -9.0% |
| Q8 dot | 8 | 21.4 | 21.3 | -0.4% |
| Q8 dot | 9 | 25.6 | 25.4 | -1.1% |
| Q8 dot | 10 | 27.1 | 26.3 | -2.8% |
| Q8 dot | 11 | 29.7 | 28.3 | -4.5% |
| Q8 dot | 12 | 30.3 | 30.0 | -1.1% |
| Q8 dot | 13 | 35.2 | 34.0 | -3.3% |
| Q8 dot | 14 | 37.0 | 35.5 | -3.9% |
| Q8 dot | 15 | 37.9 | 37.6 | -0.9% |
| Q8 dot | 16 | 38.1 | 38.0 | -0.3% |
| Q8 dot | 17 | 41.7 | 40.8 | -2.3% |
| Q8 dot | 18 | 43.3 | 43.4 | +0.1% |
| Q8 dot | 19 | 46.4 | 46.8 | +0.9% |
| Q8 dot | 20 | 46.6 | 47.5 | +1.9% |
| Q8 dot | 21 | 51.6 | 52.5 | +1.9% |
| Q8 dot | 22 | 51.7 | 52.6 | +1.9% |
| Q8 dot | 23 | 55.2 | 55.5 | +0.6% |
| Q8 dot | 24 | 55.6 | 55.1 | -0.8% |
| Q8 dot | 25 | 59.6 | 60.2 | +0.9% |
| Q8 dot | 26 | 60.6 | 60.2 | -0.6% |
| Q8 dot | 27 | 63.2 | 63.3 | +0.2% |
| Q8 dot | 28 | 63.0 | 63.8 | +1.4% |
| Q8 dot | 29 | 66.9 | 68.6 | +2.6% |
| Q8 dot | 30 | 68.5 | 69.2 | +1.1% |
| Q8 dot | 31 | 70.4 | 69.8 | -0.9% |
| Q8 dot | 32 | 71.1 | 71.7 | +0.8% |
| Q8 dot | 33 | 75.3 | 76.0 | +0.9% |
| Q8 dot | 47 | 104.9 | 104.7 | -0.2% |
| Q8 dot | 63 | 136.1 | 135.2 | -0.7% |
| Q8 dot | 64 | 136.4 | 136.9 | +0.4% |
| Q8 dot | 128 | 266.3 | 267.6 | +0.5% |
| Q8 dot | 255 | 543.9 | 546.7 | +0.5% |
| Q8 dot | 256 | 540.5 | 545.6 | +0.9% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../halves/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Short Q8 inputs and selected longer lengths

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `2d20763` and the starting worker from `d2f060d`. Their SHA-256 hashes match the [previous comparison](../halves/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.00 | 8.00 | 8.02 | +0.25% | +0.25% |
| Q8 dot | 2 | 10.01 | 11.00 | 9.50 | -5.09% | -13.65% |
| Q8 dot | 3 | 13.01 | 13.01 | 13.00 | -0.02% | -0.02% |
| Q8 dot | 4 | 13.03 | 13.00 | 13.00 | -0.22% | +0.00% |
| Q8 dot | 5 | 19.02 | 18.01 | 18.01 | -5.31% | +0.01% |
| Q8 dot | 6 | 19.14 | 20.01 | 18.38 | -3.94% | -8.12% |
| Q8 dot | 7 | 22.09 | 22.01 | 20.01 | -9.42% | -9.08% |
| Q8 dot | 8 | 21.69 | 21.37 | 21.26 | -1.97% | -0.52% |
| Q8 dot | 10 | 27.24 | 27.12 | 26.34 | -3.30% | -2.86% |
| Q8 dot | 14 | 36.58 | 37.00 | 35.58 | -2.74% | -3.83% |
| Q8 dot | 15 | 39.05 | 37.95 | 37.65 | -3.59% | -0.80% |
| Q8 dot | 16 | 37.80 | 38.09 | 37.97 | +0.46% | -0.32% |
| Q8 dot | 17 | 41.66 | 41.71 | 40.73 | -2.22% | -2.34% |
| Q8 dot | 20 | 49.76 | 46.60 | 47.49 | -4.57% | +1.91% |
| Q8 dot | 26 | 62.45 | 60.54 | 60.25 | -3.52% | -0.48% |
| Q8 dot | 29 | 71.74 | 66.72 | 68.54 | -4.46% | +2.73% |
| Q8 dot | 30 | 70.87 | 68.52 | 69.13 | -2.45% | +0.90% |
| Q8 dot | 33 | 75.28 | 75.35 | 76.02 | +0.98% | +0.89% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 8.00 | 8.00 | 8.02 | +0.25% | +0.27% |
| 1 | 1 | 8.00 | 8.00 | 8.02 | +0.30% | +0.27% |
| 1 | 2 | 8.00 | 8.00 | 8.02 | +0.28% | +0.28% |
| 1 | 3 | 8.00 | 8.00 | 8.02 | +0.27% | +0.27% |
| 2 | 0 | 10.01 | 11.01 | 9.50 | -5.07% | -13.70% |
| 2 | 1 | 10.01 | 11.01 | 9.50 | -5.09% | -13.69% |
| 2 | 2 | 10.01 | 11.01 | 9.50 | -5.09% | -13.72% |
| 2 | 3 | 10.01 | 11.01 | 9.50 | -5.09% | -13.67% |
| 3 | 0 | 13.01 | 13.00 | 13.00 | -0.04% | +0.01% |
| 3 | 1 | 13.01 | 13.00 | 13.01 | +0.00% | +0.03% |
| 3 | 2 | 13.01 | 13.00 | 13.00 | -0.03% | -0.01% |
| 3 | 3 | 13.00 | 13.00 | 13.00 | +0.00% | -0.02% |
| 4 | 0 | 13.02 | 13.01 | 13.00 | -0.15% | -0.01% |
| 4 | 1 | 13.02 | 13.00 | 13.00 | -0.15% | +0.01% |
| 4 | 2 | 13.03 | 13.00 | 13.00 | -0.18% | +0.00% |
| 4 | 3 | 13.02 | 13.00 | 13.00 | -0.14% | +0.00% |
| 6 | 0 | 19.11 | 20.01 | 18.33 | -4.10% | -8.39% |
| 6 | 1 | 19.12 | 20.01 | 18.32 | -4.14% | -8.41% |
| 6 | 2 | 19.14 | 20.00 | 18.22 | -4.81% | -8.91% |
| 6 | 3 | 19.14 | 20.01 | 18.20 | -4.92% | -9.03% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 26.6 | -6.5% |
| Block SAD | 3 | `7744d4a` | 75.0 | 68.8 | -8.3% |
| Block SAD | 4 | `6af77b5` | 79.4 | 76.7 | -3.3% |
| Block SAD | 8 | `7744d4a` | 146.5 | 145.0 | -1.0% |
| Block SAD | 16 | `6af77b5` | 281.9 | 280.7 | -0.4% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.8% |
| Q8 dot | 2 | `6af77b5` | 10.9 | 9.5 | -12.8% |
| Q8 dot | 3 | `6af77b5` | 13.4 | 13.0 | -3.0% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.0 | -14.6% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.3 | -20.4% |
| Q8 dot | 15 | `6af77b5` | 41.7 | 37.6 | -10.0% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 37.9 | -2.5% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 40.8 | -8.6% |
| Q8 dot | 33 | `7744d4a` | 77.3 | 76.0 | -1.7% |

## Measurement conditions

* Raspberry Pi 5 Model B Rev 1.0, four Cortex-A76 cores, 16 KiB pages, Debian 12, `Linux-6.12.119+rpt-rpi-2712-aarch64-with-glibc2.36`.
* All compilers received `-O3 -mcpu=cortex-a76`. Each compiler chose its own code generation and runtime.
* FTFTLC reported `ftftlc 0.5.9-ftftlc.3 (a64-linux, experimental)`.
* FTLC reported `ftlc 0.5.9 (a64-linux, experimental)`.
* Clang reported `Debian clang version 19.1.7 (3~deb12u1)`.
* GCC reported `gcc (Debian 12.2.0-14+deb12u1) 12.2.0`.
* [Standard suite](../../../../benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +19 without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T13:32:05Z to 2027-01-01T13:39:30Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 59.0 to 71.6 °C. Of 89 readings, 0 had nonzero throttle flags.
