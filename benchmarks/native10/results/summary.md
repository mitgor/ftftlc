# Native results at -O3

Each cell gives **CPU µs / instructions** for one complete task. Lower is better. The bold time is the lowest observed median in its row. Close results can change order on another run. The prior fork is [9ffe706](https://github.com/mitgor/ftftlc/commit/9ffe706434315aae56d10de224352108bcfb6b36).

[Methods and limits](../README.md) · [Full data including elapsed time and variability](native.csv)

## Apple M4 Max

![Apple M4 Max CPU time and instructions](apple.svg)

Apple instructions come from per-process hardware counters. The first FIR, composite and gzip runs included extended efficiency-core execution. See [the repeat measurements](#apple-repeats-for-mixed-and-efficiency-core-runs) for a second comparison.

| Task | FTFTLC | Prior fork | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | **5.998** / 92,652 | 6.007 / 92,651 | 6.013 / 92,648 | 7.325 / 145,889 | 7.971 / 147,942 |
| Histogram | 3.403 / 69,535 | **3.391** / 69,533 | 4.077 / 82,183 | 3.765 / 82,100 | 3.852 / 90,293 |
| FIR | 4.113 / 27,007 | **3.719** / 26,980 | 20.653 / 249,698 | 4.294 / 37,965 | 16.871 / 233,255 |
| Heapsort | 11.605 / 176,051 | **11.509** / 176,045 | 11.576 / 176,038 | 13.229 / 169,153 | 13.775 / 206,589 |
| Gzip | **206.874** / 697,356 | 207.872 / 697,136 | 497.042 / 1,568,090 | 461.996 / 1,792,094 | 480.060 / 1,686,479 |
| Composite | **2.544** / 15,034 | 14.109 / 68,379 | 13.966 / 68,366 | 3.025 / 19,148 | 14.264 / 68,391 |
| JSON scan | **11.461** / 154,718 | 12.459 / 184,231 | 12.429 / 184,229 | 11.963 / 247,369 | 14.298 / 212,081 |
| Varints | 4.150 / 80,833 | 5.660 / 102,649 | 5.721 / 102,650 | **4.095** / 103,742 | 4.682 / 107,945 |
| Lookup | 4.346 / 67,041 | 4.400 / 67,045 | 4.330 / 67,046 | **4.224** / 64,824 | 5.046 / 73,730 |
| Fluid | 20.343 / 415,432 | 20.006 / 415,396 | 20.209 / 415,416 | 16.993 / 341,283 | **16.740** / 337,125 |

### Change from prior FTFTLC

Positive percentages mean a reduction. Timings use the same concurrent run for both builds.

| Task | Fewer instructions | Less CPU time | CPU µs | Elapsed µs | CPU share |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.0% | +0.1% | 5.998 | 19.156 | 28.5% |
| Histogram | 0.0% | -0.3% | 3.403 | 12.730 | 25.1% |
| FIR | -0.1% | -10.6% | 4.113 | 121.085 | 3.7% |
| Heapsort | 0.0% | -0.8% | 11.605 | 21.500 | 42.9% |
| Gzip | 0.0% | +0.5% | 206.874 | 5956.431 | 3.6% |
| Composite | +78.0% | +82.0% | 2.544 | 77.375 | 4.2% |
| JSON scan | +16.0% | +8.0% | 11.461 | 18.162 | 54.3% |
| Varints | +21.3% | +26.7% | 4.150 | 8.011 | 52.2% |
| Lookup | 0.0% | +1.2% | 4.346 | 8.093 | 50.2% |
| Fluid | 0.0% | -1.7% | 20.343 | 36.570 | 51.5% |

## Ryzen 9 9950X3D

![Ryzen 9 9950X3D CPU time and instructions](ryzen.svg)

Windows instructions are estimates from separate DynamoRIO runs.

| Task | FTFTLC | Prior fork | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | **2.968** / 92,574 | 6.200 / 172,024 | 6.220 / 172,018 | 4.944 / 187,993 | 5.656 / 169,978 |
| Histogram | 3.055 / 69,688 | 3.068 / 69,685 | 3.062 / 69,685 | 2.577 / 57,460 | **2.571** / 57,463 |
| FIR | 8.966 / 285,626 | 8.973 / 285,618 | 8.970 / 285,617 | **6.354** / 174,541 | 11.078 / 383,549 |
| Heapsort | 15.564 / 192,707 | 15.594 / 192,705 | 15.593 / 192,707 | 11.031 / 199,113 | **4.794** / 197,439 |
| Gzip | 116.883 / 1,718,676 | 130.848 / 2,372,647 | 130.510 / 2,372,638 | 120.193 / 2,154,773 | **106.437** / 2,148,494 |
| Composite | **0.684** / 16,450 | 3.882 / 100,382 | 3.879 / 100,377 | 1.471 / 34,889 | 3.705 / 94,245 |
| JSON scan | 8.163 / 180,028 | 9.759 / 301,202 | 9.815 / 301,197 | 7.320 / 309,227 | **7.128** / 266,234 |
| Varints | **2.204** / 92,210 | 4.093 / 135,799 | 4.101 / 135,800 | 3.324 / 154,525 | 5.183 / 151,454 |
| Lookup | 2.597 / 81,985 | 2.591 / 81,983 | 2.590 / 81,981 | **2.354** / 72,270 | 2.532 / 81,127 |
| Fluid | 18.603 / 420,276 | **18.569** / 420,266 | 18.608 / 420,272 | 20.718 / 513,665 | 19.258 / 439,027 |

### Change from prior FTFTLC

Positive percentages mean a reduction. Timings use the same concurrent run for both builds.

| Task | Fewer instructions | Less CPU time | CPU µs | Elapsed µs | CPU share |
|---|---:|---:|---:|---:|---:|
| Decimal | +46.2% | +52.1% | 2.968 | 2.966 | 99.9% |
| Histogram | 0.0% | +0.4% | 3.055 | 3.063 | 99.7% |
| FIR | 0.0% | +0.1% | 8.966 | 8.987 | 99.8% |
| Heapsort | 0.0% | +0.2% | 15.564 | 15.621 | 99.8% |
| Gzip | +27.6% | +10.7% | 116.883 | 117.215 | 99.9% |
| Composite | +83.6% | +82.4% | 0.684 | 0.686 | 99.8% |
| JSON scan | +40.2% | +16.4% | 8.163 | 8.161 | 99.9% |
| Varints | +32.1% | +46.2% | 2.204 | 2.205 | 100.0% |
| Lookup | 0.0% | -0.3% | 2.597 | 2.597 | 99.9% |
| Fluid | 0.0% | -0.2% | 18.603 | 18.621 | 99.9% |

## Scheduling and input-order checks

The solo column has one benchmark worker. Other programs could still run. The concurrent column has five workers. Times are CPU µs per operation. The two runs took place at different times.

| Host | FTFTLC task | Concurrent | Solo | Concurrent elapsed | Solo elapsed |
|---|---|---:|---:|---:|---:|
| Apple M4 Max | composite | 2.544 | 0.844 | 77.375 | 0.974 |
| Apple M4 Max | structural | 11.461 | 12.150 | 18.162 | 12.823 |
| Apple M4 Max | varints | 4.150 | 4.087 | 8.011 | 4.548 |
| Ryzen 9 9950X3D | composite | 0.684 | 0.668 | 0.686 | 0.668 |
| Ryzen 9 9950X3D | structural | 8.163 | 7.957 | 8.161 | 7.954 |
| Ryzen 9 9950X3D | varints | 2.204 | 2.136 | 2.205 | 2.137 |

### Apple repeats for mixed and efficiency-core runs

FIR, composite and gzip had substantial efficiency-core time in the first run. All five builds were rerun for each affected workload. P-core share is weighted by retired instructions across all samples. Both the original and the repeat use the same binaries. [FIR and solo samples](apple-recheck.json) · [Composite and gzip repeats](apple-repeat.json)

| Workload | Compiler | CPU µs | Instructions | P-core share | Repeat CPU µs | Repeat instructions | Repeat P-core share |
|---|---|---:|---:|---:|---:|---:|---:|
| FIR | FTFTLC | 4.113 | 27,007 | 76.3% | 1.789 | 26,849 | 96.6% |
| FIR | Prior fork | 3.719 | 26,980 | 76.3% | 1.801 | 26,848 | 96.6% |
| FIR | FTLC | 20.653 | 249,698 | 78.3% | 11.386 | 249,022 | 97.1% |
| FIR | Clang | 4.294 | 37,965 | 75.1% | 2.224 | 37,810 | 96.8% |
| FIR | GCC | 16.871 | 233,255 | 73.6% | 9.213 | 232,666 | 96.1% |
| Composite | FTFTLC | 2.544 | 15,034 | 48.7% | 0.893 | 14,909 | 95.8% |
| Composite | Prior fork | 14.109 | 68,379 | 57.8% | 3.621 | 67,667 | 96.8% |
| Composite | FTLC | 13.966 | 68,366 | 57.9% | 3.581 | 67,668 | 97.2% |
| Composite | Clang | 3.025 | 19,148 | 47.7% | 1.184 | 19,003 | 95.3% |
| Composite | GCC | 14.264 | 68,391 | 58.4% | 3.523 | 67,667 | 96.9% |
| Gzip | FTFTLC | 206.874 | 697,356 | 0.0% | 66.743 | 687,396 | 96.2% |
| Gzip | Prior fork | 207.872 | 697,136 | 0.0% | 65.994 | 687,446 | 96.4% |
| Gzip | FTLC | 497.042 | 1,568,090 | 0.0% | 181.328 | 1,544,704 | 95.8% |
| Gzip | Clang | 461.996 | 1,792,094 | 0.0% | 161.464 | 1,769,939 | 95.7% |
| Gzip | GCC | 480.060 | 1,686,479 | 0.0% | 148.794 | 1,663,010 | 96.6% |

### Ryzen input-order diagnostic

Same items in shuffled order and grouped by length, using the same timed executables. Each entry gives CPU µs / estimated instructions. The JSON input for this check is a separate array of strings.

| Input | FTFTLC | Prior fork | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| structural-shuffled | 8.512 / 169,952 | 10.455 / 265,300 | 10.463 / 265,302 | 6.346 / 273,651 | 5.932 / 240,827 |
| varints-shuffled | 2.040 / 92,219 | 4.022 / 135,791 | 4.054 / 135,799 | 3.192 / 154,525 | 5.027 / 151,456 |
| structural-grouped | 6.078 / 169,958 | 7.945 / 265,310 | 7.911 / 265,302 | 6.618 / 273,651 | 6.054 / 240,827 |
| varints-grouped | 2.251 / 92,211 | 3.998 / 135,795 | 3.992 / 135,796 | 3.216 / 154,525 | 4.714 / 151,456 |
