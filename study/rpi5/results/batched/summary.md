# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.88×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.58× against FTLC, 2.14× against Clang, 2.34× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4775 | 13.8000 | 19.7933 | 19.7318 | FTLC (1.46×) |
| Histogram | 8.5966 | 11.6801 | 11.0860 | 11.4430 | Clang (1.29×) |
| FIR | 7.1726 | 31.8804 | 14.7362 | 34.3881 | Clang (2.05×) |
| Heapsort | 22.3366 | 28.3763 | 31.8262 | 56.6710 | FTLC (1.27×) |
| Gzip | 159.2371 | 351.6097 | 349.8929 | 359.5097 | Clang (2.20×) |
| Composite | 1.6239 | 10.5795 | 4.5174 | 11.0350 | Clang (2.78×) |
| JSON scan | 9.9750 | 31.8151 | 33.5719 | 30.4005 | GCC (3.05×) |
| Varints | 6.9666 | 11.9605 | 11.7044 | 12.8233 | Clang (1.68×) |
| Lookup | 5.3491 | 10.5374 | 11.4375 | 11.9481 | FTLC (1.97×) |
| Fluid | 46.3933 | 76.5495 | 66.6878 | 65.5297 | GCC (1.41×) |
| Q8 dot | 0.2295 | 2.1220 | 0.4116 | 0.3332 | GCC (1.45×) |
| Sobel | 2.8138 | 11.0699 | 11.1007 | 10.3539 | GCC (3.68×) |
| Block SAD | 0.2340 | 0.5584 | 0.8044 | 0.2896 | GCC (1.24×) |
| NGINX hash | 4.9548 | 10.0006 | 9.7542 | 10.4025 | Clang (1.97×) |
| NGINX escape | 5.6518 | 17.0867 | 13.0134 | 15.2201 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9563 → 6.9613 | +0.1% | 16,630.5 → 16,619.9 | -0.1% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 5.8882 → 5.3667 | -8.9% | 14,055.8 → 12,817.2 | -8.8% | 42,886.0 → 41,934.0 | -2.2% |
| Histogram | 8.5814 → 8.5687 | -0.1% | 20,499.6 → 20,468.0 | -0.2% | 67,197.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2320 → 0.2329 | +0.4% | 554.1 → 556.5 | +0.4% | 2,071.0 → 2,075.0 | +0.2% |
| Q8 dot | 0.2296 → 0.2299 | +0.2% | 548.8 → 549.7 | +0.2% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#batched-lookup-and-vector-histograms) · [Previous results for Q8 early loads and SAD layout](../early/summary.md)

The starting compiler was built from `c484305` on main. The optimized compiler was built from `227fc00`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

The [first run](initial.json) at `7b76796` exposed slowdowns at [two and three Q8 blocks](initial-q8.csv) and [24 SAD blocks](initial-regressions.csv). After changing the Q8 exit and SAD branches and merging the Apple changes through `53be383`, the Pi reran all 15 workloads, the paired comparison and all supplementary trials at `227fc00`. The two builds produced identical native workers. The tables use only the final measurements.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,633.09 → 16,631.45 | 41,375.07 → 41,375.07 | 32.05 → 32.04 | 0.29 → 0.24 |
| Lookup | 14,379.36 → 12,989.03 | 42,886.07 → 41,934.07 | 23.48 → 17.38 | 0.53 → 0.31 |
| Histogram | 20,491.64 → 20,523.64 | 67,197.08 → 67,197.08 | 1.83 → 1.53 | 0.67 → 0.61 |
| Block SAD | 554.70 → 556.83 | 2,071.00 → 2,075.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 541.28 → 543.00 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 14,549.45 → 13,144.78 | 42,886.01 → 41,934.01 | 31.70 → 27.38 | 0.35 → 0.30 |
| Histogram | 20,498.82 → 20,484.80 | 67,197.01 → 67,197.01 | 1.47 → 1.56 | 0.43 → 0.43 |
| Block SAD | 555.86 → 557.15 | 2,071.00 → 2,075.00 | 0.00 → 0.00 | 0.02 → 0.01 |
| Q8 dot | 550.27 → 550.11 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 14,249.44 → 12,926.71 | 17.82 → 12.78 | 0.34 → 0.44 |
| 1 | 14,275.21 → 13,178.72 | 18.64 → 24.63 | 0.32 → 0.33 |
| 2 | 14,160.95 → 13,046.47 | 18.03 → 21.78 | 0.23 → 0.23 |
| 3 | 14,248.98 → 12,917.82 | 20.61 → 16.09 | 0.26 → 0.22 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../early/control.json) by SHA-256.

| Input | Earlier `513a923` | Push `c484305` | Tuned `227fc00` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 14,587.84 | 14,322.86 | 13,188.76 | -9.59% | -7.92% | 42,886 → 41,934 |
| Lookup, 800 slots occupied | 15,388.77 | 15,315.05 | 13,981.06 | -9.15% | -8.71% | 45,484 → 44,524 |
| Lookup, 832 slots occupied | 16,686.19 | 16,526.60 | 15,193.00 | -8.95% | -8.07% | 49,556 → 48,592 |
| Lookup, 864 slots occupied | 20,540.64 | 20,742.37 | 18,845.56 | -8.25% | -9.14% | 62,028 → 60,986 |
| Lookup, 896 slots occupied | 25,647.03 | 25,228.77 | 23,442.80 | -8.59% | -7.08% | 78,360 → 77,177 |
| Lookup, 928 slots occupied | 37,978.56 | 37,188.16 | 35,395.68 | -6.80% | -4.82% | 120,262 → 119,056 |
| Lookup, 960 slots occupied | 44,277.27 | 43,636.45 | 41,797.51 | -5.60% | -4.21% | 141,741 → 141,095 |
| Lookup, 992 slots occupied | 79,845.41 | 78,910.82 | 77,053.34 | -3.50% | -2.35% | 267,019 → 266,458 |
| Single-bin histogram | 2,037.94 | 2,036.96 | 1,256.65 | -38.34% | -38.31% | 6,930 → 4,117 |
| Two-bin histogram | 4,270.31 | 2,228.46 | 2,160.42 | -49.41% | -3.05% | 7,441 → 5,651 |
| Four-bin histogram | 4,266.28 | 4,276.80 | 4,219.62 | -1.09% | -1.34% | 11,557 → 9,774 |
| Eight-bin histogram | 8,375.04 | 8,377.13 | 8,356.27 | -0.22% | -0.25% | 19,786 → 24,914 |
| Sixteen-bin histogram | 23,309.84 | 23,086.60 | 16,651.04 | -28.57% | -27.88% | 69,007 → 49,579 |
| SAD, 1 blocks | 24.35 | 24.53 | 24.05 | -1.25% | -1.98% | 70 → 70 |
| SAD, 2 blocks | 42.71 | 42.92 | 42.74 | +0.06% | -0.44% | 122 → 122 |
| SAD, 3 blocks | 59.91 | 60.25 | 60.59 | +1.14% | +0.56% | 173 → 179 |
| SAD, 4 blocks | 75.74 | 76.59 | 75.76 | +0.02% | -1.09% | 222 → 222 |
| SAD, 6 blocks | 122.53 | 122.47 | 122.44 | -0.08% | -0.03% | 340 → 340 |
| SAD, 7 blocks | 144.75 | 144.63 | 144.75 | -0.00% | +0.08% | 398 → 398 |
| SAD, 8 blocks | 144.11 | 143.79 | 144.02 | -0.06% | +0.16% | 487 → 487 |
| SAD, 13 blocks | 243.44 | 243.37 | 243.30 | -0.06% | -0.03% | 754 → 754 |
| SAD, 16 blocks | 279.67 | 279.55 | 280.05 | +0.14% | +0.18% | 1,016 → 1,016 |
| SAD, 17 blocks | 309.35 | 310.15 | 309.84 | +0.16% | -0.10% | 1,078 → 1,078 |
| SAD, 18 blocks | 329.60 | 328.35 | 328.95 | -0.20% | +0.18% | 1,136 → 1,136 |
| SAD, 24 blocks | 418.75 | 414.97 | 417.10 | -0.39% | +0.51% | 1,545 → 1,543 |
| SAD, 29 blocks | 516.54 | 517.55 | 519.23 | +0.52% | +0.32% | 1,812 → 1,814 |
| SAD, 32 blocks | 555.38 | 553.98 | 556.54 | +0.21% | +0.46% | 2,071 → 2,075 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 24.20 | 24.68 | 24.12 | -0.36% | -2.28% |
| 1 | 1 | 24.19 | 24.53 | 24.06 | -0.53% | -1.90% |
| 1 | 2 | 24.29 | 24.52 | 23.99 | -1.23% | -2.18% |
| 1 | 3 | 24.39 | 24.64 | 24.02 | -1.52% | -2.53% |
| 2 | 0 | 42.74 | 42.92 | 42.75 | +0.02% | -0.38% |
| 2 | 1 | 42.80 | 42.92 | 42.82 | +0.05% | -0.24% |
| 2 | 2 | 42.71 | 42.93 | 42.79 | +0.18% | -0.34% |
| 2 | 3 | 42.73 | 42.93 | 42.78 | +0.13% | -0.34% |
| 3 | 0 | 59.91 | 60.28 | 59.91 | +0.01% | -0.60% |
| 3 | 1 | 59.91 | 60.25 | 59.86 | -0.08% | -0.64% |
| 3 | 2 | 59.91 | 60.21 | 59.91 | +0.01% | -0.49% |
| 3 | 3 | 59.90 | 60.19 | 59.90 | +0.01% | -0.49% |
| 4 | 0 | 75.75 | 76.64 | 75.81 | +0.07% | -1.09% |
| 4 | 1 | 75.69 | 76.63 | 75.82 | +0.17% | -1.06% |
| 4 | 2 | 75.66 | 76.50 | 75.78 | +0.16% | -0.93% |
| 4 | 3 | 75.62 | 76.53 | 75.71 | +0.13% | -1.07% |
| 17 | 0 | 309.39 | 309.27 | 310.17 | +0.25% | +0.29% |
| 17 | 1 | 310.23 | 310.25 | 309.98 | -0.08% | -0.09% |
| 17 | 2 | 309.70 | 308.95 | 309.19 | -0.17% | +0.08% |
| 17 | 3 | 309.02 | 309.15 | 309.70 | +0.22% | +0.18% |
| 24 | 0 | 418.63 | 414.91 | 418.15 | -0.12% | +0.78% |
| 24 | 1 | 419.79 | 416.13 | 417.82 | -0.47% | +0.41% |
| 24 | 2 | 418.49 | 415.07 | 416.75 | -0.42% | +0.40% |
| 24 | 3 | 417.86 | 414.33 | 417.54 | -0.08% | +0.77% |
| 32 | 0 | 555.50 | 555.59 | 557.93 | +0.44% | +0.42% |
| 32 | 1 | 555.91 | 555.05 | 557.88 | +0.35% | +0.51% |
| 32 | 2 | 554.02 | 553.84 | 556.93 | +0.53% | +0.56% |
| 32 | 3 | 554.43 | 553.58 | 556.09 | +0.30% | +0.45% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`513a923`), the push (`c484305`) and the grouped loop (`227fc00`), in that order. The first two binary hashes match the [previous comparison](../early/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 14,321.23 → 14,151.38 → 12,947.23 | 19.28 → 14.39 → 16.26 | 0.30 → 0.34 → 0.31 |
| 1 | 14,477.83 → 14,313.95 → 13,043.34 | 25.86 → 22.40 → 20.01 | 0.27 → 0.24 → 0.24 |
| 2 | 14,283.41 → 14,158.71 → 12,878.61 | 18.75 → 16.05 → 14.54 | 0.25 → 0.23 → 0.22 |
| 3 | 14,336.25 → 14,133.31 → 12,868.25 | 20.83 → 15.61 → 13.71 | 0.24 → 0.23 → 0.23 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 14,260.79 → 13,177.04 | 22.09 → 26.14 | 0.52 → 0.54 |
| 800 | 15,159.31 → 14,150.74 | 26.19 → 33.46 | 0.61 → 0.33 |
| 832 | 16,606.78 → 15,582.88 | 30.85 → 33.70 | 0.44 → 0.53 |
| 864 | 20,717.80 → 19,203.85 | 45.55 → 48.27 | 0.77 → 0.57 |
| 896 | 25,265.80 → 23,151.54 | 44.95 → 21.24 | 0.82 → 0.55 |
| 928 | 37,553.15 → 35,493.79 | 73.46 → 51.54 | 0.62 → 1.06 |
| 960 | 43,652.76 → 41,402.27 | 62.97 → 43.09 | 0.93 → 1.32 |
| 992 | 78,990.72 → 77,951.04 | 67.23 → 114.50 | 3.19 → 3.34 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,524 | 20,408 |
| 128 | 20,287 | 20,368 |
| 64 | 20,752 | 20,869 |
| 32 | 21,930 | 21,923 |
| 16 | 23,014 | 16,624 |
| 8 | 8,352 | 8,361 |
| 4 | 4,262 | 4,226 |
| 2 | 2,228 | 2,155 |
| 1 | 2,031 | 1,265 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 16 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|---:|
| 31 | 293 → 292 (-0.5%) | 347 → 325 (-6.2%) | 319 → 317 (-0.5%) | 356 → 355 (-0.2%) | 455 → 456 (+0.2%) | 738 → 739 (+0.0%) |
| 32 | 241 → 241 (+0.1%) | 349 → 289 (-17.3%) | 183 → 191 (+4.3%) | 138 → 143 (+3.4%) | 110 → 110 (+0.2%) | 131 → 120 (-8.0%) |
| 64 | 395 → 394 (-0.3%) | 581 → 415 (-28.5%) | 255 → 251 (-1.6%) | 170 → 165 (-3.1%) | 130 → 128 (-1.0%) | 147 → 133 (-9.7%) |
| 96 | 553 → 552 (-0.1%) | 834 → 543 (-34.9%) | 311 → 316 (+1.6%) | 203 → 205 (+1.0%) | 149 → 146 (-1.5%) | 162 → 137 (-15.6%) |
| 127 | 762 → 764 (+0.2%) | 1,078 → 768 (-28.8%) | 545 → 545 (+0.1%) | 469 → 472 (+0.8%) | 529 → 532 (+0.5%) | 824 → 800 (-2.9%) |
| 128 | 718 → 718 (+0.0%) | 1,081 → 673 (-37.7%) | 380 → 380 (+0.2%) | 234 → 229 (-2.1%) | 159 → 162 (+1.9%) | 177 → 149 (-15.5%) |
| 191 | 1,086 → 1,087 (+0.0%) | 1,572 → 1,024 (-34.9%) | 672 → 681 (+1.3%) | 533 → 539 (+1.1%) | 568 → 562 (-1.1%) | 855 → 813 (-4.9%) |
| 256 | 1,351 → 1,352 (+0.1%) | 2,072 → 1,188 (-42.7%) | 632 → 643 (+1.8%) | 364 → 357 (-1.9%) | 225 → 224 (-0.5%) | 236 → 185 (-21.6%) |
| 384 | 1,966 → 1,966 (+0.0%) | 3,066 → 1,702 (-44.5%) | 894 → 893 (-0.1%) | 493 → 485 (-1.6%) | 293 → 288 (-1.8%) | 295 → 223 (-24.4%) |
| 511 | 2,626 → 2,628 (+0.1%) | 4,052 → 2,306 (-43.1%) | 1,317 → 1,318 (+0.0%) | 855 → 854 (-0.2%) | 731 → 721 (-1.4%) | 995 → 911 (-8.5%) |
| 512 | 2,585 → 2,586 (+0.1%) | 3,289 → 2,215 (-32.7%) | 1,153 → 1,154 (+0.0%) | 623 → 615 (-1.4%) | 360 → 353 (-2.0%) | 354 → 256 (-27.5%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.5 | 24.1 | -1.5% |
| Block SAD | 2 | 43.0 | 42.7 | -0.5% |
| Block SAD | 3 | 60.2 | 59.9 | -0.5% |
| Block SAD | 4 | 76.6 | 75.8 | -1.1% |
| Block SAD | 5 | 100.6 | 100.8 | +0.2% |
| Block SAD | 6 | 122.6 | 122.4 | -0.1% |
| Block SAD | 7 | 144.6 | 144.7 | 0.0% |
| Block SAD | 8 | 143.8 | 144.0 | +0.1% |
| Block SAD | 9 | 169.0 | 169.3 | +0.1% |
| Block SAD | 10 | 191.0 | 190.8 | -0.1% |
| Block SAD | 11 | 213.5 | 213.5 | 0.0% |
| Block SAD | 12 | 218.5 | 219.0 | +0.2% |
| Block SAD | 13 | 243.2 | 243.3 | +0.1% |
| Block SAD | 14 | 265.2 | 265.7 | +0.2% |
| Block SAD | 15 | 286.9 | 287.7 | +0.3% |
| Block SAD | 16 | 279.8 | 278.9 | -0.3% |
| Block SAD | 17 | 309.2 | 309.2 | 0.0% |
| Block SAD | 18 | 328.2 | 328.3 | 0.0% |
| Block SAD | 19 | 350.6 | 350.8 | 0.0% |
| Block SAD | 20 | 354.4 | 355.4 | +0.3% |
| Block SAD | 21 | 379.7 | 379.9 | 0.0% |
| Block SAD | 22 | 402.3 | 402.1 | -0.1% |
| Block SAD | 23 | 425.4 | 424.4 | -0.3% |
| Block SAD | 24 | 415.5 | 417.9 | +0.6% |
| Block SAD | 25 | 445.9 | 445.7 | 0.0% |
| Block SAD | 26 | 469.9 | 466.8 | -0.7% |
| Block SAD | 27 | 487.6 | 491.7 | +0.8% |
| Block SAD | 28 | 490.1 | 493.9 | +0.8% |
| Block SAD | 29 | 516.8 | 518.9 | +0.4% |
| Block SAD | 30 | 539.0 | 540.5 | +0.3% |
| Block SAD | 31 | 561.9 | 563.3 | +0.3% |
| Block SAD | 32 | 552.9 | 556.6 | +0.7% |
| Q8 dot | 1 | 8.0 | 8.0 | -0.2% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 11.0 | 11.0 | 0.0% |
| Q8 dot | 4 | 12.0 | 12.0 | 0.0% |
| Q8 dot | 5 | 16.0 | 16.0 | +0.1% |
| Q8 dot | 6 | 17.5 | 17.5 | +0.1% |
| Q8 dot | 7 | 19.0 | 19.0 | 0.0% |
| Q8 dot | 8 | 21.2 | 21.2 | -0.1% |
| Q8 dot | 9 | 25.0 | 25.0 | +0.2% |
| Q8 dot | 10 | 26.5 | 26.5 | 0.0% |
| Q8 dot | 11 | 28.3 | 28.3 | 0.0% |
| Q8 dot | 12 | 29.7 | 29.7 | +0.1% |
| Q8 dot | 13 | 32.9 | 32.9 | -0.1% |
| Q8 dot | 14 | 34.7 | 34.7 | 0.0% |
| Q8 dot | 15 | 36.9 | 36.9 | 0.0% |
| Q8 dot | 16 | 38.2 | 38.1 | -0.1% |
| Q8 dot | 17 | 41.2 | 41.0 | -0.6% |
| Q8 dot | 18 | 43.5 | 42.7 | -1.7% |
| Q8 dot | 19 | 46.0 | 45.1 | -2.0% |
| Q8 dot | 20 | 46.0 | 46.0 | +0.1% |
| Q8 dot | 21 | 49.3 | 49.0 | -0.5% |
| Q8 dot | 22 | 51.1 | 51.3 | +0.4% |
| Q8 dot | 23 | 53.5 | 53.2 | -0.5% |
| Q8 dot | 24 | 54.4 | 54.5 | 0.0% |
| Q8 dot | 25 | 57.9 | 58.0 | +0.2% |
| Q8 dot | 26 | 59.4 | 58.6 | -1.3% |
| Q8 dot | 27 | 61.1 | 61.1 | 0.0% |
| Q8 dot | 28 | 62.4 | 62.3 | -0.1% |
| Q8 dot | 29 | 65.0 | 64.9 | -0.1% |
| Q8 dot | 30 | 67.0 | 67.1 | +0.1% |
| Q8 dot | 31 | 69.6 | 69.5 | -0.1% |
| Q8 dot | 32 | 72.0 | 72.0 | 0.0% |
| Q8 dot | 33 | 75.3 | 75.3 | 0.0% |
| Q8 dot | 47 | 104.6 | 104.7 | +0.1% |
| Q8 dot | 63 | 134.8 | 134.8 | 0.0% |
| Q8 dot | 64 | 137.5 | 137.3 | -0.1% |
| Q8 dot | 128 | 268.0 | 268.3 | +0.1% |
| Q8 dot | 255 | 543.3 | 540.2 | -0.6% |
| Q8 dot | 256 | 555.7 | 547.6 | -1.5% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../early/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `513a923` and the starting worker from `c484305`. Their SHA-256 hashes match the [previous comparison](../early/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.02 | 8.02 | 8.02 | +0.05% | -0.02% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | +0.01% | -0.00% |
| Q8 dot | 3 | 13.00 | 11.00 | 11.00 | -15.38% | +0.01% |
| Q8 dot | 4 | 13.31 | 12.00 | 12.00 | -9.85% | -0.01% |
| Q8 dot | 5 | 18.01 | 16.01 | 16.01 | -11.12% | -0.00% |
| Q8 dot | 6 | 18.10 | 17.49 | 17.49 | -3.33% | +0.01% |
| Q8 dot | 7 | 20.20 | 19.01 | 19.01 | -5.89% | -0.02% |
| Q8 dot | 8 | 21.26 | 21.21 | 21.21 | -0.23% | -0.02% |
| Q8 dot | 9 | 25.08 | 24.99 | 24.98 | -0.39% | -0.06% |
| Q8 dot | 10 | 26.34 | 26.51 | 26.51 | +0.65% | +0.00% |
| Q8 dot | 11 | 28.37 | 28.27 | 28.28 | -0.34% | +0.00% |
| Q8 dot | 12 | 29.98 | 29.79 | 29.79 | -0.65% | -0.02% |
| Q8 dot | 13 | 33.96 | 32.84 | 32.83 | -3.35% | -0.03% |
| Q8 dot | 14 | 35.59 | 34.74 | 34.74 | -2.38% | +0.01% |
| Q8 dot | 15 | 37.48 | 36.88 | 36.88 | -1.58% | +0.02% |
| Q8 dot | 16 | 38.16 | 38.14 | 38.14 | -0.05% | -0.01% |
| Q8 dot | 17 | 41.16 | 41.14 | 40.98 | -0.43% | -0.40% |
| Q8 dot | 18 | 43.54 | 43.44 | 42.72 | -1.88% | -1.66% |
| Q8 dot | 19 | 45.51 | 45.99 | 45.23 | -0.60% | -1.64% |
| Q8 dot | 20 | 46.55 | 46.01 | 46.01 | -1.16% | -0.01% |
| Q8 dot | 21 | 49.25 | 49.27 | 49.01 | -0.47% | -0.52% |
| Q8 dot | 22 | 51.11 | 51.05 | 51.21 | +0.21% | +0.31% |
| Q8 dot | 23 | 52.98 | 53.51 | 53.18 | +0.38% | -0.62% |
| Q8 dot | 24 | 54.23 | 54.47 | 54.45 | +0.40% | -0.03% |
| Q8 dot | 25 | 57.84 | 57.92 | 58.05 | +0.36% | +0.22% |
| Q8 dot | 26 | 59.29 | 59.37 | 58.61 | -1.13% | -1.27% |
| Q8 dot | 27 | 61.10 | 61.07 | 61.11 | +0.01% | +0.05% |
| Q8 dot | 28 | 62.07 | 62.35 | 62.35 | +0.45% | -0.01% |
| Q8 dot | 29 | 64.76 | 64.99 | 64.99 | +0.35% | -0.01% |
| Q8 dot | 30 | 67.02 | 67.08 | 67.09 | +0.11% | +0.02% |
| Q8 dot | 31 | 69.29 | 69.56 | 69.57 | +0.40% | +0.01% |
| Q8 dot | 32 | 72.01 | 71.99 | 71.98 | -0.03% | -0.01% |
| Q8 dot | 33 | 76.10 | 75.28 | 75.26 | -1.10% | -0.02% |
| Q8 dot | 256 | 548.66 | 550.53 | 548.20 | -0.08% | -0.42% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 9.50 | 9.50 | 9.50 | +0.00% | -0.01% |
| 2 | 1 | 9.50 | 9.50 | 9.50 | -0.01% | +0.00% |
| 2 | 2 | 9.50 | 9.50 | 9.50 | +0.01% | +0.00% |
| 2 | 3 | 9.50 | 9.50 | 9.50 | +0.00% | +0.00% |
| 3 | 0 | 13.01 | 11.00 | 11.01 | -15.36% | +0.05% |
| 3 | 1 | 13.01 | 11.00 | 11.00 | -15.41% | -0.01% |
| 3 | 2 | 13.00 | 11.00 | 11.00 | -15.39% | +0.00% |
| 3 | 3 | 13.00 | 11.00 | 11.01 | -15.36% | +0.03% |
| 4 | 0 | 13.23 | 12.01 | 12.00 | -9.26% | -0.02% |
| 4 | 1 | 13.28 | 12.00 | 12.00 | -9.62% | +0.02% |
| 4 | 2 | 13.16 | 12.00 | 12.00 | -8.78% | +0.00% |
| 4 | 3 | 13.20 | 12.00 | 12.00 | -9.06% | +0.00% |
| 6 | 0 | 18.10 | 17.49 | 17.50 | -3.31% | +0.05% |
| 6 | 1 | 18.09 | 17.50 | 17.49 | -3.32% | -0.02% |
| 6 | 2 | 18.10 | 17.50 | 17.50 | -3.32% | +0.02% |
| 6 | 3 | 18.09 | 17.50 | 17.48 | -3.41% | -0.11% |
| 7 | 0 | 20.29 | 19.01 | 19.00 | -6.33% | -0.01% |
| 7 | 1 | 20.49 | 19.01 | 19.01 | -7.24% | -0.01% |
| 7 | 2 | 20.32 | 19.01 | 19.01 | -6.48% | +0.01% |
| 7 | 3 | 20.30 | 19.01 | 19.01 | -6.38% | +0.00% |
| 10 | 0 | 26.32 | 26.50 | 26.51 | +0.73% | +0.03% |
| 10 | 1 | 26.30 | 26.53 | 26.50 | +0.75% | -0.10% |
| 10 | 2 | 26.30 | 26.50 | 26.50 | +0.74% | -0.02% |
| 10 | 3 | 26.30 | 26.51 | 26.51 | +0.79% | -0.01% |
| 16 | 0 | 38.14 | 38.12 | 38.13 | -0.02% | +0.02% |
| 16 | 1 | 38.16 | 38.12 | 38.12 | -0.12% | +0.00% |
| 16 | 2 | 38.13 | 38.12 | 38.11 | -0.05% | -0.01% |
| 16 | 3 | 38.14 | 38.10 | 38.11 | -0.10% | +0.01% |
| 17 | 0 | 41.15 | 41.15 | 40.99 | -0.40% | -0.40% |
| 17 | 1 | 41.16 | 41.19 | 41.00 | -0.40% | -0.47% |
| 17 | 2 | 41.14 | 41.15 | 40.97 | -0.41% | -0.43% |
| 17 | 3 | 41.17 | 41.15 | 40.97 | -0.48% | -0.45% |
| 18 | 0 | 43.50 | 43.45 | 42.75 | -1.72% | -1.62% |
| 18 | 1 | 43.56 | 43.45 | 42.80 | -1.74% | -1.49% |
| 18 | 2 | 43.51 | 43.43 | 42.70 | -1.86% | -1.68% |
| 18 | 3 | 43.52 | 43.43 | 42.72 | -1.84% | -1.64% |
| 19 | 0 | 45.50 | 45.98 | 45.15 | -0.76% | -1.80% |
| 19 | 1 | 45.49 | 45.95 | 45.19 | -0.66% | -1.65% |
| 19 | 2 | 45.46 | 46.01 | 45.13 | -0.73% | -1.91% |
| 19 | 3 | 45.49 | 45.97 | 45.22 | -0.60% | -1.64% |
| 20 | 0 | 46.55 | 46.02 | 46.00 | -1.19% | -0.05% |
| 20 | 1 | 46.59 | 46.03 | 46.03 | -1.19% | +0.01% |
| 20 | 2 | 46.54 | 45.94 | 45.98 | -1.21% | +0.09% |
| 20 | 3 | 46.55 | 46.01 | 45.95 | -1.29% | -0.13% |
| 21 | 0 | 49.21 | 49.31 | 49.02 | -0.39% | -0.58% |
| 21 | 1 | 49.28 | 49.32 | 49.01 | -0.53% | -0.63% |
| 21 | 2 | 49.19 | 49.24 | 49.09 | -0.20% | -0.31% |
| 21 | 3 | 49.21 | 49.26 | 49.04 | -0.34% | -0.44% |
| 22 | 0 | 51.12 | 51.05 | 51.19 | +0.14% | +0.27% |
| 22 | 1 | 51.09 | 51.09 | 51.20 | +0.22% | +0.23% |
| 22 | 2 | 51.10 | 51.05 | 51.17 | +0.14% | +0.24% |
| 22 | 3 | 51.08 | 51.02 | 51.17 | +0.16% | +0.29% |
| 23 | 0 | 52.96 | 53.48 | 53.16 | +0.38% | -0.60% |
| 23 | 1 | 53.00 | 53.46 | 53.16 | +0.29% | -0.57% |
| 23 | 2 | 52.97 | 53.46 | 53.14 | +0.31% | -0.60% |
| 23 | 3 | 53.01 | 53.45 | 53.16 | +0.28% | -0.54% |
| 24 | 0 | 54.24 | 54.44 | 54.44 | +0.37% | -0.01% |
| 24 | 1 | 54.22 | 54.45 | 54.47 | +0.46% | +0.03% |
| 24 | 2 | 54.22 | 54.46 | 54.44 | +0.41% | -0.03% |
| 24 | 3 | 54.23 | 54.44 | 54.48 | +0.45% | +0.07% |
| 25 | 0 | 57.87 | 57.92 | 58.04 | +0.30% | +0.21% |
| 25 | 1 | 57.85 | 57.92 | 58.05 | +0.34% | +0.23% |
| 25 | 2 | 57.84 | 57.91 | 58.07 | +0.40% | +0.27% |
| 25 | 3 | 57.85 | 57.91 | 58.05 | +0.34% | +0.23% |
| 26 | 0 | 59.29 | 59.37 | 58.61 | -1.14% | -1.28% |
| 26 | 1 | 59.36 | 59.38 | 58.63 | -1.22% | -1.25% |
| 26 | 2 | 59.29 | 59.36 | 58.61 | -1.14% | -1.26% |
| 26 | 3 | 59.29 | 59.34 | 58.59 | -1.18% | -1.27% |
| 27 | 0 | 61.09 | 61.07 | 61.11 | +0.03% | +0.06% |
| 27 | 1 | 61.10 | 61.08 | 61.09 | -0.02% | +0.02% |
| 27 | 2 | 61.08 | 61.07 | 61.08 | +0.01% | +0.02% |
| 27 | 3 | 61.09 | 61.06 | 61.11 | +0.02% | +0.08% |
| 28 | 0 | 62.06 | 62.31 | 62.38 | +0.51% | +0.10% |
| 28 | 1 | 62.09 | 62.34 | 62.31 | +0.36% | -0.05% |
| 28 | 2 | 62.06 | 62.34 | 62.32 | +0.43% | -0.02% |
| 28 | 3 | 62.06 | 62.35 | 62.36 | +0.49% | +0.02% |
| 29 | 0 | 64.78 | 64.99 | 65.00 | +0.34% | +0.01% |
| 29 | 1 | 64.76 | 65.04 | 64.98 | +0.34% | -0.10% |
| 29 | 2 | 64.75 | 64.97 | 64.96 | +0.33% | -0.02% |
| 29 | 3 | 64.75 | 64.97 | 64.96 | +0.32% | -0.02% |
| 30 | 0 | 67.03 | 67.09 | 67.05 | +0.03% | -0.06% |
| 30 | 1 | 67.03 | 67.07 | 67.06 | +0.04% | -0.02% |
| 30 | 2 | 67.02 | 67.06 | 67.05 | +0.05% | -0.01% |
| 30 | 3 | 66.96 | 67.05 | 67.03 | +0.10% | -0.02% |
| 31 | 0 | 69.28 | 69.58 | 69.58 | +0.43% | +0.00% |
| 31 | 1 | 69.29 | 69.56 | 69.54 | +0.35% | -0.03% |
| 31 | 2 | 69.28 | 69.55 | 69.54 | +0.38% | -0.01% |
| 31 | 3 | 69.27 | 69.54 | 69.56 | +0.42% | +0.01% |

## Q8 repeat at 19, 20, 23 and 24 blocks

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 19 | 0 | 45.51 | 45.99 | 45.23 | -0.60% | -1.63% |
| 19 | 1 | 45.51 | 46.00 | 45.17 | -0.76% | -1.81% |
| 19 | 2 | 45.51 | 45.99 | 45.18 | -0.71% | -1.75% |
| 19 | 3 | 45.49 | 45.96 | 45.20 | -0.64% | -1.65% |
| 20 | 0 | 46.56 | 46.02 | 46.01 | -1.17% | -0.02% |
| 20 | 1 | 46.59 | 45.98 | 46.02 | -1.22% | +0.09% |
| 20 | 2 | 46.57 | 46.01 | 46.02 | -1.17% | +0.02% |
| 20 | 3 | 46.58 | 46.01 | 46.00 | -1.25% | -0.03% |
| 23 | 0 | 53.02 | 53.44 | 53.16 | +0.25% | -0.53% |
| 23 | 1 | 52.97 | 53.45 | 53.18 | +0.41% | -0.50% |
| 23 | 2 | 52.96 | 53.47 | 53.11 | +0.28% | -0.68% |
| 23 | 3 | 52.98 | 53.48 | 53.15 | +0.32% | -0.61% |
| 24 | 0 | 54.25 | 54.45 | 54.46 | +0.40% | +0.03% |
| 24 | 1 | 54.24 | 54.46 | 54.44 | +0.37% | -0.04% |
| 24 | 2 | 54.23 | 54.38 | 54.44 | +0.39% | +0.11% |
| 24 | 3 | 54.23 | 54.45 | 54.44 | +0.40% | -0.02% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.4 | 24.1 | -15.2% |
| Block SAD | 3 | `7744d4a` | 75.0 | 59.9 | -20.2% |
| Block SAD | 4 | `6af77b5` | 79.3 | 75.8 | -4.4% |
| Block SAD | 8 | `7744d4a` | 146.6 | 143.6 | -2.0% |
| Block SAD | 16 | `6af77b5` | 281.5 | 279.1 | -0.8% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.1% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 11.0 | -17.5% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 12.0 | -20.9% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.2 | -20.5% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 36.9 | -11.7% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.0% |
| Q8 dot | 17 | `7744d4a` | 44.7 | 41.0 | -8.4% |
| Q8 dot | 33 | `7744d4a` | 77.2 | 75.3 | -2.5% |

After the sustained measurements, a [native smoke test](merged.json) checked all 15 workloads at `f0eaa03`, including the Windows changes through `79b7e52`. The native and cross-built compilers reproduced all three timed executables byte for byte. The tables exclude smoke timings.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T22:03:39Z to 2027-01-01T22:11:24Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 55.6 to 67.8 °C. Of 93 readings, 0 had nonzero throttle flags.
