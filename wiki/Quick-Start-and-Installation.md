# Quick Start & Installation

## 1. Prerequisites

- **UT99 / GOTY Edition (Canonical Stage 1):** Legally owned *Unreal Tournament (1999 / GOTY)* patched to **OldUnreal v469e** (recommended baseline) or **v469f**.
- **UT2004 Edition (Stage 2 Port):** Legally owned *Unreal Tournament 2004* patched to v3369 or **OldUnreal Patch v3374** (see [UT2004 Stage 2 Edition](UT2004-Stage-2-Edition)).

> **Clean Install Rule:** Never unpack retail Epic binaries (`UnrealTournament.exe`, `Engine.u`, `Botpack.u`) into mod archives, and keep `UTronProject.ini` isolated from vanilla `UnrealTournament.ini`.

---

## 2. Installing UT99 UTron (`v2.0.0` Clean-Core)

### Option A: Automated Release ZIP (`Release/Build_Release.ps1`)
1. Generate or extract `UTron-Release-2.0.0.zip` directly over a dedicated UT99 v469e folder (so `System/`, `Maps/`, `Textures/`, `Sounds/`, `Music/`, and `.bat` launchers merge cleanly with zero retail UT99 file collisions).
2. *(Opt-In Disc Recovery)* Include `UTronRecovery.u` and `UTronRecovery.int` (via `-IncludeRecovery`) if using the `BetaRestoration` mutator.
3. Launch using any root `.bat` file:
   - `Launch_UTron.bat` — Full TC entry (`UTronIntro.unr` + UTron menus & HUD)
   - `Launch_UTron_ArcadeClassic.bat` — *UTron Arcade Classic* (`UTron-IO-Center2-Beta1` 4-Portal I/O Tower Hub)
   - `Launch_UTron_DiscsOfUTron.bat` — *Discs of UTron Arcade* (`DOT-$TipTRONicIV`)
   - `Launch_UTron_DDA_DiscCombat.bat` — *Deadly Disc Arena* (`DDA-UTron4-BETA1` / `UTron.UTronDDA`)
   - `Launch_UTron_LightCycles.bat` — 90° Light Cycle Grid (`UTron-LC-LightCycleGrid` / `UTron.LightCycleGame`)
   - `Launch_UTron_Redigitized.bat` — *UTron Redigitized* RPG Campaign (`DC-UTron-Cyberic-SECTOR4b` / `UTron.UTronRedigitized`)
   - `Launch_UTron_CityHub.bat` — Non-Lethal Sector 4 Social Metropolis (`UTron.UTronHubGame`)
   - `Launch_UTron_Editor.bat` — UnrealEd 2.2 preconfigured with `UTronEditor.ini`

### Option B: Direct Source Sync from Repository
Copy `System\UTron*.u`, `System\UTron*.int`, `System\UTronProject.ini`, plus `Maps\*.unr`, `Textures\*.utx`, `Sounds\*.uax`, and `Music\*.umx` into a clean UT99 v469e install, or compile cleanly from source using [`tools/Test-FullBuild.ps1`](https://github.com/kirklasalle/TheUTronProject/blob/main/tools/Test-FullBuild.ps1).

---

## 3. Controls & HUD Features

### Deadly Disc (`DeadlyDisc`)
| Action | Control | Mechanics |
|---|---|---|
| **Windup & Throw** | Primary Fire (`Left Mouse`) | Hold/release throws bouncing disc; banking angle & velocity inherit player aim |
| **Deflector Block / Catch** | Alt-Fire (`Right Mouse`) | Raises arm-shield block stance (`BLOCKSTART`/`HOLD_BLOCK`) and deflects incoming projectiles |
| **Target Lock-On** | Hold crosshair over enemy while idle | Charges predictive homing `locklevel` (`0..10`) for curved pursuit throws |
| **Disc Recall** | Auto / Secondary | Guides thrown disc back to owner (`SeekTarget`) before recharging |

### Light Cycle (`CyclePawn` & `CycleBaton`)
| Action | Control | Mechanics |
|---|---|---|
| **Instant 90° Snap Turns** | `Strafe Left` / `Strafe Right` | Executes crisp orthogonal grid turns; 180° reverse inputs are rejected (`SEC-08`) |
| **Throttle Turbo Boost / Airbrake** | `Forward (W)` / `Back (S)` | Server-authoritative (`CRIT-04`) `+35%` turbo boost or `-50%` airbrake |
| **Toggle Light Wall Trail** | Designated Toggle / `ServerToggleCycleWall` | Enables/disables trail wall emission while driving |
| **Dismount / Remount Cycle** | `CycleBaton` weapon + Fire | Dismounts onto foot with Cycle Baton + Deadly Disc; firing selected `CycleBaton` with clearance remounts |

### Widescreen / 4K Responsive HUD
The UTron HUD scales across 1080p, 1440p, 4K, and ultrawide displays using a 5×4 responsive perimeter frame (`TileW = ClipX / 5.0`, `TileH = ClipY / 4.0`) drawn via `Canvas.DrawTile()`.
