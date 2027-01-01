# Raspberry Pi 5 compiler measurements

FTFTLC had the lowest median CPU time on **15 of 15** workloads.
The geometric mean speedup was **1.65×** against the fastest other compiler on each workload.
Against individual compilers the geometric means were 2.26× against FTLC, 1.88× against Clang, 2.04× against GCC.
On 14 of 15 workloads, even the slowest FTFTLC sample took less CPU time per call than the fastest competing sample.

Times are median process CPU microseconds per call. Lower is better. The last column divides the fastest competing time by FTFTLC time using unrounded medians.

| Workload | FTFTLC | FTLC | Clang | GCC | Fastest rival / FTFTLC |
|---|---:|---:|---:|---:|---:|
| Decimal | 9.4578 | 13.7880 | 19.7401 | 19.6815 | FTLC (1.46×) |
| Histogram | 9.7380 | 11.6489 | 11.0573 | 11.4200 | Clang (1.14×) |
| FIR | 7.1718 | 31.8209 | 14.6984 | 34.2568 | Clang (2.05×) |
| Heapsort | 21.9052 | 28.2404 | 31.7836 | 56.4747 | FTLC (1.29×) |
| Gzip | 159.2292 | 351.5160 | 349.9074 | 358.5706 | Clang (2.20×) |
| Composite | 3.5366 | 10.5267 | 4.5044 | 11.0026 | Clang (1.27×) |
| JSON scan | 9.9889 | 31.8121 | 33.5638 | 30.3264 | GCC (3.04×) |
| Varints | 8.3850 | 11.9567 | 11.6795 | 12.7998 | Clang (1.39×) |
| Lookup | 9.6888 | 10.5645 | 11.6108 | 11.6386 | FTLC (1.09×) |
| Fluid | 48.6961 | 76.3857 | 66.4890 | 65.2510 | GCC (1.34×) |
| Q8 dot | 0.2380 | 2.1095 | 0.4114 | 0.3330 | GCC (1.40×) |
| Sobel | 2.9110 | 11.0446 | 11.0816 | 10.3280 | GCC (3.55×) |
| Block SAD | 0.2528 | 0.5577 | 0.8049 | 0.2896 | GCC (1.15×) |
| NGINX hash | 4.9577 | 9.9284 | 9.7399 | 10.3929 | Clang (1.96×) |
| NGINX escape | 6.2846 | 17.1199 | 13.0175 | 15.1828 | Clang (2.07×) |

[CPU time, interquartile range and hardware counts per call](medians.csv) · [All 600 samples and hashes](final.json)

## Effect of the Cortex-A76 optimizations

The [two-worker comparison](control.json) ran the starting checkout and optimized build together on the same board. Each entry is a median per call over ten samples. The four-way table above comes from a separate run. Both runs used identical optimized workers, inputs and reference outputs.
On 4 of 4 workloads, every optimized sample took less CPU time per call than every baseline sample.

| Workload | CPU µs | Change | User cycles | Change | Instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| FIR | 13.7806 → 7.1624 | -48.0% | 32,919.0 → 17,125.0 | -48.0% | 26,826.1 → 26,853.0 | +0.1% |
| Varints | 10.4896 → 8.3779 | -20.1% | 25,090.8 → 20,026.4 | -20.2% | 54,420.0 → 44,446.0 | -18.3% |
| Fluid | 60.6575 → 48.5843 | -19.9% | 144,952.9 → 116,083.4 | -19.9% | 309,756.3 → 326,184.2 | +5.3% |
| Block SAD | 0.2608 → 0.2529 | -3.0% | 623.1 → 604.0 | -3.1% | 1,719.0 → 1,655.0 | -3.7% |

[Code generation and safeguards](../../README.md#four-workload-follow-up) · [Earlier suite and heapsort experiment](../summary.md)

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
* [Board readings](thermal.csv) every five seconds during the four-way run from 2026-12-31T23:18:19Z to 2026-12-31T23:25:58Z. The ondemand governor was unchanged. The clock read 2.400017–2.400037 GHz and the temperature ranged from 55.6 to 69.4 °C. Of 92 readings, 0 had nonzero throttle flags.
