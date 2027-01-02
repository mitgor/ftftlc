# Windows x64 results

[Assembly and method](README.md) · [CSV](windows.csv) · [Raw timings](run.json) · [Instruction traces](trace.json) · [Release control](control.json)

All 15 tasks used unchanged sources at `-O3` on a Ryzen 9 9950X3D. A speedup is the rival median divided by FTFTLC's median, combined across tasks with a geometric mean.

| Metric | FTFTLC wins | vs FTLC 0.6.2 | vs Clang | vs GCC | vs fastest rival per task |
|---|---:|---:|---:|---:|---:|
| CPU time | 15/15 | 3.67× | 3.80× | 3.65× | 2.89× |
| Instructions | 15/15 | 4.09× | 4.39× | 4.48× | 3.60× |

![CPU time and instruction counts](comparison.svg)

## Changes from 0.5.0

CPU medians below come from a separate two-worker comparison on the same fixtures. Instruction estimates use [0.5.0 traces](../../release05/raw/trace.json) and fresh [traces](trace.json) of those binaries. Negative changes indicate a reduction.

| Task | 0.5.0 µs | Current µs | CPU change | 0.5.0 instructions | Current instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|
| Heapsort | 4.69908 | 3.92058 | -16.57% | 158,115 | 143,590 | -9.19% |
| Block SAD | 0.04700 | 0.02408 | -48.76% | 838 | 489 | -41.70% |

## Additional heap inputs

These separate four-worker trials include the release control, Clang and GCC. They use the existing [heap sensitivity inputs](../../cycles/sensitivity.py). The CPU change is relative to 0.5.0. These inputs are excluded from the standard benchmarks.

| Elements | 0.5.0 µs | FTFTLC µs | CPU change | Clang µs | GCC µs |
|---:|---:|---:|---:|---:|---:|
| 1,024 | 4.9701 | 4.0175 | -19.17% | 11.3006 | 4.8588 |
| 4,096 | 57.2066 | 42.3500 | -25.97% | 54.2351 | 115.4245 |

## Standard suite

Bold marks the lowest unrounded median per task. Small differences can reverse with scheduling, code layout and clock changes. The CSV includes wall time, process cycle units and CPU median absolute deviation as a percentage of the median.

### Median CPU µs per call

| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|
| Decimal | **1.8877** | 6.2531 | 4.9677 | 5.6822 |
| Histogram | **2.2095** | 2.6461 | 2.5752 | 2.5655 |
| FIR | **1.2932** | 8.9665 | 6.3243 | 10.9930 |
| Heapsort | **3.9853** | 16.0634 | 11.0773 | 4.8152 |
| Gzip | **70.9308** | 127.0769 | 119.5034 | 105.9322 |
| Alpha blend | **0.0980** | 3.9486 | 1.5108 | 3.7850 |
| JSON scan | **2.9083** | 10.2355 | 7.2618 | 7.0534 |
| Varints | **2.1187** | 3.5407 | 3.3053 | 5.1288 |
| Lookup | **1.3418** | 2.5931 | 2.3647 | 2.5434 |
| Fluid dynamics | **13.4173** | 18.5193 | 20.6748 | 19.1700 |
| Q8 dot | **0.0537** | 0.2400 | 0.4876 | 0.3443 |
| Sobel | **0.2003** | 2.9043 | 2.9794 | 3.1447 |
| Block SAD | **0.0245** | 0.0481 | 0.4440 | 0.0956 |
| NGINX hash | **1.0950** | 2.9298 | 2.6247 | 2.7223 |
| NGINX escape | **0.3864** | 2.7046 | 2.8130 | 3.2099 |

### Estimated dynamic instructions per call

| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|
| Decimal | **65,585** | 172,019 | 187,993 | 169,978 |
| Histogram | **35,900** | 57,396 | 57,460 | 57,463 |
| FIR | **20,836** | 277,452 | 174,541 | 383,549 |
| Heapsort | **143,590** | 200,834 | 199,113 | 197,439 |
| Gzip | **1,359,602** | 2,321,455 | 2,154,773 | 2,148,494 |
| Alpha blend | **2,163** | 94,231 | 34,889 | 94,245 |
| JSON scan | **57,555** | 301,194 | 309,227 | 266,234 |
| Varints | **70,058** | 135,796 | 154,525 | 151,456 |
| Lookup | **50,877** | 79,934 | 72,270 | 81,127 |
| Fluid dynamics | **354,992** | 420,272 | 513,665 | 439,027 |
| Q8 dot | **1,228** | 6,670 | 8,983 | 10,781 |
| Sobel | **5,505** | 108,602 | 102,345 | 104,257 |
| Block SAD | **489** | 1,460 | 11,731 | 2,390 |
| NGINX hash | **44,403** | 87,466 | 83,264 | 91,059 |
| NGINX escape | **5,603** | 119,538 | 119,538 | 139,882 |
