# Results by workload

Each number covers one full task. Lower is better. Compare compilers within a row. [Methods and inputs](../README.md) · [CSV](suite.csv) · [Core samples](../../results/sustained.json) · [Extension samples](sustained.json) · [Server repeats](rotating.json)

Server timings use the rotating runs on a busy host. See [CPU and elapsed time by schedule](timings.csv).

## Physical timings

Apple M4 Max · ARM64 at `-O3`. Each cell gives the median and the middle 50% of ten observations in microseconds. The three-second warm-up is excluded.

### CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Gzip round trip | 53.308 (52.205–53.692) | 145.628 (145.011–146.733) | 128.285 (127.034–128.924) | 116.848 (115.645–117.650) |
| Decimal parsing | 4.313 (4.287–4.363) | 4.292 (4.280–4.315) | 5.520 (5.510–5.528) | 5.963 (5.962–5.971) |
| Byte histogram | 2.509 (2.507–2.513) | 2.984 (2.983–2.990) | 2.771 (2.764–2.779) | 2.852 (2.834–2.878) |
| 16-tap FIR filter | 1.360 (1.357–1.371) | 8.578 (8.573–8.615) | 1.635 (1.634–1.638) | 7.027 (6.994–7.038) |
| Heapsort | 9.837 (9.822–9.907) | 9.443 (9.403–9.546) | 11.379 (11.296–11.392) | 11.362 (11.282–11.698) |
| Alpha compositing | 2.769 (2.759–2.772) | 2.760 (2.754–2.764) | 0.945 (0.940–0.950) | 2.736 (2.703–2.743) |
| JSON structure | 11.259 (11.193–11.293) | 10.956 (10.944–11.058) | 10.549 (10.423–10.874) | 13.183 (13.150–13.222) |
| Varint decoding | 6.355 (6.244–6.430) | 6.266 (6.224–6.365) | 4.371 (4.273–4.442) | 4.840 (4.834–4.924) |
| Key-value lookup | 4.168 (3.707–4.487) | 4.233 (3.620–4.497) | 4.244 (3.524–4.301) | 5.178 (4.122–5.283) |

### Elapsed time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Gzip round trip | 53.323 (52.220–53.717) | 145.683 (145.062–146.938) | 128.337 (127.141–129.057) | 116.885 (115.681–117.685) |
| Decimal parsing | 4.315 (4.288–4.374) | 4.293 (4.281–4.316) | 5.524 (5.512–5.537) | 5.965 (5.963–5.973) |
| Byte histogram | 2.510 (2.508–2.514) | 2.985 (2.983–2.991) | 2.773 (2.764–2.781) | 2.861 (2.837–2.890) |
| 16-tap FIR filter | 1.366 (1.359–1.381) | 8.581 (8.576–8.623) | 1.636 (1.634–1.639) | 7.035 (7.005–7.050) |
| Heapsort | 9.936 (9.828–10.125) | 9.446 (9.406–9.550) | 11.383 (11.301–11.397) | 11.424 (11.321–11.770) |
| Alpha compositing | 2.776 (2.764–2.784) | 2.766 (2.758–2.773) | 0.948 (0.942–0.963) | 2.741 (2.707–2.774) |
| JSON structure | 11.312 (11.217–11.411) | 10.960 (10.950–11.073) | 10.649 (10.452–10.885) | 13.211 (13.193–13.254) |
| Varint decoding | 10.151 (8.725–11.694) | 9.366 (7.925–11.315) | 6.107 (5.782–7.091) | 7.234 (6.313–8.134) |
| Key-value lookup | 6.698 (3.841–8.389) | 7.676 (3.680–8.550) | 6.607 (3.691–7.786) | 8.956 (4.144–9.615) |

## Instructions per task

Apple Silicon uses median retired instructions. Other targets use dynamic guest instruction counts. FTLC¹ means the original FTLC release on Apple Silicon and the shared exporter baseline on the other targets. The gzip entry uses the sustained worker on Apple and the four guest round trips on other platforms.

### Gzip round trip

4 × 4 KiB, encode + decode

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 686,159 | 1,541,379 | 1,767,073 | 1,660,172 |
| Intel 80386 | 853,771 | 2,664,073 | 2,825,818 | 2,558,275 |
| Intel 80486 | 853,771 | 2,664,073 | 2,825,818 | 2,592,474 |
| Intel Pentium P5 | 853,771 | 2,664,073 | 2,825,818 | 2,549,294 |
| ESP32 · Xtensa LX6 | 853,946 | 2,657,303 | 2,579,303 | 2,253,962 |
| ESP32-S3 · Xtensa LX7 | 853,946 | 2,657,303 | 2,579,303 | 2,231,382 |
| ESP32-C3 · RV32IMC | 855,220 | 2,290,942 | 2,296,095 | 2,160,090 |
| Nordic nRF51 · Cortex-M0 | 1,218,143 | 3,000,864 | 2,726,155 | 2,783,830 |
| Nordic nRF52 · Cortex-M4 | 878,740 | 2,049,103 | 1,552,542 | 1,871,117 |
| nRF5340 application / nRF54L15 · M33 DSP | 878,740 | 2,044,873 | 1,552,542 | 1,870,406 |
| nRF5340 network · M33 no DSP | 878,740 | 2,020,084 | 1,558,528 | 1,876,392 |

### Decimal parsing

2,048 unsigned integers

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 92,584 | 92,584 | 145,816 | 147,861 |
| Intel 80386 | 90,521 | 190,447 | 190,035 | 178,980 |
| Intel 80486 | 90,521 | 190,447 | 190,035 | 190,038 |
| Intel Pentium P5 | 90,521 | 190,447 | 190,035 | 181,029 |
| ESP32 · Xtensa LX6 | 90,513 | 156,858 | 158,910 | 151,943 |
| ESP32-S3 · Xtensa LX7 | 90,513 | 156,858 | 158,910 | 151,943 |
| ESP32-C3 · RV32IMC | 94,608 | 167,910 | 165,864 | 174,055 |
| Nordic nRF51 · Cortex-M0 | 112,629 | 178,971 | 93,815 | 214,202 |
| Nordic nRF52 · Cortex-M4 | 101,567 | 156,852 | 81,926 | 154,807 |
| nRF5340 application / nRF54L15 · M33 DSP | 101,567 | 156,852 | 81,926 | 154,807 |
| nRF5340 network · M33 no DSP | 101,567 | 156,852 | 81,926 | 154,807 |

### Byte histogram

16 KiB, 256 bins

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 69,491 | 82,130 | 82,052 | 90,253 |
| Intel 80386 | 69,653 | 58,019 | 58,152 | 58,006 |
| Intel 80486 | 69,653 | 58,019 | 58,152 | 62,123 |
| Intel Pentium P5 | 69,653 | 58,019 | 58,152 | 70,299 |
| ESP32 · Xtensa LX6 | 86,317 | 124,058 | 115,722 | 90,639 |
| ESP32-S3 · Xtensa LX7 | 86,317 | 124,058 | 115,722 | 90,639 |
| ESP32-C3 · RV32IMC | 106,790 | 119,628 | 111,367 | 111,367 |
| Nordic nRF51 · Cortex-M0 | 122,997 | 123,931 | 94,535 | 106,918 |
| Nordic nRF52 · Cortex-M4 | 86,127 | 86,862 | 72,926 | 78,346 |
| nRF5340 application / nRF54L15 · M33 DSP | 86,127 | 86,862 | 72,926 | 78,346 |
| nRF5340 network · M33 no DSP | 86,127 | 86,862 | 72,926 | 78,346 |

### 16-tap FIR filter

4,080 output samples

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 26,832 | 248,913 | 37,796 | 232,594 |
| Intel 80386 | 293,807 | 293,815 | 248,907 | 216,263 |
| Intel 80486 | 293,807 | 293,815 | 248,907 | 216,268 |
| Intel Pentium P5 | 293,807 | 293,815 | 248,907 | 220,348 |
| ESP32 · Xtensa LX6 | 193,824 | 440,680 | 318,247 | 285,614 |
| ESP32-S3 · Xtensa LX7 | 193,824 | 440,680 | 318,247 | 285,614 |
| ESP32-C3 · RV32IMC | 195,868 | 301,950 | 285,629 | 281,539 |
| Nordic nRF51 · Cortex-M0 | 493,736 | 493,736 | 287,667 | 281,528 |
| Nordic nRF52 · Cortex-M4 | 281,557 | 281,557 | 214,216 | 216,247 |
| nRF5340 application / nRF54L15 · M33 DSP | 281,557 | 281,557 | 214,216 | 212,167 |
| nRF5340 network · M33 no DSP | 281,557 | 281,557 | 214,216 | 212,167 |

### Heapsort

1,024 signed keys

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 175,944 | 175,932 | 169,035 | 206,461 |
| Intel 80386 | 170,166 | 177,839 | 212,933 | 228,992 |
| Intel 80486 | 170,166 | 177,839 | 212,933 | 229,001 |
| Intel Pentium P5 | 170,166 | 177,839 | 212,933 | 229,508 |
| ESP32 · Xtensa LX6 | 163,032 | 184,465 | 171,819 | 169,641 |
| ESP32-S3 · Xtensa LX7 | 163,032 | 184,465 | 171,819 | 169,641 |
| ESP32-C3 · RV32IMC | 172,299 | 219,587 | 193,096 | 193,135 |
| Nordic nRF51 · Cortex-M0 | 226,764 | 226,764 | 204,522 | 238,797 |
| Nordic nRF52 · Cortex-M4 | 185,290 | 185,290 | 183,942 | 199,333 |
| nRF5340 application / nRF54L15 · M33 DSP | 185,290 | 185,290 | 183,942 | 199,333 |
| nRF5340 network · M33 no DSP | 185,290 | 185,290 | 183,942 | 199,333 |

### Alpha compositing

2,048 RGBA pixels

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 67,616 | 67,618 | 18,991 | 67,612 |
| Intel 80386 | 126,991 | 108,570 | 110,627 | 106,519 |
| Intel 80486 | 126,991 | 108,570 | 110,627 | 106,525 |
| Intel Pentium P5 | 126,991 | 108,570 | 110,627 | 106,517 |
| ESP32 · Xtensa LX6 | 108,560 | 108,560 | 104,470 | 88,079 |
| ESP32-S3 · Xtensa LX7 | 108,560 | 108,560 | 104,470 | 88,079 |
| ESP32-C3 · RV32IMC | 98,310 | 98,310 | 88,073 | 90,119 |
| Nordic nRF51 · Cortex-M0 | 118,796 | 118,796 | 107,559 | 110,619 |
| Nordic nRF52 · Cortex-M4 | 65,544 | 65,544 | 67,101 | 61,449 |
| nRF5340 application / nRF54L15 · M33 DSP | 65,544 | 65,544 | 67,101 | 61,449 |
| nRF5340 network · M33 no DSP | 65,544 | 65,544 | 66,592 | 61,449 |

### JSON structure

160 records, 13,474 bytes

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 184,095 | 184,068 | 247,250 | 211,952 |
| Intel 80386 | 217,255 | 314,463 | 334,655 | 267,893 |
| Intel 80486 | 217,255 | 314,463 | 334,655 | 297,730 |
| Intel Pentium P5 | 217,255 | 314,463 | 334,655 | 296,522 |
| ESP32 · Xtensa LX6 | 241,224 | 328,390 | 268,761 | 211,028 |
| ESP32-S3 · Xtensa LX7 | 241,224 | 328,390 | 268,761 | 211,028 |
| ESP32-C3 · RV32IMC | 169,833 | 234,803 | 225,907 | 203,792 |
| Nordic nRF51 · Cortex-M0 | 321,611 | 407,458 | 380,963 | 282,484 |
| Nordic nRF52 · Cortex-M4 | 231,528 | 296,498 | 173,396 | 234,849 |
| nRF5340 application / nRF54L15 · M33 DSP | 231,528 | 296,498 | 173,396 | 234,849 |
| nRF5340 network · M33 no DSP | 231,528 | 296,498 | 173,396 | 234,849 |

### Varint decoding

3,072 unsigned integers

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 102,586 | 102,590 | 103,702 | 107,888 |
| Intel 80386 | 163,729 | 188,305 | 201,173 | 158,708 |
| Intel 80486 | 163,729 | 188,305 | 201,173 | 158,709 |
| Intel Pentium P5 | 163,729 | 188,305 | 201,173 | 167,093 |
| ESP32 · Xtensa LX6 | 135,785 | 135,787 | 131,600 | 130,762 |
| ESP32-S3 · Xtensa LX7 | 135,785 | 135,787 | 131,600 | 130,762 |
| ESP32-C3 · RV32IMC | 120,134 | 120,134 | 117,065 | 126,568 |
| Nordic nRF51 · Cortex-M0 | 138,860 | 138,860 | 81,245 | 167,934 |
| Nordic nRF52 · Cortex-M4 | 121,256 | 121,256 | 67,831 | 112,043 |
| nRF5340 application / nRF54L15 · M33 DSP | 121,256 | 121,256 | 67,831 | 112,043 |
| nRF5340 network · M33 no DSP | 121,256 | 121,256 | 67,831 | 112,043 |

### Key-value lookup

2,048 probes, 75% hits

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 66,999 | 66,998 | 64,778 | 73,670 |
| Intel 80386 | 65,847 | 86,275 | 74,192 | 96,690 |
| Intel 80486 | 65,847 | 86,275 | 74,192 | 96,695 |
| Intel Pentium P5 | 65,847 | 86,275 | 74,192 | 70,071 |
| ESP32 · Xtensa LX6 | 62,910 | 62,911 | 67,941 | 60,379 |
| ESP32-S3 · Xtensa LX7 | 62,910 | 62,911 | 67,941 | 60,379 |
| ESP32-C3 · RV32IMC | 72,034 | 72,034 | 69,986 | 66,052 |
| Nordic nRF51 · Cortex-M0 | 84,668 | 84,668 | 90,041 | 103,765 |
| Nordic nRF52 · Cortex-M4 | 67,229 | 67,229 | 72,375 | 64,005 |
| nRF5340 application / nRF54L15 · M33 DSP | 67,229 | 67,229 | 72,375 | 64,005 |
| nRF5340 network · M33 no DSP | 67,229 | 67,229 | 72,375 | 64,005 |
