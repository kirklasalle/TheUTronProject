> [!IMPORTANT]
> ### ⚠️ Legal & Fan Tribute Notice
> **TRON** and all associated titles, characters, names, environments, and distinctive likenesses are registered trademarks and copyright of **The Walt Disney Company**.  
> **TheUTronProject** is an independent, non-commercial, open-source fan tribute and total conversion for *Unreal Tournament (1999)* created solely for historical preservation, digital archaeology, and community gameplay. This project is **not** affiliated with, authorized by, sponsored by, or endorsed by Disney, Epic Games, or Digital Extremes. No commercial rights are claimed, and zero revenue or donations are accepted.

# UTron v2.0 Clean-Core Release & UMOD Packaging Specification

This directory manages distribution packaging and one-click launchers for the **UTron v2.0 Clean-Core Total Conversion** across **Unreal Tournament (1999/GOTY — OldUnreal 469e)** and **Unreal Tournament 2004 (OldUnreal Patch 3374)**.

> **Verified v2.0.0 Release Gates (2026-12-17):**
> - All **5** UT99 packages (`UTron.u`, `UTronMedia.u`, `UTronMenu.u`, clean-room MIT `UTronBrowser.u`, `UTronRecovery.u`) compile from repository source with **`0` errors and `0` warnings** (`tools/Test-FullBuild.ps1 -FailOnWarnings`).
> - `Build_Release.ps1` enforces the **`REL-01` Retail UT99 Package-Stem Collision Gate** (guaranteeing zero stock files like `Nali.umx` or `Botpack.u` can ever be overwritten), packages all 4-team skin packages (`TronSkins`, `SarkSkins`, `FlynnSkins`, `GuardSkins`), `UTronEditor.ini`, and `UTronProject.ini`, and emits `SHA256SUMS.txt`.
> - Stage 2 **UT2004 (`Release/UT2004/UTron2004.u` + `.ucl`)** compiles with **`0` errors and `0` warnings** (`tools/Test-FullBuild2004.ps1`), embedding authentic UTron 3D meshes, neon textures, and 1982 audio cues.

---

## 📦 Distribution Formats

1. **Standalone Archive (`.zip` via `Build_Release.ps1`)** — Direct extract matching the UT99 directory layout (`System/`, `Maps/`, `Textures/`, `Sounds/`, `Music/`, `Help/UTron/`, plus root `.bat` launchers) with `SHA256SUMS.txt`.
2. **UMOD (`UTron200.umod` via `UTron_Installer_Manifest.ini`)** — Native Unreal Tournament Module installer manifest targeting OldUnreal Patch 469e+.

---

## 🛠️ How to Build the Release Archive

```powershell
.\Release\Build_Release.ps1 -Version "2.0.0" -IncludeRecovery -OutputDir "C:\UTronWork\Releases"
```

To build `UTron200.umod` from an isolated staging folder containing UT99's `ucc.exe`:
```powershell
ucc.exe master ..\Release\UTron_Installer_Manifest.ini
```

---

## 🚀 How to Install & Launch (UT99 / OldUnreal 469e)

1. Extract `UTron-Release-2.0.0.zip` into your Unreal Tournament 99 (OldUnreal 469e) root folder, or launch via an isolated overlay directory.
2. Use any of the included one-click launchers:
   - `Launch_UTron.bat` — Full UTron Total Conversion (`UTronIntro.unr` + `UTronMenu`)
   - `Launch_UTron_ArcadeClassic.bat` — **UTron Arcade Classic** (`UTron-IO-Center2-Beta1.unr` 4-Portal I/O Tower Hub)
   - `Launch_UTron_DiscsOfUTron.bat` — **Discs of UTron Arcade** (`DOT-$TipTRONicIV.unr`)
   - `Launch_UTron_DDA_DiscCombat.bat` — **Deadly Disc Arena** (`DDA-UTron4-BETA1.unr` / `UTron.UTronDDA`)
   - `Launch_UTron_LightCycles.bat` — **90° Light Cycle Grid** (`UTron-LC-LightCycleGrid.unr` / `UTron.LightCycleGame`)
   - `Launch_UTron_Redigitized.bat` — **UTron Redigitized RPG Campaign** (`DC-UTron-Cyberic-SECTOR4b.unr` / `UTron.UTronRedigitized`)
   - `Launch_UTron_CityHub.bat` — **Non-Lethal Sector 4 Social Metropolis** (`UTron.UTronHubGame`)
   - `Launch_UTron_Editor.bat` — **UnrealEd 2.2** pre-configured with `INI=UTronEditor.ini`
3. WebAdmin ships disabled (`bEnabled=False`) with blank credentials, and `UTronIOPort` ships with `bAllowExternalTravel=False` (`AllowedHosts` allow-list).
