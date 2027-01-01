# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.66×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.28× against FTLC, 1.89× against Clang, 2.07× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4608 | 13.7862 | 19.7316 | 19.6860 | FTLC (1.46×) |
| Histogram | 9.2367 | 11.6616 | 11.0620 | 11.4138 | Clang (1.20×) |
| FIR | 7.1768 | 31.7951 | 14.6922 | 34.2762 | Clang (2.05×) |
| Heapsort | 23.3260 | 28.3422 | 31.8030 | 56.3131 | FTLC (1.22×) |
| Gzip | 159.5548 | 350.9251 | 348.7981 | 357.9030 | Clang (2.19×) |
| Composite | 3.5336 | 10.5491 | 4.4972 | 11.0131 | Clang (1.27×) |
| JSON scan | 9.9615 | 31.7532 | 33.4662 | 30.3541 | GCC (3.05×) |
| Varints | 8.7215 | 11.9524 | 11.6525 | 12.8160 | Clang (1.34×) |
| Lookup | 8.3260 | 10.2691 | 11.3363 | 12.0790 | FTLC (1.23×) |
| Fluid | 48.5604 | 76.4186 | 66.5563 | 65.1808 | GCC (1.34×) |
| Q8 dot | 0.2379 | 2.1148 | 0.4112 | 0.3318 | GCC (1.39×) |
| Sobel | 2.9148 | 11.0245 | 11.0882 | 10.3154 | GCC (3.54×) |
| Block SAD | 0.2438 | 0.5570 | 0.8034 | 0.2891 | GCC (1.19×) |
| NGINX hash | 4.9537 | 9.9372 | 9.7406 | 10.3754 | Clang (1.97×) |
| NGINX escape | 6.2676 | 17.0680 | 12.9622 | 15.1772 | Clang (2.07×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 3 of 3 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Lookup | 9.7107 → 8.3731 | -13.8% | 23,207.1 → 20,022.1 | -13.7% | 58,955.0 → 58,955.0 | 0.0% |
| Histogram | 9.7267 → 9.2163 | -5.2% | 23,246.2 → 22,041.8 | -5.2% | 69,487.0 → 68,152.0 | -1.9% |
| Block SAD | 0.2526 → 0.2438 | -3.5% | 603.9 → 582.9 | -3.5% | 1,655.0 → 1,655.0 | 0.0% |

[Code generation and safeguards](../../README.md#lookup-histogram-and-sad) · [Earlier FIR, varints, fluid and SAD experiment](../four/summary.md)

## Histogram sensitivity to repeated values

These [short trials](histogram.csv) restrict each input byte to its low bits to vary the number of active bins. The 256-bin row uses the standard input. Each cell gives median user cycles per call across eight rounds with rotating execution order. These samples are separate from the sustained comparisons.

| Active bins | Previous four arrays | Always two arrays | Adaptive |
|---:|---:|---:|---:|
| 256 | 23,635 | 22,024 | 22,067 |
| 64 | 23,143 | 21,685 | 21,844 |
| 16 | 23,734 | 24,076 | 23,619 |
| 4 | 25,844 | 27,104 | 25,615 |
| 2 | 28,675 | 33,704 | 27,710 |
| 1 | 28,795 | 46,128 | 28,198 |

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2026-12-31T23:55:52Z to 2027-01-01T00:03:15Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 56.2 to 70.0 °C. Of 89 readings, 0 had nonzero throttle flags.
