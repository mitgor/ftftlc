# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.81×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.49× against FTLC, 2.07× against Clang, 2.25× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4727 | 13.7871 | 19.7388 | 19.7025 | FTLC (1.46×) |
| Histogram | 8.7741 | 11.6617 | 11.0814 | 11.4289 | Clang (1.26×) |
| FIR | 7.1760 | 31.9040 | 14.7099 | 34.2883 | Clang (2.05×) |
| Heapsort | 22.2826 | 28.3460 | 31.8038 | 56.4091 | FTLC (1.27×) |
| Gzip | 159.1885 | 350.8666 | 348.9576 | 358.6667 | Clang (2.19×) |
| Composite | 1.6263 | 10.5505 | 4.5001 | 11.0223 | Clang (2.77×) |
| JSON scan | 9.9522 | 31.8061 | 33.5911 | 30.3863 | GCC (3.05×) |
| Varints | 8.7459 | 11.9584 | 11.6837 | 12.8202 | Clang (1.34×) |
| Lookup | 7.1690 | 10.7149 | 11.3413 | 11.7691 | FTLC (1.49×) |
| Fluid | 46.3946 | 76.4843 | 66.6871 | 65.3761 | GCC (1.41×) |
| Q8 dot | 0.2278 | 2.1163 | 0.4120 | 0.3330 | GCC (1.46×) |
| Sobel | 2.7989 | 11.0589 | 11.0999 | 10.3511 | GCC (3.70×) |
| Block SAD | 0.2329 | 0.5583 | 0.8041 | 0.2893 | GCC (1.24×) |
| NGINX hash | 4.9752 | 9.9453 | 9.7445 | 10.3963 | Clang (1.96×) |
| NGINX escape | 5.6586 | 17.1552 | 12.9789 | 15.2073 | Clang (2.29×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 4 of 4 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Lookup | 7.6589 → 7.2312 | -5.6% | 18,307.8 → 17,262.8 | -5.7% | 56,834.0 → 54,780.0 | -3.6% |
| Histogram | 8.7958 → 8.7575 | -0.4% | 21,013.9 → 20,928.5 | -0.4% | 67,185.0 → 67,187.0 | 0.0% |
| Block SAD | 0.2341 → 0.2321 | -0.9% | 559.2 → 554.6 | -0.8% | 2,015.0 → 2,070.0 | +2.7% |
| Q8 dot | 0.2328 → 0.2286 | -1.8% | 556.0 → 546.2 | -1.8% | 1,564.0 → 1,588.0 | +1.5% |

[Code generation and safeguards](../../README.md#short-inputs-and-cortex-a76-scheduling) · [Earlier block scheduling and short-input regressions](../blocks/summary.md)

The starting compiler was built from `3d0c618` on main. The optimized compiler was built from `c29a8c4`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 18,545.24 → 18,646.23 | 56,834.08 → 54,780.08 | 85.98 → 121.59 | 0.25 → 0.51 |
| Histogram | 20,994.87 → 20,955.44 | 67,185.09 → 67,187.09 | 0.97 → 1.87 | 0.29 → 0.58 |
| Block SAD | 563.88 → 556.01 | 2,015.00 → 2,070.00 | 0.00 → 0.00 | 0.02 → 0.02 |
| Q8 dot | 549.98 → 548.28 | 1,564.00 → 1,588.00 | 0.00 → 0.00 | 0.00 → 0.01 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 21,058 | 20,919 |
| 128 | 21,115 | 20,740 |
| 64 | 21,598 | 21,708 |
| 32 | 22,310 | 22,321 |
| 16 | 23,645 | 23,971 |
| 8 | 26,794 | 27,547 |
| 4 | 25,821 | 25,658 |
| 2 | 27,959 | 27,772 |
| 1 | 28,333 | 28,338 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 31.6 | 28.2 | -11.0% |
| Block SAD | 3 | 78.0 | 74.4 | -4.5% |
| Block SAD | 4 | 79.1 | 80.4 | +1.6% |
| Block SAD | 7 | 155.3 | 155.1 | -0.1% |
| Block SAD | 8 | 150.6 | 145.6 | -3.3% |
| Block SAD | 12 | 223.2 | 218.8 | -2.0% |
| Block SAD | 15 | 300.4 | 296.9 | -1.2% |
| Block SAD | 16 | 281.3 | 281.7 | +0.1% |
| Block SAD | 17 | 316.4 | 315.4 | -0.3% |
| Block SAD | 24 | 428.4 | 419.4 | -2.1% |
| Block SAD | 31 | 579.6 | 572.6 | -1.2% |
| Block SAD | 32 | 559.0 | 553.9 | -0.9% |
| Q8 dot | 1 | 10.0 | 8.0 | -20.0% |
| Q8 dot | 2 | 10.9 | 11.5 | +5.9% |
| Q8 dot | 3 | 13.5 | 14.1 | +4.6% |
| Q8 dot | 4 | 15.2 | 15.9 | +4.5% |
| Q8 dot | 8 | 26.7 | 26.8 | +0.4% |
| Q8 dot | 15 | 41.9 | 42.7 | +1.9% |
| Q8 dot | 16 | 42.7 | 37.8 | -11.5% |
| Q8 dot | 17 | 46.5 | 41.9 | -9.8% |
| Q8 dot | 31 | 79.1 | 73.2 | -7.4% |
| Q8 dot | 32 | 72.4 | 71.1 | -1.8% |
| Q8 dot | 33 | 78.5 | 75.2 | -4.3% |
| Q8 dot | 64 | 139.0 | 136.3 | -2.0% |
| Q8 dot | 128 | 272.4 | 266.6 | -2.1% |
| Q8 dot | 255 | 555.1 | 544.0 | -2.0% |
| Q8 dot | 256 | 549.3 | 547.8 | -0.3% |

During final verification, main advanced to `f8c27a5` with changes to the shared ARM64 backend for Apple Silicon. A [fresh native smoke test](merged.json) of the merged sources verified all 15 workloads. All three FTFTLC executables matched the timed binaries byte for byte. The smoke timings are excluded from the comparisons.

## Short inputs against the pre-regression build

The [additional trials](recovery.csv) cover every length that took more cycles in the [earlier comparison](../blocks/summary.md#effect-of-block-count). The C and C++ workers from `7744d4a` matched the SHA-256 hashes in the [earlier run](../blocks/control.json). Each cell gives median user cycles per call across eight alternating rounds on the same board. These trials ran separately from the length sweep above.

| Workload | Blocks | Pre-regression | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 28.5 | 28.2 | -1.0% |
| Block SAD | 3 | 75.0 | 74.5 | -0.7% |
| Block SAD | 8 | 146.8 | 145.4 | -0.9% |
| Q8 dot | 1 | 9.0 | 8.0 | -11.1% |
| Q8 dot | 16 | 38.9 | 37.8 | -2.9% |
| Q8 dot | 17 | 44.9 | 41.9 | -6.7% |
| Q8 dot | 33 | 77.3 | 75.2 | -2.7% |

## Other changes since the previous report

Three other workloads took over 3% more CPU time than in the [previous four-compiler run](../blocks/summary.md). The first comparison spans separate runs and intervening commits. The [additional paired run](extra.json) compares only the starting checkout and this optimization on the same board. All values are median CPU microseconds per call.

| Workload | Earlier → current suite | Change | Starting → optimized pair | Change |
|---|---:|---:|---:|---:|
| Varints | 6.9623 → 8.7459 | +25.6% | 8.7330 → 8.7385 | +0.06% |
| Decimal | 9.1655 → 9.4727 | +3.4% | 9.4624 → 9.4645 | +0.02% |
| Heapsort | 21.5807 → 22.2826 | +3.3% | 22.2280 → 22.2202 | -0.03% |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T10:19:09Z to 2027-01-01T10:26:53Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 60.0 to 70.5 °C. Of 92 readings, 0 had nonzero throttle flags.
