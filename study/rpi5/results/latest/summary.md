# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.84×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.54× against FTLC, 2.10× against Clang, 2.30× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4742 | 13.7752 | 19.7272 | 19.6906 | FTLC (1.45×) |
| Histogram | 8.7165 | 11.6413 | 11.0832 | 11.4472 | Clang (1.27×) |
| FIR | 7.1775 | 31.7905 | 14.7087 | 34.3479 | Clang (2.05×) |
| Heapsort | 22.2155 | 28.3895 | 31.8297 | 56.4827 | FTLC (1.28×) |
| Gzip | 159.7519 | 351.2827 | 348.9078 | 358.0045 | Clang (2.18×) |
| Composite | 1.6278 | 10.5468 | 4.5045 | 11.0299 | Clang (2.77×) |
| JSON scan | 9.9403 | 31.8684 | 33.5103 | 30.3992 | GCC (3.06×) |
| Varints | 6.9705 | 11.9544 | 11.6715 | 12.8127 | Clang (1.67×) |
| Lookup | 6.9330 | 10.5678 | 11.0438 | 11.9038 | FTLC (1.52×) |
| Fluid | 46.2649 | 76.4462 | 66.7047 | 65.2775 | GCC (1.41×) |
| Q8 dot | 0.2273 | 2.1178 | 0.4113 | 0.3329 | GCC (1.46×) |
| Sobel | 2.8182 | 11.0608 | 11.0866 | 10.3393 | GCC (3.67×) |
| Block SAD | 0.2323 | 0.5592 | 0.8040 | 0.2891 | GCC (1.24×) |
| NGINX hash | 4.9741 | 9.9490 | 9.7383 | 10.3809 | Clang (1.96×) |
| NGINX escape | 5.6569 | 17.1050 | 13.0090 | 15.2308 | Clang (2.30×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 3 of 5 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Varints | 8.7381 → 6.9637 | -20.3% | 20,878.8 → 16,631.4 | -20.3% | 41,375.0 → 41,375.0 | 0.0% |
| Lookup | 7.2447 → 7.0301 | -3.0% | 17,306.9 → 16,808.2 | -2.9% | 54,780.0 → 54,780.0 | 0.0% |
| Histogram | 8.7482 → 8.7088 | -0.5% | 20,915.9 → 20,808.4 | -0.5% | 67,187.0 → 67,187.0 | 0.0% |
| Block SAD | 0.2319 → 0.2318 | 0.0% | 554.3 → 553.7 | -0.1% | 2,070.0 → 2,070.0 | 0.0% |
| Q8 dot | 0.2285 → 0.2289 | +0.2% | 546.5 → 546.7 | 0.0% | 1,588.0 → 1,589.0 | +0.1% |

[Code generation and safeguards](../../README.md#varint-alignment-and-short-blocks) · [Earlier short inputs and varint regression](../short/summary.md)

The starting compiler was built from `40f2eb8` on main. The optimized compiler was built from `94ffd87`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Varints | 20,844.65 → 16,628.94 | 41,375.08 → 41,375.07 | 33.09 → 32.06 | 0.26 → 0.25 |
| Lookup | 18,702.19 → 17,786.96 | 54,780.09 → 54,780.08 | 126.62 → 89.80 | 0.46 → 0.40 |
| Histogram | 20,879.40 → 20,837.90 | 67,187.09 → 67,187.08 | 1.73 → 1.79 | 0.30 → 0.60 |
| Block SAD | 554.31 → 554.91 | 2,070.00 → 2,070.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 541.52 → 544.19 | 1,588.00 → 1,589.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 20,845 | 20,805 |
| 128 | 20,705 | 20,568 |
| 64 | 21,676 | 21,725 |
| 32 | 22,300 | 22,368 |
| 16 | 23,692 | 23,739 |
| 8 | 27,199 | 27,184 |
| 4 | 26,440 | 25,663 |
| 2 | 27,722 | 27,784 |
| 1 | 28,258 | 28,317 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 28.2 | 28.2 | 0.0% |
| Block SAD | 3 | 74.4 | 74.4 | 0.0% |
| Block SAD | 4 | 80.4 | 77.8 | -3.2% |
| Block SAD | 7 | 155.0 | 154.5 | -0.3% |
| Block SAD | 8 | 145.6 | 145.5 | -0.1% |
| Block SAD | 12 | 219.0 | 219.2 | +0.1% |
| Block SAD | 15 | 297.0 | 294.8 | -0.7% |
| Block SAD | 16 | 281.6 | 281.6 | 0.0% |
| Block SAD | 17 | 315.2 | 315.3 | 0.0% |
| Block SAD | 24 | 420.3 | 419.4 | -0.2% |
| Block SAD | 31 | 571.2 | 570.3 | -0.1% |
| Block SAD | 32 | 556.6 | 553.4 | -0.6% |
| Q8 dot | 1 | 8.0 | 8.0 | 0.0% |
| Q8 dot | 2 | 11.5 | 10.1 | -12.7% |
| Q8 dot | 3 | 14.1 | 13.3 | -6.0% |
| Q8 dot | 4 | 15.9 | 14.2 | -10.4% |
| Q8 dot | 8 | 26.8 | 26.6 | -0.8% |
| Q8 dot | 15 | 42.7 | 40.7 | -4.6% |
| Q8 dot | 16 | 37.8 | 38.8 | +2.6% |
| Q8 dot | 17 | 41.7 | 42.6 | +2.2% |
| Q8 dot | 31 | 73.3 | 72.8 | -0.7% |
| Q8 dot | 32 | 71.3 | 71.3 | 0.0% |
| Q8 dot | 33 | 75.4 | 75.7 | +0.4% |
| Q8 dot | 64 | 136.2 | 136.3 | +0.1% |
| Q8 dot | 128 | 266.9 | 266.7 | -0.1% |
| Q8 dot | 255 | 541.9 | 544.0 | +0.4% |
| Q8 dot | 256 | 546.9 | 547.1 | 0.0% |

## Short inputs against the earlier workers

The [recovery trials](recovery.csv) cover the seven lengths that cost extra cycles in the [previous study](../short/summary.md#effect-of-block-count) and the seven from the [study before that](../blocks/summary.md#effect-of-block-count). Each length uses its own pre-regression worker, verified against the [saved hashes](../blocks/control.json). Values are median user cycles per call across eight alternating rounds. These trials ran separately from the length sweep.

| Workload | Blocks | Earlier build | Earlier cycles | Current cycles | Change |
|---|---:|---|---:|---:|---:|
| Block SAD | 1 | `7744d4a` | 28.4 | 28.1 | -1.0% |
| Block SAD | 3 | `7744d4a` | 75.0 | 74.4 | -0.9% |
| Block SAD | 4 | `6af77b5` | 79.2 | 78.0 | -1.6% |
| Block SAD | 8 | `7744d4a` | 146.6 | 145.6 | -0.7% |
| Block SAD | 16 | `6af77b5` | 281.3 | 282.0 | +0.2% |
| Q8 dot | 1 | `7744d4a` | 9.0 | 8.0 | -11.1% |
| Q8 dot | 2 | `6af77b5` | 10.9 | 10.1 | -7.6% |
| Q8 dot | 3 | `6af77b5` | 13.4 | 13.3 | -0.7% |
| Q8 dot | 4 | `6af77b5` | 15.2 | 14.2 | -6.3% |
| Q8 dot | 8 | `6af77b5` | 26.7 | 26.6 | -0.3% |
| Q8 dot | 15 | `6af77b5` | 41.8 | 40.9 | -2.2% |
| Q8 dot | 16 | `7744d4a` | 38.9 | 38.7 | -0.4% |
| Q8 dot | 17 | `7744d4a` | 44.7 | 42.3 | -5.4% |
| Q8 dot | 33 | `7744d4a` | 77.4 | 75.6 | -2.3% |

## Varints against the pre-regression build

The [earlier report](../short/summary.md#other-changes-since-the-previous-report) showed a 25.6% increase in varint CPU time across independent runs. In this [additional paired run](reference.json), the Pi rebuilt `6af77b5` and reproduced its original native benchmark executable by SHA-256. The optimized worker matched the one in both runs above. Each entry is a median per call over ten samples.

| Metric | Pre-regression | Optimized | Change |
|---|---:|---:|---:|
| CPU time (µs) | 6.9551 | 6.9607 | +0.08% |
| User cycles | 16,627.2 | 16,624.3 | -0.02% |
| Retired instructions | 41,375.0 | 41,375.0 | 0.00% |

## Longer checks near 16 blocks

The [follow-up](boundaries.csv) ran the earlier, starting and optimized workers together in rotating order for 15 rounds of about 400 ms per worker. The earlier worker came from `6af77b5` for SAD and `7744d4a` for Q8, as in the historical comparisons above. These are median user cycles per call. Both changes use the optimized worker as the numerator.

| Workload | Blocks | Earlier | Starting | Optimized | vs earlier | vs starting |
|---|---:|---:|---:|---:|---:|---:|
| Block SAD | 16 | 281.67 | 281.46 | 281.44 | -0.08% | -0.01% |
| Q8 dot | 16 | 38.91 | 37.79 | 38.75 | -0.42% | +2.54% |
| Q8 dot | 17 | 44.92 | 41.90 | 42.30 | -5.83% | +0.95% |
| Q8 dot | 33 | 77.38 | 75.19 | 75.44 | -2.51% | +0.33% |

After the sustained run, the [native smoke test](merged.json) verified the merge with `9d4fda0` on main. The rebuilt compiler generated the same three benchmark executables byte for byte. Smoke timings are excluded from the comparisons.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T10:55:30Z to 2027-01-01T11:03:04Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 58.4 to 71.6 °C. Of 91 readings, 0 had nonzero throttle flags.
