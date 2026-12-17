param(
    [Parameter(Mandatory = $true)]
    [string]$Workspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [ValidateRange(1024, 65533)]
    [int]$Port = 17988,
    [int]$SoakSeconds = 18
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$engine = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\')
$ws = [IO.Path]::GetFullPath($Workspace).TrimEnd('\')
foreach ($protected in @($project, $engine)) {
    if ($ws.Equals($protected, [StringComparison]::OrdinalIgnoreCase) -or
        $ws.StartsWith($protected + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'The soak workspace must be outside the project and engine trees.'
    }
}
if (Test-Path -LiteralPath $ws) {
    throw 'Use a new soak workspace; existing paths will not be overwritten.'
}

$system = Join-Path $ws 'System'
$maps = Join-Path $ws 'Maps'
$help = Join-Path $ws 'Help'
$textures = Join-Path $ws 'Textures'
$classes = Join-Path $ws 'UTronNetSoak\Classes'
New-Item -ItemType Directory -Path $system, $maps, $help, $textures, $classes | Out-Null

foreach ($filter in @('UnrealTournament.exe', 'ucc.exe', '*.dll', '*.u', '*.int', 'Default.ini', 'User.ini')) {
    Get-ChildItem -LiteralPath (Join-Path $engine 'System') -File -Filter $filter | Copy-Item -Destination $system
}
Get-ChildItem -LiteralPath (Join-Path $engine 'Help') -File -Filter '*.bmp' -ErrorAction SilentlyContinue | Copy-Item -Destination $help
if (Test-Path -LiteralPath (Join-Path $engine 'Maps\Entry.unr')) {
    Copy-Item -LiteralPath (Join-Path $engine 'Maps\Entry.unr') -Destination $maps
}
if (Test-Path -LiteralPath (Join-Path $engine 'Textures\Palettes.utx')) {
    Copy-Item -LiteralPath (Join-Path $engine 'Textures\Palettes.utx') -Destination $textures
}
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.u' |
    Where-Object { $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
Get-ChildItem -LiteralPath (Join-Path $project 'System') -File -Filter '*.int' |
    Where-Object { $_.BaseName -ne 'UTronRecovery' } |
    Copy-Item -Destination $system -Force
if (Test-Path -LiteralPath (Join-Path $engine 'SystemLocalized')) {
    Copy-Item -LiteralPath (Join-Path $engine 'SystemLocalized') -Destination $ws -Recurse
}
Copy-Item -LiteralPath (Join-Path $project 'Maps\UTron-LC-LightCycleGrid.unr') -Destination $maps
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'unrealscript\IOPortHarness.uc') -Destination $classes
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'unrealscript\NetplaySoakTest.uc') -Destination $classes

$buildIni = Get-Content -Raw -LiteralPath (Join-Path $engine 'System\Default.ini')
$buildIni = [regex]::Replace($buildIni, '(?m)^EditPackages=[^\r\n]*\r?\n', '')
$buildIni = [regex]::Replace($buildIni, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')
$paths = "`r`nPaths=../Maps/*.unr`r`nPaths=$project\Textures\*.utx`r`nPaths=$project\Sounds\*.uax`r`nPaths=$project\Music\*.umx" +
    "`r`nPaths=$engine\Textures\*.utx`r`nPaths=$engine\Sounds\*.uax`r`nPaths=$engine\Music\*.umx`r`nPaths=$engine\Maps\*.unr`r`n"
$buildIni = $buildIni.Replace('Paths=../Music/*.umx', 'Paths=../Music/*.umx' + $paths)
$packages = "`r`nEditPackages=Core`r`nEditPackages=Engine`r`nEditPackages=UnrealShare`r`nEditPackages=UnrealI`r`nEditPackages=Botpack`r`nEditPackages=UTron`r`nEditPackages=UTronNetSoak`r`n"
$buildIni = $buildIni.Replace('[Editor.EditorEngine]', '[Editor.EditorEngine]' + $packages)
[IO.File]::WriteAllText((Join-Path $system 'NetSoakServer.ini'), $buildIni, [Text.Encoding]::ASCII)

$compileLog = Join-Path $ws 'compile-console.log'
Push-Location $system
try {
    & (Join-Path $system 'ucc.exe') Editor.MakeCommandlet INI=NetSoakServer.ini -nohomedir *> $compileLog
    $compileExit = $LASTEXITCODE
}
finally { Pop-Location }

$compileText = Get-Content -Raw -LiteralPath $compileLog
$success = [regex]::Match($compileText, 'Success - 0 error\(s\), (\d+) warnings')
if ($compileExit -ne 0 -or !$success.Success -or !(Test-Path -LiteralPath (Join-Path $system 'UTronNetSoak.u'))) {
    Get-Content -LiteralPath $compileLog -Tail 30
    throw "Netplay soak fixture compilation failed. Evidence retained in $ws"
}

# Add ServerPackages to Server INI
$srvIni = $buildIni -replace '\[Engine\.GameEngine\]', "[Engine.GameEngine]`r`nServerPackages=UTron`r`nServerPackages=UTronMedia`r`nServerPackages=UTronMenu`r`nServerPackages=TronSkins`r`nServerPackages=SarkSkins`r`nServerPackages=FlynnSkins`r`nServerPackages=GuardSkins"
[IO.File]::WriteAllText((Join-Path $system 'NetSoakServer.ini'), $srvIni, [Text.Encoding]::ASCII)

# Build isolated windowed client INIs from UTronProject.ini
$baseClientIni = Get-Content -Raw -LiteralPath (Join-Path $project 'System\UTronProject.ini')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^(Paths|LangPaths)=[^\r\n]*\r?\n', '')
$baseClientIni = $baseClientIni.Replace('[Core.System]', "[Core.System]`r`nPaths=../System/*.u" + $paths + "`r`nLangPaths=../SystemLocalized/<lang>/*.<lang>`r`nLangPaths=../System/*.<lang>")
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^GameRenderDevice=.*$', 'GameRenderDevice=SoftDrv.SoftwareRenderDevice')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^WindowedRenderDevice=.*$', 'WindowedRenderDevice=SoftDrv.SoftwareRenderDevice')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^RenderDevice=.*$', 'RenderDevice=SoftDrv.SoftwareRenderDevice')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^StartupFullscreen=.*$', 'StartupFullscreen=False')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^WindowedViewportX=.*$', 'WindowedViewportX=800')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^WindowedViewportY=.*$', 'WindowedViewportY=600')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^LocalMap=.*$', 'LocalMap=Entry.unr')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^Map=.*$', 'Map=Entry.unr')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^UseSound=.*$', 'UseSound=False')
$baseClientIni = [regex]::Replace($baseClientIni, '(?m)^ServerActors=IpServer\.UdpServerUplink[^\r\n]*\r?\n', '')

for ($c = 1; $c -le 2; $c++) {
    $cRoot = Join-Path $ws "Client$c"
    $cSys = Join-Path $cRoot 'System'
    $cMaps = Join-Path $cRoot 'Maps'
    $cHelp = Join-Path $cRoot 'Help'
    $cTex = Join-Path $cRoot 'Textures'
    New-Item -ItemType Directory -Path $cSys, $cMaps, $cHelp, $cTex | Out-Null
    Get-ChildItem -LiteralPath $system -File | Where-Object { $_.Name -notlike 'NetSoak*' } | Copy-Item -Destination $cSys
    Get-ChildItem -LiteralPath $help -File | Copy-Item -Destination $cHelp
    Get-ChildItem -LiteralPath $maps -File | Copy-Item -Destination $cMaps
    Get-ChildItem -LiteralPath $textures -File | Copy-Item -Destination $cTex
    if (Test-Path -LiteralPath (Join-Path $ws 'SystemLocalized')) {
        Copy-Item -LiteralPath (Join-Path $ws 'SystemLocalized') -Destination $cRoot -Recurse
    }
    $cIni = $baseClientIni -replace '(?m)^Name=.*$', "Name=Program_$c"
    [IO.File]::WriteAllText((Join-Path $cSys "Client$c.ini"), $cIni, [Text.Encoding]::ASCII)
    Copy-Item -LiteralPath (Join-Path $engine 'System\User.ini') -Destination (Join-Path $cSys "User$c.ini") -Force
}

$srvLog = Join-Path $ws 'server-console.log'
$srvArgs = "server UTron-LC-LightCycleGrid.unr?game=UTron.LightCycleGame?mutator=UTronNetSoak.NetplaySoakTest?numbots=2?port=$Port INI=NetSoakServer.ini LOG=NetSoakServer.log -nohomedir -forcelogflush -lanplay -MULTIHOME=127.0.0.1"
$srvProc = Start-Process -FilePath (Join-Path $system 'ucc.exe') -WorkingDirectory $system `
    -ArgumentList $srvArgs -PassThru -RedirectStandardOutput $srvLog -RedirectStandardError (Join-Path $ws 'server-errors.log')

function Read-SharedText([string]$Path) {
    if (!(Test-Path -LiteralPath $Path)) { return '' }
    try {
        $fs = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        try {
            $sr = New-Object IO.StreamReader($fs)
            return $sr.ReadToEnd()
        }
        finally { $fs.Dispose() }
    }
    catch { return '' }
}

$activeClient = $null
try {
    $srvReady = $false
    $deadline = (Get-Date).AddSeconds(20)
    while (!$srvProc.HasExited -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 300
        $srvProc.Refresh()
        if (Test-Path -LiteralPath $srvLog) {
            $t = Read-SharedText $srvLog
            if ($t -match "TcpNetDriver on port $Port" -and $t -match '\[NETPLAY SOAK\] RESULT:') {
                $srvReady = $true
                break
            }
        }
    }

    if ($srvReady) {
        for ($c = 1; $c -le 2; $c++) {
            $cSys = Join-Path $ws "Client$c\System"
            $cLogPath = Join-Path $cSys "Client$c.log"
            Remove-Item -LiteralPath (Join-Path $cSys 'Running.ini') -Force -ErrorAction SilentlyContinue
            $activeClient = Start-Process -FilePath (Join-Path $cSys 'UnrealTournament.exe') -WorkingDirectory $cSys `
                -ArgumentList "127.0.0.1:$Port INI=Client$c.ini USERINI=User$c.ini LOG=Client$c.log -nohomedir -forcelogflush -nosound" -PassThru

            $soakDeadline = (Get-Date).AddSeconds($SoakSeconds)
            while ((Get-Date) -lt $soakDeadline) {
                Start-Sleep -Milliseconds 400
                $srvProc.Refresh(); $activeClient.Refresh()
                if ($srvProc.HasExited -or $activeClient.HasExited) {
                    break
                }
                $lc = Read-SharedText $cLogPath
                if ($lc -match 'Welcomed by server' -and $lc -match 'LoadMap: 127\.0\.0\.1') {
                    Start-Sleep -Seconds 4
                    break
                }
            }

            $activeClient.Refresh()
            if (!$activeClient.HasExited) {
                Stop-Process -Id $activeClient.Id -Force
                $activeClient.WaitForExit()
            }
            $activeClient = $null
            Start-Sleep -Seconds 1
        }
    }
}
finally {
    foreach ($p in @($activeClient, $srvProc)) {
        if ($p -ne $null) {
            $p.Refresh()
            if (!$p.HasExited) {
                Stop-Process -Id $p.Id -Force
                $p.WaitForExit()
            }
        }
    }
}

$srvText = Read-SharedText $srvLog
$soakMatch = [regex]::Match($srvText, '\[NETPLAY SOAK\] RESULT: PASS; checks=(\d+); failures=0')

$clients = @()
for ($c = 1; $c -le 2; $c++) {
    $lp = Join-Path $ws "Client$c\System\Client$c.log"
    $lt = Read-SharedText $lp
    $welcomed = [bool]($lt -match 'Welcomed by server')
    $loaded = [bool]($lt -match 'LoadMap: 127\.0\.0\.1')
    $gpf = [bool]($lt -match 'General protection fault|Critical error|Assertion failed')
    $clients += [ordered]@{ client = $c; welcomed = $welcomed; map_loaded = $loaded; crashed = $gpf; log = $lp }
}

$allClientsOk = (@($clients | Where-Object { $_.welcomed -and $_.map_loaded -and !$_.crashed }).Count -eq 2)
$report = [ordered]@{
    scope = 'Dedicated UT99 469e server + 45-check 4-rider trail/IOPort soak + 2 sequential live UnrealTournament.exe loopback client sessions (respecting 469e single-instance mutex)'
    soak_pass = $soakMatch.Success
    soak_checks = if ($soakMatch.Success) { [int]$soakMatch.Groups[1].Value } else { 0 }
    clients = $clients
    all_clients_ok = $allClientsOk
    release_ready = $false
}
$reportPath = Join-Path $ws 'netplay-soak-report.json'
[IO.File]::WriteAllText($reportPath, ($report | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))

if (!$soakMatch.Success -or !$allClientsOk) {
    Get-Content -LiteralPath $srvLog -Tail 25
    throw "Netplay soak or 2-client connection failed. Inspect $ws"
}

"Soak: $($soakMatch.Value); Clients connected=2/2"
"Report: $reportPath"
