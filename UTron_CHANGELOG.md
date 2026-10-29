# 🔷 UTron — Changelog

> All dates and changes reconstructed from archive files, timestamps, README notes, chat logs, email correspondence, and modern restoration commits.

---

## [Phase 2: Restoration & Build Milestone] — 2026-10-29

### Added & Restored
- **0-Error Package Compilation:** Successfully compiled all four core Unreal Tournament packages into `G:\UnrealTournament\System`:
  - `UTron.u` (17.91 MB, 248 classes)
  - `UTronMedia.u` (22.21 MB, media/fonts/particles)
  - `UTronMenu.u` (5.89 MB, UI/cyber-menus)
  - `UTronBrowser.u` (22.11 KB, master server/GameSpy browser)
- **Restored Game Modes & Logic Classes:**
  - `UTron.lifetile` & `UTron.votetile` — Conway's Game of Life cellular automata and consensus voting logic by Robin Bussell.
  - `UTron.DeadlyDiscArena` & `UTron.DeadlyDiscmatch` — Authentic namesake mode with immediate Deadly Disc spawning and round handling.
  - `UTron.EnergyStick` — Classic 1982 movie hand-to-hand melee baton weapon extending `MeleeWeapon`.
  - `UTron.UTronAS`, `UTron.UTronCTF`, `UTron.UTronDOM`, `UTron.UTronLMS`, `UTron.UTronDM` — Full suite of cybernetic UTron tournament variants.
  - `UTron.DomainSubnet` & `UTron.DomainSubnetPlus` — Complex network subnet territory control ruleset.
  - `UTron.UTronArena` — Dedicated arena weapon replacement mutator.
- **Restored 100+ Authentic Maps to `G:\UnrealTournament\Maps`:**
  - `UTron-DDA-Discs_Of_Tron.unr`, `UTron-DDA-Disctutor.unr`, `UTron-DDA-LC-LightCycleGrid.unr`, `UTron-DDA-UTron-Beta-Sarks Arena.unr`, `UTron-DDA-UTron-MesaSimulation-BETA(WORKING).unr`.
  - Complete series of `Cycle-Map*.unr`, `DM-5cubes*.unr`, `DM-Tron*.unr`, `DOM-UTRON-*.unr`, `AS-Tron*.unr`.
- **Restored Audio, Soundtracks & Textures to Engine Tree:**
  - 50+ `.utx` texture packages (`Arcade.utx`, `UTron.utx`, `UTron1-7.utx`, `UTron-Basics.utx`, `UTron-BIG.utx`, `UTronHUD5-9.utx`, `tronmov1.utx`, `TRON-Old.utx`).
  - 12 `.uax` audio packages (`AIvoice.uax`, `Ddisc.uax`, `SFX.uax`, `TronMale.uax`, `UTronSounds.uax`, `UTronVideoWarrior.uax`).
  - 4 `.umx` Wendy Carlos tracker module soundtracks (`teknotron.umx`, `Utronmap1.umx`, `Utronmap2.umx`, `UTrontekno.umx`).
  - 43 `.3d` raw vertex mesh pairs in `UTron\Models`.
- **Live Server & Harness Verification:**
  - Verified live headless dedicated server execution with `ucc.exe server UTron-DDA-Disctutor.unr?game=UTron.DeadlyDiscmatch -log` with ticking actors and 0 crashes.
  - Verified Unreal Agent Harness test suite: all 129 tests passed in 20.80 seconds (**100% OK**).
  - Aligned `G:\UnrealTournament\System\UTronEditor.ini` EditPackages for clean UnrealEd launching.

### Fixed
- Fixed OldUnreal 469e UCC compiler crashes caused by missing ActorX `.PSK`/`.PSA` skeletal directives by restoring authentic UE1 vertex mesh imports (`_a.3d` / `_d.3d`).
- Fixed missing LightCycle model references by mapping `LightCycle_a.3d` / `_d.3d` to `OffsetLightCycle` in `CyclePawn.uc`.
- Fixed missing audio import references for `CyclePawn` (`LoopHum.wav`, `Turn.wav`, `CYCLEengine.wav`) and `TeamChangeClient` (`Pick.wav`, `Over.wav`).
- Fixed missing light cycle wall panel meshes (`panel2x4`, `panel4x4`, `panel8x4`, `panel12x4`) and skin textures (`BlueTexture.pcx`, `RedTexture.pcx`).
- Fixed missing UI textures for `TeamChangeClient` (`base.pcx`, `Blue0.pcx`, `Blue1.pcx`, `Red0.pcx`, `Red1.pcx`).
- Fixed enum identifier mismatch in `UTronArena.uc`.

---

## [Unreleased] — 2026-10-28 — Project Revival & Archive Audit

### Added
- Complete archive audit of 8,554 files (3.2 GB)
- Contributor registry identifying 50+ team members
- Project documentation suite (README, PRD, STATUS, Guides, GDD, Implementation Plan, Roadmap, Market Research)
- Hero banner image for GitHub repository (`UTron_Hero_Banner.jpg`)
- Duplicate file analysis (343 excess files identified)
- Non-UTron file classification (61 Unreal native classes, 32 third-party mutators)

### Changed
- Project planning updated for modern completion strategy
- Critical correction enforced: **Deadly DiscArena (DDA)** established as authentic namesake.

---

## [Alpha 4.1] — ~Early 2002

### Changed
- Refined UMOD packages for cleaner installation
- Updated game type configurations

---

## [Build 02-07-2002] — 2002-02-07

### Added
- Complete disk image release candidate (`UTron02072002.umod`, 92 MB)
- rsync file synchronization system (set up by Robin/zedsquared)
- Network code for Discs of Tron weapons and maps
- UTron browser tabs and server browser integration
- `UTronBrowserModFact.uc` — custom mod browser factory
- `UTronBrowserModLink.uc` — browser link class
- `UTronStartMatchCW.uc` — match configuration client window
- `UTronMultiplayerMenu.uc` — custom multiplayer menu

### Changed
- Disc bug fixes: aesthetic sync with movie reference
- Texture consolidation effort (P-Man leading)
- All maps now require `UTron-` prefix naming convention

### Team
- New mapper team recruited: GammingGoblin, GranoblasticMan, Headhunter420, DarkPlanetOnline, Maelström, pudddesign, Tantalus
- New modelers: JeDiDrako (Patrick Rühl), BISHOP (Denny Unger)
