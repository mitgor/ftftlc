# Windows 11 x64 on AMD Ryzen 9 9950X3D

[Methods and assembly](README.md) · [CSV](windows.csv) · [Raw samples](windows.json) · [Controls](windows-control.json) · [First pass](windows-first.json) · [Counts](trace.json)

All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Clang and GCC added `-march=native`. Each ratio is the geometric mean of the other build’s median divided by locked FTFTLC’s median across the 15 workloads. Wins count lower locked medians against all three external compilers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.010× | 3.940× | 2.338× | 3.244× | 15/15 |
| Estimated instructions | 1.016× | 4.424× | 2.323× | 4.097× | 13/15 |

![Windows 11 timings and instructions](windows.svg)

Values are medians per call. Bold marks the lowest before rounding. Negative changes indicate lower values for locked FTFTLC. Timing dispersion is median absolute deviation divided by the median.

## Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **1.9227** | 1.9300 | 6.3703 | 2.1776 | 5.0921 | -11.37% |
| Histogram | 2.2373 | **2.2339** | 2.6837 | 2.2716 | 2.5909 | -1.66% |
| FIR | **0.8407** | 0.8443 | 9.1397 | 1.2165 | 7.1944 | -30.59% |
| Heapsort | 3.9552 | **3.9133** | 16.2548 | 11.1320 | 4.8439 | -64.85% |
| Gzip | 72.0617 | **71.6461** | 129.3494 | 115.1742 | 98.2705 | -37.79% |
| Alpha blend | **0.1001** | 0.1001 | 4.0342 | 0.1912 | 3.9216 | -47.64% |
| JSON scan | **2.9243** | 2.9282 | 10.3249 | 7.8637 | 7.1135 | -62.76% |
| Varints | 1.4924 | **1.3141** | 3.6170 | 1.8706 | 3.8035 | -29.75% |
| Lookup | 1.3739 | **1.3663** | 2.6670 | 2.3267 | 2.6199 | -41.28% |
| Fluid dynamics | **13.7182** | 13.7550 | 18.9034 | 15.5206 | 14.9825 | -11.38% |
| Q8 dot | 0.0549 | **0.0546** | 0.2450 | 0.1885 | 0.2513 | -71.05% |
| Sobel | 0.2052 | **0.1996** | 2.9715 | 2.9145 | 2.9708 | -93.15% |
| Block SAD | **0.0261** | 0.0263 | 0.0524 | 0.1022 | 0.0336 | -74.29% |
| NGINX hash | **1.1083** | 1.1099 | 2.9715 | 2.6586 | 2.7949 | -58.25% |
| NGINX escape | **0.4287** | 0.4325 | 3.0736 | 2.9648 | 3.5678 | -85.41% |

## Estimated instructions

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 65,581 | **65,577** | 172,016 | 72,221 | 169,978 | -9.20% |
| Histogram | **35,898** | 35,899 | 57,386 | 39,984 | 57,463 | -10.22% |
| FIR | 11,232 | 11,205 | 277,455 | **9,513** | 240,763 | +17.78% |
| Heapsort | 143,540 | **143,540** | 200,827 | 198,141 | 196,227 | -27.56% |
| Gzip | **1,359,604** | 1,359,610 | 2,321,459 | 1,708,046 | 2,008,479 | -20.40% |
| Alpha blend | **2,172** | 2,176 | 94,228 | 4,418 | 94,245 | -50.74% |
| JSON scan | **57,557** | 57,558 | 301,200 | 262,747 | 266,234 | -78.09% |
| Varints | 49,752 | **39,070** | 135,794 | 72,747 | 144,189 | -46.29% |
| Lookup | **50,874** | 50,876 | 79,932 | 68,921 | 81,127 | -26.18% |
| Fluid dynamics | 354,999 | 354,992 | 420,269 | 370,670 | **342,770** | -4.23% |
| Q8 dot | 1,231 | **1,219** | 6,666 | 3,356 | 6,165 | -63.67% |
| Sobel | 5,508 | **5,311** | 108,602 | 100,620 | 104,257 | -94.72% |
| Block SAD | 489 | **488** | 1,454 | 1,811 | 791 | -73.03% |
| NGINX hash | **44,402** | 44,403 | 87,473 | 87,181 | 92,077 | -49.07% |
| NGINX escape | **5,597** | 5,853 | 119,540 | 108,315 | 131,686 | -94.60% |

## Timing dispersion

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.87% | 0.42% | 0.50% | 0.32% | 0.47% |
| Histogram | 0.42% | 0.43% | 0.19% | 0.32% | 0.39% |
| FIR | 0.50% | 0.30% | 0.46% | 0.62% | 0.65% |
| Heapsort | 0.28% | 0.24% | 0.34% | 0.22% | 0.24% |
| Gzip | 0.21% | 0.33% | 0.29% | 0.29% | 0.12% |
| Alpha blend | 0.15% | 0.37% | 0.53% | 0.16% | 0.24% |
| JSON scan | 0.27% | 0.38% | 0.81% | 0.33% | 0.62% |
| Varints | 0.37% | 0.22% | 0.42% | 0.12% | 0.52% |
| Lookup | 0.70% | 0.64% | 1.11% | 1.47% | 1.44% |
| Fluid dynamics | 0.62% | 0.23% | 0.47% | 0.27% | 0.30% |
| Q8 dot | 0.31% | 0.43% | 0.23% | 0.28% | 0.43% |
| Sobel | 0.19% | 0.34% | 0.37% | 0.56% | 0.37% |
| Block SAD | 2.31% | 0.75% | 3.21% | 1.91% | 2.85% |
| NGINX hash | 0.48% | 0.34% | 0.31% | 0.24% | 0.28% |
| NGINX escape | 3.32% | 2.32% | 5.04% | 2.17% | 2.99% |

## Timing repeatability

Both passes use the same executables. The second pass supplies the headline results. MAD here is the median of the 15 locked timing dispersions. A small advantage within the observed variation can reverse on another run.

| Pass | Locked MAD | vs FTLC | vs Clang | vs GCC | CPU wins |
|---|---:|---:|---:|---:|---:|
| First | 3.14% | 3.875× | 2.266× | 3.316× | 14/15 |
| Repeat | 0.37% | 3.940× | 2.338× | 3.244× | 15/15 |

## First pass with background load (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.8577 ± 25.0% | 2.9868 ± 21.6% | 8.4616 ± 13.8% | 2.8907 ± 20.0% | 7.1740 ± 11.8% |
| Histogram | 3.0089 ± 4.5% | 3.2275 ± 4.7% | 3.7271 ± 6.4% | 3.2598 ± 5.7% | 3.6868 ± 5.4% |
| FIR | 1.0696 ± 7.4% | 1.0284 ± 4.6% | 16.9648 ± 15.9% | 1.4340 ± 3.7% | 12.3109 ± 11.6% |
| Heapsort | 6.6761 ± 4.5% | 6.5906 ± 3.1% | 16.7366 ± 0.7% | 12.9094 ± 1.9% | 8.1158 ± 9.7% |
| Gzip | 100.3424 ± 7.9% | 100.7733 ± 3.1% | 177.9511 ± 8.1% | 151.6365 ± 4.5% | 145.4501 ± 7.7% |
| Alpha blend | 0.1148 ± 3.2% | 0.1263 ± 3.8% | 5.4104 ± 6.0% | 0.2573 ± 4.1% | 5.2756 ± 4.7% |
| JSON scan | 3.6530 ± 14.0% | 3.8552 ± 13.6% | 13.7117 ± 15.4% | 11.1452 ± 18.3% | 9.3200 ± 14.5% |
| Varints | 1.6056 ± 5.4% | 1.4250 ± 5.0% | 3.8641 ± 4.4% | 2.0628 ± 6.9% | 4.0839 ± 4.2% |
| Lookup | 1.3705 ± 0.9% | 1.3714 ± 0.6% | 2.6600 ± 0.8% | 2.3127 ± 0.2% | 2.6009 ± 0.9% |
| Fluid dynamics | 13.7909 ± 0.3% | 13.7358 ± 0.4% | 19.0384 ± 0.6% | 15.5424 ± 0.3% | 15.0501 ± 0.4% |
| Q8 dot | 0.0551 ± 0.4% | 0.0549 ± 0.4% | 0.2475 ± 0.4% | 0.1905 ± 0.3% | 0.2538 ± 0.6% |
| Sobel | 0.2066 ± 0.6% | 0.2024 ± 0.4% | 2.9999 ± 0.5% | 2.9452 ± 0.6% | 3.0213 ± 0.7% |
| Block SAD | 0.0251 ± 0.5% | 0.0250 ± 0.3% | 0.0494 ± 0.1% | 0.0979 ± 0.2% | 0.0318 ± 0.6% |
| NGINX hash | 1.1122 ± 0.7% | 1.1133 ± 0.6% | 3.0041 ± 0.6% | 2.6767 ± 0.9% | 2.8109 ± 0.5% |
| NGINX escape | 0.3947 ± 0.2% | 0.3943 ± 0.2% | 2.7401 ± 0.5% | 2.6977 ± 0.3% | 3.2543 ± 0.4% |

## Same-session controls

| Workload | Previous µs | Locked µs | Clang µs | GCC µs | CPU change | Cycle-unit change |
|---|---:|---:|---:|---:|---:|---:|
| fir | 0.9597 ± 2.7% | 0.8479 ± 2.0% | — | — | -11.66% | -12.97% |
| varints | 1.5325 ± 5.3% | 1.3520 ± 5.2% | — | — | -11.78% | -12.20% |
| varints-shuffled | 1.3433 ± 0.2% | 1.2171 ± 0.5% | 1.7344 ± 0.3% | 3.6710 ± 0.4% | -9.40% | -9.54% |
| varints-grouped | 1.5866 ± 2.4% | 1.2813 ± 2.7% | 1.8799 ± 3.2% | 3.9611 ± 2.1% | -19.24% | -19.03% |
| fir-asymmetric | 1.0538 ± 4.6% | 1.0011 ± 6.1% | — | — | -5.01% | -5.55% |
