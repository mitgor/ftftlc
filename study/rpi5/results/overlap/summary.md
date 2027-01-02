# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.89×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.59× against FTLC, 2.15× against Clang, 2.34× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4826 | 13.8327 | 19.8010 | 19.7272 | FTLC (1.46×) |
| Histogram | 8.6061 | 11.6662 | 11.1141 | 11.4600 | Clang (1.29×) |
| FIR | 7.1799 | 31.9211 | 14.7576 | 34.3847 | Clang (2.06×) |
| Heapsort | 22.6926 | 28.5379 | 31.8967 | 56.7518 | FTLC (1.26×) |
| Gzip | 159.3211 | 352.7268 | 350.4694 | 359.7326 | Clang (2.20×) |
| Composite | 1.6309 | 10.5764 | 4.5165 | 11.0483 | Clang (2.77×) |
| JSON scan | 9.9727 | 31.9391 | 33.5986 | 30.4386 | GCC (3.05×) |
| Varints | 6.9864 | 11.9918 | 11.6983 | 12.8310 | Clang (1.67×) |
| Lookup | 5.1331 | 10.7292 | 11.3109 | 12.0300 | FTLC (2.09×) |
| Fluid | 46.5194 | 76.7143 | 66.7887 | 65.4818 | GCC (1.41×) |
| Q8 dot | 0.2288 | 2.1219 | 0.4128 | 0.3337 | GCC (1.46×) |
| Sobel | 2.8072 | 11.0775 | 11.1201 | 10.3764 | GCC (3.70×) |
| Block SAD | 0.2333 | 0.5589 | 0.8069 | 0.2899 | GCC (1.24×) |
| NGINX hash | 4.9811 | 9.9756 | 9.7708 | 10.4098 | Clang (1.96×) |
| NGINX escape | 5.6662 | 17.1001 | 13.0733 | 15.2353 | Clang (2.31×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9666 → 6.9617 | -0.1% | 16,641.3 → 16,633.7 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 5.2360 → 5.1285 | -2.1% | 12,502.3 → 12,260.7 | -1.9% | 41,975.0 → 41,966.0 | 0.0% |
| Histogram | 8.5799 → 8.5889 | +0.1% | 20,508.5 → 20,504.1 | 0.0% | 67,197.0 → 67,197.0 | 0.0% |
| Block SAD | 0.2321 → 0.2325 | +0.2% | 554.7 → 555.4 | +0.1% | 2,071.0 → 2,071.0 | 0.0% |
| Q8 dot | 0.2300 → 0.2304 | +0.2% | 549.4 → 550.1 | +0.1% | 1,598.0 → 1,598.0 | 0.0% |

[Code generation and safeguards](../../README.md#overlapping-probes-two-bin-counts-and-block-remainders) · [Previous lookup hashes, short histograms and vector tails](../hashes/summary.md)

The starting compiler was built from `98a1deb` on main. The optimized compiler was built from `ed7110a`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,632.94 → 16,632.68 | 41,375.07 → 41,375.07 | 32.05 → 32.05 | 0.20 → 0.21 |
| Lookup | 13,238.95 → 12,682.49 | 41,975.06 → 41,966.06 | 46.43 → 29.99 | 0.38 → 0.30 |
| Histogram | 20,461.32 → 20,474.23 | 67,197.08 → 67,197.08 | 1.80 → 1.34 | 0.46 → 0.54 |
| Block SAD | 555.77 → 553.80 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.02 → 0.01 |
| Q8 dot | 542.25 → 549.19 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.02 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 12,866.98 → 12,495.14 | 41,975.01 → 41,966.01 | 28.32 → 22.90 | 0.32 → 0.37 |
| Histogram | 20,514.87 → 20,509.27 | 67,197.01 → 67,197.01 | 1.79 → 1.65 | 0.43 → 0.41 |
| Block SAD | 554.61 → 556.10 | 2,071.00 → 2,071.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 551.19 → 549.65 | 1,598.00 → 1,598.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 12,753.87 → 12,279.66 | 22.16 → 12.56 | 0.31 → 0.31 |
| 1 | 12,667.80 → 12,359.00 | 18.21 → 15.37 | 0.34 → 0.27 |
| 2 | 12,639.02 → 12,357.00 | 16.71 → 17.53 | 0.29 → 0.29 |
| 3 | 12,635.55 → 12,246.05 | 19.00 → 12.19 | 0.22 → 0.23 |

## Dense lookup, histogram and SAD

The [three-way trials](regressions.csv) rotated the starting position over 15 rounds of about 180 ms per worker. The table gives median user cycles per call. The two control workers match the [earlier measurements](../hashes/control.json) by SHA-256.

| Input | Earlier `4f48d06` | Push `98a1deb` | Tuned `ed7110a` | vs earlier | vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|---:|
| Lookup, 768 slots occupied | 13,155.81 | 12,798.90 | 12,752.21 | -3.07% | -0.36% | 41,975 → 41,966 |
| Lookup, 800 slots occupied | 13,978.24 | 13,690.68 | 13,497.82 | -3.44% | -1.41% | 44,573 → 44,570 |
| Lookup, 832 slots occupied | 15,167.65 | 15,035.16 | 14,525.18 | -4.24% | -3.39% | 48,658 → 48,651 |
| Lookup, 864 slots occupied | 19,124.89 | 18,694.16 | 18,148.81 | -5.10% | -2.92% | 61,269 → 61,201 |
| Lookup, 896 slots occupied | 23,693.42 | 23,216.74 | 22,731.11 | -4.06% | -2.09% | 77,737 → 77,687 |
| Lookup, 928 slots occupied | 35,281.88 | 35,130.13 | 34,361.96 | -2.61% | -2.19% | 120,055 → 119,915 |
| Lookup, 960 slots occupied | 41,987.89 | 40,839.17 | 40,680.14 | -3.11% | -0.39% | 141,445 → 141,152 |
| Lookup, 992 slots occupied | 77,488.35 | 76,450.34 | 75,650.75 | -2.37% | -1.05% | 268,148 → 267,557 |
| Single-bin histogram | 1,259.76 | 1,261.20 | 1,231.12 | -2.27% | -2.38% | 4,120 → 4,091 |
| Two-bin histogram | 2,161.45 | 2,161.12 | 1,679.17 | -22.31% | -22.30% | 5,651 → 4,245 |
| Four-bin histogram | 4,222.44 | 4,224.11 | 4,222.46 | +0.00% | -0.04% | 9,761 → 9,761 |
| Eight-bin histogram | 8,358.26 | 8,357.63 | 8,355.34 | -0.03% | -0.03% | 19,764 → 19,764 |
| Sixteen-bin histogram | 16,632.53 | 16,644.76 | 16,643.96 | +0.07% | -0.00% | 39,289 → 39,289 |
| Histogram, 31 words, 16 bins | 337.55 | 325.64 | 325.67 | -3.52% | +0.01% | 850 → 850 |
| Histogram, 31 words, 256 bins | 291.90 | 296.80 | 293.84 | +0.67% | -1.00% | 850 → 850 |
| Histogram, 32 words, 2 bins | 110.10 | 112.15 | 106.55 | -3.22% | -4.99% | 317 → 308 |
| Histogram, 32 words, 4 bins | 142.47 | 132.48 | 132.33 | -7.12% | -0.11% | 363 → 363 |
| Histogram, 32 words, 8 bins | 187.79 | 172.80 | 173.08 | -7.83% | +0.16% | 460 → 460 |
| Histogram, 32 words, 16 bins | 288.71 | 257.76 | 252.84 | -12.42% | -1.91% | 681 → 681 |
| Histogram, 96 words, 1 bins | 139.20 | 142.39 | 115.74 | -16.85% | -18.71% | 370 → 341 |
| Histogram, 96 words, 4 bins | 204.19 | 195.58 | 196.77 | -3.63% | +0.61% | 511 → 511 |
| Histogram, 96 words, 8 bins | 319.60 | 300.81 | 300.68 | -5.92% | -0.04% | 764 → 764 |
| Histogram, 128 words, 2 bins | 161.81 | 160.27 | 147.05 | -9.12% | -8.25% | 443 → 401 |
| Histogram, 191 words, 4 bins | 539.06 | 539.72 | 540.00 | +0.18% | +0.05% | 1,279 → 1,279 |
| Histogram, 191 words, 8 bins | 679.59 | 671.60 | 673.10 | -0.96% | +0.22% | 1,688 → 1,688 |
| Histogram, 256 words, 8 bins | 637.44 | 620.72 | 622.28 | -2.38% | +0.25% | 1,524 → 1,524 |
| Histogram, 511 words, 4 bins | 853.84 | 867.42 | 867.35 | +1.58% | -0.01% | 2,019 → 2,019 |
| SAD, 1 blocks | 24.01 | 24.12 | 24.20 | +0.80% | +0.34% | 70 → 70 |
| SAD, 2 blocks | 42.75 | 42.19 | 42.32 | -1.01% | +0.30% | 122 → 128 |
| SAD, 3 blocks | 59.92 | 60.22 | 59.67 | -0.42% | -0.91% | 173 → 173 |
| SAD, 4 blocks | 75.74 | 76.60 | 75.60 | -0.18% | -1.31% | 222 → 222 |
| SAD, 5 blocks | 100.83 | 100.69 | 100.86 | +0.02% | +0.17% | 282 → 280 |
| SAD, 6 blocks | 122.43 | 122.31 | 117.61 | -3.94% | -3.84% | 340 → 330 |
| SAD, 7 blocks | 144.75 | 144.64 | 134.81 | -6.87% | -6.80% | 398 → 381 |
| SAD, 8 blocks | 144.05 | 143.79 | 144.10 | +0.03% | +0.21% | 487 → 487 |
| SAD, 13 blocks | 243.39 | 243.32 | 243.10 | -0.12% | -0.09% | 754 → 752 |
| SAD, 16 blocks | 279.81 | 279.67 | 279.89 | +0.03% | +0.08% | 1,016 → 1,016 |
| SAD, 17 blocks | 309.66 | 309.64 | 308.73 | -0.30% | -0.29% | 1,078 → 1,076 |
| SAD, 18 blocks | 329.15 | 328.80 | 322.08 | -2.15% | -2.04% | 1,136 → 1,126 |
| SAD, 24 blocks | 417.05 | 415.31 | 419.08 | +0.49% | +0.91% | 1,545 → 1,545 |
| SAD, 26 blocks | 467.13 | 468.96 | 460.79 | -1.36% | -1.74% | 1,665 → 1,655 |
| SAD, 27 blocks | 492.23 | 487.73 | 479.54 | -2.58% | -1.68% | 1,723 → 1,706 |
| SAD, 28 blocks | 494.30 | 491.53 | 494.38 | +0.02% | +0.58% | 1,753 → 1,753 |
| SAD, 29 blocks | 519.77 | 516.50 | 518.18 | -0.31% | +0.33% | 1,812 → 1,810 |
| SAD, 32 blocks | 557.28 | 554.15 | 556.00 | -0.23% | +0.33% | 2,071 → 2,071 |

## SAD on individual cores

In this [additional check](sad-cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 0 | 24.31 | 24.02 | 24.33 | +0.09% | +1.26% |
| 1 | 1 | 24.02 | 24.40 | 24.02 | +0.00% | -1.55% |
| 1 | 2 | 24.15 | 24.21 | 24.11 | -0.18% | -0.42% |
| 1 | 3 | 24.13 | 24.28 | 24.08 | -0.20% | -0.80% |
| 2 | 0 | 42.72 | 42.17 | 42.20 | -1.21% | +0.08% |
| 2 | 1 | 42.65 | 42.07 | 42.26 | -0.92% | +0.44% |
| 2 | 2 | 42.76 | 42.09 | 42.28 | -1.13% | +0.45% |
| 2 | 3 | 42.73 | 42.16 | 42.20 | -1.23% | +0.09% |
| 3 | 0 | 59.94 | 60.27 | 59.64 | -0.51% | -1.04% |
| 3 | 1 | 59.90 | 60.25 | 59.70 | -0.34% | -0.90% |
| 3 | 2 | 59.88 | 60.22 | 59.64 | -0.41% | -0.96% |
| 3 | 3 | 59.91 | 60.15 | 59.71 | -0.33% | -0.72% |
| 4 | 0 | 75.71 | 76.62 | 75.58 | -0.18% | -1.36% |
| 4 | 1 | 75.64 | 76.58 | 75.62 | -0.02% | -1.25% |
| 4 | 2 | 75.65 | 76.60 | 75.56 | -0.12% | -1.37% |
| 4 | 3 | 75.61 | 76.55 | 75.53 | -0.11% | -1.34% |
| 5 | 0 | 100.88 | 100.70 | 100.85 | -0.03% | +0.15% |
| 5 | 1 | 100.80 | 100.65 | 100.87 | +0.06% | +0.21% |
| 5 | 2 | 100.82 | 100.60 | 100.83 | +0.01% | +0.23% |
| 5 | 3 | 100.80 | 100.60 | 100.82 | +0.02% | +0.22% |
| 6 | 0 | 122.59 | 122.52 | 117.61 | -4.07% | -4.01% |
| 6 | 1 | 122.42 | 122.24 | 117.55 | -3.97% | -3.84% |
| 6 | 2 | 122.38 | 122.35 | 117.49 | -4.00% | -3.97% |
| 6 | 3 | 122.42 | 122.33 | 117.44 | -4.07% | -4.00% |
| 7 | 0 | 144.76 | 144.66 | 134.81 | -6.87% | -6.81% |
| 7 | 1 | 144.70 | 144.68 | 134.80 | -6.84% | -6.83% |
| 7 | 2 | 144.64 | 144.61 | 134.72 | -6.86% | -6.84% |
| 7 | 3 | 144.69 | 144.58 | 134.73 | -6.88% | -6.82% |
| 8 | 0 | 144.15 | 143.71 | 144.08 | -0.05% | +0.25% |
| 8 | 1 | 143.96 | 143.82 | 143.96 | +0.00% | +0.10% |
| 8 | 2 | 144.02 | 143.63 | 143.76 | -0.18% | +0.09% |
| 8 | 3 | 144.03 | 143.59 | 144.24 | +0.14% | +0.46% |
| 9 | 0 | 169.27 | 169.39 | 170.87 | +0.94% | +0.87% |
| 9 | 1 | 169.22 | 169.22 | 171.00 | +1.05% | +1.05% |
| 9 | 2 | 169.20 | 169.16 | 170.94 | +1.03% | +1.05% |
| 9 | 3 | 169.13 | 169.12 | 170.72 | +0.94% | +0.94% |
| 17 | 0 | 310.13 | 310.36 | 308.68 | -0.47% | -0.54% |
| 17 | 1 | 309.85 | 309.54 | 308.61 | -0.40% | -0.30% |
| 17 | 2 | 310.42 | 309.01 | 308.17 | -0.73% | -0.28% |
| 17 | 3 | 309.50 | 309.17 | 308.33 | -0.38% | -0.27% |
| 24 | 0 | 418.48 | 415.24 | 420.00 | +0.36% | +1.15% |
| 24 | 1 | 418.34 | 415.74 | 421.12 | +0.66% | +1.29% |
| 24 | 2 | 417.21 | 414.98 | 418.91 | +0.41% | +0.95% |
| 24 | 3 | 416.56 | 414.42 | 417.63 | +0.26% | +0.78% |
| 26 | 0 | 466.80 | 470.19 | 460.60 | -1.33% | -2.04% |
| 26 | 1 | 466.84 | 469.74 | 460.54 | -1.35% | -1.96% |
| 26 | 2 | 465.90 | 468.68 | 459.64 | -1.34% | -1.93% |
| 26 | 3 | 465.77 | 469.39 | 459.86 | -1.27% | -2.03% |
| 27 | 0 | 492.22 | 486.96 | 480.12 | -2.46% | -1.40% |
| 27 | 1 | 492.85 | 487.82 | 480.28 | -2.55% | -1.55% |
| 27 | 2 | 492.04 | 486.50 | 478.63 | -2.73% | -1.62% |
| 27 | 3 | 491.18 | 486.79 | 478.68 | -2.55% | -1.67% |
| 28 | 0 | 494.54 | 491.13 | 496.04 | +0.30% | +1.00% |
| 28 | 1 | 495.12 | 491.57 | 495.04 | -0.02% | +0.71% |
| 28 | 2 | 493.49 | 489.49 | 494.07 | +0.12% | +0.94% |
| 28 | 3 | 493.29 | 490.56 | 494.01 | +0.15% | +0.70% |
| 29 | 0 | 520.40 | 517.63 | 519.36 | -0.20% | +0.33% |
| 29 | 1 | 519.71 | 518.42 | 518.48 | -0.24% | +0.01% |
| 29 | 2 | 518.55 | 516.24 | 517.12 | -0.28% | +0.17% |
| 29 | 3 | 518.31 | 516.88 | 517.69 | -0.12% | +0.16% |
| 32 | 0 | 557.61 | 554.72 | 556.19 | -0.26% | +0.26% |
| 32 | 1 | 557.42 | 554.22 | 555.92 | -0.27% | +0.31% |
| 32 | 2 | 556.68 | 553.35 | 554.65 | -0.37% | +0.23% |
| 32 | 3 | 555.95 | 553.81 | 554.87 | -0.19% | +0.19% |

## Lookup across three builds

The [three-way check](lookup-verify.csv) compares the earlier worker (`4f48d06`), the push (`98a1deb`) and the grouped loop (`ed7110a`), in that order. The first two binary hashes match the [previous comparison](../hashes/control.json). Each cell gives median user events per call. Each of the six possible orders ran three times per core, about 320 ms per worker per round.

| Core | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 0 | 12,925.38 → 12,623.18 → 12,342.61 | 14.80 → 16.29 → 15.62 | 0.32 → 0.30 → 0.29 |
| 1 | 13,063.58 → 12,763.83 → 12,422.84 | 20.85 → 21.56 → 19.05 | 0.28 → 0.29 → 0.25 |
| 2 | 12,899.06 → 12,530.08 → 12,321.20 | 14.97 → 13.27 → 16.14 | 0.23 → 0.21 → 0.21 |
| 3 | 12,908.27 → 12,562.11 → 12,291.28 | 15.54 → 14.46 → 13.84 | 0.25 → 0.21 → 0.25 |

## Lookup with denser tables

The [occupancy test](lookup-density.csv) fills empty slots in the standard 1,024-slot table by linear probing with additional keys outside the query range. All 2,048 queries and expected outputs stay fixed. Each cell gives starting → optimized median user events per call across eight alternating rounds.

| Occupied slots | Cycles | Branch misses | Cache misses |
|---:|---:|---:|---:|
| 768 | 12,805.08 → 12,517.43 | 26.34 → 23.19 | 0.60 → 0.46 |
| 800 | 13,577.92 → 13,260.60 | 25.82 → 19.41 | 0.32 → 0.53 |
| 832 | 14,697.00 → 14,657.45 | 22.54 → 34.20 | 0.62 → 0.47 |
| 864 | 18,288.66 → 18,054.19 | 31.37 → 27.79 | 0.61 → 0.59 |
| 896 | 23,291.91 → 23,089.28 | 47.07 → 51.11 | 0.76 → 0.83 |
| 928 | 34,899.48 → 34,822.96 | 47.20 → 61.50 | 1.13 → 1.14 |
| 960 | 41,138.98 → 40,075.76 | 37.72 → 22.56 | 1.45 → 1.87 |
| 992 | 76,282.41 → 75,783.39 | 65.45 → 56.54 | 4.16 → 2.74 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,450 | 20,533 |
| 128 | 20,326 | 20,321 |
| 64 | 20,772 | 20,865 |
| 32 | 21,964 | 22,023 |
| 16 | 16,595 | 16,638 |
| 8 | 8,350 | 8,347 |
| 4 | 4,231 | 4,223 |
| 2 | 2,159 | 1,680 |
| 1 | 1,263 | 1,232 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Histogram length and distribution

Each cell shows starting → optimized median user cycles per call across eight [alternating rounds](histogram-lengths.csv). Each word contributes four bytes. The column headings give the number of possible byte values. Each worker's counts were checked against an independent count of the requested prefix.

| Words | 256 bins | 16 bins | 8 bins | 4 bins | 2 bins | 1 bin |
|---:|---:|---:|---:|---:|---:|---:|
| 31 | 296 → 294 (-0.7%) | 325 → 326 (+0.3%) | 318 → 318 (-0.1%) | 355 → 355 (-0.1%) | 455 → 456 (+0.1%) | 739 → 736 (-0.4%) |
| 32 | 241 → 241 (-0.2%) | 254 → 253 (-0.4%) | 172 → 172 (+0.1%) | 132 → 137 (+3.4%) | 112 → 106 (-5.4%) | 120 → 95 (-21.1%) |
| 64 | 396 → 394 (-0.4%) | 382 → 390 (+2.3%) | 236 → 236 (-0.2%) | 165 → 165 (-0.4%) | 128 → 118 (-8.0%) | 131 → 104 (-20.6%) |
| 96 | 553 → 552 (-0.1%) | 511 → 513 (+0.2%) | 300 → 300 (+0.0%) | 196 → 200 (+2.0%) | 144 → 132 (-8.2%) | 142 → 116 (-18.3%) |
| 127 | 767 → 764 (-0.4%) | 742 → 742 (+0.1%) | 542 → 542 (+0.0%) | 474 → 477 (+0.6%) | 529 → 514 (-2.9%) | 793 → 771 (-2.8%) |
| 128 | 722 → 718 (-0.4%) | 637 → 638 (+0.2%) | 365 → 365 (+0.2%) | 228 → 228 (+0.3%) | 160 → 147 (-8.2%) | 147 → 122 (-17.0%) |
| 191 | 1,089 → 1,088 (-0.1%) | 1,007 → 1,008 (+0.1%) | 671 → 674 (+0.4%) | 540 → 539 (-0.2%) | 563 → 543 (-3.6%) | 820 → 783 (-4.6%) |
| 256 | 1,355 → 1,351 (-0.3%) | 1,152 → 1,152 (+0.0%) | 621 → 621 (-0.1%) | 361 → 356 (-1.4%) | 224 → 197 (-12.1%) | 187 → 156 (-16.5%) |
| 384 | 1,966 → 1,966 (+0.0%) | 1,665 → 1,665 (+0.0%) | 880 → 879 (+0.0%) | 485 → 485 (-0.1%) | 287 → 242 (-15.7%) | 223 → 193 (-13.6%) |
| 511 | 2,627 → 2,626 (+0.0%) | 2,296 → 2,294 (-0.1%) | 1,314 → 1,313 (-0.1%) | 868 → 869 (+0.1%) | 720 → 660 (-8.3%) | 906 → 874 (-3.6%) |
| 512 | 2,589 → 2,585 (-0.1%) | 2,177 → 2,180 (+0.1%) | 1,138 → 1,138 (+0.0%) | 617 → 613 (-0.5%) | 354 → 296 (-16.5%) | 258 → 229 (-11.4%) |

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 24.3 | 24.7 | +1.6% |
| Block SAD | 2 | 42.1 | 42.2 | +0.1% |
| Block SAD | 3 | 60.3 | 59.6 | -1.0% |
| Block SAD | 4 | 76.6 | 75.6 | -1.3% |
| Block SAD | 5 | 100.7 | 100.8 | +0.2% |
| Block SAD | 6 | 122.2 | 117.7 | -3.7% |
| Block SAD | 7 | 144.7 | 134.7 | -6.9% |
| Block SAD | 8 | 143.9 | 143.9 | 0.0% |
| Block SAD | 9 | 169.1 | 170.8 | +1.0% |
| Block SAD | 10 | 190.8 | 185.4 | -2.9% |
| Block SAD | 11 | 213.4 | 204.7 | -4.1% |
| Block SAD | 12 | 218.8 | 219.2 | +0.2% |
| Block SAD | 13 | 244.0 | 242.7 | -0.6% |
| Block SAD | 14 | 265.5 | 260.2 | -2.0% |
| Block SAD | 15 | 287.6 | 277.9 | -3.4% |
| Block SAD | 16 | 278.7 | 279.7 | +0.3% |
| Block SAD | 17 | 309.0 | 308.4 | -0.2% |
| Block SAD | 18 | 328.1 | 321.9 | -1.9% |
| Block SAD | 19 | 350.8 | 341.4 | -2.7% |
| Block SAD | 20 | 354.0 | 355.4 | +0.4% |
| Block SAD | 21 | 379.6 | 379.5 | 0.0% |
| Block SAD | 22 | 402.8 | 396.2 | -1.6% |
| Block SAD | 23 | 423.2 | 417.8 | -1.3% |
| Block SAD | 24 | 415.3 | 418.0 | +0.6% |
| Block SAD | 25 | 446.4 | 447.5 | +0.3% |
| Block SAD | 26 | 467.4 | 461.4 | -1.3% |
| Block SAD | 27 | 489.7 | 477.8 | -2.4% |
| Block SAD | 28 | 490.9 | 494.5 | +0.7% |
| Block SAD | 29 | 517.7 | 517.3 | -0.1% |
| Block SAD | 30 | 539.9 | 534.8 | -1.0% |
| Block SAD | 31 | 562.2 | 554.6 | -1.4% |
| Block SAD | 32 | 553.8 | 557.3 | +0.6% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 9.5 | 9.5 | 0.0% |
| Q8 dot | 3 | 11.0 | 11.0 | 0.0% |
| Q8 dot | 4 | 12.0 | 12.0 | 0.0% |
| Q8 dot | 5 | 16.0 | 15.2 | -5.3% |
| Q8 dot | 6 | 17.5 | 17.1 | -2.5% |
| Q8 dot | 7 | 19.0 | 19.0 | 0.0% |
| Q8 dot | 8 | 21.2 | 21.3 | +0.4% |
| Q8 dot | 9 | 25.0 | 24.2 | -3.4% |
| Q8 dot | 10 | 26.5 | 26.0 | -1.9% |
| Q8 dot | 11 | 28.3 | 28.2 | -0.3% |
| Q8 dot | 12 | 29.8 | 29.4 | -1.2% |
| Q8 dot | 13 | 32.9 | 32.7 | -0.5% |
| Q8 dot | 14 | 34.8 | 34.6 | -0.6% |
| Q8 dot | 15 | 36.9 | 36.7 | -0.5% |
| Q8 dot | 16 | 38.1 | 38.0 | -0.2% |
| Q8 dot | 17 | 41.0 | 40.9 | -0.3% |
| Q8 dot | 18 | 42.7 | 42.9 | +0.3% |
| Q8 dot | 19 | 45.2 | 44.8 | -0.9% |
| Q8 dot | 20 | 46.0 | 45.9 | -0.2% |
| Q8 dot | 21 | 49.2 | 49.0 | -0.5% |
| Q8 dot | 22 | 50.9 | 50.9 | 0.0% |
| Q8 dot | 23 | 53.0 | 52.7 | -0.6% |
| Q8 dot | 24 | 54.6 | 54.3 | -0.6% |
| Q8 dot | 25 | 57.4 | 57.2 | -0.4% |
| Q8 dot | 26 | 59.1 | 58.7 | -0.8% |
| Q8 dot | 27 | 61.1 | 61.2 | +0.3% |
| Q8 dot | 28 | 62.3 | 62.5 | +0.2% |
| Q8 dot | 29 | 65.0 | 64.9 | -0.1% |
| Q8 dot | 30 | 67.1 | 67.1 | 0.0% |
| Q8 dot | 31 | 69.5 | 69.4 | -0.2% |
| Q8 dot | 32 | 72.1 | 71.8 | -0.3% |
| Q8 dot | 33 | 75.3 | 75.0 | -0.3% |
| Q8 dot | 47 | 104.6 | 104.0 | -0.6% |
| Q8 dot | 63 | 134.9 | 135.0 | +0.1% |
| Q8 dot | 64 | 137.4 | 136.7 | -0.5% |
| Q8 dot | 128 | 267.9 | 266.9 | -0.3% |
| Q8 dot | 255 | 540.6 | 546.1 | +1.0% |
| Q8 dot | 256 | 552.6 | 541.9 | -1.9% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../hashes/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 short inputs and wide loop remainders

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `4f48d06` and the starting worker from `98a1deb`. Their SHA-256 hashes match the [previous comparison](../hashes/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 1 | 8.02 | 8.03 | 8.03 | +0.13% | +0.04% |
| Q8 dot | 2 | 9.50 | 9.50 | 9.50 | +0.00% | +0.01% |
| Q8 dot | 3 | 11.01 | 11.01 | 11.00 | -0.01% | -0.01% |
| Q8 dot | 4 | 12.00 | 12.00 | 12.00 | -0.00% | -0.00% |
| Q8 dot | 5 | 16.00 | 16.01 | 15.15 | -5.37% | -5.39% |
| Q8 dot | 6 | 17.49 | 17.49 | 17.06 | -2.48% | -2.51% |
| Q8 dot | 7 | 19.01 | 19.01 | 19.01 | -0.00% | -0.01% |
| Q8 dot | 8 | 21.22 | 21.22 | 21.30 | +0.39% | +0.39% |
| Q8 dot | 9 | 25.81 | 24.98 | 24.22 | -6.17% | -3.05% |
| Q8 dot | 10 | 26.51 | 26.51 | 26.02 | -1.87% | -1.84% |
| Q8 dot | 11 | 28.28 | 28.28 | 28.18 | -0.36% | -0.36% |
| Q8 dot | 12 | 29.81 | 29.78 | 29.42 | -1.32% | -1.23% |
| Q8 dot | 13 | 32.83 | 32.82 | 32.62 | -0.64% | -0.60% |
| Q8 dot | 14 | 34.74 | 34.73 | 36.34 | +4.60% | +4.63% |
| Q8 dot | 15 | 36.89 | 36.87 | 36.70 | -0.50% | -0.45% |
| Q8 dot | 16 | 38.14 | 38.13 | 38.03 | -0.30% | -0.27% |
| Q8 dot | 17 | 40.98 | 40.97 | 40.87 | -0.25% | -0.23% |
| Q8 dot | 18 | 42.74 | 42.75 | 42.86 | +0.27% | +0.27% |
| Q8 dot | 19 | 45.19 | 45.18 | 44.81 | -0.82% | -0.81% |
| Q8 dot | 20 | 46.01 | 46.03 | 45.93 | -0.18% | -0.21% |
| Q8 dot | 21 | 49.04 | 49.20 | 48.94 | -0.22% | -0.53% |
| Q8 dot | 22 | 51.22 | 50.92 | 50.90 | -0.61% | -0.04% |
| Q8 dot | 23 | 53.15 | 53.05 | 52.68 | -0.89% | -0.71% |
| Q8 dot | 24 | 54.47 | 54.46 | 54.25 | -0.41% | -0.38% |
| Q8 dot | 25 | 58.04 | 57.42 | 57.20 | -1.44% | -0.39% |
| Q8 dot | 26 | 58.60 | 59.13 | 58.64 | +0.06% | -0.82% |
| Q8 dot | 27 | 61.10 | 61.08 | 61.25 | +0.24% | +0.28% |
| Q8 dot | 28 | 62.35 | 62.38 | 62.44 | +0.15% | +0.11% |
| Q8 dot | 29 | 65.01 | 65.01 | 64.87 | -0.21% | -0.22% |
| Q8 dot | 30 | 67.07 | 67.09 | 67.12 | +0.08% | +0.04% |
| Q8 dot | 31 | 69.57 | 69.56 | 69.38 | -0.28% | -0.27% |
| Q8 dot | 32 | 72.02 | 72.02 | 71.87 | -0.20% | -0.21% |
| Q8 dot | 33 | 75.31 | 75.24 | 75.59 | +0.37% | +0.46% |
| Q8 dot | 255 | 543.46 | 544.59 | 545.16 | +0.31% | +0.10% |
| Q8 dot | 256 | 551.06 | 552.05 | 550.09 | -0.18% | -0.36% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 2 | 0 | 9.50 | 9.50 | 9.50 | -0.02% | -0.01% |
| 2 | 1 | 9.50 | 9.50 | 9.50 | +0.01% | +0.02% |
| 2 | 2 | 9.50 | 9.50 | 9.50 | +0.00% | +0.00% |
| 2 | 3 | 9.50 | 9.50 | 9.50 | -0.01% | +0.01% |
| 3 | 0 | 11.01 | 11.01 | 11.00 | -0.06% | -0.04% |
| 3 | 1 | 11.01 | 11.00 | 11.00 | -0.07% | -0.03% |
| 3 | 2 | 11.00 | 11.00 | 11.00 | +0.00% | -0.01% |
| 3 | 3 | 11.01 | 11.01 | 11.00 | -0.04% | -0.04% |
| 4 | 0 | 12.00 | 12.00 | 12.00 | +0.01% | +0.02% |
| 4 | 1 | 12.00 | 12.00 | 12.00 | -0.03% | -0.01% |
| 4 | 2 | 12.00 | 12.00 | 12.00 | +0.00% | +0.00% |
| 4 | 3 | 12.00 | 12.00 | 12.00 | +0.00% | -0.02% |
| 5 | 0 | 16.01 | 16.00 | 15.13 | -5.48% | -5.45% |
| 5 | 1 | 16.00 | 16.01 | 15.12 | -5.50% | -5.52% |
| 5 | 2 | 16.00 | 16.00 | 15.13 | -5.46% | -5.46% |
| 5 | 3 | 16.00 | 16.01 | 15.14 | -5.40% | -5.40% |
| 6 | 0 | 17.50 | 17.50 | 17.05 | -2.56% | -2.53% |
| 6 | 1 | 17.50 | 17.50 | 17.05 | -2.57% | -2.55% |
| 6 | 2 | 17.50 | 17.50 | 17.05 | -2.56% | -2.59% |
| 6 | 3 | 17.49 | 17.50 | 17.06 | -2.51% | -2.51% |
| 7 | 0 | 19.01 | 19.01 | 19.01 | +0.01% | +0.02% |
| 7 | 1 | 19.01 | 19.01 | 19.01 | +0.00% | -0.01% |
| 7 | 2 | 19.01 | 19.01 | 19.01 | +0.00% | -0.01% |
| 7 | 3 | 19.01 | 19.01 | 19.01 | +0.00% | -0.01% |
| 8 | 0 | 21.19 | 21.22 | 21.29 | +0.46% | +0.31% |
| 8 | 1 | 21.19 | 21.21 | 21.26 | +0.35% | +0.23% |
| 8 | 2 | 21.21 | 21.21 | 21.36 | +0.69% | +0.68% |
| 8 | 3 | 21.21 | 21.19 | 21.34 | +0.62% | +0.69% |
| 10 | 0 | 26.53 | 26.51 | 26.02 | -1.94% | -1.87% |
| 10 | 1 | 26.52 | 26.53 | 26.01 | -1.95% | -1.96% |
| 10 | 2 | 26.51 | 26.51 | 26.01 | -1.89% | -1.89% |
| 10 | 3 | 26.52 | 26.51 | 26.01 | -1.90% | -1.87% |
| 14 | 0 | 34.76 | 34.73 | 34.59 | -0.49% | -0.41% |
| 14 | 1 | 34.74 | 34.74 | 34.58 | -0.45% | -0.47% |
| 14 | 2 | 34.74 | 34.73 | 34.58 | -0.45% | -0.41% |
| 14 | 3 | 34.74 | 34.74 | 34.58 | -0.48% | -0.46% |
| 16 | 0 | 38.12 | 38.14 | 38.06 | -0.16% | -0.21% |
| 16 | 1 | 38.14 | 38.14 | 38.04 | -0.26% | -0.28% |
| 16 | 2 | 38.12 | 38.11 | 37.99 | -0.33% | -0.31% |
| 16 | 3 | 38.12 | 38.12 | 38.02 | -0.25% | -0.27% |
| 17 | 0 | 41.00 | 40.98 | 40.87 | -0.33% | -0.29% |
| 17 | 1 | 40.98 | 40.98 | 40.87 | -0.26% | -0.26% |
| 17 | 2 | 41.00 | 40.96 | 40.83 | -0.39% | -0.30% |
| 17 | 3 | 41.00 | 40.98 | 40.87 | -0.30% | -0.26% |
| 18 | 0 | 42.74 | 42.76 | 42.88 | +0.33% | +0.28% |
| 18 | 1 | 42.71 | 42.80 | 42.87 | +0.36% | +0.16% |
| 18 | 2 | 42.75 | 42.72 | 42.86 | +0.26% | +0.33% |
| 18 | 3 | 42.72 | 42.72 | 42.86 | +0.33% | +0.32% |
| 19 | 0 | 45.20 | 45.17 | 44.80 | -0.89% | -0.82% |
| 19 | 1 | 45.18 | 45.14 | 44.77 | -0.90% | -0.81% |
| 19 | 2 | 45.19 | 45.15 | 44.74 | -0.98% | -0.91% |
| 19 | 3 | 45.19 | 45.17 | 44.82 | -0.81% | -0.77% |
| 20 | 0 | 46.02 | 45.98 | 45.93 | -0.19% | -0.11% |
| 20 | 1 | 45.97 | 49.04 | 45.92 | -0.11% | -6.37% |
| 20 | 2 | 45.97 | 45.98 | 45.93 | -0.09% | -0.11% |
| 20 | 3 | 45.99 | 46.00 | 45.93 | -0.13% | -0.15% |
| 21 | 0 | 49.05 | 49.25 | 49.00 | -0.11% | -0.50% |
| 21 | 1 | 49.01 | 49.17 | 48.95 | -0.12% | -0.45% |
| 21 | 2 | 49.04 | 49.24 | 48.98 | -0.12% | -0.53% |
| 21 | 3 | 49.02 | 49.23 | 48.94 | -0.15% | -0.59% |
| 22 | 0 | 51.17 | 50.87 | 50.91 | -0.51% | +0.08% |
| 22 | 1 | 51.17 | 50.89 | 50.89 | -0.54% | +0.01% |
| 22 | 2 | 51.18 | 50.88 | 50.89 | -0.57% | +0.03% |
| 22 | 3 | 51.22 | 50.87 | 53.14 | +3.76% | +4.48% |
| 23 | 0 | 53.15 | 53.06 | 52.67 | -0.90% | -0.74% |
| 23 | 1 | 53.16 | 53.00 | 52.69 | -0.88% | -0.59% |
| 23 | 2 | 53.11 | 53.04 | 52.69 | -0.78% | -0.65% |
| 23 | 3 | 53.15 | 53.05 | 52.73 | -0.80% | -0.60% |
| 24 | 0 | 54.46 | 54.47 | 54.29 | -0.32% | -0.33% |
| 24 | 1 | 54.51 | 54.47 | 54.30 | -0.38% | -0.30% |
| 24 | 2 | 54.48 | 54.45 | 54.24 | -0.43% | -0.38% |
| 24 | 3 | 54.47 | 54.47 | 54.28 | -0.34% | -0.35% |
| 25 | 0 | 58.04 | 57.43 | 57.22 | -1.41% | -0.36% |
| 25 | 1 | 58.05 | 57.42 | 57.20 | -1.45% | -0.38% |
| 25 | 2 | 58.02 | 57.40 | 57.17 | -1.46% | -0.41% |
| 25 | 3 | 58.05 | 57.40 | 57.17 | -1.52% | -0.41% |
| 26 | 0 | 58.65 | 59.12 | 58.61 | -0.06% | -0.85% |
| 26 | 1 | 58.62 | 59.12 | 58.61 | -0.02% | -0.87% |
| 26 | 2 | 58.65 | 59.10 | 58.62 | -0.05% | -0.82% |
| 26 | 3 | 58.63 | 59.10 | 58.64 | +0.01% | -0.78% |
| 27 | 0 | 61.12 | 61.10 | 61.23 | +0.18% | +0.21% |
| 27 | 1 | 61.20 | 61.08 | 61.22 | +0.02% | +0.23% |
| 27 | 2 | 61.09 | 61.05 | 61.26 | +0.28% | +0.35% |
| 27 | 3 | 61.10 | 61.06 | 61.21 | +0.18% | +0.25% |
| 28 | 0 | 62.34 | 62.36 | 62.45 | +0.17% | +0.14% |
| 28 | 1 | 62.36 | 62.32 | 62.42 | +0.10% | +0.16% |
| 28 | 2 | 62.30 | 62.36 | 62.41 | +0.18% | +0.09% |
| 28 | 3 | 62.32 | 62.34 | 62.43 | +0.17% | +0.14% |
| 29 | 0 | 65.02 | 64.99 | 64.88 | -0.20% | -0.17% |
| 29 | 1 | 65.01 | 65.00 | 64.89 | -0.19% | -0.17% |
| 29 | 2 | 64.97 | 64.98 | 64.86 | -0.17% | -0.18% |
| 29 | 3 | 64.96 | 65.00 | 64.87 | -0.14% | -0.19% |
| 30 | 0 | 67.07 | 67.07 | 67.14 | +0.10% | +0.11% |
| 30 | 1 | 67.08 | 67.10 | 67.14 | +0.09% | +0.06% |
| 30 | 2 | 67.07 | 67.06 | 67.11 | +0.06% | +0.08% |
| 30 | 3 | 67.05 | 67.07 | 67.10 | +0.08% | +0.05% |
| 31 | 0 | 69.59 | 69.57 | 69.40 | -0.28% | -0.25% |
| 31 | 1 | 69.57 | 69.59 | 69.39 | -0.26% | -0.28% |
| 31 | 2 | 69.55 | 69.55 | 69.36 | -0.27% | -0.27% |
| 31 | 3 | 69.55 | 69.55 | 69.39 | -0.23% | -0.24% |
| 32 | 0 | 72.02 | 72.03 | 71.86 | -0.22% | -0.23% |
| 32 | 1 | 72.00 | 72.01 | 71.87 | -0.18% | -0.19% |
| 32 | 2 | 72.00 | 72.00 | 71.83 | -0.24% | -0.23% |
| 32 | 3 | 72.01 | 72.00 | 71.88 | -0.19% | -0.17% |
| 255 | 0 | 543.72 | 546.39 | 545.00 | +0.24% | -0.25% |
| 255 | 1 | 544.88 | 545.91 | 544.13 | -0.14% | -0.33% |
| 255 | 2 | 545.20 | 543.14 | 541.57 | -0.67% | -0.29% |
| 255 | 3 | 542.88 | 541.88 | 542.00 | -0.16% | +0.02% |
| 256 | 0 | 550.96 | 553.61 | 551.74 | +0.14% | -0.34% |
| 256 | 1 | 551.71 | 551.79 | 551.00 | -0.13% | -0.14% |
| 256 | 2 | 547.14 | 546.89 | 545.38 | -0.32% | -0.28% |
| 256 | 3 | 545.52 | 546.58 | 546.86 | +0.25% | +0.05% |

## Q8 repeat at 21, 22, 25, 26, 28 and 255 blocks

In this [additional check](repeat.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 21 | 0 | 49.04 | 49.27 | 48.95 | -0.19% | -0.64% |
| 21 | 1 | 49.00 | 49.31 | 48.97 | -0.08% | -0.70% |
| 21 | 2 | 49.07 | 49.21 | 48.94 | -0.27% | -0.55% |
| 21 | 3 | 49.08 | 49.24 | 49.01 | -0.13% | -0.47% |
| 22 | 0 | 51.20 | 50.87 | 50.90 | -0.59% | +0.05% |
| 22 | 1 | 51.21 | 50.87 | 50.92 | -0.57% | +0.10% |
| 22 | 2 | 51.18 | 50.87 | 50.89 | -0.58% | +0.03% |
| 22 | 3 | 51.16 | 50.87 | 50.89 | -0.53% | +0.03% |
| 25 | 0 | 58.06 | 57.40 | 57.22 | -1.44% | -0.30% |
| 25 | 1 | 58.08 | 57.47 | 57.21 | -1.51% | -0.46% |
| 25 | 2 | 58.02 | 57.39 | 57.17 | -1.46% | -0.37% |
| 25 | 3 | 58.05 | 57.39 | 57.17 | -1.51% | -0.37% |
| 26 | 0 | 58.64 | 59.14 | 58.70 | +0.11% | -0.74% |
| 26 | 1 | 58.63 | 59.10 | 58.66 | +0.05% | -0.75% |
| 26 | 2 | 58.64 | 59.09 | 58.64 | -0.01% | -0.77% |
| 26 | 3 | 58.65 | 59.09 | 58.58 | -0.12% | -0.86% |
| 28 | 0 | 62.36 | 62.38 | 62.45 | +0.16% | +0.12% |
| 28 | 1 | 62.33 | 62.35 | 62.46 | +0.22% | +0.19% |
| 28 | 2 | 62.32 | 62.36 | 62.42 | +0.17% | +0.10% |
| 28 | 3 | 62.31 | 62.32 | 62.44 | +0.21% | +0.19% |
| 255 | 0 | 543.95 | 546.90 | 547.30 | +0.61% | +0.07% |
| 255 | 1 | 544.29 | 544.28 | 545.01 | +0.13% | +0.13% |
| 255 | 2 | 541.62 | 541.24 | 540.56 | -0.19% | -0.12% |
| 255 | 3 | 542.37 | 541.52 | 542.73 | +0.07% | +0.22% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.4 | 24.4 | -14.2% |
| Block SAD | 3 | `7744d4a` | 75.0 | 59.7 | -20.4% |
| Block SAD | 4 | `6af77b5` | 79.3 | 75.7 | -4.5% |
| Block SAD | 8 | `7744d4a` | 146.7 | 144.2 | -1.8% |
| Block SAD | 16 | `6af77b5` | 282.0 | 279.1 | -1.0% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -10.8% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 9.5 | -12.1% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 11.0 | -17.3% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 12.0 | -21.0% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.3 | -20.2% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 36.7 | -12.2% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.0 | -2.3% |
| Q8 dot | 17 | `7744d4a` | 44.9 | 40.9 | -8.9% |
| Q8 dot | 33 | `7744d4a` | 77.5 | 75.1 | -3.1% |

After the sustained measurements, a [native smoke test](merged.json) checked all 15 workloads at `dfedf27` with the Apple lookup and overlap changes through `484f168`. The native compiler and macOS cross-build reproduced every timed worker byte for byte. The comparisons exclude smoke timings.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-02T06:45:51Z to 2027-01-02T06:53:56Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 55.6 to 67.8 °C. Of 97 readings, 0 had nonzero throttle flags.
