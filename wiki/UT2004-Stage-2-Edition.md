# UT2004 Stage 2 Edition (`UTron2004`)

**`UTron2004`** brings UTron into **Unreal Engine 2.5** targeting **Unreal Tournament 2004 (v3369+ & OldUnreal Patch v3374)** under `UTron2004/`, `Release/UT2004/`, and [`docs/UTron2004_Porting_Guide.md`](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/UTron2004_Porting_Guide.md).

---

## 1. Verified Patch 3374 Build (`Release/UT2004/`)

Rebuilt cleanly in an isolated sandbox against **OldUnreal UT2004 v3374** (`tools/Test-FullBuild2004.ps1` $\to$ `UCC.exe make` + `UCC.exe exportcache`):
- **`Release/UT2004/UTron2004.u`:** `717,669` bytes (**`0` errors, `0` warnings**, embedding real UTron `.3d` meshes, neon `.pcx` textures, and 1982 `.wav` audio cues; SHA-256 `CD52858D4615A554EC4ED9569E60CF561D66E2927A1F8CC75A4964BA70BD7D11`)
- **`Release/UT2004/UTron2004.ucl`:** `4,975` bytes (`ucl_exit=0`; SHA-256 `9898DADC63AAD6172676E3243F86D2D1C38E64BA2F854AED92AFBCD17EBE5524`)

---

## 2. Game Modes, Vehicles & Weapons (`UTron2004/Classes/`)

### Registered Game Modes (`UTron2004.ucl`)
| Class | Mode Name | Focus |
|---|---|---|
| `UTron2004.UTronArcadeClassic` | *UTron Arcade: Classic* | 90-degree Light Cycles, Recognizers & Light Walls |
| `UTron2004.UTronDiscArena` | *UTron Arcade: Discs of UTron* | Ricocheting Identity Discs, deflectors & DecapaTron rules |
| `UTron2004.UTronHubGame` | *UTron: Digital City Hub* | Non-lethal City Hub with Living Grid tiles, AIML NPCs (`UTronAIMLBridge`) & allow-listed `UTronIOPort` travel (`SEC-06`) |
| `UTron2004.UTronJaiLaiGame` | *UTron: Jai-Lai Arena* | Curved spin-vector kinetic orb arena combat |
| `UTron2004.UTronMutator` | *UTron Arena (Mutator)* | Converts standard UT2004 maps with Identity Disc loadout |

### Karma Vehicles & Signature Arms
- **`UTronDigitizedSportsCar`** (*Apex Digitron* from *Tron Re-Digitized*)
- **`UTronLightCycle`** (`SVehicle` orthogonal turning + deadly light wall emission)
- **`UTronTank`** (Heavy turreted plasma tank)
- **`UTronRecognizer`** (Aerial MCP enforcement patrol craft)
- **`UTronIdentityDisc`** & **`UTronJaiLaiCesta`**

---

## 3. Rebuilding & Launching UT2004

```powershell
# Reproducible isolated UT2004 rebuild (leaves G:\UnrealTournament2004 untouched)
.\tools\Test-FullBuild2004.ps1 -Workspace "C:\UTronWork\build2004-04"
```

Preconfigured batch launchers in `Release/UT2004/`:
- `Build_UTron2004.bat` (safe backup-on-fail wrapper around `UCC.exe make`)
- `Launch_UTron2004_InstantAction.bat`, `Launch_UTron2004_DiscsOfTron.bat`, `Launch_UTron2004_HubCity.bat`, `Launch_UTron2004_JaiLai.bat`, `Launch_UTron2004_Vehicles.bat`
