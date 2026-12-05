# 🔷 UTron — Project Status Dashboard & Release Roadmap

**Version:** 1.0.0-Beta.8  
**Date:** 2026-12-04  
**Owner & Lead Designer:** Kirk LaSalle (ViRTUAL INTERACTiVE)  
**Platform Targets:** UT99/GOTY (OldUnreal **469e** canonical baseline; **469f** forward-compatibility target) + UT2004 (OldUnreal **Patch 3374** Stage 2 port)

---

## 1. Executive Summary & Verified Baseline

The **UTron Project** is a total conversion (TC) for *Unreal Tournament (1999)* recreating the cybernetic world of TRON across four distinct product lanes:
1. **UTron Arcade Classic:** Faithful 4-stage arcade recreation (Light Cycles, Tanks, Gridbugs, MCP Boss).
2. **Discs of UTron Arcade:** High-stakes platform disc combat over the digital void with Sark as the boss.
3. **Deadly Disc Arena (DDA):** Fast-paced gladiator disc tournament combat.
4. **UTron Redigitized:** An open-world RPG server-hub total conversion featuring living logic tiles, NPC quest dialogue, and the short-film storyline of the I/O pipeline digitizer escape.

### Current Verified Technical Baseline (2026-12-04)
- **Canonical Target & Team Game:** OldUnreal **v469e** is the canonical UT99 baseline (`v469f` forward-compatibility target), paired with **UT2004 v3374** Stage 2 binaries. Team play remains active via `UTron.UTronDDA` (`TeamGamePlus` subclass; 0 maps import legacy `UTronTeamGame`).
- **Full-Source Rebuilds (`REPRO-01`):**
  - UT99 packages rebuilt cleanly in isolated workspace (`tools/Test-FullBuild.ps1`: **0 errors, 5 warnings, 4/4 packages built**) + `DeadlyDisc.uc` unowned-pickup fix + `UTronMenu` canonical 4-gametype roster.
  - UT2004 (`tools/Test-FullBuild2004.ps1` against OldUnreal Patch 3374) rebuilt cleanly (`0 errors, 1 warning, ucl_exit=0`) with `SEC-06` `UTronIOPort.IsAllowedDestination`, `UTronAIMLBridge`, and `UTronArcadeMenu`.
  - Verified package SHA-256 hashes (`System/` & `Release/UT2004/`):
    - `UTron.u`: `7633D615F07CB6440E87D1C14DB262510930C44F0E70A5265DE1705CBA087699` (276/276 classes)
    - `UTronMedia.u`: `752A990681E44BE70D85FD54387996EBA3B81F3059596806BE4DE79E46094B11` (20/20 classes)
    - `UTronMenu.u`: `700FA21CE14628C79CCAFB42DB7D02B0A22A7E9199AB17ADFEE9B5C6E26ACF58` (92/92 classes)
    - `UTronBrowser.u`: `0F987969EFC7D2AC4ABB0EB3F17EDA4B97FD11D96ED2EE444421B9E694FC5290` (9/9 classes)
    - `UTronRecovery.u`: `2B476979C8F50DC9C86800593235C3FE258ECC78AECFD82B2CF83D24ACCC2319` (3/3 classes)
    - `UTron2004.u`: `3965241F9502D6226C63C661077B1176F434CA3ED903D70DC0A704980BB7B8F5` (UT2004 v3374)
    - `UTron2004.ucl`: `2744CF7F69F9FE6A7AD59790120ABE3113E15ADE79F291D4E568504C1A897B44`
- **Automated Verification & Netplay Soak:** `Test-ServerSmoke.ps1` passed **9/9** canonical maps (`issues=0`, including `DOT-gridbug`); `Test-NetplaySoak.ps1` passed **45/45** checks + **2/2** live sequential `UnrealTournament.exe` loopback clients welcomed & map-loaded (`?numbots=2` replication); `Test-RDBenchmarks.ps1` passed **GP BENCH (73/73)** and **CA BENCH (47/47)** with `0` `Accessed None`; `Test-CycleLifecycle.ps1` passed (**182 checks, 20 cycles**); `Test-DiscRecovery.ps1` passed (**194 checks, 20 cycles, 0 compile errors/warnings**); `Release/Build_Release.ps1` verified `163.64 MB` archive + `SHA256SUMS.txt`; `pytest -v tools/` passed (**78 passed, 1 skipped, 53 subtests passed**).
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
