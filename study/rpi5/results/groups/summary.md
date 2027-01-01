# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.86×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.55× against FTLC, 2.12× against Clang, 2.31× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4862 | 13.8301 | 19.7945 | 19.7633 | FTLC (1.46×) |
| Histogram | 8.5895 | 11.6668 | 11.1105 | 11.4627 | Clang (1.29×) |
| FIR | 7.1885 | 31.9113 | 14.7480 | 34.3617 | Clang (2.05×) |
| Heapsort | 22.2735 | 28.4643 | 31.8894 | 56.8750 | FTLC (1.28×) |
| Gzip | 160.0907 | 352.3117 | 350.7408 | 360.0278 | Clang (2.19×) |
| Composite | 1.6273 | 10.5785 | 4.5230 | 11.0538 | Clang (2.78×) |
| JSON scan | 9.9842 | 31.8894 | 33.6483 | 30.4336 | GCC (3.05×) |
| Varints | 6.9810 | 11.9822 | 11.7046 | 12.8330 | Clang (1.68×) |
| Lookup | 6.5752 | 10.7451 | 11.4964 | 11.9299 | FTLC (1.63×) |
| Fluid | 46.4627 | 76.6461 | 66.7816 | 65.5092 | GCC (1.41×) |
| Q8 dot | 0.2286 | 2.1214 | 0.4130 | 0.3338 | GCC (1.46×) |
| Sobel | 2.8274 | 11.0827 | 11.1116 | 10.3777 | GCC (3.67×) |
| Block SAD | 0.2334 | 0.5593 | 0.8057 | 0.2899 | GCC (1.24×) |
| NGINX hash | 4.9942 | 10.0136 | 9.7829 | 10.4223 | Clang (1.96×) |
| NGINX escape | 5.6650 | 17.2146 | 13.1622 | 15.2899 | Clang (2.32×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9712 → 6.9648 | -0.1% | 16,633.9 → 16,625.8 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 7.0903 → 6.5633 | -7.4% | 16,933.4 → 15,678.3 | -7.4% | 54,780.0 → 51,254.0 | -6.4% |
| Histogram | 8.6043 → 8.5744 | -0.3% | 20,550.0 → 20,489.0 | -0.3% | 67,189.0 → 67,190.0 | 0.0% |
| Block SAD | 0.2321 → 0.2329 | +0.3% | 554.3 → 556.3 | +0.4% | 2,070.0 → 2,070.0 | 0.0% |
| Q8 dot | 0.2290 → 0.2292 | +0.1% | 547.5 → 547.5 | 0.0% | 1,590.0 → 1,598.0 | +0.5% |

[Code generation and safeguards](../../README.md#grouped-lookup-and-q8-remainders) · [Earlier Q8 pairs and short histograms](../pairs/summary.md)

The starting compiler was built from `088fad4` on main. The optimized compiler was built from `2370c13`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,617.23 → 16,619.26 | 41,375.07 → 41,375.07 | 32.04 → 32.08 | 0.23 → 0.22 |
| Lookup | 17,446.01 → 15,843.67 | 54,780.08 → 51,254.07 | 66.35 → 18.44 | 1.20 → 0.89 |
| Histogram | 20,667.49 → 20,451.32 | 67,189.08 → 67,190.09 | 1.64 → 1.03 | 0.66 → 0.39 |
| Block SAD | 557.78 → 560.28 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.02 → 0.03 |
| Q8 dot | 545.28 → 545.84 | 1,590.00 → 1,598.00 | 0.00 → 0.00 | 0.02 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 17,744.85 → 15,856.40 | 54,780.01 → 51,254.01 | 84.59 → 25.35 | 0.51 → 0.49 |
| Histogram | 20,618.72 → 20,570.61 | 67,189.01 → 67,190.01 | 1.54 → 1.44 | 0.62 → 0.61 |
| Block SAD | 555.64 → 558.63 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.02 |
| Q8 dot | 549.41 → 549.37 | 1,590.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 17,603.53 → 16,032.27 | 80.09 → 32.76 | 0.42 → 0.41 |
| 1 | 17,992.57 → 15,966.45 | 96.74 → 26.81 | 0.36 → 0.48 |
| 2 | 17,718.94 → 15,755.90 | 86.67 → 23.28 | 0.33 → 0.23 |
| 3 | 16,888.45 → 15,549.33 | 51.83 → 13.84 | 0.43 → 0.33 |

## Lookup against the pre-regression worker

The [three-way check](lookup-verify.csv) compares the earlier worker (`d2f060d`), the push (`088fad4`) and the grouped loop (`2370c13`), in that order. The first two binary hashes match the [previous comparison](../pairs/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 17,178.33 → 17,334.48 → 15,751.22 | 60.14 → 67.97 → 19.13 | 0.47 → 0.48 → 0.44 |
| 1 | 17,432.78 → 17,560.38 → 15,895.95 | 71.61 → 74.71 → 26.06 | 0.46 → 0.45 → 0.33 |
| 2 | 17,066.02 → 17,064.70 → 15,667.68 | 58.61 → 58.62 → 19.34 | 0.36 → 0.31 → 0.31 |
| 3 | 17,047.72 → 17,283.96 → 15,659.03 | 55.10 → 67.75 → 18.24 | 0.42 → 0.32 → 0.33 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 17,993.06 → 15,706.85 | 90.01 → 24.27 | 0.61 → 0.57 |
| 800 | 18,339.44 → 16,955.23 | 71.85 → 28.96 | 0.38 → 0.46 |
| 832 | 21,046.47 → 18,641.28 | 114.95 → 25.24 | 0.46 → 0.59 |
| 864 | 25,297.72 → 23,692.54 | 95.40 → 35.97 | 0.46 → 1.01 |
| 896 | 31,944.00 → 30,465.63 | 116.78 → 52.14 | 1.24 → 1.10 |
| 928 | 49,795.53 → 47,473.65 | 204.28 → 98.22 | 1.30 → 1.20 |
| 960 | 56,492.88 → 54,936.63 | 129.71 → 49.10 | 1.91 → 2.21 |
| 992 | 102,566.54 → 102,602.46 | 133.36 → 54.84 | 3.20 → 4.65 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,553 | 20,485 |
| 128 | 20,364 | 20,349 |
| 64 | 20,751 | 20,848 |
| 32 | 21,921 | 21,884 |
| 16 | 23,128 | 23,360 |
| 8 | 27,485 | 27,516 |
| 4 | 25,467 | 26,077 |
| 2 | 28,013 | 27,880 |
| 1 | 28,137 | 2,032 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 8 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|
| 31 | 292 → 294 (+0.5%) | 319 → 319 (+0.0%) | 455 → 456 (+0.1%) | 743 → 741 (-0.3%) |
| 32 | 236 → 236 (+0.3%) | 331 → 329 (-0.4%) | 466 → 466 (+0.0%) | 657 → 131 (-80.1%) |
| 64 | 395 → 390 (-1.0%) | 575 → 574 (-0.3%) | 874 → 871 (-0.3%) | 869 → 147 (-83.1%) |
| 96 | 552 → 548 (-0.9%) | 823 → 815 (-1.0%) | 1,261 → 1,260 (-0.1%) | 1,087 → 162 (-85.1%) |
| 127 | 761 → 759 (-0.2%) | 1,056 → 1,048 (-0.8%) | 1,641 → 1,635 (-0.4%) | 1,732 → 824 (-52.4%) |
| 128 | 715 → 716 (+0.1%) | 1,064 → 1,058 (-0.5%) | 1,321 → 1,316 (-0.4%) | 1,299 → 177 (-86.4%) |
| 191 | 1,093 → 1,089 (-0.4%) | 1,538 → 1,520 (-1.1%) | 1,886 → 1,865 (-1.1%) | 2,156 → 851 (-60.5%) |
| 256 | 1,365 → 1,363 (-0.2%) | 2,025 → 2,004 (-1.0%) | 2,199 → 2,132 (-3.1%) | 2,159 → 235 (-89.1%) |
| 384 | 1,982 → 1,978 (-0.2%) | 3,000 → 2,953 (-1.6%) | 2,995 → 2,990 (-0.2%) | 3,098 → 294 (-90.5%) |
| 511 | 2,656 → 2,637 (-0.7%) | 4,001 → 3,898 (-2.6%) | 4,037 → 4,014 (-0.6%) | 4,399 → 997 (-77.3%) |
| 512 | 2,607 → 2,603 (-0.1%) | 3,823 → 3,679 (-3.8%) | 3,865 → 3,836 (-0.7%) | 3,882 → 353 (-90.9%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 26.6 | 24.2 | -9.0% |
| Block SAD | 2 | 47.5 | 43.7 | -7.9% |
| Block SAD | 3 | 68.8 | 63.1 | -8.3% |
| Block SAD | 4 | 76.8 | 76.6 | -0.2% |
| Block SAD | 5 | 101.8 | 100.8 | -1.0% |
| Block SAD | 6 | 123.6 | 122.6 | -0.8% |
| Block SAD | 7 | 145.8 | 144.5 | -0.9% |
| Block SAD | 8 | 144.9 | 145.1 | +0.1% |
| Block SAD | 9 | 171.1 | 170.7 | -0.3% |
| Block SAD | 10 | 193.4 | 192.7 | -0.4% |
| Block SAD | 11 | 215.9 | 214.6 | -0.6% |
| Block SAD | 12 | 217.0 | 219.7 | +1.2% |
| Block SAD | 13 | 244.6 | 243.2 | -0.6% |
| Block SAD | 14 | 264.8 | 265.8 | +0.4% |
| Block SAD | 15 | 287.8 | 288.0 | +0.1% |
| Block SAD | 16 | 280.5 | 283.5 | +1.1% |
| Block SAD | 17 | 308.6 | 308.7 | +0.1% |
| Block SAD | 18 | 330.6 | 330.9 | +0.1% |
| Block SAD | 19 | 355.5 | 352.1 | -0.9% |
| Block SAD | 20 | 355.9 | 356.4 | +0.1% |
| Block SAD | 21 | 381.6 | 382.8 | +0.3% |
| Block SAD | 22 | 405.4 | 403.9 | -0.3% |
| Block SAD | 23 | 431.3 | 431.3 | 0.0% |
| Block SAD | 24 | 421.1 | 425.6 | +1.1% |
| Block SAD | 25 | 449.0 | 448.5 | -0.1% |
| Block SAD | 26 | 472.0 | 471.7 | -0.1% |
| Block SAD | 27 | 497.1 | 492.6 | -0.9% |
| Block SAD | 28 | 494.3 | 494.0 | 0.0% |
| Block SAD | 29 | 521.0 | 521.9 | +0.2% |
| Block SAD | 30 | 542.7 | 546.5 | +0.7% |
| Block SAD | 31 | 562.9 | 565.6 | +0.5% |
| Block SAD | 32 | 556.9 | 559.4 | +0.5% |
| Q8 dot | 1 | 8.0 | 8.0 | -0.1% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 13.0 | 14.0 | +7.7% |
| Q8 dot | 4 | 13.0 | 13.2 | +1.2% |
| Q8 dot | 5 | 18.0 | 18.0 | 0.0% |
| Q8 dot | 6 | 18.3 | 18.1 | -0.9% |
| Q8 dot | 7 | 20.0 | 20.3 | +1.2% |
| Q8 dot | 8 | 21.3 | 21.3 | +0.1% |
| Q8 dot | 9 | 25.3 | 25.1 | -0.8% |
| Q8 dot | 10 | 26.3 | 26.2 | -0.3% |
| Q8 dot | 11 | 28.5 | 28.3 | -0.7% |
| Q8 dot | 12 | 30.0 | 30.0 | 0.0% |
| Q8 dot | 13 | 33.9 | 34.2 | +0.8% |
| Q8 dot | 14 | 35.6 | 35.6 | +0.1% |
| Q8 dot | 15 | 37.7 | 37.8 | +0.2% |
| Q8 dot | 16 | 38.1 | 38.1 | +0.1% |
| Q8 dot | 17 | 40.7 | 41.2 | +1.2% |
| Q8 dot | 18 | 43.4 | 43.6 | +0.3% |
| Q8 dot | 19 | 46.7 | 46.0 | -1.6% |
| Q8 dot | 20 | 47.5 | 45.9 | -3.3% |
| Q8 dot | 21 | 52.6 | 49.3 | -6.1% |
| Q8 dot | 22 | 52.7 | 51.1 | -3.1% |
| Q8 dot | 23 | 55.3 | 53.6 | -3.1% |
| Q8 dot | 24 | 55.1 | 54.5 | -1.2% |
| Q8 dot | 25 | 60.1 | 58.9 | -1.9% |
| Q8 dot | 26 | 60.2 | 59.3 | -1.6% |
| Q8 dot | 27 | 63.2 | 61.0 | -3.4% |
| Q8 dot | 28 | 63.8 | 62.2 | -2.5% |
| Q8 dot | 29 | 68.6 | 64.9 | -5.3% |
| Q8 dot | 30 | 69.1 | 67.0 | -3.0% |
| Q8 dot | 31 | 69.9 | 69.5 | -0.5% |
| Q8 dot | 32 | 71.7 | 72.0 | +0.4% |
| Q8 dot | 33 | 76.0 | 75.5 | -0.7% |
| Q8 dot | 47 | 104.8 | 104.7 | 0.0% |
| Q8 dot | 63 | 135.3 | 135.1 | -0.1% |
| Q8 dot | 64 | 137.1 | 137.6 | +0.3% |
| Q8 dot | 128 | 267.8 | 268.3 | +0.2% |
| Q8 dot | 255 | 545.0 | 544.3 | -0.1% |
| Q8 dot | 256 | 547.4 | 543.8 | -0.7% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../pairs/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 recovery at 20 to 30 blocks

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `d2f060d` and the starting worker from `088fad4`. Their SHA-256 hashes match the [previous comparison](../pairs/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.00 | 8.03 | 8.02 | +0.26% | -0.03% |
| Q8 dot | 2 | 11.01 | 9.50 | 9.50 | -13.71% | +0.00% |
| Q8 dot | 6 | 20.01 | 18.39 | 18.10 | -9.55% | -1.60% |
| Q8 dot | 16 | 38.09 | 38.00 | 38.14 | +0.13% | +0.37% |
| Q8 dot | 17 | 42.02 | 40.79 | 41.17 | -2.04% | +0.92% |
| Q8 dot | 20 | 46.62 | 47.47 | 45.91 | -1.53% | -3.29% |
| Q8 dot | 21 | 51.49 | 52.49 | 49.29 | -4.27% | -6.09% |
| Q8 dot | 22 | 51.65 | 52.62 | 51.07 | -1.14% | -2.96% |
| Q8 dot | 23 | 54.92 | 55.34 | 53.58 | -2.44% | -3.18% |
| Q8 dot | 24 | 55.56 | 55.13 | 54.46 | -1.98% | -1.22% |
| Q8 dot | 25 | 59.59 | 60.22 | 58.92 | -1.12% | -2.15% |
| Q8 dot | 26 | 60.55 | 60.27 | 59.25 | -2.13% | -1.69% |
| Q8 dot | 27 | 63.23 | 63.13 | 61.04 | -3.48% | -3.32% |
| Q8 dot | 28 | 62.98 | 63.84 | 62.24 | -1.17% | -2.51% |
| Q8 dot | 29 | 66.90 | 68.60 | 64.93 | -2.95% | -5.36% |
| Q8 dot | 30 | 68.53 | 69.14 | 67.01 | -2.22% | -3.09% |
| Q8 dot | 31 | 70.50 | 69.83 | 69.55 | -1.34% | -0.40% |
| Q8 dot | 32 | 71.25 | 71.74 | 72.04 | +1.11% | +0.42% |
| Q8 dot | 33 | 75.43 | 76.05 | 75.60 | +0.23% | -0.59% |
| Q8 dot | 256 | 548.60 | 551.79 | 549.73 | +0.21% | -0.37% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 11.01 | 9.51 | 9.51 | -13.67% | -0.01% |
| 2 | 1 | 11.00 | 9.51 | 9.50 | -13.66% | -0.05% |
| 2 | 2 | 11.01 | 9.50 | 9.50 | -13.71% | +0.00% |
| 2 | 3 | 11.01 | 9.50 | 9.50 | -13.66% | +0.00% |
| 6 | 0 | 20.01 | 18.29 | 18.10 | -9.52% | -1.03% |
| 6 | 1 | 20.01 | 18.17 | 18.10 | -9.54% | -0.40% |
| 6 | 2 | 20.01 | 18.27 | 18.10 | -9.54% | -0.93% |
| 6 | 3 | 20.01 | 18.44 | 18.12 | -9.46% | -1.73% |
| 20 | 0 | 46.63 | 47.44 | 45.90 | -1.56% | -3.25% |
| 20 | 1 | 46.63 | 47.43 | 45.90 | -1.57% | -3.23% |
| 20 | 2 | 46.61 | 47.45 | 45.91 | -1.51% | -3.25% |
| 20 | 3 | 46.63 | 47.50 | 45.88 | -1.60% | -3.41% |
| 22 | 0 | 51.66 | 52.60 | 51.04 | -1.20% | -2.97% |
| 22 | 1 | 51.66 | 52.64 | 51.04 | -1.21% | -3.05% |
| 22 | 2 | 51.67 | 52.59 | 51.11 | -1.08% | -2.82% |
| 22 | 3 | 51.68 | 52.64 | 51.08 | -1.16% | -2.97% |
| 24 | 0 | 55.56 | 55.13 | 54.44 | -2.03% | -1.26% |
| 24 | 1 | 55.59 | 55.12 | 54.43 | -2.08% | -1.24% |
| 24 | 2 | 55.55 | 55.13 | 54.40 | -2.07% | -1.32% |
| 24 | 3 | 55.59 | 55.11 | 54.50 | -1.97% | -1.12% |
| 25 | 0 | 59.57 | 60.20 | 59.04 | -0.90% | -1.93% |
| 25 | 1 | 59.56 | 60.07 | 58.97 | -1.00% | -1.83% |
| 25 | 2 | 59.69 | 60.08 | 59.03 | -1.12% | -1.75% |
| 25 | 3 | 59.61 | 60.12 | 58.87 | -1.24% | -2.09% |
| 29 | 0 | 66.76 | 68.58 | 64.94 | -2.73% | -5.31% |
| 29 | 1 | 66.74 | 68.57 | 64.91 | -2.75% | -5.34% |
| 29 | 2 | 66.86 | 68.55 | 64.90 | -2.94% | -5.34% |
| 29 | 3 | 66.91 | 68.57 | 64.93 | -2.96% | -5.30% |
| 30 | 0 | 68.51 | 69.10 | 67.01 | -2.19% | -3.02% |
| 30 | 1 | 68.54 | 69.11 | 67.01 | -2.23% | -3.04% |
| 30 | 2 | 68.48 | 69.13 | 66.99 | -2.17% | -3.09% |
| 30 | 3 | 68.55 | 69.10 | 67.03 | -2.22% | -2.99% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 24.2 | -15.0% |
| Block SAD | 3 | `7744d4a` | 75.0 | 63.1 | -15.9% |
| Block SAD | 4 | `6af77b5` | 79.2 | 76.7 | -3.2% |
| Block SAD | 8 | `7744d4a` | 146.7 | 144.9 | -1.2% |
| Block SAD | 16 | `6af77b5` | 281.5 | 283.6 | +0.8% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.2% |
| Q8 dot | 3 | `6af77b5` | 13.6 | 14.0 | +2.8% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.2 | -13.1% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.3 | -20.3% |
| Q8 dot | 15 | `6af77b5` | 41.6 | 37.8 | -9.2% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.0% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 41.2 | -7.7% |
| Q8 dot | 33 | `7744d4a` | 77.5 | 76.5 | -1.4% |

After the sustained run, main advanced to `8d5436d`, including these Pi changes, additional Apple and Windows updates and the version change to `0.5.9-ftftlc.4`. A fresh [native smoke test](merged.json) checked all 15 workloads. The rebuilt compiler generated the same three timed executables byte for byte. The sustained tables exclude smoke timings.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T14:29:38Z to 2027-01-01T14:37:53Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 57.3 to 69.4 °C. Of 99 readings, 0 had nonzero throttle flags.
