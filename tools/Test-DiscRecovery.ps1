param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [string]$Map = 'UTron-JL-UTron-JaiLai-Beta',
    [ValidateRange(1024, 65533)]
    [int]$Port = 17997
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$workspacePath = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($workspacePath.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $workspacePath.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Use a validation workspace outside the project and installed engine.'
    }
}
if (Test-Path -LiteralPath $workspacePath) {
    throw 'Existing validation workspaces will not be overwritten.'
}
if ($Map -notmatch '^[A-Za-z0-9_\-\[\].]+$') {
    throw 'Map must be a package basename, not a URL or filesystem path.'
}
$system = Join-Path $workspacePath 'System'
$textures = Join-Path $workspacePath 'Textures'
$maps = Join-Path $workspacePath 'Maps'
$classes = Join-Path $workspacePath 'UTronRecoveryCheck\Classes'
New-Item -ItemType Directory -Path $system, $textures, $maps, $classes | Out-Null
foreach ($filter in @('ucc.exe', '*.dll', '*.u', '*.int', 'Default.ini', 'User.ini')) {
    Get-ChildItem -LiteralPath (Join-Path $engine 'System') -File -Filter $filter |
        Copy-Item -Destination $system
}
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.u' |
    Where-Object { $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
$existingRecovery = Join-Path $system 'UTronRecovery.u'
if (Test-Path -LiteralPath $existingRecovery) {
    Remove-Item -LiteralPath $existingRecovery
}
Copy-Item -LiteralPath (Join-Path $project 'UTronRecovery') -Destination $workspacePath -Recurse
$localized = Join-Path $engine 'SystemLocalized'
if (Test-Path -LiteralPath $localized) {
    Copy-Item -LiteralPath $localized -Destination $workspacePath -Recurse
}
Copy-Item -LiteralPath (Join-Path $project 'Textures\UTronDiscs.utx') -Destination $textures
$mapPath = Join-Path $project "Maps\$Map.unr"
if (!(Test-Path -LiteralPath $mapPath)) {
    $mapPath = Join-Path $engine "Maps\$Map.unr"
}
if (!(Test-Path -LiteralPath $mapPath)) {
    throw "Map not found in project or engine Maps directories: $Map.unr"
}
Copy-Item -LiteralPath $mapPath -Destination $maps
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'unrealscript\DiscRecoveryTest.uc') -Destination $classes
$ini = Get-Content -Raw -LiteralPath (Join-Path $engine 'System\Default.ini')
if (!$ini.Contains('Paths=../Music/*.umx') -or !$ini.Contains('[Editor.EditorEngine]')) {
    throw 'Unsupported engine INI layout.'
}
$ini = [regex]::Replace($ini, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$ini = [regex]::Replace($ini, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
$paths = "`r`nPaths=../Maps/*.unr`r`nPaths=$project\Textures\*.utx`r`nPaths=$project\Sounds\*.uax`r`nPaths=$project\Music\*.umx" +
    "`r`nPaths=$engine\Textures\*.utx`r`nPaths=$engine\Sounds\*.uax" +
    "`r`nPaths=$engine\Music\*.umx`r`nPaths=$engine\Maps\*.unr`r`n"
$ini = $ini.Replace('Paths=../Music/*.umx', 'Paths=../Music/*.umx' + $paths)
$packages = "`r`nEditPackages=Core`r`nEditPackages=Engine`r`nEditPackages=UnrealShare" +
    "`r`nEditPackages=UnrealI`r`nEditPackages=Botpack`r`nEditPackages=UTron" +
    "`r`nEditPackages=UTronRecovery`r`nEditPackages=UTronRecoveryCheck`r`n"
$ini = $ini.Replace('[Editor.EditorEngine]', '[Editor.EditorEngine]' + $packages)
[IO.File]::WriteAllText((Join-Path $system 'Recovery.ini'), $ini, [Text.Encoding]::ASCII)
$compileLog = Join-Path $workspacePath 'compile-console.log'
Push-Location $system
try {
    & (Join-Path $system 'ucc.exe') Editor.MakeCommandlet INI=Recovery.ini -nohomedir *> $compileLog
    $compileExit = $LASTEXITCODE
}
finally {
    Pop-Location
}
$compileText = Get-Content -Raw -LiteralPath $compileLog
if ($compileExit -ne 0 -or $compileText -notmatch 'Success - 0 error\(s\), 0 warnings' -or
    $compileText -match 'ExecWarning|Reducing NumFrames') {
    Get-Content -LiteralPath $compileLog -Tail 30
    throw 'Recovered mesh/test compilation failed; evidence retained.'
}
$console = Join-Path $workspacePath 'runtime-console.log'
$arguments = "server $Map`?game=UTron.UTronDOT" +
    "?mutator=UTronRecoveryCheck.DiscRecoveryTest?port=$Port" +
    ' INI=Recovery.ini -nohomedir -lanplay -MULTIHOME=127.0.0.1'
$process = Start-Process -FilePath (Join-Path $system 'ucc.exe') -WorkingDirectory $system `
    -ArgumentList $arguments -PassThru -RedirectStandardOutput $console `
    -RedirectStandardError (Join-Path $workspacePath 'runtime-errors.log')
try {
    $deadline = (Get-Date).AddSeconds(180)
    do {
        Start-Sleep -Milliseconds 250
        $process.Refresh()
        $text = Get-Content -Raw -LiteralPath $console
        if ($text -match '\[DISC TEST\] RESULT:') {
            break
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
$result = [regex]::Match($text, '\[DISC TEST\] RESULT: checks=(\d+); failures=0; cycles=20')
if (!$result.Success -or $text -notmatch "TcpNetDriver on port $Port" -or
    $text -match '(RestoredDiscFlying|BetaRestoration)[^\r\n]*Accessed None') {
    throw "Disc regression failed; inspect $console"
}
$report = [ordered]@{
    map = $Map
    checks = [int]$result.Groups[1].Value
    throw_return_block_cycles = 20
    compile_errors = 0
    compile_warnings = 0
    recovery_package_sha256 = (Get-FileHash -LiteralPath $existingRecovery -Algorithm SHA256).Hash
    source_sha256 = @{}
    primary_package_sha256 = (Get-FileHash -LiteralPath (Join-Path $system 'UTron.u') -Algorithm SHA256).Hash
    map_sha256 = (Get-FileHash -LiteralPath $mapPath -Algorithm SHA256).Hash
    runtime_accessed_none_warnings = @([regex]::Matches($text, '[^\r\n]*Accessed None[^\r\n]*') |
        ForEach-Object { $_.Value })
    scope = 'Authority-side native animation/flight/inventory checks; not client-rendering or network certification.'
}
Get-ChildItem -LiteralPath (Join-Path $project 'UTronRecovery') -File -Recurse |
    ForEach-Object {
        $relative = $_.FullName.Substring($project.Length + 1)
        $report.source_sha256[$relative] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
$report | ConvertTo-Json -Depth 4 |
    Set-Content -LiteralPath (Join-Path $workspacePath 'disc-validation.json') -Encoding UTF8
$report | ConvertTo-Json -Depth 4
