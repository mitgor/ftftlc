# Run from the checkout root with the same archive layout as run.py.
$ErrorActionPreference = 'Stop'
$d = 'DynamoRIO-Windows-11.92.20811'
$tools = 'llvm-mingw-20261215-ucrt-x86_64/bin'
& "$tools/clang.exe" -DWINDOWS -DX86_64 -I"$d/include" -O2 -ffreestanding -fno-stack-protector -c benchmarks/native10/count.c -o build/native10/count.obj
if ($LASTEXITCODE) { throw 'client compile' }
& "$tools/ld.lld.exe" -flavor link /dll /noentry /nodefaultlib /out:build/native10/count.dll build/native10/count.obj "$d/lib64/release/dynamorio.lib"
if ($LASTEXITCODE) { throw 'client link' }
