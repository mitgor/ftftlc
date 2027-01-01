# NGINX on Windows

[New x64 Windows and WSL comparison](x64/README.md) · [Rates, CPU cost and latency](results.md) · [Raw histograms and build identities](run.json) · [Code comparison](code.json) · [15 compiler workloads](../results/summary.md)

![NGINX throughput and server CPU per request](server.svg)

The client verified **2,713,635 timed responses** in 54 trials. FTFTLC throughput was 2.23× stock for one client requesting 1 KiB, 2.47× for eight clients requesting 1 KiB and 2.04× for eight clients requesting 64 KiB. Server CPU time per request fell by 55%, 61% and 51%, respectively.

**The matched x64 pair showed no consistent winner.** FTFTLC throughput differed from FTLC by +0.08%, +4.82% and −8.98% in the same order. For 64 KiB, the relative median absolute deviations were 21.12% for FTFTLC and 25.05% for FTLC. All three servers ran faster in the last two rounds of that workload. The differences between these compiler builds are small relative to run-to-run variation.

## What the comparison measures

The three servers served identical files on the same Windows Ryzen 9 9950X3D host. This experiment runs a real HTTP server separately from the isolated NGINX hash and escape kernels in the compiler suite.

* **Stock** uses the unmodified x86 nginx.exe from the [official Windows 1.31.11 ZIP](https://nginx.org/download/nginx-1.31.11.zip). Its MSVC build includes debug support and additional modules. The raw data include the version and configuration printed by each server.
* **FTFTLC and FTLC** use the [same 1.31.11 source tarball](https://nginx.org/download/nginx-1.31.11.tar.gz), plain `-O3` and their respective Windows x64 POSIX runtimes. [build.py](build.py) generates configuration headers and module registration, then compiles [92 unmodified upstream C units](sources.txt) with the same [22 modules](modules.txt). These experimental static HTTP builds omit TLS, PCRE and gzip. They run in a single process without forking or changing privileges. Unsupported user and group changes return an error. Use them only for local testing.

The comparison with stock includes differences in bitness, runtime, platform code and modules. Use the matched x64 pair to assess compiler effects. Their PE code sections each occupy 644,176 bytes. Only 270 bytes differ, confined to offsets 539,167 through 539,671 relative to the start of `.text`. This [byte comparison](compare.py) does not measure executed instructions. A second build using the [integrated FTFTLC driver](../results/integrated.json) reproduced the timed server byte for byte.

## Method

[measure.py](measure.py) starts one server at a time in a fresh directory, checks its executable hash, tests the [configuration](nginx.conf) and verifies the PID and a response before load. All three use `select`, a single server process and port 18826 on IPv4 loopback. Access logging and sendfile are disabled. Files are hot in the system cache.

The same [Windows client](client.c) runs one thread per connection, sends one outstanding GET at a time and reconnects every 1,000 requests. It checks status, content length, keep-alive and every body byte, including during warmup. Latency includes response verification and any connection setup. The client shares the host with the server, so scheduling, frequency and competing work can affect rates. These results cover local static HTTP. They do not predict remote network, TLS or proxy performance.

Each workload visits all six launch orders of the three servers. Each launch has three seconds of warmup and a separate four-second measurement. That gives 24 measured seconds per server and workload across six trials. Throughput divides verified requests by actual elapsed time from QueryPerformanceCounter. Server CPU cost divides the change in kernel plus user time from GetProcessTimes for the server PID by completed requests. It excludes client CPU. Each trial's p95 comes from a histogram rounded to microseconds with a final bin at 100 ms and above. The table reports medians across trials and the relative median absolute deviation of throughput.

## Reproduce

From the repository root in PowerShell, use Windows Python 3.12 or later and the [Windows study toolchain](../README.md#reproduce). Keep Git line endings as LF for matching source hashes. Use the [PR #26 compiler revision](https://github.com/mitgor/ftftlc/tree/7466b5d67e71593216b0e000468ec79d0c644744) and [original driver hashes](https://github.com/mitgor/ftftlc/blob/23298a1/study/windows/results/compute.json) for this historical run. Put the two compiler drivers in the paths below and use a new scratch directory. Clang builds only the load client.

```powershell
$repo = (Get-Location).Path
$scripts = "$repo/study/windows/nginx"
$clang = "$repo/llvm-mingw-20261215-ucrt-x86_64/bin/clang.exe"
New-Item -ItemType Directory build/nginx-run
Copy-Item build/ftftlc.exe,ftlc.exe build/nginx-run/
Set-Location build/nginx-run
curl.exe -fL https://nginx.org/download/nginx-1.31.11.tar.gz -o nginx.tar.gz
curl.exe -fL https://nginx.org/download/nginx-1.31.11.zip -o nginx.zip
python "$scripts/prepare.py" $clang
python "$scripts/compare.py" ftftlc/nginx.exe ftlc/nginx.exe
python "$scripts/measure.py"
Set-Location $repo
```

[prepare.py](prepare.py) pins both archive SHA-256 digests. The new build metadata and raw run stay in the scratch directory. Run `python study/windows/nginx/report.py` from the repository root to verify the **published** samples and chart without the Windows host. The verifier checks the server identities against the byte comparison, the compiler hashes against the suite, the source hashes, trial order, durations, counts and generated files.
