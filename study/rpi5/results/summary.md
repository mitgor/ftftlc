# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.53×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.11× against FTLC, 1.74× against Clang, 1.90× against GCC.
On 15 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.1602 | 13.7945 | 19.7410 | 19.7198 | FTLC (1.51×) |
| Histogram | 9.7567 | 11.6759 | 11.0722 | 11.4308 | Clang (1.13×) |
| FIR | 13.8077 | 31.8494 | 14.7304 | 34.3705 | Clang (1.07×) |
| Heapsort | 22.3830 | 28.4590 | 31.8829 | 56.6765 | FTLC (1.27×) |
| Gzip | 160.8517 | 351.6609 | 350.7560 | 359.3412 | Clang (2.18×) |
| Composite | 3.5468 | 10.5702 | 4.5132 | 11.0437 | Clang (1.27×) |
| JSON scan | 9.9729 | 31.8526 | 33.6226 | 30.3947 | GCC (3.05×) |
| Varints | 10.8271 | 11.9716 | 11.6887 | 12.8107 | Clang (1.08×) |
| Lookup | 9.0851 | 10.8677 | 11.0860 | 12.0422 | FTLC (1.20×) |
| Fluid | 60.4428 | 76.4964 | 66.5029 | 65.2451 | GCC (1.08×) |
| Q8 dot | 0.2384 | 2.1141 | 0.4121 | 0.3325 | GCC (1.39×) |
| Sobel | 2.9123 | 11.0391 | 11.0698 | 10.3316 | GCC (3.55×) |
| Block SAD | 0.2611 | 0.5579 | 0.8040 | 0.2895 | GCC (1.11×) |
| NGINX hash | 5.0095 | 9.9324 | 9.7503 | 10.3918 | Clang (1.95×) |
| NGINX escape | 6.2754 | 17.1274 | 13.0946 | 15.1895 | Clang (2.09×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Heapsort experiment

In the [initial four-way run](heap-before.json), FTFTLC took 31.81 µs and upstream FTLC took 28.39 µs.
The [A76 change](../../../src/arch/selected_load.h) separates the two-child descent from the guarded tail and computes both possible next indices alongside the loads.
The kernel and its input stayed unchanged.

A [separate two-worker run](control.json) compared the exact pre-change and optimized executables concurrently. These medians are from that comparison alone.

| Per call | Before | After | Change |
|---|---:|---:|---:|
| CPU time (µs) | 31.77 | 22.35 | -29.7% |
| User cycles | 75,945.90 | 53,437.15 | -29.6% |
| Retired user instructions | 168,834.13 | 160,058.09 | -5.2% |

## Measurement conditions

* Raspberry Pi 5 Model B Rev 1.0, four Cortex-A76 cores, 16 KiB pages, Debian 12, `Linux-6.12.119+rpt-rpi-2712-aarch64-with-glibc2.36`.
* All compilers received `-O3 -mcpu=cortex-a76`. Each compiler chose its own code generation and runtime.
* FTFTLC reported `ftftlc 0.5.9-ftftlc.2 (a64-linux, experimental)`.
* FTLC reported `ftlc 0.5.9 (a64-linux, experimental)`.
* Clang reported `Debian clang version 19.1.7 (3~deb12u1)`.
* GCC reported `gcc (Debian 12.2.0-14+deb12u1) 12.2.0`.
* [Standard suite](../../../benchmarks/README.md#standard-native-suite) with resident workers, one per compiler, started in rotating order. All workers ran at nice +12 without affinity alongside existing services. Contention and shared caches can affect close results.
* Each worker warmed up for three CPU seconds, then recorded ten samples of at least two CPU seconds each. Each batch checked the return sum. Reference checks covered the output before and after timing.
* User cycles and retired instructions came from a per-worker Linux perf group. The runner rejects multiplexed counts. CPU time includes system time. Samples contain repeated calls on the same input.
* [Board readings](thermal.csv) every five seconds during the four-way run from 2026-12-31T22:49:00Z to 2026-12-31T22:57:00Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 49.6 to 68.3 °C. Of 96 readings, 0 had nonzero throttle flags.
