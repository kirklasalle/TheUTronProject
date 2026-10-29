<#
.SYNOPSIS
    Packages UTron into a distributable release archive.
.DESCRIPTION
    Assembles the complete UTron game mod into a ready-to-deploy zip archive
    preserving the exact Unreal Tournament folder hierarchy.
#>

param(
    [string]$Version = "1.0.0-Beta",
    [string]$OutputDir = "$PSScriptRoot"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path "$PSScriptRoot\..").Path

Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "   UTron Release Packaging Utility (v$Version)" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan

$ReleaseName = "UTron-Release-$Version"
$TempDir = Join-Path $env:TEMP $ReleaseName
$ZipOutput = Join-Path $OutputDir "$ReleaseName.zip"

if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force }
New-Item -ItemType Directory -Path $TempDir | Out-Null

Write-Host "`n[1/5] Collecting System binaries and configurations..." -ForegroundColor Green
$SysDir = New-Item -ItemType Directory -Path "$TempDir\System" -Force
Copy-Item "$ProjectRoot\System\UTron*.u" "$SysDir\" -Force

Write-Host "[2/5] Collecting Maps..." -ForegroundColor Green
$MapsDir = New-Item -ItemType Directory -Path "$TempDir\Maps" -Force
Copy-Item "$ProjectRoot\Maps\*.unr" "$MapsDir\" -Force

Write-Host "[3/5] Collecting Textures, Sounds, and Music..." -ForegroundColor Green
$TexDir = New-Item -ItemType Directory -Path "$TempDir\Textures" -Force
Copy-Item "$ProjectRoot\Textures\*.utx" "$TexDir\" -Force
$SndDir = New-Item -ItemType Directory -Path "$TempDir\Sounds" -Force
Copy-Item "$ProjectRoot\Sounds\*.uax" "$SndDir\" -Force
$MusDir = New-Item -ItemType Directory -Path "$TempDir\Music" -Force
Copy-Item "$ProjectRoot\Music\*.umx" "$MusDir\" -Force

Write-Host "[4/5] Collecting Field Manuals and Docs..." -ForegroundColor Green
$HelpDir = New-Item -ItemType Directory -Path "$TempDir\Help\UTron" -Force
Copy-Item "$ProjectRoot\docs\*.md" "$HelpDir\" -Force
Copy-Item "$ProjectRoot\README.md" "$HelpDir\" -Force

Write-Host "[5/5] Compressing distribution package -> $ZipOutput..." -ForegroundColor Yellow
if (Test-Path $ZipOutput) { Remove-Item $ZipOutput -Force }
Compress-Archive -Path "$TempDir\*" -DestinationPath $ZipOutput -CompressionLevel Optimal

Remove-Item $TempDir -Recurse -Force

$SizeMB = [math]::Round((Get-Item $ZipOutput).Length / 1MB, 2)
Write-Host "`n✓ UTron package generated successfully!" -ForegroundColor Green
Write-Host "  File: $ZipOutput ($SizeMB MB)" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan

