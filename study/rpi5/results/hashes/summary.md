# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.88×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.59× against FTLC, 2.14× against Clang, 2.34× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4995 | 13.8016 | 19.7484 | 19.7049 | FTLC (1.45×) |
| Histogram | 8.6198 | 11.6665 | 11.1055 | 11.4272 | Clang (1.29×) |
| FIR | 7.1790 | 31.8840 | 14.7468 | 34.2986 | Clang (2.05×) |
| Heapsort | 22.1770 | 28.4816 | 31.8378 | 56.4793 | FTLC (1.28×) |
| Gzip | 159.7583 | 352.0053 | 349.9635 | 358.5961 | Clang (2.19×) |
| Composite | 1.6255 | 10.5679 | 4.5089 | 11.0258 | Clang (2.77×) |
| JSON scan | 9.9743 | 31.8510 | 33.5933 | 30.4153 | GCC (3.05×) |
| Varints | 6.9897 | 11.9857 | 11.6893 | 12.8380 | Clang (1.67×) |
| Lookup | 5.2611 | 10.8368 | 11.4101 | 12.1008 | FTLC (2.06×) |
| Fluid | 46.4569 | 76.6045 | 66.6992 | 65.4342 | GCC (1.41×) |
| Q8 dot | 0.2307 | 2.1203 | 0.4126 | 0.3333 | GCC (1.44×) |
| Sobel | 2.8196 | 11.0630 | 11.0933 | 10.3641 | GCC (3.68×) |
| Block SAD | 0.2322 | 0.5590 | 0.8050 | 0.2899 | GCC (1.25×) |
| NGINX hash | 5.0143 | 9.9641 | 9.7574 | 10.4026 | Clang (1.95×) |
| NGINX escape | 5.6700 | 17.1381 | 13.0344 | 15.2738 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 2 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9601 → 6.9554 | -0.1% | 16,621.5 → 16,622.3 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 5.3415 → 5.2282 | -2.1% | 12,752.8 → 12,499.4 | -2.0% | 41,934.0 → 41,975.0 | +0.1% |
| Histogram | 8.5678 → 8.5646 | 0.0% | 20,474.4 → 20,472.2 | 0.0% | 67,197.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2330 → 0.2315 | -0.6% | 556.6 → 553.8 | -0.5% | 2,075.0 → 2,071.0 | -0.2% |
| Q8 dot | 0.2303 → 0.2299 | -0.2% | 550.4 → 549.5 | -0.2% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#lookup-hashes-short-histograms-and-vector-tails) · [Previous results for batched lookup and vector histograms](../batched/summary.md)

The starting compiler was built from `4f48d06` on main. The optimized compiler was built from `37459f6`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,619.14 → 16,620.00 | 41,375.07 → 41,375.07 | 32.06 → 32.06 | 0.21 → 0.27 |
| Lookup | 12,880.71 → 12,899.88 | 41,934.06 → 41,975.06 | 11.52 → 26.35 | 0.32 → 0.28 |
| Histogram | 20,561.55 → 20,551.86 | 67,197.08 → 67,197.08 | 1.82 → 2.15 | 0.62 → 0.75 |
| Block SAD | 557.28 → 555.16 | 2,075.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 548.03 → 543.82 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 13,093.61 → 12,848.76 | 41,934.01 → 41,975.01 | 24.19 → 28.76 | 0.31 → 0.32 |
| Histogram | 20,484.53 → 20,523.60 | 67,197.01 → 67,197.01 | 1.60 → 1.56 | 0.45 → 0.45 |
| Block SAD | 557.73 → 554.71 | 2,075.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 551.06 → 550.58 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 13,158.71 → 12,650.02 | 24.65 → 15.91 | 0.42 → 0.31 |
| 1 | 13,159.59 → 12,702.56 | 24.64 → 20.69 | 0.25 → 0.25 |
| 2 | 13,000.90 → 12,677.80 | 19.01 → 18.50 | 0.28 → 0.26 |
| 3 | 12,970.92 → 12,626.03 | 15.93 → 18.27 | 0.35 → 0.25 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../batched/control.json) by SHA-256.

| Input | Earlier `c484305` | Push `4f48d06` | Tuned `37459f6` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 14,452.98 | 13,133.34 | 12,992.66 | -10.10% | -1.07% | 41,934 → 41,975 |
| Lookup, 800 slots occupied | 15,134.49 | 13,973.72 | 13,532.09 | -10.59% | -3.16% | 44,524 → 44,573 |
| Lookup, 832 slots occupied | 16,741.74 | 15,172.29 | 14,987.71 | -10.48% | -1.22% | 48,592 → 48,658 |
| Lookup, 864 slots occupied | 20,491.20 | 18,913.29 | 18,495.13 | -9.74% | -2.21% | 60,986 → 61,269 |
| Lookup, 896 slots occupied | 25,409.89 | 23,729.54 | 23,157.12 | -8.87% | -2.41% | 77,177 → 77,737 |
| Lookup, 928 slots occupied | 37,092.53 | 35,382.58 | 34,889.21 | -5.94% | -1.39% | 119,056 → 120,055 |
| Lookup, 960 slots occupied | 43,344.76 | 42,014.84 | 41,064.83 | -5.26% | -2.26% | 141,095 → 141,445 |
| Lookup, 992 slots occupied | 79,085.38 | 77,337.11 | 76,540.59 | -3.22% | -1.03% | 266,458 → 268,148 |
| Single-bin histogram | 2,035.52 | 1,257.82 | 1,261.76 | -38.01% | +0.31% | 4,117 → 4,120 |
| Two-bin histogram | 2,233.79 | 2,159.45 | 2,157.59 | -3.41% | -0.09% | 5,651 → 5,651 |
| Four-bin histogram | 4,273.23 | 4,227.51 | 4,222.56 | -1.19% | -0.12% | 9,774 → 9,761 |
| Eight-bin histogram | 8,358.47 | 8,364.03 | 8,348.65 | -0.12% | -0.18% | 24,914 → 19,764 |
| Sixteen-bin histogram | 23,081.09 | 16,653.02 | 16,630.30 | -27.95% | -0.14% | 49,579 → 39,289 |
| Histogram, 31 words, 16 bins | 329.24 | 324.86 | 325.18 | -1.23% | +0.10% | 850 → 850 |
| Histogram, 31 words, 256 bins | 294.43 | 295.12 | 297.74 | +1.12% | +0.89% | 850 → 850 |
| Histogram, 32 words, 2 bins | 109.92 | 110.05 | 112.15 | +2.04% | +1.91% | 317 → 317 |
| Histogram, 32 words, 4 bins | 138.16 | 142.51 | 132.81 | -3.87% | -6.81% | 376 → 363 |
| Histogram, 32 words, 8 bins | 187.19 | 187.97 | 172.59 | -7.80% | -8.18% | 530 → 460 |
| Histogram, 32 words, 16 bins | 345.89 | 288.35 | 253.03 | -26.85% | -12.25% | 811 → 681 |
| Histogram, 96 words, 1 bins | 162.07 | 137.07 | 142.06 | -12.34% | +3.64% | 367 → 370 |
| Histogram, 96 words, 4 bins | 203.09 | 204.38 | 196.93 | -3.03% | -3.64% | 524 → 511 |
| Histogram, 96 words, 8 bins | 312.95 | 319.39 | 300.81 | -3.88% | -5.82% | 914 → 764 |
| Histogram, 128 words, 2 bins | 158.82 | 162.18 | 160.30 | +0.93% | -1.16% | 443 → 443 |
| Histogram, 191 words, 4 bins | 534.36 | 539.91 | 539.97 | +1.05% | +0.01% | 1,292 → 1,279 |
| Histogram, 191 words, 8 bins | 674.03 | 679.90 | 673.36 | -0.10% | -0.96% | 1,918 → 1,688 |
| Histogram, 256 words, 8 bins | 635.16 | 637.33 | 621.93 | -2.08% | -2.42% | 1,874 → 1,524 |
| Histogram, 511 words, 4 bins | 855.08 | 853.85 | 866.67 | +1.36% | +1.50% | 2,032 → 2,019 |
| SAD, 1 blocks | 24.49 | 24.16 | 24.25 | -0.99% | +0.39% | 70 → 70 |
| SAD, 2 blocks | 42.90 | 42.76 | 42.12 | -1.81% | -1.48% | 122 → 122 |
| SAD, 3 blocks | 60.24 | 59.92 | 60.23 | -0.02% | +0.50% | 179 → 173 |
| SAD, 4 blocks | 76.62 | 75.73 | 76.60 | -0.02% | +1.15% | 222 → 222 |
| SAD, 6 blocks | 122.64 | 122.51 | 122.34 | -0.24% | -0.14% | 340 → 340 |
| SAD, 7 blocks | 144.61 | 144.79 | 144.70 | +0.06% | -0.06% | 398 → 398 |
| SAD, 8 blocks | 143.74 | 144.03 | 143.92 | +0.13% | -0.07% | 487 → 487 |
| SAD, 13 blocks | 243.31 | 243.35 | 243.26 | -0.02% | -0.04% | 754 → 754 |
| SAD, 16 blocks | 279.93 | 279.76 | 279.48 | -0.16% | -0.10% | 1,016 → 1,016 |
| SAD, 17 blocks | 309.66 | 309.85 | 309.59 | -0.02% | -0.09% | 1,078 → 1,078 |
| SAD, 18 blocks | 328.46 | 328.70 | 328.34 | -0.04% | -0.11% | 1,136 → 1,136 |
| SAD, 24 blocks | 415.46 | 417.31 | 415.39 | -0.02% | -0.46% | 1,543 → 1,545 |
| SAD, 26 blocks | 468.81 | 466.95 | 468.30 | -0.11% | +0.29% | 1,667 → 1,665 |
| SAD, 27 blocks | 486.88 | 492.46 | 487.44 | +0.11% | -1.02% | 1,725 → 1,723 |
| SAD, 28 blocks | 490.85 | 494.58 | 490.89 | +0.01% | -0.75% | 1,755 → 1,753 |
| SAD, 29 blocks | 516.94 | 519.60 | 517.32 | +0.07% | -0.44% | 1,814 → 1,812 |
| SAD, 32 blocks | 554.37 | 557.38 | 554.71 | +0.06% | -0.48% | 2,075 → 2,071 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 24.69 | 24.02 | 24.38 | -1.29% | +1.50% |
| 1 | 1 | 24.52 | 24.23 | 23.90 | -2.52% | -1.35% |
| 1 | 2 | 24.45 | 24.23 | 24.11 | -1.41% | -0.50% |
| 1 | 3 | 24.32 | 24.15 | 24.32 | -0.03% | +0.71% |
| 2 | 0 | 42.93 | 42.68 | 42.08 | -1.98% | -1.41% |
| 2 | 1 | 42.91 | 42.79 | 42.25 | -1.56% | -1.27% |
| 2 | 2 | 42.93 | 42.75 | 42.18 | -1.77% | -1.35% |
| 2 | 3 | 42.91 | 42.68 | 42.11 | -1.86% | -1.32% |
| 3 | 0 | 60.25 | 59.88 | 60.20 | -0.08% | +0.53% |
| 3 | 1 | 60.23 | 59.90 | 60.21 | -0.04% | +0.51% |
| 3 | 2 | 60.17 | 59.90 | 60.24 | +0.12% | +0.58% |
| 3 | 3 | 60.21 | 59.89 | 60.18 | -0.06% | +0.48% |
| 4 | 0 | 76.63 | 75.72 | 76.63 | +0.01% | +1.20% |
| 4 | 1 | 76.64 | 75.69 | 76.53 | -0.15% | +1.11% |
| 4 | 2 | 76.60 | 75.64 | 76.55 | -0.06% | +1.21% |
| 4 | 3 | 76.55 | 75.78 | 76.56 | +0.01% | +1.02% |
| 8 | 0 | 143.84 | 143.81 | 143.81 | -0.02% | +0.00% |
| 8 | 1 | 143.85 | 143.85 | 143.71 | -0.10% | -0.10% |
| 8 | 2 | 143.80 | 144.07 | 143.75 | -0.04% | -0.22% |
| 8 | 3 | 143.65 | 144.05 | 143.68 | +0.02% | -0.26% |
| 17 | 0 | 310.00 | 310.06 | 310.29 | +0.10% | +0.07% |
| 17 | 1 | 309.76 | 310.40 | 310.33 | +0.18% | -0.02% |
| 17 | 2 | 309.68 | 309.63 | 308.76 | -0.30% | -0.28% |
| 17 | 3 | 309.78 | 309.58 | 309.25 | -0.17% | -0.11% |
| 24 | 0 | 415.96 | 419.10 | 415.83 | -0.03% | -0.78% |
| 24 | 1 | 415.71 | 417.16 | 414.83 | -0.21% | -0.56% |
| 24 | 2 | 415.00 | 417.25 | 414.94 | -0.02% | -0.55% |
| 24 | 3 | 414.85 | 417.31 | 415.81 | +0.23% | -0.36% |
| 26 | 0 | 470.34 | 467.33 | 469.54 | -0.17% | +0.47% |
| 26 | 1 | 470.67 | 466.74 | 470.12 | -0.12% | +0.73% |
| 26 | 2 | 468.51 | 466.19 | 469.03 | +0.11% | +0.61% |
| 26 | 3 | 467.87 | 466.08 | 469.00 | +0.24% | +0.63% |
| 27 | 0 | 487.61 | 492.22 | 487.89 | +0.06% | -0.88% |
| 27 | 1 | 489.19 | 492.43 | 487.81 | -0.28% | -0.94% |
| 27 | 2 | 486.77 | 490.93 | 486.65 | -0.03% | -0.87% |
| 27 | 3 | 486.93 | 491.45 | 486.60 | -0.07% | -0.99% |
| 28 | 0 | 492.37 | 495.74 | 491.62 | -0.15% | -0.83% |
| 28 | 1 | 491.83 | 494.45 | 491.31 | -0.11% | -0.64% |
| 28 | 2 | 490.82 | 494.56 | 490.26 | -0.11% | -0.87% |
| 28 | 3 | 490.40 | 493.88 | 490.07 | -0.07% | -0.77% |
| 29 | 0 | 517.17 | 520.11 | 517.83 | +0.13% | -0.44% |
| 29 | 1 | 517.01 | 520.12 | 518.07 | +0.21% | -0.39% |
| 29 | 2 | 516.92 | 519.27 | 516.83 | -0.02% | -0.47% |
| 29 | 3 | 517.23 | 518.70 | 516.93 | -0.06% | -0.34% |
| 32 | 0 | 557.94 | 560.53 | 556.49 | -0.26% | -0.72% |
| 32 | 1 | 554.82 | 557.39 | 556.31 | +0.27% | -0.19% |
| 32 | 2 | 553.97 | 556.52 | 553.41 | -0.10% | -0.56% |
| 32 | 3 | 554.32 | 556.84 | 554.44 | +0.02% | -0.43% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`c484305`), the push (`4f48d06`) and the grouped loop (`37459f6`), in that order. The first two binary hashes match the [previous comparison](../batched/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 14,212.19 → 12,871.33 → 12,570.93 | 17.90 → 11.84 → 12.93 | 0.29 → 0.34 → 0.25 |
| 1 | 14,352.37 → 13,014.14 → 12,697.83 | 23.14 → 18.78 → 18.92 | 0.30 → 0.25 → 0.26 |
| 2 | 14,160.10 → 12,883.98 → 12,548.31 | 15.44 → 13.55 → 14.94 | 0.26 → 0.24 → 0.21 |
| 3 | 14,151.59 → 12,891.18 → 12,533.62 | 15.70 → 11.71 → 12.05 | 0.24 → 0.28 → 0.22 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 13,195.87 → 12,800.46 | 25.16 → 20.59 | 0.30 → 0.41 |
| 800 | 14,276.74 → 13,755.53 | 41.18 → 26.05 | 0.50 → 0.44 |
| 832 | 15,140.60 → 14,861.58 | 28.40 → 22.35 | 0.43 → 0.59 |
| 864 | 18,984.02 → 18,158.12 | 37.57 → 21.09 | 0.53 → 0.62 |
| 896 | 24,137.28 → 22,870.11 | 60.31 → 27.03 | 0.81 → 0.55 |
| 928 | 35,996.03 → 35,366.30 | 60.76 → 83.30 | 0.87 → 1.24 |
| 960 | 42,338.01 → 40,811.21 | 68.83 → 44.56 | 1.22 → 1.13 |
| 992 | 78,693.31 → 76,430.10 | 95.23 → 60.68 | 5.39 → 2.87 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,409 | 20,495 |
| 128 | 20,296 | 20,425 |
| 64 | 20,982 | 20,687 |
| 32 | 21,915 | 21,992 |
| 16 | 16,658 | 16,643 |
| 8 | 8,361 | 8,363 |
| 4 | 4,221 | 4,224 |
| 2 | 2,160 | 2,167 |
| 1 | 1,259 | 1,262 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 16 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|---:|
| 31 | 292 → 296 (+1.3%) | 324 → 341 (+5.0%) | 317 → 318 (+0.1%) | 355 → 355 (+0.0%) | 456 → 457 (+0.3%) | 741 → 735 (-0.8%) |
| 32 | 241 → 241 (+0.2%) | 294 → 253 (-13.9%) | 186 → 172 (-7.4%) | 142 → 132 (-7.1%) | 110 → 112 (+1.9%) | 120 → 120 (+0.0%) |
| 64 | 394 → 396 (+0.4%) | 419 → 382 (-8.8%) | 252 → 236 (-6.2%) | 165 → 164 (-0.2%) | 129 → 128 (-0.8%) | 133 → 132 (-1.1%) |
| 96 | 551 → 553 (+0.3%) | 544 → 512 (-5.8%) | 316 → 301 (-4.9%) | 205 → 198 (-3.6%) | 146 → 144 (-1.4%) | 137 → 141 (+2.6%) |
| 127 | 763 → 767 (+0.5%) | 769 → 746 (-3.0%) | 548 → 542 (-1.1%) | 469 → 474 (+1.1%) | 524 → 528 (+0.7%) | 798 → 799 (+0.1%) |
| 128 | 719 → 721 (+0.3%) | 673 → 638 (-5.2%) | 381 → 364 (-4.3%) | 228 → 228 (-0.2%) | 161 → 160 (-0.7%) | 149 → 147 (-1.2%) |
| 191 | 1,087 → 1,089 (+0.3%) | 1,028 → 1,007 (-2.1%) | 680 → 672 (-1.3%) | 539 → 538 (-0.1%) | 560 → 564 (+0.8%) | 818 → 821 (+0.4%) |
| 256 | 1,351 → 1,354 (+0.2%) | 1,188 → 1,152 (-3.0%) | 637 → 621 (-2.5%) | 357 → 357 (+0.0%) | 224 → 224 (+0.1%) | 185 → 186 (+0.7%) |
| 384 | 1,968 → 1,966 (-0.1%) | 1,701 → 1,666 (-2.1%) | 897 → 879 (-2.0%) | 485 → 486 (+0.2%) | 288 → 287 (-0.1%) | 223 → 223 (-0.1%) |
| 511 | 2,626 → 2,631 (+0.2%) | 2,306 → 2,298 (-0.3%) | 1,318 → 1,315 (-0.2%) | 853 → 867 (+1.7%) | 722 → 721 (+0.0%) | 904 → 906 (+0.3%) |
| 512 | 2,589 → 2,590 (+0.1%) | 2,214 → 2,177 (-1.7%) | 1,157 → 1,138 (-1.6%) | 615 → 615 (-0.1%) | 353 → 354 (+0.2%) | 256 → 258 (+0.7%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.2 | 24.1 | -0.5% |
| Block SAD | 2 | 42.7 | 42.2 | -1.3% |
| Block SAD | 3 | 60.0 | 60.2 | +0.5% |
| Block SAD | 4 | 75.7 | 76.6 | +1.2% |
| Block SAD | 5 | 101.1 | 100.6 | -0.5% |
| Block SAD | 6 | 122.5 | 122.4 | -0.1% |
| Block SAD | 7 | 144.8 | 144.6 | -0.1% |
| Block SAD | 8 | 144.3 | 143.6 | -0.5% |
| Block SAD | 9 | 169.1 | 169.2 | +0.1% |
| Block SAD | 10 | 191.4 | 191.1 | -0.2% |
| Block SAD | 11 | 213.4 | 214.0 | +0.3% |
| Block SAD | 12 | 219.0 | 219.0 | 0.0% |
| Block SAD | 13 | 243.1 | 243.5 | +0.2% |
| Block SAD | 14 | 265.7 | 265.6 | 0.0% |
| Block SAD | 15 | 287.4 | 287.5 | 0.0% |
| Block SAD | 16 | 279.3 | 279.7 | +0.2% |
| Block SAD | 17 | 310.3 | 308.7 | -0.5% |
| Block SAD | 18 | 328.6 | 328.7 | 0.0% |
| Block SAD | 19 | 350.2 | 351.2 | +0.3% |
| Block SAD | 20 | 355.4 | 355.6 | +0.1% |
| Block SAD | 21 | 380.5 | 379.4 | -0.3% |
| Block SAD | 22 | 402.8 | 401.9 | -0.2% |
| Block SAD | 23 | 423.6 | 424.0 | +0.1% |
| Block SAD | 24 | 417.2 | 414.8 | -0.6% |
| Block SAD | 25 | 447.1 | 447.5 | +0.1% |
| Block SAD | 26 | 466.2 | 469.3 | +0.7% |
| Block SAD | 27 | 492.3 | 486.4 | -1.2% |
| Block SAD | 28 | 493.4 | 490.0 | -0.7% |
| Block SAD | 29 | 520.6 | 516.5 | -0.8% |
| Block SAD | 30 | 543.3 | 539.6 | -0.7% |
| Block SAD | 31 | 563.7 | 562.3 | -0.2% |
| Block SAD | 32 | 557.7 | 553.2 | -0.8% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 11.0 | 11.0 | 0.0% |
| Q8 dot | 4 | 12.0 | 12.0 | 0.0% |
| Q8 dot | 5 | 16.0 | 16.0 | 0.0% |
| Q8 dot | 6 | 17.5 | 17.5 | +0.2% |
| Q8 dot | 7 | 19.0 | 19.0 | 0.0% |
| Q8 dot | 8 | 21.2 | 21.2 | -0.2% |
| Q8 dot | 9 | 25.0 | 25.0 | -0.1% |
| Q8 dot | 10 | 26.5 | 26.5 | -0.1% |
| Q8 dot | 11 | 28.3 | 28.3 | +0.1% |
| Q8 dot | 12 | 29.8 | 29.8 | +0.1% |
| Q8 dot | 13 | 32.8 | 32.8 | -0.1% |
| Q8 dot | 14 | 34.7 | 34.7 | 0.0% |
| Q8 dot | 15 | 36.9 | 36.9 | 0.0% |
| Q8 dot | 16 | 38.1 | 38.1 | 0.0% |
| Q8 dot | 17 | 41.0 | 41.0 | +0.1% |
| Q8 dot | 18 | 42.8 | 42.8 | 0.0% |
| Q8 dot | 19 | 45.2 | 45.2 | -0.1% |
| Q8 dot | 20 | 46.1 | 46.0 | -0.1% |
| Q8 dot | 21 | 49.1 | 49.2 | +0.3% |
| Q8 dot | 22 | 51.2 | 50.9 | -0.5% |
| Q8 dot | 23 | 53.2 | 53.1 | -0.2% |
| Q8 dot | 24 | 54.5 | 54.4 | -0.1% |
| Q8 dot | 25 | 58.0 | 57.4 | -1.1% |
| Q8 dot | 26 | 58.6 | 59.1 | +0.9% |
| Q8 dot | 27 | 61.2 | 61.1 | -0.1% |
| Q8 dot | 28 | 62.3 | 62.4 | 0.0% |
| Q8 dot | 29 | 65.0 | 65.0 | 0.0% |
| Q8 dot | 30 | 67.1 | 67.1 | 0.0% |
| Q8 dot | 31 | 69.5 | 69.6 | +0.1% |
| Q8 dot | 32 | 72.0 | 72.0 | +0.1% |
| Q8 dot | 33 | 75.3 | 75.3 | 0.0% |
| Q8 dot | 47 | 104.7 | 104.6 | -0.1% |
| Q8 dot | 63 | 135.1 | 135.2 | +0.1% |
| Q8 dot | 64 | 137.6 | 137.5 | -0.1% |
| Q8 dot | 128 | 267.9 | 267.8 | -0.1% |
| Q8 dot | 255 | 540.0 | 544.7 | +0.9% |
| Q8 dot | 256 | 543.5 | 546.2 | +0.5% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../batched/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `c484305` and the starting worker from `4f48d06`. Their SHA-256 hashes match the [previous comparison](../batched/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.02 | 8.02 | 8.02 | +0.02% | -0.00% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | +0.00% | -0.00% |
| Q8 dot | 3 | 11.00 | 11.01 | 11.00 | -0.00% | -0.01% |
| Q8 dot | 4 | 12.00 | 12.00 | 12.00 | -0.00% | -0.01% |
| Q8 dot | 5 | 16.01 | 16.01 | 16.01 | +0.00% | +0.00% |
| Q8 dot | 6 | 17.50 | 17.49 | 17.49 | -0.03% | +0.01% |
| Q8 dot | 7 | 19.01 | 19.01 | 19.01 | +0.00% | +0.00% |
| Q8 dot | 8 | 21.21 | 21.20 | 21.20 | -0.04% | -0.00% |
| Q8 dot | 9 | 24.98 | 24.98 | 24.99 | +0.02% | +0.04% |
| Q8 dot | 10 | 26.51 | 26.51 | 26.50 | -0.03% | -0.02% |
| Q8 dot | 11 | 28.27 | 28.28 | 28.28 | +0.05% | -0.01% |
| Q8 dot | 12 | 29.78 | 29.78 | 29.79 | +0.05% | +0.04% |
| Q8 dot | 13 | 32.84 | 32.83 | 32.81 | -0.10% | -0.07% |
| Q8 dot | 14 | 34.74 | 34.75 | 34.73 | -0.02% | -0.05% |
| Q8 dot | 15 | 36.88 | 36.88 | 36.89 | +0.04% | +0.04% |
| Q8 dot | 16 | 38.13 | 38.12 | 38.13 | -0.01% | +0.00% |
| Q8 dot | 17 | 41.16 | 40.96 | 41.00 | -0.40% | +0.09% |
| Q8 dot | 18 | 43.46 | 42.73 | 42.73 | -1.67% | +0.00% |
| Q8 dot | 19 | 46.01 | 45.17 | 45.18 | -1.81% | +0.01% |
| Q8 dot | 20 | 46.03 | 46.02 | 46.03 | -0.01% | +0.01% |
| Q8 dot | 21 | 49.25 | 49.05 | 49.21 | -0.10% | +0.31% |
| Q8 dot | 22 | 51.04 | 51.23 | 50.91 | -0.26% | -0.63% |
| Q8 dot | 23 | 53.49 | 53.15 | 53.04 | -0.83% | -0.20% |
| Q8 dot | 24 | 54.49 | 54.50 | 54.49 | -0.00% | -0.03% |
| Q8 dot | 25 | 57.91 | 58.05 | 57.41 | -0.86% | -1.10% |
| Q8 dot | 26 | 59.38 | 58.63 | 59.12 | -0.44% | +0.82% |
| Q8 dot | 27 | 61.06 | 61.10 | 61.05 | -0.01% | -0.07% |
| Q8 dot | 28 | 62.33 | 62.35 | 62.37 | +0.05% | +0.03% |
| Q8 dot | 29 | 65.01 | 65.01 | 65.00 | -0.02% | -0.02% |
| Q8 dot | 30 | 67.09 | 67.09 | 67.09 | -0.00% | -0.01% |
| Q8 dot | 31 | 69.56 | 69.58 | 69.56 | +0.00% | -0.02% |
| Q8 dot | 32 | 72.02 | 72.25 | 72.02 | -0.00% | -0.32% |
| Q8 dot | 33 | 75.27 | 75.21 | 75.80 | +0.70% | +0.78% |
| Q8 dot | 255 | 544.91 | 543.89 | 546.28 | +0.25% | +0.44% |
| Q8 dot | 256 | 551.91 | 550.47 | 550.64 | -0.23% | +0.03% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 9.50 | 9.50 | 9.50 | +0.04% | +0.03% |
| 2 | 1 | 9.50 | 9.50 | 9.50 | +0.03% | +0.01% |
| 2 | 2 | 9.50 | 9.50 | 9.50 | -0.01% | -0.01% |
| 2 | 3 | 9.50 | 9.50 | 9.50 | +0.01% | +0.01% |
| 3 | 0 | 11.01 | 11.01 | 11.00 | -0.05% | -0.04% |
| 3 | 1 | 11.01 | 11.00 | 11.00 | -0.03% | +0.00% |
| 3 | 2 | 11.00 | 11.00 | 11.00 | -0.01% | +0.00% |
| 3 | 3 | 11.00 | 11.00 | 11.00 | +0.00% | +0.00% |
| 4 | 0 | 12.00 | 12.01 | 12.00 | +0.02% | -0.01% |
| 4 | 1 | 12.01 | 12.00 | 12.00 | -0.04% | -0.01% |
| 4 | 2 | 12.00 | 12.00 | 12.00 | +0.01% | +0.00% |
| 4 | 3 | 12.00 | 12.00 | 12.00 | +0.00% | +0.01% |
| 6 | 0 | 17.49 | 17.49 | 17.50 | +0.04% | +0.07% |
| 6 | 1 | 17.49 | 17.50 | 17.50 | +0.08% | +0.01% |
| 6 | 2 | 17.50 | 17.49 | 17.49 | -0.01% | +0.02% |
| 6 | 3 | 17.49 | 17.50 | 17.49 | +0.02% | -0.05% |
| 7 | 0 | 19.01 | 19.01 | 19.01 | -0.01% | +0.03% |
| 7 | 1 | 19.01 | 19.01 | 19.01 | +0.00% | +0.00% |
| 7 | 2 | 19.01 | 19.01 | 19.01 | +0.00% | +0.01% |
| 7 | 3 | 19.01 | 19.01 | 19.01 | +0.00% | +0.01% |
| 10 | 0 | 26.51 | 26.52 | 26.51 | -0.03% | -0.06% |
| 10 | 1 | 26.51 | 26.51 | 26.52 | +0.05% | +0.05% |
| 10 | 2 | 26.50 | 26.50 | 26.51 | +0.04% | +0.02% |
| 10 | 3 | 26.50 | 26.49 | 26.53 | +0.11% | +0.15% |
| 16 | 0 | 38.13 | 38.14 | 38.12 | -0.03% | -0.05% |
| 16 | 1 | 38.12 | 38.13 | 38.12 | +0.01% | -0.02% |
| 16 | 2 | 38.13 | 38.11 | 38.12 | -0.03% | +0.01% |
| 16 | 3 | 38.12 | 38.11 | 38.10 | -0.05% | -0.03% |
| 17 | 0 | 41.19 | 41.00 | 41.00 | -0.46% | +0.00% |
| 17 | 1 | 41.16 | 40.99 | 40.98 | -0.42% | +0.00% |
| 17 | 2 | 41.17 | 40.96 | 40.98 | -0.45% | +0.04% |
| 17 | 3 | 41.18 | 40.97 | 40.96 | -0.53% | -0.02% |
| 18 | 0 | 43.45 | 42.85 | 42.76 | -1.58% | -0.20% |
| 18 | 1 | 43.43 | 42.75 | 42.80 | -1.46% | +0.10% |
| 18 | 2 | 43.42 | 42.70 | 42.70 | -1.67% | +0.01% |
| 18 | 3 | 43.42 | 42.69 | 42.72 | -1.62% | +0.05% |
| 19 | 0 | 46.00 | 45.20 | 45.24 | -1.65% | +0.09% |
| 19 | 1 | 46.01 | 45.18 | 45.16 | -1.84% | -0.05% |
| 19 | 2 | 45.99 | 45.14 | 45.16 | -1.81% | +0.04% |
| 19 | 3 | 46.00 | 45.22 | 45.15 | -1.85% | -0.16% |
| 20 | 0 | 46.03 | 46.03 | 46.02 | -0.02% | -0.02% |
| 20 | 1 | 46.02 | 45.98 | 46.04 | +0.05% | +0.13% |
| 20 | 2 | 46.00 | 46.00 | 45.98 | -0.04% | -0.04% |
| 20 | 3 | 45.99 | 45.98 | 45.99 | -0.02% | +0.00% |
| 21 | 0 | 49.32 | 49.00 | 49.25 | -0.13% | +0.51% |
| 21 | 1 | 49.21 | 49.00 | 49.19 | -0.04% | +0.39% |
| 21 | 2 | 49.28 | 49.04 | 49.21 | -0.14% | +0.35% |
| 21 | 3 | 49.42 | 49.00 | 49.22 | -0.41% | +0.45% |
| 22 | 0 | 51.05 | 51.18 | 50.92 | -0.27% | -0.52% |
| 22 | 1 | 51.05 | 51.23 | 50.92 | -0.25% | -0.60% |
| 22 | 2 | 51.07 | 51.21 | 50.89 | -0.35% | -0.63% |
| 22 | 3 | 51.03 | 51.20 | 50.85 | -0.35% | -0.68% |
| 23 | 0 | 53.49 | 53.15 | 53.04 | -0.84% | -0.20% |
| 23 | 1 | 53.47 | 53.15 | 53.03 | -0.83% | -0.24% |
| 23 | 2 | 53.47 | 53.11 | 53.06 | -0.76% | -0.08% |
| 23 | 3 | 53.43 | 53.15 | 53.02 | -0.76% | -0.25% |
| 24 | 0 | 54.43 | 54.47 | 54.45 | +0.04% | -0.03% |
| 24 | 1 | 54.43 | 54.49 | 54.43 | +0.01% | -0.11% |
| 24 | 2 | 54.48 | 54.44 | 54.47 | -0.02% | +0.06% |
| 24 | 3 | 54.47 | 54.45 | 54.42 | -0.08% | -0.05% |
| 25 | 0 | 57.89 | 58.04 | 57.44 | -0.78% | -1.04% |
| 25 | 1 | 57.94 | 58.04 | 57.42 | -0.89% | -1.07% |
| 25 | 2 | 57.91 | 58.04 | 57.40 | -0.88% | -1.10% |
| 25 | 3 | 57.91 | 58.01 | 57.43 | -0.82% | -1.00% |
| 26 | 0 | 59.35 | 58.63 | 59.10 | -0.43% | +0.80% |
| 26 | 1 | 59.37 | 58.60 | 59.13 | -0.40% | +0.90% |
| 26 | 2 | 59.35 | 58.60 | 59.09 | -0.44% | +0.83% |
| 26 | 3 | 59.35 | 58.61 | 59.10 | -0.43% | +0.83% |
| 27 | 0 | 61.06 | 61.14 | 61.06 | +0.01% | -0.13% |
| 27 | 1 | 61.04 | 61.10 | 61.07 | +0.04% | -0.06% |
| 27 | 2 | 61.08 | 61.10 | 61.05 | -0.05% | -0.08% |
| 27 | 3 | 61.07 | 61.11 | 61.05 | -0.04% | -0.10% |
| 28 | 0 | 62.35 | 62.35 | 62.35 | -0.01% | -0.01% |
| 28 | 1 | 62.31 | 62.34 | 62.32 | +0.00% | -0.04% |
| 28 | 2 | 62.37 | 62.30 | 62.31 | -0.09% | +0.01% |
| 28 | 3 | 62.35 | 62.30 | 62.31 | -0.07% | +0.02% |
| 29 | 0 | 64.98 | 64.97 | 65.02 | +0.06% | +0.08% |
| 29 | 1 | 64.93 | 64.98 | 64.95 | +0.04% | -0.05% |
| 29 | 2 | 64.96 | 64.98 | 64.95 | -0.02% | -0.04% |
| 29 | 3 | 65.01 | 65.00 | 64.98 | -0.06% | -0.04% |
| 30 | 0 | 67.04 | 67.07 | 67.08 | +0.06% | +0.01% |
| 30 | 1 | 67.04 | 67.06 | 67.07 | +0.05% | +0.02% |
| 30 | 2 | 67.07 | 67.05 | 67.06 | -0.02% | +0.00% |
| 30 | 3 | 67.05 | 67.09 | 67.06 | +0.01% | -0.05% |
| 31 | 0 | 69.55 | 69.58 | 69.55 | -0.01% | -0.04% |
| 31 | 1 | 69.56 | 69.55 | 69.54 | -0.03% | -0.02% |
| 31 | 2 | 69.54 | 69.53 | 69.53 | -0.01% | +0.00% |
| 31 | 3 | 69.56 | 69.56 | 69.55 | -0.01% | -0.01% |

## Q8 repeat at 22, 25 and 26 blocks

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 22 | 0 | 51.03 | 51.22 | 50.86 | -0.33% | -0.71% |
| 22 | 1 | 51.08 | 51.27 | 50.87 | -0.41% | -0.77% |
| 22 | 2 | 51.08 | 51.16 | 50.88 | -0.39% | -0.54% |
| 22 | 3 | 51.04 | 51.18 | 50.86 | -0.35% | -0.61% |
| 25 | 0 | 57.89 | 58.04 | 57.44 | -0.77% | -1.03% |
| 25 | 1 | 57.91 | 58.06 | 57.41 | -0.87% | -1.12% |
| 25 | 2 | 57.96 | 58.04 | 57.40 | -0.97% | -1.11% |
| 25 | 3 | 57.92 | 58.04 | 57.40 | -0.91% | -1.11% |
| 26 | 0 | 59.34 | 58.60 | 59.14 | -0.33% | +0.92% |
| 26 | 1 | 59.36 | 58.62 | 59.11 | -0.42% | +0.84% |
| 26 | 2 | 59.36 | 58.60 | 59.11 | -0.43% | +0.87% |
| 26 | 3 | 59.36 | 58.68 | 59.11 | -0.42% | +0.74% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.4 | 24.2 | -14.8% |
| Block SAD | 3 | `7744d4a` | 75.1 | 60.2 | -19.8% |
| Block SAD | 4 | `6af77b5` | 79.2 | 76.5 | -3.5% |
| Block SAD | 8 | `7744d4a` | 146.6 | 143.9 | -1.8% |
| Block SAD | 16 | `6af77b5` | 281.9 | 280.6 | -0.5% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.7 | 9.5 | -10.9% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 11.0 | -17.2% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 12.0 | -21.1% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.2 | -20.5% |
| Q8 dot | 15 | `6af77b5` | 41.5 | 36.9 | -11.2% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.1% |
| Q8 dot | 17 | `7744d4a` | 44.9 | 41.0 | -8.8% |
| Q8 dot | 33 | `7744d4a` | 77.3 | 75.3 | -2.6% |

After the sustained measurements, the [native smoke test](merged.json) checked all 15 workloads at `55660fa` with the Apple and Windows updates through `23298a1`. Both the native compiler and the macOS cross-build reproduced every timed worker byte for byte. The comparisons exclude smoke timings.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T22:56:27Z to 2027-01-01T23:04:16Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 54.5 to 67.8 °C. Of 94 readings, 0 had nonzero throttle flags.
