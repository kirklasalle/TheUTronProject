<#
.SYNOPSIS
    Publishes local wiki\*.md pages to the GitHub repository's .wiki.git remote.
.DESCRIPTION
    Clones the GitHub Wiki remote into an isolated temporary directory under
    C:\UTronWork, mirrors wiki\*.md, commits any changes, and pushes to GitHub.
    Note: GitHub only creates the server-side .wiki.git repository after the repo
    is Public (or Team+) AND the first wiki page has been saved once via the Web UI.
#>
param(
    [string]$WikiRemote = 'https://github.com/kirklasalle/TheUTronProject.wiki.git',
    [string]$WorkspaceBase = 'C:\UTronWork'
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$wikiSource = Join-Path $project 'wiki'
$pages = @(Get-ChildItem -LiteralPath $wikiSource -File -Filter '*.md' | Sort-Object Name)
if ($pages.Count -eq 0) {
    throw "No wiki Markdown files found in $wikiSource"
}

if (!(Test-Path -LiteralPath $WorkspaceBase)) {
    New-Item -ItemType Directory -Path $WorkspaceBase -Force | Out-Null
}
$stage = Join-Path $WorkspaceBase ('wiki-publish-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

git ls-remote $WikiRemote *> $null
if ($LASTEXITCODE -ne 0) {
    throw @"
GitHub Wiki git remote is not initialized yet at:
  $WikiRemote

One-time setup in GitHub Web UI:
  1. Ensure repository Settings -> Visibility is Public (or Wikis enabled on paid plan).
  2. Open https://github.com/kirklasalle/TheUTronProject/wiki and click 'Create the first page' -> 'Save Page'.
  3. Re-run .\tools\Publish-GitHubWiki.ps1
"@
}

git clone $WikiRemote $stage
if ($LASTEXITCODE -ne 0) {
    throw "Failed to clone wiki remote: $WikiRemote"
}

foreach ($p in $pages) {
    Copy-Item -LiteralPath $p.FullName -Destination (Join-Path $stage $p.Name) -Force
}

Push-Location $stage
try {
    git add -A
    $changes = git status --porcelain
    if ([string]::IsNullOrWhiteSpace(($changes | Out-String))) {
        Write-Host "Wiki is already up to date ($($pages.Count) pages)." -ForegroundColor Green
        return
    }
    git commit -m "Publish UTron Wiki suite ($($pages.Count) pages)"
    if ($LASTEXITCODE -ne 0) { throw 'git commit failed in wiki clone.' }
    git push origin HEAD
    if ($LASTEXITCODE -ne 0) { throw 'git push failed to wiki remote.' }
    Write-Host "Published $($pages.Count) Wiki pages to $WikiRemote" -ForegroundColor Green
}
finally {
    Pop-Location
}
