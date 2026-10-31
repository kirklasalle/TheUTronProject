# 🔷 UTron — Project Changelog

All notable changes to the **UTron Total Conversion for Unreal Tournament (1999 / GOTY)** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to Semantic Versioning where applicable.

---

## [1.0.0-Beta.8] — 2026-10-31

### Added & Fixed — Map Filtering by Game Domain, Tronmatch Legacy Fix & Universal Deadly Disc Auto-Equip
- **Legacy `UTron.Tronmatch` Game Class (`Tronmatch.uc`):**
  - Created compatibility class `UTron.Tronmatch` extending `UTronGameInfo`.
  - Instantly resolves package import failures across **22 classic UTron maps** (e.g. `DM-UTron1-Beta7`, `DM-Tron1-Beta3`, `DM-UTron-DiskArena-BETA4`, `UTron-BootSector-1`, `UTron-DiskArena`, etc.) that stored `DefaultGameType=Class'UTron.Tronmatch'` in their `LevelInfo`.
  - Resolves UnrealEd 2.2 crashes when opening or previewing legacy maps.
- **Game Domain Map Filtering (`UTronMenu`):**
  - Updated `IterateMaps()` in `UTronMenuStartMatchClientWindow`, `UTronStartGameCW`, and `LoadMapList()` in `UTronMenuMapListCW` to filter maps strictly by the active Domain Type:
    - **UTron Arcade Classic:** Displays exclusively Tank maps (`UTron-Tank-`), Gridbug maps (`Gridbug-`, `Bug-`), Light Cycle maps (`Cycle-`, `UTron-LC-`, `DDA-Tron_BikeGame_`), and MCP Boss maps (`AS-Tron-Command-Center`, `AS-UTron-Beta-CommandCenter`, `UTron-AST-`, `MCP-`).
    - **Discs of UTron Arcade:** Displays exclusively DOT maps (`DOT-`), Discs of Tron maps (`DM-Discs_Of_Tron`, `UTron-DDA-Discs_Of_Tron`, `UTron-DDA-Disc_of_UTron`), and Jai-Lai series battle maps (`JL-`, `UTron-JL-`).
    - **Deadly Discs Arena:** Displays exclusively DDA maps (`DDA-` and `UTron-DDA-`).
    - **UTron Redigitized:** Displays IO pipeline maps (`UTron-IO-`, `*IOTower*`, `UTron-BootSector-`), City & Hub maps (`DC-`, `UTron-DC-`, `*Citytest*`), and all digital frontier / adventure / DOM / DM maps.
- **Universal Deadly Disc Auto-Equip & Weapon Priority:**
  - Implemented authoritative `EnsureDeadlyDisc()` in `UTronTournamentPlayer.uc` executing across `PostBeginPlay()`, `Possess()`, `TravelPostAccept()`, and respawn, guaranteeing the Deadly Disc is always present and active on all player pawns.
  - Corrected empty `AddDefaultInventory` in `UTronDDA.uc`, stripping generic UT weapons (`ImpactHammer`, `Enforcer`, `Translocator`) and auto-equipping `DeadlyDisc`.
  - Added clean default weapon provisioning to `UTronArcadeGame.uc` and `UTronDM.uc`.

---

## [1.0.0-Beta.7] — 2026-10-31

### Added & Enhanced — Three Core Game Domains & Menu Architecture
- **Discs of UTron Arcade (`UTronDOT`):**
  - Updated GameName to `"Discs of UTron Arcade"` in Domain Type dropdown.
  - Multi-combatant arena expansion (up to 4 combatants) with Sark boss level logic.
  - Guaranteed auto-equipping of signature **Deadly Disc** and **Jai-Lai** weapons upon spawn/restart.
- **UTron Arcade Classic (`UTronArcadeClassic`):**
  - Integrated full 4-directional discipline selection: Light Cycles, Battle Tanks, Gridbug Hive, and MCP Core Boss battle penetrating the rotating shield wall.
  - Arcade 3-life progression with bonus life every 10,000 points, arcade scoreboard integration, and authentic MCP entrance voice lines.
- **UTron Redigitized (`UTronRedigitized`):**
  - Open World Server HUB total conversion game mode connecting seamless sector portals.
  - Integrated Robin Bussell's Living Tile & Automata Manager (`UTronLivingTileManager`) for synchronized logic grids, clock ticks, and environmental puzzles.
  - Integrated Conversational AI & AIML Bridge (`UTronAIMLBridge`) for interactive NPC dialogue and Central Scrutiniser guidance.
  - Canonical Short Film storyline quest: escape to the real world through the I/O pipeline using the portable digitizer in a high-performance Tron vehicle while pursued by an upgraded MCP.
  - Modular open-world/open-source quest architecture allowing community modders and AI agents to author and attach custom sector storylines.
- **Menu System & Localization Alignment:**
  - Corrected `"UTron Game Domian"` typo to `"UTron Game Domain"` across `UTronStartMatchCW`, `UTronMenuStartMatchCW`, and `UTronStartGameCW`.
  - Registered all game types and preferences in `System/UTronProject.int` and `System/UTron.int` across engine (`G:\UnrealTournament\`) and repo paths.

---

## [1.0.0-Beta.6] — 2026-10-31

### Added & Fixed — Film-Accurate Wall Geometry, Spawn Clearance, Speed Mechanics & Controls
- **Authentic Wall Geometry & Growth Ramp:**
  - Implemented 16-frame animated lead ramp mesh (`panel_lead`) that smoothly grows from the cycle's rear wheel (18 uu) up to full cycle roof height (36 uu) at `LastWallSpot`.
  - Re-anchored permanent 128 uu wall blocks (`panel4x4`) with fixed 36 uu height and `DrawScale = 1.0`, permanently eliminating all vertical stretching, stepped walls, or oversized geometry.
  - Adjusted `PrePivot = vect(0,0,-14.0)` so cycle wheels make contact with the floor.
- **Player Start Orientation & Spawn Clearance:**
  - In `LightCycleGame.RestartPlayer()`, player now spawns oriented 180° away from the perimeter wall, facing directly toward the open arena center (`vect(0,0,0)`).
  - Forward 600 uu trace check verifies clearance, preventing instant start crashes.
- **Dual-Mode Speed & Throttle Mechanics:**
  - Holding `W`: Accelerates cycle by +20% while pressed.
  - Holding `S`: Decelerates cycle by -20% while pressed.
  - Double-Tap `W`: Engages **Turbo Boost** (+35% speed burst to 1890 uu/s) for 4.0 seconds.
  - Double-Tap `S`: Engages **Airbrake** (-50% speed reduction to 700 uu/s) until single-pressing `W` to restore normal arena speed.
- **Start/Stop Trail Generation (`ToggleCycleWall`):**
  - Added player command and keybinding to toggle trail wall emission on/off at will.
- **Stop & Exit Light Cycle (`ExitCycle` / `EnterCycle`):**
  - Added dismount capability allowing player to stop bike, seal trail, and dismount on foot with their **Deadly Disc**, with ability to remount.
- **Authentic 1982 Film Crash Effect (`LightCycleCrashFX`):**
  - Integrated expanding shockwave ring (`UT_RingExplosion`), 16 high-intensity geometric derez spark fragments (`DIGHitSpark`), and cybernetic explosion audio upon arena or trail impact.
  - Respawn on click restored in `state Dying`.
- **Cybernetic HUD Telemetry & -=UTRON=- Keybindings:**
  - Added non-intrusive bottom-left HUD status readout displaying speed, boost countdown, airbrake status, trail emission state, and controls.
  - Populated `UTronKeyBindings` in `UTronMenu` under Section `"Light Cycle Arena & Vehicles"`, fully accessible via the `-=UTRON=-` menu tab.

---

## [1.0.0-Beta.5] — 2026-10-31

### Fixed — Light Cycle Arena Physics, Visuals, Controls & UI Scaling
- **Cycle Pawn Texturing & Team Coloration:**
  - Bound texture index 1 (`NUM=1`) of `OffsetLightCycle` to `JLightCycleB_01` (Blue), `JLightCycleR_01` (Red), `JLightCycleG_01` (Green), and `JLightCycleY_01` (Yellow).
  - Dynamically resolved team skin in `setTeamSkin()` to reflect player selection (`Warrior Elite`, `ViRUS`, `Video Warrior`, `Hacker`).
- **Cycle Scaling & Ground Alignment:**
  - Scaled cycle mesh to `DrawScale=1.800000` matching the intro race mesh (`LightCycleB`/`LightCycleR`).
  - Adjusted `CollisionHeight=32.000000` so wheels make flush contact with grid floor (eliminated floating gap).
- **Continuous Trail Wall Generation:**
  - Removed `PHYS_Walking` restriction from `CyclePawn.ProcessMove()`, ensuring walls drop continuously during all movement states.
  - Attached wall origin directly to bike rear wheel position (`Location - vector(Rotation) * 55.0`).
  - Implemented continuous dynamic resizing from `LastWallSpot` to rear wheel, cleanly sealing corners on 90° turns.
- **Neon Wall Meshes & Textures:**
  - Generated authentic 3D panel models (`2x4panel`, `4x4panel`, `8x4panel`, `12x4panel`) with exact aspect ratios and unlit two-sided flags.
  - Authored authentic Tron glowing energy ribbon textures (`WallBlueTexture`, `WallRedTexture`, `WallGreenTexture`, `WallYellowTexture`).
- **1st-Person Camera & Controls:**
  - Added camera orientation snap to new heading upon 90° dodge turns in 1st-person mode.
  - Reduced mouse look sensitivity by 40% (`32.0 -> 19.2`) exclusively during Light Cycle operation.
- **DX11 HUD Dynamic Resolution Scaling:**
  - Re-anchored right-aligned team icon and score display in `LightCycleHUD.DrawTeam()`, replacing unconstrained 1024x1024 icons with a resolution-clamped `DrawTile` presentation.
  - Fully visible and properly aligned across 1080p, 1440p, 4K, and ultra-wide aspect ratios.

---

## [Unreleased] — Phase 4: World Storyline, Hubs & Quests

### Planned
- Interactive Hub sectors connecting Game Grid arenas to the I/O Tower.
- Quest scripting engine integrating Central Scrutiniser NPC dialogues.
- Multi-tier tournament progression ladders with authentic arcade scoring.

---

## [1.0.0-Beta.4] — 2026-10-31

### Fixed — Light Cycle Arena Mechanics & Visual Presentation
- **Player Selection & MultiSkin Synchronization:** Fixed `CyclePawn.ApplyTeamSkin` and `CyclePawn.Tick` to dynamically monitor `PlayerReplicationInfo.Team` and player options. When selecting Guard / Red (Team 0), Warrior Elite / Blue (Team 1), Video Warrior / Green (Team 2), or Hacker / Yellow (Team 3), both cycle body texture (`Skin`, `MultiSkins[0]`, `MultiSkins[1]`) and light trail wall textures seamlessly update to the matching team color.
- **Fixed-Height Modular Wall System:** Resolved stepped/growing wall height distortion. Generated 3D wall models (`20square`, `2x4panel`, `4x4panel`, `8x4panel`, `12x4panel`) maintaining a strictly uniform 64 uu height and 4 uu thickness with `DrawScale = 1.0`, preventing vertical stretching and height stepping.
- **Glowing Neon Wall Textures:** Authored vibrant high-contrast 256-color PCX textures (`BlueTexture.pcx`, `RedTexture.pcx`, `GreenTexture.pcx`, `YellowTexture.pcx`) with bright glowing top energy cores, translucent lower barriers, and full `bUnlit=True` glow.
- **Four-Layer Collision & Crash System:** Implemented instant cycle crashes on both player trail walls and arena boundary geometry:
  1. `HitWall(HitNormal, WallActor)`: Catches BSP perimeter boundary collisions.
  2. `Bump(Other)`: Catches actor collisions against opponent walls, player cycles, and movers.
  3. `Touch(Other)`: Catches trigger and overlapping volume collisions.
  4. `CheckObstaclesAhead(DeltaTime)`: Proactive forward lookahead trace preventing high-speed clipping through geometry.
- **1st-Person Camera & Mouse Look Refinements:**
  - Snapped 1st-person view heading instantly on 90° turns (`Dodge`), aligning with 3rd-person behavior.
  - Reduced mouse look sensitivity by 40% (`11.52` multiplier) while piloting the Light Cycle for tight cinematic arena navigation.

---

## [1.0.0-Beta.3] — 2026-10-29

### Added — Phase 3: Robin's Living Grid & Cellular Automata
- **Living Grid Formula Synthesizer:** Implemented `FormulaEngine.generate_utron_living_grid` for programmatic synthesis of $N \times M$ automata floors wired to `UTron.LifeTileClock`.
- **Procedural Automata Patterns:** Added support for classic Conway automata configurations: `glider`, `blinker`, `pulsar`, `checkerboard`, `all_alive`, and `random`.
- **Deadly DiscArena Colosseum Generator:** Implemented `FormulaEngine.generate_utron_living_grid_arena` generating a complete gladiatorial colosseum with sunken living grid basin, perimeter battle perches, Deadly Discs, and bot pathing.
- **Agent Harness Quick Actions:** Added 1-click procedural blueprint buttons for Robin's Living Grid and Living Grid Colosseum in `ui/palette_ut99_utron.py`.
- **Automated Verification:** Added unit test suite in `test_harness.py` (`test_utron_living_grid_generates_automata_matrix` and `test_utron_living_grid_arena_generates_playable_colosseum`). 131/131 tests passing.

### Added — GitHub Canonical Repository & Release Pipeline
- **Private GitHub Repository:** Initialized and published canonical repository to `https://github.com/kirklasalle/TheUTronProject` on `main`.
- **Clean Project Structure:** Established the canonical Unreal Tournament installation hierarchy (`System/`, `Maps/`, `Textures/`, `Sounds/`, `Music/`, `UTron*/Classes/`, `Release/`, `docs/`).
- **Release Packaging Suite:** Created `Release/UTron_Installer_Manifest.ini` and `Release/Build_Release.ps1` for generating distribution UMOD installers and release ZIPs.
- **High-Resolution Visual Assets:** Generated and embedded 6 full-widescreen cybernetic illustrations:
  - `hero_banner.jpg` (Hero Banner)
  - `utron_architecture.jpg` (Modular System Blueprint)
  - `deadly_disc_combat.jpg` (Deadly Disc Arena Combat)
  - `lightcycle_grid.jpg` (Light Cycle 90° Grid Racing)
  - `living_grid_tiles.jpg` (Robin's Living Grid Automata System)
  - `mcp_core.jpg` (Master Control Program Core Boss Encounter)

### Verified — Due Diligence Audit
- **Clean Compilation:** Recompiled all 4 packages to 0 errors and 5 cosmetic variable warnings.
- **Model Restoration:** Restored 18 missing vertex mesh pairs from 2001-2002 backups and configured safe fallback proxies for 3 missing geometries. Total: 77 models.
- **Dedicated Server Stability:** Validated headless server execution under OldUnreal v469e with 0 GPFs and nominal 60 fps clock rate.

---

## [1.0.0-Beta.2] — 2026-10-29

### Added — Master Package Compilation & Asset Population
- Compiled all 4 core packages: `UTron.u`, `UTronMedia.u`, `UTronMenu.u`, `UTronBrowser.u` with 0 compilation errors.
- Restored 131 playable maps to `Maps/`.
- Restored 49 texture packages (.utx), 15 audio packages (.uax), and 4 music soundtracks (.umx).
- Corrected game mode nomenclature to **Deadly DiscArena (DDA)** across all documentation and classes.

---

## [1.0.0-Beta.1] — 2026-10-28

### Added — Archive Ingestion & Historical Audit
- Audited 3.2 GB historical archive across 8,554 files.
- Cataloged 50+ international contributors and modders from 2000–2002.
- Drafted master documentation suite (PRD, GDD, Implementation Plan, Roadmap, Market Research, User Guide, Developer Guide).
