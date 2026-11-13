param(
    [Parameter(Mandatory = $true)]
    [string]$TestWorkspace,
    [string]$EngineRoot = 'G:\UnrealTournament',
    [ValidatePattern('^$|^[A-Fa-f0-9]{64}$')]
    [string]$ReplacePackageHash = ''
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$workspace = (Resolve-Path -LiteralPath $TestWorkspace).Path
$system = Join-Path (Resolve-Path -LiteralPath $EngineRoot).Path 'System'
$report = Get-Content -Raw -LiteralPath (Join-Path $workspace 'disc-validation.json') | ConvertFrom-Json
if ($report.checks -lt 194 -or $report.throw_return_block_cycles -ne 20 -or
    $report.compile_errors -ne 0 -or $report.compile_warnings -ne 0) {
    throw 'A passing current twenty-cycle disc report is required.'
}
$package = Join-Path $workspace 'System\UTronRecovery.u'
if ((Get-FileHash -LiteralPath $package -Algorithm SHA256).Hash -ne $report.recovery_package_sha256) {
    throw 'Validated package hash mismatch.'
}
if ((Get-FileHash -LiteralPath (Join-Path $system 'UTron.u') -Algorithm SHA256).Hash -ne
    $report.primary_package_sha256) {
    throw 'Installed UTron baseline differs from the tested baseline; retest before deployment.'
}
if ((Get-FileHash -LiteralPath (Join-Path $project 'Textures\UTronDiscs.utx') -Algorithm SHA256).Hash -ne
    (Get-FileHash -LiteralPath (Join-Path (Split-Path $system -Parent) 'Textures\UTronDiscs.utx') -Algorithm SHA256).Hash) {
    throw 'Installed disc texture package differs from the tested project texture package.'
}
if (@($report.source_sha256.PSObject.Properties).Count -lt 9) {
    throw 'Missing validated source manifest.'
}
foreach ($entry in $report.source_sha256.PSObject.Properties) {
    $source = [IO.Path]::GetFullPath((Join-Path $project $entry.Name))
    if (!$source.StartsWith((Join-Path $project 'UTronRecovery\'), [StringComparison]::OrdinalIgnoreCase) -or
        (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $entry.Value) {
        throw "Validated recovery source changed or escaped its package: $($entry.Name)"
    }
}
$files = @(
    @{ Source = $package; Name = 'UTronRecovery.u' },
    @{ Source = (Join-Path $project 'System\UTronRecovery.int'); Name = 'UTronRecovery.int' },
    @{ Source = (Join-Path $project 'System\Launch_UTron_JaiLai_Restored.bat'); Name = 'Launch_UTron_JaiLai_Restored.bat' }
)
foreach ($file in $files) {
    $destination = Join-Path $system $file.Name
    if ((Test-Path -LiteralPath $destination) -and
        (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne
        (Get-FileHash -LiteralPath $file.Source -Algorithm SHA256).Hash) {
        $currentHash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
        if ($file.Name -ne 'UTronRecovery.u' -or $ReplacePackageHash -eq '' -or
            $currentHash -ne $ReplacePackageHash) {
            throw "Refusing to overwrite an existing different recovery delivery: $destination"
        }
        $backup = Join-Path $workspace "UTronRecovery-$currentHash.u"
        if (!(Test-Path -LiteralPath $backup)) {
            Copy-Item -LiteralPath $destination -Destination $backup
        }
        if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne $currentHash) {
            throw 'Previous recovery delivery backup verification failed.'
        }
    }
}
foreach ($file in $files) {
    $destination = Join-Path $system $file.Name
    if (!(Test-Path -LiteralPath $destination)) {
        Copy-Item -LiteralPath $file.Source -Destination $destination
    }
    elseif ($file.Name -eq 'UTronRecovery.u' -and $ReplacePackageHash -ne '' -and
        (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -eq $ReplacePackageHash) {
        Copy-Item -LiteralPath $file.Source -Destination $destination -Force
    }
    if ((Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash -ne
        (Get-FileHash -LiteralPath $file.Source -Algorithm SHA256).Hash) {
        throw "Deployment verification failed: $destination"
    }
}
Write-Output 'Installed verified opt-in restoration package, INT and launcher. Original UTron packages/configs/maps were not replaced.'
Write-Output 'Restart the game and enable UTron Beta Disc Restoration, or use Launch_UTron_JaiLai_Restored.bat.'
