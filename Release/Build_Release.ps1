<#
.SYNOPSIS
    Packages UTron into a distributable release archive.
.DESCRIPTION
    Assembles UTron into a zip that mirrors the Unreal Tournament folder layout.
    Every file comes from an explicit manifest; a missing file fails the build
    instead of producing a silently incomplete package. A SHA256SUMS.txt is
    written into the archive.

    Packages are built from repository source via tools\Test-FullBuild.ps1.
    Interactive client/multiplayer QA remains ongoing before public release.
#>

param(
    [string]$Version = "1.0.0-Beta",
    [string]$OutputDir = "$PSScriptRoot",
    [switch]$IncludeRecovery
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path "$PSScriptRoot\..").Path

# Target-relative path -> project-relative source. Wildcards must match at least one file.
$Manifest = [ordered]@{
    'System' = @(
        'System\UTron.u', 'System\UTronMedia.u', 'System\UTronMenu.u', 'System\UTronBrowser.u',
        'System\UTron.int', 'System\UTronProject.int', 'System\UTronProject.ini',
        # Third-party packages imported by shipped maps; provenance still under review (NOV-07).
        'System\drivable.u', 'System\drivable.int', 'System\Utrdev.u'
    )
    'Maps'     = @('Maps\*.unr')
    'Textures' = @('Textures\*.utx')
    'Sounds'   = @('Sounds\*.uax')
    'Music'    = @('Music\*.umx')
    '.'        = @('Release\UT99\*.bat')
    'Help\UTron' = @('LICENSE.md', 'README.md', 'docs\*.md')
}
# The root README is canonical; docs\README.md is a copy of it.
$Exclude = @('docs\README.md')
if ($IncludeRecovery) {
    $Manifest['System'] += @('System\UTronRecovery.u', 'System\UTronRecovery.int')
}

Write-Host "UTron Release Packaging Utility (v$Version)" -ForegroundColor Cyan

$ReleaseName = "UTron-Release-$Version"
$TempDir = Join-Path ([IO.Path]::GetTempPath()) ("$ReleaseName-" + [guid]::NewGuid().ToString('N'))
$ZipOutput = Join-Path $OutputDir "$ReleaseName.zip"
New-Item -ItemType Directory -Path $TempDir | Out-Null

try {
    foreach ($target in $Manifest.Keys) {
        $destDir = if ($target -eq '.') { $TempDir } else { Join-Path $TempDir $target }
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        foreach ($pattern in $Manifest[$target]) {
            $files = @(Get-ChildItem -Path (Join-Path $ProjectRoot $pattern) -File -ErrorAction SilentlyContinue |
                Where-Object { $Exclude -notcontains $_.FullName.Substring($ProjectRoot.Length + 1) })
            if ($files.Count -eq 0) { throw "Manifest entry matched no files: $pattern" }
            foreach ($file in $files) {
                $dest = Join-Path $destDir $file.Name
                if (Test-Path -LiteralPath $dest) { throw "Two manifest entries write the same file: $dest" }
                Copy-Item -LiteralPath $file.FullName -Destination $dest
            }
            Write-Host ("  {0,-28} -> {1} ({2} file(s))" -f $pattern, $target, $files.Count)
        }
    }

    $sums = Get-ChildItem -Path $TempDir -Recurse -File | Sort-Object FullName | ForEach-Object {
        $rel = $_.FullName.Substring($TempDir.Length + 1)
        "{0}  {1}" -f (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $rel
    }
    Set-Content -Path (Join-Path $TempDir 'SHA256SUMS.txt') -Value $sums -Encoding ASCII

    if (!(Test-Path -LiteralPath $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null }
    if (Test-Path $ZipOutput) { Remove-Item $ZipOutput -Force }
    Compress-Archive -Path "$TempDir\*" -DestinationPath $ZipOutput -CompressionLevel Optimal
}
finally {
    Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue
}

$SizeMB = [math]::Round((Get-Item $ZipOutput).Length / 1MB, 2)
Write-Host "Package generated: $ZipOutput ($SizeMB MB, $($sums.Count) files)" -ForegroundColor Green