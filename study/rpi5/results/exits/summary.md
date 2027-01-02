# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.89×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.48× against FTLC, 2.14× against Clang, 2.33× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4803 | 14.5824 | 19.7996 | 19.7675 | FTLC (1.54×) |
| Histogram | 8.6067 | 11.7071 | 11.1128 | 11.4532 | Clang (1.29×) |
| FIR | 7.1882 | 31.7680 | 14.7637 | 34.4053 | Clang (2.05×) |
| Heapsort | 22.3822 | 30.8553 | 31.9081 | 56.7074 | FTLC (1.38×) |
| Gzip | 179.5244 | 346.0317 | 350.7471 | 360.2588 | FTLC (1.93×) |
| Composite | 1.6405 | 10.5950 | 4.5151 | 11.0494 | Clang (2.75×) |
| JSON scan | 9.9797 | 31.4384 | 33.6080 | 30.4129 | GCC (3.05×) |
| Varints | 6.9801 | 11.9792 | 11.6908 | 12.8438 | Clang (1.67×) |
| Lookup | 5.1234 | 10.6919 | 11.3712 | 12.0654 | FTLC (2.09×) |
| Fluid | 46.3310 | 77.1308 | 66.6874 | 65.4870 | GCC (1.41×) |
| Q8 dot | 0.2296 | 1.0350 | 0.4122 | 0.3333 | GCC (1.45×) |
| Sobel | 2.7183 | 12.4486 | 11.1159 | 10.3715 | GCC (3.82×) |
| Block SAD | 0.2333 | 0.5656 | 0.8058 | 0.2899 | GCC (1.24×) |
| NGINX hash | 4.9866 | 9.9432 | 9.7663 | 10.4114 | Clang (1.96×) |
| NGINX escape | 5.6681 | 15.2901 | 13.0463 | 15.2586 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 0 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9649 → 6.9638 | 0.0% | 16,635.5 → 16,629.2 | 0.0% | 41,375.0 → 41,371.0 | 0.0% |
| Lookup | 5.1258 → 5.1180 | -0.2% | 12,242.2 → 12,212.1 | -0.2% | 41,966.0 → 41,949.0 | 0.0% |
| Histogram | 8.5777 → 8.5802 | 0.0% | 20,490.7 → 20,498.8 | 0.0% | 67,197.0 → 67,198.0 | 0.0% |
| Block SAD | 0.2322 → 0.2322 | 0.0% | 555.0 → 554.6 | -0.1% | 2,071.0 → 2,068.0 | -0.1% |
| Q8 dot | 0.2311 → 0.2311 | 0.0% | 552.4 → 552.1 | -0.1% | 1,598.0 → 1,597.0 | -0.1% |

[Code generation and safeguards](../../README.md#longer-probes-and-short-vector-tails) · [Previous overlapping probes, two-bin counts and block remainders](../overlap/summary.md)

The starting compiler was built from `be1de4a` on main. The optimized compiler was built from `172bb33`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,625.38 → 16,619.34 | 41,375.07 → 41,371.06 | 32.04 → 32.05 | 0.22 → 0.18 |
| Lookup | 12,396.97 → 12,362.70 | 41,966.06 → 41,949.05 | 21.07 → 16.52 | 0.31 → 0.48 |
| Histogram | 20,548.62 → 20,563.25 | 67,197.08 → 67,198.07 | 1.70 → 2.21 | 0.65 → 0.49 |
| Block SAD | 555.41 → 555.86 | 2,071.00 → 2,068.00 | 0.00 → 0.00 | 0.01 → 0.02 |
| Q8 dot | 552.06 → 543.07 | 1,598.00 → 1,597.00 | 0.00 → 0.00 | 0.02 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 12,519.83 → 12,522.89 | 41,966.01 → 41,949.01 | 23.10 → 26.18 | 0.39 → 0.35 |
| Histogram | 20,514.44 → 20,532.05 | 67,197.01 → 67,198.01 | 1.80 → 1.69 | 0.48 → 0.48 |
| Block SAD | 555.96 → 555.86 | 2,071.00 → 2,068.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 548.82 → 550.56 | 1,598.00 → 1,597.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 12,388.53 → 12,356.25 | 15.11 → 14.95 | 0.33 → 0.42 |
| 1 | 12,621.89 → 12,543.88 | 26.85 → 24.24 | 0.28 → 0.31 |
| 2 | 12,303.65 → 12,400.05 | 14.58 → 18.72 | 0.29 → 0.24 |
| 3 | 12,313.33 → 12,305.69 | 15.25 → 14.96 | 0.23 → 0.20 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [main comparison](main.json) and [previous run](../overlap/control.json) by SHA-256.

| Input | Main `8437574` | Push `be1de4a` | Tuned `172bb33` | vs main | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 12,420.81 | 12,728.19 | 12,589.80 | +1.36% | -1.09% | 41,966 → 41,949 |
| Lookup, 800 slots occupied | 13,317.14 | 13,309.05 | 13,295.39 | -0.16% | -0.10% | 44,570 → 44,541 |
| Lookup, 832 slots occupied | 14,705.43 | 14,431.33 | 14,600.54 | -0.71% | +1.17% | 48,651 → 48,615 |
| Lookup, 864 slots occupied | 18,156.87 | 18,159.83 | 18,024.79 | -0.73% | -0.74% | 61,201 → 61,112 |
| Lookup, 896 slots occupied | 22,897.60 | 22,644.97 | 22,739.53 | -0.69% | +0.42% | 77,687 → 77,383 |
| Lookup, 928 slots occupied | 34,595.27 | 34,532.16 | 34,459.08 | -0.39% | -0.21% | 119,915 → 119,468 |
| Lookup, 960 slots occupied | 40,300.01 | 40,527.18 | 40,753.47 | +1.13% | +0.56% | 141,152 → 141,366 |
| Lookup, 992 slots occupied | 75,774.63 | 75,667.37 | 75,542.61 | -0.31% | -0.16% | 267,557 → 267,025 |
| Single-bin histogram | 1,230.58 | 1,230.36 | 1,229.74 | -0.07% | -0.05% | 4,091 → 4,085 |
| Two-bin histogram | 1,678.10 | 1,675.80 | 1,673.71 | -0.26% | -0.12% | 4,245 → 4,247 |
| Four-bin histogram | 4,224.14 | 4,217.03 | 4,231.65 | +0.18% | +0.35% | 9,761 → 11,550 |
| Eight-bin histogram | 8,409.22 | 8,348.80 | 8,354.03 | -0.66% | +0.06% | 19,764 → 19,770 |
| Sixteen-bin histogram | 16,708.49 | 16,650.32 | 16,637.71 | -0.42% | -0.08% | 39,289 → 39,288 |
| Histogram, 31 words, 16 bins | 325.02 | 325.14 | 337.07 | +3.71% | +3.67% | 850 → 846 |
| Histogram, 31 words, 256 bins | 296.45 | 294.98 | 290.84 | -1.90% | -1.41% | 850 → 846 |
| Histogram, 32 words, 2 bins | 108.11 | 106.42 | 104.20 | -3.62% | -2.09% | 308 → 310 |
| Histogram, 32 words, 4 bins | 133.10 | 132.71 | 129.30 | -2.86% | -2.57% | 363 → 374 |
| Histogram, 32 words, 8 bins | 170.83 | 172.60 | 168.87 | -1.15% | -2.16% | 460 → 466 |
| Histogram, 32 words, 16 bins | 251.18 | 252.98 | 244.78 | -2.55% | -3.24% | 681 → 680 |
| Histogram, 96 words, 1 bins | 112.83 | 115.74 | 113.09 | +0.23% | -2.29% | 341 → 335 |
| Histogram, 96 words, 4 bins | 196.91 | 197.37 | 193.05 | -1.96% | -2.19% | 511 → 550 |
| Histogram, 96 words, 8 bins | 297.94 | 300.28 | 297.78 | -0.05% | -0.83% | 764 → 770 |
| Histogram, 128 words, 2 bins | 146.18 | 146.96 | 140.81 | -3.68% | -4.19% | 401 → 403 |
| Histogram, 191 words, 4 bins | 541.56 | 539.96 | 322.80 | -40.39% | -40.22% | 1,279 → 865 |
| Histogram, 191 words, 8 bins | 667.77 | 672.27 | 514.99 | -22.88% | -23.39% | 1,688 → 1,269 |
| Histogram, 256 words, 8 bins | 621.54 | 620.69 | 619.15 | -0.38% | -0.25% | 1,524 → 1,530 |
| Histogram, 511 words, 4 bins | 866.79 | 867.32 | 639.62 | -26.21% | -26.25% | 2,019 → 1,745 |
| SAD, 1 blocks | 25.28 | 24.21 | 23.91 | -5.43% | -1.24% | 70 → 69 |
| SAD, 2 blocks | 43.38 | 42.25 | 42.43 | -2.19% | +0.42% | 128 → 127 |
| SAD, 3 blocks | 60.51 | 59.70 | 60.35 | -0.28% | +1.09% | 173 → 172 |
| SAD, 4 blocks | 77.98 | 75.55 | 76.12 | -2.39% | +0.75% | 222 → 220 |
| SAD, 5 blocks | 101.74 | 100.87 | 101.17 | -0.56% | +0.30% | 280 → 278 |
| SAD, 6 blocks | 119.40 | 117.62 | 118.74 | -0.55% | +0.95% | 330 → 328 |
| SAD, 7 blocks | 135.96 | 134.75 | 135.45 | -0.38% | +0.52% | 381 → 379 |
| SAD, 8 blocks | 147.83 | 144.11 | 144.12 | -2.51% | +0.01% | 487 → 485 |
| SAD, 13 blocks | 244.54 | 242.98 | 242.63 | -0.78% | -0.14% | 752 → 750 |
| SAD, 16 blocks | 284.66 | 279.71 | 279.37 | -1.86% | -0.12% | 1,016 → 1,014 |
| SAD, 17 blocks | 310.19 | 308.71 | 307.78 | -0.78% | -0.30% | 1,076 → 1,074 |
| SAD, 18 blocks | 325.94 | 322.06 | 325.01 | -0.29% | +0.92% | 1,126 → 1,124 |
| SAD, 24 blocks | 422.18 | 418.61 | 419.25 | -0.69% | +0.15% | 1,545 → 1,543 |
| SAD, 26 blocks | 463.80 | 461.34 | 463.72 | -0.02% | +0.52% | 1,655 → 1,653 |
| SAD, 27 blocks | 481.27 | 479.83 | 481.19 | -0.02% | +0.28% | 1,706 → 1,704 |
| SAD, 28 blocks | 494.08 | 494.23 | 493.26 | -0.17% | -0.20% | 1,753 → 1,751 |
| SAD, 29 blocks | 519.20 | 519.05 | 519.28 | +0.02% | +0.04% | 1,810 → 1,808 |
| SAD, 32 blocks | 556.56 | 555.71 | 556.26 | -0.05% | +0.10% | 2,071 → 2,068 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Main | Starting | Optimized | vs main | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 25.26 | 24.30 | 23.93 | -5.27% | -1.54% |
| 1 | 1 | 25.15 | 24.05 | 23.90 | -4.94% | -0.61% |
| 1 | 2 | 25.19 | 24.07 | 23.91 | -5.07% | -0.68% |
| 1 | 3 | 25.24 | 24.09 | 23.90 | -5.29% | -0.78% |
| 2 | 0 | 43.39 | 42.44 | 42.43 | -2.21% | -0.01% |
| 2 | 1 | 43.39 | 42.20 | 42.41 | -2.25% | +0.50% |
| 2 | 2 | 43.40 | 42.29 | 42.43 | -2.23% | +0.34% |
| 2 | 3 | 43.37 | 42.24 | 42.43 | -2.15% | +0.45% |
| 3 | 0 | 60.50 | 59.70 | 60.34 | -0.28% | +1.06% |
| 3 | 1 | 60.48 | 59.68 | 60.33 | -0.24% | +1.09% |
| 3 | 2 | 60.50 | 59.63 | 60.32 | -0.29% | +1.15% |
| 3 | 3 | 60.47 | 59.69 | 60.31 | -0.26% | +1.05% |
| 4 | 0 | 77.88 | 75.56 | 76.18 | -2.19% | +0.81% |
| 4 | 1 | 77.90 | 75.63 | 76.16 | -2.23% | +0.71% |
| 4 | 2 | 78.08 | 75.58 | 76.10 | -2.54% | +0.68% |
| 4 | 3 | 77.95 | 75.50 | 76.16 | -2.30% | +0.87% |
| 5 | 0 | 101.79 | 100.89 | 101.10 | -0.67% | +0.21% |
| 5 | 1 | 101.72 | 100.86 | 101.17 | -0.54% | +0.31% |
| 5 | 2 | 101.76 | 100.83 | 101.16 | -0.59% | +0.33% |
| 5 | 3 | 101.79 | 100.87 | 101.24 | -0.54% | +0.36% |
| 6 | 0 | 119.49 | 117.63 | 118.70 | -0.66% | +0.91% |
| 6 | 1 | 119.33 | 117.60 | 118.67 | -0.55% | +0.91% |
| 6 | 2 | 119.48 | 117.45 | 118.57 | -0.76% | +0.96% |
| 6 | 3 | 119.60 | 117.61 | 118.64 | -0.80% | +0.87% |
| 7 | 0 | 136.09 | 134.83 | 135.48 | -0.44% | +0.48% |
| 7 | 1 | 136.00 | 134.81 | 135.50 | -0.37% | +0.51% |
| 7 | 2 | 136.06 | 134.83 | 135.44 | -0.46% | +0.45% |
| 7 | 3 | 135.88 | 134.79 | 135.44 | -0.32% | +0.48% |
| 8 | 0 | 147.78 | 143.92 | 144.21 | -2.42% | +0.20% |
| 8 | 1 | 147.84 | 144.01 | 144.20 | -2.46% | +0.13% |
| 8 | 2 | 147.84 | 143.85 | 144.12 | -2.51% | +0.19% |
| 8 | 3 | 147.77 | 143.83 | 144.06 | -2.51% | +0.16% |
| 9 | 0 | 171.15 | 170.92 | 171.06 | -0.05% | +0.08% |
| 9 | 1 | 171.16 | 170.95 | 171.04 | -0.07% | +0.05% |
| 9 | 2 | 170.98 | 170.90 | 170.92 | -0.04% | +0.01% |
| 9 | 3 | 171.06 | 170.88 | 170.97 | -0.05% | +0.06% |
| 17 | 0 | 310.36 | 308.89 | 308.06 | -0.74% | -0.27% |
| 17 | 1 | 310.38 | 308.60 | 308.13 | -0.72% | -0.15% |
| 17 | 2 | 309.81 | 308.45 | 307.64 | -0.70% | -0.26% |
| 17 | 3 | 309.84 | 308.43 | 307.56 | -0.74% | -0.28% |
| 24 | 0 | 423.18 | 419.21 | 420.80 | -0.56% | +0.38% |
| 24 | 1 | 423.17 | 418.25 | 419.00 | -0.98% | +0.18% |
| 24 | 2 | 421.30 | 419.17 | 419.06 | -0.53% | -0.03% |
| 24 | 3 | 422.45 | 418.98 | 419.22 | -0.76% | +0.06% |
| 26 | 0 | 465.00 | 460.90 | 464.52 | -0.10% | +0.79% |
| 26 | 1 | 464.48 | 460.90 | 464.32 | -0.03% | +0.74% |
| 26 | 2 | 463.47 | 459.81 | 463.51 | +0.01% | +0.81% |
| 26 | 3 | 463.56 | 459.97 | 463.54 | +0.00% | +0.78% |
| 27 | 0 | 482.16 | 480.08 | 481.84 | -0.07% | +0.37% |
| 27 | 1 | 482.00 | 480.10 | 481.84 | -0.03% | +0.36% |
| 27 | 2 | 480.62 | 478.96 | 481.05 | +0.09% | +0.44% |
| 27 | 3 | 480.89 | 478.73 | 480.77 | -0.03% | +0.43% |
| 28 | 0 | 494.91 | 494.47 | 492.17 | -0.55% | -0.47% |
| 28 | 1 | 495.15 | 495.97 | 492.89 | -0.46% | -0.62% |
| 28 | 2 | 493.26 | 494.24 | 492.14 | -0.23% | -0.42% |
| 28 | 3 | 493.87 | 493.88 | 492.11 | -0.36% | -0.36% |
| 29 | 0 | 519.72 | 517.70 | 519.21 | -0.10% | +0.29% |
| 29 | 1 | 519.36 | 518.81 | 518.73 | -0.12% | -0.01% |
| 29 | 2 | 518.03 | 518.13 | 518.06 | +0.01% | -0.01% |
| 29 | 3 | 518.65 | 518.14 | 517.47 | -0.23% | -0.13% |
| 32 | 0 | 555.81 | 555.12 | 556.16 | +0.06% | +0.19% |
| 32 | 1 | 556.70 | 555.93 | 555.43 | -0.23% | -0.09% |
| 32 | 2 | 554.84 | 555.89 | 554.77 | -0.01% | -0.20% |
| 32 | 3 | 555.49 | 555.44 | 554.89 | -0.11% | -0.10% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the main worker (`8437574`), the push (`be1de4a`) and the grouped loop (`172bb33`), in that order. The first two binary hashes match the [main comparison](main.json) and [previous run](../overlap/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 12,332.85 → 12,349.79 → 12,328.16 | 13.19 → 14.87 → 13.89 | 0.33 → 0.31 → 0.31 |
| 1 | 12,416.31 → 12,412.13 → 12,413.47 | 18.62 → 18.55 → 18.48 | 0.27 → 0.28 → 0.30 |
| 2 | 12,291.34 → 12,342.84 → 12,267.03 | 14.57 → 16.53 → 13.37 | 0.22 → 0.22 → 0.22 |
| 3 | 12,303.92 → 12,248.17 → 12,235.89 | 15.05 → 12.18 → 12.12 | 0.24 → 0.22 → 0.24 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 12,486.70 → 12,503.90 | 21.24 → 20.48 | 0.58 → 0.27 |
| 800 | 13,515.91 → 13,683.69 | 37.39 → 35.09 | 0.41 → 0.47 |
| 832 | 14,679.36 → 14,710.55 | 32.01 → 39.93 | 0.81 → 0.69 |
| 864 | 17,860.08 → 17,603.72 | 16.85 → 10.03 | 0.77 → 0.60 |
| 896 | 22,622.81 → 22,506.00 | 30.99 → 28.38 | 0.63 → 0.47 |
| 928 | 34,708.59 → 34,318.29 | 63.67 → 44.30 | 1.25 → 0.91 |
| 960 | 40,538.16 → 41,158.68 | 67.59 → 80.46 | 0.62 → 1.10 |
| 992 | 75,819.96 → 75,839.56 | 77.01 → 82.20 | 2.46 → 3.39 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,462 | 20,547 |
| 128 | 20,394 | 20,358 |
| 64 | 20,915 | 20,863 |
| 32 | 21,875 | 21,925 |
| 16 | 16,626 | 16,630 |
| 8 | 8,348 | 8,345 |
| 4 | 4,228 | 4,217 |
| 2 | 1,676 | 1,672 |
| 1 | 1,229 | 1,231 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 16 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|---:|
| 31 | 294 → 294 (+0.0%) | 328 → 324 (-1.2%) | 318 → 317 (-0.3%) | 355 → 354 (-0.3%) | 455 → 455 (-0.1%) | 739 → 741 (+0.3%) |
| 32 | 241 → 238 (-1.1%) | 253 → 245 (-3.0%) | 172 → 169 (-2.0%) | 133 → 130 (-2.8%) | 106 → 105 (-1.4%) | 95 → 92 (-2.4%) |
| 64 | 394 → 392 (-0.6%) | 382 → 373 (-2.2%) | 236 → 233 (-1.2%) | 165 → 161 (-2.4%) | 117 → 117 (-0.2%) | 104 → 105 (+1.2%) |
| 96 | 551 → 549 (-0.4%) | 517 → 502 (-3.0%) | 302 → 299 (-0.8%) | 196 → 193 (-1.1%) | 132 → 132 (-0.1%) | 116 → 112 (-3.3%) |
| 127 | 764 → 761 (-0.3%) | 742 → 655 (-11.7%) | 542 → 392 (-27.7%) | 476 → 263 (-44.8%) | 512 → 511 (-0.3%) | 769 → 766 (-0.4%) |
| 128 | 718 → 716 (-0.4%) | 638 → 630 (-1.3%) | 365 → 361 (-1.1%) | 227 → 226 (-0.8%) | 147 → 141 (-4.4%) | 122 → 117 (-4.1%) |
| 191 | 1,087 → 1,085 (-0.2%) | 1,007 → 910 (-9.6%) | 672 → 513 (-23.7%) | 542 → 322 (-40.6%) | 544 → 541 (-0.6%) | 780 → 781 (+0.1%) |
| 256 | 1,350 → 1,351 (+0.1%) | 1,153 → 1,146 (-0.6%) | 622 → 618 (-0.7%) | 356 → 354 (-0.6%) | 198 → 189 (-4.3%) | 156 → 154 (-1.2%) |
| 384 | 1,967 → 1,966 (-0.1%) | 1,665 → 1,660 (-0.3%) | 879 → 875 (-0.4%) | 486 → 481 (-0.9%) | 242 → 238 (-1.9%) | 193 → 191 (-1.3%) |
| 511 | 2,627 → 2,628 (+0.0%) | 2,295 → 2,178 (-5.1%) | 1,314 → 1,153 (-12.2%) | 868 → 643 (-25.9%) | 664 → 662 (-0.3%) | 879 → 871 (-0.9%) |
| 512 | 2,588 → 2,592 (+0.1%) | 2,180 → 2,170 (-0.5%) | 1,138 → 1,133 (-0.4%) | 613 → 610 (-0.5%) | 295 → 288 (-2.6%) | 228 → 226 (-1.1%) |

## Histogram on individual cores

In this [additional check](histogram-repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Words / bins | Core | Main | Starting | Optimized | vs main | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 31/16 | 0 | 338.90 | 340.37 | 324.91 | -4.13% | -4.54% |
| 31/16 | 1 | 326.38 | 326.41 | 324.52 | -0.57% | -0.58% |
| 31/16 | 2 | 325.84 | 326.31 | 325.03 | -0.25% | -0.39% |
| 31/16 | 3 | 324.81 | 325.22 | 335.03 | +3.15% | +3.02% |
| 32/16 | 0 | 250.98 | 252.91 | 245.51 | -2.18% | -2.92% |
| 32/16 | 1 | 260.14 | 252.87 | 249.01 | -4.28% | -1.53% |
| 32/16 | 2 | 251.09 | 255.28 | 246.71 | -1.74% | -3.36% |
| 32/16 | 3 | 251.53 | 252.19 | 244.84 | -2.66% | -2.91% |
| 96/1 | 0 | 112.79 | 116.49 | 113.10 | +0.27% | -2.91% |
| 96/1 | 1 | 112.77 | 115.82 | 113.11 | +0.30% | -2.34% |
| 96/1 | 2 | 112.87 | 115.77 | 111.35 | -1.34% | -3.81% |
| 96/1 | 3 | 112.78 | 116.37 | 113.04 | +0.23% | -2.86% |
| 96/4 | 0 | 196.84 | 196.91 | 194.91 | -0.98% | -1.02% |
| 96/4 | 1 | 198.38 | 195.53 | 194.92 | -1.74% | -0.31% |
| 96/4 | 2 | 196.35 | 199.17 | 192.97 | -1.72% | -3.11% |
| 96/4 | 3 | 200.40 | 195.50 | 194.72 | -2.84% | -0.40% |
| 191/4 | 0 | 539.10 | 538.70 | 323.14 | -40.06% | -40.02% |
| 191/4 | 1 | 542.71 | 539.63 | 322.92 | -40.50% | -40.16% |
| 191/4 | 2 | 540.82 | 539.51 | 322.23 | -40.42% | -40.27% |
| 191/4 | 3 | 541.46 | 539.57 | 323.08 | -40.33% | -40.12% |
| 511/4 | 0 | 866.42 | 866.88 | 642.36 | -25.86% | -25.90% |
| 511/4 | 1 | 866.94 | 866.94 | 642.04 | -25.94% | -25.94% |
| 511/4 | 2 | 866.19 | 866.79 | 642.20 | -25.86% | -25.91% |
| 511/4 | 3 | 865.33 | 867.13 | 641.23 | -25.90% | -26.05% |
| full/4 | 0 | 4225.77 | 4220.07 | 4243.58 | +0.42% | +0.56% |
| full/4 | 1 | 4226.51 | 4223.84 | 4234.66 | +0.19% | +0.26% |
| full/4 | 2 | 4217.02 | 4219.26 | 4228.01 | +0.26% | +0.21% |
| full/4 | 3 | 4221.64 | 4220.57 | 4230.59 | +0.21% | +0.24% |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.0 | 23.9 | -0.2% |
| Block SAD | 2 | 42.3 | 42.5 | +0.4% |
| Block SAD | 3 | 59.6 | 60.4 | +1.3% |
| Block SAD | 4 | 75.6 | 76.1 | +0.7% |
| Block SAD | 5 | 100.8 | 101.3 | +0.4% |
| Block SAD | 6 | 117.5 | 118.7 | +1.0% |
| Block SAD | 7 | 134.9 | 135.4 | +0.3% |
| Block SAD | 8 | 144.2 | 144.3 | 0.0% |
| Block SAD | 9 | 170.8 | 171.2 | +0.2% |
| Block SAD | 10 | 185.5 | 187.1 | +0.9% |
| Block SAD | 11 | 204.8 | 205.2 | +0.2% |
| Block SAD | 12 | 219.3 | 219.3 | 0.0% |
| Block SAD | 13 | 242.7 | 242.4 | -0.1% |
| Block SAD | 14 | 259.9 | 258.8 | -0.4% |
| Block SAD | 15 | 278.0 | 278.9 | +0.3% |
| Block SAD | 16 | 280.8 | 280.4 | -0.1% |
| Block SAD | 17 | 308.5 | 308.6 | 0.0% |
| Block SAD | 18 | 321.1 | 325.1 | +1.2% |
| Block SAD | 19 | 342.3 | 342.4 | 0.0% |
| Block SAD | 20 | 356.1 | 352.6 | -1.0% |
| Block SAD | 21 | 379.9 | 381.3 | +0.4% |
| Block SAD | 22 | 397.4 | 396.9 | -0.1% |
| Block SAD | 23 | 417.7 | 414.3 | -0.8% |
| Block SAD | 24 | 419.5 | 419.3 | -0.1% |
| Block SAD | 25 | 448.3 | 446.6 | -0.4% |
| Block SAD | 26 | 459.9 | 464.4 | +1.0% |
| Block SAD | 27 | 479.2 | 481.7 | +0.5% |
| Block SAD | 28 | 493.5 | 494.2 | +0.1% |
| Block SAD | 29 | 517.9 | 518.1 | +0.1% |
| Block SAD | 30 | 535.0 | 534.4 | -0.1% |
| Block SAD | 31 | 552.6 | 554.8 | +0.4% |
| Block SAD | 32 | 556.2 | 553.8 | -0.4% |
| Q8 dot | 1 | 8.0 | 8.0 | -0.3% |
| Q8 dot | 2 | 9.5 | 9.2 | -3.3% |
| Q8 dot | 3 | 11.0 | 10.6 | -3.4% |
| Q8 dot | 4 | 12.0 | 11.7 | -2.7% |
| Q8 dot | 5 | 15.1 | 14.7 | -3.1% |
| Q8 dot | 6 | 17.1 | 16.7 | -2.2% |
| Q8 dot | 7 | 19.0 | 19.0 | -0.1% |
| Q8 dot | 8 | 21.3 | 20.8 | -2.6% |
| Q8 dot | 9 | 24.2 | 24.2 | -0.1% |
| Q8 dot | 10 | 26.0 | 26.2 | +0.7% |
| Q8 dot | 11 | 28.2 | 27.9 | -1.0% |
| Q8 dot | 12 | 29.4 | 29.3 | -0.5% |
| Q8 dot | 13 | 32.6 | 32.2 | -1.3% |
| Q8 dot | 14 | 34.6 | 34.4 | -0.6% |
| Q8 dot | 15 | 36.7 | 36.6 | -0.3% |
| Q8 dot | 16 | 38.0 | 37.8 | -0.5% |
| Q8 dot | 17 | 40.9 | 40.8 | -0.3% |
| Q8 dot | 18 | 42.9 | 42.7 | -0.4% |
| Q8 dot | 19 | 44.7 | 44.7 | 0.0% |
| Q8 dot | 20 | 46.0 | 46.0 | 0.0% |
| Q8 dot | 21 | 48.9 | 49.0 | 0.0% |
| Q8 dot | 22 | 50.9 | 50.8 | -0.3% |
| Q8 dot | 23 | 52.7 | 52.4 | -0.6% |
| Q8 dot | 24 | 54.3 | 54.3 | 0.0% |
| Q8 dot | 25 | 57.2 | 57.3 | +0.2% |
| Q8 dot | 26 | 58.7 | 58.3 | -0.7% |
| Q8 dot | 27 | 61.3 | 60.6 | -1.1% |
| Q8 dot | 28 | 62.5 | 62.5 | 0.0% |
| Q8 dot | 29 | 64.8 | 65.2 | +0.5% |
| Q8 dot | 30 | 67.1 | 67.0 | -0.1% |
| Q8 dot | 31 | 69.4 | 69.3 | -0.1% |
| Q8 dot | 32 | 71.9 | 71.8 | 0.0% |
| Q8 dot | 33 | 75.2 | 75.5 | +0.3% |
| Q8 dot | 47 | 104.1 | 104.1 | -0.1% |
| Q8 dot | 63 | 135.0 | 134.8 | -0.1% |
| Q8 dot | 64 | 136.8 | 136.8 | +0.1% |
| Q8 dot | 128 | 267.1 | 267.2 | 0.0% |
| Q8 dot | 255 | 543.0 | 543.3 | +0.1% |
| Q8 dot | 256 | 554.3 | 541.8 | -2.3% |

## Isolating the Pi changes on FTLC 0.6.2

The Pi first ran [all 15 workloads](initial.json) with [board monitoring](initial-thermal.csv) and a [paired control](initial-control.json) at `f986393` on FTLC 0.5.9. Main then integrated FTLC 0.6.2. The merge at `871a70b` changed all three FTFTLC executables. Its [four-compiler run](merged-first.json), [board readings](merged-first-thermal.csv), [comparison with the push](merged-first-control.json) and [comparison with main](merged-first-main.json) are separate from the final measurements.

The first [Q8](merged-first-q8.csv) and [SAD](merged-first-regressions.csv) checks after the merge exposed extra instructions on each trip through the caller. The Pi reran the suite after the loop changes at `172bb33`, which also includes main through `b568102`. The table at the top uses this last run.

The [comparison below](main.json) uses FTLC 0.6.2 on both sides. It compares main at `8437574` with `172bb33`. The previous push at `be1de4a` used FTLC 0.5.9. All three native builds matched their cross-built executables byte for byte.
On 0 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9638 → 6.9564 | -0.1% | 16,630.5 → 16,623.7 | 0.0% | 41,374.0 → 41,371.0 | 0.0% |
| Lookup | 5.1260 → 5.1202 | -0.1% | 12,247.1 → 12,234.4 | -0.1% | 41,965.0 → 41,949.0 | 0.0% |
| Histogram | 8.5786 → 8.5782 | 0.0% | 20,493.3 → 20,490.1 | 0.0% | 67,196.0 → 67,198.0 | 0.0% |
| Block SAD | 0.2324 → 0.2326 | +0.1% | 555.6 → 555.3 | 0.0% | 2,078.0 → 2,068.0 | -0.5% |
| Q8 dot | 0.2303 → 0.2305 | +0.1% | 550.1 → 550.5 | +0.1% | 1,600.0 → 1,597.0 | -0.2% |

The 71 lengths above compare against the push. The three-way checks give cycles for main without the Pi changes, the previous push and the tuned build, in that order.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the main, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The main worker came from `8437574` and the starting worker from `be1de4a`. Their SHA-256 hashes match the [main comparison](main.json) and [previous run](../overlap/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Main | Starting | Optimized | vs main | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 9.03 | 8.02 | 8.02 | -11.23% | -0.06% |
| Q8 dot | 2 | 10.00 | 9.50 | 9.24 | -7.65% | -2.80% |
| Q8 dot | 3 | 11.50 | 11.00 | 10.63 | -7.59% | -3.39% |
| Q8 dot | 4 | 12.01 | 12.00 | 11.67 | -2.78% | -2.76% |
| Q8 dot | 5 | 15.63 | 15.13 | 14.64 | -6.37% | -3.28% |
| Q8 dot | 6 | 17.32 | 17.06 | 16.78 | -3.15% | -1.67% |
| Q8 dot | 7 | 19.51 | 19.01 | 18.98 | -2.70% | -0.14% |
| Q8 dot | 8 | 21.20 | 21.27 | 20.80 | -1.89% | -2.23% |
| Q8 dot | 9 | 24.34 | 24.19 | 24.24 | -0.43% | +0.21% |
| Q8 dot | 10 | 26.28 | 26.01 | 26.17 | -0.42% | +0.62% |
| Q8 dot | 11 | 28.21 | 28.17 | 27.92 | -1.04% | -0.88% |
| Q8 dot | 12 | 29.57 | 29.41 | 29.26 | -1.06% | -0.54% |
| Q8 dot | 13 | 32.87 | 32.65 | 32.12 | -2.27% | -1.62% |
| Q8 dot | 14 | 35.14 | 34.56 | 34.32 | -2.31% | -0.68% |
| Q8 dot | 15 | 37.21 | 36.70 | 36.56 | -1.74% | -0.38% |
| Q8 dot | 16 | 38.66 | 38.02 | 37.81 | -2.19% | -0.55% |
| Q8 dot | 17 | 41.80 | 40.86 | 40.78 | -2.45% | -0.20% |
| Q8 dot | 18 | 43.59 | 42.88 | 42.74 | -1.96% | -0.32% |
| Q8 dot | 19 | 45.40 | 44.82 | 44.67 | -1.60% | -0.32% |
| Q8 dot | 20 | 46.69 | 45.93 | 45.97 | -1.53% | +0.09% |
| Q8 dot | 21 | 49.67 | 48.94 | 48.97 | -1.41% | +0.05% |
| Q8 dot | 22 | 51.52 | 50.91 | 50.75 | -1.50% | -0.31% |
| Q8 dot | 23 | 53.27 | 52.69 | 52.35 | -1.73% | -0.65% |
| Q8 dot | 24 | 54.91 | 54.28 | 54.30 | -1.11% | +0.04% |
| Q8 dot | 25 | 58.20 | 57.18 | 57.28 | -1.57% | +0.17% |
| Q8 dot | 26 | 59.32 | 58.64 | 58.30 | -1.73% | -0.57% |
| Q8 dot | 27 | 61.13 | 61.21 | 60.60 | -0.86% | -0.99% |
| Q8 dot | 28 | 63.33 | 62.43 | 62.50 | -1.32% | +0.10% |
| Q8 dot | 29 | 65.81 | 64.86 | 65.19 | -0.95% | +0.51% |
| Q8 dot | 30 | 67.87 | 67.12 | 67.01 | -1.26% | -0.16% |
| Q8 dot | 31 | 70.11 | 69.37 | 69.33 | -1.11% | -0.06% |
| Q8 dot | 32 | 72.71 | 71.85 | 71.82 | -1.23% | -0.04% |
| Q8 dot | 33 | 76.00 | 75.57 | 75.48 | -0.69% | -0.12% |
| Q8 dot | 255 | 546.04 | 543.53 | 543.26 | -0.51% | -0.05% |
| Q8 dot | 256 | 552.35 | 548.67 | 549.04 | -0.60% | +0.07% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Main | Starting | Optimized | vs main | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 10.00 | 9.50 | 9.29 | -7.14% | -2.23% |
| 2 | 1 | 10.00 | 9.50 | 9.26 | -7.39% | -2.51% |
| 2 | 2 | 10.00 | 9.50 | 9.22 | -7.84% | -2.99% |
| 2 | 3 | 10.00 | 9.50 | 9.11 | -8.97% | -4.18% |
| 3 | 0 | 11.51 | 11.00 | 10.61 | -7.78% | -3.57% |
| 3 | 1 | 11.51 | 11.00 | 10.63 | -7.61% | -3.37% |
| 3 | 2 | 11.50 | 11.00 | 10.64 | -7.49% | -3.27% |
| 3 | 3 | 11.50 | 11.00 | 10.60 | -7.86% | -3.67% |
| 4 | 0 | 12.01 | 12.00 | 11.66 | -2.88% | -2.82% |
| 4 | 1 | 12.01 | 12.00 | 11.69 | -2.64% | -2.59% |
| 4 | 2 | 12.01 | 12.00 | 11.65 | -2.99% | -2.96% |
| 4 | 3 | 12.01 | 12.00 | 11.71 | -2.48% | -2.44% |
| 5 | 0 | 15.60 | 15.15 | 14.65 | -6.10% | -3.30% |
| 5 | 1 | 15.70 | 15.11 | 14.63 | -6.79% | -3.14% |
| 5 | 2 | 15.64 | 15.10 | 14.60 | -6.69% | -3.34% |
| 5 | 3 | 15.58 | 15.10 | 14.62 | -6.14% | -3.18% |
| 6 | 0 | 17.26 | 17.06 | 16.76 | -2.86% | -1.72% |
| 6 | 1 | 17.26 | 17.05 | 16.78 | -2.75% | -1.61% |
| 6 | 2 | 17.32 | 17.06 | 16.74 | -3.36% | -1.84% |
| 6 | 3 | 17.36 | 17.06 | 16.74 | -3.55% | -1.84% |
| 7 | 0 | 19.51 | 19.01 | 18.98 | -2.70% | -0.11% |
| 7 | 1 | 19.51 | 19.00 | 18.98 | -2.73% | -0.13% |
| 7 | 2 | 19.51 | 19.01 | 18.99 | -2.65% | -0.10% |
| 7 | 3 | 19.51 | 19.01 | 18.98 | -2.69% | -0.13% |
| 8 | 0 | 21.20 | 21.25 | 20.80 | -1.85% | -2.11% |
| 8 | 1 | 21.19 | 21.32 | 20.78 | -1.92% | -2.54% |
| 8 | 2 | 21.14 | 21.37 | 20.80 | -1.61% | -2.71% |
| 8 | 3 | 21.18 | 21.35 | 20.80 | -1.79% | -2.56% |
| 10 | 0 | 26.31 | 26.01 | 26.17 | -0.53% | +0.60% |
| 10 | 1 | 26.32 | 26.01 | 26.19 | -0.50% | +0.66% |
| 10 | 2 | 26.30 | 26.01 | 26.17 | -0.51% | +0.60% |
| 10 | 3 | 26.29 | 26.01 | 26.19 | -0.37% | +0.68% |
| 14 | 0 | 35.14 | 34.57 | 34.38 | -2.17% | -0.56% |
| 14 | 1 | 35.11 | 34.58 | 34.30 | -2.29% | -0.79% |
| 14 | 2 | 35.14 | 34.58 | 34.33 | -2.32% | -0.73% |
| 14 | 3 | 35.12 | 34.58 | 34.32 | -2.29% | -0.75% |
| 16 | 0 | 39.14 | 38.01 | 37.81 | -3.40% | -0.53% |
| 16 | 1 | 38.65 | 38.03 | 37.81 | -2.19% | -0.60% |
| 16 | 2 | 38.65 | 38.01 | 37.79 | -2.21% | -0.58% |
| 16 | 3 | 38.64 | 38.03 | 37.81 | -2.15% | -0.57% |
| 17 | 0 | 41.80 | 40.85 | 40.80 | -2.39% | -0.12% |
| 17 | 1 | 41.81 | 40.86 | 40.78 | -2.46% | -0.20% |
| 17 | 2 | 41.79 | 40.84 | 40.75 | -2.48% | -0.22% |
| 17 | 3 | 41.80 | 40.84 | 40.74 | -2.52% | -0.24% |
| 18 | 0 | 43.59 | 42.86 | 42.73 | -1.97% | -0.32% |
| 18 | 1 | 43.59 | 42.88 | 42.71 | -2.03% | -0.40% |
| 18 | 2 | 43.58 | 42.86 | 42.71 | -1.99% | -0.34% |
| 18 | 3 | 43.58 | 42.86 | 42.74 | -1.92% | -0.29% |
| 19 | 0 | 45.43 | 44.78 | 44.73 | -1.54% | -0.12% |
| 19 | 1 | 45.41 | 44.79 | 44.68 | -1.61% | -0.25% |
| 19 | 2 | 45.39 | 44.78 | 44.69 | -1.54% | -0.19% |
| 19 | 3 | 45.40 | 44.75 | 44.67 | -1.61% | -0.17% |
| 20 | 0 | 46.71 | 45.94 | 45.94 | -1.66% | +0.00% |
| 20 | 1 | 46.69 | 45.93 | 45.97 | -1.54% | +0.08% |
| 20 | 2 | 46.69 | 45.93 | 45.94 | -1.61% | +0.02% |
| 20 | 3 | 46.69 | 45.93 | 45.97 | -1.55% | +0.09% |
| 21 | 0 | 49.72 | 48.97 | 48.99 | -1.48% | +0.02% |
| 21 | 1 | 49.67 | 48.98 | 48.98 | -1.39% | -0.01% |
| 21 | 2 | 49.68 | 48.93 | 48.95 | -1.46% | +0.04% |
| 21 | 3 | 49.70 | 48.97 | 48.95 | -1.50% | -0.03% |
| 22 | 0 | 51.49 | 50.93 | 50.76 | -1.41% | -0.33% |
| 22 | 1 | 51.51 | 50.90 | 50.74 | -1.50% | -0.32% |
| 22 | 2 | 51.52 | 50.87 | 50.73 | -1.55% | -0.27% |
| 22 | 3 | 51.46 | 50.91 | 50.75 | -1.38% | -0.32% |
| 23 | 0 | 53.27 | 52.73 | 52.39 | -1.66% | -0.66% |
| 23 | 1 | 53.26 | 52.72 | 54.71 | +2.73% | +3.78% |
| 23 | 2 | 53.25 | 52.68 | 52.36 | -1.67% | -0.62% |
| 23 | 3 | 53.28 | 52.71 | 52.36 | -1.73% | -0.67% |
| 24 | 0 | 54.94 | 54.27 | 54.30 | -1.17% | +0.06% |
| 24 | 1 | 54.90 | 54.29 | 54.31 | -1.07% | +0.03% |
| 24 | 2 | 54.90 | 54.26 | 54.29 | -1.10% | +0.05% |
| 24 | 3 | 54.90 | 54.26 | 54.30 | -1.10% | +0.07% |
| 25 | 0 | 58.17 | 57.17 | 57.27 | -1.54% | +0.17% |
| 25 | 1 | 58.18 | 57.18 | 57.31 | -1.49% | +0.22% |
| 25 | 2 | 58.21 | 57.20 | 57.27 | -1.61% | +0.13% |
| 25 | 3 | 58.18 | 57.16 | 57.30 | -1.51% | +0.25% |
| 26 | 0 | 59.34 | 58.65 | 58.31 | -1.73% | -0.59% |
| 26 | 1 | 59.34 | 58.63 | 58.32 | -1.73% | -0.53% |
| 26 | 2 | 59.32 | 58.61 | 58.30 | -1.72% | -0.53% |
| 26 | 3 | 59.32 | 58.62 | 58.30 | -1.72% | -0.56% |
| 27 | 0 | 61.14 | 61.30 | 60.63 | -0.84% | -1.11% |
| 27 | 1 | 61.16 | 61.26 | 60.66 | -0.80% | -0.97% |
| 27 | 2 | 61.12 | 61.24 | 60.61 | -0.83% | -1.03% |
| 27 | 3 | 61.11 | 61.19 | 60.60 | -0.83% | -0.96% |
| 28 | 0 | 63.38 | 62.45 | 62.49 | -1.40% | +0.08% |
| 28 | 1 | 63.36 | 62.45 | 62.51 | -1.35% | +0.09% |
| 28 | 2 | 63.35 | 62.45 | 62.48 | -1.38% | +0.03% |
| 28 | 3 | 63.32 | 62.44 | 62.48 | -1.33% | +0.07% |
| 29 | 0 | 65.83 | 64.88 | 65.21 | -0.93% | +0.52% |
| 29 | 1 | 65.75 | 64.89 | 65.19 | -0.86% | +0.46% |
| 29 | 2 | 65.80 | 64.85 | 65.14 | -0.99% | +0.44% |
| 29 | 3 | 65.78 | 64.85 | 65.17 | -0.92% | +0.50% |
| 30 | 0 | 67.91 | 67.12 | 67.03 | -1.29% | -0.13% |
| 30 | 1 | 67.89 | 67.12 | 67.04 | -1.25% | -0.12% |
| 30 | 2 | 67.89 | 67.11 | 67.01 | -1.30% | -0.14% |
| 30 | 3 | 67.85 | 67.12 | 67.03 | -1.21% | -0.14% |
| 31 | 0 | 70.07 | 69.39 | 69.37 | -1.01% | -0.03% |
| 31 | 1 | 70.12 | 69.41 | 69.37 | -1.07% | -0.05% |
| 31 | 2 | 70.07 | 69.38 | 69.35 | -1.03% | -0.05% |
| 31 | 3 | 70.08 | 69.38 | 69.32 | -1.07% | -0.09% |
| 32 | 0 | 72.73 | 71.87 | 71.84 | -1.23% | -0.04% |
| 32 | 1 | 72.72 | 71.90 | 71.84 | -1.21% | -0.08% |
| 32 | 2 | 72.69 | 71.85 | 71.83 | -1.18% | -0.04% |
| 32 | 3 | 72.70 | 71.82 | 71.84 | -1.19% | +0.02% |
| 255 | 0 | 544.42 | 545.45 | 544.94 | +0.09% | -0.09% |
| 255 | 1 | 545.34 | 544.90 | 547.08 | +0.32% | +0.40% |
| 255 | 2 | 543.00 | 540.63 | 541.37 | -0.30% | +0.14% |
| 255 | 3 | 542.13 | 541.55 | 543.01 | +0.16% | +0.27% |
| 256 | 0 | 556.42 | 554.62 | 555.01 | -0.25% | +0.07% |
| 256 | 1 | 552.85 | 553.18 | 556.27 | +0.62% | +0.56% |
| 256 | 2 | 546.87 | 546.93 | 545.04 | -0.33% | -0.35% |
| 256 | 3 | 546.72 | 546.79 | 548.70 | +0.36% | +0.35% |

## Q8 repeat at selected lengths

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Main | Starting | Optimized | vs main | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 9.03 | 8.03 | 8.01 | -11.37% | -0.33% |
| 1 | 1 | 9.03 | 8.03 | 8.03 | -11.15% | +0.01% |
| 1 | 2 | 9.03 | 8.03 | 8.03 | -11.15% | -0.07% |
| 1 | 3 | 9.03 | 8.03 | 8.02 | -11.25% | -0.18% |
| 8 | 0 | 21.19 | 21.30 | 20.81 | -1.77% | -2.29% |
| 8 | 1 | 21.18 | 21.28 | 20.80 | -1.77% | -2.25% |
| 8 | 2 | 21.18 | 21.26 | 20.79 | -1.84% | -2.21% |
| 8 | 3 | 21.20 | 21.32 | 20.79 | -1.94% | -2.49% |
| 9 | 0 | 24.31 | 24.16 | 24.26 | -0.22% | +0.39% |
| 9 | 1 | 24.30 | 24.18 | 24.22 | -0.37% | +0.14% |
| 9 | 2 | 24.30 | 24.19 | 24.23 | -0.28% | +0.18% |
| 9 | 3 | 24.34 | 24.15 | 24.26 | -0.34% | +0.45% |
| 10 | 0 | 26.25 | 26.01 | 26.20 | -0.16% | +0.73% |
| 10 | 1 | 26.24 | 26.02 | 26.14 | -0.38% | +0.49% |
| 10 | 2 | 26.24 | 26.01 | 26.16 | -0.33% | +0.54% |
| 10 | 3 | 26.26 | 26.01 | 26.19 | -0.26% | +0.68% |
| 14 | 0 | 35.10 | 34.57 | 34.43 | -1.91% | -0.42% |
| 14 | 1 | 35.17 | 34.56 | 34.26 | -2.59% | -0.88% |
| 14 | 2 | 35.14 | 34.59 | 34.28 | -2.45% | -0.91% |
| 14 | 3 | 35.13 | 34.58 | 34.31 | -2.34% | -0.80% |
| 18 | 0 | 43.59 | 42.87 | 42.74 | -1.95% | -0.31% |
| 18 | 1 | 43.60 | 42.87 | 42.73 | -1.99% | -0.33% |
| 18 | 2 | 43.58 | 42.86 | 42.73 | -1.93% | -0.29% |
| 18 | 3 | 43.58 | 42.86 | 42.70 | -2.02% | -0.36% |
| 23 | 0 | 53.26 | 52.74 | 52.35 | -1.71% | -0.73% |
| 23 | 1 | 53.30 | 52.78 | 52.34 | -1.80% | -0.83% |
| 23 | 2 | 53.26 | 52.68 | 52.34 | -1.73% | -0.64% |
| 23 | 3 | 53.28 | 52.74 | 52.32 | -1.80% | -0.79% |
| 27 | 0 | 61.12 | 61.21 | 60.62 | -0.82% | -0.96% |
| 27 | 1 | 61.14 | 61.23 | 60.64 | -0.81% | -0.96% |
| 27 | 2 | 61.13 | 61.19 | 60.59 | -0.88% | -0.98% |
| 27 | 3 | 61.14 | 61.23 | 60.59 | -0.90% | -1.05% |
| 28 | 0 | 63.39 | 62.46 | 62.51 | -1.38% | +0.08% |
| 28 | 1 | 63.38 | 62.45 | 62.51 | -1.36% | +0.11% |
| 28 | 2 | 63.32 | 62.43 | 62.49 | -1.32% | +0.09% |
| 28 | 3 | 63.35 | 62.43 | 62.49 | -1.35% | +0.10% |
| 29 | 0 | 65.83 | 64.91 | 65.24 | -0.89% | +0.51% |
| 29 | 1 | 65.81 | 64.91 | 65.18 | -0.97% | +0.41% |
| 29 | 2 | 65.80 | 64.87 | 65.17 | -0.96% | +0.47% |
| 29 | 3 | 65.77 | 64.87 | 65.14 | -0.95% | +0.41% |
| 255 | 0 | 545.81 | 545.45 | 544.11 | -0.31% | -0.24% |
| 255 | 1 | 545.55 | 545.20 | 548.15 | +0.48% | +0.54% |
| 255 | 2 | 542.76 | 542.71 | 541.60 | -0.21% | -0.20% |
| 255 | 3 | 542.52 | 541.40 | 542.22 | -0.05% | +0.15% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.4 | 23.9 | -15.9% |
| Block SAD | 3 | `7744d4a` | 75.1 | 60.3 | -19.7% |
| Block SAD | 4 | `6af77b5` | 79.3 | 76.0 | -4.1% |
| Block SAD | 8 | `7744d4a` | 146.7 | 144.2 | -1.7% |
| Block SAD | 16 | `6af77b5` | 281.7 | 279.2 | -0.9% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -11.0% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.3 | -14.4% |
| Q8 dot | 3 | `6af77b5` | 13.5 | 10.6 | -21.4% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 11.7 | -23.2% |
| Q8 dot | 8 | `6af77b5` | 26.8 | 20.8 | -22.2% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 36.6 | -12.6% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 37.8 | -2.7% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 40.8 | -8.6% |
| Q8 dot | 33 | `7744d4a` | 77.5 | 75.4 | -2.7% |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-02T08:33:14Z to 2027-01-02T08:41:14Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 54.5 to 68.8 °C. Of 96 readings, 0 had nonzero throttle flags.
