param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [ValidateRange(1024, 65533)]
    [int]$Port = 17985
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$ws = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($ws.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $ws.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'The validation workspace must be outside the project and engine trees.'
    }
}
if (Test-Path -LiteralPath $ws) {
    throw 'Use a new validation workspace; existing paths will not be overwritten.'
}

$system = Join-Path $ws 'System'
$classes = Join-Path $ws 'UTronRDBench\Classes'
New-Item -ItemType Directory -Path $system, $classes | Out-Null

foreach ($filter in @('ucc.exe', '*.dll', '*.u', '*.int', 'Default.ini', 'User.ini')) {
    Get-ChildItem -LiteralPath (Join-Path $engine 'System') -File -Filter $filter | Copy-Item -Destination $system
}
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.u' |
    Where-Object { $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
if (Test-Path -LiteralPath (Join-Path $engine 'SystemLocalized')) {
    Copy-Item -LiteralPath (Join-Path $engine 'SystemLocalized') -Destination $ws -Recurse
}
foreach ($fixture in @('GPBenchMaster.uc', 'GPBenchTest.uc', 'LivingGridBenchTest.uc')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "unrealscript\$fixture") -Destination $classes
}

$ini = Get-Content -Raw -LiteralPath (Join-Path $engine 'System\Default.ini')
if (!$ini.Contains('Paths=../Music/*.umx') -or !$ini.Contains('[Editor.EditorEngine]')) {
    throw 'Unsupported Default.ini layout.'
}
$ini = [regex]::Replace($ini, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$ini = [regex]::Replace($ini, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
$paths = "`r`nPaths=$project\Textures\*.utx`r`nPaths=$project\Sounds\*.uax`r`nPaths=$project\Music\*.umx" +
    "`r`nPaths=$engine\Textures\*.utx`r`nPaths=$engine\Sounds\*.uax" +
    "`r`nPaths=$engine\Music\*.umx`r`nPaths=$engine\Maps\*.unr`r`n"
$ini = $ini.Replace('Paths=../Music/*.umx', 'Paths=../Music/*.umx' + $paths)
$packages = "`r`nEditPackages=Core`r`nEditPackages=Engine`r`nEditPackages=UnrealShare" +
    "`r`nEditPackages=UnrealI`r`nEditPackages=Botpack`r`nEditPackages=UTron" +
    "`r`nEditPackages=UTronRDBench`r`n"
$ini = $ini.Replace('[Editor.EditorEngine]', '[Editor.EditorEngine]' + $packages)
[IO.File]::WriteAllText((Join-Path $system 'RDBench.ini'), $ini, [Text.Encoding]::ASCII)

$compileLog = Join-Path $ws 'compile-console.log'
Push-Location $system
try {
    & (Join-Path $system 'ucc.exe') Editor.MakeCommandlet INI=RDBench.ini -nohomedir *> $compileLog
    $compileExit = $LASTEXITCODE
}
finally { Pop-Location }

$compileText = Get-Content -Raw -LiteralPath $compileLog
$success = [regex]::Match($compileText, 'Success - 0 error\(s\), (\d+) warnings')
if ($compileExit -ne 0 -or !$success.Success -or !(Test-Path -LiteralPath (Join-Path $system 'UTronRDBench.u'))) {
    Get-Content -LiteralPath $compileLog -Tail 30
    throw "R&D benchmark compilation failed. Evidence retained in $ws"
}

$consoleLog = Join-Path $ws 'runtime-console.log'
$errorLog = Join-Path $ws 'runtime-errors.log'
$arguments = "server DM-Morbias][?game=Botpack.DeathMatchPlus" +
    "?mutator=UTronRDBench.GPBenchTest,UTronRDBench.LivingGridBenchTest?port=$Port" +
    ' INI=RDBench.ini LOG=RDBenchRuntime.log -nohomedir -lanplay -MULTIHOME=127.0.0.1'
$process = Start-Process -FilePath (Join-Path $system 'ucc.exe') -WorkingDirectory $system `
    -ArgumentList $arguments -PassThru -RedirectStandardOutput $consoleLog -RedirectStandardError $errorLog
$runtimeText = ''
try {
    $deadline = (Get-Date).AddSeconds(35)
    do {
        Start-Sleep -Milliseconds 250
        $process.Refresh()
        if (Test-Path -LiteralPath $consoleLog) {
            $runtimeText = Get-Content -Raw -LiteralPath $consoleLog
            if ($runtimeText -match '\[GP BENCH\] RESULT:' -and $runtimeText -match '\[CA BENCH\] RESULT:') {
                break
            }
        }
    } while (!$process.HasExited -and (Get-Date) -lt $deadline)
}
finally {
    $process.Refresh()
    if (!$process.HasExited) {
        Stop-Process -Id $process.Id -Force
        $process.WaitForExit()
    }
}

$gpMatch = [regex]::Match($runtimeText, '\[GP BENCH\] RESULT: PASS; checks=(\d+); failures=0')
$caMatch = [regex]::Match($runtimeText, '\[CA BENCH\] RESULT: PASS; checks=(\d+); failures=0')
$anWarnings = @([regex]::Matches($runtimeText, '[^\r\n]*(GPnode|GPMaster|GPTlookAhead|lifetile|LifeTileClock|diffuser)[^\r\n]*Accessed None[^\r\n]*') |
    ForEach-Object { $_.Value.Trim() })

$report = [ordered]@{
    scope = 'Headless R&D verification benchmarks for GP Bots (NOV-04) and Living Grid Conway CA (NOV-05)'
    compile_errors = 0
    compile_warnings = [int]$success.Groups[1].Value
    gp_pass = $gpMatch.Success
    gp_checks = if ($gpMatch.Success) { [int]$gpMatch.Groups[1].Value } else { 0 }
    ca_pass = $caMatch.Success
    ca_checks = if ($caMatch.Success) { [int]$caMatch.Groups[1].Value } else { 0 }
    accessed_none_warnings = $anWarnings
    release_ready = $false
}
$reportPath = Join-Path $ws 'rd-bench-report.json'
[IO.File]::WriteAllText($reportPath, ($report | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))

if (!$gpMatch.Success -or !$caMatch.Success -or $anWarnings.Count -gt 0 -or
    $runtimeText -match '\[(GP|CA) BENCH\] RESULT: FAIL') {
    Get-Content -LiteralPath $consoleLog -Tail 40
    throw "R&D benchmarks failed. Evidence retained in $ws"
}

"GP: $($gpMatch.Value)"
"CA: $($caMatch.Value)"
"Report: $reportPath"
