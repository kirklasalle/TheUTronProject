<#
.SYNOPSIS
    Non-destructive off-machine backup and SHA-256 verification utility for UTron Archive/.
.DESCRIPTION
    UTron Archive/ (~3.5 GB, 8,838 files) is never modified, moved, or deleted.
    -VerifyOnly verifies UTron Archive/ integrity against AssetLibrary\Archive\index.json
    (or catalogs files directly if index.json is absent).
    When -Destination is supplied (outside the project root), copies all files preserving
    relative paths without overwriting mismatched files and writes SHA256SUMS.txt.
.EXAMPLE
    .\tools\Backup-UTronArchive.ps1 -VerifyOnly
.EXAMPLE
    .\tools\Backup-UTronArchive.ps1 -Destination E:\Backups\UTronArchive-20261204
#>
param(
    [string]$Destination = '',
    [switch]$VerifyOnly
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = (Resolve-Path "$PSScriptRoot\..").Path
$ArchiveRoot = Join-Path $ProjectRoot 'UTron Archive'

if (!(Test-Path -LiteralPath $ArchiveRoot -PathType Container)) {
    throw "UTron Archive directory not found: $ArchiveRoot"
}
if (!$VerifyOnly -and [string]::IsNullOrWhiteSpace($Destination)) {
    throw 'Specify -VerifyOnly or provide -Destination <off-machine-path>.'
}

$files = @(Get-ChildItem -LiteralPath $ArchiveRoot -File -Recurse | Sort-Object FullName)
if ($files.Count -eq 0) {
    throw "No files found inside $ArchiveRoot"
}

$indexPath = Join-Path $ProjectRoot 'AssetLibrary\Archive\index.json'
$expectedByRel = @{}
if (Test-Path -LiteralPath $indexPath) {
    $index = Get-Content -Raw -LiteralPath $indexPath -Encoding UTF8 | ConvertFrom-Json
    foreach ($entry in $index.files) {
        foreach ($relPath in $entry.paths) {
            $expectedByRel[$relPath.Replace('/', '\').ToLowerInvariant()] = $entry.sha256.ToLowerInvariant()
        }
    }
}

$verified = 0
$mismatches = @()
$unindexed = 0
$sums = New-Object System.Collections.Generic.List[string]

foreach ($file in $files) {
    $relFromProject = $file.FullName.Substring($ProjectRoot.Length + 1)
    $relFromArchive = $file.FullName.Substring($ArchiveRoot.Length + 1)
    $actualHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $sums.Add("$actualHash  $relFromArchive")

    $key = $relFromProject.ToLowerInvariant()
    if ($expectedByRel.ContainsKey($key)) {
        if ($actualHash -ne $expectedByRel[$key]) {
            $mismatches += "$relFromProject (expected $($expectedByRel[$key]), got $actualHash)"
        }
        else {
            $verified++
        }
    }
    else {
        $unindexed++
    }
}

if ($mismatches.Count -gt 0) {
    throw ("Archive integrity check failed with $($mismatches.Count) mismatch(es):`n" + ($mismatches | Select-Object -First 10 | Out-String))
}

Write-Host "Archive verified: $($files.Count) file(s) hashed ($verified matched index, $unindexed unindexed)." -ForegroundColor Green

if ($VerifyOnly -and [string]::IsNullOrWhiteSpace($Destination)) {
    return
}

$destRoot = [IO.Path]::GetFullPath($Destination).TrimEnd('\')
if ($destRoot.Equals($ProjectRoot, [StringComparison]::OrdinalIgnoreCase) -or
    $destRoot.StartsWith($ProjectRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Backup -Destination must be outside the project repository.'
}

New-Item -ItemType Directory -Path $destRoot -Force | Out-Null
$copied = 0
$skippedExisting = 0

for ($i = 0; $i -lt $files.Count; $i++) {
    $file = $files[$i]
    $relFromArchive = $file.FullName.Substring($ArchiveRoot.Length + 1)
    $srcHash = $sums[$i].Split(' ')[0]
    $target = Join-Path $destRoot $relFromArchive

    if (Test-Path -LiteralPath $target) {
        $existingHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($existingHash -ne $srcHash) {
            throw "Refusing to overwrite mismatched file at destination: $target"
        }
        $skippedExisting++
        continue
    }

    $targetDir = Split-Path $target -Parent
    if (!(Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $file.FullName -Destination $target
    $destHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($destHash -ne $srcHash) {
        throw "Backup copy verification failed: $target"
    }
    $copied++
}

$sumsPath = Join-Path $destRoot 'SHA256SUMS.txt'
[IO.File]::WriteAllLines($sumsPath, $sums, [Text.Encoding]::ASCII)
Write-Host "Backup complete: copied=$copied, already_present=$skippedExisting, manifest=$sumsPath" -ForegroundColor Cyan
