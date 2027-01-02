# Windows x64 results

[Assembly and method](README.md) · [CSV](windows.csv) · [Raw timings](run.json) · [Instruction traces](trace.json) · [Previous build control](control.json)

All 15 tasks used unchanged sources at `-O3` on a Ryzen 9 9950X3D. A speedup is the rival median divided by FTFTLC's median, combined across tasks with a geometric mean.

| Metric | FTFTLC wins | vs FTLC 0.6.2 | vs Clang | vs GCC | vs fastest rival per task |
|---|---:|---:|---:|---:|---:|
| CPU time | 15/15 | 3.69× | 3.79× | 3.65× | 2.90× |
| Instructions | 15/15 | 4.08× | 4.38× | 4.48× | 3.59× |

![CPU time and instruction counts](comparison.svg)

## Changes from PR #33

CPU medians below come from a separate two-worker comparison on the same fixtures. Instruction estimates use [PR #33 traces](../descent/trace.json) and fresh [traces](trace.json) of those binaries. Negative changes indicate a reduction.

| Task | PR #33 µs | Current µs | CPU change | PR #33 instructions | Current instructions | Instruction change |
|---|---:|---:|---:|---:|---:|---:|
| Heapsort | 3.95276 | 3.80250 | -3.80% | 143,590 | 143,543 | -0.03% |
| Block SAD | 0.02424 | 0.02421 | -0.14% | 489 | 497 | +1.75% |

## Additional heap inputs

These separate four-worker trials include the previous build control, Clang and GCC. They use the existing [heap sensitivity inputs](../../cycles/sensitivity.py). The CPU change is relative to PR #33. These inputs are excluded from the standard benchmarks.

| Elements | PR #33 µs | FTFTLC µs | CPU change | Clang µs | GCC µs |
|---:|---:|---:|---:|---:|---:|
| 1,024 | 4.0043 | 3.8817 | -3.06% | 11.3201 | 4.8839 |
| 4,096 | 42.5299 | 41.8800 | -1.53% | 54.4071 | 115.2588 |

## Longer instruction traces

The standard whole-process counts above include startup variation. These [additional traces](long-trace.json) use five pairs of longer runs on the same two FTFTLC builds. Each cell gives the median instructions per call and the range across pairs. These measurements stay outside the 15-task comparison.

| Task | Calls per pair | PR #33 | Current | Change per call |
|---|---:|---:|---:|---:|
| Heapsort | 1,000 and 3,048 | 143,588.38 (143,588.00–143,589.81) | 143,537.61 (143,536.70–143,539.37) | -50.77 |
| Block SAD | 10,000 and 75,536 | 491.00 (490.98–491.03) | 489.00 (488.99–489.01) | -2.00 |

## Standard suite

Bold marks the lowest unrounded median per task. Small differences can reverse with scheduling, code layout and clock changes. The CSV includes wall time, process cycle units and CPU median absolute deviation as a percentage of the median.

### Median CPU µs per call

| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|
| Decimal | **1.8830** | 6.2450 | 4.9673 | 5.6952 |
| Histogram | **2.2111** | 2.6484 | 2.5776 | 2.5811 |
| FIR | **1.2934** | 9.0182 | 6.3304 | 11.0203 |
| Heapsort | **3.8739** | 16.0981 | 11.1268 | 4.8233 |
| Gzip | **70.8103** | 128.4275 | 119.4173 | 106.3519 |
| Alpha blend | **0.0980** | 3.9357 | 1.5120 | 3.8057 |
| JSON scan | **2.9153** | 10.3292 | 7.2271 | 7.0696 |
| Varints | **2.1221** | 3.5361 | 3.3062 | 5.1222 |
| Lookup | **1.3396** | 2.6053 | 2.3714 | 2.5452 |
| Fluid dynamics | **13.4141** | 18.5653 | 20.6405 | 19.2042 |
| Q8 dot | **0.0539** | 0.2404 | 0.4898 | 0.3439 |
| Sobel | **0.2013** | 2.9101 | 2.9739 | 3.1177 |
| Block SAD | **0.0246** | 0.0482 | 0.4320 | 0.0957 |
| NGINX hash | **1.0914** | 2.9266 | 2.6236 | 2.7207 |
| NGINX escape | **0.3875** | 2.7058 | 2.8027 | 3.1944 |

### Estimated dynamic instructions per call

| Workload | FTFTLC | FTLC 0.6.2 | Clang | GCC |
|---|---:|---:|---:|---:|
| Decimal | **65,577** | 172,018 | 187,993 | 169,978 |
| Histogram | **35,894** | 57,401 | 57,460 | 57,463 |
| FIR | **20,838** | 277,456 | 174,541 | 383,549 |
| Heapsort | **143,543** | 200,829 | 199,113 | 197,439 |
| Gzip | **1,359,606** | 2,321,458 | 2,154,773 | 2,148,494 |
| Alpha blend | **2,170** | 94,231 | 34,889 | 94,245 |
| JSON scan | **57,558** | 301,195 | 309,227 | 266,234 |
| Varints | **70,055** | 135,791 | 154,525 | 151,456 |
| Lookup | **50,871** | 79,932 | 72,270 | 81,127 |
| Fluid dynamics | **354,994** | 420,273 | 513,665 | 439,027 |
| Q8 dot | **1,228** | 6,671 | 8,983 | 10,779 |
| Sobel | **5,508** | 108,597 | 102,345 | 104,257 |
| Block SAD | **497** | 1,455 | 11,730 | 2,390 |
| NGINX hash | **44,405** | 87,464 | 83,264 | 91,059 |
| NGINX escape | **5,599** | 119,538 | 119,538 | 139,882 |
