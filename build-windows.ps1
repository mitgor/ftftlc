# Build the Windows x64 compiler. Pass an array of optional compiler arguments
# with -Compile, e.g. ./build-windows.ps1 -Compile @('-O3','hello.c','-o','hello.exe')
param(
    [string]$Bootstrap = "$PSScriptRoot/build/ftlc-x64-windows.exe",
    [string[]]$Compile = @(),
    [switch]$ExportILP32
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
    New-Item -ItemType Directory -Force build | Out-Null
    $old = '615cca9c5744792ecf2c5fa00f5432965ff235d240d0fbbf1d98393a693185d2'
    if (!(Test-Path -LiteralPath $cc) -or
        (!$PSBoundParameters.ContainsKey('Bootstrap') -and (Get-FileHash -LiteralPath $cc).Hash -eq $old)) {
        if (!$PSBoundParameters.ContainsKey('Bootstrap')) {
            $uri = 'https://rysana.com/ftlc/releases/0.6.2/ftlc-x64-windows'
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile "$cc.part"
            if ((Get-FileHash -LiteralPath "$cc.part").Hash -ne $expected[0]) { throw 'Invalid download checksum' }
            Move-Item -Force -LiteralPath "$cc.part" -Destination $cc
        } else { throw "Missing bootstrap $cc" }
    }
    if ((Get-FileHash -LiteralPath $cc).Hash -ne $expected[0]) { throw 'Invalid bootstrap checksum' }
    $env:FTLC_NOCACHE = '1'
    & $cc -std=c++23 -O3 src/tools/mkembed.cpp -o build/ftftlc-mkembed.exe
    if ($LASTEXITCODE) { throw 'mkembed compile failed' }
    function Build-FTFTLCDriver([string]$Target, [string]$Name, [string[]]$Defines) {
        $gen = "build/$Name-gen"
        New-Item -ItemType Directory -Force $gen | Out-Null
        & ./build/ftftlc-mkembed.exe src $gen $Target
        if ($LASTEXITCODE) { throw "mkembed failed for $Target" }
        $flags = @('-std=c++23', '-O3') + $Defines + @('-Isrc', "-I$gen")
        & $cc @flags src/tools/mkimage.cpp -o "$gen/mkimage.exe"
        if ($LASTEXITCODE) { throw "mkimage compile failed for $Target" }
        & "./$gen/mkimage.exe" "$gen/libimage.bin" "$gen/libimage_embed.cpp"
        if ($LASTEXITCODE) { throw "mkimage failed for $Target" }
        & $cc @flags src/unity.cpp -o "build/$Name.exe"
        if ($LASTEXITCODE) { throw "driver compile failed for $Target" }
        & "./build/$Name.exe" --version
        if ($LASTEXITCODE) { throw "compiler smoke test failed for $Target" }
    }
    Build-FTFTLCDriver 'x64-windows' 'ftftlc' @('-DFTL_ARCH_X64', '-DFTL_OS_WINDOWS')
    if ($ExportILP32) {
        Build-FTFTLCDriver 'wasm32-wasi' 'ftftlc-ilp32' @('-DFTL_ARCH_WASM32', '-DFTL_OS_WASI', '-DFTL_IA32_EXPORT')
    }
} finally {
    $env:FTLC_NOCACHE = $oldCache
    Pop-Location
}
if ($Compile.Count) {
    & "$PSScriptRoot/build/ftftlc.exe" @Compile
    if ($LASTEXITCODE) { throw 'compilation failed' }
}
