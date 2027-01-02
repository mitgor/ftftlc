# Apple M4 Max native comparison

[Method and assembly](README.md) · [CSV](apple.csv) · [Standard samples](apple.json) · [Controls and 7-Zip](control.json)

All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Apple Clang and GCC added `-mcpu=native`. Ratios are geometric means of the comparison median divided by the locked median for each of the 15 workloads. Wins count lower locked medians against all three peers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.003× | 2.730× | 2.136× | 2.527× | 15/15 |
| Cycles | 1.003× | 2.732× | 2.137× | 2.528× | 15/15 |
| Retired instructions | 1.000× | 2.987× | 2.417× | 2.927× | 15/15 |

![CPU time and retired instructions](comparison.svg)

Figures are medians per call. Bold marks the lowest value before rounding. Negative changes indicate lower values for locked FTFTLC.

## Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **2.8577** | 2.8652 | 6.0396 | 7.3744 | 8.0583 | -61.15% |
| Histogram | 3.3794 | **3.3773** | 4.0418 | 3.7303 | 3.8152 | -9.46% |
| FIR | **1.5970** | 1.5976 | 11.7133 | 2.3136 | 9.5295 | -30.95% |
| Heapsort | 11.3770 | **11.3707** | 12.7888 | 14.7507 | 15.1669 | -22.91% |
| Gzip | 70.5147 | **69.7945** | 188.9460 | 168.0176 | 156.4118 | -58.46% |
| Alpha blend | 0.4777 | **0.4768** | 3.4460 | 1.2513 | 3.6586 | -61.90% |
| JSON scan | 4.2058 | **4.1819** | 14.2132 | 14.4021 | 17.2812 | -70.96% |
| Varints | **2.2152** | 2.2161 | 6.1558 | 4.1898 | 4.8702 | -47.11% |
| Lookup | 2.0020 | **1.9467** | 4.4183 | 4.1983 | 5.1403 | -53.63% |
| Fluid dynamics | **11.9573** | 11.9747 | 19.5303 | 16.5378 | 16.3792 | -27.59% |
| Q8 dot | 0.1121 | **0.1118** | 0.2725 | 0.1173 | 0.1173 | -4.70% |
| Sobel | 0.5769 | **0.5767** | 3.9645 | 3.5319 | 3.4652 | -83.67% |
| Block SAD | 0.1128 | **0.1128** | 0.1725 | 0.2591 | 0.1310 | -56.48% |
| NGINX hash | 1.7208 | **1.7134** | 3.9301 | 3.3966 | 3.6796 | -49.55% |
| NGINX escape | **1.0165** | 1.0171 | 4.2475 | 4.6748 | 4.9664 | -78.24% |

## Cycles

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **8,591** | 8,597 | 18,240 | 22,243 | 24,250 | -61.35% |
| Histogram | **10,101** | 10,103 | 12,092 | 11,139 | 11,416 | -9.31% |
| FIR | 4,713 | **4,713** | 34,520 | 6,819 | 28,044 | -30.88% |
| Heapsort | **34,203** | 34,220 | 38,497 | 44,227 | 45,556 | -22.62% |
| Gzip | 217,216 | **215,102** | 582,943 | 519,968 | 482,438 | -58.63% |
| Alpha blend | 1,423 | **1,423** | 10,335 | 3,741 | 10,987 | -61.96% |
| JSON scan | 12,601 | **12,504** | 42,460 | 43,080 | 51,502 | -70.98% |
| Varints | **6,804** | 6,827 | 18,905 | 12,878 | 14,980 | -46.99% |
| Lookup | 6,192 | **6,023** | 13,684 | 12,998 | 15,932 | -53.66% |
| Fluid dynamics | **37,319** | 37,319 | 60,925 | 51,589 | 51,104 | -27.66% |
| Q8 dot | **346** | 347 | 842 | 362 | 361 | -4.34% |
| Sobel | **1,779** | 1,779 | 12,225 | 10,928 | 10,713 | -83.72% |
| Block SAD | **358** | 358 | 548 | 821 | 416 | -56.44% |
| NGINX hash | 5,519 | **5,496** | 12,634 | 10,926 | 11,843 | -49.69% |
| NGINX escape | 3,175 | **3,174** | 13,223 | 14,583 | 15,508 | -78.24% |

## Retired instructions

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **67,663** | 67,665 | 92,643 | 145,891 | 147,952 | -53.62% |
| Histogram | 69,548 | **69,548** | 82,176 | 82,091 | 90,290 | -15.28% |
| FIR | 25,086 | **25,085** | 249,041 | 37,817 | 232,686 | -33.67% |
| Heapsort | 150,597 | **150,592** | 175,876 | 169,188 | 206,619 | -10.99% |
| Gzip | 778,429 | **778,415** | 1,498,055 | 1,768,870 | 1,661,924 | -55.99% |
| Alpha blend | 6,113 | **6,113** | 67,649 | 18,997 | 67,647 | -67.82% |
| JSON scan | **51,723** | 51,724 | 180,928 | 247,361 | 212,055 | -79.09% |
| Varints | **37,211** | 37,211 | 102,622 | 103,718 | 107,922 | -64.12% |
| Lookup | **41,618** | 41,735 | 67,028 | 64,813 | 73,720 | -35.61% |
| Fluid dynamics | 202,524 | **202,522** | 415,296 | 341,207 | 337,064 | -40.65% |
| Q8 dot | **1,290** | 1,290 | 6,165 | 2,831 | 2,835 | -54.43% |
| Sobel | **10,512** | 10,512 | 112,103 | 100,775 | 92,686 | -89.57% |
| Block SAD | **1,583** | 1,583 | 3,410 | 4,113 | 2,004 | -61.51% |
| NGINX hash | 42,670 | **42,668** | 68,080 | 73,524 | 77,621 | -41.97% |
| NGINX escape | 17,670 | **17,670** | 107,165 | 98,963 | 131,446 | -82.15% |

## Timing dispersion and batch retention

| Workload | Default | Locked | FTLC | Clang | GCC | Accepted range |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 1.24% | 0.97% | 1.32% | 1.12% | 1.28% | 54.3–55.9% |
| Histogram | 0.51% | 0.42% | 0.44% | 0.57% | 0.56% | 49.7–50.9% |
| FIR | 0.44% | 0.28% | 0.23% | 0.36% | 0.27% | 50.7–53.5% |
| Heapsort | 0.98% | 0.66% | 0.93% | 0.70% | 0.62% | 50.6–53.5% |
| Gzip | 0.46% | 0.55% | 0.41% | 0.61% | 0.56% | 52.4–54.6% |
| Alpha blend | 1.26% | 1.07% | 0.89% | 0.93% | 0.86% | 53.2–56.8% |
| JSON scan | 1.55% | 1.82% | 2.29% | 2.07% | 2.41% | 52.1–54.9% |
| Varints | 0.81% | 1.31% | 0.58% | 0.79% | 0.95% | 60.1–63.4% |
| Lookup | 0.71% | 0.54% | 0.48% | 0.65% | 0.36% | 57.0–59.2% |
| Fluid dynamics | 0.69% | 0.60% | 0.51% | 0.59% | 0.58% | 58.9–61.2% |
| Q8 dot | 0.42% | 0.28% | 0.36% | 0.36% | 0.49% | 62.5–64.4% |
| Sobel | 0.23% | 0.30% | 0.56% | 0.36% | 0.39% | 63.1–65.7% |
| Block SAD | 0.59% | 0.49% | 0.64% | 0.49% | 0.64% | 62.4–63.8% |
| NGINX hash | 0.45% | 0.54% | 0.38% | 0.37% | 0.46% | 64.7–65.9% |
| NGINX escape | 0.48% | 0.50% | 0.57% | 0.48% | 0.65% | 64.6–65.6% |

Dispersion is median absolute deviation divided by median CPU time. The range shows the smallest and largest fraction of batches accepted across the five workers. Every timed sample includes at least two accepted CPU seconds.

## Same-session locked controls

| Workload | Previous µs | New µs | Time change | Cycle change | Previous instructions | New instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|---:|
| fluid | 12.2925 ± 1.14% | 11.2359 ± 1.14% | -8.60% | -8.60% | 310,001 | 202,514 | -34.67% |
| encode | 110,764.0771 ± 1.20% | 106,260.8646 ± 1.99% | -4.07% | -3.44% | 817,673,035 | 816,021,379 | -0.20% |
| decode | 16,470.9192 ± 1.65% | 12,606.4991 ± 1.62% | -23.46% | -23.46% | 70,846,622 | 85,136,949 | +20.17% |

Fluid ran separately with two locked workers. LZMA measurements below include both locked workers, default FTFTLC and the three peers. The ± values give relative median absolute deviations.

![LZMA CPU time](lzma.svg)

## 7-Zip LZMA encode

| Compiler | CPU ms | Wall ms | MiB/CPU s | Cycles | Instructions | MAD | P-core instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Previous locked | 110.764 | 115.721 | 9.59 | 352,915,111 | 817,673,035 | 1.20% | 97.76% |
| FTFTLC default | 106.531 | 110.564 | 9.97 | 338,507,390 | 816,156,993 | 2.44% | 97.67% |
| FTFTLC locked | 106.261 | 110.938 | 10.00 | 340,765,173 | 816,021,379 | 1.99% | 98.10% |
| FTLC 0.6.2 | 111.105 | 117.678 | 9.56 | 352,171,492 | 817,290,834 | 2.55% | 97.40% |
| Apple Clang | 109.418 | 113.186 | 9.71 | 350,833,285 | 828,123,412 | 1.64% | 98.19% |
| GCC | 108.813 | 113.390 | 9.76 | 348,300,187 | 864,854,558 | 2.22% | 97.85% |

## 7-Zip LZMA decode

| Compiler | CPU ms | Wall ms | MiB/CPU s | Cycles | Instructions | MAD | P-core instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Previous locked | 16.471 | 16.606 | 64.51 | 57,252,582 | 70,846,622 | 1.65% | 99.44% |
| FTFTLC default | 12.598 | 12.701 | 84.34 | 43,775,993 | 85,142,128 | 2.04% | 99.38% |
| FTFTLC locked | 12.606 | 12.644 | 84.28 | 43,819,423 | 85,136,949 | 1.62% | 99.60% |
| FTLC 0.6.2 | 16.549 | 16.711 | 64.20 | 57,511,739 | 70,961,281 | 2.08% | 99.37% |
| Apple Clang | 13.285 | 13.393 | 79.98 | 46,273,759 | 82,893,935 | 1.80% | 99.51% |
| GCC | 16.653 | 16.763 | 63.80 | 57,943,597 | 71,807,122 | 2.22% | 99.27% |

Throughput uses uncompressed bytes for both operations. The SDK runs retain all core placements. Neither operation enters the suite averages.
