# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.84×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.53× against FTLC, 2.10× against Clang, 2.29× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4804 | 13.8321 | 19.7776 | 19.7408 | FTLC (1.46×) |
| Histogram | 8.6450 | 11.6551 | 11.1124 | 11.4744 | Clang (1.29×) |
| FIR | 7.1867 | 31.9119 | 14.7522 | 34.3781 | Clang (2.05×) |
| Heapsort | 22.3176 | 28.5046 | 31.8469 | 56.7782 | FTLC (1.28×) |
| Gzip | 159.4842 | 352.3527 | 350.4582 | 359.7872 | Clang (2.20×) |
| Composite | 1.6342 | 10.5691 | 4.5147 | 11.0519 | Clang (2.76×) |
| JSON scan | 9.9687 | 31.8898 | 33.6251 | 30.4284 | GCC (3.05×) |
| Varints | 6.9717 | 11.9830 | 11.6896 | 12.8274 | Clang (1.68×) |
| Lookup | 7.0285 | 10.7602 | 11.6409 | 11.7516 | FTLC (1.53×) |
| Fluid | 46.2992 | 76.7185 | 66.6947 | 65.3744 | GCC (1.41×) |
| Q8 dot | 0.2304 | 2.1157 | 0.4127 | 0.3334 | GCC (1.45×) |
| Sobel | 2.8104 | 11.0598 | 11.1113 | 10.3612 | GCC (3.69×) |
| Block SAD | 0.2333 | 0.5591 | 0.8053 | 0.2902 | GCC (1.24×) |
| NGINX hash | 5.0981 | 9.9905 | 9.7696 | 10.4168 | Clang (1.92×) |
| NGINX escape | 5.6767 | 17.1683 | 13.1237 | 15.3423 | Clang (2.31×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 1 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9639 → 6.9640 | 0.0% | 16,624.1 → 16,631.2 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 7.0346 → 7.0468 | +0.2% | 16,810.5 → 16,822.8 | +0.1% | 54,780.0 → 54,780.0 | 0.0% |
| Histogram | 8.7238 → 8.6360 | -1.0% | 20,845.6 → 20,620.3 | -1.1% | 67,187.0 → 67,187.0 | 0.0% |
| Block SAD | 0.2325 → 0.2319 | -0.2% | 555.0 → 554.3 | -0.1% | 2,070.0 → 2,070.0 | 0.0% |
| Q8 dot | 0.2298 → 0.2313 | +0.6% | 548.9 → 552.9 | +0.7% | 1,589.0 → 1,588.0 | -0.1% |

[Code generation and safeguards](../../README.md#q8-boundaries-and-sad-tails) · [Earlier varint recovery and Q8 regressions](../alignment/summary.md)

The starting compiler was built from `cab48ef` on main. The optimized compiler was built from `2039588`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,637.05 → 16,631.14 | 41,375.07 → 41,375.07 | 32.04 → 32.06 | 0.24 → 0.30 |
| Lookup | 17,344.47 → 17,257.28 | 54,780.07 → 54,780.08 | 67.37 → 68.84 | 0.55 → 0.44 |
| Histogram | 20,812.50 → 20,628.08 | 67,187.09 → 67,187.08 | 1.32 → 1.93 | 0.39 → 0.58 |
| Block SAD | 554.32 → 558.24 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.02 → 0.02 |
| Q8 dot | 544.56 → 544.70 | 1,589.00 → 1,588.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 17,381.49 → 17,482.48 | 54,780.01 → 54,780.01 | 70.39 → 75.82 | 0.45 → 0.40 |
| Histogram | 20,850.81 → 20,611.18 | 67,187.01 → 67,187.01 | 1.78 → 1.64 | 0.49 → 0.41 |
| Block SAD | 554.67 → 554.85 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 547.86 → 549.46 | 1,589.00 → 1,588.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,751 | 20,599 |
| 128 | 20,548 | 20,341 |
| 64 | 21,752 | 21,839 |
| 32 | 22,344 | 22,297 |
| 16 | 23,741 | 23,910 |
| 8 | 27,141 | 27,491 |
| 4 | 25,638 | 25,723 |
| 2 | 27,876 | 28,747 |
| 1 | 28,387 | 28,963 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 28.1 | 26.5 | -5.8% |
| Block SAD | 2 | 51.5 | 47.6 | -7.4% |
| Block SAD | 3 | 74.4 | 69.2 | -7.0% |
| Block SAD | 4 | 78.0 | 77.9 | 0.0% |
| Block SAD | 5 | 108.8 | 101.3 | -6.9% |
| Block SAD | 6 | 131.3 | 124.0 | -5.5% |
| Block SAD | 7 | 154.8 | 145.6 | -5.9% |
| Block SAD | 8 | 145.4 | 145.5 | +0.1% |
| Block SAD | 9 | 178.2 | 171.0 | -4.1% |
| Block SAD | 10 | 200.8 | 193.5 | -3.7% |
| Block SAD | 11 | 223.9 | 215.3 | -3.9% |
| Block SAD | 12 | 218.8 | 219.3 | +0.2% |
| Block SAD | 13 | 250.2 | 242.9 | -2.9% |
| Block SAD | 14 | 271.6 | 265.8 | -2.1% |
| Block SAD | 15 | 295.3 | 287.2 | -2.7% |
| Block SAD | 16 | 281.1 | 281.7 | +0.2% |
| Block SAD | 17 | 315.2 | 308.3 | -2.2% |
| Block SAD | 18 | 337.9 | 331.2 | -2.0% |
| Block SAD | 19 | 361.0 | 353.8 | -2.0% |
| Block SAD | 20 | 355.9 | 354.8 | -0.3% |
| Block SAD | 21 | 387.0 | 380.9 | -1.6% |
| Block SAD | 22 | 410.0 | 403.3 | -1.7% |
| Block SAD | 23 | 433.7 | 424.6 | -2.1% |
| Block SAD | 24 | 420.0 | 419.4 | -0.1% |
| Block SAD | 25 | 452.8 | 447.6 | -1.1% |
| Block SAD | 26 | 476.9 | 470.2 | -1.4% |
| Block SAD | 27 | 502.9 | 490.0 | -2.6% |
| Block SAD | 28 | 493.8 | 494.3 | +0.1% |
| Block SAD | 29 | 523.4 | 519.1 | -0.8% |
| Block SAD | 30 | 550.9 | 540.3 | -1.9% |
| Block SAD | 31 | 569.5 | 562.8 | -1.2% |
| Block SAD | 32 | 554.6 | 554.3 | -0.1% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 10.1 | 10.0 | -0.4% |
| Q8 dot | 3 | 13.3 | 13.0 | -2.1% |
| Q8 dot | 4 | 14.2 | 13.0 | -8.5% |
| Q8 dot | 5 | 19.3 | 19.0 | -1.6% |
| Q8 dot | 6 | 21.9 | 19.2 | -12.5% |
| Q8 dot | 7 | 24.0 | 22.1 | -7.7% |
| Q8 dot | 8 | 26.6 | 21.7 | -18.5% |
| Q8 dot | 9 | 27.5 | 27.0 | -1.8% |
| Q8 dot | 10 | 30.3 | 27.3 | -10.1% |
| Q8 dot | 11 | 31.8 | 31.9 | +0.3% |
| Q8 dot | 12 | 34.0 | 30.6 | -9.9% |
| Q8 dot | 13 | 38.2 | 36.8 | -3.8% |
| Q8 dot | 14 | 38.2 | 36.5 | -4.4% |
| Q8 dot | 15 | 40.7 | 39.0 | -4.1% |
| Q8 dot | 16 | 38.7 | 37.8 | -2.4% |
| Q8 dot | 17 | 42.6 | 42.0 | -1.4% |
| Q8 dot | 18 | 44.3 | 44.9 | +1.5% |
| Q8 dot | 19 | 47.7 | 47.5 | -0.5% |
| Q8 dot | 20 | 48.3 | 49.9 | +3.4% |
| Q8 dot | 21 | 52.8 | 54.4 | +3.0% |
| Q8 dot | 22 | 52.9 | 54.6 | +3.2% |
| Q8 dot | 23 | 56.4 | 57.6 | +2.2% |
| Q8 dot | 24 | 56.8 | 57.9 | +1.9% |
| Q8 dot | 25 | 61.9 | 63.0 | +1.8% |
| Q8 dot | 26 | 60.9 | 62.5 | +2.6% |
| Q8 dot | 27 | 63.8 | 64.9 | +1.8% |
| Q8 dot | 28 | 64.8 | 65.9 | +1.7% |
| Q8 dot | 29 | 68.8 | 72.0 | +4.6% |
| Q8 dot | 30 | 68.9 | 70.9 | +2.8% |
| Q8 dot | 31 | 72.7 | 72.0 | -0.9% |
| Q8 dot | 32 | 71.2 | 71.3 | +0.2% |
| Q8 dot | 33 | 75.4 | 75.1 | -0.5% |
| Q8 dot | 47 | 105.5 | 105.6 | +0.1% |
| Q8 dot | 63 | 137.6 | 137.5 | -0.1% |
| Q8 dot | 64 | 136.2 | 136.5 | +0.2% |
| Q8 dot | 128 | 266.8 | 266.4 | -0.1% |
| Q8 dot | 255 | 543.5 | 545.8 | +0.4% |
| Q8 dot | 256 | 548.4 | 553.8 | +1.0% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../alignment/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Longer checks near 16 blocks

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 400 ms per worker. The earlier worker came from `40f2eb8` and the starting worker from `cab48ef`. Their SHA-256 hashes match the [previous comparison](../alignment/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 16 | 37.79 | 38.73 | 37.80 | +0.03% | -2.40% |
| Q8 dot | 17 | 41.98 | 42.28 | 41.98 | +0.01% | -0.70% |
| Q8 dot | 31 | 73.37 | 72.65 | 71.99 | -1.87% | -0.90% |
| Q8 dot | 33 | 75.04 | 75.56 | 75.27 | +0.31% | -0.38% |
| Q8 dot | 255 | 545.22 | 545.20 | 546.59 | +0.25% | +0.26% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 16 | 0 | 37.80 | 38.73 | 37.81 | +0.04% | -2.38% |
| 16 | 1 | 37.80 | 38.70 | 37.81 | +0.02% | -2.29% |
| 16 | 2 | 37.78 | 38.72 | 37.80 | +0.07% | -2.36% |
| 16 | 3 | 37.79 | 38.73 | 37.80 | +0.04% | -2.39% |
| 17 | 0 | 41.69 | 42.53 | 41.91 | +0.52% | -1.47% |
| 17 | 1 | 41.68 | 42.40 | 41.68 | +0.00% | -1.68% |
| 17 | 2 | 42.00 | 42.54 | 41.90 | -0.25% | -1.51% |
| 17 | 3 | 41.65 | 42.28 | 41.66 | +0.02% | -1.47% |
| 33 | 0 | 75.09 | 75.59 | 75.07 | -0.03% | -0.70% |
| 33 | 1 | 75.04 | 75.45 | 75.30 | +0.35% | -0.19% |
| 33 | 2 | 75.05 | 75.70 | 75.26 | +0.28% | -0.58% |
| 33 | 3 | 75.03 | 75.43 | 74.99 | -0.06% | -0.59% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 26.5 | -6.9% |
| Block SAD | 3 | `7744d4a` | 75.1 | 69.2 | -7.8% |
| Block SAD | 4 | `6af77b5` | 79.3 | 77.9 | -1.7% |
| Block SAD | 8 | `7744d4a` | 146.8 | 145.5 | -0.9% |
| Block SAD | 16 | `6af77b5` | 281.9 | 281.6 | -0.1% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -11.1% |
| Q8 dot | 2 | `6af77b5` | 10.8 | 10.0 | -6.9% |
| Q8 dot | 3 | `6af77b5` | 13.5 | 13.0 | -3.3% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.1 | -13.9% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.7 | -18.7% |
| Q8 dot | 15 | `6af77b5` | 41.7 | 39.0 | -6.3% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 37.8 | -2.8% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 41.7 | -6.6% |
| Q8 dot | 33 | `7744d4a` | 77.3 | 75.0 | -2.9% |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T11:39:51Z to 2027-01-01T11:47:51Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 58.4 to 71.6 °C. Of 96 readings, 0 had nonzero throttle flags.
