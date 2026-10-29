# UTron Release & UMOD Packaging Specification

This directory manages the distribution packaging for the **UTron Total Conversion** for Unreal Tournament (1999/GOTY).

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

