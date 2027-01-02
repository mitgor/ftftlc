# Windows 11 x64 on AMD Ryzen 9 9950X3D

[Methods and assembly](README.md) · [CSV](windows.csv) · [Raw samples](windows.json) · [Controls](windows-control.json) · [Counts](trace.json)

All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Clang and GCC added `-march=native`. Each ratio is the geometric mean of the other build’s median divided by locked FTFTLC’s median across the 15 workloads. Wins count lower locked medians against all three external compilers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.009× | 3.965× | 2.359× | 3.272× | 15/15 |
| Estimated instructions | 1.018× | 4.556× | 2.392× | 4.219× | 14/15 |

![Windows 11 timings and instructions](windows.svg)

Values are medians per call. Bold marks the lowest before rounding. Negative changes indicate lower values for locked FTFTLC. Timing dispersion is median absolute deviation divided by the median.

## Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **1.9073** | 1.9168 | 6.3342 | 2.1634 | 5.0398 | -11.40% |
| Histogram | 2.2401 | **2.2292** | 2.6700 | 2.2665 | 2.5847 | -1.65% |
| FIR | **0.8382** | 0.8416 | 9.0893 | 1.2148 | 7.2058 | -30.72% |
| Heapsort | 3.9360 | **3.9295** | 16.2484 | 11.1377 | 4.8323 | -64.72% |
| Gzip | **71.3052** | 71.8936 | 130.0391 | 115.4002 | 98.2248 | -37.70% |
| Alpha blend | **0.0999** | 0.0999 | 4.0274 | 0.1908 | 3.9171 | -47.65% |
| JSON scan | 2.9308 | **2.9277** | 10.3909 | 7.8843 | 7.1204 | -62.87% |
| Varints | 1.4826 | **1.3143** | 3.5989 | 1.8613 | 3.7999 | -29.39% |
| Lookup | 1.3549 | **1.3544** | 2.6221 | 2.2927 | 2.5802 | -40.92% |
| Fluid dynamics | **11.6847** | 11.7316 | 18.5509 | 15.1926 | 14.7449 | -22.78% |
| Q8 dot | 0.0547 | **0.0546** | 0.2448 | 0.1888 | 0.2518 | -71.07% |
| Sobel | 0.2042 | **0.1998** | 2.9521 | 2.9179 | 2.9776 | -93.15% |
| Block SAD | 0.0249 | **0.0249** | 0.0491 | 0.0971 | 0.0316 | -74.39% |
| NGINX hash | **1.0982** | 1.0989 | 2.9607 | 2.6385 | 2.7653 | -58.35% |
| NGINX escape | 0.3921 | **0.3914** | 2.7267 | 2.6719 | 3.2390 | -85.35% |

## Estimated instructions

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **65,574** | 65,578 | 172,016 | 72,221 | 169,978 | -9.20% |
| Histogram | **35,887** | 35,898 | 57,395 | 39,984 | 57,463 | -10.22% |
| FIR | 11,231 | 11,210 | 277,456 | **9,513** | 240,763 | +17.84% |
| Heapsort | 143,539 | **143,537** | 200,829 | 198,141 | 196,227 | -27.56% |
| Gzip | **1,359,603** | 1,359,605 | 2,321,460 | 1,708,046 | 2,008,479 | -20.40% |
| Alpha blend | 2,169 | **2,166** | 94,234 | 4,418 | 94,245 | -50.97% |
| JSON scan | **57,556** | 57,558 | 301,200 | 262,747 | 266,234 | -78.09% |
| Varints | 49,751 | **39,057** | 135,796 | 72,747 | 144,189 | -46.31% |
| Lookup | 50,874 | **50,872** | 79,932 | 68,921 | 81,127 | -26.19% |
| Fluid dynamics | 232,495 | **232,494** | 420,275 | 370,670 | 342,770 | -37.28% |
| Q8 dot | 1,229 | **1,219** | 6,671 | 3,356 | 6,165 | -63.67% |
| Sobel | 5,509 | **5,312** | 108,600 | 100,620 | 104,257 | -94.72% |
| Block SAD | 493 | **483** | 1,453 | 1,811 | 791 | -73.33% |
| NGINX hash | 44,405 | **44,403** | 87,464 | 87,181 | 92,079 | -49.07% |
| NGINX escape | **5,606** | 5,847 | 119,541 | 108,315 | 131,686 | -94.60% |

## Timing dispersion

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.27% | 0.60% | 0.43% | 0.40% | 0.67% |
| Histogram | 0.31% | 0.22% | 0.17% | 0.22% | 0.16% |
| FIR | 0.35% | 0.23% | 0.38% | 0.19% | 0.22% |
| Heapsort | 0.22% | 0.19% | 0.43% | 0.17% | 0.33% |
| Gzip | 0.48% | 0.29% | 0.17% | 0.48% | 0.61% |
| Alpha blend | 0.52% | 0.29% | 0.66% | 0.26% | 0.28% |
| JSON scan | 0.37% | 0.31% | 0.80% | 0.28% | 0.26% |
| Varints | 0.44% | 0.69% | 0.41% | 0.13% | 0.30% |
| Lookup | 0.23% | 0.54% | 0.34% | 0.26% | 0.45% |
| Fluid dynamics | 0.60% | 0.52% | 0.40% | 0.32% | 0.38% |
| Q8 dot | 0.26% | 0.55% | 0.39% | 0.36% | 0.20% |
| Sobel | 0.36% | 0.56% | 0.55% | 0.57% | 0.36% |
| Block SAD | 0.22% | 0.17% | 0.18% | 0.15% | 0.47% |
| NGINX hash | 0.51% | 0.55% | 0.44% | 0.27% | 0.41% |
| NGINX escape | 0.44% | 0.59% | 0.34% | 0.43% | 0.61% |

## Fluid and 7-Zip controls

[Control CSV](windows-control.csv) · [Raw samples](windows-control.json) · [SDK instrumentation checks](sdk-trace.json)

PR #40 and current locked FTFTLC ran side by side for fluid. The separate SDK tests ran all six builds. Changes compare current locked FTFTLC with PR #40. The suite averages exclude these controls.

![LZMA timings](windows-lzma.svg)

## CPU time per call in µs ± relative MAD

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 13.207 ± 0.2% | — | 11.495 ± 0.5% | — | — | — | -12.97% |
| Encode | 89,518.229 ± 0.4% | 87,890.625 ± 0.4% | 88,216.146 ± 0.4% | 89,192.708 ± 0.7% | 89,192.708 ± 0.7% | 92,684.659 ± 0.4% | -1.45% |
| Decode | 13,894.875 ± 0.3% | 9,404.240 ± 0.3% | 9,389.671 ± 0.3% | 13,991.705 ± 0.0% | 14,189.470 ± 0.4% | 13,793.103 ± 0.1% | -32.42% |

Windows SDK counts are unavailable because instrumentation changed the output. Native timing passed the byte checks.

## Instructions per call

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 354,992 | — | 232,494 | — | — | — | -34.51% |

## Windows cycle units per call

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 56,627 | — | 49,251 | — | — | — | -13.03% |
| Encode | 383,145,427 | 377,365,829 | 378,588,048 | 382,845,389 | 385,488,269 | 397,442,838 | -1.19% |
| Decode | 59,700,167 | 40,407,326 | 40,403,257 | 59,933,631 | 60,809,943 | 59,050,767 | -32.32% |

The chart uses the full repeat. The [first pass](windows-first.json) ran under variable background load on these same binaries.

## First pass with background load (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 2.1236 ± 8.3% | 2.1403 ± 9.2% | 6.9324 ± 6.3% | 2.4200 ± 8.4% | 5.4219 ± 4.6% |
| Histogram | 2.8045 ± 16.4% | 2.7297 ± 16.3% | 3.5371 ± 17.8% | 2.7618 ± 15.4% | 3.1559 ± 15.7% |
| FIR | 0.9890 ± 7.8% | 0.9671 ± 7.9% | 13.6212 ± 28.1% | 1.3521 ± 4.8% | 11.0457 ± 25.1% |
| Heapsort | 6.3490 ± 9.3% | 6.3990 ± 11.1% | 16.5043 ± 0.9% | 12.7230 ± 2.0% | 7.6861 ± 9.9% |
| Gzip | 96.0394 ± 8.2% | 94.9508 ± 7.2% | 174.7379 ± 11.5% | 143.9252 ± 7.8% | 136.3721 ± 8.8% |
| Alpha blend | 0.1253 ± 3.6% | 0.1173 ± 2.5% | 5.8934 ± 6.2% | 0.2422 ± 7.0% | 5.5026 ± 5.6% |
| JSON scan | 4.1885 ± 4.1% | 4.0399 ± 7.3% | 15.3256 ± 14.1% | 12.4233 ± 13.1% | 11.3446 ± 5.3% |
| Varints | 2.1761 ± 4.6% | 1.9211 ± 7.9% | 4.9880 ± 8.2% | 2.7285 ± 2.6% | 5.2589 ± 4.7% |
| Lookup | 1.3730 ± 0.6% | 1.3813 ± 1.2% | 2.6624 ± 0.6% | 2.3248 ± 0.7% | 2.6161 ± 0.3% |
| Fluid dynamics | 11.8581 ± 0.5% | 11.8490 ± 0.8% | 18.8486 ± 0.7% | 15.3868 ± 0.4% | 14.8706 ± 0.4% |
| Q8 dot | 0.0552 ± 0.4% | 0.0548 ± 0.4% | 0.2465 ± 0.1% | 0.1902 ± 0.3% | 0.2537 ± 0.4% |
| Sobel | 0.2051 ± 0.5% | 0.2012 ± 0.4% | 2.9879 ± 0.4% | 2.9324 ± 0.3% | 3.0048 ± 0.5% |
| Block SAD | 0.0251 ± 0.1% | 0.0249 ± 0.3% | 0.0492 ± 0.5% | 0.0978 ± 0.3% | 0.0318 ± 0.1% |
| NGINX hash | 1.1037 ± 0.3% | 1.1082 ± 0.5% | 2.9673 ± 0.6% | 2.6504 ± 0.4% | 2.7919 ± 0.2% |
| NGINX escape | 0.3926 ± 0.3% | 0.3931 ± 0.2% | 2.7399 ± 0.2% | 2.6892 ± 0.3% | 3.2463 ± 0.2% |
