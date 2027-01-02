# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.89×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.47× against FTLC, 2.14× against Clang, 2.33× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.5072 | 14.6241 | 19.8458 | 19.7992 | FTLC (1.54×) |
| Histogram | 8.6396 | 11.7125 | 11.1334 | 11.4788 | Clang (1.29×) |
| FIR | 7.2076 | 31.8347 | 14.7949 | 34.4550 | Clang (2.05×) |
| Heapsort | 22.4230 | 31.0258 | 31.9628 | 57.1953 | FTLC (1.38×) |
| Gzip | 180.3486 | 347.3372 | 352.2037 | 361.5542 | FTLC (1.93×) |
| Composite | 1.6434 | 10.5967 | 4.5419 | 11.0761 | Clang (2.76×) |
| JSON scan | 9.9924 | 31.4629 | 33.6984 | 30.4880 | GCC (3.05×) |
| Varints | 6.9935 | 11.9971 | 11.7261 | 12.8634 | Clang (1.68×) |
| Lookup | 5.1269 | 10.6993 | 11.3305 | 12.0795 | FTLC (2.09×) |
| Fluid | 46.4073 | 77.2754 | 66.9028 | 65.6684 | GCC (1.42×) |
| Q8 dot | 0.2301 | 1.0346 | 0.4134 | 0.3338 | GCC (1.45×) |
| Sobel | 2.7331 | 12.4642 | 11.1248 | 10.3864 | GCC (3.80×) |
| Block SAD | 0.2336 | 0.5663 | 0.8087 | 0.2907 | GCC (1.24×) |
| NGINX hash | 5.0138 | 9.9512 | 9.8100 | 10.4377 | Clang (1.96×) |
| NGINX escape | 5.6761 | 15.3706 | 13.1029 | 15.3536 | Clang (2.31×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 0 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9767 → 6.9790 | 0.0% | 16,644.8 → 16,640.9 | 0.0% | 41,371.0 → 41,371.0 | 0.0% |
| Lookup | 5.1537 → 5.0729 | -1.6% | 12,307.3 → 12,100.5 | -1.7% | 41,949.0 → 40,729.0 | -2.9% |
| Histogram | 8.6077 → 8.6002 | -0.1% | 20,536.8 → 20,526.9 | 0.0% | 67,198.0 → 67,198.0 | 0.0% |
| Block SAD | 0.2329 → 0.2330 | 0.0% | 555.9 → 556.2 | +0.1% | 2,068.0 → 2,068.0 | 0.0% |
| Q8 dot | 0.2308 → 0.2307 | 0.0% | 550.8 → 550.8 | 0.0% | 1,597.0 → 1,597.0 | 0.0% |

[Code generation and safeguards](../../README.md#four-bin-counts-and-short-reductions) · [Previous longer probes and short vector tails](../exits/summary.md)

The starting compiler was built from `b7dc178` on main. The optimized compiler was built from `8898153`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

The [first run](initial.json) at `c237f01` included [board readings](initial-thermal.csv), a [control](initial-control.json) and [three-way checks](initial-regressions.csv). Its [Q8 results](initial-q8.csv) showed extra cycles at one through seven blocks. After revising the Q8 exit, the Pi reran all 15 workloads and the counter trials at `8898153`. The native and C workers were byte-identical across the two runs. The tables use the final run.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,632.41 → 16,628.23 | 41,371.06 → 41,371.06 | 32.07 → 32.03 | 0.26 → 0.19 |
| Lookup | 12,841.28 → 12,708.66 | 41,949.05 → 40,729.05 | 44.01 → 46.07 | 0.34 → 0.31 |
| Histogram | 20,439.87 → 20,522.26 | 67,198.07 → 67,198.08 | 1.97 → 1.47 | 0.27 → 0.44 |
| Block SAD | 555.75 → 554.61 | 2,068.00 → 2,068.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 542.69 → 546.23 | 1,597.00 → 1,597.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 12,495.34 → 12,444.00 | 41,949.01 → 40,729.01 | 23.34 → 31.20 | 0.33 → 0.34 |
| Histogram | 20,513.53 → 20,529.70 | 67,198.01 → 67,198.01 | 1.70 → 1.90 | 0.40 → 0.43 |
| Block SAD | 555.14 → 556.07 | 2,068.00 → 2,068.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 551.28 → 549.08 | 1,597.00 → 1,597.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 12,361.68 → 12,188.65 | 15.34 → 17.19 | 0.34 → 0.31 |
| 1 | 12,475.72 → 12,420.87 | 21.12 → 27.45 | 0.33 → 0.29 |
| 2 | 12,366.38 → 12,320.43 | 17.02 → 23.91 | 0.28 → 0.21 |
| 3 | 12,407.05 → 12,104.63 | 19.14 → 13.41 | 0.24 → 0.23 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../exits/control.json) by SHA-256.

| Input | Earlier `be1de4a` | Push `b7dc178` | Tuned `8898153` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 12,779.97 | 12,589.97 | 12,461.19 | -2.49% | -1.02% | 41,949 → 40,729 |
| Lookup, 800 slots occupied | 13,221.87 | 13,221.98 | 12,960.75 | -1.97% | -1.98% | 44,541 → 43,333 |
| Lookup, 832 slots occupied | 14,589.59 | 14,603.95 | 14,325.33 | -1.81% | -1.91% | 48,615 → 47,419 |
| Lookup, 864 slots occupied | 18,250.76 | 18,167.38 | 18,123.37 | -0.70% | -0.24% | 61,112 → 59,879 |
| Lookup, 896 slots occupied | 22,846.57 | 22,660.52 | 22,337.25 | -2.23% | -1.43% | 77,383 → 76,101 |
| Lookup, 928 slots occupied | 34,567.66 | 34,539.69 | 33,985.86 | -1.68% | -1.60% | 119,468 → 117,970 |
| Lookup, 960 slots occupied | 40,671.33 | 40,390.64 | 40,564.79 | -0.26% | +0.43% | 141,366 → 139,617 |
| Lookup, 992 slots occupied | 75,790.57 | 75,405.27 | 75,481.61 | -0.41% | +0.10% | 267,025 → 264,257 |
| Single-bin histogram | 1,231.21 | 1,228.74 | 1,231.12 | -0.01% | +0.19% | 4,085 → 4,085 |
| Two-bin histogram | 1,676.97 | 1,676.71 | 1,672.05 | -0.29% | -0.28% | 4,247 → 4,253 |
| Four-bin histogram | 4,222.84 | 4,229.25 | 3,393.65 | -19.64% | -19.76% | 11,550 → 9,514 |
| Eight-bin histogram | 8,343.32 | 8,354.62 | 8,357.34 | +0.17% | +0.03% | 19,770 → 19,770 |
| Sixteen-bin histogram | 16,633.65 | 16,627.19 | 16,626.87 | -0.04% | -0.00% | 39,288 → 39,288 |
| Histogram, 31 words, 16 bins | 326.03 | 324.62 | 323.93 | -0.64% | -0.21% | 846 → 846 |
| Histogram, 31 words, 256 bins | 293.81 | 294.71 | 294.81 | +0.34% | +0.03% | 846 → 846 |
| Histogram, 32 words, 2 bins | 106.29 | 104.78 | 104.94 | -1.28% | +0.15% | 310 → 316 |
| Histogram, 32 words, 4 bins | 133.02 | 129.31 | 124.59 | -6.34% | -3.65% | 374 → 370 |
| Histogram, 32 words, 8 bins | 172.51 | 168.94 | 171.48 | -0.60% | +1.50% | 466 → 466 |
| Histogram, 32 words, 16 bins | 252.65 | 244.93 | 245.00 | -3.03% | +0.03% | 680 → 680 |
| Histogram, 96 words, 1 bins | 115.78 | 113.07 | 113.16 | -2.26% | +0.08% | 335 → 335 |
| Histogram, 96 words, 4 bins | 201.48 | 193.08 | 176.19 | -12.55% | -8.75% | 550 → 514 |
| Histogram, 96 words, 8 bins | 301.17 | 296.40 | 296.44 | -1.57% | +0.01% | 770 → 770 |
| Histogram, 128 words, 2 bins | 146.99 | 140.74 | 144.52 | -1.68% | +2.68% | 403 → 409 |
| Histogram, 191 words, 4 bins | 539.69 | 321.65 | 279.90 | -48.14% | -12.98% | 865 → 783 |
| Histogram, 191 words, 8 bins | 671.45 | 514.81 | 514.47 | -23.38% | -0.07% | 1,269 → 1,269 |
| Histogram, 256 words, 8 bins | 620.67 | 617.79 | 617.96 | -0.44% | +0.03% | 1,530 → 1,530 |
| Histogram, 511 words, 4 bins | 867.87 | 639.91 | 537.75 | -38.04% | -15.96% | 1,745 → 1,503 |
| SAD, 1 blocks | 24.40 | 23.91 | 23.98 | -1.73% | +0.27% | 69 → 72 |
| SAD, 2 blocks | 42.28 | 42.41 | 42.38 | +0.23% | -0.09% | 127 → 121 |
| SAD, 3 blocks | 59.71 | 60.33 | 59.71 | -0.00% | -1.03% | 172 → 170 |
| SAD, 4 blocks | 75.60 | 76.13 | 75.95 | +0.46% | -0.24% | 220 → 220 |
| SAD, 5 blocks | 100.88 | 101.16 | 101.50 | +0.61% | +0.33% | 278 → 278 |
| SAD, 6 blocks | 117.59 | 118.73 | 119.53 | +1.65% | +0.67% | 328 → 328 |
| SAD, 7 blocks | 134.86 | 135.51 | 135.45 | +0.43% | -0.05% | 379 → 379 |
| SAD, 8 blocks | 143.99 | 144.13 | 144.69 | +0.48% | +0.39% | 485 → 485 |
| SAD, 13 blocks | 243.12 | 242.52 | 242.65 | -0.19% | +0.06% | 750 → 750 |
| SAD, 16 blocks | 279.81 | 279.26 | 279.46 | -0.13% | +0.07% | 1,014 → 1,014 |
| SAD, 17 blocks | 308.71 | 308.12 | 307.99 | -0.23% | -0.04% | 1,074 → 1,074 |
| SAD, 18 blocks | 321.99 | 324.86 | 324.78 | +0.87% | -0.02% | 1,124 → 1,124 |
| SAD, 24 blocks | 419.74 | 419.19 | 419.39 | -0.08% | +0.05% | 1,543 → 1,543 |
| SAD, 26 blocks | 461.06 | 464.45 | 463.82 | +0.60% | -0.14% | 1,653 → 1,653 |
| SAD, 27 blocks | 478.98 | 481.55 | 481.17 | +0.46% | -0.08% | 1,704 → 1,704 |
| SAD, 28 blocks | 494.25 | 493.22 | 492.20 | -0.41% | -0.21% | 1,751 → 1,751 |
| SAD, 29 blocks | 518.31 | 518.64 | 519.27 | +0.19% | +0.12% | 1,808 → 1,808 |
| SAD, 32 blocks | 556.16 | 556.20 | 556.51 | +0.06% | +0.06% | 2,068 → 2,068 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 24.19 | 23.94 | 24.05 | -0.59% | +0.49% |
| 1 | 1 | 24.28 | 23.91 | 23.95 | -1.34% | +0.18% |
| 1 | 2 | 24.14 | 23.90 | 24.07 | -0.29% | +0.71% |
| 1 | 3 | 24.27 | 23.90 | 23.86 | -1.68% | -0.18% |
| 2 | 0 | 42.38 | 42.48 | 42.37 | +0.00% | -0.26% |
| 2 | 1 | 42.28 | 42.43 | 42.39 | +0.25% | -0.10% |
| 2 | 2 | 42.23 | 42.45 | 42.39 | +0.39% | -0.13% |
| 2 | 3 | 42.28 | 42.44 | 42.38 | +0.23% | -0.15% |
| 3 | 0 | 59.69 | 60.33 | 59.72 | +0.05% | -1.02% |
| 3 | 1 | 59.67 | 60.36 | 59.72 | +0.10% | -1.05% |
| 3 | 2 | 59.67 | 60.33 | 59.70 | +0.05% | -1.04% |
| 3 | 3 | 59.67 | 60.32 | 59.71 | +0.05% | -1.02% |
| 4 | 0 | 75.68 | 76.23 | 75.94 | +0.34% | -0.39% |
| 4 | 1 | 75.62 | 76.11 | 75.94 | +0.41% | -0.23% |
| 4 | 2 | 75.58 | 76.16 | 75.90 | +0.43% | -0.34% |
| 4 | 3 | 75.58 | 76.11 | 75.92 | +0.45% | -0.24% |
| 5 | 0 | 100.88 | 101.18 | 101.46 | +0.57% | +0.28% |
| 5 | 1 | 100.90 | 101.22 | 101.45 | +0.55% | +0.23% |
| 5 | 2 | 100.84 | 101.19 | 101.44 | +0.59% | +0.24% |
| 5 | 3 | 100.85 | 101.10 | 101.56 | +0.70% | +0.46% |
| 6 | 0 | 117.65 | 118.69 | 119.57 | +1.63% | +0.74% |
| 6 | 1 | 117.63 | 118.65 | 119.51 | +1.60% | +0.72% |
| 6 | 2 | 117.46 | 118.67 | 119.52 | +1.75% | +0.71% |
| 6 | 3 | 117.52 | 118.67 | 119.54 | +1.72% | +0.74% |
| 7 | 0 | 134.84 | 135.48 | 135.40 | +0.41% | -0.06% |
| 7 | 1 | 134.84 | 135.54 | 135.45 | +0.45% | -0.06% |
| 7 | 2 | 134.77 | 135.42 | 135.39 | +0.46% | -0.02% |
| 7 | 3 | 134.78 | 135.42 | 135.35 | +0.42% | -0.05% |
| 8 | 0 | 143.88 | 144.28 | 144.67 | +0.55% | +0.27% |
| 8 | 1 | 143.94 | 144.19 | 144.80 | +0.60% | +0.42% |
| 8 | 2 | 144.08 | 144.13 | 144.64 | +0.39% | +0.35% |
| 8 | 3 | 144.10 | 144.13 | 144.69 | +0.41% | +0.39% |
| 9 | 0 | 170.95 | 171.05 | 171.04 | +0.05% | -0.01% |
| 9 | 1 | 171.04 | 171.08 | 171.02 | -0.01% | -0.04% |
| 9 | 2 | 170.78 | 170.95 | 170.93 | +0.09% | -0.01% |
| 9 | 3 | 170.94 | 170.89 | 170.89 | -0.03% | +0.00% |
| 17 | 0 | 309.03 | 307.92 | 307.92 | -0.36% | +0.00% |
| 17 | 1 | 309.09 | 308.06 | 307.85 | -0.40% | -0.07% |
| 17 | 2 | 308.20 | 307.33 | 307.40 | -0.26% | +0.02% |
| 17 | 3 | 308.62 | 307.57 | 307.47 | -0.37% | -0.03% |
| 24 | 0 | 420.16 | 420.25 | 420.87 | +0.17% | +0.15% |
| 24 | 1 | 418.68 | 419.17 | 419.90 | +0.29% | +0.18% |
| 24 | 2 | 418.73 | 419.02 | 419.26 | +0.13% | +0.06% |
| 24 | 3 | 418.25 | 418.82 | 419.43 | +0.28% | +0.15% |
| 26 | 0 | 460.84 | 464.33 | 463.78 | +0.64% | -0.12% |
| 26 | 1 | 460.54 | 464.04 | 463.84 | +0.72% | -0.04% |
| 26 | 2 | 459.84 | 463.51 | 463.17 | +0.72% | -0.07% |
| 26 | 3 | 460.06 | 463.42 | 463.39 | +0.72% | -0.01% |
| 27 | 0 | 480.68 | 482.87 | 481.76 | +0.22% | -0.23% |
| 27 | 1 | 478.91 | 480.98 | 481.06 | +0.45% | +0.02% |
| 27 | 2 | 478.71 | 480.25 | 480.51 | +0.38% | +0.05% |
| 27 | 3 | 478.50 | 481.55 | 480.42 | +0.40% | -0.24% |
| 28 | 0 | 495.26 | 492.76 | 492.76 | -0.51% | +0.00% |
| 28 | 1 | 494.90 | 492.12 | 492.25 | -0.54% | +0.03% |
| 28 | 2 | 493.36 | 491.51 | 491.98 | -0.28% | +0.10% |
| 28 | 3 | 493.11 | 492.04 | 491.10 | -0.41% | -0.19% |
| 29 | 0 | 518.47 | 519.04 | 519.75 | +0.25% | +0.14% |
| 29 | 1 | 518.49 | 518.49 | 518.97 | +0.09% | +0.09% |
| 29 | 2 | 517.89 | 518.44 | 518.22 | +0.06% | -0.04% |
| 29 | 3 | 517.35 | 517.70 | 517.89 | +0.11% | +0.04% |
| 32 | 0 | 555.42 | 556.09 | 558.12 | +0.48% | +0.36% |
| 32 | 1 | 556.81 | 556.72 | 557.32 | +0.09% | +0.11% |
| 32 | 2 | 554.36 | 554.87 | 555.19 | +0.15% | +0.06% |
| 32 | 3 | 554.83 | 555.07 | 555.36 | +0.10% | +0.05% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`be1de4a`), the push (`b7dc178`) and the grouped loop (`8898153`), in that order. The first two binary hashes match the [previous comparison](../exits/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 12,366.79 → 12,303.98 → 12,131.32 | 17.38 → 13.91 → 14.54 | 0.26 → 0.29 → 0.31 |
| 1 | 12,430.85 → 12,484.89 → 12,253.93 | 19.26 → 21.91 → 20.87 | 0.28 → 0.29 → 0.25 |
| 2 | 12,269.13 → 12,273.31 → 12,059.49 | 12.42 → 13.50 → 13.29 | 0.28 → 0.20 → 0.19 |
| 3 | 12,313.75 → 12,248.21 → 12,071.02 | 15.00 → 12.52 → 13.32 | 0.22 → 0.24 → 0.23 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 12,587.86 → 12,913.41 | 28.33 → 48.66 | 0.44 → 0.57 |
| 800 | 13,128.07 → 12,801.80 | 10.55 → 13.01 | 0.47 → 0.40 |
| 832 | 14,559.45 → 14,766.72 | 29.75 → 46.96 | 0.47 → 0.47 |
| 864 | 18,204.01 → 17,892.96 | 40.54 → 38.54 | 0.64 → 0.67 |
| 896 | 22,922.18 → 22,445.62 | 55.18 → 35.46 | 0.53 → 0.58 |
| 928 | 34,664.64 → 34,289.84 | 62.51 → 46.71 | 0.99 → 0.90 |
| 960 | 40,412.33 → 40,289.91 | 35.98 → 48.33 | 1.03 → 1.08 |
| 992 | 76,002.09 → 74,874.88 | 75.44 → 42.80 | 1.60 → 2.23 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,474 | 20,499 |
| 128 | 20,358 | 20,392 |
| 64 | 20,751 | 20,779 |
| 32 | 21,930 | 21,900 |
| 16 | 16,641 | 16,581 |
| 8 | 8,351 | 8,339 |
| 4 | 4,217 | 3,411 |
| 2 | 1,669 | 1,678 |
| 1 | 1,229 | 1,231 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 16 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|---:|
| 31 | 294 → 292 (-0.7%) | 325 → 324 (-0.1%) | 317 → 317 (+0.0%) | 354 → 355 (+0.4%) | 455 → 454 (-0.2%) | 743 → 736 (-0.9%) |
| 32 | 238 → 238 (+0.0%) | 245 → 245 (+0.0%) | 169 → 170 (+0.9%) | 129 → 125 (-3.7%) | 105 → 105 (+0.0%) | 93 → 92 (-1.0%) |
| 64 | 392 → 392 (+0.0%) | 373 → 377 (+1.0%) | 234 → 234 (+0.0%) | 164 → 149 (-9.3%) | 120 → 119 (-0.5%) | 102 → 102 (+0.4%) |
| 96 | 549 → 548 (-0.1%) | 505 → 501 (-0.8%) | 297 → 299 (+0.8%) | 193 → 176 (-8.8%) | 133 → 130 (-2.4%) | 113 → 113 (+0.0%) |
| 127 | 761 → 761 (+0.1%) | 656 → 656 (+0.1%) | 392 → 391 (-0.3%) | 261 → 234 (-10.4%) | 508 → 511 (+0.6%) | 768 → 768 (+0.0%) |
| 128 | 716 → 716 (+0.0%) | 637 → 630 (-1.2%) | 362 → 360 (-0.5%) | 225 → 200 (-11.0%) | 141 → 145 (+2.8%) | 117 → 117 (-0.1%) |
| 191 | 1,085 → 1,085 (+0.0%) | 910 → 910 (+0.0%) | 513 → 515 (+0.4%) | 324 → 281 (-13.4%) | 540 → 541 (+0.3%) | 781 → 779 (-0.2%) |
| 256 | 1,351 → 1,350 (-0.1%) | 1,149 → 1,149 (-0.1%) | 618 → 618 (+0.0%) | 354 → 306 (-13.7%) | 190 → 190 (+0.2%) | 155 → 155 (+0.3%) |
| 384 | 1,967 → 1,967 (+0.0%) | 1,660 → 1,660 (+0.0%) | 881 → 877 (-0.4%) | 481 → 404 (-16.0%) | 238 → 242 (+1.6%) | 191 → 190 (+0.0%) |
| 511 | 2,630 → 2,627 (-0.1%) | 2,181 → 2,179 (-0.1%) | 1,155 → 1,156 (+0.1%) | 641 → 540 (-15.9%) | 665 → 665 (-0.1%) | 869 → 869 (+0.0%) |
| 512 | 2,589 → 2,590 (+0.1%) | 2,170 → 2,171 (+0.0%) | 1,133 → 1,133 (+0.0%) | 610 → 508 (-16.7%) | 287 → 288 (+0.3%) | 226 → 226 (+0.0%) |

## Histogram on individual cores

In this [additional check](histogram-repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Words / bins | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 31/16 | 0 | 326.45 | 323.59 | 340.25 | +4.23% | +5.15% |
| 31/16 | 1 | 325.32 | 323.60 | 325.36 | +0.01% | +0.54% |
| 31/16 | 2 | 333.63 | 333.90 | 326.26 | -2.21% | -2.29% |
| 31/16 | 3 | 326.56 | 323.38 | 324.46 | -0.64% | +0.33% |
| 32/16 | 0 | 252.74 | 245.63 | 248.21 | -1.79% | +1.05% |
| 32/16 | 1 | 258.39 | 245.07 | 248.73 | -3.74% | +1.49% |
| 32/16 | 2 | 252.18 | 244.93 | 244.14 | -3.19% | -0.32% |
| 32/16 | 3 | 252.54 | 244.52 | 245.32 | -2.86% | +0.33% |
| 96/1 | 0 | 115.75 | 113.06 | 112.11 | -3.15% | -0.84% |
| 96/1 | 1 | 115.76 | 113.10 | 112.72 | -2.63% | -0.34% |
| 96/1 | 2 | 115.69 | 113.07 | 113.09 | -2.25% | +0.02% |
| 96/1 | 3 | 115.68 | 111.79 | 113.05 | -2.28% | +1.13% |
| 96/4 | 0 | 196.95 | 194.75 | 176.16 | -10.55% | -9.54% |
| 96/4 | 1 | 196.75 | 194.51 | 176.23 | -10.43% | -9.40% |
| 96/4 | 2 | 199.70 | 194.27 | 176.11 | -11.81% | -9.35% |
| 96/4 | 3 | 195.80 | 193.00 | 176.17 | -10.02% | -8.72% |
| 191/4 | 0 | 539.46 | 322.10 | 280.35 | -48.03% | -12.96% |
| 191/4 | 1 | 540.78 | 323.75 | 280.40 | -48.15% | -13.39% |
| 191/4 | 2 | 541.19 | 321.08 | 280.18 | -48.23% | -12.74% |
| 191/4 | 3 | 539.45 | 321.87 | 280.40 | -48.02% | -12.89% |
| 511/4 | 0 | 869.45 | 641.88 | 537.52 | -38.18% | -16.26% |
| 511/4 | 1 | 867.18 | 640.03 | 539.77 | -37.76% | -15.67% |
| 511/4 | 2 | 867.65 | 641.42 | 536.80 | -38.13% | -16.31% |
| 511/4 | 3 | 866.71 | 639.02 | 537.17 | -38.02% | -15.94% |
| full/4 | 0 | 4222.71 | 4228.44 | 3402.55 | -19.42% | -19.53% |
| full/4 | 1 | 4224.94 | 4231.48 | 3392.09 | -19.71% | -19.84% |
| full/4 | 2 | 4216.13 | 4223.57 | 3387.98 | -19.64% | -19.78% |
| full/4 | 3 | 4216.11 | 4229.87 | 3389.80 | -19.60% | -19.86% |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 23.9 | 23.9 | -0.4% |
| Block SAD | 2 | 42.5 | 42.4 | -0.3% |
| Block SAD | 3 | 60.3 | 59.7 | -1.0% |
| Block SAD | 4 | 76.0 | 76.0 | 0.0% |
| Block SAD | 5 | 101.2 | 101.5 | +0.3% |
| Block SAD | 6 | 118.7 | 119.5 | +0.7% |
| Block SAD | 7 | 135.4 | 135.5 | +0.1% |
| Block SAD | 8 | 144.2 | 144.7 | +0.4% |
| Block SAD | 9 | 171.1 | 170.8 | -0.2% |
| Block SAD | 10 | 187.3 | 187.4 | +0.1% |
| Block SAD | 11 | 205.4 | 205.1 | -0.1% |
| Block SAD | 12 | 219.6 | 219.4 | -0.1% |
| Block SAD | 13 | 242.3 | 242.6 | +0.1% |
| Block SAD | 14 | 258.3 | 258.4 | +0.1% |
| Block SAD | 15 | 278.3 | 278.8 | +0.2% |
| Block SAD | 16 | 279.6 | 279.0 | -0.2% |
| Block SAD | 17 | 308.7 | 307.7 | -0.3% |
| Block SAD | 18 | 324.9 | 325.4 | +0.2% |
| Block SAD | 19 | 342.2 | 342.3 | 0.0% |
| Block SAD | 20 | 353.3 | 353.6 | +0.1% |
| Block SAD | 21 | 380.6 | 381.1 | +0.1% |
| Block SAD | 22 | 396.5 | 397.4 | +0.2% |
| Block SAD | 23 | 415.4 | 414.6 | -0.2% |
| Block SAD | 24 | 418.5 | 419.3 | +0.2% |
| Block SAD | 25 | 447.2 | 445.4 | -0.4% |
| Block SAD | 26 | 463.4 | 463.3 | 0.0% |
| Block SAD | 27 | 481.5 | 480.3 | -0.3% |
| Block SAD | 28 | 493.4 | 491.8 | -0.3% |
| Block SAD | 29 | 522.4 | 518.2 | -0.8% |
| Block SAD | 30 | 534.7 | 534.6 | 0.0% |
| Block SAD | 31 | 555.3 | 551.8 | -0.6% |
| Block SAD | 32 | 554.7 | 555.1 | +0.1% |
| Q8 dot | 1 | 8.0 | 8.0 | -0.1% |
| Q8 dot | 2 | 9.3 | 9.0 | -3.2% |
| Q8 dot | 3 | 10.6 | 10.5 | -1.2% |
| Q8 dot | 4 | 11.6 | 11.6 | -0.1% |
| Q8 dot | 5 | 14.6 | 14.5 | -1.0% |
| Q8 dot | 6 | 16.8 | 16.7 | -0.4% |
| Q8 dot | 7 | 19.0 | 19.0 | -0.2% |
| Q8 dot | 8 | 20.8 | 20.8 | -0.2% |
| Q8 dot | 9 | 24.2 | 23.4 | -3.5% |
| Q8 dot | 10 | 26.2 | 25.2 | -3.6% |
| Q8 dot | 11 | 28.0 | 27.6 | -1.3% |
| Q8 dot | 12 | 29.3 | 29.1 | -0.5% |
| Q8 dot | 13 | 32.1 | 32.2 | +0.2% |
| Q8 dot | 14 | 34.4 | 34.4 | +0.1% |
| Q8 dot | 15 | 36.6 | 36.4 | -0.4% |
| Q8 dot | 16 | 37.8 | 37.8 | -0.1% |
| Q8 dot | 17 | 40.7 | 40.7 | 0.0% |
| Q8 dot | 18 | 42.7 | 42.7 | -0.1% |
| Q8 dot | 19 | 44.7 | 44.7 | 0.0% |
| Q8 dot | 20 | 46.0 | 46.0 | 0.0% |
| Q8 dot | 21 | 49.0 | 49.0 | 0.0% |
| Q8 dot | 22 | 50.7 | 50.8 | +0.2% |
| Q8 dot | 23 | 52.4 | 52.3 | 0.0% |
| Q8 dot | 24 | 54.3 | 54.3 | 0.0% |
| Q8 dot | 25 | 57.3 | 57.3 | -0.1% |
| Q8 dot | 26 | 58.3 | 58.3 | -0.1% |
| Q8 dot | 27 | 60.6 | 60.6 | 0.0% |
| Q8 dot | 28 | 62.5 | 62.5 | 0.0% |
| Q8 dot | 29 | 65.2 | 65.1 | -0.1% |
| Q8 dot | 30 | 67.1 | 67.0 | -0.1% |
| Q8 dot | 31 | 69.3 | 69.4 | +0.1% |
| Q8 dot | 32 | 71.8 | 71.8 | 0.0% |
| Q8 dot | 33 | 75.7 | 75.8 | 0.0% |
| Q8 dot | 47 | 104.0 | 105.0 | +0.9% |
| Q8 dot | 63 | 135.0 | 134.6 | -0.3% |
| Q8 dot | 64 | 136.8 | 136.7 | -0.1% |
| Q8 dot | 128 | 267.3 | 267.2 | 0.0% |
| Q8 dot | 255 | 543.8 | 540.3 | -0.6% |
| Q8 dot | 256 | 549.2 | 545.3 | -0.7% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../exits/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `be1de4a` and the starting worker from `b7dc178`. Their SHA-256 hashes match the [previous comparison](../exits/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.03 | 8.02 | 8.03 | +0.00% | +0.16% |
| Q8 dot | 2 | 9.50 | 9.21 | 9.00 | -5.24% | -2.21% |
| Q8 dot | 3 | 11.00 | 10.64 | 10.51 | -4.52% | -1.28% |
| Q8 dot | 4 | 12.00 | 11.68 | 11.59 | -3.49% | -0.85% |
| Q8 dot | 5 | 15.14 | 14.62 | 14.51 | -4.21% | -0.81% |
| Q8 dot | 6 | 17.06 | 16.77 | 16.68 | -2.20% | -0.54% |
| Q8 dot | 7 | 19.01 | 18.99 | 18.96 | -0.24% | -0.13% |
| Q8 dot | 8 | 21.29 | 20.79 | 20.80 | -2.29% | +0.05% |
| Q8 dot | 9 | 24.23 | 24.23 | 23.36 | -3.58% | -3.60% |
| Q8 dot | 10 | 26.02 | 26.16 | 25.25 | -2.95% | -3.48% |
| Q8 dot | 11 | 28.19 | 27.97 | 27.61 | -2.04% | -1.28% |
| Q8 dot | 12 | 29.41 | 29.26 | 29.08 | -1.12% | -0.61% |
| Q8 dot | 13 | 32.65 | 32.14 | 32.15 | -1.55% | +0.03% |
| Q8 dot | 14 | 34.55 | 34.33 | 34.42 | -0.38% | +0.26% |
| Q8 dot | 15 | 36.69 | 36.59 | 36.44 | -0.66% | -0.39% |
| Q8 dot | 16 | 38.04 | 37.82 | 37.81 | -0.62% | -0.04% |
| Q8 dot | 17 | 40.89 | 40.77 | 40.70 | -0.45% | -0.16% |
| Q8 dot | 18 | 42.87 | 42.72 | 42.71 | -0.38% | -0.03% |
| Q8 dot | 19 | 44.83 | 44.67 | 44.65 | -0.41% | -0.04% |
| Q8 dot | 20 | 45.94 | 45.98 | 45.96 | +0.06% | -0.03% |
| Q8 dot | 21 | 48.95 | 48.98 | 49.00 | +0.09% | +0.03% |
| Q8 dot | 22 | 50.89 | 50.75 | 50.76 | -0.26% | +0.01% |
| Q8 dot | 23 | 52.72 | 52.35 | 52.32 | -0.76% | -0.07% |
| Q8 dot | 24 | 54.28 | 54.33 | 54.29 | +0.01% | -0.07% |
| Q8 dot | 25 | 57.19 | 57.32 | 57.33 | +0.25% | +0.03% |
| Q8 dot | 26 | 58.65 | 58.31 | 58.30 | -0.60% | -0.02% |
| Q8 dot | 27 | 61.21 | 60.62 | 60.57 | -1.05% | -0.09% |
| Q8 dot | 28 | 62.45 | 62.51 | 62.50 | +0.08% | -0.01% |
| Q8 dot | 29 | 64.89 | 65.19 | 65.06 | +0.26% | -0.19% |
| Q8 dot | 30 | 67.12 | 67.04 | 66.96 | -0.23% | -0.12% |
| Q8 dot | 31 | 69.44 | 69.38 | 69.38 | -0.10% | +0.00% |
| Q8 dot | 32 | 71.87 | 71.86 | 71.81 | -0.09% | -0.07% |
| Q8 dot | 33 | 75.60 | 75.50 | 75.47 | -0.16% | -0.04% |
| Q8 dot | 255 | 543.95 | 542.78 | 543.90 | -0.01% | +0.21% |
| Q8 dot | 256 | 547.92 | 549.62 | 549.28 | +0.25% | -0.06% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 9.50 | 9.15 | 9.00 | -5.28% | -1.66% |
| 2 | 1 | 9.50 | 9.28 | 9.00 | -5.26% | -3.02% |
| 2 | 2 | 9.50 | 9.20 | 9.00 | -5.26% | -2.10% |
| 2 | 3 | 9.50 | 9.21 | 9.00 | -5.25% | -2.25% |
| 3 | 0 | 11.00 | 10.59 | 10.51 | -4.50% | -0.81% |
| 3 | 1 | 11.00 | 10.64 | 10.50 | -4.55% | -1.26% |
| 3 | 2 | 11.00 | 10.65 | 10.50 | -4.53% | -1.34% |
| 3 | 3 | 11.00 | 10.61 | 10.51 | -4.52% | -0.94% |
| 4 | 0 | 12.01 | 11.70 | 11.59 | -3.46% | -0.95% |
| 4 | 1 | 12.00 | 11.71 | 11.56 | -3.71% | -1.35% |
| 4 | 2 | 12.00 | 11.66 | 11.59 | -3.45% | -0.65% |
| 4 | 3 | 12.00 | 11.64 | 11.58 | -3.55% | -0.54% |
| 5 | 0 | 15.11 | 14.69 | 14.51 | -4.01% | -1.22% |
| 5 | 1 | 15.11 | 14.62 | 14.50 | -4.03% | -0.79% |
| 5 | 2 | 15.12 | 14.66 | 14.50 | -4.07% | -1.04% |
| 5 | 3 | 15.13 | 14.63 | 14.50 | -4.10% | -0.82% |
| 6 | 0 | 17.05 | 16.77 | 16.68 | -2.18% | -0.51% |
| 6 | 1 | 17.06 | 16.77 | 16.68 | -2.19% | -0.52% |
| 6 | 2 | 17.06 | 16.79 | 16.68 | -2.21% | -0.64% |
| 6 | 3 | 17.06 | 16.76 | 16.68 | -2.23% | -0.47% |
| 7 | 0 | 19.01 | 18.99 | 18.97 | -0.26% | -0.11% |
| 7 | 1 | 19.01 | 19.00 | 18.97 | -0.19% | -0.13% |
| 7 | 2 | 19.00 | 18.98 | 18.96 | -0.20% | -0.07% |
| 7 | 3 | 19.01 | 18.98 | 18.96 | -0.23% | -0.10% |
| 8 | 0 | 21.22 | 20.80 | 20.79 | -2.03% | -0.03% |
| 8 | 1 | 21.22 | 20.79 | 20.80 | -2.01% | +0.05% |
| 8 | 2 | 21.34 | 20.79 | 20.79 | -2.60% | -0.03% |
| 8 | 3 | 21.27 | 20.78 | 20.80 | -2.24% | +0.06% |
| 10 | 0 | 26.01 | 26.16 | 25.23 | -2.99% | -3.52% |
| 10 | 1 | 26.02 | 26.16 | 25.24 | -3.00% | -3.55% |
| 10 | 2 | 26.01 | 26.16 | 25.24 | -2.95% | -3.50% |
| 10 | 3 | 26.01 | 26.17 | 25.23 | -3.01% | -3.61% |
| 14 | 0 | 34.56 | 34.31 | 34.43 | -0.39% | +0.33% |
| 14 | 1 | 34.54 | 34.30 | 34.43 | -0.32% | +0.37% |
| 14 | 2 | 34.56 | 34.31 | 34.41 | -0.43% | +0.29% |
| 14 | 3 | 34.58 | 34.31 | 34.41 | -0.48% | +0.29% |
| 16 | 0 | 38.03 | 37.82 | 37.81 | -0.59% | -0.04% |
| 16 | 1 | 38.04 | 37.80 | 37.81 | -0.62% | +0.01% |
| 16 | 2 | 38.02 | 37.81 | 37.78 | -0.63% | -0.08% |
| 16 | 3 | 38.02 | 37.80 | 37.79 | -0.62% | -0.05% |
| 17 | 0 | 40.87 | 40.77 | 40.72 | -0.37% | -0.13% |
| 17 | 1 | 40.88 | 40.77 | 40.71 | -0.43% | -0.16% |
| 17 | 2 | 40.85 | 40.76 | 40.68 | -0.42% | -0.19% |
| 17 | 3 | 40.87 | 40.75 | 40.68 | -0.46% | -0.15% |
| 18 | 0 | 42.88 | 42.74 | 42.69 | -0.44% | -0.12% |
| 18 | 1 | 42.86 | 42.75 | 42.68 | -0.43% | -0.18% |
| 18 | 2 | 42.87 | 42.73 | 42.71 | -0.38% | -0.06% |
| 18 | 3 | 42.86 | 42.73 | 42.67 | -0.43% | -0.14% |
| 19 | 0 | 44.79 | 44.71 | 44.65 | -0.30% | -0.13% |
| 19 | 1 | 44.80 | 44.68 | 44.63 | -0.38% | -0.11% |
| 19 | 2 | 44.76 | 44.68 | 44.62 | -0.31% | -0.14% |
| 19 | 3 | 44.75 | 44.67 | 44.62 | -0.29% | -0.11% |
| 20 | 0 | 45.95 | 45.96 | 45.96 | +0.02% | +0.00% |
| 20 | 1 | 45.96 | 45.96 | 45.95 | +0.00% | -0.02% |
| 20 | 2 | 45.93 | 45.97 | 45.92 | -0.01% | -0.10% |
| 20 | 3 | 45.94 | 45.96 | 45.95 | +0.01% | -0.03% |
| 21 | 0 | 48.98 | 48.97 | 49.01 | +0.06% | +0.07% |
| 21 | 1 | 48.98 | 49.02 | 49.02 | +0.08% | +0.00% |
| 21 | 2 | 48.95 | 48.98 | 48.97 | +0.05% | -0.02% |
| 21 | 3 | 48.92 | 48.96 | 48.99 | +0.15% | +0.05% |
| 22 | 0 | 50.93 | 50.78 | 50.75 | -0.35% | -0.06% |
| 22 | 1 | 50.90 | 50.76 | 50.77 | -0.26% | +0.02% |
| 22 | 2 | 50.90 | 50.74 | 50.71 | -0.38% | -0.05% |
| 22 | 3 | 50.88 | 50.74 | 50.75 | -0.27% | +0.01% |
| 23 | 0 | 52.77 | 52.38 | 52.33 | -0.84% | -0.10% |
| 23 | 1 | 52.67 | 52.34 | 52.35 | -0.61% | +0.00% |
| 23 | 2 | 52.68 | 52.35 | 52.32 | -0.68% | -0.06% |
| 23 | 3 | 52.78 | 52.37 | 52.34 | -0.83% | -0.06% |
| 24 | 0 | 54.28 | 54.30 | 54.30 | +0.03% | +0.00% |
| 24 | 1 | 54.26 | 54.30 | 54.30 | +0.07% | +0.01% |
| 24 | 2 | 54.26 | 54.28 | 54.29 | +0.05% | +0.01% |
| 24 | 3 | 54.25 | 54.29 | 54.28 | +0.05% | -0.01% |
| 25 | 0 | 57.22 | 57.27 | 57.28 | +0.11% | +0.03% |
| 25 | 1 | 57.18 | 57.34 | 57.30 | +0.20% | -0.08% |
| 25 | 2 | 57.18 | 57.32 | 57.29 | +0.19% | -0.05% |
| 25 | 3 | 57.18 | 57.33 | 57.31 | +0.21% | -0.04% |
| 26 | 0 | 58.66 | 58.29 | 58.33 | -0.55% | +0.07% |
| 26 | 1 | 58.66 | 58.31 | 58.29 | -0.63% | -0.03% |
| 26 | 2 | 58.66 | 58.30 | 58.28 | -0.65% | -0.04% |
| 26 | 3 | 58.62 | 58.29 | 58.28 | -0.58% | -0.03% |
| 27 | 0 | 61.33 | 60.62 | 60.62 | -1.16% | +0.01% |
| 27 | 1 | 61.28 | 60.62 | 60.59 | -1.12% | -0.05% |
| 27 | 2 | 61.19 | 60.62 | 60.57 | -1.01% | -0.08% |
| 27 | 3 | 61.25 | 60.59 | 60.55 | -1.13% | -0.07% |
| 28 | 0 | 62.47 | 62.52 | 62.48 | +0.01% | -0.06% |
| 28 | 1 | 62.46 | 62.52 | 62.48 | +0.02% | -0.07% |
| 28 | 2 | 62.43 | 62.50 | 62.47 | +0.07% | -0.04% |
| 28 | 3 | 62.43 | 62.48 | 62.48 | +0.08% | +0.00% |
| 29 | 0 | 64.90 | 65.21 | 65.11 | +0.33% | -0.15% |
| 29 | 1 | 64.89 | 65.18 | 65.07 | +0.27% | -0.17% |
| 29 | 2 | 64.86 | 65.14 | 65.04 | +0.28% | -0.16% |
| 29 | 3 | 64.87 | 65.17 | 65.03 | +0.24% | -0.22% |
| 30 | 0 | 67.14 | 67.02 | 66.99 | -0.23% | -0.05% |
| 30 | 1 | 67.14 | 66.99 | 66.93 | -0.30% | -0.08% |
| 30 | 2 | 67.11 | 67.01 | 66.95 | -0.24% | -0.09% |
| 30 | 3 | 67.10 | 67.04 | 66.94 | -0.24% | -0.15% |
| 31 | 0 | 69.39 | 69.36 | 69.36 | -0.03% | +0.00% |
| 31 | 1 | 69.42 | 70.58 | 69.34 | -0.12% | -1.76% |
| 31 | 2 | 69.37 | 69.33 | 69.31 | -0.09% | -0.03% |
| 31 | 3 | 69.37 | 69.33 | 69.33 | -0.06% | +0.00% |
| 32 | 0 | 71.87 | 71.86 | 71.82 | -0.06% | -0.05% |
| 32 | 1 | 71.83 | 71.84 | 71.85 | +0.03% | +0.02% |
| 32 | 2 | 71.83 | 71.81 | 71.76 | -0.10% | -0.07% |
| 32 | 3 | 71.84 | 71.78 | 71.77 | -0.10% | -0.01% |
| 255 | 0 | 545.90 | 545.88 | 546.00 | +0.02% | +0.02% |
| 255 | 1 | 544.68 | 543.98 | 544.52 | -0.03% | +0.10% |
| 255 | 2 | 541.15 | 541.26 | 541.54 | +0.07% | +0.05% |
| 255 | 3 | 541.24 | 540.96 | 541.89 | +0.12% | +0.17% |
| 256 | 0 | 553.65 | 552.58 | 550.88 | -0.50% | -0.31% |
| 256 | 1 | 553.16 | 556.59 | 550.25 | -0.53% | -1.14% |
| 256 | 2 | 546.67 | 547.70 | 545.58 | -0.20% | -0.39% |
| 256 | 3 | 546.18 | 548.49 | 544.61 | -0.29% | -0.71% |

## Q8 repeat at selected lengths

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 8.03 | 8.03 | 8.03 | -0.04% | +0.01% |
| 1 | 1 | 8.03 | 8.01 | 8.03 | +0.05% | +0.30% |
| 1 | 2 | 8.03 | 8.00 | 8.03 | +0.01% | +0.36% |
| 1 | 3 | 8.03 | 8.03 | 8.02 | -0.11% | -0.04% |
| 8 | 0 | 21.29 | 20.80 | 21.97 | +3.17% | +5.62% |
| 8 | 1 | 21.25 | 20.79 | 20.79 | -2.18% | +0.01% |
| 8 | 2 | 21.32 | 20.79 | 20.80 | -2.43% | +0.04% |
| 8 | 3 | 21.30 | 20.79 | 20.78 | -2.42% | -0.03% |
| 9 | 0 | 24.18 | 24.22 | 23.35 | -3.43% | -3.59% |
| 9 | 1 | 24.21 | 24.24 | 23.35 | -3.53% | -3.68% |
| 9 | 2 | 24.21 | 24.24 | 23.35 | -3.56% | -3.67% |
| 9 | 3 | 24.20 | 24.24 | 23.36 | -3.50% | -3.63% |
| 10 | 0 | 26.01 | 26.16 | 25.22 | -3.05% | -3.60% |
| 10 | 1 | 26.01 | 26.17 | 25.23 | -3.01% | -3.62% |
| 10 | 2 | 26.01 | 26.16 | 25.23 | -2.98% | -3.53% |
| 10 | 3 | 26.01 | 26.15 | 25.22 | -3.03% | -3.53% |
| 14 | 0 | 34.58 | 34.31 | 34.43 | -0.44% | +0.36% |
| 14 | 1 | 34.56 | 34.33 | 34.42 | -0.42% | +0.26% |
| 14 | 2 | 34.60 | 34.34 | 34.41 | -0.56% | +0.19% |
| 14 | 3 | 34.58 | 34.36 | 34.41 | -0.50% | +0.14% |
| 18 | 0 | 42.87 | 42.75 | 42.66 | -0.49% | -0.22% |
| 18 | 1 | 42.88 | 42.75 | 42.67 | -0.49% | -0.19% |
| 18 | 2 | 42.86 | 42.73 | 42.67 | -0.44% | -0.13% |
| 18 | 3 | 42.86 | 42.73 | 42.69 | -0.39% | -0.09% |
| 23 | 0 | 52.68 | 52.40 | 52.32 | -0.70% | -0.15% |
| 23 | 1 | 52.75 | 52.38 | 52.33 | -0.80% | -0.10% |
| 23 | 2 | 52.74 | 52.35 | 52.30 | -0.83% | -0.10% |
| 23 | 3 | 52.75 | 52.36 | 52.32 | -0.81% | -0.09% |
| 27 | 0 | 61.23 | 60.66 | 60.58 | -1.06% | -0.12% |
| 27 | 1 | 61.23 | 60.61 | 60.57 | -1.07% | -0.07% |
| 27 | 2 | 61.23 | 61.33 | 60.57 | -1.08% | -1.24% |
| 27 | 3 | 61.20 | 60.60 | 60.56 | -1.05% | -0.06% |
| 28 | 0 | 62.44 | 62.52 | 62.50 | +0.10% | -0.04% |
| 28 | 1 | 62.44 | 62.50 | 62.52 | +0.13% | +0.03% |
| 28 | 2 | 62.46 | 62.49 | 62.48 | +0.03% | -0.01% |
| 28 | 3 | 62.43 | 62.49 | 62.48 | +0.08% | -0.02% |
| 29 | 0 | 64.90 | 65.23 | 65.10 | +0.31% | -0.20% |
| 29 | 1 | 64.89 | 65.18 | 65.07 | +0.28% | -0.16% |
| 29 | 2 | 64.87 | 65.18 | 65.05 | +0.28% | -0.20% |
| 29 | 3 | 64.87 | 65.16 | 65.04 | +0.25% | -0.19% |
| 255 | 0 | 543.25 | 544.32 | 545.34 | +0.38% | +0.19% |
| 255 | 1 | 543.34 | 544.37 | 545.45 | +0.39% | +0.20% |
| 255 | 2 | 541.73 | 541.60 | 541.62 | -0.02% | +0.00% |
| 255 | 3 | 540.75 | 540.56 | 540.80 | +0.01% | +0.04% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 24.0 | -15.7% |
| Block SAD | 3 | `7744d4a` | 75.1 | 59.7 | -20.4% |
| Block SAD | 4 | `6af77b5` | 79.3 | 76.0 | -4.1% |
| Block SAD | 8 | `7744d4a` | 146.8 | 144.9 | -1.3% |
| Block SAD | 16 | `6af77b5` | 282.0 | 279.1 | -1.1% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.8% |
| Q8 dot | 2 | `6af77b5` | 10.7 | 9.0 | -16.2% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 10.5 | -21.2% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 11.6 | -23.9% |
| Q8 dot | 8 | `6af77b5` | 26.6 | 20.8 | -21.9% |
| Q8 dot | 15 | `6af77b5` | 41.7 | 36.4 | -12.5% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 37.8 | -2.8% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 40.7 | -8.8% |
| Q8 dot | 33 | `7744d4a` | 77.4 | 75.5 | -2.4% |

## Measurement conditions

* Raspberry Pi 5 Model B Rev 1.0, four Cortex-A76 cores, 16 KiB pages, Debian 12, `Linux-6.12.119+rpt-rpi-2712-aarch64-with-glibc2.36`.
* All compilers received `-O3 -mcpu=cortex-a76`. Each compiler chose its own code generation and runtime.
* FTFTLC reported `ftftlc 0.6.2-ftftlc.1 (a64-linux, experimental)`.
* FTLC reported `ftlc 0.6.2 (a64-linux, experimental)`.
* Clang reported `Debian clang version 19.1.7 (3~deb12u1)`.
* GCC reported `gcc (Debian 12.2.0-14+deb12u1) 12.2.0`.
* [Standard suite](../../../../benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +19 without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-02T10:55:19Z to 2027-01-02T11:04:05Z. The ondemand governor was unchanged. The clock read 2.400020–2.400037 GHz and the temperature ranged from 56.8 to 68.8 °C. Of 105 readings, 0 had nonzero throttle flags.
