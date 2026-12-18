# Pragmenta CLI installer for Windows (amd64 / arm64, PowerShell 5.1 & 7+)
# Usage: irm https://pragmenta.ai/install.ps1 | iex
$ErrorActionPreference = "Stop"

# PowerShell 5.1 defaults to TLS 1.0/1.1; enforce TLS 1.2+ (TLS 1.3 if supported by OS/.NET).
try {
    $TlsProtocols = [Net.SecurityProtocolType]::Tls12
    if ([Enum]::GetNames([Net.SecurityProtocolType]) -contains "Tls13") {
        $TlsProtocols = $TlsProtocols -bor [Net.SecurityProtocolType]::Tls13
    }
    [Net.ServicePointManager]::SecurityProtocol = $TlsProtocols
} catch {}

$BaseUrl = if ($env:PRAGMENTA_DL_URL) { $env:PRAGMENTA_DL_URL.TrimEnd('/') } else { "https://pragmenta.ai/dl/cli" }
$ManifestUrl = "$BaseUrl/manifest.json"

# Detect native OS architecture reliably on both Windows PowerShell 5.1 (including WoW64) and PowerShell 7+.
$ArchRaw = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } elseif ($env:PROCESSOR_ARCHITECTURE) { $env:PROCESSOR_ARCHITECTURE } else { "" }
if (-not $ArchRaw) {
    try { $ArchRaw = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() } catch {}
}
switch ($ArchRaw.ToLowerInvariant()) {
    "amd64" { $Arch = "amd64" }
    "x64"   { $Arch = "amd64" }
    "arm64" { $Arch = "arm64" }
    default { throw "Неподдерживаемая архитектура Windows: $ArchRaw" }
}

Write-Host "==> Проверяю последнюю версию Pragmenta CLI..." -ForegroundColor Cyan
$Manifest = Invoke-RestMethod -Uri $ManifestUrl -UseBasicParsing
$Version = if ($env:PRAGMENTA_VERSION) { $env:PRAGMENTA_VERSION.TrimStart('v') } else { $Manifest.version }
if (-not $Version) {
    throw "Не удалось определить версию из manifest.json"
}

$BinName = "pragmenta-windows-$Arch.exe"
$ReleaseBase = "$BaseUrl/v$Version"
$BinUrl = "$ReleaseBase/$BinName"
$SumsUrl = "$ReleaseBase/SHA256SUMS"

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("pragmenta-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir -Force | Out-Null

try {
    $TmpBin = Join-Path $TmpDir $BinName
    $TmpSums = Join-Path $TmpDir "SHA256SUMS"

    Write-Host "==> Скачиваю Pragmenta CLI v$Version (windows/$Arch)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $BinUrl -OutFile $TmpBin -UseBasicParsing
    Invoke-WebRequest -Uri $SumsUrl -OutFile $TmpSums -UseBasicParsing

    $ExpectedSha = $null
    foreach ($Line in (Get-Content -Path $TmpSums)) {
        $Parts = ($Line.Trim() -split '\s+')
        if ($Parts.Length -ge 2) {
            $File = $Parts[1].TrimStart('*')
            if ($File -eq $BinName) {
                $ExpectedSha = $Parts[0].ToLowerInvariant()
                break
            }
        }
    }
    if (-not $ExpectedSha) {
        throw "Контрольная сумма для $BinName не найдена в SHA256SUMS"
    }

    $ActualSha = (Get-FileHash -Path $TmpBin -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($ActualSha -ne $ExpectedSha) {
        throw "SHA-256 не совпал! Ожидалось: $ExpectedSha, получено: $ActualSha"
    }
    Write-Host "==> Контрольная сумма SHA-256 подтверждена." -ForegroundColor Green

    $InstallDir = if ($env:PRAGMENTA_INSTALL_DIR) { $env:PRAGMENTA_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Pragmenta\bin" }
    if (Test-Path -Path $InstallDir -PathType Leaf) {
        throw "$InstallDir существует как файл, а не папка. Удалите его или задайте PRAGMENTA_INSTALL_DIR."
    }
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    $Target = Join-Path $InstallDir "prg.exe"
    $AliasCmd = Join-Path $InstallDir "pragmenta.cmd"

    if (Test-Path $Target) {
        $OldTarget = "$Target.old"
        Remove-Item -Path $OldTarget -Force -ErrorAction SilentlyContinue
        Move-Item -Path $Target -Destination $OldTarget -Force -ErrorAction SilentlyContinue
    }
    Move-Item -Path $TmpBin -Destination $Target -Force
    Set-Content -Path $AliasCmd -Value "@echo off`r`n`"%~dp0prg.exe`" %*" -Encoding Ascii

    # Add to User PATH idempotently and refresh current shell PATH
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $PathItems = if ($UserPath) { $UserPath -split ';' | Where-Object { $_ -ne '' } } else { @() }
    if ($PathItems -notcontains $InstallDir) {
        $NewPath = (($PathItems + $InstallDir) -join ';')
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        Write-Host "==> Добавлено в User PATH: $InstallDir" -ForegroundColor Cyan
    }
    $CurrentItems = ($env:Path -split ';') | Where-Object { $_ -ne '' }
    if ($CurrentItems -notcontains $InstallDir) {
        $env:Path = "$InstallDir;$env:Path"
    }

    Write-Host "==> Установлено в $Target (алиас: pragmenta)" -ForegroundColor Green
    & $Target version
    Write-Host ""
    Write-Host "Следующий шаг (перезапустите терминал при необходимости):"
    Write-Host "  prg login" -ForegroundColor Cyan
    Write-Host ""
}
finally {
    Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
}
