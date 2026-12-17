# 🔷 UTron — Project Status Dashboard & Release Roadmap

**Version:** 2.0.0 (Clean-Core Blueprint Rebuild)  
**Date:** 2026-12-17  
**Owner & Lead Designer:** Kirk LaSalle (ViRTUAL INTERACTiVE)  
**Platform Targets:** UT99/GOTY (OldUnreal **469e** canonical baseline; **469f** forward-compatibility target) + UT2004 (OldUnreal **Patch 3374** Stage 2 port)

---

## 1. Executive Summary & Verified Baseline

The **UTron Project** is a total conversion (TC) for *Unreal Tournament (1999)* recreating the cybernetic world of TRON across four distinct product lanes:
1. **UTron Arcade Classic:** Faithful 4-stage arcade recreation (Light Cycles, Tanks, Gridbugs, MCP Boss).
2. **Discs of UTron Arcade:** High-stakes platform disc combat over the digital void with Sark as the boss.
3. **Deadly Disc Arena (DDA):** Fast-paced gladiator disc tournament combat.
4. **UTron Redigitized:** An open-world RPG server-hub total conversion featuring living logic tiles, NPC quest dialogue, and the short-film storyline of the I/O pipeline digitizer escape.

### Current Verified Technical Baseline (2026-12-17 — v2.0.0 Clean-Core)
- **Clean-Core Modular Rebuild (`docs/UTron_v2_Master_Blueprint.md`):** Archived the 388 historical 2000–2002 `.uc` classes under `Archive/LegacySource2002/`, replaced the GPLv2-tainted legacy browser with a clean-room MIT `UTronBrowser` (`master.oldunreal.com` + `master.333networks.com`), removed `78.39 MB` of duplicate/retail-colliding media (including `Music/Nali.umx`, `REL-01`), and restored all 4 team skin packages (`TronSkins`, `SarkSkins`, `FlynnSkins`, `GuardSkins`).
- **Zero-Warning Full-Source Rebuilds (`Gate 2` & `Gate 6`):**
  - UT99 (`tools/Test-FullBuild.ps1 -FailOnWarnings`): **0 errors, 0 warnings, 5/5 packages built** (`UTron.u` 202 classes, `UTronMedia.u` 10, `UTronMenu.u` 70, `UTronBrowser.u` 3, `UTronRecovery.u` 3).
  - UT2004 (`tools/Test-FullBuild2004.ps1` against OldUnreal Patch 3374): **0 errors, 0 warnings, ucl_exit=0** (`UTron2004.u` 40 classes, `717,669` bytes embedding real UTron `.3d` meshes, neon `.pcx` textures, and 1982 `.wav` audio cues, planar light-wall physics, replicated `ServerTurn90`, and live `TcpLink` AIML client).
  - Verified package SHA-256 hashes (`System/` & `Release/UT2004/`):
    - `UTron.u`: `A3932A4CE3076C7FDE02FD1B581F986286E268E3C2946BC3D2D947D9BE5F8831` (202 classes)
    - `UTronMedia.u`: `3336CAB67B290100E1F67E71C91A842072C6E87FA038620FDB589DAD2C387731` (10 classes)
    - `UTronMenu.u`: `2AFB220C4A5EF35A6CE008D699364CA8C5C1FD04A97E50D9517620633164F6BB` (70 classes)
    - `UTronBrowser.u`: `DF47C91992D964C753587B4A8323262EB8D7CA72D4E772387101B622150BEE81` (3 classes, clean-room MIT)
    - `UTronRecovery.u`: `78706F70AC116A32AF6BF4A3B9B0CB3E8D751C35B68A2D2E25D22449996FA1E5` (3 classes)
    - `UTron2004.u`: `CD52858D4615A554EC4ED9569E60CF561D66E2927A1F8CC75A4964BA70BD7D11` (40 classes, UT2004 v3374)
    - `UTron2004.ucl`: `9898DADC63AAD6172676E3243F86D2D1C38E64BA2F854AED92AFBCD17EBE5524`
- **Automated Verification & Netplay Soak (`Gates 3–5`):** `Test-ServerSmoke.ps1 -UseProjectIni` passed **11/11** canonical maps (`issues=0`, booting directly from `System/UTronProject.ini`); `Test-NetplaySoak.ps1` passed **45/45** checks + **2/2** live sequential `UnrealTournament.exe` loopback clients welcomed & map-loaded (`0` load/script warnings); `Test-RDBenchmarks.ps1` passed **GP BENCH (73/73)** and **CA BENCH (47/47)** with `0` `Accessed None`; UAH `v3.4.0` `validate_t3d_geometry_watertight` certified **3/3** UT2004 `.t3d` maps (`watertight=true`).
- **Map, Asset & Production Guides:** **77 active maps** in `Maps/` (`0` inspection errors, `0` duplicates, `0` absent classes, `0` package-stem collisions after `REG-02` cleanup). See [Due-Diligence Report](docs/UTron_Engineering_Due_Diligence_2026-12-04.md), [Provenance & Collision Register](docs/UTron_Asset_Provenance_and_Collision_Register.md), [GP & Living Grid R&D Track](docs/UTron_RD_Track_GP_and_Living_Grid.md), and [Blender & UnrealEd Production Pipeline](docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md).
- **HUD Frame Resolution Scaling:** Re-engineered with responsive 5x4 responsive grid geometry ($\text{TileW}=\frac{\text{ClipX}}{5.0}, \text{TileH}=\frac{\text{ClipY}}{4.0}$) with `Canvas.DrawTile()`, guaranteeing pixel-flush alignment across 1080p, 1440p, 4K, and ultrawide displays.
- **UI & Menu Streamlining:** Eliminated rogue radar mutator overlap and bypassed intrusive legacy speech/waiting-room popup windows in `UTronDDA.uc`.
- **Deadly Disc Weapon System:** Guaranteed default provisioning across all gametypes, clean encroachment-free spawning, official `DiscAmmo` registration, predictive lock-on, shield blocking, and derez body dissolution.
- **Light Cycle Simulation:** 90° instantaneous vector turns, authentic rear-wheel lead ramp growth, floor contact pivot, 180° wall-away spawn orientation, W/S throttle controls (boost +35% / airbrake -50%), trail emission toggle, and dismount on foot with cycle baton.
- **Map System & Compatibility:** Added `UTron.Tronmatch` fallback gametype, instantly restoring compatibility for 22 classic maps.

---

## 2. GitHub Public Release Assessment & Pre-Flight Gate

**Recommendation: YES, GO PUBLIC** — conditioned upon executing the following 4-step Pre-Flight Gate to maximize legal protection, community impact, and repository cleanliness:

```mermaid
flowchart TD
    A["Current Private Repository"] --> B["Gate 1: Legal Disclaimers & Non-Commercial Notice"]
    B --> C["Gate 2: Security & Credential Audit"]
    C --> D["Gate 3: Curate Essentials Map List & Staging"]
    D --> E["Gate 4: Showcase Readme & Beta 7 Release Tag"]
    E --> F["Toggle GitHub Repository to PUBLIC 🚀"]
```

### Pre-Flight Checklist:
1. **Legal & Trademark Protection:**
   - Prominently declare non-commercial fan tribute status: *"TRON and associated marks are trademarks of The Walt Disney Company. TheUTronProject is an independent, non-profit fan tribute mod for Unreal Tournament (1999) created for historical preservation and community enjoyment."*
   - Strictly prohibit any donations, Kickstarter, or Patreon links.
2. **Repository Hygiene & Asset Sanitization:**
   - Ensure zero proprietary vanilla UT99 retail binaries (`UnrealTournament.exe`, retail CD keys) are distributed; distribute only UTron TC assets.
   - Clean up untracked temporary files (e.g., `This is my UTron mess.jpg`).
   - Verify no private developer credentials exist in config files.
3. **Curate the Map Repository:**
   - Stage the **Essentials Map List** (detailed below) as the default selection, moving the 52 exact-duplicate and redundant `.unr` files into an `Archive/` subfolder.
4. **Showcase Polish:**
   - Tag commit as `v1.0.0-Beta.7` with release notes and quick-start batch launchers.

---

## 3. Canonical 4-Gametype Map Architecture (`UTronMenu` Enforced Roster)

The repository has been curated to **77 unique `.unr` maps** (`0` inspection errors, `0` exact duplicates, `0` package collisions), organized across the **4 canonical product lanes**:

### Lane 1: UTron Arcade Classic (`UTron.UTronArcadeClassic`) — **5 Maps** (1 I/O Tower Portal Hub + 4 Arcade Disciplines)
| Stage / Discipline | Map Name | Size | SHA-256 (Prefix) | Role & Verified Status |
| :--- | :--- | :--- | :--- | :--- |
| **I/O Tower 4-Portal Hub** | `UTron-IO-Center2-Beta1.unr` | 357 KB | `085c99fe` | Central 4-portal selector hub connecting the 4 classic arcade sub-games. |
| **Game 1: Battle Tanks** | `UTron-Tank-IOTower-42.unr` | 878 KB | `bda8ad82` | Canonical Tank Maze with patrolling Recognizers and circuit corridors. |
| **Game 2: Light Cycles** | `UTron-LC-LightCycleGrid.unr` | 407 KB | `ad7ff22e` | Canonical 90-degree orthogonal Light Cycle vector arena. |
| **Game 3: The Spiders (Gridbugs)** | `DOT-gridbug.unr` | 430 KB | `55fc8229` | Restored Gridbug swarm arena (`40` `UTron.Gridbug` actors, `8` `PlayerStart`s). |
| **Game 4: MCP Barrier** | `UTron-AST-UTron-Beta-CommandCenter.unr` | 2.09 MB | `f57fc396` | MCP Core & Sark Command Center assault arena. |

### Lane 2: Discs of UTron Arcade (`UTron.UTronDOT`) — **1 Map**
| Stage / Environment | Map Name | Size | SHA-256 (Prefix) | Role & Verified Status |
| :--- | :--- | :--- | :--- | :--- |
| **Discs of UTron Arena** | `DOT-$TipTRONicIV.unr` | 690 KB | `271b30d4` | Exclusive canonical DOT map (`43` moving ring `Mover`s, `11` `PlayerStart`s, `0` external deps). |

### Lane 3: Deadly Disc Arena (`UTron.UTronDDA`) — **Open Community & Mapper Roster**
Team & free-for-all disc combat (`TeamGamePlus` subclass); supports all `DDA-*`, `DM-*`, `DOM-*`, and mapper-created disc arenas (`DDA-UTRON-Face.unr`, `DDA-UTron4-BETA1.unr`, `DM-UTron-Sarks Arena-Beta2.unr`, `DM-UTron3-BETA1.unr`, `DM-UTron5-Beta2.unr`, `UTron-DC-UTron-Tri-ArenaBETA.unr`, `UTron1-Beta7.unr`, plus custom mapper maps).

### Lane 4: UTron Redigitized (`UTron.UTronRedigitized`) — **Separate Single-Player / Co-Op RPG Storyline**
Tied to Kirk LaSalle's short film *Tron Re-Digitized*, featuring the 5-stage quest progression in `UTronQuestManager.uc`:
1. `REDIG_01` (*The Portable Digitizer*) $\to$ 2. `REDIG_02` (*Securing The Apex Digitron* cyber sports car) $\to$ 3. `REDIG_03` (*Corridor Transit*) $\to$ 4. `REDIG_04` (*I/O Pipeline Breach*) $\to$ 5. `REDIG_05` (*Escape to the Real World*).
Core environments include `DC-UTron-Cyberic-SECTOR4b.unr` (City Hub + Living Logic Tiles + AIML NPCs + I/O Ports), `UTron-BootSector-1.unr`, `DM-UTron-MesaSimulation-BETA3.unr`, and `UTronIntro.unr`.

---

## 4. Master Production Checklist for Full UT99/GOTY Release

To achieve the ultimate vision of a complete, release-quality (non-commercial) classic Total Conversion, the following production assets and technical elements are prioritized for final completion:

### A. 3D Meshes & Rigging
- [x] **Deadly Disc Weapon (201-frame model):** Restored with attack, block, catch, and idle sequences.
- [x] **Light Cycle (Vehicle Mesh):** Configured with 90° turning pivots and floor clearance offset.
- [ ] **Cycle Baton (Held Item):** Finalize 1st-person and 3rd-person mesh for mounting/dismounting cycles.
- [ ] **1st-Person Light Cycle Cockpit:** Dedicated canopy and handlebar interior mesh for immersive 1st-person driving.
- [ ] **Digital Tank:** Turreted tank model with animated treads for Stage 2 arcade battles.
- [ ] **Recognizer:** Skybox and assault model for dropship deployment in city hubs and arenas.
- [ ] **High-Performance Escape Car:** Sleek Tron-world vehicle model for the Redigitized I/O pipeline escape.
- [ ] **Character Meshes:** Polished models for Tron (Blue), Sark (Red), Flynn (Cyan), Guard (Orange), and Hacker (Gold).
- [ ] **Boss & NPC Models:** Master Control Program core (rotating cone with face projection), Gridbug swarms, and Bit polyhedral companion (morphing between Yes octahedron and No spiked sphere).

### B. Audio Engineering & Voice Acting
- [x] **Deadly Disc Audio:** Throw sound, recall hum, and block impact sfx integrated.
- [x] **Light Cycle Audio:** Engine acceleration, 90° skid hiss, and derez crash explosion shockwave integrated.
- [ ] **Iconic Character Voice Packs:**
  - Sark ("Greetings, Program!", "Bring in the logic probe!", "I want them derezzed!").
  - MCP ("End of Line.", "I grow stronger every microsecond.").
  - Bit ("Yes, yes, yes!" / "No, no, no!").
- [ ] **Original Soundtrack:** High-fidelity Tracker MOD/IT renditions of the 1982 Wendy Carlos score adapted for the native UT99 Galaxy Audio engine.

### C. Visual FX & Textures
- [x] **Perimeter HUD Frame:** Complete 5x4 tile set (`HUD1x1`..`HUD4x5`) scaling across all resolutions.
- [x] **Wall Ramp Geometry:** 16-frame growth ramp mesh (`panel_lead`) from rear wheel to cycle roof height.
- [ ] **Living Logic Tiles:** Animated pulsing circuit textures (`FireTexture` algorithm) indicating live logic routing in CityHub.
- [ ] **MCP Face Animation:** Synchronized animated face frames for MCP dialogue sequences.

### D. Gameplay Systems & UnrealScript AI
- [x] **Deadly Disc Guaranteed Equip:** Fully solved via `EnsureDeadlyDisc()` and `AddDefaultInventory()`.
- [x] **Dual-Mode Throttle Controls:** Continuous +20%/-20% and double-tap Turbo (+35%) / Airbrake (-50%).
- [ ] **Deadly Disc Bot AI:** Implement predictive trajectory banking off walls and reflexive shield-blocking when targeted.
- [ ] **Light Cycle Bot AI:** Implement 90-degree vector grid navigation and wall-avoidance logic for computer opponents.
- [ ] **Arcade Stage Controller (`UTronArcadeClassic`):** Automated stage sequencing: Cycles $\to$ Tanks $\to$ Bugs $\to$ MCP $\to$ Victory.
- [ ] **Discs of Tron Ring Physics:** Push-back knockback physics allowing players to knock Sark or opponents off rings into the void.
- [ ] **Modular Quest System (`UTronRedigitized`):** XML/script-driven quest structure for modders and AI to generate missions.

### E. Packaging & Release Infrastructure
- [ ] **OldUnreal v469e UMOD Installer:** Automated installer wizard for clean drag-and-drop UT99 setup.
- [ ] **Dedicated One-Click Launchers:** Preconfigured `.bat` files for each game mode.
- [ ] **Digital Player Manual:** Full-color PDF stylized as an 1982 Bally Midway arcade operator manual and Tron technical dossier.
- [ ] **Public GitHub Repository Launch:** Completed following the 4-step Pre-Flight Gate.
