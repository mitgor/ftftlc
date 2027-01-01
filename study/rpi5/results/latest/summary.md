# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.87×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.57× against FTLC, 2.12× against Clang, 2.32× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4911 | 13.8293 | 19.7804 | 19.7615 | FTLC (1.46×) |
| Histogram | 8.6248 | 11.6744 | 11.0933 | 11.4509 | Clang (1.29×) |
| FIR | 7.1814 | 31.8519 | 14.7566 | 34.3608 | Clang (2.05×) |
| Heapsort | 22.6095 | 28.5854 | 31.8945 | 56.7344 | FTLC (1.26×) |
| Gzip | 160.3240 | 352.1052 | 350.4401 | 359.5867 | Clang (2.19×) |
| Composite | 1.6290 | 10.5763 | 4.5185 | 11.0463 | Clang (2.77×) |
| JSON scan | 9.9719 | 31.8585 | 33.6159 | 30.4203 | GCC (3.05×) |
| Varints | 6.9793 | 11.9685 | 11.6992 | 12.8465 | Clang (1.68×) |
| Lookup | 5.9557 | 10.8819 | 11.2399 | 11.9005 | FTLC (1.83×) |
| Fluid | 46.3782 | 76.6447 | 66.6974 | 65.4703 | GCC (1.41×) |
| Q8 dot | 0.2298 | 2.1188 | 0.4125 | 0.3337 | GCC (1.45×) |
| Sobel | 2.8379 | 11.0946 | 11.1141 | 10.3543 | GCC (3.65×) |
| Block SAD | 0.2329 | 0.5599 | 0.8048 | 0.2898 | GCC (1.24×) |
| NGINX hash | 4.9694 | 9.9837 | 9.7800 | 10.4207 | Clang (1.97×) |
| NGINX escape | 5.6703 | 17.2242 | 13.0649 | 15.3500 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9697 → 6.9638 | -0.1% | 16,632.2 → 16,637.4 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 6.5297 → 5.9743 | -8.5% | 15,576.9 → 14,265.6 | -8.4% | 51,028.0 → 43,256.0 | -15.2% |
| Histogram | 8.5771 → 8.5758 | 0.0% | 20,506.7 → 20,483.0 | -0.1% | 67,197.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2321 → 0.2319 | -0.1% | 554.4 → 554.2 | 0.0% | 2,071.0 → 2,071.0 | 0.0% |
| Q8 dot | 0.2293 → 0.2295 | +0.1% | 547.4 → 548.7 | +0.2% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#dense-lookup-and-short-vector-tails) · [Earlier four-bin histograms and short Q8](../quartets/summary.md)

The starting compiler was built from `19a13c8` on main. The optimized compiler was built from `fd882e2`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

The [first four-way run](initial.json) at `be82f5f` preceded a Q8 scheduling change prompted by [extra cycles at 21–23 blocks](initial-q8.csv). The Pi reran all 15 workloads, the paired comparison and every Q8 probe at `fd882e2` after merging the Apple changes through `cb065b1`. The two builds produced byte-identical native and C workers. The supplementary tables retain their original trials and add checks at 18, 24 and 29 SAD blocks. The sustained tables use only the final run.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,614.64 → 16,621.69 | 41,375.07 → 41,375.07 | 32.04 → 32.04 | 0.19 → 0.20 |
| Lookup | 15,999.44 → 14,483.31 | 51,028.07 → 43,256.07 | 29.72 → 28.13 | 0.47 → 0.25 |
| Histogram | 20,576.42 → 20,482.45 | 67,197.08 → 67,197.08 | 1.66 → 1.68 | 0.85 → 0.42 |
| Block SAD | 553.23 → 557.30 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.02 |
| Q8 dot | 557.01 → 541.27 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.02 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 15,988.80 → 14,515.26 | 51,028.01 → 43,256.01 | 29.62 → 25.99 | 0.44 → 0.41 |
| Histogram | 20,545.07 → 20,522.24 | 67,197.01 → 67,197.01 | 1.69 → 1.62 | 0.48 → 0.50 |
| Block SAD | 554.47 → 555.71 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 549.25 → 549.49 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 16,055.17 → 14,427.49 | 31.75 → 21.86 | 0.48 → 0.36 |
| 1 | 16,060.09 → 14,608.58 | 28.51 → 28.77 | 0.48 → 0.33 |
| 2 | 15,760.94 → 14,410.32 | 23.34 → 23.78 | 0.32 → 0.24 |
| 3 | 15,627.02 → 14,372.63 | 17.80 → 21.60 | 0.23 → 0.28 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../quartets/control.json) by SHA-256.

| Input | Earlier `b4b19df` | Push `19a13c8` | Tuned `fd882e2` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 15,917.09 | 15,968.92 | 14,583.75 | -8.38% | -8.67% | 51,028 → 43,256 |
| Lookup, 800 slots occupied | 16,986.53 | 17,202.98 | 15,357.25 | -9.59% | -10.73% | 54,846 → 45,910 |
| Lookup, 832 slots occupied | 18,845.47 | 18,625.90 | 16,848.34 | -10.60% | -9.54% | 60,880 → 50,096 |
| Lookup, 864 slots occupied | 23,724.99 | 23,712.22 | 20,932.06 | -11.77% | -11.72% | 79,225 → 62,936 |
| Lookup, 896 slots occupied | 29,966.32 | 30,315.60 | 25,821.93 | -13.83% | -14.82% | 103,088 → 79,728 |
| Lookup, 928 slots occupied | 46,141.32 | 46,458.36 | 37,900.24 | -17.86% | -18.42% | 164,412 → 122,776 |
| Lookup, 960 slots occupied | 54,477.83 | 55,038.14 | 44,083.87 | -19.08% | -19.90% | 195,079 → 144,302 |
| Lookup, 992 slots occupied | 101,997.73 | 102,895.82 | 80,071.63 | -21.50% | -22.18% | 375,229 → 271,534 |
| Four-bin histogram | 25,399.04 | 4,277.79 | 4,278.09 | -83.16% | +0.01% | 11,551 → 11,553 |
| Eight-bin histogram | 27,274.33 | 27,324.12 | 8,373.15 | -69.30% | -69.36% | 69,007 → 19,786 |
| SAD, 2 blocks | 43.72 | 43.84 | 42.72 | -2.30% | -2.56% | 122 → 122 |
| SAD, 3 blocks | 63.10 | 63.29 | 59.93 | -5.01% | -5.30% | 174 → 179 |
| SAD, 4 blocks | 76.66 | 76.59 | 75.73 | -1.22% | -1.12% | 222 → 222 |
| SAD, 6 blocks | 122.55 | 122.63 | 122.50 | -0.04% | -0.11% | 340 → 340 |
| SAD, 7 blocks | 144.63 | 144.57 | 144.75 | +0.08% | +0.12% | 398 → 398 |
| SAD, 13 blocks | 243.44 | 243.53 | 243.45 | +0.00% | -0.04% | 754 → 754 |
| SAD, 17 blocks | 308.62 | 309.87 | 309.43 | +0.26% | -0.14% | 1,078 → 1,078 |
| SAD, 18 blocks | 330.53 | 328.56 | 329.23 | -0.39% | +0.21% | 1,136 → 1,136 |
| SAD, 24 blocks | 419.94 | 415.08 | 419.23 | -0.17% | +1.00% | 1,545 → 1,545 |
| SAD, 29 blocks | 519.07 | 517.50 | 517.23 | -0.35% | -0.05% | 1,812 → 1,812 |
| SAD, 32 blocks | 557.93 | 555.91 | 554.68 | -0.58% | -0.22% | 2,071 → 2,071 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 43.72 | 43.85 | 42.73 | -2.28% | -2.57% |
| 2 | 1 | 43.71 | 43.93 | 42.72 | -2.28% | -2.75% |
| 2 | 2 | 43.71 | 43.82 | 42.74 | -2.23% | -2.47% |
| 2 | 3 | 43.72 | 43.84 | 42.71 | -2.32% | -2.58% |
| 3 | 0 | 63.10 | 63.26 | 59.90 | -5.08% | -5.33% |
| 3 | 1 | 63.06 | 63.22 | 59.92 | -4.99% | -5.23% |
| 3 | 2 | 63.04 | 63.32 | 59.91 | -4.97% | -5.39% |
| 3 | 3 | 63.05 | 63.17 | 59.91 | -4.98% | -5.16% |
| 4 | 0 | 76.62 | 76.53 | 75.79 | -1.08% | -0.97% |
| 4 | 1 | 76.72 | 76.55 | 75.79 | -1.21% | -0.99% |
| 4 | 2 | 76.52 | 76.56 | 75.77 | -0.97% | -1.03% |
| 4 | 3 | 76.60 | 76.59 | 75.70 | -1.18% | -1.16% |
| 17 | 0 | 308.58 | 309.35 | 309.70 | +0.36% | +0.11% |
| 17 | 1 | 308.55 | 309.50 | 309.81 | +0.41% | +0.10% |
| 17 | 2 | 308.36 | 309.69 | 309.23 | +0.28% | -0.15% |
| 17 | 3 | 308.20 | 308.92 | 309.38 | +0.38% | +0.15% |
| 32 | 0 | 556.16 | 554.55 | 555.28 | -0.16% | +0.13% |
| 32 | 1 | 557.69 | 556.13 | 556.46 | -0.22% | +0.06% |
| 32 | 2 | 556.32 | 554.31 | 554.50 | -0.33% | +0.03% |
| 32 | 3 | 555.95 | 553.82 | 555.36 | -0.11% | +0.28% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`b4b19df`), the push (`19a13c8`) and the grouped loop (`fd882e2`), in that order. The first two binary hashes match the [previous comparison](../quartets/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 15,670.41 → 15,606.00 → 14,217.26 | 19.45 → 15.41 → 14.94 | 0.26 → 0.34 → 0.29 |
| 1 | 15,885.05 → 15,738.35 → 14,437.31 | 27.20 → 21.72 → 23.47 | 0.28 → 0.32 → 0.26 |
| 2 | 15,736.44 → 15,612.29 → 14,304.24 | 21.48 → 16.90 → 18.84 | 0.32 → 0.29 → 0.23 |
| 3 | 15,726.65 → 15,589.46 → 14,235.24 | 21.77 → 15.70 → 16.56 | 0.27 → 0.26 → 0.20 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 15,834.53 → 14,327.11 | 24.17 → 22.66 | 0.39 → 0.39 |
| 800 | 16,886.20 → 15,304.71 | 22.72 → 28.98 | 0.65 → 0.37 |
| 832 | 18,971.98 → 16,945.34 | 47.34 → 42.80 | 0.48 → 0.60 |
| 864 | 23,765.78 → 21,039.48 | 46.38 → 49.64 | 0.45 → 0.56 |
| 896 | 30,228.61 → 26,274.84 | 47.37 → 67.53 | 0.88 → 0.89 |
| 928 | 47,140.13 → 38,181.81 | 69.27 → 63.66 | 1.97 → 0.90 |
| 960 | 54,941.19 → 44,557.44 | 54.99 → 71.14 | 2.09 → 1.23 |
| 992 | 103,219.95 → 80,633.90 | 78.70 → 126.39 | 3.56 → 2.29 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,519 | 20,527 |
| 128 | 20,398 | 20,418 |
| 64 | 20,782 | 20,721 |
| 32 | 21,867 | 21,962 |
| 16 | 23,255 | 23,039 |
| 8 | 27,679 | 8,385 |
| 4 | 4,259 | 4,268 |
| 2 | 4,271 | 4,283 |
| 1 | 2,026 | 2,037 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|
| 31 | 293 → 293 (+0.1%) | 319 → 319 (-0.1%) | 356 → 356 (-0.1%) | 455 → 456 (+0.3%) | 743 → 743 (-0.1%) |
| 32 | 240 → 241 (+0.2%) | 332 → 184 (-44.6%) | 137 → 138 (+0.9%) | 136 → 138 (+1.5%) | 131 → 131 (-0.3%) |
| 64 | 395 → 394 (-0.1%) | 577 → 247 (-57.1%) | 168 → 169 (+0.1%) | 168 → 169 (+0.3%) | 147 → 147 (+0.0%) |
| 96 | 552 → 552 (-0.1%) | 823 → 314 (-61.9%) | 201 → 199 (-1.1%) | 200 → 199 (-0.6%) | 162 → 162 (-0.1%) |
| 127 | 764 → 763 (-0.1%) | 1,055 → 545 (-48.3%) | 472 → 467 (-0.9%) | 572 → 579 (+1.2%) | 821 → 821 (+0.1%) |
| 128 | 719 → 718 (-0.1%) | 1,065 → 376 (-64.7%) | 235 → 232 (-1.3%) | 236 → 231 (-1.7%) | 177 → 177 (-0.1%) |
| 191 | 1,087 → 1,087 (+0.1%) | 1,535 → 674 (-56.1%) | 542 → 536 (-1.0%) | 648 → 646 (-0.3%) | 854 → 851 (-0.4%) |
| 256 | 1,355 → 1,352 (-0.2%) | 2,013 → 633 (-68.6%) | 361 → 362 (+0.3%) | 362 → 362 (+0.1%) | 236 → 236 (+0.0%) |
| 384 | 1,968 → 1,968 (+0.0%) | 2,964 → 896 (-69.8%) | 493 → 492 (-0.2%) | 493 → 491 (-0.3%) | 294 → 295 (+0.2%) |
| 511 | 2,633 → 2,627 (-0.2%) | 3,905 → 1,316 (-66.3%) | 862 → 856 (-0.7%) | 972 → 973 (+0.1%) | 1,002 → 996 (-0.6%) |
| 512 | 2,591 → 2,587 (-0.2%) | 3,819 → 1,148 (-69.9%) | 622 → 621 (-0.1%) | 622 → 621 (-0.2%) | 353 → 354 (+0.2%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.2 | 24.2 | +0.1% |
| Block SAD | 2 | 43.9 | 42.7 | -2.7% |
| Block SAD | 3 | 63.1 | 59.9 | -5.1% |
| Block SAD | 4 | 76.7 | 75.7 | -1.3% |
| Block SAD | 5 | 100.6 | 100.9 | +0.3% |
| Block SAD | 6 | 122.8 | 122.6 | -0.1% |
| Block SAD | 7 | 144.6 | 144.8 | +0.1% |
| Block SAD | 8 | 143.6 | 144.1 | +0.4% |
| Block SAD | 9 | 169.3 | 169.4 | 0.0% |
| Block SAD | 10 | 191.2 | 190.6 | -0.3% |
| Block SAD | 11 | 213.4 | 214.0 | +0.3% |
| Block SAD | 12 | 218.8 | 217.9 | -0.4% |
| Block SAD | 13 | 243.1 | 243.2 | 0.0% |
| Block SAD | 14 | 265.7 | 265.3 | -0.2% |
| Block SAD | 15 | 287.3 | 287.2 | 0.0% |
| Block SAD | 16 | 279.7 | 280.3 | +0.2% |
| Block SAD | 17 | 309.8 | 309.0 | -0.3% |
| Block SAD | 18 | 328.1 | 330.0 | +0.6% |
| Block SAD | 19 | 350.3 | 351.0 | +0.2% |
| Block SAD | 20 | 352.8 | 354.2 | +0.4% |
| Block SAD | 21 | 380.1 | 381.4 | +0.3% |
| Block SAD | 22 | 402.7 | 402.3 | -0.1% |
| Block SAD | 23 | 424.4 | 424.1 | -0.1% |
| Block SAD | 24 | 414.5 | 420.5 | +1.4% |
| Block SAD | 25 | 446.2 | 445.3 | -0.2% |
| Block SAD | 26 | 468.7 | 468.3 | -0.1% |
| Block SAD | 27 | 487.9 | 489.3 | +0.3% |
| Block SAD | 28 | 492.7 | 495.0 | +0.5% |
| Block SAD | 29 | 518.1 | 521.1 | +0.6% |
| Block SAD | 30 | 540.0 | 542.4 | +0.4% |
| Block SAD | 31 | 562.4 | 562.6 | 0.0% |
| Block SAD | 32 | 556.5 | 555.1 | -0.2% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 13.0 | 13.0 | 0.0% |
| Q8 dot | 4 | 13.0 | 13.2 | +1.8% |
| Q8 dot | 5 | 18.0 | 18.0 | 0.0% |
| Q8 dot | 6 | 18.1 | 18.1 | 0.0% |
| Q8 dot | 7 | 20.1 | 20.2 | +0.6% |
| Q8 dot | 8 | 21.3 | 21.2 | -0.1% |
| Q8 dot | 9 | 25.2 | 25.0 | -0.7% |
| Q8 dot | 10 | 26.2 | 26.3 | +0.4% |
| Q8 dot | 11 | 28.3 | 28.4 | +0.2% |
| Q8 dot | 12 | 30.0 | 30.0 | -0.1% |
| Q8 dot | 13 | 33.9 | 33.8 | -0.5% |
| Q8 dot | 14 | 35.5 | 35.6 | +0.3% |
| Q8 dot | 15 | 37.8 | 37.5 | -0.9% |
| Q8 dot | 16 | 38.1 | 38.2 | +0.1% |
| Q8 dot | 17 | 41.2 | 41.1 | 0.0% |
| Q8 dot | 18 | 43.5 | 43.6 | +0.1% |
| Q8 dot | 19 | 45.5 | 45.5 | 0.0% |
| Q8 dot | 20 | 45.9 | 46.6 | +1.4% |
| Q8 dot | 21 | 49.2 | 49.2 | 0.0% |
| Q8 dot | 22 | 51.0 | 51.1 | +0.1% |
| Q8 dot | 23 | 53.2 | 53.0 | -0.4% |
| Q8 dot | 24 | 54.5 | 54.2 | -0.5% |
| Q8 dot | 25 | 58.4 | 57.9 | -1.0% |
| Q8 dot | 26 | 60.1 | 59.3 | -1.4% |
| Q8 dot | 27 | 61.5 | 61.2 | -0.6% |
| Q8 dot | 28 | 62.3 | 62.1 | -0.4% |
| Q8 dot | 29 | 65.3 | 64.8 | -0.8% |
| Q8 dot | 30 | 67.4 | 67.0 | -0.5% |
| Q8 dot | 31 | 69.5 | 69.3 | -0.2% |
| Q8 dot | 32 | 72.0 | 72.0 | 0.0% |
| Q8 dot | 33 | 75.1 | 76.1 | +1.4% |
| Q8 dot | 47 | 104.6 | 104.2 | -0.3% |
| Q8 dot | 63 | 134.9 | 135.0 | +0.1% |
| Q8 dot | 64 | 137.3 | 137.2 | -0.1% |
| Q8 dot | 128 | 268.2 | 268.1 | 0.0% |
| Q8 dot | 255 | 540.1 | 541.5 | +0.3% |
| Q8 dot | 256 | 542.2 | 545.1 | +0.5% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../quartets/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `b4b19df` and the starting worker from `19a13c8`. Their SHA-256 hashes match the [previous comparison](../quartets/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.03 | 8.02 | 8.02 | -0.03% | +0.00% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | +0.00% | +0.01% |
| Q8 dot | 3 | 14.00 | 13.00 | 13.01 | -7.13% | +0.01% |
| Q8 dot | 4 | 13.27 | 13.00 | 13.22 | -0.41% | +1.66% |
| Q8 dot | 5 | 18.01 | 18.01 | 18.02 | +0.06% | +0.05% |
| Q8 dot | 6 | 18.10 | 18.10 | 18.10 | -0.00% | -0.03% |
| Q8 dot | 7 | 20.24 | 20.09 | 20.27 | +0.12% | +0.91% |
| Q8 dot | 8 | 21.25 | 21.25 | 21.26 | +0.01% | +0.03% |
| Q8 dot | 13 | 33.97 | 34.09 | 33.75 | -0.64% | -0.98% |
| Q8 dot | 14 | 35.55 | 35.59 | 35.57 | +0.05% | -0.06% |
| Q8 dot | 15 | 37.77 | 37.80 | 37.48 | -0.76% | -0.85% |
| Q8 dot | 16 | 38.14 | 38.13 | 38.15 | +0.03% | +0.06% |
| Q8 dot | 17 | 41.20 | 41.19 | 41.17 | -0.07% | -0.06% |
| Q8 dot | 20 | 45.91 | 45.91 | 46.56 | +1.41% | +1.42% |
| Q8 dot | 21 | 49.32 | 49.23 | 49.25 | -0.13% | +0.05% |
| Q8 dot | 22 | 51.10 | 51.05 | 51.11 | +0.02% | +0.11% |
| Q8 dot | 23 | 53.59 | 53.28 | 53.00 | -1.09% | -0.52% |
| Q8 dot | 24 | 54.47 | 54.51 | 54.24 | -0.41% | -0.49% |
| Q8 dot | 25 | 59.00 | 58.64 | 57.85 | -1.96% | -1.35% |
| Q8 dot | 26 | 59.24 | 60.15 | 59.28 | +0.07% | -1.44% |
| Q8 dot | 27 | 61.04 | 64.12 | 61.09 | +0.09% | -4.72% |
| Q8 dot | 28 | 62.23 | 62.30 | 62.06 | -0.27% | -0.38% |
| Q8 dot | 29 | 64.93 | 65.35 | 64.78 | -0.23% | -0.87% |
| Q8 dot | 30 | 67.00 | 67.36 | 67.07 | +0.12% | -0.43% |
| Q8 dot | 31 | 69.54 | 69.50 | 69.30 | -0.34% | -0.29% |
| Q8 dot | 32 | 72.01 | 72.01 | 72.00 | -0.01% | -0.00% |
| Q8 dot | 33 | 75.49 | 75.63 | 76.09 | +0.79% | +0.61% |
| Q8 dot | 256 | 549.35 | 547.56 | 550.23 | +0.16% | +0.49% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 0 | 13.34 | 13.00 | 13.23 | -0.83% | +1.72% |
| 4 | 1 | 13.16 | 13.01 | 13.09 | -0.48% | +0.68% |
| 4 | 2 | 13.37 | 13.00 | 13.23 | -1.02% | +1.78% |
| 4 | 3 | 13.28 | 13.00 | 13.15 | -0.97% | +1.17% |
| 7 | 0 | 20.17 | 20.09 | 20.17 | +0.03% | +0.41% |
| 7 | 1 | 20.16 | 20.09 | 20.14 | -0.10% | +0.26% |
| 7 | 2 | 20.39 | 20.09 | 20.22 | -0.83% | +0.68% |
| 7 | 3 | 20.18 | 20.08 | 20.29 | +0.56% | +1.03% |
| 15 | 0 | 37.81 | 37.83 | 37.48 | -0.89% | -0.92% |
| 15 | 1 | 37.75 | 37.79 | 37.46 | -0.75% | -0.86% |
| 15 | 2 | 37.75 | 37.82 | 37.49 | -0.69% | -0.87% |
| 15 | 3 | 37.71 | 37.80 | 37.46 | -0.65% | -0.89% |
| 20 | 0 | 45.90 | 45.88 | 46.55 | +1.42% | +1.47% |
| 20 | 1 | 45.89 | 45.87 | 46.56 | +1.48% | +1.51% |
| 20 | 2 | 45.88 | 45.93 | 46.55 | +1.46% | +1.35% |
| 20 | 3 | 45.92 | 45.90 | 46.54 | +1.36% | +1.40% |
| 21 | 0 | 49.32 | 49.25 | 52.53 | +6.49% | +6.66% |
| 21 | 1 | 49.31 | 49.27 | 49.16 | -0.30% | -0.23% |
| 21 | 2 | 49.31 | 49.24 | 49.23 | -0.17% | -0.02% |
| 21 | 3 | 49.31 | 49.26 | 49.18 | -0.26% | -0.16% |
| 22 | 0 | 51.10 | 51.02 | 51.06 | -0.07% | +0.09% |
| 22 | 1 | 51.07 | 51.06 | 51.11 | +0.08% | +0.10% |
| 22 | 2 | 51.13 | 51.09 | 51.10 | -0.06% | +0.02% |
| 22 | 3 | 51.07 | 51.05 | 51.08 | +0.03% | +0.06% |
| 23 | 0 | 53.60 | 53.23 | 53.00 | -1.12% | -0.44% |
| 23 | 1 | 53.62 | 53.33 | 53.01 | -1.12% | -0.60% |
| 23 | 2 | 53.58 | 53.23 | 53.00 | -1.08% | -0.43% |
| 23 | 3 | 53.58 | 53.22 | 52.99 | -1.10% | -0.43% |
| 24 | 0 | 54.45 | 54.50 | 54.25 | -0.36% | -0.46% |
| 24 | 1 | 54.43 | 54.49 | 54.24 | -0.36% | -0.47% |
| 24 | 2 | 54.43 | 54.49 | 54.22 | -0.39% | -0.49% |
| 24 | 3 | 54.42 | 54.48 | 54.23 | -0.36% | -0.46% |
| 25 | 0 | 59.05 | 58.45 | 57.85 | -2.03% | -1.03% |
| 25 | 1 | 59.11 | 58.60 | 57.85 | -2.14% | -1.29% |
| 25 | 2 | 59.02 | 58.47 | 57.84 | -2.00% | -1.07% |
| 25 | 3 | 58.95 | 58.59 | 57.82 | -1.91% | -1.31% |
| 26 | 0 | 59.25 | 60.15 | 59.32 | +0.12% | -1.37% |
| 26 | 1 | 59.26 | 60.14 | 59.27 | +0.01% | -1.45% |
| 26 | 2 | 59.27 | 60.13 | 59.29 | +0.03% | -1.40% |
| 26 | 3 | 59.21 | 60.15 | 59.28 | +0.13% | -1.43% |
| 27 | 0 | 61.03 | 61.54 | 61.09 | +0.11% | -0.73% |
| 27 | 1 | 61.03 | 61.57 | 61.11 | +0.14% | -0.74% |
| 27 | 2 | 61.01 | 61.57 | 61.08 | +0.12% | -0.79% |
| 27 | 3 | 61.03 | 61.54 | 61.09 | +0.10% | -0.72% |
| 29 | 0 | 64.95 | 65.36 | 64.78 | -0.27% | -0.88% |
| 29 | 1 | 64.92 | 65.36 | 64.75 | -0.26% | -0.92% |
| 29 | 2 | 64.90 | 65.35 | 64.75 | -0.23% | -0.90% |
| 29 | 3 | 64.90 | 65.34 | 64.77 | -0.20% | -0.87% |
| 30 | 0 | 67.05 | 67.39 | 66.99 | -0.08% | -0.59% |
| 30 | 1 | 67.01 | 67.39 | 66.98 | -0.04% | -0.62% |
| 30 | 2 | 66.98 | 67.36 | 67.04 | +0.09% | -0.48% |
| 30 | 3 | 67.01 | 67.34 | 66.95 | -0.09% | -0.59% |

## Q8 repeat at 21 and 27 blocks

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 21 | 0 | 49.29 | 49.25 | 49.26 | -0.08% | +0.01% |
| 21 | 1 | 49.28 | 49.24 | 49.23 | -0.10% | -0.02% |
| 21 | 2 | 49.30 | 49.29 | 49.20 | -0.22% | -0.19% |
| 21 | 3 | 49.32 | 49.23 | 49.22 | -0.21% | -0.02% |
| 27 | 0 | 61.01 | 61.55 | 61.11 | +0.15% | -0.73% |
| 27 | 1 | 61.05 | 61.59 | 61.11 | +0.10% | -0.77% |
| 27 | 2 | 61.02 | 61.55 | 61.09 | +0.12% | -0.75% |
| 27 | 3 | 61.04 | 61.55 | 61.09 | +0.09% | -0.74% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 24.3 | -14.5% |
| Block SAD | 3 | `7744d4a` | 75.1 | 59.9 | -20.2% |
| Block SAD | 4 | `6af77b5` | 82.6 | 75.8 | -8.2% |
| Block SAD | 8 | `7744d4a` | 146.5 | 144.1 | -1.6% |
| Block SAD | 16 | `6af77b5` | 282.3 | 279.5 | -1.0% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.9% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.2% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 13.0 | -1.9% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.2 | -13.3% |
| Q8 dot | 8 | `6af77b5` | 26.8 | 21.3 | -20.6% |
| Q8 dot | 15 | `6af77b5` | 41.6 | 37.5 | -9.9% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.2 | -1.9% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 41.2 | -7.7% |
| Q8 dot | 33 | `7744d4a` | 77.5 | 75.8 | -2.2% |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T17:17:49Z to 2027-01-01T17:25:53Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 56.2 to 68.3 °C. Of 97 readings, 0 had nonzero throttle flags.
