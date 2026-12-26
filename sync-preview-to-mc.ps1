#!/usr/bin/env pwsh
param([string]$ConfigPath = "preview-config.json", [string]$ViewPath = "source/PlanetOrbitView.mc")
$ErrorActionPreference = "Stop"
if (-not (Test-Path $ConfigPath)) { Write-Warning "preview-config.json not found � skipping .mc sync."; exit 0 }
$config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
$content = Get-Content $ViewPath -Raw
Write-Host "Syncing preview config into $ViewPath ..." -ForegroundColor Cyan
$replacements = @(
    @{Pattern='_chapterStyle\s*=\s*readNumberProp\("ChapterStyle",\s*\d+\);'; Repl="_chapterStyle = readNumberProp(`"ChapterStyle`", $($config.chapterStyle));"; Label="ChapterStyle"}
    @{Pattern='_theme\s*=\s*readNumberProp\("Theme",\s*\d+\);'; Repl="_theme = readNumberProp(`"Theme`", $($config.themeIdx));"; Label="Theme"}
    @{Pattern='_showOrbitTracks\s*=\s*readBoolProp\("ShowOrbitTracks",\s*(true|false)\);'; Repl="_showOrbitTracks = readBoolProp(`"ShowOrbitTracks`", $($config.showTracks.ToString().ToLower()));"; Label="ShowOrbitTracks"}
    @{Pattern='_secondsMode\s*=\s*readNumberProp\("SecondsMode",\s*\d+\);'; Repl="_secondsMode = readNumberProp(`"SecondsMode`", $($config.secondsMode));"; Label="SecondsMode"}
    @{Pattern='_dataOverlay\s*=\s*readNumberProp\("DataOverlay",\s*\d+\);'; Repl="_dataOverlay = readNumberProp(`"DataOverlay`", $($config.dataOverlay));"; Label="DataOverlay"}
)
foreach ($r in $replacements) {
    if ($content -match $r.Pattern) {
        $content = $content -replace $r.Pattern, $r.Repl
        Write-Host "  $($r.Label) set"
    } else {
        Write-Warning "Could not find $($r.Label) pattern � skipping."
    }
}
# Write without BOM so Monkey C compiler accepts the file
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ViewPath, $content, $utf8NoBom)
Write-Host "Synced $ViewPath from preview-config.json (no BOM)" -ForegroundColor Green


