# Pragmenta CLI installer for Windows (amd64 / arm64)
# Usage: irm https://pragmenta.ai/install.ps1 | iex
$ErrorActionPreference = "Stop"

$BaseUrl = if ($env:PRAGMENTA_DL_URL) { $env:PRAGMENTA_DL_URL.TrimEnd('/') } else { "https://pragmenta.ai/dl/cli" }
$ManifestUrl = "$BaseUrl/manifest.json"

$ArchRaw = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
switch ($ArchRaw) {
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

    $InstallDir = Join-Path $env:LOCALAPPDATA "Pragmenta\bin"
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

    # Add to User PATH idempotently
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $PathItems = if ($UserPath) { $UserPath -split ';' | Where-Object { $_ -ne '' } } else { @() }
    if ($PathItems -notcontains $InstallDir) {
        $NewPath = (($PathItems + $InstallDir) -join ';')
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        $env:Path = "$InstallDir;$env:Path"
        Write-Host "==> Добавлено в User PATH: $InstallDir" -ForegroundColor Cyan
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
