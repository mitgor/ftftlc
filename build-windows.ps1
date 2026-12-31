# Build the Windows x64 compiler. Pass an array of optional compiler arguments
# with -Compile, e.g. ./build-windows.ps1 -Compile @('-O3','hello.c','-o','hello.exe')
param(
    [string]$Bootstrap = "$PSScriptRoot/build/ftlc-x64-windows.exe",
    [string[]]$Compile = @()
)
$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne 'Win32NT' -or
    $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    throw 'Use an x64 PowerShell process on Windows x64'
}
$cc = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Bootstrap)
$oldCache = $env:FTLC_NOCACHE
Push-Location $PSScriptRoot
try {
    $expected = (Get-Content checksums.txt | Where-Object { $_ -match '  ftlc-x64-windows$' }) -split ' +'
    if ($expected[0] -notmatch '^[a-f0-9]{64}$') { throw 'Missing Windows bootstrap checksum' }
    $gen = 'build/ftftlc-gen'
    New-Item -ItemType Directory -Force $gen | Out-Null
    if (!(Test-Path -LiteralPath $cc)) {
        if (!$PSBoundParameters.ContainsKey('Bootstrap')) {
            $uri = 'https://rysana.com/ftlc/releases/0.5.9/ftlc-x64-windows'
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile "$cc.part"
            if ((Get-FileHash -LiteralPath "$cc.part").Hash -ne $expected[0]) { throw 'Invalid download checksum' }
            Move-Item -LiteralPath "$cc.part" -Destination $cc
        } else { throw "Missing bootstrap $cc" }
    }
    if ((Get-FileHash -LiteralPath $cc).Hash -ne $expected[0]) { throw 'Invalid bootstrap checksum' }
    $env:FTLC_NOCACHE = '1'
    & $cc -std=c++23 -O3 src/tools/mkembed.cpp -o build/ftftlc-mkembed.exe
    if ($LASTEXITCODE) { throw 'mkembed compile failed' }
    & ./build/ftftlc-mkembed.exe src $gen x64-windows
    if ($LASTEXITCODE) { throw 'mkembed failed' }
    $flags = '-std=c++23', '-O3', '-DFTL_ARCH_X64', '-DFTL_OS_WINDOWS', '-Isrc', "-I$gen"
    & $cc @flags src/tools/mkimage.cpp -o "$gen/mkimage.exe"
    if ($LASTEXITCODE) { throw 'mkimage compile failed' }
    & "./$gen/mkimage.exe" "$gen/libimage.bin" "$gen/libimage_embed.cpp"
    if ($LASTEXITCODE) { throw 'mkimage failed' }
    & $cc @flags src/unity.cpp -o build/ftftlc.exe
    if ($LASTEXITCODE) { throw 'driver compile failed' }
    & ./build/ftftlc.exe --version
    if ($LASTEXITCODE) { throw 'compiler smoke test failed' }
} finally {
    $env:FTLC_NOCACHE = $oldCache
    Pop-Location
}
if ($Compile.Count) {
    & "$PSScriptRoot/build/ftftlc.exe" @Compile
    if ($LASTEXITCODE) { throw 'compilation failed' }
}
