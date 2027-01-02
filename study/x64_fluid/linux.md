# Ubuntu 24.04 on WSL 2 x64 on AMD Ryzen 9 9950X3D

[Methods and assembly](README.md) · [CSV](linux.csv) · [Raw samples](linux.json) · [Controls](linux-control.json)

All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Clang and GCC added `-march=native`. Each ratio is the geometric mean of the other build’s median divided by locked FTFTLC’s median across the 15 workloads. Wins count lower locked medians against all three external compilers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.010× | 3.924× | 2.492× | 3.568× | 15/15 |
| Retired instructions | 1.017× | 4.554× | 2.868× | 4.350× | 14/15 |
| User cycles | 1.011× | 3.924× | 2.493× | 3.566× | 15/15 |

![Ubuntu 24.04 on WSL 2 timings and instructions](linux.svg)

Values are medians per call. Bold marks the lowest before rounding. Negative changes indicate lower values for locked FTFTLC. Timing dispersion is median absolute deviation divided by the median.

## Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 1.9160 | **1.8949** | 6.3906 | 5.0999 | 5.1690 | -62.85% |
| Histogram | **2.2809** | 2.3093 | 2.7136 | 2.6313 | 2.6166 | -12.24% |
| FIR | 0.8434 | **0.8431** | 9.1791 | 1.1748 | 9.2737 | -28.23% |
| Heapsort | **4.1259** | 4.1303 | 15.5339 | 5.0058 | 4.9953 | -17.49% |
| Gzip | **73.5839** | 74.1381 | 134.0489 | 119.5613 | 110.8964 | -37.99% |
| Alpha blend | **0.1012** | 0.1014 | 4.0819 | 0.2096 | 3.9741 | -51.62% |
| JSON scan | 3.0258 | **3.0207** | 10.2237 | 7.2699 | 9.3779 | -58.45% |
| Varints | 1.4685 | **1.3320** | 3.6054 | 3.4055 | 3.7390 | -60.89% |
| Lookup | **1.4156** | 1.4162 | 2.6842 | 2.5223 | 2.5214 | -43.85% |
| Fluid dynamics | 11.9148 | **11.9101** | 18.9866 | 15.6742 | 15.1534 | -24.01% |
| Q8 dot | **0.0555** | 0.0555 | 0.2492 | 0.1932 | 0.3934 | -71.30% |
| Sobel | 0.2115 | **0.2042** | 2.9927 | 3.0010 | 2.7602 | -93.20% |
| Block SAD | 0.0256 | **0.0250** | 0.0494 | 0.1001 | 0.0504 | -74.97% |
| NGINX hash | 1.1083 | **1.1069** | 3.0007 | 2.6659 | 2.8266 | -58.48% |
| NGINX escape | 0.3997 | **0.3984** | 2.7876 | 2.8789 | 3.2776 | -86.16% |

## Retired instructions

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 65,577 | **65,577** | 172,017 | 176,930 | 169,973 | -62.94% |
| Histogram | **35,898** | 35,898 | 57,396 | 57,381 | 57,425 | -37.44% |
| FIR | 11,231 | 11,217 | 277,457 | **9,516** | 269,301 | +17.87% |
| Heapsort | **143,538** | 143,538 | 200,829 | 202,918 | 199,164 | -29.26% |
| Gzip | 1,359,605 | **1,359,605** | 2,321,457 | 1,934,962 | 2,064,158 | -29.73% |
| Alpha blend | 2,170 | **2,168** | 94,229 | 4,793 | 94,240 | -54.77% |
| JSON scan | 57,556 | **57,556** | 301,197 | 293,345 | 284,771 | -80.38% |
| Varints | 49,753 | **39,057** | 135,795 | 139,989 | 151,448 | -72.10% |
| Lookup | **50,873** | 50,873 | 79,933 | 74,313 | 77,305 | -31.54% |
| Fluid dynamics | 232,496 | **232,496** | 420,270 | 396,016 | 328,009 | -41.29% |
| Q8 dot | 1,228 | **1,218** | 6,671 | 3,859 | 7,959 | -68.44% |
| Sobel | 5,509 | **5,309** | 108,600 | 106,967 | 104,253 | -95.04% |
| Block SAD | 489 | **486** | 1,455 | 1,810 | 791 | -73.15% |
| NGINX hash | 44,403 | **44,403** | 87,467 | 90,247 | 91,050 | -50.80% |
| NGINX escape | **5,600** | 5,853 | 119,538 | 119,533 | 137,761 | -95.10% |

## User cycles

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 10,344 | **10,240** | 34,483 | 27,522 | 27,907 | -62.79% |
| Histogram | **12,244** | 12,381 | 14,556 | 14,111 | 14,022 | -12.26% |
| FIR | 4,525 | **4,525** | 49,214 | 6,315 | 49,722 | -28.35% |
| Heapsort | **21,997** | 22,003 | 82,770 | 26,684 | 26,620 | -17.54% |
| Gzip | **402,742** | 404,169 | 729,673 | 652,123 | 602,814 | -38.02% |
| Alpha blend | **527** | 527 | 21,263 | 1,090 | 20,666 | -51.65% |
| JSON scan | **16,206** | 16,211 | 54,820 | 38,900 | 50,188 | -58.33% |
| Varints | 7,917 | **7,170** | 19,412 | 18,347 | 20,119 | -60.92% |
| Lookup | 7,607 | **7,602** | 14,392 | 13,554 | 13,535 | -43.91% |
| Fluid dynamics | 64,284 | **64,265** | 102,473 | 84,535 | 81,709 | -23.98% |
| Q8 dot | 285 | **284** | 1,274 | 992 | 2,020 | -71.34% |
| Sobel | 1,086 | **1,048** | 15,371 | 15,407 | 14,156 | -93.20% |
| Block SAD | 134 | **131** | 259 | 525 | 264 | -74.98% |
| NGINX hash | 5,959 | **5,954** | 16,154 | 14,356 | 15,205 | -58.53% |
| NGINX escape | 2,108 | **2,095** | 14,705 | 15,168 | 17,242 | -86.19% |

## Timing dispersion

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Decimal | 0.24% | 0.34% | 0.19% | 0.28% | 0.36% |
| Histogram | 0.69% | 0.31% | 0.34% | 0.37% | 0.45% |
| FIR | 0.15% | 0.34% | 0.80% | 0.23% | 0.52% |
| Heapsort | 0.26% | 0.51% | 0.11% | 0.06% | 0.19% |
| Gzip | 0.66% | 0.67% | 0.28% | 0.35% | 0.60% |
| Alpha blend | 0.23% | 0.25% | 0.23% | 0.28% | 0.37% |
| JSON scan | 1.22% | 0.47% | 0.71% | 1.37% | 0.49% |
| Varints | 0.19% | 0.63% | 0.26% | 0.10% | 0.35% |
| Lookup | 0.35% | 0.44% | 0.29% | 0.19% | 0.25% |
| Fluid dynamics | 0.13% | 0.09% | 0.17% | 0.12% | 0.12% |
| Q8 dot | 0.36% | 0.25% | 0.61% | 0.75% | 0.45% |
| Sobel | 0.22% | 0.09% | 0.13% | 0.12% | 0.40% |
| Block SAD | 0.83% | 0.13% | 0.18% | 1.83% | 0.19% |
| NGINX hash | 0.54% | 0.21% | 0.17% | 0.04% | 0.13% |
| NGINX escape | 0.56% | 0.50% | 1.18% | 0.99% | 0.26% |

## Fluid and 7-Zip controls

[Control CSV](linux-control.csv) · [Raw samples](linux-control.json)

PR #40 and current locked FTFTLC ran side by side for fluid. The separate SDK tests ran all six builds. Changes compare current locked FTFTLC with PR #40. The suite averages exclude these controls.

![LZMA timings](linux-lzma.svg)

## CPU time per call in µs ± relative MAD

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 13.606 ± 0.2% | — | 11.796 ± 0.2% | — | — | — | -13.31% |
| Encode | 93,106.472 ± 0.4% | 92,705.287 ± 0.8% | 92,465.753 ± 1.2% | 94,801.289 ± 1.0% | 98,388.438 ± 0.7% | 101,318.257 ± 1.5% | -0.69% |
| Decode | 14,321.060 ± 0.4% | 9,595.623 ± 0.3% | 9,597.240 ± 0.3% | 14,299.628 ± 0.2% | 14,445.575 ± 0.4% | 14,499.936 ± 0.2% | -32.99% |

## Instructions per call

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 354,993 | — | 232,496 | — | — | — | -34.51% |
| Encode | 872,501,285 | 865,659,286 | 865,659,286 | 875,806,331 | 912,417,215 | 950,474,031 | -0.78% |
| Decode | 86,540,396 | 113,042,161 | 113,042,161 | 86,645,134 | 94,880,189 | 93,091,382 | +30.62% |

## User cycles per call

| Workload | PR #40 locked | FTFTLC default | FTFTLC locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|---:|
| Fluid | 73,996 | — | 64,226 | — | — | — | -13.20% |
| Encode | 505,052,692 | 503,532,613 | 501,460,853 | 514,546,208 | 535,453,025 | 551,120,990 | -0.71% |
| Decode | 78,146,376 | 52,409,660 | 52,377,766 | 78,048,543 | 78,871,622 | 79,112,730 | -32.97% |
