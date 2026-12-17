# 🔷 UTron — Project Changelog

All notable changes to the **UTron Total Conversion for Unreal Tournament (1999 / GOTY)** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to Semantic Versioning where applicable.

---

## [2.0.0] - 2026-12-17 (Clean-Core Blueprint Rebuild & 7-Gate Certification)

### Clean-Core v2.0 Architecture, Asset Vault Hygiene & Multi-Engine Parity
- **Clean-Core Blueprint Rebuild (`docs/UTron_v2_Master_Blueprint.md`):** Archived all `388` historical non-GPL 2000–2002 `.uc` files into `Archive/LegacySource2002/`, pruned `109` unreachable dead/duplicate classes from active packages while preserving all `19` map-ABI `UTron.*` classes across the `77` `.unr` levels, and compiled **5/5** UT99 packages (`UTron.u`, `UTronMedia.u`, `UTronMenu.u`, `UTronBrowser.u`, `UTronRecovery.u`) with **`0` errors and `0` warnings** (`tools/Test-FullBuild.ps1 -FailOnWarnings`).
- **Clean-Room MIT Server Browser (`LIC-02`):** Replaced all `9` GPLv2-tainted 2002 `UTronBrowser` classes with a 100% MIT-licensed 3-class OldUnreal/333networks server browser (`master.oldunreal.com`, `master.333networks.com`).
- **Retail-Collision Elimination & Media Deduplication (`REL-01`, `REL-02`):** Verified package imports across all `77` `.unr` maps, removed `Music/Nali.umx` + `15` zero-import shadow/duplicate media binaries (`78.39 MB` saved), added `find_retail_collisions()` in `tools/curate_maps.py` and `Release/Build_Release.ps1`, restored `FlynnSkins.utx`, `GuardSkins.utx`, `SarkSkins.utx`, and `UTronDeco.u`, repaired `System/UTronProject.ini` (`LangPaths`, clean `ServerPackages`, re-indexed `ListFactories[0..12]`), and added `System/UTronEditor.ini` + all skin/voice `.int` files.
- **3D Meshes, Skeletal Jai-Lai PSA & Bosses (`tools/generate_v2_meshes.py`):** Generated 22-bone skeletal `JaiLai.PSA` (145 frames across 11 sequences matching `JaiLai.PSK`), curved 3D `JaiLaiM` pickup, 302-frame 1st-person `GuardStaff`, 32-frame animated `UTronMCPCoreBoss` + 8-sector destructible `UTronMCPShieldRing`, and 1982 wedge-canopy `UTronDigitronCar` (*Apex Digitron*).
- **Gameplay, AI, Security & Map Wiring (`CRIT-01..09`, `SEC-01..07`, `MAP-01..06`):** Added `UTronCycleBot` (`LightCycleGame`), `UTronTankBot` + free-steering `TankMesh` (`TankGame`), deterministic `UTronWeaponReplaceMutator` (`UTronDDA` / `UTronDOT` / `UTronArcadeClassic`), travel-persistent `UTronQuestInventory` + `UTronQuestTrigger` + live `IpDrv.TcpLink` `UTronAIMLTcpClient` (`127.0.0.1:8089`, `UTronRedigitized`), bounded `UTronCommander` / `UTronSpectator`, replicated `Wall.RepCollisionRadius`, repaired all 10 `UTronMedia` voice packs (including `UTronAIVoice.All.*`), wired the 4 I/O Tower discipline portals + return uplinks + multi-rider `PlayerStart` expansion, and hardened `.github/workflows/{ci,sync-wiki}.yml` + `mcp>=1.30.0` dependency floors.
- **UT2004 v2.0 Upgrade (`UTron2004.u` + `.ucl`):** Rebuilt with **`0` errors and `0` warnings** (`717,669` bytes), embedding real UTron `.3d` meshes, neon `.pcx` textures, and 1982 `.wav` audio cues, FIFO-capped planar light-wall ribbon collision (`MaxTrailSegments=120`), authoritative `ServerTurn90` RPC, live `TcpLink` AIML bridge, fixed `UTronArcadeMenu` travel URLs, and UAH `v3.4.0` watertight-certified `.t3d` arenas (`DOT-DiscsOfTron2004.t3d` elevated combat pedestals).

---

## [1.0.0-Beta.8] - 2026-12-04 (Roadmap Execution, Follow-Ups & Full Rebuild)

### Canonical 4-Gametype Roster, UT2004 Rebuild & Production Pipeline
- **Canonical 4-Gametype Map Architecture (`UTronMenu`, `UTronProject.ini`):** Enforced exact rosters in `UTronStartGameCW.uc` / `UTronMenuStartMatchClientWindow.uc` and restored `Maps/DOT-gridbug.unr`: *Discs of UTron Arcade* (1 map: `DOT-$TipTRONicIV`), *UTron Arcade Classic* (5 maps: I/O Tower 4-portal hub `UTron-IO-Center2-Beta1` + `UTron-Tank-IOTower-42`, `UTron-LC-LightCycleGrid`, `DOT-gridbug`, `UTron-AST-UTron-Beta-CommandCenter`), *Deadly Disc Arena* (open mapper roster), and *UTron Redigitized* (5-stage *Tron Re-Digitized* campaign in `UTronQuestManager.uc`).
- **DeadlyDisc Unowned Pickup Fix:** Guarded `DeadlyDisc.CheckTarget()`, `state Pickup.beginstate()`, and `auto simulated State idle` (`Timer`/`Begin`) when `Owner == None`, eliminating map-placed `DeadlyDisc` `Accessed None` warnings across `DOT-gridbug` and achieving `9/9` `issues=0` in `Test-ServerSmoke.ps1`.
- **Package-Stem Collision Closure (`REG-02`):** Verified `Textures/UTron.utx` (unused 59-class code package) and `Sounds/Tron.uax` (0 map sound imports), archived both via `git mv` into `Archive/`, and reduced `maps_with_multiple_package_candidates` from `33` to `0` across all `77` active maps.
- **2-Client UT99 469e Netplay Soak (`tools/Test-NetplaySoak.ps1`):** Verified **45/45** checks (`ServerSetCycleSpeed`, `ServerToggleCycleWall`, bounded `RegisterTrailWall`, `DestroyWalls`, `UTronIOPort.IsAllowedDestination`) plus **2/2** sequential live `UnrealTournament.exe` loopback clients welcomed and map-loaded against an active bot-populated dedicated server.
- **UT2004 Patch 3374 Rebuild (`tools/Test-FullBuild2004.ps1`):** Rebuilt `Release/UT2004/UTron2004.u` (`90,681` bytes) and `UTron2004.ucl` (`4,968` bytes) with `0` errors (`ucl_exit=0`), compiling `SEC-06` `UTronIOPort.IsAllowedDestination`, `UTronAIMLBridge`, and `UTronArcadeMenu`.
- **GP Bots & Living Grid CA Fixes + Benchmarks (`NOV-04`, `NOV-05`):** Fixed `GPMaster.uc` (`sortgenes()` index, `breednewpool()`, `crossover()`, `mutate()`, `eval()` survival bonus), `GPnode.uc`/`GPTlookAhead.uc` `None`/precedence guards, `LifeTileClock.uc`/`sync_clock.uc` float sleep division, and `lifetile.uc`/`Tile.uc`/`diffuser.uc` neighbor bounds/logs; verified via `tools/Test-RDBenchmarks.ps1` (`GP BENCH 73/73 PASS`, `CA BENCH 47/47 PASS`, `0` `Accessed None`).
- **Off-Machine Archive Backup & Blender + UnrealEd Knowledgebase:** Added read-only `tools/Backup-UTronArchive.ps1` (`-VerifyOnly` & external mirror + SHA-256 manifest) and authored [Blender & UnrealEd Production Pipeline](docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md) covering Blender $\to$ UT99 (469e/469f) and UT2004 (v3374) + `AgentHarness`/`AgentBridge` integration.
- **Release Packaging (`Release/Build_Release.ps1`):** Added `System\UTronProject.int` and automatic output directory creation; verified full build output `UTron-Release-1.0.0-Beta.8.zip` (`163.64 MB`, `188` files + `SHA256SUMS.txt`).

### Reproducible Build, Netplay & Security Hardening
- **Full-Source Rebuild (`REPRO-01`):** Restored missing `#exec` build assets with provenance (`tools/restore_build_assets.py`, `tools/export_assets.py`, `tools/extract_vertex_mesh.py`, `tools/organize_archive.py`), fixed `DomainSubnetPlus.uc` flag/HUD/scoreboard defaults and `CyclePawn.uc` `UTronPawns` on-demand skin loading, and rebuilt all 4 core `.u` packages cleanly via isolated `tools/Test-FullBuild.ps1` (0 errors, 5 pre-existing warnings). Synced rebuilt `System/UTron*.u` and `System/UTronRecovery.u` with 1:1 source-to-binary class parity.
- **Server-Authoritative Cycle Physics (`CRIT-03`, `CRIT-04`):** Added `ServerSetCycleSpeed` / `ServerToggleCycleWall` RPCs in `CyclePawn.uc`, plus a bounded per-rider intrusive linked list (`Wall.NextRiderWall`, `RegisterTrailWall`, `MaxTrailWalls=120`) and O($N_{\text{rider}}$) `DestroyWalls()` cleanup.
- **I/O Port Allow-List (`SEC-06`):** Added `IsAllowedDestination()` (`bAllowExternalTravel=False`, `AllowedHosts[16]`) to `UTron/Classes/UTronIOPort.uc` and `UTron2004/Classes/UTronIOPort.uc` to block untrusted external `ClientTravel` redirects.
- **Tooling & Verification:** Added `tools/requirements-catalog-mcp.lock`, ABI-aware `cache_interpreter()` in `tools/test_catalog_mcp_server.py`, and proxy-immune localhost opener in `tools/test_aiml_server.py`. Made `tools/Test-CycleLifecycle.ps1` and `tools/Test-DiscRecovery.ps1` self-contained against repository packages. Verified: `pytest -v tools/` (78 passed, 1 skipped, 53 subtests passed), `Test-ServerSmoke.ps1` (5/5 maps started, 0 issues), `Test-CycleLifecycle.ps1` (182 checks, 20 cycles), `Test-DiscRecovery.ps1` (194 checks, 20 cycles, 0 errors/warnings).
- **Provenance, Collision & R&D Documentation:** Added [Asset Provenance & Collision Register](docs/UTron_Asset_Provenance_and_Collision_Register.md) (`LIC-01`, `NOV-07`, `NOV-08`, `REG-02`, read-only `UTron Archive/` backup & `AssetLibrary/` workflow) and [GP & Living Grid R&D Track](docs/UTron_RD_Track_GP_and_Living_Grid.md) (`NOV-04`, `NOV-05`), and updated [Due-Diligence Report](docs/UTron_Engineering_Due_Diligence_2026-12-04.md) and `UTron_STATUS.md`.

### Due-diligence remediation (initial source/config pass)
- Added the [engineering due-diligence report](docs/UTron_Engineering_Due_Diligence_2026-12-04.md).
- Security: removed the hard-coded `GamePassword` from four game types and the
  `admin/admin` WebAdmin defaults. Hardened `tools/utron_aiml_server.py` (4 KB body cap,
  threaded HTTP, socket timeouts, an accept loop that survives bad clients, no wildcard
  CORS, whole-word keyword routing, deterministic quote choice). `update_console.py` and
  `update_player.py` no longer modify files on import and default to a dry run.
- Tests: `tools/test_aiml_server.py` now starts the server on ephemeral ports and asserts
  replies; previously it passed with no server running.
- Gameplay: rewrote `DeadlyDisc.RateSelf` (bots rated the disc 0); fixed operator
  precedence and None checks in `Discflying.Tick`, the always-zero `Rand(1)` bounce
  jitter and `bDebug=True`; the Light Cycle HUD binds to its own owner; spawn heading is no
  longer reset to East and `SnapRotation` rounds to the nearest axis; the server rejects
  180-degree reversals and throttles `ServerMoveInfo`; removed per-frame debug logs.
- Config: Deadly Disc Arena and the Botmatch default now point at `UTron.UTronDDA`
  (`UTronTeamGame` never existed); fixed the `EMP` MetaClass; every default map now
  exists; removed duplicate `[UTron.UTronDDA]` / practice-session keys, keeping the last
  value of each (the one the engine used); restored `TronHealth.uc` from the archive for
  `DM-Tron1-Beta3.unr`.
- Release: `Build_Release.ps1` packages from an explicit manifest, fails on missing files
  and writes `SHA256SUMS.txt`; the UMOD manifest requires UT 469 and lists the INI,
  third-party map dependencies and the optional `UTronRecovery` group;
  `Build_UTron2004.bat` restores the previous package when `UCC make` fails.
- Docs: corrected unverified rebuild, test-count and "100% operational" claims.

## [Unreleased] - 2026-11-01

### Beta resource recovery and managed catalogue follow-up
- Recovered compatible 201-frame Disc sources and original material slots using
  local UE Viewer export from the newer working arcade beta; preserved originals.
- Added opt-in `UTronRecovery` package, INT, tested installer and restored Jai-Lai
  launcher. Retains original weapon identity; repairs mesh binding, animation-
  driven projectile presentation and catch ownership after weapon switching.
- Passed 194 native checks / 20 throw-return-block trials with zero compile
  errors/warnings; local-client textured rendering and Fire-release projectile
  creation verified. Legacy game/HUD warnings and release/network gates remain.
- DOT recovery grants Jai-Lai explicitly, but reports its missing attack/catch
  animation assets rather than claiming the weapon is restored.
- Bound recovered UTron GuardStaff rod geometry as the Cycle Baton placeholder;
  182 native checks / 20 mount/dismount trials passed. Final artwork/client
  framing and deployment of the cycle lifecycle remain pending.
- Added preservation-first full project/archive/installed-resource SQLite
  catalogue under `.mcp`, incremental refresh, duplicate/object/source searches,
  ZIP-member indexing and local read-only stdio MCP tools. Unsupported/corrupt
  container coverage remains explicitly reported.
- See [recovery procedure](docs/UTron_Beta_Disc_Recovery.md) and
  [catalogue operation](docs/UTron_Resource_Catalogue.md).

### Owner-directed core-gameplay restoration
- Implemented a distinct Cycle Baton and authority-side CyclePawn lifecycle:
  dismount retains one baton/default disc, seals the active trail, restores
  walking appearance/collision/speed; selected baton + Fire validates and mounts.
  Legacy exit/enter shortcuts no longer toggle remount; rejected mounts preserve
  inventory and notify the rider.
- Fixed on-foot cycle skins to use actual UTronPawns team textures; added that
  package to the project server INI. Initial baton presentation was a text prompt;
  the later placeholder recovery is recorded above.
- Added reproducible isolated native compile/server lifecycle tests: 181 checks
  and 20 mount/dismount cycles passed; 0 errors, 17 pre-existing unused-local
  warnings and no object-resolution warnings. Client replication, HUD/artwork,
  full-tree build and production deployment are not certified.
- Developer loadout now conditionally grants the baton to on-foot CyclePawn;
  full spawn hooks, Diffuser and pickup HUD/effect integration remain pending.
- Formalized curated map prefixes and HUD/UI contracts for each primary,
  legacy and standalone-test gametype; no heritage-map rename or menu migration
  is implied by the documentation standard.
- Marked Deadly Disc owner-reported texture/animation/control failure as P0,
  with the supplied beta as the working comparison baseline.
- Corrected DiscArena and both INT registrations from nonexistent `DiskAmmo`
  to the actual `DiscAmmo` class; this lookup correction is not a disc
  visual/control restoration or a compiled-package deployment.
- Reproduced a Disc asset/build blocker with native beta/current script exports:
  current compiled first-person mesh binding is missing, required 201-frame
  Disc model sources are absent, and the available DeadlyDisc model has only
  82 frames. Native LodMesh 3d export is unsupported; full-tree compilation
  also stops on missing UTronIntroHUD logo source. No incompatible asset
  substitution or wholesale beta-package deployment was performed.
- Specified dedicated Cycle Baton inventory on dismount and selected baton +
  primary Fire mounting, with authority/clearance/replication acceptance gates.
- Added and registered the **UTron Dev Inventory** source prototype for six
  existing weapons and 11 inventory pickups. Isolated compiler validation passed
  with zero errors/warnings; full spawn hooks, pickup HUD/effects, Diffuser tool
  remain pending. The subsequent cycle implementation is recorded above.
  No compiled live package was replaced.
- Current phase: UT99 core-gameplay restoration; next phase: per-gametype HUD
  integration and curated playable-map pilots. Broader ports remain downstream.

### Audited
- Repository-wide static code/documentation audit and focused UTron harness
  checks; recorded verification limits and prioritized open findings.
- Inspected 131 UT99 map name/import tables: 82 unique hashes, 34 duplicate
  groups, and eight maps importing classes absent from current source.

### Added
- Preservation-first `tools/curate_maps.py`: read-only inventory, hash-pinned
  external working copies and limited T3D source-class checks, with offline tests.
- UT99/TRON-specific map-curation playbook, evidence gates and pilot queue.
- Read-only beta-reference comparison and newest-working/fallback/repair queue;
  found 11 distinct beta map revisions not byte-identical to the current library.
- Clarified three product lanes and ReDigitized quest/NPC/I/O graph requirements.
- Companion `utron-map-curation` coding-agent skill in the sibling
  UnrealAgentHarness checkout; existing profile changes left untouched.

### Documentation
- Established current audit/status precedence over historical readiness claims.
- Corrected active package/build guidance, replaced timestamp-based archive
  relocation with preservation-first curation, and documented the release hold.
- Repaired 18 image links in the docs README.
- No original maps, compiled assets or gameplay source changed.

## [1.0.0-Beta.7] — 2026-10-31

### Added & Fixed — UI HUD Frame Resolution Scaling, Rogue Radar Elimination, DDA Direct Spawn & Guaranteed Deadly Disc Equipping
- **HUD Frame Resolution Scaling (`UTronTeamHUD.uc`):**
  - Resolved major widescreen & high-resolution scaling flaw where row 3 (`HUD4x1`, `HUD4x2`, `HUD4x5`) was rendered off-screen due to `canvas.SizeX / 5.0` being incorrectly used for vertical Y positioning.
  - Implemented exact 5x4 responsive grid using `TileW = Canvas.ClipX / 5.0` and `TileH = Canvas.ClipY / 4.0` with `Canvas.DrawTile()`, snapping all 11 perimeter frame tiles flush against display boundaries across any resolution (1080p, 1440p, 4K, ultrawide).
  - Fixed uninitialized `OldClipX` bug in `PostRender()` that corrupted canvas clipping on the left edge.
  - Added full-screen `Canvas.SetClip(Canvas.ClipX, Canvas.ClipY)` and `Canvas.SetOrigin(0, 0)` canvas reset prior to rendering master frame.
  - Re-anchored `PowerCycles` status readout to `(3.62 * TileW, 0.58 * TileH)` scaled proportionally to `TileH`.
  - Scaled damage static `HUDfx` tiles to match exact `TileW` and `TileH` frame grid.
- **Rogue Radar Elimination (`RadarHUDMutator.uc`, `UTronDDA.uc`, `UTronGameInfo.uc`):**
  - Removed unwanted `RadarHUDMutator` auto-spawning from `UTronDDA.PreBeginPlay()` and `UTronGameInfo.PreBeginPlay()`, completely removing the stray circular compass and `Max Range: 150` text that clashed behind the top-left HUD header.
- **Secondary Menu & Waiting Room Trap Bypass (`UTronDDA.uc`):**
  - Removed `BringRoleWindow(NewPlayer)` call in `PostLogin()`, eliminating the intrusive green "Select Arena" popup window and speech/orders menu on match start.
  - Removed `bSpawnInTeamArea` waiting room redirect (`FindWaitingRoom()`) in `Login()`, allowing players to spawn directly into the combat arena on standard `PlayerStart`s.
  - Set `bRequireReady = False` and `bSpawnInTeamArea = False` in default properties and `PreBeginPlay()`.
- **Guaranteed Deadly Disc Equipping Across All Maps & Gametypes (`DeadlyDisc.uc`, `UTronTournamentPlayer.uc`, `UTronDDA.uc`, `UTronGameInfo.uc`, `UTronTournamentGameInfo.uc`):**
  - Added missing `AmmoName=Class'UTron.DiscAmmo'` to `DeadlyDisc.uc` default properties, ensuring weapon initialization properly assigns active ammo and enables standard weapon switching.
  - Upgraded `UTronTournamentPlayer.EnsureDeadlyDisc()` to spawn `DeadlyDisc` clean of player encroachment collision, call `BecomeItem()`, `AddInventory()`, `GiveAmmo()`, `SetSwitchPriority()`, and `WeaponSet()`, and unconditionally equip and bring up the disc.
  - Removed `(bRequireReady && (CountDown > 0))` blocking in `UTronDDA.AddDefaultInventory()` and `UTronGameInfo.AddDefaultInventory()`, guaranteeing immediate weapon provisioning upon spawn.
  - Corrected legacy typos from `"UTron.DealyDisc"` to `"UTron.DeadlyDisc"` across `UTronTournamentGameInfo.uc`, with fallback default to Deadly Disc if player PRI is unassigned.
- **Legacy Map Compatibility & Domain Architecture (`UTron.Tronmatch`):**
  - Created `Tronmatch.uc` extending `UTronGameInfo` and registered in manifests, resolving load failures across 22 classic maps.
  - Configured four official game domain map filters in match setup and map list menus (*UTron Arcade Classic*, *Discs of UTron Arcade*, *Deadly Disc Arena*, *UTron Redigitized*).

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
