# Results by workload

Each number covers one full task. Lower is better. Compare compilers within a row. [Methods and inputs](../README.md) · [CSV](suite.csv) · [Native samples](sustained.json)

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

### Elapsed time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Gzip round trip | 53.323 (52.220–53.717) | 145.683 (145.062–146.938) | 128.337 (127.141–129.057) | 116.885 (115.681–117.685) |
| Decimal parsing | 4.315 (4.288–4.374) | 4.293 (4.281–4.316) | 5.524 (5.512–5.537) | 5.965 (5.963–5.973) |
| Byte histogram | 2.510 (2.508–2.514) | 2.985 (2.983–2.991) | 2.773 (2.764–2.781) | 2.861 (2.837–2.890) |
| 16-tap FIR filter | 1.366 (1.359–1.381) | 8.581 (8.576–8.623) | 1.636 (1.634–1.639) | 7.035 (7.005–7.050) |
| Heapsort | 9.936 (9.828–10.125) | 9.446 (9.406–9.550) | 11.383 (11.301–11.397) | 11.424 (11.321–11.770) |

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
| ESP32 · Xtensa LX6 | 854,458 | 2,657,303 | 2,579,303 | 2,253,962 |
| ESP32-S3 · Xtensa LX7 | 854,458 | 2,657,303 | 2,579,303 | 2,231,382 |
| ESP32-C3 · RV32IMC | 855,376 | 2,290,942 | 2,296,095 | 2,160,090 |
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
| ESP32-C3 · RV32IMC | 112,625 | 167,910 | 165,864 | 174,055 |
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
| ESP32 · Xtensa LX6 | 127,309 | 124,058 | 115,722 | 90,639 |
| ESP32-S3 · Xtensa LX7 | 127,309 | 124,058 | 115,722 | 90,639 |
| ESP32-C3 · RV32IMC | 119,078 | 119,628 | 111,367 | 111,367 |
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
| ESP32 · Xtensa LX6 | 440,680 | 440,680 | 318,247 | 285,614 |
| ESP32-S3 · Xtensa LX7 | 440,680 | 440,680 | 318,247 | 285,614 |
| ESP32-C3 · RV32IMC | 301,950 | 301,950 | 285,629 | 281,539 |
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
| ESP32 · Xtensa LX6 | 184,465 | 184,465 | 171,819 | 169,641 |
| ESP32-S3 · Xtensa LX7 | 184,465 | 184,465 | 171,819 | 169,641 |
| ESP32-C3 · RV32IMC | 219,587 | 219,587 | 193,096 | 193,135 |
| Nordic nRF51 · Cortex-M0 | 226,764 | 226,764 | 204,522 | 238,797 |
| Nordic nRF52 · Cortex-M4 | 185,290 | 185,290 | 183,942 | 199,333 |
| nRF5340 application / nRF54L15 · M33 DSP | 185,290 | 185,290 | 183,942 | 199,333 |
| nRF5340 network · M33 no DSP | 185,290 | 185,290 | 183,942 | 199,333 |
