param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament2004'
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$ws = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($ws.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $ws.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'The UT2004 build workspace must be outside the project and engine trees.'
    }
}
if (Test-Path -LiteralPath $ws) {
    throw 'Use a new UT2004 build workspace; existing paths will not be overwritten.'
}

$system = Join-Path $ws 'System'
New-Item -ItemType Directory -Path $system | Out-Null
Copy-Item -Path (Join-Path $engine 'System\*') -Destination $system -Recurse -Force
Remove-Item -LiteralPath (Join-Path $system 'UTron2004.u'), (Join-Path $system 'UTron2004.ucl') -ErrorAction SilentlyContinue
Copy-Item -LiteralPath (Join-Path $project 'UTron2004') -Destination (Join-Path $ws 'UTron2004') -Recurse

$baseIni = Join-Path $engine 'System\Default.ini'
if (!(Test-Path -LiteralPath $baseIni)) {
    $baseIni = Join-Path $engine 'System\UT2004.ini'
}
$ini = Get-Content -Raw -LiteralPath $baseIni
if (!$ini.Contains('[Editor.EditorEngine]') -or !$ini.Contains('[Core.System]')) {
    throw 'Unsupported UT2004 INI layout.'
}
$ini = [regex]::Replace($ini, '(?m)^Paths=[^\r\n]*\r?\n', '')
$paths = @(
    '../System/*.u',
    "$engine\Animations\*.ukx",
    "$engine\StaticMeshes\*.usx",
    "$engine\Textures\*.utx",
    "$engine\Sounds\*.uax",
    "$engine\Music\*.umx",
    "$engine\Maps\*.ut2",
    "$engine\KarmaData\*.ka"
) | ForEach-Object { "Paths=$_" }
$ini = $ini.Replace('[Core.System]', "[Core.System]`r`n" + ($paths -join "`r`n"))

$stock = [regex]::Matches($ini, '(?m)^EditPackages=(\S+)') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -ne 'UTron2004' }
$ini = [regex]::Replace($ini, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$edit = (@($stock) + 'UTron2004' | Select-Object -Unique) | ForEach-Object { "EditPackages=$_" }
$ini = $ini.Replace('[Editor.EditorEngine]', "[Editor.EditorEngine]`r`n" + ($edit -join "`r`n"))
$iniPath = Join-Path $system 'Build2004.ini'
[IO.File]::WriteAllText($iniPath, $ini, [Text.Encoding]::ASCII)

$makeLog = Join-Path $ws 'make2004-console.log'
$uclLog = Join-Path $ws 'exportcache-console.log'
Push-Location $system
try {
    & (Join-Path $system 'UCC.exe') make "-INI=Build2004.ini" "-nohomedir" *> $makeLog
    $makeExit = $LASTEXITCODE
    if ($makeExit -eq 0 -and (Test-Path -LiteralPath (Join-Path $system 'UTron2004.u'))) {
        & (Join-Path $system 'UCC.exe') exportcache UTron2004.u "-INI=Build2004.ini" "-nohomedir" *> $uclLog
        $uclExit = $LASTEXITCODE
    }
    else {
        $uclExit = 1
    }
}
finally { Pop-Location }

$makeText = Get-Content -Raw -LiteralPath $makeLog
$summary = [regex]::Match($makeText, '(Success|Failure) - (\d+) error\(s\), (\d+) warning\(s\)')
$uPath = Join-Path $system 'UTron2004.u'
$uclPath = Join-Path $system 'UTron2004.ucl'
$ok = $makeExit -eq 0 -and $summary.Success -and $summary.Groups[1].Value -eq 'Success' -and (Test-Path $uPath) -and (Test-Path $uclPath)

$report = [ordered]@{
    scope = 'Isolated UT2004 UCC make and exportcache for UTron2004'
    engine = $engine
    exit_code = $makeExit
    exportcache_exit_code = $uclExit
    result = if ($summary.Success) { $summary.Groups[1].Value } else { 'NoSummary' }
    errors = if ($summary.Success) { [int]$summary.Groups[2].Value } else { $null }
    warnings = if ($summary.Success) { [int]$summary.Groups[3].Value } else { $null }
    u_bytes = if (Test-Path $uPath) { (Get-Item $uPath).Length } else { 0 }
    u_sha256 = if (Test-Path $uPath) { (Get-FileHash -LiteralPath $uPath -Algorithm SHA256).Hash } else { $null }
    ucl_bytes = if (Test-Path $uclPath) { (Get-Item $uclPath).Length } else { 0 }
    ucl_sha256 = if (Test-Path $uclPath) { (Get-FileHash -LiteralPath $uclPath -Algorithm SHA256).Hash } else { $null }
}
$reportPath = Join-Path $ws 'build2004-report.json'
[IO.File]::WriteAllText($reportPath, ($report | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))

"Result: $($report.result); errors=$($report.errors); warnings=$($report.warnings); ucl_exit=$uclExit"
"Report: $reportPath"
if (!$ok) {
    Get-Content -LiteralPath $makeLog -Tail 30
    throw "UT2004 build failed. Evidence retained in $ws"
}
