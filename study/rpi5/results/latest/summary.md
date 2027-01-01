# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.85×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.54× against FTLC, 2.10× against Clang, 2.29× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4930 | 13.8125 | 19.7891 | 19.7559 | FTLC (1.46×) |
| Histogram | 8.6254 | 11.6616 | 11.1299 | 11.4471 | Clang (1.29×) |
| FIR | 7.1778 | 31.9044 | 14.7440 | 34.4014 | Clang (2.05×) |
| Heapsort | 22.2553 | 28.6194 | 31.9182 | 56.7414 | FTLC (1.29×) |
| Gzip | 160.9160 | 352.0795 | 350.3842 | 360.2512 | Clang (2.18×) |
| Composite | 1.6312 | 10.5718 | 4.5209 | 11.0426 | Clang (2.77×) |
| JSON scan | 9.9757 | 31.8938 | 33.6078 | 30.4044 | GCC (3.05×) |
| Varints | 6.9761 | 11.9781 | 11.6927 | 12.8385 | Clang (1.68×) |
| Lookup | 7.0384 | 10.8435 | 11.4580 | 12.0998 | FTLC (1.54×) |
| Fluid | 46.4107 | 76.5631 | 66.7117 | 65.5186 | GCC (1.41×) |
| Q8 dot | 0.2284 | 2.1219 | 0.4132 | 0.3343 | GCC (1.46×) |
| Sobel | 2.8303 | 11.0756 | 11.1309 | 10.3654 | GCC (3.66×) |
| Block SAD | 0.2328 | 0.5599 | 0.8058 | 0.2899 | GCC (1.25×) |
| NGINX hash | 5.1049 | 9.9937 | 9.7738 | 10.4334 | Clang (1.91×) |
| NGINX escape | 5.6763 | 17.1903 | 13.1088 | 15.3637 | Clang (2.31×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 2 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 6.9694 → 6.9686 | 0.0% | 16,632.7 → 16,632.2 | 0.0% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 7.0400 → 7.0740 | +0.5% | 16,806.6 → 16,885.6 | +0.5% | 54,780.0 → 54,780.0 | 0.0% |
| Histogram | 8.6397 → 8.5948 | -0.5% | 20,625.4 → 20,525.3 | -0.5% | 67,187.0 → 67,187.0 | 0.0% |
| Block SAD | 0.2324 → 0.2324 | 0.0% | 554.8 → 554.8 | 0.0% | 2,070.0 → 2,070.0 | 0.0% |
| Q8 dot | 0.2313 → 0.2297 | -0.7% | 552.7 → 548.8 | -0.7% | 1,588.0 → 1,588.0 | 0.0% |

[Code generation and safeguards](../../README.md#q8-at-20-to-30-blocks) · [Earlier Q8 boundaries and SAD tails](../tails/summary.md)

The starting compiler was built from `2d20763` on main. The optimized compiler was built from `5945a47`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 16,616.83 → 16,620.57 | 41,375.07 → 41,375.07 | 32.03 → 32.03 | 0.17 → 0.20 |
| Lookup | 17,280.83 → 17,329.78 | 54,780.08 → 54,780.07 | 66.99 → 64.16 | 0.42 → 0.56 |
| Histogram | 20,622.56 → 20,539.64 | 67,187.08 → 67,187.08 | 1.35 → 1.30 | 0.66 → 0.70 |
| Block SAD | 554.52 → 554.45 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 548.61 → 549.78 | 1,588.00 → 1,588.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Longer alternating counter trials

The [longer trials](extended.csv) ran the same two executables separately in alternating order for 15 rounds of about 400 ms per worker. The sustained comparison ran the two workers concurrently. Each cell gives the median number of user events per call before and after tuning.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 17,442.81 → 17,354.10 | 54,780.01 → 54,780.01 | 76.06 → 69.78 | 0.37 → 0.39 |
| Histogram | 20,589.52 → 20,552.78 | 67,187.01 → 67,187.01 | 1.81 → 1.40 | 0.39 → 0.40 |
| Block SAD | 555.10 → 554.81 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 551.15 → 546.91 | 1,588.00 → 1,588.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Lookup on individual cores

In this [paired trial](lookup-cores.csv), both workers ran on the same core in alternating order. Each ran first five times in ten rounds of about 100 ms per worker. The table gives median user events per call before and after tuning.

| Core | Cycles | Branch misses | Cache misses |
|---|---:|---:|---:|
| 0 | 16,475.79 → 16,579.01 | 33.41 → 37.19 | 0.37 → 0.40 |
| 1 | 16,896.80 → 16,969.23 | 47.19 → 53.85 | 0.36 → 0.32 |
| 2 | 16,792.07 → 16,473.79 | 46.39 → 33.53 | 0.27 → 0.30 |
| 3 | 16,746.23 → 16,737.74 | 45.21 → 43.84 | 0.36 → 0.40 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,545 | 20,527 |
| 128 | 20,423 | 20,284 |
| 64 | 21,753 | 20,756 |
| 32 | 22,326 | 21,894 |
| 16 | 23,797 | 23,010 |
| 8 | 27,184 | 26,481 |
| 4 | 25,676 | 25,233 |
| 2 | 28,609 | 27,903 |
| 1 | 28,959 | 28,767 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 26.5 | 26.7 | +0.9% |
| Block SAD | 2 | 47.7 | 47.5 | -0.4% |
| Block SAD | 3 | 69.2 | 68.8 | -0.6% |
| Block SAD | 4 | 78.1 | 78.6 | +0.7% |
| Block SAD | 5 | 101.3 | 102.7 | +1.3% |
| Block SAD | 6 | 123.8 | 124.8 | +0.8% |
| Block SAD | 7 | 145.3 | 146.7 | +1.0% |
| Block SAD | 8 | 145.7 | 145.4 | -0.2% |
| Block SAD | 9 | 170.9 | 171.7 | +0.4% |
| Block SAD | 10 | 193.4 | 193.9 | +0.3% |
| Block SAD | 11 | 215.2 | 215.8 | +0.3% |
| Block SAD | 12 | 219.0 | 218.5 | -0.2% |
| Block SAD | 13 | 243.5 | 244.2 | +0.3% |
| Block SAD | 14 | 265.8 | 265.3 | -0.2% |
| Block SAD | 15 | 287.5 | 288.7 | +0.4% |
| Block SAD | 16 | 281.5 | 282.0 | +0.2% |
| Block SAD | 17 | 309.5 | 309.6 | 0.0% |
| Block SAD | 18 | 330.2 | 330.8 | +0.2% |
| Block SAD | 19 | 353.5 | 353.0 | -0.1% |
| Block SAD | 20 | 354.8 | 356.3 | +0.4% |
| Block SAD | 21 | 380.6 | 382.4 | +0.5% |
| Block SAD | 22 | 401.3 | 402.7 | +0.4% |
| Block SAD | 23 | 424.4 | 425.7 | +0.3% |
| Block SAD | 24 | 420.2 | 418.7 | -0.4% |
| Block SAD | 25 | 446.6 | 448.5 | +0.4% |
| Block SAD | 26 | 473.0 | 470.6 | -0.5% |
| Block SAD | 27 | 490.3 | 493.9 | +0.7% |
| Block SAD | 28 | 492.9 | 492.2 | -0.1% |
| Block SAD | 29 | 518.2 | 520.1 | +0.4% |
| Block SAD | 30 | 541.3 | 539.9 | -0.3% |
| Block SAD | 31 | 560.9 | 564.1 | +0.6% |
| Block SAD | 32 | 555.8 | 554.2 | -0.3% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 10.0 | 11.0 | +9.9% |
| Q8 dot | 3 | 13.0 | 13.0 | 0.0% |
| Q8 dot | 4 | 13.0 | 13.0 | -0.3% |
| Q8 dot | 5 | 19.0 | 18.0 | -5.3% |
| Q8 dot | 6 | 19.2 | 20.0 | +4.4% |
| Q8 dot | 7 | 22.1 | 22.0 | -0.4% |
| Q8 dot | 8 | 21.7 | 21.4 | -1.5% |
| Q8 dot | 9 | 27.0 | 25.7 | -4.8% |
| Q8 dot | 10 | 27.2 | 27.1 | -0.5% |
| Q8 dot | 11 | 31.3 | 29.5 | -5.7% |
| Q8 dot | 12 | 30.7 | 30.3 | -1.2% |
| Q8 dot | 13 | 36.8 | 35.2 | -4.4% |
| Q8 dot | 14 | 36.6 | 37.0 | +1.1% |
| Q8 dot | 15 | 39.0 | 38.0 | -2.6% |
| Q8 dot | 16 | 37.8 | 38.1 | +0.8% |
| Q8 dot | 17 | 44.5 | 41.9 | -5.7% |
| Q8 dot | 18 | 45.0 | 43.3 | -3.7% |
| Q8 dot | 19 | 47.5 | 46.4 | -2.2% |
| Q8 dot | 20 | 49.8 | 46.6 | -6.4% |
| Q8 dot | 21 | 54.5 | 51.5 | -5.6% |
| Q8 dot | 22 | 54.6 | 51.7 | -5.4% |
| Q8 dot | 23 | 58.0 | 55.2 | -4.8% |
| Q8 dot | 24 | 57.9 | 55.6 | -4.1% |
| Q8 dot | 25 | 62.8 | 59.6 | -5.2% |
| Q8 dot | 26 | 62.5 | 60.6 | -3.1% |
| Q8 dot | 27 | 64.8 | 62.9 | -2.8% |
| Q8 dot | 28 | 65.9 | 62.9 | -4.5% |
| Q8 dot | 29 | 71.7 | 66.9 | -6.7% |
| Q8 dot | 30 | 71.0 | 68.5 | -3.5% |
| Q8 dot | 31 | 72.0 | 70.4 | -2.2% |
| Q8 dot | 32 | 71.4 | 71.2 | -0.2% |
| Q8 dot | 33 | 74.9 | 75.2 | +0.3% |
| Q8 dot | 47 | 105.7 | 104.9 | -0.8% |
| Q8 dot | 63 | 137.4 | 136.3 | -0.8% |
| Q8 dot | 64 | 136.4 | 136.6 | +0.2% |
| Q8 dot | 128 | 266.3 | 267.3 | +0.3% |
| Q8 dot | 255 | 545.1 | 542.7 | -0.4% |
| Q8 dot | 256 | 548.0 | 544.6 | -0.6% |

The 71 lengths above compare against the pushed build. The [previous four-way run](../tails/final.json) used the same benchmark sources, fixtures and rival binaries. The separate historical checks below use the original executables for the specific lengths that regressed.

## Q8 at 20 to 30 blocks and nearby lengths

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 180 ms per worker. The earlier worker came from `cab48ef` and the starting worker from `2d20763`. Their SHA-256 hashes match the [previous comparison](../tails/control.json). These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Q8 dot | 16 | 38.76 | 37.81 | 38.09 | -1.72% | +0.73% |
| Q8 dot | 17 | 42.29 | 41.99 | 41.72 | -1.36% | -0.65% |
| Q8 dot | 20 | 48.27 | 49.83 | 46.62 | -3.43% | -6.45% |
| Q8 dot | 21 | 52.80 | 54.61 | 51.50 | -2.45% | -5.70% |
| Q8 dot | 22 | 52.87 | 54.65 | 51.67 | -2.27% | -5.45% |
| Q8 dot | 23 | 56.24 | 58.04 | 55.21 | -1.83% | -4.88% |
| Q8 dot | 24 | 56.83 | 57.93 | 55.58 | -2.20% | -4.05% |
| Q8 dot | 25 | 61.85 | 62.82 | 59.66 | -3.54% | -5.03% |
| Q8 dot | 26 | 60.90 | 62.46 | 60.56 | -0.55% | -3.03% |
| Q8 dot | 27 | 63.88 | 65.09 | 63.23 | -1.02% | -2.86% |
| Q8 dot | 28 | 64.79 | 65.91 | 62.96 | -2.83% | -4.48% |
| Q8 dot | 29 | 68.99 | 71.22 | 66.74 | -3.26% | -6.28% |
| Q8 dot | 30 | 68.95 | 70.93 | 68.51 | -0.64% | -3.41% |
| Q8 dot | 31 | 75.46 | 72.02 | 70.47 | -6.61% | -2.14% |
| Q8 dot | 33 | 75.45 | 75.28 | 75.17 | -0.36% | -0.14% |
| Q8 dot | 255 | 544.76 | 545.80 | 544.27 | -0.09% | -0.28% |

## Q8 on individual cores

In this [additional check](cores.csv), all three workers ran on the same core, one at a time. Each took the first position three times in nine rounds of about 100 ms per worker. The table shows median user cycles per call with the same baselines as above. These samples are separate from the unpinned runs.

| Blocks | Core | Earlier | Starting | Optimized | vs earlier | vs starting |
|---:|---:|---:|---:|---:|---:|---:|
| 20 | 0 | 48.25 | 49.81 | 46.64 | -3.33% | -6.36% |
| 20 | 1 | 48.26 | 50.00 | 46.63 | -3.39% | -6.75% |
| 20 | 2 | 48.23 | 49.82 | 46.61 | -3.37% | -6.44% |
| 20 | 3 | 48.26 | 49.72 | 46.61 | -3.41% | -6.26% |
| 23 | 0 | 57.23 | 57.45 | 54.92 | -4.03% | -4.40% |
| 23 | 1 | 57.21 | 57.59 | 54.93 | -3.99% | -4.63% |
| 23 | 2 | 56.19 | 57.58 | 55.18 | -1.79% | -4.16% |
| 23 | 3 | 57.16 | 57.62 | 54.85 | -4.04% | -4.81% |
| 26 | 0 | 60.87 | 62.48 | 60.56 | -0.52% | -3.08% |
| 26 | 1 | 61.02 | 62.44 | 60.55 | -0.78% | -3.03% |
| 26 | 2 | 60.92 | 62.45 | 60.55 | -0.61% | -3.05% |
| 26 | 3 | 60.85 | 62.44 | 60.52 | -0.55% | -3.08% |
| 29 | 0 | 69.26 | 71.77 | 66.87 | -3.44% | -6.83% |
| 29 | 1 | 69.24 | 71.15 | 66.79 | -3.54% | -6.12% |
| 29 | 2 | 69.18 | 71.26 | 66.72 | -3.55% | -6.37% |
| 29 | 3 | 68.98 | 71.22 | 66.74 | -3.25% | -6.30% |
| 30 | 0 | 68.97 | 70.87 | 68.52 | -0.65% | -3.32% |
| 30 | 1 | 68.96 | 70.94 | 68.55 | -0.60% | -3.36% |
| 30 | 2 | 68.93 | 70.94 | 68.52 | -0.60% | -3.42% |
| 30 | 3 | 68.90 | 70.92 | 68.52 | -0.56% | -3.40% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.5 | 26.7 | -6.3% |
| Block SAD | 3 | `7744d4a` | 75.1 | 68.8 | -8.4% |
| Block SAD | 4 | `6af77b5` | 79.3 | 78.5 | -1.0% |
| Block SAD | 8 | `7744d4a` | 146.5 | 145.5 | -0.7% |
| Block SAD | 16 | `6af77b5` | 281.9 | 281.8 | 0.0% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -11.2% |
| Q8 dot | 2 | `6af77b5` | 10.9 | 11.0 | +1.4% |
| Q8 dot | 3 | `6af77b5` | 13.3 | 13.0 | -2.4% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 13.0 | -14.5% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 21.4 | -19.9% |
| Q8 dot | 15 | `6af77b5` | 41.6 | 38.0 | -8.7% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.1 | -2.1% |
| Q8 dot | 17 | `7744d4a` | 44.6 | 41.7 | -6.5% |
| Q8 dot | 33 | `7744d4a` | 77.3 | 75.4 | -2.4% |

After the sustained run, the [native smoke test](merged.json) checked the Windows and Apple updates through `6aa5f7f` on main. The rebuilt compiler at `08e52f4` produced all three timed executables byte for byte. The tables exclude smoke timings.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T12:37:47Z to 2027-01-01T12:45:56Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 60.6 to 72.7 °C. Of 98 readings, 0 had nonzero throttle flags.
