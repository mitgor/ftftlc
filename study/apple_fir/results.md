# Apple M4 Max native results

[Method and assembly](README.md) · [CSV](apple.csv) · [Timing and counters](apple.json) · [Controls](control.json)

FTFTLC used plain `-O3` (default) and `-O3 -lockcputype` (locked). FTLC 0.6.2, Apple Clang 21.0.0 and GCC 16.2.0 used `-O3 -mcpu=native`. Ratios are geometric means of the comparison result divided by the locked result per workload. Wins count locked medians lower than all three other compilers.

| Metric | vs default | vs FTLC | vs Clang | vs GCC | Wins |
|---|---:|---:|---:|---:|---:|
| Process CPU time (µs) | 1.000× | 2.729× | 2.125× | 2.509× | 15/15 |
| Retired instructions per call | 1.000× | 2.904× | 2.349× | 2.845× | 15/15 |
| CPU cycles per call | 1.002× | 2.724× | 2.123× | 2.506× | 15/15 |

![Native Windows comparison](comparison.svg)

## Process CPU time (µs)

Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.1827 | **2.1808** | 4.6845 | 5.6583 | 6.1493 | -61.46% |
| Histogram | **2.7636** | 2.7674 | 3.3049 | 3.0713 | 3.1580 | -9.90% |
| FIR | **1.2830** | 1.2939 | 9.7437 | 1.8593 | 7.7418 | -30.41% |
| Heapsort | **8.6575** | 8.6813 | 9.7560 | 11.2030 | 11.4885 | -22.51% |
| Gzip | 53.6847 | **53.6459** | 144.9420 | 129.6417 | 119.4249 | -58.62% |
| Alpha blend | **0.3726** | 0.3728 | 2.7455 | 0.9813 | 2.8875 | -62.01% |
| JSON scan | 3.1714 | **3.1566** | 11.1347 | 10.8090 | 12.9814 | -70.80% |
| Varints | 1.8014 | **1.7951** | 4.9129 | 3.4209 | 3.8831 | -47.52% |
| Lookup | 1.6541 | **1.6142** | 3.6547 | 3.4824 | 4.2634 | -53.65% |
| Fluid dynamics | **11.5570** | 11.5582 | 17.0985 | 14.5613 | 14.3923 | -20.62% |
| Q8 dot | **0.1056** | 0.1061 | 0.2582 | 0.1123 | 0.1109 | -5.53% |
| Sobel | **0.5628** | 0.5705 | 3.9679 | 3.4788 | 3.4158 | -83.60% |
| Block SAD | 0.1162 | **0.1162** | 0.1779 | 0.2668 | 0.1342 | -56.46% |
| NGINX hash | **1.8599** | 1.8667 | 4.3039 | 3.7213 | 4.0345 | -49.84% |
| NGINX escape | 1.1888 | **1.1873** | 4.9386 | 5.4424 | 5.7983 | -78.18% |

## Retired instructions per call

Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **67,641** | 67,642 | 92,602 | 145,834 | 147,886 | -53.62% |
| Histogram | **69,521** | 69,521 | 82,142 | 82,059 | 90,256 | -15.28% |
| FIR | 25,075 | **25,075** | 248,948 | 37,799 | 232,618 | -33.66% |
| Heapsort | **150,513** | 150,514 | 175,776 | 169,070 | 206,486 | -10.98% |
| Gzip | **777,855** | 777,867 | 1,496,591 | 1,767,558 | 1,660,644 | -55.99% |
| Alpha blend | 6,110 | **6,110** | 67,623 | 18,988 | 67,617 | -67.82% |
| JSON scan | 51,692 | **51,692** | 180,820 | 247,256 | 211,941 | -79.09% |
| Varints | 37,193 | **37,193** | 102,575 | 103,684 | 107,881 | -64.13% |
| Lookup | **41,601** | 41,717 | 66,992 | 64,776 | 73,675 | -35.60% |
| Fluid dynamics | 309,904 | **309,903** | 415,152 | 341,071 | 336,924 | -9.14% |
| Q8 dot | 1,289 | **1,289** | 6,163 | 2,831 | 2,835 | -54.44% |
| Sobel | 10,509 | **10,509** | 112,080 | 100,752 | 92,664 | -89.57% |
| Block SAD | **1,583** | 1,583 | 3,409 | 4,112 | 2,004 | -61.51% |
| NGINX hash | 42,662 | **42,661** | 68,065 | 73,507 | 77,604 | -41.96% |
| NGINX escape | 17,667 | **17,667** | 107,151 | 98,949 | 131,436 | -82.15% |

## CPU cycles per call

Bold marks the minimum before rounding. The last column compares locked FTFTLC with native Clang.

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | vs Clang |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 8,560 | **8,551** | 18,394 | 22,231 | 24,155 | -61.53% |
| Histogram | 10,052 | **10,052** | 12,054 | 11,114 | 11,380 | -9.55% |
| FIR | **4,718** | 4,721 | 34,832 | 6,793 | 28,057 | -30.50% |
| Heapsort | **33,994** | 34,012 | 38,275 | 43,972 | 45,090 | -22.65% |
| Gzip | 211,653 | **211,617** | 571,636 | 511,572 | 471,000 | -58.63% |
| Alpha blend | **1,422** | 1,422 | 10,355 | 3,743 | 10,953 | -62.01% |
| JSON scan | 12,482 | **12,422** | 43,861 | 42,592 | 51,131 | -70.83% |
| Varints | 6,904 | **6,859** | 18,797 | 12,904 | 14,776 | -46.84% |
| Lookup | 6,136 | **5,976** | 13,626 | 12,999 | 15,877 | -54.03% |
| Fluid dynamics | **40,637** | 40,648 | 60,706 | 51,356 | 50,892 | -20.85% |
| Q8 dot | **345** | 345 | 839 | 361 | 360 | -4.50% |
| Sobel | 1,775 | **1,775** | 12,056 | 10,738 | 10,544 | -83.47% |
| Block SAD | **357** | 357 | 546 | 820 | 413 | -56.49% |
| NGINX hash | **5,453** | 5,464 | 12,635 | 10,934 | 11,840 | -50.02% |
| NGINX escape | 3,170 | **3,169** | 13,179 | 14,482 | 15,445 | -78.12% |

## Batch retention

Across the 75 workload and build combinations, 82.74% to 99.83% of timed batches met the 99% performance-core instruction threshold. Each sample accumulated at least two accepted CPU seconds.

## Executable sizes in bytes

| Worker | Previous locked | Default | Locked | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|---:|---:|
| native | 249,072 | 166,512 | 265,584 | 83,952 | 51,624 | 51,504 |
| c | 83,952 | 83,952 | 83,952 | 67,440 | 50,504 | 50,480 |
| cpp | 67,440 | 67,440 | 67,440 | 67,440 | 50,424 | 50,416 |

## Same-session controls

CPU time in µs per call with median absolute deviation as a percentage of the median. The original cases ran two locked builds together. The reordered inputs ran four builds together. Negative changes mean less time than the previous locked build. The asymmetric FIR case also ran two locked builds.

| Input | Previous | Locked | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|
| fir | 1.7074 (5.55%) | 1.4816 (5.53%) | — | — | -13.22% |
| varints | 3.9486 (5.15%) | 2.4431 (5.98%) | — | — | -38.13% |
| varints-shuffled | 7.4474 (1.69%) | 5.0593 (1.72%) | 7.4238 (1.95%) | 7.7055 (2.03%) | -32.07% |
| varints-grouped | 4.2154 (2.05%) | 3.0206 (1.70%) | 4.9866 (1.30%) | 5.7049 (1.84%) | -28.34% |
| fir-asymmetric | 2.2882 (1.72%) | 2.2947 (1.46%) | — | — | +0.29% |

### Locked FTFTLC counters in the control runs

| Input | Previous cycles | New cycles | Change | Previous instructions | New instructions | Change |
|---|---:|---:|---:|---:|---:|---:|
| fir | 5,416 | 4,700 | -13.22% | 26,838 | 25,077 | -6.56% |
| varints | 11,129 | 6,861 | -38.35% | 54,446 | 37,200 | -31.67% |
| varints-shuffled | 19,744 | 13,437 | -31.94% | 54,475 | 37,224 | -31.67% |
| varints-grouped | 10,479 | 7,492 | -28.51% | 54,459 | 37,212 | -31.67% |
| fir-asymmetric | 5,440 | 5,463 | +0.41% | 26,851 | 26,875 | +0.09% |
