# 🔷 UTron — Project Status Dashboard & Release Roadmap

**Version:** 1.0.0-Beta.7  
**Date:** 2026-12-04  
**Owner & Lead Designer:** Kirk LaSalle (ViRTUAL INTERACTiVE)  
**Platform Target:** Unreal Tournament (1999 / GOTY) under OldUnreal Engine v469e (canonical baseline; v469f supported as forward-compatibility target for 64-bit / Editor 2.2+ workflows)

---

## 1. Executive Summary & Verified Baseline

The **UTron Project** is a total conversion (TC) for *Unreal Tournament (1999)* recreating the cybernetic world of TRON across four distinct product lanes:
1. **UTron Arcade Classic:** Faithful 4-stage arcade recreation (Light Cycles, Tanks, Gridbugs, MCP Boss).
2. **Discs of UTron Arcade:** High-stakes platform disc combat over the digital void with Sark as the boss.
3. **Deadly Disc Arena (DDA):** Fast-paced gladiator disc tournament combat.
4. **UTron Redigitized:** An open-world RPG server-hub total conversion featuring living logic tiles, NPC quest dialogue, and the short-film storyline of the I/O pipeline digitizer escape.

### Current Verified Technical Baseline (2026-12-04)
- **Canonical Target & Team Game:** OldUnreal **v469e** is the canonical UT99 baseline (`v469f` noted as forward-compatibility target). Team play remains active via `UTron.UTronDDA` (`TeamGamePlus` subclass; 0 maps import legacy `UTronTeamGame`).
- **Full-Source UnrealScript Rebuild (`REPRO-01`):** Missing `#exec` inputs restored via `tools/restore_build_assets.py` (0 remaining missing inputs) and compiled cleanly in an isolated workspace (`tools/Test-FullBuild.ps1`: **0 errors, 5 warnings, 4/4 packages built**). Verified package SHA-256 hashes in `System/`:
  - `UTron.u`: `55C03BDA40D67E78906C0443E33FFBEB4D06E154B4811561F63523D06185BCA8` (276/276 classes)
  - `UTronMedia.u`: `673C041F9D28BF7F4FA61D64C9EFD2EC913417F12C8EABBAF7FB1383250340FA` (20/20 classes)
  - `UTronMenu.u`: `C6E4EDC13B6E70379D481B4AA8C04141046778D1543A9A5CD5E3992DEC8AB700` (92/92 classes)
  - `UTronBrowser.u`: `34304E308CC18E79331E9547AA0F648EF45D5F47A74FCD37F89F7FC3CAF0A2E3` (9/9 classes)
  - `UTronRecovery.u`: `88F13D0C661C569D438214F9B4AFD8CB7A41940A77F69963B21688320B3B2001` (3/3 classes)
- **Headless Server & Regression Suites:** `Test-ServerSmoke.ps1` passed **5/5** core maps (`issues=0`); `Test-CycleLifecycle.ps1` passed (**182 checks, 20 cycles**); `Test-DiscRecovery.ps1` passed (**194 checks, 20 cycles, 0 compile errors/warnings**); `pytest -v tools/` passed (**78 passed, 1 skipped, 53 subtests passed**). Interactive GUI client and multiplayer netplay soak testing remain pending.
- **Map & Asset Registers:** 76 active maps in `Maps/` (`0` inspection errors, `0` duplicates, `0` classes absent from source). See [Due-Diligence Report](docs/UTron_Engineering_Due_Diligence_2026-12-04.md), [Provenance & Collision Register](docs/UTron_Asset_Provenance_and_Collision_Register.md), and [GP & Living Grid R&D Track](docs/UTron_RD_Track_GP_and_Living_Grid.md).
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

## 3. The Essentials Map List for Development & Release

The repository currently contains 131 `.unr` maps, of which **34 exact SHA-256 duplicate groups** account for 52 redundant files. The map catalog has been curated down to an **Essentials Map List** organized across the four core product lanes:

### Lane 1: UTron Arcade (Classic 4-Stage Tron Arcade)
| Stage / Environment | Map Name | Size | SHA-256 (Prefix) | Role & Status |
| :--- | :--- | :--- | :--- | :--- |
| **Stage 1: Light Cycles** | `UTron-LC-LightCycleGrid.unr` | 407 KB | `ad7ff22e` | **Flagship Arena:** Clean tournament-sized vector grid arena. Verified working. |
| **Stage 1 (Compact)** | `Cycle-Map-Beta3.unr` | 42 KB | `2e026188` | Fast high-intensity speed grid. Verified working. |
| **Stage 2: Tanks** | `UTron-Tank-IOTower-42.unr` | 878 KB | `bda8ad82` | **Flagship Tank Maze:** Recognizers patrol above an intricate circuit labyrinth. |
| **Stage 3: Gridbugs** | `Gridbug-Sector1.unr` (Brush Stage) | TBD | Custom | Swarm survival arena with procedural bug spawning. |
| **Stage 4: MCP Core Boss** | `AS-Tron-Command-Center.unr` | 1.02 MB | `49718d66` | **Flagship Boss Level:** Assault the rotating MCP shield cone and destroy Sark's post. |

### Lane 2: Discs of UTron Arcade
| Stage / Environment | Map Name | Size | SHA-256 (Prefix) | Role & Status |
| :--- | :--- | :--- | :--- | :--- |
| **Platform Void Chasm** | `DOT-Discs_OF_UTron2002.unr` | 936 KB | `33bddbd0` | **Flagship DOT:** Multi-tiered floating elevator rings over the digital abyss. Repaired. |
| **Advanced Moving Rings**| `DOT-$TipTRONicIV.unr` | 690 KB | `271b30d4` | Dynamic oscillating platform arena with energy hazards. |
| **Sark Boss Battle** | `DM-Discs_Of_Tron.unr` | 1.01 MB | `c9cab44a` | Sark boss encounter platform arena with high spectator ramparts. |
| **Jai-Lai Cestus Arena** | `JL-UTron-JaiLai-BETA1.unr` | 141 KB | `b1f9fd6e` | Curved high-velocity wall-ricochet arena for Jai-Lai projectile combat. |

### Lane 3: Deadly Disc Arena (DDA Gladiator Combat)
| Arena Type | Map Name | Size | SHA-256 (Prefix) | Role & Status |
| :--- | :--- | :--- | :--- | :--- |
| **Grand Face Arena** | `DDA-UTRON-Face.unr` | 1.76 MB | `9634413a` | **Flagship Arena:** Iconic colosseum centered around the giant neon face of Tron. |
| **Tournament Standard** | `DDA-UTron4-BETA1.unr` | 123 KB | `a7c667c5` | Clean tournament geometry; default map for `Launch_UTron_DDA_DiscCombat.bat`. |
| **Sark's Colosseum** | `DM-UTron-Sarks Arena-Beta2.unr` | 244 KB | `679c8274` | Intimate, high-intensity circular gladiator ring. |
| **Multi-Tiered Arena** | `DM-UTron3-BETA1.unr` | 2.25 MB | `d2593348` | Massive multi-floor digital fortress with ramps and bounce pads. |
| **Hazard Arena** | `DM-UTron5-Beta2.unr` | 1.18 MB | `c66f4fb2` | Advanced environmental energy fields and disintegrator drops. |
| **Tri-Concentric Rings** | `UTron-DC-UTron-Tri-ArenaBETA.unr` | 1.86 MB | `5e96d081` | Three interlocking circular combat rings for high-player-count matches. |
| **Classic Heritage Arena**| `UTron1-Beta7.unr` | 1.27 MB | `23ad60ea` | Canonical original arena restored via `Tronmatch.uc`. |

### Lane 4: UTron Redigitized (Open-World / Hub / Story Quest)
| Environment | Map Name | Size | SHA-256 (Prefix) | Role & Status |
| :--- | :--- | :--- | :--- | :--- |
| **Cyberic City Hub** | `DC-UTron-Cyberic-SECTOR4b.unr`| 2.67 MB | `c7800fc3` | **Flagship Open World:** Living logic tiles, vendor terminals, city buildings, I/O ports. |
| **I/O Tower & Escape** | `UTron-BootSector-1.unr` | 1.29 MB | `1ebcfad7` | Boot sector hub connecting to the I/O pipeline digitizer escape route. |
| **I/O Pipeline Facility** | `UTron-IO-Center2-Beta1.unr` | 357 KB | `085c99fe` | High-security terminal where the portable digitizer is acquired. |
| **Digital Outlands** | `DM-UTron-MesaSimulation-BETA3.unr`| 649 KB | `61664fab` | Vast open terrain beyond the city perimeter for vehicle exploration. |
| **Intro Cinematic** | `UTronIntro.unr` | 82 KB | `240da874` | Title fly-through sequence with neon vector logo display. |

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
