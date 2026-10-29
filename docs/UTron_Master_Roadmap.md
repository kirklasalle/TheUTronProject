# 🔷 UTron — Master Production Roadmap

> **Platform:** Unreal Tournament 99 / GOTY (OldUnreal 469e) & UT2004 Bridge (UE2.5)  
> **Development Framework:** Unreal Agent Harness (`D:\Projects\unrealagentharness`)  
> **Active Target Root:** `G:\UnrealTournament`  
> **Production Date:** October 29, 2026  
> **Author & Lead:** Kirk LaSalle (ViRTUAL INTERACTiVE) & Antigravity AI  

---

## 🗺️ Master Milestone Architecture

```mermaid
timeline
    title UTron Master Production Roadmap
    Phase 1 : Canonical Codebase Assembly : Asset deduplication & non-UTron reference segregation (COMPLETE)
    Phase 2 : Clean UCC Build & Verification : 0-Error Multi-package compilation (UTron, UTronMedia, UTronMenu, UTronBrowser) (COMPLETE)
    Phase 3 : Robin's Living Grid System : Conway's Game of Life logic tiles & automated arena synthesis (CURRENT)
    Phase 4 : Arcade Suite & Combat Polish : Deadly DiscArena (DDA), Discs of Tron (DOT), Light Cycles, MCP Core
    Phase 5 : Vector HUD & Cockpit Integration : Minimalist circuit HUD, Derez meters, UAH Cockpit tools
    Phase 6 : Connected Mainframe HUBs : Central Mainframe Hub, I/O Beams, cross-server seamless travel
    Phase 7 : Campaign & RPG Architecture : Storyline Directives, Subroutine RAM slotting, Program stats
    Phase 8 : Public Release & Modern Bridge : GitHub/ModDB v1.0 Launch, UT2004 & UE5 porting
```

---

## 📅 Detailed Phase Breakdown

### Phase 1: Canonical Codebase Assembly & Asset Sanitization ✅ COMPLETE
*Objective: Unify historical backup archives into a canonical clean source tree in `G:\UnrealTournament`, while preserving historical backups.*

* [x] **Audit 3.2 GB archive (8,554 files)** and document all 50+ contributors.
* [x] **Enforce naming standard:** **Deadly DiscArena (DDA)** established across all specifications.
* [x] **Catalog & integrate missing genuine UTron classes** from the archive into `G:\UnrealTournament\UTron\Classes`:
  * *Weapons & Items:* `EnergyStick.uc`, `DeadlyDiscArena.uc`, `DeadlyDiscmatch.uc`, `UTronArena.uc`.
  * *Game Modes:* `UTronAS.uc`, `UTronCTF.uc`, `UTronDOM.uc`, `UTronLMS.uc`, `UTronDM.uc`, `UTronGameInfo.uc`, `DomainSubnet.uc`, `DomainSubnetPlus.uc`.
  * *Vehicles & Characters:* `CyclePawn.uc`, `LightCycle.uc`, `LightCycleB.uc`, `LightCycleR.uc`, `LightCycleY.uc`, `TankMesh.uc`, `Recognizer.uc`.
  * *Robin's Logic Tiles:* `votetile.uc` (integrating with `lifetile.uc`, `LifeTileClock.uc`, `Tile.uc`).
* [x] **Preserve untouched historical archive** at `D:\Projects\GameDevelopment\TheUTronProject\UTron Archive` for pristine digital preservation.

---

### Phase 2: Clean UCC Build & Package Verification ✅ COMPLETE
*Objective: Achieve zero-error clean compilation across all core UTron packages using OldUnreal 469e.*

```mermaid
graph LR
    UTMedia["1. UTronMedia.u (22.2 MB)<br/>(Sounds, Textures, Music)"] --> UTron["2. UTron.u (17.9 MB)<br/>(248 Classes, Weapons, DDA, Tiles)"]
    UTron --> UTMenu["3. UTronMenu.u (5.89 MB)<br/>(GUI, Cyber Menus)"]
    UTMenu --> UTBrowser["4. UTronBrowser.u (22.1 KB)<br/>(Server Browser Tabs)"]
```

* [x] **Package Build 1: `UTronMedia.u`** — Compiled cleanly (22.21 MB).
* [x] **Package Build 2: `UTron.u`** — Compiled cleanly with **0 errors** (17.91 MB, 248 classes).
* [x] **Package Build 3: `UTronMenu.u`** — Compiled cleanly with **0 errors** (5.89 MB).
* [x] **Package Build 4: `UTronBrowser.u`** — Compiled cleanly with **0 errors** (22.11 KB).
* [x] **Engine Asset Population:** Restored 50+ `.utx` texture packages, 12 `.uax` audio packages, 4 `.umx` module soundtracks, and 43 `.3d` vertex meshes.
* [x] **Map Library Restoration:** Restored 100+ authentic maps (`UTron-DDA-*`, `Cycle-Map*`, `DM-Tron*`) to `G:\UnrealTournament\Maps`.
* [x] **Live Dedicated Server Execution:** Headless execution verified on `UTron-DDA-Disctutor.unr` running `UTron.DeadlyDiscmatch`.
* [x] **UAH Test Harness Gate:** Ran `test_harness.py`: All 129 test cases passed in 20.80s (**100% OK**).
* [x] **UnrealEd Configuration:** Synchronized `G:\UnrealTournament\System\UTronEditor.ini` with active packages.

---

### Phase 3: Robin’s Living Grid & Cellular Automata Synthesizer 🟡 CURRENT FOCUS
*Objective: Deploy and operationalize Robin Bussell’s Conway’s Game of Life logic tile system for dynamic tactical arena gameplay.*

* [x] **Core Logic Classes Restored:** `lifetile.uc`, `votetile.uc`, `LifeTileClock.uc`, `tile.uc`, `diffuser.uc`, `wirenode.uc`.
* [ ] **Automated Tile Array Generator in UAH:** Extend `FormulaEngine.py` to synthesize parametric $N \times M$ floor grids of `lifetile` actors wired to a central `LifeTileClock`.
* [ ] **Mover & Trap Interlocking:** Wire tile `Touch()`/`UnTouch()` event triggers to rising neon cover blocks, drop-down death voids, and flux barriers.
* [ ] **Spinout Physics Optimization:** Refine `tile.uc` `spinout` physics state where damaged tiles tilt and plummet into the void.
* [ ] **Living Grid Test Arena (`UTron-DDA-LivingGrid.unr`):** Procedurally build and verify a playable arena testing Conway's automata rules under player and bot disc fire.

---

### Phase 4: Arcade Suite & Combat Polish
*Objective: Perfect the 4 core arcade pillars with authentic 1982 movie physics and cyber-combat feel.*

* [ ] **Deadly Disc Mechanics:** Refine ricochet angular retention, return trajectories, catch-timing, and wall sparks.
* [ ] **Deadly DiscArena (DDA) Mode:** Polish round resets, per-round lives counter, and spectator camera orbits.
* [ ] **Discs of Tron (DOT) Mode:** Platform recoil, chasm falling physics, Bit tracking, and Sark AI speech taunts.
* [ ] **Light Cycle 90° Ribbon Physics:** Wall clipping collision, instantaneous 90-degree turning vectors, and speed boosts.
* [ ] **MCP Core Boss Encounter:** Giant rotating cone shield, central vulnerability portal, and barrage projectile phases.

---

### Phase 5: Vector HUD & Cockpit Integration
*Objective: Deliver the authentic 1980s vector-display aesthetic and seamlessly bind to Unreal Agent Harness.*

* [ ] **Phosphor Glow Vector HUD:** Cyan/amber scanline borders, disc count rings, segment integrity bars, and compass radar.
* [ ] **Native UAH Cockpit Actions:** Connect 1-click procedural spawning in `palette_ut99_utron.py` directly to UnrealEd viewports.
* [ ] **Real-time Map Health Monitor:** Track BSP node limits (<48k nodes, <1,500 actors) during procedural level building.

---

### Phase 6: Connected Mainframe HUBs & Map Servers
*Objective: Create interconnected server infrastructure for seamless multi-game universe navigation.*

* [ ] **Central Mainframe Hub (`UTron-HUB-Mainframe.unr`):** Gateway sector with portals to Arcade Arenas, Light Cycle Grids, and I/O Towers.
* [ ] **Seamless Map Server Handoff:** Client travel scripts routing players between discrete map servers.
* [ ] **Persistent High Scores:** Global scoreboard replication across interconnected nodes.

---

### Phase 7: Storyline Campaign & RPG Architecture
*Objective: Implement the program evolution progression and narrative campaign.*

* [ ] **Program Architecture RPG:** Memory allocation (RAM slots), Subroutine loadouts, Code Optimization tiers.
* [ ] **Single-Player Chapter Flow:**
  * *Chapter 1: The Games Grid* (Survival against Sark's recruits).
  * *Chapter 2: Escape to the Wastelands* (Light cycle pursuit into derelict mainframe sectors).
  * *Chapter 3: The I/O Tower* (Prayer to the Users, receiving the identity encryption).
  * *Chapter 4: The Heart of the MCP* (Infiltrating the core sanctum and disintegrating the master control program).

---

### Phase 8: Public Release & Multi-Engine Modern Bridge
*Objective: Deliver polished v1.0 release and establish bridge to UT2004 and modern UE5.*

* [ ] **GitHub / ModDB Public Repository Launch:** Clean repository featuring Hero banner, full documentation, and open-source packages.
* [ ] **Self-Extracting Installer:** UMOD / one-click installer for vanilla UT99 GOTY and OldUnreal 469e.
* [ ] **UT2004 Code Port Bridge:** Porting weapon physics and meshes to UT2004 Karma physics engine.
* [ ] **Modern UE5 Digital Preservation:** Exporting canonical vertex meshes and audio into an archival Unreal Engine 5 showcase.
