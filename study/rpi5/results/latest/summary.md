# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.79×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.46× against FTLC, 2.05× against Clang, 2.23× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4781 | 13.7738 | 19.7259 | 19.6793 | FTLC (1.45×) |
| Histogram | 9.0141 | 11.6552 | 11.0835 | 11.4190 | Clang (1.23×) |
| FIR | 7.1573 | 31.8200 | 14.6909 | 34.2837 | Clang (2.05×) |
| Heapsort | 21.5959 | 28.3269 | 31.7837 | 56.4428 | FTLC (1.31×) |
| Gzip | 158.4272 | 350.9710 | 349.5664 | 357.9941 | Clang (2.21×) |
| Composite | 1.6243 | 10.5521 | 4.5047 | 11.0170 | Clang (2.77×) |
| JSON scan | 9.9560 | 31.7711 | 33.5576 | 30.3595 | GCC (3.05×) |
| Varints | 6.9657 | 11.9602 | 11.6672 | 12.8038 | Clang (1.67×) |
| Lookup | 8.5378 | 10.4497 | 11.5769 | 11.6014 | FTLC (1.22×) |
| Fluid | 46.4012 | 76.4710 | 66.5362 | 65.3426 | GCC (1.41×) |
| Q8 dot | 0.2378 | 2.1156 | 0.4107 | 0.3331 | GCC (1.40×) |
| Sobel | 2.9065 | 11.0564 | 11.0909 | 10.3444 | GCC (3.56×) |
| Block SAD | 0.2375 | 0.5576 | 0.8054 | 0.2897 | GCC (1.22×) |
| NGINX hash | 4.9870 | 9.9458 | 9.7686 | 10.4027 | Clang (1.96×) |
| NGINX escape | 6.2701 | 17.0594 | 12.9965 | 15.2075 | Clang (2.07×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 4 of 4 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Lookup | 8.9954 → 8.3293 | -7.4% | 21,512.8 → 19,893.5 | -7.5% | 58,955.0 → 56,863.0 | -3.5% |
| Histogram | 9.2173 → 8.9956 | -2.4% | 22,040.8 → 21,495.9 | -2.5% | 68,152.0 → 67,310.0 | -1.2% |
| Heapsort | 22.7437 → 21.6009 | -5.0% | 54,360.3 → 51,621.2 | -5.0% | 151,813.1 → 150,664.1 | -0.8% |
| Block SAD | 0.2437 → 0.2374 | -2.6% | 582.6 → 567.8 | -2.5% | 1,655.0 → 1,895.0 | +14.5% |

[Code generation and safeguards](../../README.md#lookup-recovery-and-loop-scheduling) · [Earlier suite and lookup regression](../blend/summary.md)

## Lookup against the earlier worker

The [additional paired run](recovery.json) compared this build directly with the worker from [before the regression](../lookup/summary.md). The earlier binary matched by SHA-256. Median CPU time went from 8.4388 to 8.3243 µs per call (-1.4%). The starting checkout in the table above matches the [subsequent build](../blend/summary.md#lookup-regression). The two comparisons ran separately.

Across the three independent four-compiler runs, lookup took 8.3260, 8.9308 and 8.5378 µs, respectively. The latest median was +2.5% relative to the first and -4.4% relative to the second. These runs differ in system load and timing. Use the paired results above for the direct comparisons.

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These repeat the tuning trials after the sustained run. Short samples are sensitive to changes in branch prediction.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Lookup | 22,611.70 → 20,746.18 | 58,955.10 → 56,863.10 | 188.70 → 167.36 | 0.58 → 0.49 |
| Histogram | 21,969.26 → 21,531.32 | 68,152.09 → 67,310.09 | 1.51 → 2.04 | 0.27 → 0.41 |
| Heapsort | 54,830.29 → 51,697.80 | 151,813.22 → 150,664.21 | 299.15 → 211.35 | 1.03 → 0.52 |
| Block SAD | 581.93 → 569.08 | 1,655.00 → 1,895.00 | 0.00 → 0.00 | 0.01 → 0.01 |

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Starting checkout | Optimized |
|---:|---:|---:|
| 256 | 21,939 | 21,461 |
| 128 | 21,860 | 21,652 |
| 64 | 21,756 | 21,739 |
| 32 | 22,429 | 22,813 |
| 16 | 23,693 | 23,773 |
| 8 | 27,357 | 27,446 |
| 4 | 26,419 | 25,783 |
| 2 | 27,622 | 28,599 |
| 1 | 28,831 | 28,347 |

The adaptive loop samples the first 16 bytes. It can choose a slower schedule if the start of the buffer is unrepresentative. All three schedules count every byte.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T00:54:05Z to 2027-01-01T01:01:39Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 56.8 to 69.4 °C. Of 91 readings, 0 had nonzero throttle flags.
