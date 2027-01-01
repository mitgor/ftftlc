# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.85×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.54× against FTLC, 2.10× against Clang, 2.29× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.1655 | 13.7702 | 19.7171 | 19.7114 | FTLC (1.50×) |
| Histogram | 8.8000 | 11.6497 | 11.0754 | 11.4350 | Clang (1.26×) |
| FIR | 7.1749 | 31.8317 | 14.6827 | 34.3072 | Clang (2.05×) |
| Heapsort | 21.5807 | 28.4244 | 31.7464 | 56.2799 | FTLC (1.32×) |
| Gzip | 158.9287 | 350.5034 | 348.5412 | 358.3311 | Clang (2.19×) |
| Composite | 1.6214 | 10.5566 | 4.5064 | 11.0224 | Clang (2.78×) |
| JSON scan | 9.9732 | 31.7604 | 33.4835 | 30.3787 | GCC (3.05×) |
| Varints | 6.9623 | 11.9576 | 11.6721 | 12.8062 | Clang (1.68×) |
| Lookup | 7.2700 | 10.7666 | 11.2561 | 11.8262 | FTLC (1.48×) |
| Fluid | 46.3047 | 76.4943 | 66.5503 | 65.2842 | GCC (1.41×) |
| Q8 dot | 0.2321 | 2.1168 | 0.4110 | 0.3328 | GCC (1.43×) |
| Sobel | 2.8027 | 11.0554 | 11.0945 | 10.3387 | GCC (3.69×) |
| Block SAD | 0.2338 | 0.5582 | 0.8033 | 0.2894 | GCC (1.24×) |
| NGINX hash | 4.9766 | 9.9406 | 9.7375 | 10.3998 | Clang (1.96×) |
| NGINX escape | 5.6686 | 17.1033 | 13.1594 | 15.0631 | Clang (2.32×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 4 of 4 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Lookup | 8.3125 → 7.4602 | -10.3% | 19,864.5 → 17,843.4 | -10.2% | 56,863.0 → 56,834.0 | -0.1% |
| Histogram | 9.0017 → 8.8046 | -2.2% | 21,518.2 → 21,042.5 | -2.2% | 67,310.0 → 67,185.0 | -0.2% |
| Block SAD | 0.2377 → 0.2338 | -1.7% | 568.5 → 558.9 | -1.7% | 1,894.0 → 2,015.0 | +6.4% |
| Q8 dot | 0.2375 → 0.2328 | -2.0% | 568.0 → 556.5 | -2.0% | 1,637.0 → 1,564.0 | -4.5% |

[Code generation and safeguards](../../README.md#lookup-histogram-sad-and-q8-dot) · [Earlier lookup recovery and loop scheduling](../recovery/summary.md)

The starting compiler was built from `7744d4a` on main. The optimized compiler was built from `6af77b5`. The native Pi build and the cross-build produced identical benchmark executables for all three workers. The timing comparisons use the same benchmark sources, fixtures and compiler options.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 22,171.61 → 18,574.81 | 56,863.10 → 56,834.09 | 224.69 → 85.73 | 0.60 → 0.43 |
| Histogram | 21,465.49 → 21,048.09 | 67,310.09 → 67,185.08 | 1.96 → 1.59 | 0.35 → 0.48 |
| Block SAD | 567.97 → 558.59 | 1,894.00 → 2,015.00 | 0.00 → 0.00 | 0.01 → 0.01 |
| Q8 dot | 566.09 → 553.92 | 1,637.00 → 1,564.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 21,454 | 21,057 |
| 128 | 21,688 | 21,170 |
| 64 | 21,719 | 21,591 |
| 32 | 22,724 | 22,222 |
| 16 | 24,004 | 23,646 |
| 8 | 27,685 | 26,654 |
| 4 | 25,741 | 25,703 |
| 2 | 27,693 | 27,904 |
| 1 | 28,419 | 28,296 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. Both schedules count every byte.

## Effect of block count

The [length trials](lengths.csv) kept both input planes intact and varied the number of requested results. Each worker verified the matching prefix of the reference. Values are median user cycles per call across eight alternating rounds, including dispatch and loop setup. Negative changes mean fewer cycles. The standard suite measures 32 SAD and 256 Q8 blocks.

| Workload | Blocks | Starting checkout | Optimized | Change |
|---|---:|---:|---:|---:|
| Block SAD | 1 | 28.5 | 31.7 | +11.3% |
| Block SAD | 3 | 75.0 | 78.0 | +3.9% |
| Block SAD | 4 | 98.0 | 79.2 | -19.3% |
| Block SAD | 7 | 167.7 | 155.3 | -7.4% |
| Block SAD | 8 | 146.8 | 150.4 | +2.5% |
| Block SAD | 12 | 247.1 | 223.1 | -9.7% |
| Block SAD | 15 | 318.4 | 300.2 | -5.7% |
| Block SAD | 16 | 287.8 | 281.5 | -2.2% |
| Block SAD | 17 | 320.0 | 316.3 | -1.2% |
| Block SAD | 24 | 429.8 | 429.6 | 0.0% |
| Block SAD | 31 | 599.7 | 578.7 | -3.5% |
| Block SAD | 32 | 567.1 | 560.2 | -1.2% |
| Q8 dot | 1 | 9.0 | 10.0 | +11.1% |
| Q8 dot | 2 | 15.0 | 10.8 | -28.2% |
| Q8 dot | 3 | 17.0 | 13.5 | -20.6% |
| Q8 dot | 4 | 19.0 | 15.2 | -20.1% |
| Q8 dot | 8 | 33.2 | 26.7 | -19.6% |
| Q8 dot | 15 | 58.2 | 41.9 | -28.0% |
| Q8 dot | 16 | 38.9 | 42.8 | +9.9% |
| Q8 dot | 17 | 44.6 | 46.5 | +4.2% |
| Q8 dot | 31 | 95.8 | 79.2 | -17.3% |
| Q8 dot | 32 | 72.7 | 72.4 | -0.3% |
| Q8 dot | 33 | 77.4 | 78.6 | +1.6% |
| Q8 dot | 64 | 139.5 | 139.0 | -0.3% |
| Q8 dot | 128 | 274.3 | 272.9 | -0.5% |
| Q8 dot | 255 | 586.5 | 554.0 | -5.5% |
| Q8 dot | 256 | 568.0 | 553.6 | -2.5% |

## Measurement conditions

* Raspberry Pi 5 Model B Rev 1.0, four Cortex-A76 cores, 16 KiB pages, Debian 12, `Linux-6.12.119+rpt-rpi-2712-aarch64-with-glibc2.36`.
* All compilers received `-O3 -mcpu=cortex-a76`. Each compiler chose its own code generation and runtime.
* FTFTLC reported `ftftlc 0.5.9-ftftlc.2 (a64-linux, experimental)`.
* FTLC reported `ftlc 0.5.9 (a64-linux, experimental)`.
* Clang reported `Debian clang version 19.1.7 (3~deb12u1)`.
* GCC reported `gcc (Debian 12.2.0-14+deb12u1) 12.2.0`.
* [Standard suite](../../../../benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +19 without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T01:18:54Z to 2027-01-01T01:26:23Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 56.2 to 69.4 °C. Of 90 readings, 0 had nonzero throttle flags.
