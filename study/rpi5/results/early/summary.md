# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.87×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.56× against FTLC, 2.13× against Clang, 2.32× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4817 | 13.8099 | 19.7637 | 19.7435 | FTLC (1.46×) |
| Histogram | 8.5956 | 11.6584 | 11.0840 | 11.4490 | Clang (1.29×) |
| FIR | 7.1844 | 31.8910 | 14.7424 | 34.2826 | Clang (2.05×) |
| Heapsort | 22.2639 | 28.4119 | 31.8699 | 56.5011 | FTLC (1.28×) |
| Gzip | 158.8877 | 352.2348 | 350.3171 | 359.7618 | Clang (2.20×) |
| Composite | 1.6237 | 10.5578 | 4.5073 | 11.0379 | Clang (2.78×) |
| JSON scan | 9.9779 | 31.9133 | 33.6046 | 30.3789 | GCC (3.04×) |
| Varints | 6.9748 | 11.9598 | 11.6918 | 12.8172 | Clang (1.68×) |
| Lookup | 5.9344 | 10.6784 | 11.4843 | 11.9874 | FTLC (1.80×) |
| Fluid | 46.4702 | 76.5351 | 66.6222 | 65.4209 | GCC (1.41×) |
| Q8 dot | 0.2293 | 2.1148 | 0.4121 | 0.3337 | GCC (1.45×) |
| Sobel | 2.7989 | 11.0667 | 11.1000 | 10.3570 | GCC (3.70×) |
| Block SAD | 0.2328 | 0.5593 | 0.8049 | 0.2894 | GCC (1.24×) |
| NGINX hash | 5.0877 | 9.9915 | 9.7698 | 10.4229 | Clang (1.92×) |
| NGINX escape | 5.6672 | 17.0937 | 13.1374 | 15.2725 | Clang (2.32×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 0 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9589 → 6.9592 | 0.0% | 16,623.8 → 16,622.7 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 5.9354 → 5.9053 | -0.5% | 14,169.9 → 14,084.2 | -0.6% | 43,256.0 → 42,886.0 | -0.9% |
| Histogram | 8.5757 → 8.5711 | -0.1% | 20,494.1 → 20,492.2 | 0.0% | 67,197.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2320 → 0.2317 | -0.1% | 554.2 → 553.7 | -0.1% | 2,071.0 → 2,071.0 | 0.0% |
| Q8 dot | 0.2297 → 0.2302 | +0.2% | 548.9 → 550.0 | +0.2% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#q8-early-loads-and-sad-layout) · [Earlier dense lookup and short vector tails](../linear/summary.md)

The starting compiler was built from `513a923` on main. The optimized compiler was built from `d815bc9`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

The [first four-way run](initial.json) at `e54f537` improved Q8 at 20 blocks but left [four and seven blocks](initial-q8.csv) close to the starting times. The Pi reran all 15 workloads, the paired comparison and every Q8 probe at `d815bc9` after merging the Apple changes through `4fa42b2`. Both versions produced identical native and C workers. The supplementary tables retain the original trials for those two workers. The sustained tables use only the final run.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,626.65 → 16,616.79 | 41,375.07 → 41,375.07 | 32.07 → 32.06 | 0.25 → 0.25 |
| Lookup | 14,464.57 → 14,466.83 | 43,256.07 → 42,886.07 | 26.47 → 23.46 | 0.23 → 0.79 |
| Histogram | 20,484.06 → 20,497.65 | 67,197.09 → 67,197.08 | 1.46 → 1.70 | 0.38 → 0.48 |
| Block SAD | 554.02 → 553.53 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.02 |
| Q8 dot | 542.44 → 552.52 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.02 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 14,673.48 → 14,470.37 | 43,256.01 → 42,886.01 | 34.17 → 30.01 | 0.32 → 0.32 |
| Histogram | 20,506.22 → 20,504.96 | 67,197.01 → 67,197.01 | 1.66 → 1.63 | 0.47 → 0.45 |
| Block SAD | 555.40 → 554.65 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 548.99 → 547.68 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 14,256.32 → 14,267.13 | 16.44 → 19.30 | 0.29 → 0.37 |
| 1 | 14,541.56 → 14,474.06 | 26.77 → 30.44 | 0.38 → 0.30 |
| 2 | 14,506.12 → 14,160.50 | 28.87 → 16.67 | 0.24 → 0.24 |
| 3 | 14,285.27 → 14,197.10 | 19.86 → 18.28 | 0.28 → 0.27 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../linear/control.json) by SHA-256.

| Input | Earlier `19a13c8` | Push `513a923` | Tuned `d815bc9` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 15,804.13 | 14,484.01 | 14,521.14 | -8.12% | +0.26% | 43,256 → 42,886 |
| Lookup, 800 slots occupied | 16,955.57 | 15,380.58 | 15,313.69 | -9.68% | -0.43% | 45,910 → 45,484 |
| Lookup, 832 slots occupied | 18,805.55 | 16,706.44 | 16,745.32 | -10.96% | +0.23% | 50,096 → 49,556 |
| Lookup, 864 slots occupied | 23,764.80 | 20,704.28 | 20,480.24 | -13.82% | -1.08% | 62,936 → 62,028 |
| Lookup, 896 slots occupied | 30,338.38 | 25,427.58 | 25,420.55 | -16.21% | -0.03% | 79,728 → 78,360 |
| Lookup, 928 slots occupied | 46,273.09 | 37,691.48 | 37,181.74 | -19.65% | -1.35% | 122,776 → 120,262 |
| Lookup, 960 slots occupied | 54,858.40 | 44,357.37 | 43,421.86 | -20.85% | -2.11% | 144,302 → 141,741 |
| Lookup, 992 slots occupied | 102,899.52 | 79,846.53 | 78,583.27 | -23.63% | -1.58% | 271,534 → 267,019 |
| Two-bin histogram | 4,277.10 | 4,269.71 | 2,232.67 | -47.80% | -47.71% | 11,553 → 7,441 |
| Four-bin histogram | 4,275.30 | 4,268.91 | 4,273.38 | -0.04% | +0.10% | 11,553 → 11,557 |
| Eight-bin histogram | 27,664.30 | 8,375.60 | 8,363.91 | -69.77% | -0.14% | 19,786 → 19,786 |
| SAD, 2 blocks | 43.81 | 42.75 | 42.93 | -2.01% | +0.43% | 122 → 122 |
| SAD, 3 blocks | 63.24 | 59.91 | 60.25 | -4.73% | +0.57% | 179 → 173 |
| SAD, 4 blocks | 76.64 | 75.66 | 76.61 | -0.04% | +1.25% | 222 → 222 |
| SAD, 6 blocks | 122.62 | 122.50 | 122.52 | -0.08% | +0.02% | 340 → 340 |
| SAD, 7 blocks | 144.51 | 144.72 | 144.64 | +0.09% | -0.06% | 398 → 398 |
| SAD, 13 blocks | 243.38 | 243.24 | 243.43 | +0.02% | +0.08% | 754 → 754 |
| SAD, 17 blocks | 309.45 | 309.45 | 309.78 | +0.11% | +0.11% | 1,078 → 1,078 |
| SAD, 18 blocks | 328.87 | 329.25 | 328.96 | +0.03% | -0.09% | 1,136 → 1,136 |
| SAD, 24 blocks | 415.31 | 418.36 | 415.28 | -0.01% | -0.74% | 1,545 → 1,545 |
| SAD, 29 blocks | 517.78 | 517.52 | 518.05 | +0.05% | +0.10% | 1,812 → 1,812 |
| SAD, 32 blocks | 555.49 | 555.17 | 554.04 | -0.26% | -0.20% | 2,071 → 2,071 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 43.84 | 42.71 | 42.88 | -2.19% | +0.40% |
| 2 | 1 | 43.84 | 42.74 | 42.91 | -2.12% | +0.42% |
| 2 | 2 | 43.85 | 42.69 | 42.91 | -2.15% | +0.52% |
| 2 | 3 | 43.86 | 42.71 | 42.93 | -2.12% | +0.50% |
| 3 | 0 | 63.25 | 60.72 | 60.21 | -4.81% | -0.85% |
| 3 | 1 | 63.19 | 59.93 | 60.21 | -4.71% | +0.48% |
| 3 | 2 | 63.21 | 59.89 | 60.23 | -4.73% | +0.55% |
| 3 | 3 | 63.35 | 59.89 | 60.23 | -4.93% | +0.58% |
| 4 | 0 | 76.69 | 75.84 | 76.54 | -0.19% | +0.92% |
| 4 | 1 | 76.57 | 75.65 | 76.60 | +0.04% | +1.25% |
| 4 | 2 | 76.51 | 75.73 | 76.53 | +0.03% | +1.06% |
| 4 | 3 | 76.58 | 75.64 | 76.55 | -0.04% | +1.20% |
| 17 | 0 | 309.48 | 309.70 | 309.92 | +0.14% | +0.07% |
| 17 | 1 | 310.01 | 309.59 | 309.59 | -0.14% | +0.00% |
| 17 | 2 | 308.83 | 308.72 | 309.63 | +0.26% | +0.30% |
| 17 | 3 | 309.20 | 308.49 | 309.73 | +0.17% | +0.40% |
| 24 | 0 | 416.01 | 419.22 | 415.29 | -0.17% | -0.94% |
| 24 | 1 | 415.56 | 420.45 | 415.15 | -0.10% | -1.26% |
| 24 | 2 | 414.76 | 417.22 | 414.74 | -0.01% | -0.60% |
| 24 | 3 | 415.51 | 417.18 | 415.12 | -0.09% | -0.49% |
| 32 | 0 | 555.33 | 554.79 | 554.82 | -0.09% | +0.00% |
| 32 | 1 | 555.86 | 555.34 | 554.91 | -0.17% | -0.08% |
| 32 | 2 | 553.57 | 554.58 | 553.35 | -0.04% | -0.22% |
| 32 | 3 | 553.52 | 554.67 | 554.23 | +0.13% | -0.08% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`19a13c8`), the push (`513a923`) and the grouped loop (`d815bc9`), in that order. The first two binary hashes match the [previous comparison](../linear/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 15,747.15 → 14,269.72 → 14,226.01 | 20.72 → 16.11 → 17.43 | 0.39 → 0.34 → 0.35 |
| 1 | 15,845.62 → 14,393.81 → 14,379.22 | 24.58 → 21.92 → 23.90 | 0.37 → 0.28 → 0.31 |
| 2 | 15,687.33 → 14,259.33 → 14,154.24 | 19.75 → 16.30 → 16.36 | 0.27 → 0.29 → 0.23 |
| 3 | 15,623.46 → 14,278.49 → 14,090.16 | 17.48 → 18.12 → 14.07 | 0.24 → 0.27 → 0.25 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 14,712.02 → 14,573.90 | 30.89 → 35.05 | 0.61 → 0.23 |
| 800 | 15,332.93 → 14,869.99 | 24.87 → 14.59 | 0.52 → 0.28 |
| 832 | 17,139.71 → 16,863.79 | 49.60 → 35.56 | 0.52 → 0.62 |
| 864 | 20,986.57 → 20,557.20 | 46.84 → 32.03 | 0.47 → 0.82 |
| 896 | 25,839.63 → 24,902.90 | 53.25 → 25.04 | 0.49 → 0.52 |
| 928 | 38,752.68 → 37,920.11 | 96.98 → 71.41 | 0.90 → 0.87 |
| 960 | 44,801.61 → 44,382.92 | 85.75 → 109.55 | 0.76 → 1.57 |
| 992 | 80,242.13 → 79,044.31 | 75.42 → 79.31 | 3.83 → 1.57 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,479 | 20,495 |
| 128 | 20,435 | 20,332 |
| 64 | 20,853 | 20,801 |
| 32 | 21,821 | 21,820 |
| 16 | 23,065 | 23,377 |
| 8 | 8,357 | 8,371 |
| 4 | 4,275 | 4,267 |
| 2 | 4,279 | 2,233 |
| 1 | 2,035 | 2,042 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|
| 31 | 294 → 294 (+0.0%) | 319 → 319 (+0.0%) | 356 → 357 (+0.0%) | 456 → 456 (-0.1%) | 740 → 739 (-0.2%) |
| 32 | 240 → 241 (+0.2%) | 182 → 182 (+0.0%) | 138 → 138 (+0.0%) | 138 → 110 (-20.3%) | 131 → 131 (+0.0%) |
| 64 | 395 → 395 (+0.0%) | 247 → 248 (+0.4%) | 169 → 170 (+1.0%) | 168 → 130 (-23.0%) | 147 → 147 (+0.0%) |
| 96 | 552 → 552 (+0.0%) | 310 → 311 (+0.5%) | 199 → 203 (+2.1%) | 199 → 149 (-25.3%) | 162 → 162 (+0.0%) |
| 127 | 762 → 762 (+0.0%) | 544 → 544 (+0.1%) | 468 → 470 (+0.5%) | 581 → 531 (-8.6%) | 818 → 819 (+0.2%) |
| 128 | 719 → 719 (+0.0%) | 375 → 375 (-0.1%) | 232 → 234 (+0.9%) | 231 → 159 (-31.3%) | 177 → 177 (+0.0%) |
| 191 | 1,086 → 1,087 (+0.1%) | 674 → 673 (-0.2%) | 533 → 535 (+0.3%) | 648 → 569 (-12.2%) | 849 → 852 (+0.4%) |
| 256 | 1,352 → 1,353 (+0.0%) | 633 → 654 (+3.4%) | 362 → 364 (+0.6%) | 362 → 225 (-37.8%) | 236 → 236 (+0.0%) |
| 384 | 1,967 → 1,967 (+0.0%) | 891 → 894 (+0.4%) | 492 → 493 (+0.2%) | 491 → 294 (-40.2%) | 295 → 295 (+0.0%) |
| 511 | 2,627 → 2,629 (+0.1%) | 1,318 → 1,317 (-0.1%) | 855 → 856 (+0.0%) | 970 → 729 (-24.8%) | 1,000 → 999 (-0.2%) |
| 512 | 2,588 → 2,587 (+0.0%) | 1,152 → 1,148 (-0.4%) | 621 → 623 (+0.3%) | 621 → 360 (-42.0%) | 354 → 354 (+0.0%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.4 | 24.7 | +1.3% |
| Block SAD | 2 | 42.7 | 42.9 | +0.5% |
| Block SAD | 3 | 59.9 | 60.3 | +0.6% |
| Block SAD | 4 | 75.9 | 76.6 | +1.0% |
| Block SAD | 5 | 100.9 | 100.6 | -0.3% |
| Block SAD | 6 | 122.6 | 122.7 | +0.1% |
| Block SAD | 7 | 144.8 | 144.5 | -0.2% |
| Block SAD | 8 | 144.4 | 143.7 | -0.5% |
| Block SAD | 9 | 169.1 | 169.2 | 0.0% |
| Block SAD | 10 | 190.6 | 190.9 | +0.2% |
| Block SAD | 11 | 214.2 | 213.7 | -0.2% |
| Block SAD | 12 | 218.2 | 218.8 | +0.3% |
| Block SAD | 13 | 243.3 | 243.6 | +0.1% |
| Block SAD | 14 | 265.3 | 265.7 | +0.1% |
| Block SAD | 15 | 286.7 | 287.7 | +0.3% |
| Block SAD | 16 | 280.8 | 279.7 | -0.4% |
| Block SAD | 17 | 309.3 | 309.6 | +0.1% |
| Block SAD | 18 | 329.8 | 327.9 | -0.6% |
| Block SAD | 19 | 350.2 | 350.0 | 0.0% |
| Block SAD | 20 | 354.9 | 354.6 | -0.1% |
| Block SAD | 21 | 380.2 | 379.9 | -0.1% |
| Block SAD | 22 | 403.7 | 401.8 | -0.5% |
| Block SAD | 23 | 423.4 | 424.8 | +0.3% |
| Block SAD | 24 | 418.0 | 414.3 | -0.9% |
| Block SAD | 25 | 446.6 | 447.1 | +0.1% |
| Block SAD | 26 | 470.6 | 467.6 | -0.6% |
| Block SAD | 27 | 491.4 | 491.8 | +0.1% |
| Block SAD | 28 | 494.1 | 492.8 | -0.3% |
| Block SAD | 29 | 517.7 | 516.5 | -0.2% |
| Block SAD | 30 | 540.2 | 541.9 | +0.3% |
| Block SAD | 31 | 561.5 | 562.8 | +0.2% |
| Block SAD | 32 | 555.6 | 553.4 | -0.4% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 13.0 | 11.0 | -15.4% |
| Q8 dot | 4 | 13.3 | 12.0 | -10.0% |
| Q8 dot | 5 | 18.0 | 16.0 | -11.1% |
| Q8 dot | 6 | 18.1 | 17.5 | -3.3% |
| Q8 dot | 7 | 20.4 | 19.0 | -6.8% |
| Q8 dot | 8 | 21.2 | 21.3 | 0.0% |
| Q8 dot | 9 | 25.1 | 25.0 | -0.3% |
| Q8 dot | 10 | 26.3 | 26.5 | +0.7% |
| Q8 dot | 11 | 28.4 | 28.3 | -0.4% |
| Q8 dot | 12 | 30.0 | 29.6 | -1.2% |
| Q8 dot | 13 | 34.0 | 32.9 | -3.4% |
| Q8 dot | 14 | 35.6 | 34.8 | -2.2% |
| Q8 dot | 15 | 37.5 | 36.9 | -1.6% |
| Q8 dot | 16 | 38.1 | 38.1 | -0.1% |
| Q8 dot | 17 | 41.1 | 41.2 | +0.1% |
| Q8 dot | 18 | 43.5 | 43.4 | -0.3% |
| Q8 dot | 19 | 45.5 | 46.0 | +1.1% |
| Q8 dot | 20 | 46.5 | 46.0 | -1.2% |
| Q8 dot | 21 | 49.2 | 49.3 | +0.2% |
| Q8 dot | 22 | 51.1 | 51.1 | -0.1% |
| Q8 dot | 23 | 53.0 | 53.5 | +1.0% |
| Q8 dot | 24 | 54.3 | 54.5 | +0.5% |
| Q8 dot | 25 | 57.9 | 57.9 | +0.1% |
| Q8 dot | 26 | 59.3 | 59.3 | +0.1% |
| Q8 dot | 27 | 61.1 | 61.1 | -0.1% |
| Q8 dot | 28 | 62.1 | 62.3 | +0.4% |
| Q8 dot | 29 | 64.8 | 65.0 | +0.4% |
| Q8 dot | 30 | 67.1 | 67.1 | 0.0% |
| Q8 dot | 31 | 69.3 | 69.5 | +0.3% |
| Q8 dot | 32 | 72.0 | 72.0 | 0.0% |
| Q8 dot | 33 | 75.9 | 75.0 | -1.1% |
| Q8 dot | 47 | 104.3 | 104.6 | +0.2% |
| Q8 dot | 63 | 134.8 | 135.0 | +0.1% |
| Q8 dot | 64 | 137.4 | 137.4 | 0.0% |
| Q8 dot | 128 | 267.7 | 268.2 | +0.2% |
| Q8 dot | 255 | 543.3 | 540.4 | -0.5% |
| Q8 dot | 256 | 547.4 | 548.6 | +0.2% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../linear/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `19a13c8` and the starting worker from `513a923`. Their SHA-256 hashes match the [previous comparison](../linear/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.02 | 8.02 | 8.02 | +0.08% | -0.01% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | +0.00% | -0.00% |
| Q8 dot | 3 | 13.00 | 13.01 | 11.00 | -15.38% | -15.39% |
| Q8 dot | 4 | 13.00 | 13.23 | 12.00 | -7.70% | -9.27% |
| Q8 dot | 5 | 18.01 | 18.01 | 16.01 | -11.11% | -11.11% |
| Q8 dot | 6 | 18.10 | 18.09 | 17.50 | -3.31% | -3.28% |
| Q8 dot | 7 | 20.09 | 20.34 | 19.01 | -5.37% | -6.52% |
| Q8 dot | 8 | 21.25 | 21.25 | 21.21 | -0.20% | -0.20% |
| Q8 dot | 13 | 34.07 | 33.76 | 32.82 | -3.66% | -2.78% |
| Q8 dot | 14 | 35.58 | 35.55 | 34.75 | -2.34% | -2.26% |
| Q8 dot | 15 | 37.82 | 37.47 | 36.88 | -2.48% | -1.59% |
| Q8 dot | 16 | 38.12 | 38.15 | 38.13 | +0.01% | -0.07% |
| Q8 dot | 17 | 41.17 | 41.17 | 41.14 | -0.07% | -0.06% |
| Q8 dot | 20 | 45.92 | 46.56 | 46.03 | +0.24% | -1.15% |
| Q8 dot | 21 | 49.27 | 49.23 | 49.29 | +0.05% | +0.12% |
| Q8 dot | 22 | 51.07 | 51.12 | 51.05 | -0.04% | -0.14% |
| Q8 dot | 23 | 53.26 | 52.99 | 53.48 | +0.42% | +0.92% |
| Q8 dot | 24 | 54.48 | 54.23 | 54.50 | +0.05% | +0.49% |
| Q8 dot | 25 | 58.46 | 57.84 | 57.92 | -0.92% | +0.14% |
| Q8 dot | 26 | 60.13 | 59.29 | 59.37 | -1.25% | +0.14% |
| Q8 dot | 27 | 61.56 | 61.11 | 61.07 | -0.80% | -0.06% |
| Q8 dot | 28 | 62.27 | 62.06 | 62.37 | +0.17% | +0.51% |
| Q8 dot | 29 | 65.36 | 64.76 | 64.99 | -0.56% | +0.36% |
| Q8 dot | 30 | 67.37 | 67.04 | 67.09 | -0.41% | +0.07% |
| Q8 dot | 31 | 69.53 | 69.28 | 69.55 | +0.03% | +0.38% |
| Q8 dot | 32 | 71.99 | 72.00 | 72.00 | +0.01% | +0.01% |
| Q8 dot | 33 | 75.04 | 75.85 | 75.19 | +0.19% | -0.88% |
| Q8 dot | 256 | 548.28 | 548.97 | 548.80 | +0.09% | -0.03% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 3 | 0 | 13.01 | 13.01 | 11.01 | -15.36% | -15.36% |
| 3 | 1 | 13.00 | 13.01 | 11.00 | -15.38% | -15.39% |
| 3 | 2 | 13.00 | 13.01 | 11.00 | -15.38% | -15.39% |
| 3 | 3 | 13.00 | 13.01 | 11.00 | -15.38% | -15.40% |
| 4 | 0 | 13.01 | 13.29 | 12.00 | -7.70% | -9.66% |
| 4 | 1 | 13.00 | 13.16 | 12.00 | -7.70% | -8.80% |
| 4 | 2 | 13.00 | 13.39 | 12.00 | -7.69% | -10.35% |
| 4 | 3 | 13.00 | 13.15 | 12.00 | -7.70% | -8.70% |
| 6 | 0 | 18.09 | 18.10 | 17.50 | -3.29% | -3.33% |
| 6 | 1 | 18.10 | 18.11 | 17.50 | -3.29% | -3.32% |
| 6 | 2 | 18.10 | 18.09 | 17.49 | -3.37% | -3.34% |
| 6 | 3 | 18.09 | 18.09 | 17.50 | -3.30% | -3.30% |
| 7 | 0 | 20.09 | 20.22 | 19.01 | -5.34% | -5.98% |
| 7 | 1 | 20.09 | 20.31 | 19.01 | -5.37% | -6.40% |
| 7 | 2 | 20.09 | 20.20 | 19.01 | -5.38% | -5.90% |
| 7 | 3 | 20.08 | 20.45 | 19.01 | -5.36% | -7.07% |
| 15 | 0 | 37.79 | 37.48 | 36.89 | -2.38% | -1.57% |
| 15 | 1 | 37.81 | 37.50 | 36.89 | -2.44% | -1.64% |
| 15 | 2 | 37.80 | 37.46 | 36.89 | -2.40% | -1.51% |
| 15 | 3 | 37.81 | 37.47 | 36.89 | -2.44% | -1.55% |
| 20 | 0 | 45.90 | 46.55 | 46.01 | +0.25% | -1.15% |
| 20 | 1 | 45.89 | 46.54 | 45.99 | +0.22% | -1.19% |
| 20 | 2 | 45.89 | 46.56 | 45.97 | +0.18% | -1.25% |
| 20 | 3 | 45.94 | 46.57 | 46.01 | +0.16% | -1.21% |
| 21 | 0 | 49.22 | 49.26 | 49.28 | +0.12% | +0.05% |
| 21 | 1 | 49.25 | 49.20 | 49.27 | +0.04% | +0.15% |
| 21 | 2 | 49.28 | 49.20 | 49.26 | -0.03% | +0.13% |
| 21 | 3 | 49.25 | 49.20 | 49.23 | -0.03% | +0.08% |
| 22 | 0 | 51.09 | 51.09 | 51.07 | -0.03% | -0.04% |
| 22 | 1 | 51.07 | 51.08 | 51.03 | -0.08% | -0.11% |
| 22 | 2 | 53.58 | 51.10 | 51.05 | -4.72% | -0.09% |
| 22 | 3 | 51.08 | 51.07 | 51.05 | -0.05% | -0.04% |
| 23 | 0 | 53.27 | 52.99 | 53.46 | +0.35% | +0.88% |
| 23 | 1 | 53.25 | 53.01 | 53.45 | +0.37% | +0.82% |
| 23 | 2 | 53.24 | 52.99 | 53.45 | +0.40% | +0.88% |
| 23 | 3 | 53.25 | 52.96 | 53.43 | +0.33% | +0.88% |
| 24 | 0 | 54.50 | 54.24 | 54.49 | -0.02% | +0.47% |
| 24 | 1 | 54.51 | 54.25 | 54.46 | -0.09% | +0.39% |
| 24 | 2 | 54.47 | 54.22 | 54.47 | -0.01% | +0.45% |
| 24 | 3 | 54.46 | 54.22 | 54.42 | -0.07% | +0.37% |
| 25 | 0 | 58.61 | 57.86 | 57.92 | -1.18% | +0.10% |
| 25 | 1 | 58.43 | 57.83 | 57.92 | -0.86% | +0.17% |
| 25 | 2 | 58.51 | 57.83 | 57.93 | -0.99% | +0.18% |
| 25 | 3 | 58.41 | 57.83 | 57.91 | -0.85% | +0.14% |
| 26 | 0 | 60.17 | 59.29 | 59.37 | -1.34% | +0.13% |
| 26 | 1 | 60.13 | 59.32 | 59.39 | -1.25% | +0.11% |
| 26 | 2 | 60.14 | 59.23 | 59.33 | -1.34% | +0.17% |
| 26 | 3 | 60.11 | 59.27 | 59.35 | -1.26% | +0.13% |
| 27 | 0 | 61.56 | 61.09 | 61.09 | -0.76% | +0.00% |
| 27 | 1 | 61.55 | 61.10 | 61.03 | -0.84% | -0.12% |
| 27 | 2 | 61.55 | 61.08 | 61.07 | -0.78% | -0.02% |
| 27 | 3 | 61.55 | 61.09 | 61.04 | -0.84% | -0.08% |

## Q8 repeat at 4, 7 and 20 blocks

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 0 | 13.00 | 13.31 | 12.01 | -7.66% | -9.78% |
| 4 | 1 | 13.00 | 13.34 | 12.00 | -7.69% | -10.03% |
| 4 | 2 | 13.00 | 13.21 | 12.00 | -7.70% | -9.15% |
| 4 | 3 | 13.00 | 13.19 | 12.00 | -7.69% | -9.02% |
| 7 | 0 | 20.09 | 20.30 | 19.01 | -5.38% | -6.37% |
| 7 | 1 | 20.09 | 20.43 | 19.01 | -5.39% | -6.97% |
| 7 | 2 | 20.09 | 20.33 | 19.01 | -5.37% | -6.51% |
| 7 | 3 | 20.09 | 20.29 | 19.01 | -5.37% | -6.32% |
| 20 | 0 | 45.90 | 46.58 | 46.00 | +0.22% | -1.24% |
| 20 | 1 | 45.87 | 46.55 | 46.03 | +0.34% | -1.12% |
| 20 | 2 | 45.87 | 46.56 | 45.98 | +0.23% | -1.24% |
| 20 | 3 | 45.89 | 46.57 | 46.02 | +0.27% | -1.20% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 24.5 | -14.0% |
| Block SAD | 3 | `7744d4a` | 75.0 | 60.2 | -19.7% |
| Block SAD | 4 | `6af77b5` | 79.3 | 76.5 | -3.4% |
| Block SAD | 8 | `7744d4a` | 146.7 | 143.6 | -2.1% |
| Block SAD | 16 | `6af77b5` | 281.6 | 279.8 | -0.7% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.3% |
| Q8 dot | 3 | `6af77b5` | 13.6 | 11.0 | -18.8% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 12.0 | -21.0% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.2 | -20.4% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 36.9 | -11.8% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.0% |
| Q8 dot | 17 | `7744d4a` | 44.8 | 41.1 | -8.1% |
| Q8 dot | 33 | `7744d4a` | 77.3 | 75.1 | -2.8% |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T20:59:31Z to 2027-01-01T21:07:21Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 54.0 to 67.8 °C. Of 94 readings, 0 had nonzero throttle flags.
