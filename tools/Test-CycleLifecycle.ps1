param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [ValidateRange(1024, 65533)]
    [int]$Port = 17977
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$workspacePath = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($workspacePath.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $workspacePath.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'The validation workspace must be outside the project and engine trees.'
    }
}
if (Test-Path -LiteralPath $workspacePath) {
    throw 'Use a new validation workspace; existing paths will not be overwritten.'
}
$system = Join-Path $workspacePath 'System'
$classes = Join-Path $workspacePath 'UTronCycleCheck\Classes'
New-Item -ItemType Directory -Path $system, $classes | Out-Null
foreach ($filter in @('ucc.exe', '*.dll', '*.u', '*.int', 'Default.ini', 'User.ini')) {
    Get-ChildItem -LiteralPath (Join-Path $engine 'System') -File -Filter $filter |
        Copy-Item -Destination $system
}
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.u' |
    Where-Object { $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
$localized = Join-Path $engine 'SystemLocalized'
if (Test-Path -LiteralPath $localized) {
    Copy-Item -LiteralPath $localized -Destination $workspacePath -Recurse
}

$pawnSource = Join-Path $project 'UTron\Classes\CyclePawn.uc'
$source = Get-Content -Raw -LiteralPath $pawnSource
# Validate gameplay against existing binary assets, not the incomplete full art tree.
$source = [regex]::Replace($source, '(?m)^#exec(?! OBJ LOAD)[^\r\n]*', '')
[IO.File]::WriteAllText((Join-Path $classes 'CyclePawn.uc'), $source, [Text.Encoding]::ASCII)
$textures = Join-Path $workspacePath 'Textures'
New-Item -ItemType Directory -Path $textures | Out-Null
foreach ($texture in @('UTronPawnSkins.utx', 'UTronPawns.utx', 'UTronDiscs.utx')) {
    Copy-Item -LiteralPath (Join-Path $project "Textures\$texture") -Destination $textures
}
Copy-Item -LiteralPath (Join-Path $project 'UTron\Classes\CycleBaton.uc') -Destination $classes
$models = Join-Path $workspacePath 'UTronCycleCheck\Models'
New-Item -ItemType Directory -Path $models | Out-Null
foreach ($model in @('CycleBatonRod_a.3d', 'CycleBatonRod_d.3d')) {
    Copy-Item -LiteralPath (Join-Path $project "UTron\Models\$model") -Destination $models
}
Copy-Item -LiteralPath (Join-Path $project 'UTron\Classes\UTronDevInventory.uc') -Destination $classes
foreach ($fixture in @('CycleLifecycleTest.uc', 'CycleMountBlocker.uc')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "unrealscript\$fixture") -Destination $classes
}

$ini = Get-Content -Raw -LiteralPath (Join-Path $engine 'System\Default.ini')
if (!$ini.Contains('Paths=../Music/*.umx') -or !$ini.Contains('[Editor.EditorEngine]')) {
    throw 'Unsupported Default.ini layout; cannot safely construct the validation configuration.'
}
$ini = [regex]::Replace($ini, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$ini = [regex]::Replace($ini, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
$paths = "`r`nPaths=$project\Textures\*.utx`r`nPaths=$project\Sounds\*.uax`r`nPaths=$project\Music\*.umx" +
    "`r`nPaths=$engine\Textures\*.utx`r`nPaths=$engine\Sounds\*.uax" +
    "`r`nPaths=$engine\Music\*.umx`r`nPaths=$engine\Maps\*.unr`r`n"
$ini = $ini.Replace('Paths=../Music/*.umx', 'Paths=../Music/*.umx' + $paths)
$packages = "`r`nEditPackages=Core`r`nEditPackages=Engine`r`nEditPackages=UnrealShare" +
    "`r`nEditPackages=UnrealI`r`nEditPackages=Botpack`r`nEditPackages=UTron" +
    "`r`nEditPackages=UTronCycleCheck`r`n"
$ini = $ini.Replace('[Editor.EditorEngine]', '[Editor.EditorEngine]' + $packages)
$iniPath = Join-Path $system 'CycleCheck.ini'
[IO.File]::WriteAllText($iniPath, $ini, [Text.Encoding]::ASCII)

$compileLog = Join-Path $workspacePath 'compile-console.log'
Push-Location $system
try {
    & (Join-Path $system 'ucc.exe') Editor.MakeCommandlet INI=CycleCheck.ini -nohomedir *> $compileLog
    $compileExit = $LASTEXITCODE
}
finally {
    Pop-Location
}
$compileText = Get-Content -Raw -LiteralPath $compileLog
$success = [regex]::Match($compileText, 'Success - 0 error\(s\), (\d+) warnings')
if ($compileExit -ne 0 -or !$success.Success -or $compileText -match 'ExecWarning' -or
    !(Test-Path -LiteralPath (Join-Path $system 'UTronCycleCheck.u'))) {
    Get-Content -LiteralPath $compileLog -Tail 30
    throw "Compilation failed. Evidence retained in $workspacePath"
}

$consoleLog = Join-Path $workspacePath 'runtime-console.log'
$errorLog = Join-Path $workspacePath 'runtime-errors.log'
$arguments = "server DM-Morbias][?game=Botpack.DeathMatchPlus" +
    "?mutator=UTronCycleCheck.CycleLifecycleTest?port=$Port" +
    ' INI=CycleCheck.ini LOG=CycleRuntime.log -nohomedir -lanplay -MULTIHOME=127.0.0.1'
$process = Start-Process -FilePath (Join-Path $system 'ucc.exe') -WorkingDirectory $system `
    -ArgumentList $arguments -PassThru -RedirectStandardOutput $consoleLog `
    -RedirectStandardError $errorLog
$runtimeText = ''
try {
    $deadline = (Get-Date).AddSeconds(35)
    do {
        Start-Sleep -Milliseconds 250
        $process.Refresh()
        if (Test-Path -LiteralPath $consoleLog) {
            $runtimeText = Get-Content -Raw -LiteralPath $consoleLog
            if ($runtimeText -match '\[CYCLE TEST\] RESULT:') {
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

$result = [regex]::Match($runtimeText, '\[CYCLE TEST\] RESULT: PASS; checks=(\d+); cycles=20')
if ($runtimeText -notmatch "TcpNetDriver on port $Port") {
    throw "The isolated test server did not bind the requested port. Evidence: $consoleLog"
}
$report = [ordered]@{
    scope = 'Authority-side cycle gameplay fixture; not a full UTron rebuild or client/visual qualification'
    source_sha256 = [ordered]@{
        CyclePawn = (Get-FileHash -LiteralPath $pawnSource -Algorithm SHA256).Hash
        CycleBaton = (Get-FileHash -LiteralPath (Join-Path $project 'UTron\Classes\CycleBaton.uc') -Algorithm SHA256).Hash
        UTronDevInventory = (Get-FileHash -LiteralPath (Join-Path $project 'UTron\Classes\UTronDevInventory.uc') -Algorithm SHA256).Hash
    }
    compiled_with_existing_assets = $true
    object_resolution_warnings = $false
    compile_errors = 0
    compile_warnings = [int]$success.Groups[1].Value
    runtime_pass = $result.Success
    runtime_checks = 0
    mount_dismount_cycles = 20
    client_replication_verified = $false
    visual_qualification = $false
    release_ready = $false
}
if ($result.Success) {
    $report.runtime_checks = [int]$result.Groups[1].Value
}
$reportPath = Join-Path $workspacePath 'cycle-validation.json'
[IO.File]::WriteAllText($reportPath, ($report | ConvertTo-Json -Depth 4), [Text.Encoding]::UTF8)
if (!$result.Success -or $runtimeText -match '\[CYCLE TEST\] FAIL:' -or
    $runtimeText -match 'ScriptWarning:.*(CyclePawn|CycleBaton)|Accessed None') {
    Get-Content -LiteralPath $consoleLog -Tail 30
    throw "Runtime fixture failed or timed out. Evidence retained in $workspacePath"
}
$result.Value
"Report: $reportPath"
