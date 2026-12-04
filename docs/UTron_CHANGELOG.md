# 🔷 UTron — Project Changelog

All notable changes to the **UTron Total Conversion for Unreal Tournament (1999 / GOTY)** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to Semantic Versioning where applicable.

---

## [Unreleased] - 2026-11-01: UT99 core-gameplay restoration

### Added / clarified
- [Beta Disc recovery and Jai-Lai/baton asset findings](UTron_Beta_Disc_Recovery.md):
  194 disc checks / 20 trials, local-client rendering and projectile creation;
  182 cycle checks / 20 trials with rod placeholder. Opt-in addon delivery,
  not full release certification.
- [Managed project/archive catalogue with local stdio MCP](UTron_Resource_Catalogue.md);
  hash variants, object searches and explicit container coverage.
- Cycle Baton and authoritative mount/dismount are implemented in source:
  181 checks / 20 cycles passed in an isolated UT99 server. Final artwork,
  client/HUD qualification and deployment remain pending.
- [Formal map prefixes, per-gametype HUD/UI and P0 restoration gates](UTron_Gameplay_Standards_and_Restoration_Plan.md).
- UTron Dev Inventory source prototype and INT labels; isolated compiler passed
  with 0 errors/warnings. Full spawn hooks, pickup HUD/effects, Diffuser tool and
  full client/visual qualification remain pending; no live package deployment
  or complete-gameplay certification.
- Deadly Disc owner-reported regression and Cycle Baton lifecycle are current P0;
  HUD integration and curated vertical slices are next. See the
  [canonical changelog](../CHANGELOG.md) for current evidence.

## [1.1.0-Alpha.3] — 2026-10-29

### Added — Phase 6 Modernization Architecture Blueprint & UT2004 Launchers
- **Phase 6: Unreal Engine 5.8+ AAA Modernization Blueprint (`docs/UTron_UE5_Modernization_Architecture.md`):**
  - Master architectural specification for recreating UTron with Nanite micro-polygon architecture, Lumen dynamic global illumination, and Substrate multi-layer shaders.
  - Chaos Physics simulation specifications for the Apex Digitron Sports Car (`BP_ApexDigitron`), 90° Light Cycle ribbon extruders, and Chaos geometry derez voxel fracturing.
  - Next-gen Niagara VFX and continuous collision detection (CCD) for elevated Jai-Lai ball kinematics.
  - Autonomous neural NPC agents with local ONNX / Gemini Live integration for procedural emergent storylines.
- **UT2004 1-Click Game Launchers (`Release/UT2004/` and `G:\UnrealTournament2004`):**
  - `Launch_UTron2004_JaiLai.bat`: Instantly boots into the high-velocity Jai-Lai arena with the Cesta arm launcher and ball physics.
  - `Launch_UTron2004_DiscsOfTron.bat`: Instantly boots into the Discs of Tron platform colosseum.
  - `Launch_UTron2004_HubCity.bat`: Boots into the non-lethal persistent social hub metropolis.
  - `Launch_UTron2004_Vehicles.bat`: Launches the Onslaught grid with drivable Digitized Sports Cars, 90° Light Cycles, Tanks, and Recognizers.
- **Website Live AI Integration (`TheUTronProject`):**
  - Connected the in-browser I/O CRT Terminal to the live `utron_aiml_server.py` daemon (`127.0.0.1:8088/chat`) with quick persona query shortcuts for `[ASK BIT]`, `[ASK TRON]`, `[ASK SOLA]`, `[ASK FLYNN]`, `[CHALLENGE SARK]`, and `[STATUS]`.
  - Added Phase 5 UT2004 showcase cards and transmedia film callout box on `index.html`.

---

## [1.1.0-Alpha.2] — 2026-10-29

### Added — Transmedia Film Bible, UT2004 Maps & Live AIML Daemon (Options 1, 2, 3)
- **Option 1: *Tron Re-Digitized* Screenplay & Production Bible (`docs/film/`):**
  - Completed full 18-minute short film screenplay (`Screenplay_Tron_ReDigitized.md`) in standard industry format, featuring the Portable Digitizer (PD-4), the Apex Digitron sports car, the high-stakes Jai-Lai colosseum match against Sola, and the escape to the Central I/O Spire.
  - Authored comprehensive `Production_Bible.md` detailing character profiles (Kaien, Sola, Sark-09, Bit), vehicle specifications (`UTronDigitizedSportsCar`), and mapping 30+ visual render assets and motion video clips to specific film scenes.
- **Option 2: Playable UT2004 Level Architecture (`Maps/UT2004/`):**
  - `JL-JaiLaiColosseum.t3d`: Dedicated Jai-Lai Arena colosseum with parabolic rear walls, elevated gladiatorial perches, goal scoring rings, living automata floor matrix (`UTronLifeTile`), and `UTronJaiLaiCesta` weapon pickups.
  - `DOT-DiscsOfTron2004.t3d`: Dual circular combat pedestals, floating deflector plates, and abyss lighting for 1v1 disc combat against Commander Sark.
  - `ONS-GameGrid2004.t3d`: Colossal $8192 \times 8192$ Game Grid arena for Light Cycles, Digitized Sports Cars, Recognizers, and Tanks.
  - Automated parametric level synthesizer: `tools/generate_ut2004_maps.py`.
- **Option 3: Live Python AIML & Neural In-Game Server Daemon (`tools/`):**
  - `tools/utron_aiml_server.py`: Standalone multi-threaded daemon listening on HTTP port `8088` (REST `/chat` and `/health`) and TCP socket port `8089`.
  - Context-aware cyber persona routing for `Bit`, `Tron`, `Flynn`, `Sola`, `Commander Sark`, and `MCP`.
  - Verification test suite: `tools/test_aiml_server.py` — 100% tests passing across HTTP REST and raw TCP socket interfaces.
  - *Correction (2026-12-04):* the server is a keyword lookup table, not a neural model, and these tests passed even with no server running because they swallowed every exception. Both were fixed in the 2026-12-04 hardening; see the [due-diligence report](UTron_Engineering_Due_Diligence_2026-12-04.md).

---

## [1.1.0-Alpha.1] — 2026-10-29

### Added — Phase 5: Unreal Tournament 2004 (UE2.5) Dual-Track Porting & Jai-Lai Elevation
- **Master UT2004 Package (`UTron2004.u`):** Successfully authored and compiled 38 UnrealScript classes with **0 Errors and 0 Warnings** targeting Unreal Tournament 2004 (Builds 3369–3374) at `G:\UnrealTournament2004\System`.
- **Signature Jai-Lai Digital Sport System:**
  - `UTronJaiLaiCesta.uc`: Curved arm scoop weapon featuring primary velocity sling and secondary magnetic catch/deflection field ($80\%$ damage reduction, up to $3.0\times$ counter-strike escalation).
  - `UTronJaiLaiBall.uc`: 3D kinetic orb projectile with realistic parabolic reflection, coefficient of restitution ($e = 0.92$), Magnus aerodynamic spin curve, and $+15\%$ kinetic charge increase per ricochet.
  - `UTronJaiLaiGame.uc`: Dedicated Jai-Lai Arena game type with digital court bounds, round scoring, and announcer sound cues.
- **Transmedia Motion Picture Vehicle Cross-Pollination (*Tron Re-Digitized*):**
  - `UTronDigitizedSportsCar.uc`: Performance sports car translated into the Digital Frontier via the handheld portable digitizer, built on `ONSRV` with Karma 4-wheel independent physics, nitro boost, and neon underglow.
  - `UTronLightCycle.uc`: 90° orthogonal snap steering with dynamic extruded solid light ribbon collision walls (`UTronLightCycleTrailSegment.uc`).
  - `UTronRecognizer.uc` & `UTronTank.uc`: Heavy military garrison hovercraft and combat tank.
- **Living Grid Cellular Automata in UE2.5:**
  - `UTronLifeTile.uc` & `UTronLifeTileClock.uc`: Ported Robin Bussell's Moore 8-neighbor cellular automata matrix with interactive player destabilization and spinout physics.
- **Social Hubs & I/O Network in UT2004:**
  - `UTronHubGame.uc`, `UTronIOPort.uc`, `UTronRandomIOPort.uc`, `UTronCustomIOPort.uc`, and `UTronAIMLBridge.uc`.
- **Dual-Track Source Repository Synchronization:** Mirrored all 38 classes to `TheUTronProject/UTron2004/Classes` and staged release binaries in `TheUTronProject/Release/UT2004/`.
- **Documentation:** Created comprehensive `docs/UTron2004_Porting_Guide.md`.

---

## [1.0.0-Beta.5] — 2026-10-29

### Added — 3D Cyberpunk Three.js Arcade Clones & Jai-Lai Ball Physics
- **Deadly Discs 3D Arcade Clone (`arcade.html`):** Faithful recreation of Bally Midway's 1983 *Discs of Tron* arcade classic. Dual elevated circular combat pedestals, floating reflective deflectors, 3D torus disc ricochet mechanics, deflector shield dome, and Sark AI opponent.
- **Light Cycle 90° Arena 3D Clone (`arcade.html`):** Authentic 1982 arcade Light Cycle simulation with instant 90-degree cornering, solid glowing vertical light ribbon trails, 3D player and opponent vehicle meshes, and boundary collision derez.
- **Jai-Lai 3D Energy Court with Authentic Ball Physics (`arcade.html`):** Re-engineered Deadly Discs colosseum into high-velocity Jai-Lai digital court. Equipped with 3D **Jai-Lai Cesta** arm launcher, realistic 3D projectile kinematics ($\vec{v} + \vec{g}\Delta t$), coefficient of restitution ($e = 0.92$), Magnus spin curve, parabolic rear-wall banking, and spacebar rebound catch mechanism.
- **3D Interactive Model Showcase (`arcade.html`):** Real-time Three.js viewer with 360° orbit/pan/zoom for Deadly Disc, Light Cycle, and MCP Core models, complete with wireframe toggles and 4 glowing palette presets.
- **Glassmorphic Cyberpunk HUD & Web Audio Synth:** Glassmorphic translucent HUD with cyan/gold telemetry, real-time capacitor gauges, and retro 80s arcade chiptune sound synthesis via the Web Audio API.

### Changed — Website UI Refinement & Offline Catalog Resilience
- **Hero Frame De-cluttering:** Removed redundant middle `<h1>UTRON TOTAL CONVERSION</h1>` text on `index.html` per user feedback. Streamlined hero layout to showcase the authentic FIGlet Tron ASCII banner, subtext, and hero concept illustration cleanly.
- **123-Image Archival Media Gallery Offline Fix:** Packaged all 123 cataloged historical assets into `scripts/archive_catalog_data.js` (`window.ARCHIVE_GALLERY_CATALOG`). Bypasses browser `file://` protocol CORS limitations, ensuring the full gallery, filters, search, and lightbox modal load instantaneously in offline environments without a local HTTP server.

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
