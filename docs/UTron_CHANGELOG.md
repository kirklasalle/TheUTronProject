# 🔷 UTron — Project Changelog

All notable changes to the **UTron Total Conversion for Unreal Tournament (1999 / GOTY)** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to Semantic Versioning where applicable.

---

## [1.0.0-Beta.4] — 2026-10-29

### Added — Phase 4: Social Hubs, I/O Gateways & AIML Bot Bridge
- **Interactive Hub Game Type (`UTronHubGame`):** Implemented dedicated social metropolis game type with zero combat damage, spectator/chat focus, and persistent hub functionality.
- **Three-Tier I/O Gateway Network (`UTronIOPort`):**
  - `UTronIOPort`: Standard operator-designated jump gates targeting fixed server addresses.
  - `UTronRandomIOPort`: Quantum lottery port routing players randomly across a configurable server pool.
  - `UTronCustomIOPort`: Central console terminal allowing players to input arbitrary custom target addresses on the fly.
- **Conversational AIML Bot Bridge (`UTronAIMLBridge`):** Created non-blocking HTTP bridge actor for natural language bot chatter and RPG dialogues via TCP/IP sockets.
- **Agent Harness Procedural City Hub Generator:** Implemented `FormulaEngine.generate_utron_hub_city` generating a massive cybernetic digital city with skybox, elevated walkways, Central I/O Tower, and perimeter gateway nodes.
- **Stand-Alone Official Project Website:** Created responsive web portal at `D:\Projects\Websites\TheUTronProject` featuring interactive terminal simulators, filterable media gallery, multi-engine roadmap, and contributor recruitment.

### Changed — Media Authenticity & Historical Asset Integrity
- **Authentic In-Game Light Cycle Screenshots:** Replaced erroneous 1982 movie still (`historical_lightcycle_crash.jpg`) with authentic historical in-engine screenshots from the 1999–2003 archive:
  - `historical_lightcycle_ingame_hud.jpg`: Cockpit/pilot HUD view driving across the grid.
  - `historical_lightcycle_ued_preview.jpg`: UnrealEd 2.0 3D viewport preview of the Light Cycle vehicle mesh.
  - `historical_lightcycle_arena_pit.jpg`: In-game arena map screenshot of the dedicated Light Cycle combat pit.
- **Media Taxonomy Clarification:** Formally separated all repository visual media into `[1999–2003 Historical Archive]` vs. `[2026 AI Concept Illustration]` with explicit disclaimers.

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
