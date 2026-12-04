
> [!IMPORTANT]
> ### ⚠️ Legal & Fan Tribute Notice
> **TRON** and all associated titles, characters, names, environments, and distinctive likenesses are registered trademarks and copyright of **The Walt Disney Company**.  
> **TheUTronProject** is an independent, non-commercial, open-source fan tribute and total conversion for *Unreal Tournament (1999)* created solely for historical preservation, digital archaeology, and community gameplay. This project is **not** affiliated with, authorized by, sponsored by, or endorsed by Disney, Epic Games, or Digital Extremes. No commercial rights are claimed, and zero revenue or donations are accepted.


# UTron Release & UMOD Packaging Specification

This directory manages the distribution packaging for the **UTron Total Conversion** for Unreal Tournament (1999/GOTY).

> **Release hold (updated 2026-12-04):** `Build_Release.ps1` now packages from an
> explicit manifest (UTron packages, `UTron.int`, `UTronProject.ini`, the
> third-party `drivable.u`/`Utrdev.u` the maps import, launchers, docs) and fails
> on any missing file; it writes `SHA256SUMS.txt` into the archive. Pass
> `-IncludeRecovery` to add the opt-in `UTronRecovery` package. The UMOD manifest
> now requires UT 469 and lists the same files. **Neither output is
> release-certified:** the shipped `System/UTron.u` predates the current source
> and cannot yet be rebuilt from the repository (REPRO-01 in the
> [2026-12-04 due-diligence report](../docs/UTron_Engineering_Due_Diligence_2026-12-04.md)),
> and the third-party package provenance is unresolved. See also
> [audit A02](../docs/UTron_Code_Documentation_Audit_2026-11-01.md) and the
> [map/package approval workflow](../docs/UTron_Map_Curation_Playbook.md).
> Installation instructions below describe intended formats, not a currently
> verified installer. Build only in isolated staging, never over a user's installation.

> **Gameplay release hold:** [Core-feature acceptance gates](../docs/UTron_Gameplay_Standards_and_Restoration_Plan.md)
> now require beta-grounded Deadly Disc restoration, verified LightCycle/baton
> behavior and the correct per-gametype HUD. Dev Inventory is an incomplete
> prototype; its INT entries must not ship without a rebuilt UTron package
> containing the new class. Development-loadout sessions do not qualify
> ordinary arcade balance, competitive scores or RPG progression.

---

## 📦 Distribution Formats

UTron distributes in two primary formats:

1. **UMOD (`.umod`) Installer** — Native Unreal Tournament Module installer that registers seamlessly with UT's `Setup.exe`.
2. **Standalone Archive (`.zip`)** — Direct file extract matching the UT99 directory structure (`System/`, `Maps/`, `Textures/`, `Sounds/`, `Music/`).

---

## 🛠️ How to Build the UMOD Installer

1. Ensure the compiled packages exist in `System/`:
   - `UTron.u`
   - `UTronMedia.u`
   - `UTronMenu.u`
   - `UTronBrowser.u`
   - `drivable.u`, `Utrdev.u` (third-party, imported by maps)
   - `UTronRecovery.u` (optional group)
2. Run the packaging command from the UT root directory using UCC:
   ```powershell
   ucc.exe master ..\Release\UTron_Installer_Manifest.ini
   ```
3. The resulting `UTron100.umod` will be emitted into this `Release/` directory.

---

## 🚀 How to Install

### Method A: UMOD (Recommended for standard UT99 installations)
1. Double-click `UTron100.umod`.
2. Follow the Unreal Tournament Setup Wizard.
3. Select your Unreal Tournament installation folder.
4. Launch UT and select **UTron** from the game menu.

### Method B: Manual Extraction
1. Extract the contents of the ZIP release directly into your Unreal Tournament root folder (e.g. `C:\UnrealTournament\`).
2. Verify that files align with existing subfolders (`Maps/`, `Textures/`, `Sounds/`, `System/`, `Music/`).
3. Add `ServerPackages=UTron` and `ServerPackages=UTronMedia` to `System\UnrealTournament.ini` for multiplayer hosting.
4. WebAdmin ships disabled with blank credentials. Before setting `[UWeb.WebServer] bEnabled=True`, set a non-default
   `AdminUsername` and a strong `AdminPassword` under `[UTServerAdmin.UTServerAdmin]`. Server and game passwords
   are no longer hard-coded in any UTron game type; set `GamePassword` in your INI if you want a private server.
