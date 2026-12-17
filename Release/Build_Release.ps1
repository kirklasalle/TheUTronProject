<#
.SYNOPSIS
    Packages UTron v2.0 Clean-Core into a distributable release archive.
.DESCRIPTION
    Assembles UTron into a zip that mirrors the Unreal Tournament folder layout.
    Every file comes from an explicit manifest; a missing file or any retail UT99
    package-stem collision (REL-01) fails the build instead of producing an unsafe
    or silently incomplete package. A SHA256SUMS.txt is written into the archive.
#>

param(
    [string]$Version = "2.0.0",
    [string]$OutputDir = "$PSScriptRoot",
    [switch]$IncludeRecovery
)

$ErrorActionPreference = "Stop"
$ProjectRoot = (Resolve-Path "$PSScriptRoot\..").Path

# Enforce REL-01 Retail UT99 Package-Stem Collision Gate
$RetailStems = @(
    'Botpack', 'Core', 'Editor', 'Engine', 'EpicCustomModels', 'Fire', 'IpDrv', 'IpServer',
    'MultiMesh', 'Relics', 'UBrowser', 'UMenu', 'UTBrowser', 'UTMenu', 'UTServerAdmin',
    'UWeb', 'UWindow', 'UnrealI', 'UnrealShare', 'udemo',
    'Activates', 'AmbAncient', 'AmbCity', 'AmbModern', 'AmbOutside', 'Announcer', 'BossVoice',
    'DDay', 'DMatch', 'DoorsAnc', 'DoorsMod', 'Extro', 'Female1Voice', 'Female2Voice',
    'FemaleSounds', 'LadderSounds', 'Male1Voice', 'Male2Voice', 'MaleSounds', 'Noork',
    'Pan1', 'Rain', 'TutVoiceAS', 'TutVoiceCTF', 'TutVoiceDM', 'TutVoiceDOM', 'VRikers',
    'Botmca9', 'Cannon', 'Colossus', 'Course', 'Credits', 'Ending', 'Enigma', 'Firebr',
    'Foregone', 'Godown', 'Lock', 'Mech8', 'Mission', 'Moroset', 'Nether', 'Organic',
    'Phantom', 'Razor-ub', 'Run', 'SaveMe', 'Savemeg', 'Seeker', 'Seeker2', 'Skyward',
    'Strider', 'Suprfist', 'UnWorld2', 'Uttitle', 'Wheels', 'Nali',
    'ArenaTex', 'Belt_fx', 'BluffFX', 'BossSkins', 'Castle1', 'ChizraEFX', 'CityIntro',
    'Commandoskins', 'Coret_FX', 'Creative', 'Crypt', 'Crypt2', 'Crypt_FX', 'CTF',
    'DacomaFem', 'DacomaSkins', 'DDayFX', 'DecayS', 'DecayedS', 'Detail', 'DMeffects',
    'Egypt', 'EgyptPan', 'Faces', 'FCommandoSkins', 'Female1Skins', 'Female2Skins',
    'FireEng', 'FractalFX', 'GenEarth', 'GenFluid', 'GenFX', 'GenIn', 'GenTerra', 'GenWarp',
    'GothFem', 'GothSkins', 'GreatFire', 'GreatFire2', 'HubEffects', 'Indus1', 'Indus2',
    'Indus3', 'Indus4', 'Indus5', 'Indus6', 'Indus7', 'ISVFX', 'JWSky', 'LadderFonts',
    'LadrArrow', 'LadrStatic', 'LavaFX', 'Lian-X', 'Liquids', 'Male1Skins', 'Male2Skins',
    'Male3Skins', 'MenuGr', 'Metalmys', 'Mine', 'MonkStatue', 'NaliCast', 'NaliFX',
    'NivenFX', 'Old_FX', 'Palettes', 'PhraelFx', 'PlayrShp', 'Queen', 'RainFX', 'Render',
    'RotatingU', 'Scripted', 'SGirlSkins', 'ShaneChurch', 'ShaneDay', 'ShaneSky', 'Skaarj',
    'SkTrooperSkins', 'SkyBox', 'SkyCity', 'Slums', 'Soldierskins', 'SpaceFX', 'Starship',
    'TCrystal', 'Terranius', 'TrenchesFX', 'UT', 'UTbase1', 'UTcrypt', 'UTtech1',
    'UTtech2', 'UTtech3', 'UWindowFonts', 'XbpFX', 'XFX', 'Xtortion'
)

$Manifest = [ordered]@{
    'System' = @(
        'System\UTron.u', 'System\UTronMedia.u', 'System\UTronMenu.u', 'System\UTronBrowser.u',
        'System\UTronDeco.u', 'System\REDScripts.u',
        'System\UTron.int', 'System\UTronMedia.int', 'System\UTronBrowser.int', 'System\UTronProject.int',
        'System\TronSkins.int', 'System\SarkSkins.int', 'System\FlynnSkins.int', 'System\GuardSkins.int',
        'System\UTronProject.ini', 'System\UTronEditor.ini',
        'System\drivable.u', 'System\drivable.int', 'System\Utrdev.u'
    )
    'Maps'       = @('Maps\*.unr')
    'Textures'   = @('Textures\*.utx')
    'Sounds'     = @('Sounds\*.uax')
    'Music'      = @('Music\*.umx')
    '.'          = @('Release\UT99\*.bat')
    'Help\UTron' = @('LICENSE.md', 'README.md', 'docs\*.md')
}
$Exclude = @('docs\README.md')
if ($IncludeRecovery) {
    $Manifest['System'] += @('System\UTronRecovery.u', 'System\UTronRecovery.int')
}

Write-Host "UTron v2.0 Clean-Core Release Packaging Utility (v$Version)" -ForegroundColor Cyan

$ReleaseName = "UTron-Release-$Version"
$TempDir = Join-Path ([IO.Path]::GetTempPath()) ("$ReleaseName-" + [guid]::NewGuid().ToString('N'))
$ZipOutput = Join-Path $OutputDir "$ReleaseName.zip"
New-Item -ItemType Directory -Path $TempDir | Out-Null

try {
    foreach ($target in $Manifest.Keys) {
        $destDir = if ($target -eq '.') { $TempDir } else { Join-Path $TempDir $target }
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        foreach ($pattern in $Manifest[$target]) {
            $files = @(Get-ChildItem -Path (Join-Path $ProjectRoot $pattern) -File -ErrorAction SilentlyContinue |
                Where-Object { $Exclude -notcontains $_.FullName.Substring($ProjectRoot.Length + 1) })
            if ($files.Count -eq 0) { throw "Manifest entry matched no files: $pattern" }
            foreach ($file in $files) {
                if ($target -in @('System', 'Textures', 'Sounds', 'Music')) {
                    if ($RetailStems -contains $file.BaseName) {
                        throw "REL-01 Retail UT99 package collision detected: $($file.FullName)"
                    }
                }
                $dest = Join-Path $destDir $file.Name
                if (Test-Path -LiteralPath $dest) { throw "Two manifest entries write the same file: $dest" }
                Copy-Item -LiteralPath $file.FullName -Destination $dest
            }
            Write-Host ("  {0,-28} -> {1} ({2} file(s))" -f $pattern, $target, $files.Count)
        }
    }

    $sums = Get-ChildItem -Path $TempDir -Recurse -File | Sort-Object FullName | ForEach-Object {
        $rel = $_.FullName.Substring($TempDir.Length + 1)
        "{0}  {1}" -f (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $rel
    }
    Set-Content -Path (Join-Path $TempDir 'SHA256SUMS.txt') -Value $sums -Encoding ASCII

    if (!(Test-Path -LiteralPath $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null }
    if (Test-Path $ZipOutput) { Remove-Item $ZipOutput -Force }
    Compress-Archive -Path "$TempDir\*" -DestinationPath $ZipOutput -CompressionLevel Optimal
}
finally {
    Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue
}

$SizeMB = [math]::Round((Get-Item $ZipOutput).Length / 1MB, 2)
Write-Host "Package generated: $ZipOutput ($SizeMB MB, $($sums.Count) files)" -ForegroundColor Green
