# 🔷 UTron — Master Multi-Generation Roadmap

**Last Updated:** November 1, 2026

**Status:** UT99 core-gameplay restoration (P0); next: per-gametype HUD and curated playable pilots
**Canonical Repository:** `https://github.com/kirklasalle/TheUTronProject`  
**Agent Harness:** `https://github.com/kirklasalle/unrealagentharness`  
**Project Portal:** `D:\Projects\Websites\TheUTronProject`  
**Film Project:** `D:\Projects\Filmmaking\Tron Re-Digitized`  

---

## 🗺️ Master Strategic Timeline

### Current execution order (supersedes historical completion labels)

1. **P0 / now:** qualify the opt-in recovered beta Deadly Disc (194 native
   checks / 20 trials and local-client rendering/projectile creation passed);
   recover Jai-Lai animation sources through the managed catalogue;
   qualify the implemented LightCycle dismount -> Cycle Baton inventory ->
   selected baton + Fire lifecycle in clients/HUD/artwork (server fixture:
   182 checks / 20 cycles passed with rod placeholder). Complete UTron Dev Inventory, Diffuser tool,
   pickups/HUD and all custom spawn/respawn hooks.
2. **P1 / next:** implement per-gametype HUD profiles and curated prefix/menu/
   manifest/I/O-reference migration; validate a DOT and cycle vertical slice.
3. **P1 / following:** complete Gridbug/Tank/Lightcycle/MCP arcade pilots and
   scoring/lives/progression; ReDigitized quest/NPC/city-hub/I/O slice with
   per-player ownership and persistence.
4. **Qualification:** repair map families, Living Grid, two-client and clean-install
   tests before release approval. Broader engine ports remain downstream.

See the [formal gameplay standard](UTron_Gameplay_Standards_and_Restoration_Plan.md).
Use [beta recovery procedures](UTron_Beta_Disc_Recovery.md) and the
[managed resource catalogue](UTron_Resource_Catalogue.md) for evidence-driven
asset selection; pending/corrupt containers and Jai-Lai animation payloads are
the next source-recovery targets.
An isolated mutator compiler pass is not an in-game acceptance result.

### Historical strategic timeline (not fresh verification)

```mermaid
flowchart TD
    P1["Phase 1: Archive Ingestion & Historical Audit<br/>(8,554 Files, 50+ Modders Cataloged)<br/>✅ COMPLETE"] --> P2["Phase 2: Engine Restoration & Package Compilation<br/>(4 Packages, 0 Errors, 77 Meshes, 131 Maps)<br/>✅ COMPLETE"]
    P2 --> P3["Phase 3: Robin's Living Grid Automata<br/>(Conway Rules, Spinout Physics, FormulaEngine)<br/>✅ COMPLETE"]
    P3 --> P4["Phase 4: Digital City Hubs & I/O Gateways<br/>(City Hubs, 4 I/O Ports, AIML HTTP Bridge)<br/>✅ COMPLETE"]
    P4 --> P5["Phase 5: Unreal Tournament 2004 Port<br/>(UE2.5 Karma Vehicles, Onslaught Grids)<br/>🔄 DUAL-TRACK ACTIVE"]
    P5 --> P6["Phase 6: Unreal Engine 5.8+ Modernization<br/>(Nanite, Lumen, Chaos Physics, Niagara)<br/>📅 PLANNED"]

    subgraph Transmedia Film Track
        FILM["Short Film: 'Tron Re-Digitized'<br/>(Portable Digitizer & Cyber Sports Car)<br/>🎬 PRE-PRODUCTION"]
        FILM -.->|Vehicles & Assets| P5
        FILM -.->|Nanite Meshes| P6
    end
```

---

## Phase Breakdown & Milestone Schedule

### ✅ Phase 1: Archive Ingestion & Historical Audit (Oct 2026)
- Audited 3.2 GB historical archive across 8,554 files.
- Cataloged all 50+ contributors from 1999–2003.
- Produced master documentation suite (PRD, GDD, Implementation Plan, User Guide, Developer Guide, Market Research).
- Extracted authentic historical screenshots, wireframes, 3D models, and PC Gamer magazine scans.

### ✅ Phase 2: Engine Restoration & Clean Compilation (Oct 2026)
- Recompiled all 4 packages (`UTron.u`, `UTronMedia.u`, `UTronMenu.u`, `UTronBrowser.u`) to **0 errors**.
- Restored 18 missing 3D models from backups (total 77 models).
- Indexed and validated 131 maps, 49 texture packages, 15 audio packages, and 4 music soundtracks.
- Created canonical private GitHub repository: `https://github.com/kirklasalle/TheUTronProject`.
- Built the automated release pipeline (`Release/Build_Release.ps1`, `Release/UTron_Installer_Manifest.ini`).

### ✅ Phase 3: Robin's Living Grid & Cellular Automata (Oct 2026)
- Verified `lifetile.uc`, `votetile.uc`, `LifeTileClock.uc`.
- Added procedural automata generation (`FormulaEngine.generate_utron_living_grid`) with glider, blinker, pulsar, and checkerboard presets.
- Added full DDA colosseum generator (`FormulaEngine.generate_utron_living_grid_arena`).
- Added 1-click Agent Harness blueprint buttons and unit tests (131/131 passing).

### ✅ Phase 4: Interactive City Hub Sectors & I/O Ports (Oct 2026)
- **UnrealScript Classes Added & Compiled (0 Errors):**
  - `UTronHubGame.uc` — Persistent city hub ruleset with non-lethal protection (`ReduceDamage = 0`) and city-wide announcements.
  - `UTronIOPort.uc` — Base gateway teleporter routing clients via `Level.Game.SendPlayer`.
  - `UTronRandomIOPort.uc` — Quantum random gateway dynamically selecting from live community match servers.
  - `UTronCustomIOPort.uc` — Interactive central console allowing players to enter custom IP destinations.
  - `UTronAIMLBridge.uc` — Conversational AI bridge on HTTP port (8080/8888) for intelligent in-game bot dialogue.
- **Procedural City Hub Generator:** Implemented `FormulaEngine.generate_utron_hub_city` (6144×6144 metropolis).
- **Harness Integration:** Added 1-click City Hub palette button and unit test `test_utron_hub_city_generates_social_metropolis_and_io_ports` (132/132 tests passing).
- **Official Website:** Designed and deployed standalone web portal at `D:\Projects\Websites\TheUTronProject` with interactive I/O terminal simulation and gallery lightbox.

### 🔄 Phase 5: Unreal Tournament 2004 (UE2.5) Porting (ACTIVE — Oct 2026–Q2 2027)
- **Dual-Track Engine Strategy:** Running synchronized parallel development between UT99 GOTY and UT2004 (UE2.5 / Builds 3369–3374).
- **Core Package Compilation (`UTron2004.u`):** Successfully authored and compiled 38 UnrealScript classes with **0 Errors and 0 Warnings** into `G:\UnrealTournament2004\System\UTron2004.u` and staged in `Release/UT2004/`.
- **Signature Jai-Lai Sport System:**
  - `UTronJaiLaiCesta.uc`: Curved arm scoop weapon with primary velocity sling and secondary magnetic catch/deflection field.
  - `UTronJaiLaiBall.uc`: 3D kinetic orb kinematics with $e=0.92$ restitution, Magnus spin vectors, and $+15\%$ kinetic charge escalation per bounce.
  - `UTronJaiLaiGame.uc`: Dedicated Jai-Lai Arena game type with digital court bounds and scoring.
- **Motion Picture Vehicle Cross-Pollination (*Tron Re-Digitized*):**
  - `UTronDigitizedSportsCar.uc`: Exotic performance sports car translated into the Digital Frontier via the portable digitizer, featuring Karma 4-wheel independent physics, nitro boost, and neon underglow.
  - `UTronLightCycle.uc`: 90° orthogonal snap steering with dynamic extruded solid light ribbon collision walls.
  - `UTronRecognizer.uc` & `UTronTank.uc`: Heavy military garrison hovercraft and combat tank.
- **Living Grid Cellular Automata:**
  - `UTronLifeTile.uc` & `UTronLifeTileClock.uc`: Ported Robin Bussell's Moore 8-neighbor cellular automata matrix to UE2.5 with player destabilization and spinout physics.
- **Social Hubs & I/O Gateways:**
  - `UTronHubGame.uc`, `UTronIOPort.uc`, `UTronRandomIOPort.uc`, `UTronCustomIOPort.uc`, and `UTronAIMLBridge.uc`.
- **Full Porting Guide:** Documented in `docs/UTron2004_Porting_Guide.md`.

### 📅 Phase 6: Unreal Engine 5.8+ AAA Modernization (Q3 2027–2028)
- Rebuilding the total conversion in modern Unreal Engine 5.8+:
  - Nanite micro-polygon architecture for colossal I/O Towers and MCP Citadels.
  - Lumen real-time dynamic global illumination for neon reflection bounces.
  - Chaos physics for voxel derez detonations.
  - Fully integrated neural AI agent suites for program conversations.

### 🎬 Transmedia Motion Picture: *Tron Re-Digitized*
- **Directory:** `D:\Projects\Filmmaking\Tron Re-Digitized`
- **Narrative:** Discovery and deployment of a portable handheld digitizer.
- **Key Assets:** Cyber performance sports car, digital-to-real translation VFX.
- **Synergy:** Concept vehicles and high-res models will be compiled as drivable game vehicles in UT2004 and UE5.8+.
