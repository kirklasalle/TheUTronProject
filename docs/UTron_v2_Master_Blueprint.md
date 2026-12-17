# UTron v2.0 Clean-Core Master Blueprint

**Project:** *The UTron Project — Total Conversion*  
**Lead Creator & Architect:** Kirk LaSalle (`ViRTUAL INTERACTiVE`)  
**Target Runtimes:** Unreal Tournament 99/GOTY (`OldUnreal Patch 469e`) & Unreal Tournament 2004 (`OldUnreal Patch 3374`)  
**Asset & Level Harness:** Unreal Agent Harness (`UAH v3.4.0`, `unrealed99-mcp`, `ut99_mesh_compiler.py`, `UniversalLevelTranspiler`)  
**License:** MIT License (100% clean-room code; zero GPLv2+ third-party contamination)

---

## 1. Architectural Mandate

The **UTron v2.0 Clean-Core Rebuild** replaces `941` accreted 2000–2002 UnrealScript files (archived intact under `Archive/LegacySource2002/`) with a cohesive, modular, server-authoritative v2.0 codebase built directly over:
1. **Vaulted `AssetLibrary/` & Curated Media (`Textures/`, `Sounds/`, `Music/`, `UTron/Models/`):** Preserving 100% of authentic 3D character/weapon/vehicle/enemy meshes, character skin packages (`TronSkins`, `SarkSkins`, `FlynnSkins`, `GuardSkins`, `UTronPawns`), `1,138+` voice/SFX cues, and tracker music—with zero retail UT99/UT2004 package collisions.
2. **The 19-Class Binary Map-ABI Contract (`77` Curated `.unr` Maps):** Binary import inspection across all `77` `.unr` maps proved that only `19` `UTron.*` actor classes are serialized inside maps:
   `Tronmatch`, `LightCycleB`, `LightCycleR`, `Recognizer`, `diffuser`, `DeadlyDisc`, `EXPLODER`, `GridSnap`, `Gridbug`, `MPLP`, `MPLPGuardmode`, `MPLPbooster`, `Mux`, `OmniBlock`, `Tron`, `TronHealth`, `overclocker`, `recogtutor`, and `slapback`.
   Exporting all `19` symbols natively in v2.0 `UTron.u` guarantees **100% Day-1 binary compatibility with all 77 historical maps** while running entirely on modern v2.0 gameplay logic.
3. **Unified Multi-Engine State Machines (`UT99 469e` + `UT2004 v3374`):** Both engines implement identical rulesets, network trust boundaries, and 4-gametype progression loops.

---

## 2. The Four Canonical Game Domains

| # | Game Domain | UT99 Class / UT2004 Class | Canonical Map Roster & Core Loop |
| :--- | :--- | :--- | :--- |
| **1** | **UTron Arcade Classic** | `UTron.UTronArcadeClassic`<br>`UTron2004.UTronArcadeClassic` | **5 Canonical Maps:** `UTron-IO-Center2-Beta1.unr` (I/O Tower 4-Portal Hub) linking to:<br>1. *Battle Tanks:* `UTron-Tank-IOTower-42.unr` (`TankGame` / `TankMesh` with independent turret & `UTronTankBot` AI)<br>2. *Light Cycles:* `UTron-LC-LightCycleGrid.unr` (`LightCycleGame` / 90° `CyclePawn` & GP `UTronCycleBot` AI)<br>3. *Gridbugs:* `DOT-gridbug.unr` (96-frame spider swarm deactivation & survival)<br>4. *MCP Barrier:* `UTron-AST-UTron-Beta-CommandCenter.unr` (`UTronMCPCoreBoss` + rotating `UTronMCPShieldRing` barrier)<br>Features 3-lives arcade persistence, `PointsPerNewLife=10000` extra-life awards, and `HiScoreReplicationInfo`. |
| **2** | **Discs of UTron Arcade** | `UTron.UTronDOT`<br>`UTron2004.UTronDOT` | **1 Canonical Map:** `DOT-$TipTRONicIV.unr` (`DOT-DiscsOfTron2004.ut2` on UT2004).<br>Concentric arena disc combat with `DeadlyDisc` ricochet/block/deflection, concentric ring platform hazards (`UTronDOTRingController`), Sark wave announcements, and derez void rules. |
| **3** | **Deadly Disc Arena** | `UTron.UTronDDA` (4-Team) & `UTron.Tronmatch` (FFA)<br>`UTron2004.UTronDiscArena` | **Open Community/Tribute Roster:** All `DDA-*`, `UTron-DDA-*`, `DM-Tron*`, `JL-*` / `UTron-JL-*` (Jai-Lai), and secondary `DOT-*` maps.<br>4 factions (`Warrior Elite`, `Video Warrior`, `ViRUS`, `Hacker`), full `DerezBody` FX, clean `GoalTeamScore`/`TimeLimit` resolution, and automatic `UTronWeaponReplaceMutator` converting any legacy stock UT99 weapons into UTron weapons (`MPLP`, `EMP`, `DeadlyDisc`, `EnergyORB`, `GuardStaff`). |
| **4** | **UTron Redigitized** | `UTron.UTronRedigitized` & `UTron.UTronHubGame`<br>`UTron2004.UTronHubGame` | **Single-Player / Multiplayer Co-Op RPG Storyline & Server Hub:** `DC-UTron-Cyberic-SECTOR4b.unr`, `UTron-BootSector-1.unr`, `DM-UTron-Citytest*`, `DM-UTron-MesaSimulation-*`.<br>5-stage *"Tron Re-Digitized"* escape campaign (`REDIG_01..05`) backed by per-player `travel` `UTronQuestInventory`, map-placed `UTronQuestTrigger` objectives, Robin's Living Grid Cellular Automata (`lifetile`, `VoteTile`, `NeuralTile`, `diffuser`), async `IpDrv.TcpLink` `UTronAIMLBridge` (`127.0.0.1:8089` with offline persona fallback), and policy-enforced `UTronIOPort` portals. |

---

## 3. Clean-Core Package Decomposition

1. **`UTron` (`System/UTron.u`):**
   - **Gametypes & Rules:** `UTronGameInfo` (FFA base), `UTronTeamGameBase` (4-team base), `UTronDDA`, `Tronmatch`, `UTronArcadeGame`, `UTronArcadeClassic`, `UTronDOT`, `LightCycleGame`, `TankGame`, `UTronRedigitized`, `UTronHubGame`, `UTronIntro`, `UTronWeaponReplaceMutator`, `DiscArena`, `UTronDevInventory` (admin/offline-gated), plus dedicated `DDAMaplist`, `DOTMaplist`, `ArcadeMaplist`, `DMLCMaplist`, `RedigitizedMaplist`.
   - **Weapons & Projectiles:** `UTronTournamentWeapon`, `DeadlyDisc`, `DiscFlying` (replicated `ViewRotation` alt-fire swoop guidance, bounce/block/hostile `Slapback`, `Mux` fan-out), `DiscAmmo`, `dTrail` (`ROLE_None` client-only), `JaiLai` + `JaiLaiBall`, `CycleBaton`, `MPLP` + `MPLPproj` + `MPLPbooster` + `MPLPGuardmode`, `GuardStaff`, `EMP` + `EMP_proj` + `EMPfield`, `EnergyORB` + `Energy`.
   - **Subroutines & Pickups:** `UTronTournamentPickup` (`bNetOwner` HUD sync, dedicated-server safe), `GridSnap`, `Mux`, `overclocker`, `OmniBlock`, `slapback`, `TronHealth`, `IdentityDisc`.
   - **Vehicles, Pawns, Bosses & AI:** `UTronTournamentPlayer`, `Tron`, `Sark`, `Flynn`, `Guard`, `TronBot`, `SarkBot`, `FlynnBot`, `GuardBot`, `*Select` preview actors, `UTronSpectator` (`Bit` mesh, loop-capped), `UTronCommander` (`extends Commander`, respects `MaxCommanders`), `CyclePawn` + radius-replicated `Wall` + `LightCycleB`/`LightCycleR`/`LightCycleY` + `cycleMorph`, `TankMesh` (independent turret aiming + `TankShell`) + `UTronTankBot`, `Recognizer` + `RecognizerBot` + `recogtutor`, `Gridbug` (verified 96-frame sequence table + aggressive bot/player attitude), `Bit` companion, `UTronMCPCoreBoss` + `UTronMCPShieldRing`, `Central_Scrutiniser` (bounded wave director), and `GPMaster`/`GPnode` (`extends Object`)/`GPinfo`/`GPCyclebot`/`UTronCycleBot`.
   - **Living Grid, Quests, AIML & Portals:** `lifetile`, `VoteTile`, `NeuralTile`, `diffuser`, `caLitPlayers`, `UTronLivingTileManager`, `EXPLODER`, `UTronQuestManager`, `UTronQuest`, `UTronQuestInventory` (`travel`), `UTronQuestTrigger`, `UTronAIMLBridge` (`IpDrv.TcpLink` + rich offline fallback), `UTronIOPort`, `UTronRandomIOPort`, `UTronCustomIOPort`.
   - **HUDs & Scoreboards:** `UTronHUD`, `UTronTeamHUD`, `LightCycleHUD`, `UTronIntroHUD`, `UTronSpectatorHUD`, `UTronFFAScoreBoard`, `UTronTeamScoreBoard`, `ArcadeHiScoreBoard`, `UTronDOTScoreBoard`, `HiScoreReplicationInfo`.
2. **`UTronMedia` (`System/UTronMedia.u` + `System/UTronMedia.int`):**
   - Clean `UTronVoicePack` hierarchy exporting `TronVoice`, `SarkVoice`, `FlynnVoice`, `GuardVoice`, `MCPVoice`, `BitVoice`, `UTronFemaleAIVoice`, `UTronMale1Voice` with bounds-checked `SetOtherMessage` (`recipient != None`, `Team < 4`) and verified `.uax` group paths.
3. **`UTronMenu` (`System/UTronMenu.u`):**
   - Modular `UMenu` extension (~20 clean classes): `UTronConsole`, `UTronRootWindow`, `UTronMenuBar`, `UTronGameMenu`, `UTronMultiplayerMenu`, `UTronOptionsMenu`, `UTronStartMatchCW`, `UTronMapListCW`, `UTronBotConfigCW`, `UTronRulesCW`, `UTronPlayerSetupCW` — zero duplicate trees, zero modal lockups.
4. **`UTronBrowser` (`System/UTronBrowser.u` + `System/UTronBrowser.int`):**
   - 100% clean-room MIT server browser extending `UBrowser` against `master.oldunreal.com:28900` and `master.333networks.com:28900` with dedicated UTron gametype filter tabs.
5. **`UTron2004` (`UTron2004/Classes/*.uc` + Custom Packages + `.ut2` Maps):**
   - Server-authoritative 90° `UTronLightCycle` (`MaxTrailWalls=120`, directional box/segment wall collision instead of circular cylinders), `UTronIdentityDisc`, `UTronJaiLaiCesta`, `UTronTank`, `UTronRecognizer`, `UTronDigitizedSportsCar`, `UTronMCPCoreBoss`, `UTronQuestInventory`, `UTronAIMLBridge` (`TcpLink`), `UTronIOPort`, custom ported `.utx`/`.uax`/`.usx`/`.ukx` packages, and compiled `.ut2` maps.

---

## 4. Network Trust-Boundary Invariants

1. **Login Class Enforcement (`SEC-01`):** `UTronCommander` subclasses `Botpack.Commander` (never `TournamentPlayer`), strictly obeying `MaxCommanders` and never receiving weapons.
2. **Server RPC Validation (`SEC-02`, `SEC-04`, `SEC-08`):** Every client->server RPC validates non-null pointers, `Owner == Self`, array index bounds, server-enforced cooldowns (`NextTurboAllowedTime`), gametype policy flags (`bAllowWallToggle`), and `bAdmin` privilege before mutating server state or calling `SaveConfig()`.
3. **Deterministic Loop Bounds (`SEC-03`):** Zero unbounded `while` / `do..until` loops over dynamic actor lists or random `FRand()` sampling.
4. **Client Visual Isolation (`ARCH-01`):** Purely cosmetic effects (`dTrail`, aiming dots, HUD beacons) execute with `RemoteRole=ROLE_None` to prevent Listen-Server actor-channel storms.
5. **Retail Installation Safety (`REL-01`):** Release packaging rejects any file stem matching stock UT99 or UT2004 retail packages.
