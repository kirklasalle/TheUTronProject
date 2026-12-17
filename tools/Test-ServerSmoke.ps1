<#
.SYNOPSIS
    Boots a localhost-only dedicated server on each given map using packages from a Test-FullBuild workspace.
.DESCRIPTION
    Uses the workspace produced by Test-FullBuild.ps1 (its System folder holds the rebuilt UTron packages).
    Copies the requested maps into <workspace>\Maps, runs each for -Seconds with no master-server uplink,
    and scans the log for load failures, script errors and crashes. Writes smoke-report.json.
    This is a load/boot check, not gameplay or client qualification.
.EXAMPLE
    .\tools\Test-ServerSmoke.ps1 -Workspace C:\UTronWork\build-04 -Map 'DDA-UTron4-BETA1?game=UTron.UTronDDA'
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [Parameter(Mandatory = $true)]
    [string[]]$Map,
    [int]$Seconds = 20,
    [ValidateRange(1024, 65533)]
    [int]$Port = 17981,
    [switch]$UseProjectIni
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$ws = (Resolve-Path -LiteralPath $Workspace).Path
$system = Join-Path $ws 'System'
if (!(Test-Path (Join-Path $system 'Build.ini')) -or !(Test-Path (Join-Path $system 'UTron.u'))) {
    throw 'Workspace is not a completed Test-FullBuild workspace.'
}
$maps = Join-Path $ws 'Maps'
New-Item -ItemType Directory -Path $maps -Force | Out-Null
if ($UseProjectIni) {
    $engine = 'G:\UnrealTournament'
    $ini = Get-Content -Raw (Join-Path $project 'System\UTronProject.ini')
    $ini = [regex]::Replace($ini, '(?m)^Paths=[^\r\n]*\r?\n', '')
    $ini = [regex]::Replace($ini, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
    $projPaths = @('../System/*.u', '../Maps/*.unr', '../Textures/*.utx', '../Sounds/*.uax', '../Music/*.umx',
        "$engine\Textures\*.utx", "$engine\Sounds\*.uax", "$engine\Music\*.umx", "$engine\Maps\*.unr") | ForEach-Object { "Paths=$_" }
    $ini = $ini.Replace('[Core.System]', "[Core.System]`r`n" + ($projPaths -join "`r`n"))
} else {
    $ini = Get-Content -Raw (Join-Path $system 'Build.ini')
    if ($ini -notmatch 'Paths=\.\./Maps/\*\.unr') {
        $ini = $ini.Replace('[Core.System]', "[Core.System]`r`nPaths=../Maps/*.unr")
    }
}
[IO.File]::WriteAllText((Join-Path $system 'Smoke.ini'), $ini, [Text.Encoding]::ASCII)

$patterns = 'Failed to load|Can''t find|Accessed None|General protection fault|Critical error|Assertion failed|ScriptWarning|unresolved'
$results = @()
foreach ($entry in $Map) {
    $mapName = ($entry -split '\?')[0]
    $source = Join-Path $project "Maps\$mapName.unr"
    if (!(Test-Path -LiteralPath $source)) { throw "Map not found: $source" }
    Copy-Item -LiteralPath $source -Destination $maps -Force
    $log = Join-Path $ws "smoke-$mapName.log"
    $arguments = "server $($entry)?port=$Port INI=Smoke.ini LOG=Smoke-$mapName.log -nohomedir -lanplay -MULTIHOME=127.0.0.1"
    $p = Start-Process -FilePath (Join-Path $system 'ucc.exe') -WorkingDirectory $system -ArgumentList $arguments `
        -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    try {
        $deadline = (Get-Date).AddSeconds($Seconds)
        while (!$p.HasExited -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500; $p.Refresh() }
    }
    finally {
        $p.Refresh()
        $crashed = $p.HasExited
        if (!$p.HasExited) { Stop-Process -Id $p.Id -Force; $p.WaitForExit() }
    }
    $text = (Get-Content -Raw -LiteralPath $log) + (Get-Content -Raw -LiteralPath "$log.err" -ErrorAction SilentlyContinue)
    $issues = @([regex]::Matches($text, "(?m)^.*($patterns).*$") | ForEach-Object { $_.Value.Trim() } |
        Group-Object | ForEach-Object { "$($_.Count)x $($_.Name)" } | Select-Object -First 40)
    $started = $text -match "TcpNetDriver on port $Port" -or $text -match 'Game engine initialized'
    $results += [ordered]@{ map = $entry; started = $started; exited_early = $crashed; issues = $issues; log = $log }
    "{0}: started={1} exited_early={2} issues={3}" -f $entry, $started, $crashed, $issues.Count
    $issues | Select-Object -First 12 | ForEach-Object { "    $_" }
}
$report = [ordered]@{ scope = 'Dedicated-server boot/load smoke test with rebuilt packages; not gameplay or client qualification'; results = $results }
[IO.File]::WriteAllText((Join-Path $ws 'smoke-report.json'), ($report | ConvertTo-Json -Depth 5), (New-Object Text.UTF8Encoding $false))
if (@($results | Where-Object { !$_.started -or $_.exited_early }).Count) { exit 1 }
