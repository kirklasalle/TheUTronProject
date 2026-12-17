<#
.SYNOPSIS
    Rebuilds every UTron UnrealScript package from repository source in an isolated workspace.
.DESCRIPTION
    Copies the engine's System folder and the project's package sources and
    content packages into a NEW workspace outside the project and engine trees,
    removes any prebuilt UTron packages from that copy, and runs UCC make.
    Nothing in the project or engine installation is modified.

    Writes build-report.json (errors, warnings, output hashes) to the workspace.
    Exit code is non-zero unless every package compiles with 0 errors.
.EXAMPLE
    .\tools\Test-FullBuild.ps1 -Workspace C:\UTronWork\build-01
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [string[]]$Packages = @('UTron', 'UTronMedia', 'UTronMenu', 'UTronBrowser', 'UTronRecovery'),
    [switch]$FailOnWarnings
)
# UT 469 asks interactively whether to downgrade 469-only superfields for v436 compatibility.
# The project targets 469, so keep the 469 superfield (N) and confirm saving (Y).

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$ws = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($ws.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $ws.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'The build workspace must be outside the project and engine trees.'
    }
}
if (Test-Path -LiteralPath $ws) { throw 'Use a new build workspace; existing paths will not be overwritten.' }

$system = Join-Path $ws 'System'
New-Item -ItemType Directory -Path $system | Out-Null
foreach ($filter in @('ucc.exe', '*.dll', '*.u', '*.int', 'Default.ini', 'User.ini')) {
    Get-ChildItem -LiteralPath (Join-Path $engine 'System') -File -Filter $filter | Copy-Item -Destination $system
}
if (Test-Path -LiteralPath (Join-Path $engine 'SystemLocalized')) {
    Copy-Item -LiteralPath (Join-Path $engine 'SystemLocalized') -Destination $ws -Recurse
}
# Third-party code packages the project ships alongside its own.
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.u' |
    Where-Object { $Packages -notcontains $_.BaseName -and $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
# UCC make skips packages that already exist, so no prebuilt UTron package may remain.
foreach ($name in $Packages + 'UTronRecovery') {
    Remove-Item -LiteralPath (Join-Path $system "$name.u") -ErrorAction SilentlyContinue
}
foreach ($pkg in $Packages) {
    Copy-Item -LiteralPath (Join-Path $project $pkg) -Destination (Join-Path $ws $pkg) -Recurse
}
foreach ($dir in @('Textures', 'Sounds', 'Music')) {
    Copy-Item -LiteralPath (Join-Path $project $dir) -Destination (Join-Path $ws $dir) -Recurse
}

$ini = Get-Content -Raw -LiteralPath (Join-Path $system 'Default.ini')
if (!$ini.Contains('[Editor.EditorEngine]') -or !$ini.Contains('[Core.System]')) {
    throw 'Unsupported Default.ini layout.'
}
$ini = [regex]::Replace($ini, '(?m)^Paths=[^\r\n]*\r?\n', '')
$paths = @('../System/*.u', '../Textures/*.utx', '../Sounds/*.uax', '../Music/*.umx',
    "$engine\Textures\*.utx", "$engine\Sounds\*.uax", "$engine\Music\*.umx") | ForEach-Object { "Paths=$_" }
$ini = $ini.Replace('[Core.System]', "[Core.System]`r`n" + ($paths -join "`r`n"))
$ini = [regex]::Replace($ini, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
# UTron packages are appended to the stock EditPackages list in build order.
$stock = [regex]::Matches($ini, '(?m)^EditPackages=(\S+)') | ForEach-Object { $_.Groups[1].Value }
$ini = [regex]::Replace($ini, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$edit = (@($stock) + $Packages | Select-Object -Unique) | ForEach-Object { "EditPackages=$_" }
$ini = $ini.Replace('[Editor.EditorEngine]', "[Editor.EditorEngine]`r`n" + ($edit -join "`r`n"))
[IO.File]::WriteAllText((Join-Path $system 'Build.ini'), $ini, [Text.Encoding]::ASCII)

$log = Join-Path $ws 'make-console.log'
Push-Location $system
try {
    (@('N', 'Y') * 50) -join "
" | & (Join-Path $system 'ucc.exe') make INI=Build.ini -nohomedir *> $log
    $exit = $LASTEXITCODE
}
finally { Pop-Location }

$text = Get-Content -Raw -LiteralPath $log
$summary = [regex]::Match($text, '(Success|Failure) - (\d+) error\(s\), (\d+) warnings')
$errors = @([regex]::Matches($text, '(?m)^.*(Error,|Critical error|ExecWarning)[^\r\n]*') | ForEach-Object { $_.Value.Trim() } |
    Select-Object -Unique -First 60)
$outputs = [ordered]@{}
foreach ($pkg in $Packages) {
    $u = Join-Path $system "$pkg.u"
    $outputs[$pkg] = if (Test-Path -LiteralPath $u) {
        [ordered]@{ bytes = (Get-Item $u).Length; sha256 = (Get-FileHash -LiteralPath $u -Algorithm SHA256).Hash }
    } else { $null }
}
$built = @($outputs.Values | Where-Object { $_ }).Count
$ok = $exit -eq 0 -and $summary.Success -and $summary.Groups[1].Value -eq 'Success' -and $built -eq $Packages.Count
if ($ok -and $FailOnWarnings -and [int]$summary.Groups[3].Value -gt 0) { $ok = $false }
$report = [ordered]@{
    scope = 'Full-source UCC make of UTron packages from repository source; compile only, no runtime qualification'
    project_head = (git -C $project rev-parse HEAD 2>$null)
    engine = $engine
    exit_code = $exit
    result = if ($summary.Success) { $summary.Groups[1].Value } else { 'NoSummary' }
    errors = if ($summary.Success) { [int]$summary.Groups[2].Value } else { $null }
    warnings = if ($summary.Success) { [int]$summary.Groups[3].Value } else { $null }
    packages_built = $built
    outputs = $outputs
    first_errors = $errors
    release_ready = $false
}
[IO.File]::WriteAllText((Join-Path $ws 'build-report.json'), ($report | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))
"Result: $($report.result); errors=$($report.errors); warnings=$($report.warnings); built $built/$($Packages.Count)"
$errors | Select-Object -First 15
"Report: $(Join-Path $ws 'build-report.json')"
if (!$ok) { exit 1 }
