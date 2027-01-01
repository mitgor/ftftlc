# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.78×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.45× against FTLC, 2.03× against Clang, 2.21× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4606 | 13.7758 | 19.7161 | 19.6849 | FTLC (1.46×) |
| Histogram | 9.2112 | 11.6300 | 11.0701 | 11.4393 | Clang (1.20×) |
| FIR | 7.1817 | 31.7668 | 14.6918 | 34.2324 | Clang (2.05×) |
| Heapsort | 22.7460 | 28.2558 | 31.7449 | 56.4740 | FTLC (1.24×) |
| Gzip | 158.3007 | 350.2264 | 348.7571 | 357.8715 | Clang (2.20×) |
| Composite | 1.6226 | 10.5270 | 4.4994 | 11.0040 | Clang (2.77×) |
| JSON scan | 9.9520 | 31.8071 | 33.5486 | 30.3051 | GCC (3.05×) |
| Varints | 6.9578 | 11.9440 | 11.6518 | 12.8117 | Clang (1.67×) |
| Lookup | 8.9308 | 10.8688 | 11.2873 | 11.5792 | FTLC (1.22×) |
| Fluid | 46.3168 | 76.4614 | 66.5132 | 65.2348 | GCC (1.41×) |
| Q8 dot | 0.2381 | 2.1144 | 0.4104 | 0.3325 | GCC (1.40×) |
| Sobel | 2.9014 | 11.0252 | 11.0745 | 10.3126 | GCC (3.55×) |
| Block SAD | 0.2437 | 0.5573 | 0.8043 | 0.2890 | GCC (1.19×) |
| NGINX hash | 4.9752 | 9.9362 | 9.7528 | 10.3794 | Clang (1.96×) |
| NGINX escape | 6.2694 | 17.0885 | 13.0112 | 15.1793 | Clang (2.08×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 4 of 4 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| Heapsort | 23.2582 → 22.7316 | -2.3% | 55,631.1 → 54,315.8 | -2.4% | 160,058.1 → 151,813.1 | -5.2% |
| Composite | 3.5362 → 1.6325 | -53.8% | 8,454.3 → 3,898.7 | -53.9% | 14,894.0 → 7,223.0 | -51.5% |
| Varints | 8.7091 → 6.9555 | -20.1% | 20,823.5 → 16,618.5 | -20.2% | 44,446.0 → 41,375.0 | -6.9% |
| Fluid | 48.5529 → 46.2133 | -4.8% | 116,028.6 → 110,569.8 | -4.7% | 326,184.2 → 243,622.2 | -25.3% |

[Code generation and safeguards](../../README.md#heapsort-composite-varints-and-fluid) · [Earlier lookup, histogram and SAD experiment](../lookup/summary.md)

## Hardware counters during tuning

These [short trials](probes.csv) ran the same two executables in alternating order for eight rounds of about 40 ms per worker. Each cell gives median user events per call before and after tuning. Linux perf counted all four events together. These trials helped select the schedules and are separate from the sustained comparisons above.

| Workload | Cycles | Instructions | Branch misses | Cache misses |
|---|---:|---:|---:|---:|
| Heapsort | 55,833.90 → 54,260.93 | 160,058.23 → 151,813.22 | 309.03 → 280.02 | 0.84 → 0.24 |
| Composite | 8,451.45 → 3,867.23 | 14,894.04 → 7,223.02 | 1.01 → 0.00 | 0.14 → 0.08 |
| Varints | 20,812.63 → 16,612.78 | 44,446.09 → 41,375.07 | 35.02 → 32.02 | 0.15 → 0.14 |
| Fluid | 116,318.03 → 110,245.66 | 326,184.43 → 243,622.41 | 9.15 → 9.25 | 4.32 → 2.20 |

## Lookup regression

The [additional paired run](lookup.json) measured 8.5204 µs per call before tuning and 9.0181 µs after (+5.8%). The lookup instructions were byte-identical but moved within the native executable. This comparison cannot isolate the effect of code placement.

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2027-01-01T00:20:27Z to 2027-01-01T00:27:51Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 55.1 to 68.8 °C. Of 89 readings, 0 had nonzero throttle flags.
