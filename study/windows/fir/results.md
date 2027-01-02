# Windows x64 native results

[Method and assembly](README.md) · [CSV](windows.csv) · [Timing](windows.json) · [Counts](trace.json) · [Controls](control.json)

FTFTLC used plain `-O3` (default) and `-O3 -lockcputype` (locked). FTLC 0.6.2, Clang 23.1.8 and GCC 16.2.0 used `-O3 -march=native`. Ratios are geometric means of the comparison result divided by the locked result per workload. Wins count locked medians lower than all three other compilers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.001× | 3.862× | 2.296× | 3.184× | 15/15 |
| Estimated instructions per call | 1.000× | 4.316× | 2.266× | 3.996× | 13/15 |

![Native Windows comparison](comparison.svg)

## Process CPU time (µs)

Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 1.9880 | **1.9856** | 6.5190 | 2.2435 | 5.2359 | -11.49% |
| Histogram | **2.3245** | 2.3258 | 2.7745 | 2.3487 | 2.6787 | -0.98% |
| FIR | 0.9685 | **0.9676** | 9.1059 | 1.2140 | 7.1998 | -20.30% |
| Heapsort | **3.9225** | 3.9405 | 16.2674 | 11.1520 | 4.8531 | -64.67% |
| Gzip | **72.3040** | 72.3579 | 131.3155 | 116.2487 | 98.6291 | -37.76% |
| Alpha blend | 0.1007 | **0.1004** | 4.0547 | 0.1922 | 3.9491 | -47.80% |
| JSON scan | **2.9365** | 2.9388 | 10.4216 | 7.8997 | 7.1357 | -62.80% |
| Varints | **1.4709** | 1.4839 | 3.6086 | 1.8681 | 3.8051 | -20.57% |
| Lookup | 1.3623 | **1.3615** | 2.6398 | 2.3082 | 2.5959 | -41.01% |
| Fluid dynamics | 13.6536 | **13.6213** | 18.9240 | 15.3605 | 14.8944 | -11.32% |
| Q8 dot | 0.0553 | **0.0551** | 0.2472 | 0.1902 | 0.2542 | -71.03% |
| Sobel | 0.2086 | **0.2034** | 2.9990 | 2.9473 | 3.0174 | -93.10% |
| Block SAD | 0.0251 | **0.0250** | 0.0493 | 0.0979 | 0.0318 | -74.48% |
| NGINX hash | **1.1052** | 1.1096 | 2.9787 | 2.6618 | 2.7925 | -58.31% |
| NGINX escape | 0.3932 | **0.3927** | 2.7472 | 2.6957 | 3.2370 | -85.43% |

## Estimated instructions per call

Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 65,585 | **65,578** | 172,021 | 72,221 | 169,978 | -9.20% |
| Histogram | 35,908 | **35,894** | 57,396 | 39,984 | 57,463 | -10.23% |
| FIR | 12,842 | 12,830 | 277,454 | **9,513** | 240,763 | +34.87% |
| Heapsort | **143,538** | 143,540 | 200,829 | 198,141 | 196,227 | -27.56% |
| Gzip | 1,359,605 | **1,359,605** | 2,321,457 | 1,708,046 | 2,008,479 | -20.40% |
| Alpha blend | 2,171 | **2,167** | 94,227 | 4,418 | 94,245 | -50.95% |
| JSON scan | **57,551** | 57,554 | 301,197 | 262,747 | 266,234 | -78.10% |
| Varints | **49,753** | 49,756 | 135,793 | 72,747 | 144,189 | -31.60% |
| Lookup | **50,868** | 50,873 | 79,932 | 68,921 | 81,127 | -26.19% |
| Fluid dynamics | 354,993 | 354,994 | 420,268 | 370,670 | **342,770** | -4.23% |
| Q8 dot | 1,232 | **1,219** | 6,673 | 3,356 | 6,167 | -63.67% |
| Sobel | 5,508 | **5,310** | 108,600 | 100,620 | 104,257 | -94.72% |
| Block SAD | **487** | 489 | 1,458 | 1,811 | 791 | -73.01% |
| NGINX hash | 44,404 | **44,397** | 87,466 | 87,181 | 92,079 | -49.07% |
| NGINX escape | **5,597** | 5,851 | 119,535 | 108,315 | 131,686 | -94.60% |

## Same-session controls

CPU time in µs per call with median absolute deviation as a percentage of the median. The original cases ran two locked builds together. The reordered inputs ran four builds together. Negative changes mean less time than the previous locked build.

| Input | Previous | Locked | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|
| fir | 1.2796 (0.20%) | 0.9395 (0.39%) | — | — | -26.57% |
| varints | 2.0886 (0.35%) | 1.4552 (0.37%) | — | — | -30.33% |
| varints-shuffled | 1.9794 (0.21%) | 1.3465 (0.35%) | 1.7345 (0.25%) | 3.6759 (0.48%) | -31.97% |
| varints-grouped | 1.9638 (0.52%) | 1.5541 (0.25%) | 1.8059 (0.56%) | 3.8933 (0.44%) | -20.86% |
