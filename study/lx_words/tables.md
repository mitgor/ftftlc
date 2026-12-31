# Xtensa results by processor

[Interpretation and assembly](README.md) · [Raw counters](results.csv) · [Previous FTFTLC](previous.csv)

All builds use `-O3`. Each number covers one full task. The first five rows have a previous-build measurement. The last four are new tests. The cycle estimates use the same trace model for every compiler on a given core. The byte counts cover individual function bodies except for gzip, which includes the entire linked codec and its tables.

## ESP32 · LX6

### Executed instructions

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | **193,824** | 440,680 | 440,680 | 318,247 | 285,614 |
| Histogram | **86,317** | 127,309 | 124,058 | 115,722 | 90,639 |
| Decimal | **90,513** | 90,513 | 156,858 | 158,910 | 151,943 |
| Heapsort | **163,032** | 184,465 | 184,465 | 171,819 | 169,641 |
| Gzip | **853,946** | 854,458 | 2,657,303 | 2,579,303 | 2,253,962 |
| Compositing | 108,560 | — | 108,560 | 104,470 | **88,079** |
| JSON structure | 241,224 | — | 328,390 | 268,761 | **211,028** |
| Varints | 135,785 | — | 135,787 | 131,600 | **130,762** |
| Lookup | 62,910 | — | 62,911 | 67,941 | **60,379** |

### Estimated cycles

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | **196,893** | 701,802 | 701,802 | 461,047 | 297,856 |
| Histogram | **86,329** | 180,560 | 177,708 | 169,735 | 98,834 |
| Decimal | **151,942** | 151,942 | 200,268 | 205,197 | 220,337 |
| Heapsort | **237,517** | 280,403 | 280,403 | 260,803 | 252,451 |
| Gzip | **1,194,857** | 1,195,369 | 3,676,688 | 3,645,328 | 2,815,176 |
| Compositing | 135,189 | — | 135,191 | 139,292 | **94,225** |
| JSON structure | 352,654 | — | 477,244 | 364,784 | **351,149** |
| Varints | 174,056 | — | 170,987 | **159,545** | 174,349 |
| Lookup | 105,956 | — | 105,957 | 113,107 | **87,848** |

### Linked bytes

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | 271 | 350 | 350 | 200 | **192** |
| Histogram | 108 | 122 | 277 | 101 | **97** |
| Decimal | **62** | 62 | 88 | 97 | 73 |
| Heapsort | 199 | 205 | 205 | 157 | **155** |
| Gzip | 7,267 | 7,259 | 7,022 | 4,281 | **3,823** |
| Compositing | 182 | — | 182 | 186 | **152** |
| JSON structure | **145** | — | 178 | 159 | 208 |
| Varints | 91 | — | 98 | 106 | **82** |
| Lookup | 84 | — | 87 | 93 | **73** |

## ESP32-S3 · LX7

### Executed instructions

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | **193,824** | 440,680 | 440,680 | 318,247 | 285,614 |
| Histogram | **86,317** | 127,309 | 124,058 | 115,722 | 90,639 |
| Decimal | **90,513** | 90,513 | 156,858 | 158,910 | 151,943 |
| Heapsort | **163,032** | 184,465 | 184,465 | 171,819 | 169,641 |
| Gzip | **853,946** | 854,458 | 2,657,303 | 2,579,303 | 2,231,382 |
| Compositing | 108,560 | — | 108,560 | 104,470 | **88,079** |
| JSON structure | 241,224 | — | 328,390 | 268,761 | **211,028** |
| Varints | 135,785 | — | 135,787 | 131,600 | **130,762** |
| Lookup | 62,910 | — | 62,911 | 67,941 | **60,379** |

### Estimated cycles

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | **195,870** | 575,321 | 575,321 | 391,687 | 293,775 |
| Histogram | **86,325** | 155,983 | 152,999 | 144,904 | 94,737 |
| Decimal | **127,780** | 127,780 | 187,163 | 192,089 | 198,222 |
| Heapsort | **211,965** | 246,228 | 246,228 | 226,116 | 221,976 |
| Gzip | **1,072,396** | 1,072,908 | 3,297,026 | 3,233,748 | 2,595,647 |
| Compositing | 122,899 | — | 122,900 | 122,905 | **92,176** |
| JSON structure | 319,469 | — | 428,505 | 331,727 | **305,402** |
| Varints | 163,720 | — | 160,651 | **149,206** | 159,820 |
| Lookup | 88,566 | — | 88,567 | 95,716 | **78,009** |

### Linked bytes

| Workload | FTFTLC | Previous | FTLC + exporter | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| FIR | 271 | 350 | 350 | 200 | **192** |
| Histogram | 108 | 122 | 277 | 101 | **97** |
| Decimal | **62** | 62 | 88 | 97 | 73 |
| Heapsort | 199 | 205 | 205 | 157 | **155** |
| Gzip | 7,267 | 7,259 | 7,022 | 4,281 | **3,789** |
| Compositing | 182 | — | 182 | 186 | **152** |
| JSON structure | **145** | — | 178 | 159 | 208 |
| Varints | 91 | — | 98 | 106 | **82** |
| Lookup | 84 | — | 87 | 93 | **73** |
