# Results by workload

Each number covers one full task. Lower is better. Compare compilers within a row. [Methods and inputs](../README.md) · [CSV](suite.csv) · [Native samples](sustained.json)

## Physical timings

Apple M4 Max · ARM64 at `-O3`. Each cell gives the median and the middle 50% of ten observations in microseconds. The three-second warm-up is excluded.

### CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Gzip round trip | 49.906 (49.779–49.997) | 136.268 (135.727–136.982) | 123.218 (123.041–123.481) | 113.510 (113.212–113.904) |
| Decimal parsing | 4.175 (4.144–4.199) | 4.184 (4.167–4.202) | 5.460 (5.453–5.479) | 5.913 (5.906–5.921) |
| Byte histogram | 2.998 (2.989–3.000) | 2.975 (2.970–2.983) | 2.760 (2.756–2.765) | 2.831 (2.829–2.835) |
| 16-tap FIR filter | 8.584 (8.566–8.612) | 8.590 (8.570–8.622) | 1.631 (1.628–1.638) | 7.016 (6.963–7.022) |
| Heapsort | 9.499 (9.484–9.523) | 9.471 (9.445–9.500) | 11.128 (11.098–11.156) | 11.034 (10.979–11.050) |

### Elapsed time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Gzip round trip | 49.928 (49.794–50.017) | 136.314 (135.768–137.053) | 123.257 (123.077–123.553) | 113.549 (113.249–113.955) |
| Decimal parsing | 4.176 (4.145–4.201) | 4.186 (4.168–4.204) | 5.462 (5.456–5.481) | 5.915 (5.908–5.923) |
| Byte histogram | 2.999 (2.990–3.003) | 2.976 (2.971–2.985) | 2.762 (2.757–2.768) | 2.832 (2.830–2.836) |
| 16-tap FIR filter | 8.587 (8.569–8.617) | 8.596 (8.573–8.650) | 1.632 (1.629–1.639) | 7.024 (6.974–7.034) |
| Heapsort | 9.505 (9.488–9.537) | 9.475 (9.448–9.508) | 11.134 (11.101–11.161) | 11.043 (10.983–11.059) |

## Instructions per task

Apple Silicon uses median retired instructions. Other targets use dynamic guest instruction counts. FTLC¹ means the original FTLC release on Apple Silicon and the shared exporter baseline on the other targets. The gzip entry uses the sustained worker on Apple and the four guest round trips on other platforms.

### Gzip round trip

4 × 4 KiB, encode + decode

| Platform | FTFTLC | FTLC¹ | Clang | GCC |
|---|---:|---:|---:|---:|
| Apple M4 Max · ARM64 | 686,159 | 1,541,345 | 1,767,058 | 1,660,179 |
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
| Apple M4 Max · ARM64 | 82,130 | 82,130 | 82,052 | 90,243 |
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
| Apple M4 Max · ARM64 | 248,913 | 248,913 | 37,796 | 232,594 |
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
| Apple M4 Max · ARM64 | 175,936 | 175,935 | 169,035 | 206,446 |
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
