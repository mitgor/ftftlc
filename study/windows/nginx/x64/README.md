# NGINX x64 on Windows, WSL 2 and native Linux

[Rates, variability, CPU cost and latency](results.md) · [Windows samples](windows.json) · [WSL samples](wsl.json) · [Xeon samples](xeon.json) · [Earlier official x86 comparison](../README.md)

![NGINX throughput and server CPU per request on Windows and WSL 2](servers.svg)

The clients verified **15,711,583 timed responses** across 234 trials. On Windows, FTFTLC served **27–51% more requests per second** than the native Clang build. Its throughput was within 0.8% of FTLC on all three cases. On WSL, FTFTLC and FTLC differed by less than 0.5% for 1 KiB files.

**The 64 KiB WSL result varied substantially.** The pooled median for FTFTLC was 17,373 requests/s compared with 14,490 for FTLC and 15,049 for GCC. In the [second round](results.md#throughput-by-round), all three were within 1.7% of each other. On Windows the eight-client 1 KiB FTFTLC result also moved from 13,129 to 22,689 requests/s. The matched builds show no consistent compiler advantage across these rounds.

## What runs on each host

Every server was built at plain `-O3` from the [upstream NGINX 1.31.11 archive](https://nginx.org/download/nginx-1.31.11.tar.gz) with the same [22 modules](../modules.txt) and [runtime configuration](../nginx.conf). The [build script](build_servers.py) checks the source archive digest, generates configuration and module registration, checks the PE or ELF machine type and records each executable digest. The upstream C files are unchanged.

* **Windows 11 x64** on a Ryzen 9 9950X3D runs three PE32+ servers. FTFTLC and FTLC compile the POSIX server using their experimental Windows runtimes. LLVM-MinGW Clang 23.1.8 compiles the native Win32 implementation using the same HTTP modules. This is a source-built x64 reference. The [official 32-bit Windows distribution](../README.md) is a different experiment.
* **Ubuntu 24.04 on WSL 2** runs x86-64 ELF servers on the same Ryzen. FTFTLC, FTLC and Ubuntu GCC 13.2 compile the same POSIX translation units. FTFTLC and FTLC use their own runtimes. GCC uses glibc. All files and the load client reside inside the Linux environment.
* **Native Linux** on a separate Intel Xeon X5675 runs the GCC 11.4 reference only. This CPU lacks the AVX2 and BMI2 required by the FTFTLC and FTLC x64 toolchain. The [Xeon numbers](results.md#native-linux) provide context on older hardware and are excluded from the Ryzen chart and comparisons.

The FTFTLC versus FTLC pair is the closest compiler comparison. The Windows reference changes the OS implementation too. Comparing WSL and Windows changes the kernel, network stack, runtime, client implementation and scheduling environment. The reference compiler also changes. These measurements do not isolate virtualization overhead. No changes were made to system services or to the i960 hardware.

## Workload and timing

One process serves a hot static file using `select` on `127.0.0.1:18826` with logging of requests and sendfile disabled. All servers run in the foreground with master mode off. These local test builds omit TLS, PCRE and gzip. They do not fork or switch identities. The FTL-family configurations return an error for unsupported identity changes. Do not deploy these test configurations as services.

The [runner](run.py) creates a fresh directory, checks the server executable, validates configuration and verifies the listening PID and a response. Each trial starts a fresh process. The [Windows](../client.c) and [Linux](linux.c) clients send the same HTTP/1.1 request with one outstanding GET per connection and reconnect after 1,000 requests. Both check status 200, keep-alive, length and every byte of the reply, including during warmup. Latency includes response verification and any connection setup.

The first round ran Windows then WSL. FTFTLC throughput in the WSL 64 KiB case had a relative median absolute deviation of 36.82%, so we repeated all three cases on both systems in reverse environment order. Both rounds used the same binaries. On each system and for each input, the three servers ran in all six possible orders per round. Each trial has three seconds of warmup followed by four measured seconds. That gives **48 measured seconds per server and workload** on the Ryzen. The Xeon ran six trials per input, or 24 measured seconds. No two measured servers ran at the same time on the same host.

The [rebuild record](rebuild.json) compares the drivers and server hashes before and after the [Apple compiler change](https://github.com/mitgor/ftftlc/commit/cc500a7). The updated FTFTLC drivers reproduced both FTFTLC servers byte for byte. The two FTLC rebuilds matched as well. GCC also reproduced its executable. The native Windows Clang executable changed, while all 334,998 mapped code bytes matched. Both timed rounds used the original executable.

* Throughput divides verified requests by actual elapsed time measured with QueryPerformanceCounter or CLOCK_MONOTONIC.
* Server CPU time covers user and kernel time for the server PID only, via GetProcessTimes or a process CPU clock obtained with clock_getcpuclockid. The client shares the machine and competes for resources even though its CPU time is excluded.
* Each p95 comes from a histogram rounded to microseconds with a final bin at 100 ms and above. The table reports medians of the six trial values. The relative median absolute deviation describes variability in throughput. Client load, other processes, clock frequency and scheduling all influence these loopback rates.

## Reproduce

Use a fresh scratch directory with a checkout of this repository, Python 3.12 and a free loopback port 18826. Preserve LF endings for source hash checks. The scripts use the repository root as the working directory in the examples below. Download the pinned archive, extract it to `nginx-1.31.11` and keep `nginx.tar.gz` there. The recorded SHA-256 is `70a9423c0adb82c6092ce2aed7b724c0fb5a50ca15749b1be36f5d76eb19915e`.

### Windows PowerShell

Use the [Windows build](../../README.md#reproduce) with the FTLC 0.5.9 bootstrap. Place LLVM-MinGW under `llvm` so `llvm/bin/clang.exe` exists. The script creates three **server** executables in the working directory, so keep the compiler executables under `drivers`.

```powershell
curl.exe -fL https://nginx.org/download/nginx-1.31.11.tar.gz -o nginx.tar.gz
tar xzf nginx.tar.gz
New-Item -ItemType Directory drivers
Copy-Item build/ftftlc.exe drivers/ftftlc.exe
Copy-Item build/ftlc-x64-windows.exe drivers/ftlc.exe
python study/windows/nginx/x64/build_servers.py
./llvm/bin/clang.exe -O3 -Wall -Wextra study/windows/nginx/client.c -o client.exe -lws2_32
python study/windows/nginx/x64/run.py --smoke
python study/windows/nginx/x64/run.py
```

### WSL 2 and native Linux

Run from the Linux filesystem with GCC and development headers. On a system lacking AVX2 or BMI2 omit the FTFTLC build and pass `--system-only` to `build_servers.py`. The Linux executables use the same filenames as the Windows ones for the shared driver.

```sh
curl -fL https://nginx.org/download/nginx-1.31.11.tar.gz -o nginx.tar.gz
tar xzf nginx.tar.gz
sh build-linux.sh
python3 study/windows/nginx/x64/build_servers.py
gcc -O3 -Wall -Wextra -pthread study/windows/nginx/x64/linux.c -o client.exe
python3 study/windows/nginx/x64/run.py --smoke
python3 study/windows/nginx/x64/run.py
```

Run once in each environment, save the two raw files, then repeat in reverse order. A fresh run writes `servers.json` and `trial.json` in the scratch directory. To validate the archived data, run `python3 study/windows/nginx/x64/results.py` from the repository root. It checks all 234 trials, including source hashes, sample order and histogram totals, and recomputes the tables and chart.
