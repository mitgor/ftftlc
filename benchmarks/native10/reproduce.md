# Reproduction

Use clean working directories, Python 3.12 with assertions enabled, and the same versions of the compilers listed in [the methods](README.md). The current and prior compiler builds have the same public version string. Keep their executables separate. The manifests contain SHA-256 hashes of the measured workers, sources and fixtures.

## Apple Silicon

From the repository root, build the previous compiler in a separate checkout. The bootstrap comes from the checksums in this repository. Install GNU GCC 16 and Apple Clang in the paths used by [run.py](run.py) or set `GCC`.

```sh
mkdir -p build/native10
git worktree add --detach build/native10/prior 9ffe706434315aae56d10de224352108bcfb6b36
(cd build/native10/prior && sh build.sh)
cp build/native10/prior/build/ftftlc build/native10/before
sh build.sh
python3 study/prepare.py
python3 benchmarks/native10/fixtures.py
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/ftftlc -O3 benchmarks/native10/regress.c -o build/native10/regress
build/native10/regress
python3 benchmarks/native10/run.py --smoke
python3 benchmarks/native10/run.py --output apple.json
python3 benchmarks/native10/recheck.py
python3 benchmarks/native10/repeat.py
```

The runner writes into `build/native10`. Avoid running another controller in the same directory. To measure only one worker at a time, pass `--serial`. To omit the historical compiler, pass `--labels ftftlc ftlc clang gcc`. This produces a local comparison, while the published report checks the full five-build dataset.

## Windows x64

Copy `build/codec.c` and the generated `build/native10/fixtures` directory from the Mac into the same relative paths in a fresh Windows checkout. No benchmark inputs need to be downloaded separately there.

* Download [FTLC x64 Windows 0.5.9](https://rysana.com/ftlc/releases/0.5.9/ftlc-x64-windows) as `ftlc.exe`. The [bootstrap script](build.ps1) checks its SHA-256 digest.
* Extract [w64devkit 2.12.1](https://github.com/skeeto/w64devkit/releases/tag/v2.12.1) x64, [LLVM-MinGW 20261215](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261215) UCRT x86_64 and [DynamoRIO 11.92.20811](https://github.com/DynamoRIO/dynamorio/releases/tag/cronbuild-11.92.20811) for Windows in the working directory. Expected directory names appear in [run.py](run.py) and [count.ps1](count.ps1).
* Build the historical driver in a separate checkout at the same commit as on the Mac. Use a copy of the current bootstrap script and bootstrap executable there. Copy the resulting compiler back as `before.exe`.

Run from the root of the current checkout in PowerShell.

```powershell
./benchmarks/native10/build.ps1
./ftftlc.exe -O3 benchmarks/native10/regress.c -o build/native10/regress.exe
./build/native10/regress.exe
python benchmarks/native10/run.py --smoke
python benchmarks/native10/run.py --output windows.json
python benchmarks/native10/run.py --labels ftftlc --serial --names composite structural varints --output windows-solo.json
./benchmarks/native10/count.ps1
python benchmarks/native10/trace.py
python benchmarks/native10/order.py
python benchmarks/native10/count_order.py
```

The counter client uses the public DynamoRIO basic block API. Its TLS allocation option leaves the high slots free for the experimental FTLC runtime. The time measurements are independent of this client. Each order probe reuses the measured executable and checks the full output against an independent reference.

## Report

Copy the generated `apple.json`, `apple-recheck.json`, `apple-repeat.json`, `windows.json`, `windows-solo.json`, `trace.json`, `order.json` and `order-counts.json` files from the respective `build/native10` directories into `benchmarks/native10/results` in a scratch checkout. Use LF source files on both systems to reproduce the source hashes. A full measurement can take much longer than the 23 seconds of CPU time per case if the OS schedules the processes infrequently.

```sh
python3 benchmarks/native10/report.py --write
python3 benchmarks/native10/report.py
```

The second command checks the committed evidence and generated tables without requiring either benchmark host.
