# In a fresh checkout with the Windows x64 FTLC 0.5.9 release as ftlc.exe.
param([string]$Output = "ftftlc.exe")
$ErrorActionPreference = 'Stop'
if ((Get-FileHash ftlc.exe).Hash -ne '615cca9c5744792ecf2c5fa00f5432965ff235d240d0fbbf1d98393a693185d2') {
    throw 'Expected the Windows bootstrap listed in checksums.txt'
}
$env:FTLC_NOCACHE = '1'
New-Item -ItemType Directory -Force gen | Out-Null
& ./ftlc.exe -std=c++23 -O3 src/tools/mkembed.cpp -o mkembed.exe
if ($LASTEXITCODE) { throw 'mkembed compile' }
& ./mkembed.exe src gen x64-windows
if ($LASTEXITCODE) { throw 'mkembed' }
$flags = '-std=c++23', '-O3', '-DFTL_ARCH_X64', '-DFTL_OS_WINDOWS', '-Isrc', '-Igen'
& ./ftlc.exe @flags src/tools/mkimage.cpp -o gen/mkimage.exe
if ($LASTEXITCODE) { throw 'mkimage compile' }
& ./gen/mkimage.exe gen/libimage.bin gen/libimage_embed.cpp
if ($LASTEXITCODE) { throw 'mkimage' }
& ./ftlc.exe @flags src/unity.cpp -o $Output
if ($LASTEXITCODE) { throw 'driver compile' }
