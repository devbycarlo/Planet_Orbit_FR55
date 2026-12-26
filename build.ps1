#!/usr/bin/env pwsh
# Planet Orbit � Preview-driven build for Garmin Forerunner 55
# Reads build configuration from build-config.json (edited via the preview HTML),
# compiles the .prg, and writes build results back to the config.
param(
    [switch]$WarnOverride
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ConfigPath = Join-Path $ProjectRoot "build-config.json"
$PrgOutRel  = "bin/PlanetOrbitFace.prg"

# -- 1. Load build configuration ---
if (-not (Test-Path $ConfigPath)) {
    Write-Error "build-config.json not found. Configure the build in planet_orbit_preview.html first."
    exit 1
}

$config = Get-Content $ConfigPath -Raw | ConvertFrom-Json

$Device   = $config.device
$Key      = $config.key
$PrgOut   = Join-Path $ProjectRoot $config.output
$Warn     = [bool]$config.warn -or $WarnOverride.IsPresent

# -- 2. Prerequisites ----------------
if (-not (Get-Command monkeyc -ErrorAction SilentlyContinue)) {
    Write-Error "monkeyc not found on PATH. Install the Garmin Connect IQ SDK."
    exit 127
}
if (-not (Test-Path $Key)) {
    Write-Error "Developer key not found: $Key (set in build-config.json)"
    exit 2
}

# -- 2b. Sync latest preview config into .mc source ----------------
$SyncScript = Join-Path $ProjectRoot "sync-preview-to-mc.ps1"
$PreviewConfig = Join-Path $ProjectRoot "preview-config.json"
if (Test-Path $SyncScript) {
    & $SyncScript -ConfigPath $PreviewConfig -ViewPath (Join-Path $ProjectRoot "source/PlanetOrbitView.mc")
} else {
    Write-Warning "sync-preview-to-mc.ps1 not found � build will use source .mc defaults."
}

# -- 3. Compile ---------------------
$args = @(
    "-f", "monkey.jungle",
    "-o", $PrgOut,
    "-d", $Device,
    "-y", $Key
)
if ($Warn) { $args += "-w" }

Write-Host "Compiling Planet Orbit for $Device (config-driven)..." -ForegroundColor Cyan
monkeyc @args

if (-not (Test-Path $PrgOut)) {
    Write-Error "Build output not found: $PrgOut"
    exit 1
}

# -- 4. Write build results back to config -----
$fileInfo = Get-Item $PrgOut
$config.lastBuilt = Get-Date -Format "yyyy-MM-dd HH:mm"
$config.sizeBytes = $fileInfo.Length

$config | ConvertTo-Json -Depth 10 | Set-Content -Path $ConfigPath -Encoding UTF8

# -- 5. Done --------------------------------------------------------
$sizeKB = [math]::Round($fileInfo.Length / 1KB, 1)
Write-Host "BUILD SUCCESSFUL" -ForegroundColor Green
Write-Host "PRG: $($config.output) ($sizeKB KB)" -ForegroundColor Green
Write-Host "Built: $($config.lastBuilt)" -ForegroundColor Green
Write-Host "Config updated: $ConfigPath" -ForegroundColor Green
