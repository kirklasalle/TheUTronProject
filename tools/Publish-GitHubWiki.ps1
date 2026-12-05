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
    [string]$RepoSlug = 'kirklasalle/TheUTronProject',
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

try {
    $repoInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/$RepoSlug" -TimeoutSec 10
    Write-Host ("GitHub Repo Status -> visibility={0}; has_wiki={1}" -f $repoInfo.visibility, $repoInfo.has_wiki) -ForegroundColor Cyan
    if (-not $repoInfo.has_wiki) {
        throw @"
GitHub Wikis feature is currently DISABLED (has_wiki=false) on https://github.com/$RepoSlug.

Enable Wikis & create the initial server-side Wiki repo:
  1. Open https://github.com/$RepoSlug/settings -> Features -> check [x] Wikis.
  2. Open https://github.com/$RepoSlug/wiki -> click 'Create the first page' -> 'Save Page'.
  3. Re-run .\tools\Publish-GitHubWiki.ps1
"@
    }
}
catch [System.Net.WebException] {
    Write-Warning "Skipping GitHub API pre-check ($($_.Exception.Message)); falling back to git ls-remote."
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
  1. Ensure https://github.com/$RepoSlug/settings -> Features -> [x] Wikis is checked.
  2. Open https://github.com/$RepoSlug/wiki and click 'Create the first page' -> 'Save Page'.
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
