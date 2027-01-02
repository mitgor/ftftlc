# Apple M4 Max native comparison

[Method and assembly](README.md) · [CSV](apple.csv) · [Standard samples](apple.json) · [Controls and 7-Zip](control.json)

All builds used `-O3`. Locked FTFTLC added `-lockcputype`. FTLC 0.6.2, Apple Clang and GCC added `-mcpu=native`. Ratios are geometric means of the comparison median divided by the locked median for each of the 15 workloads. Wins count lower locked medians against all three peers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.002× | 2.796× | 2.184× | 2.581× | 15/15 |
| Cycles | 1.001× | 2.795× | 2.183× | 2.581× | 15/15 |
| Retired instructions | 1.000× | 3.067× | 2.481× | 3.005× | 15/15 |

![CPU time and retired instructions](comparison.svg)

Figures are medians per call. Bold marks the lowest value before rounding. Negative changes indicate lower values for locked FTFTLC.

## Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **2.5816** | 2.5849 | 5.5279 | 6.7281 | 7.2915 | -61.58% |
| Histogram | 3.1397 | **3.1379** | 3.7557 | 3.4675 | 3.5586 | -9.50% |
| FIR | **1.5254** | 1.5269 | 11.1764 | 2.2070 | 9.0822 | -30.81% |
| Heapsort | **10.5937** | 10.6149 | 11.9366 | 13.7463 | 14.0426 | -22.78% |
| Gzip | 61.7303 | **61.4872** | 166.4067 | 149.0941 | 137.8023 | -58.76% |
| Alpha blend | 0.4354 | **0.4353** | 3.1553 | 1.1444 | 3.3531 | -61.96% |
| JSON scan | **3.5022** | 3.5193 | 12.1532 | 12.0583 | 14.3534 | -70.81% |
| Varints | 2.2083 | **2.1913** | 6.0406 | 4.1082 | 4.7995 | -46.66% |
| Lookup | 2.0373 | **1.9723** | 4.4967 | 4.2567 | 5.2262 | -53.67% |
| Fluid dynamics | 8.6507 | **8.6398** | 20.1210 | 17.0275 | 16.8693 | -49.26% |
| Q8 dot | 0.1165 | **0.1164** | 0.2833 | 0.1222 | 0.1218 | -4.76% |
| Sobel | 0.6067 | **0.6035** | 4.1353 | 3.6772 | 3.6034 | -83.59% |
| Block SAD | 0.1193 | **0.1192** | 0.1830 | 0.2735 | 0.1384 | -56.41% |
| NGINX hash | **1.8447** | 1.8644 | 4.2263 | 3.6444 | 3.9564 | -48.84% |
| NGINX escape | 1.0781 | **1.0778** | 4.4374 | 4.9054 | 5.2348 | -78.03% |

## Cycles

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **8,544** | 8,549 | 18,323 | 22,339 | 24,209 | -61.73% |
| Histogram | **10,064** | 10,065 | 12,058 | 11,113 | 11,398 | -9.44% |
| FIR | **4,705** | 4,706 | 34,445 | 6,797 | 27,997 | -30.76% |
| Heapsort | **33,977** | 34,001 | 38,248 | 44,062 | 45,040 | -22.83% |
| Gzip | 213,219 | **212,343** | 574,320 | 514,776 | 475,539 | -58.75% |
| Alpha blend | 1,418 | **1,418** | 10,279 | 3,729 | 10,914 | -61.96% |
| JSON scan | **12,481** | 12,542 | 43,203 | 43,035 | 51,271 | -70.86% |
| Varints | 6,817 | **6,810** | 18,760 | 12,732 | 14,858 | -46.52% |
| Lookup | 6,190 | **5,999** | 13,630 | 12,931 | 15,894 | -53.61% |
| Fluid dynamics | 26,127 | **26,078** | 60,858 | 51,503 | 51,036 | -49.37% |
| Q8 dot | 346 | **346** | 841 | 362 | 361 | -4.42% |
| Sobel | **1,778** | 1,778 | 12,136 | 10,828 | 10,621 | -83.58% |
| Block SAD | **357** | 357 | 548 | 820 | 415 | -56.43% |
| NGINX hash | **5,511** | 5,572 | 12,620 | 10,873 | 11,816 | -48.76% |
| NGINX escape | 3,166 | **3,166** | 13,064 | 14,427 | 15,379 | -78.06% |

## Retired instructions

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 67,655 | **67,655** | 92,626 | 145,866 | 147,919 | -53.62% |
| Histogram | 69,533 | **69,533** | 82,157 | 82,075 | 90,271 | -15.28% |
| FIR | **25,080** | 25,081 | 248,996 | 37,808 | 232,655 | -33.66% |
| Heapsort | 150,553 | **150,553** | 175,823 | 169,117 | 206,544 | -10.98% |
| Gzip | **778,069** | 778,072 | 1,497,167 | 1,768,090 | 1,661,126 | -55.99% |
| Alpha blend | 6,110 | **6,110** | 67,626 | 18,989 | 67,621 | -67.82% |
| JSON scan | **51,696** | 51,696 | 180,833 | 247,271 | 211,961 | -79.09% |
| Varints | 37,206 | **37,206** | 102,608 | 103,708 | 107,908 | -64.12% |
| Lookup | **41,614** | 41,729 | 67,015 | 64,799 | 73,702 | -35.60% |
| Fluid dynamics | 136,278 | **136,278** | 415,249 | 341,156 | 337,009 | -60.05% |
| Q8 dot | **1,290** | 1,290 | 6,164 | 2,831 | 2,835 | -54.44% |
| Sobel | **10,511** | 10,511 | 112,098 | 100,769 | 92,681 | -89.57% |
| Block SAD | **1,583** | 1,583 | 3,409 | 4,112 | 2,004 | -61.51% |
| NGINX hash | **42,662** | 42,663 | 68,067 | 73,508 | 77,605 | -41.96% |
| NGINX escape | 17,665 | **17,665** | 107,140 | 98,939 | 131,423 | -82.15% |

## Timing dispersion and batch retention

| Workload | Default | Locked | FTLC | Clang | GCC | Accepted range |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 0.44% | 0.40% | 0.49% | 0.35% | 0.29% | 64.8–67.8% |
| Histogram | 0.54% | 0.77% | 0.74% | 0.72% | 0.84% | 63.8–67.0% |
| FIR | 0.76% | 0.95% | 1.00% | 0.84% | 0.77% | 61.5–65.4% |
| Heapsort | 1.03% | 0.98% | 0.90% | 1.03% | 0.90% | 67.6–70.5% |
| Gzip | 1.90% | 1.85% | 1.84% | 1.88% | 2.00% | 89.2–91.2% |
| Alpha blend | 0.60% | 0.58% | 0.59% | 0.58% | 0.63% | 99.1–99.3% |
| JSON scan | 1.26% | 1.64% | 2.76% | 2.60% | 1.53% | 97.9–98.5% |
| Varints | 5.90% | 6.49% | 6.14% | 6.55% | 5.76% | 53.1–56.6% |
| Lookup | 0.56% | 0.41% | 0.31% | 0.43% | 0.55% | 61.0–62.2% |
| Fluid dynamics | 0.53% | 0.56% | 0.51% | 0.57% | 0.65% | 63.4–64.4% |
| Q8 dot | 0.72% | 0.60% | 0.46% | 0.54% | 0.52% | 61.3–63.8% |
| Sobel | 0.52% | 0.77% | 0.36% | 0.54% | 0.40% | 57.7–61.9% |
| Block SAD | 0.43% | 0.48% | 0.45% | 0.50% | 0.48% | 62.8–64.0% |
| NGINX hash | 0.58% | 0.25% | 0.34% | 0.36% | 0.40% | 71.0–73.9% |
| NGINX escape | 0.65% | 0.65% | 0.80% | 0.66% | 0.53% | 95.2–96.1% |

Dispersion is median absolute deviation divided by median CPU time. The range shows the smallest and largest fraction of batches accepted across the five workers. Every timed sample includes at least two accepted CPU seconds.

## Same-session locked controls

| Workload | Previous µs | New µs | Time change | Cycle change | Previous instructions | New instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|---:|
| fluid | 9.7839 ± 2.50% | 6.8308 ± 2.51% | -30.18% | -30.12% | 202,421 | 136,238 | -32.70% |
| encode | 88,380.2352 ± 0.71% | 88,580.8168 ± 0.67% | +0.23% | +0.28% | 815,238,213 | 813,588,208 | -0.20% |
| decode | 11,503.5155 ± 0.25% | 11,436.6703 ± 0.28% | -0.58% | -0.57% | 85,098,820 | 80,529,739 | -5.37% |

Fluid ran separately with two locked workers. LZMA measurements below include both locked workers, default FTFTLC and the three peers. The ± values give relative median absolute deviations.

![LZMA CPU time](lzma.svg)

## 7-Zip LZMA encode

| Compiler | CPU ms | Wall ms | MiB/CPU s | Cycles | Instructions | MAD | P-core instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| PR #41 locked | 88.380 | 88.806 | 12.02 | 319,571,251 | 815,238,213 | 0.71% | 99.96% |
| FTFTLC default | 88.508 | 88.683 | 12.00 | 321,481,338 | 813,579,002 | 0.60% | 99.98% |
| FTFTLC locked | 88.581 | 89.018 | 11.99 | 320,466,706 | 813,588,208 | 0.67% | 99.96% |
| FTLC 0.6.2 | 91.715 | 91.847 | 11.58 | 332,184,317 | 816,238,515 | 0.61% | 99.94% |
| Apple Clang | 91.742 | 91.855 | 11.58 | 332,258,613 | 827,605,956 | 0.69% | 99.94% |
| GCC | 91.032 | 91.277 | 11.67 | 329,650,725 | 864,254,605 | 0.51% | 99.96% |

## 7-Zip LZMA decode

| Compiler | CPU ms | Wall ms | MiB/CPU s | Cycles | Instructions | MAD | P-core instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| PR #41 locked | 11.504 | 11.517 | 92.36 | 43,656,582 | 85,098,820 | 0.25% | 99.97% |
| FTFTLC default | 11.443 | 11.455 | 92.85 | 43,419,848 | 80,530,256 | 0.14% | 99.96% |
| FTFTLC locked | 11.437 | 11.450 | 92.90 | 43,406,764 | 80,529,739 | 0.28% | 99.94% |
| FTLC 0.6.2 | 15.118 | 15.139 | 70.28 | 57,372,008 | 70,902,332 | 0.25% | 99.96% |
| Apple Clang | 12.157 | 12.170 | 87.40 | 46,133,680 | 82,849,053 | 0.22% | 99.92% |
| GCC | 15.236 | 15.257 | 69.74 | 57,813,059 | 71,755,173 | 0.31% | 99.94% |

Throughput uses uncompressed bytes for both operations. The SDK runs retain all core placements. Neither operation enters the suite averages.

## Paired 7-Zip check on performance cores

| Operation | Build | CPU ms | MAD | Cycles | Instructions | Accepted batches |
|---|---:|---:|---:|---:|---:|---:|
| encode | PR #41 locked | 76.246 | 0.77% | 291,576,880 | 815,178,607 | 140/141 |
| encode | FTFTLC locked | 75.743 | 0.63% | 290,174,944 | 813,515,194 | 140/141 |
| decode | PR #41 locked | 11.052 | 0.19% | 43,265,958 | 85,097,237 | 910/915 |
| decode | FTFTLC locked | 10.990 | 0.13% | 43,044,991 | 80,528,494 | 915/918 |

This [additional run](paired.json) uses the same SDK binaries and inputs. Only the two locked workers ran together. Each accepted batch retired at least 99% of instructions on performance cores.
