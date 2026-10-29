# ðŸ”· UTron Archive â€” Complete Audit Report

> **Project:** UTron: Total Conversion for Unreal Tournament 99/GOTY
> **Archive Location:** `D:\Projects\GameDevelopment\TheUTronProject\UTron Archive`
> **Audit Date:** October 28, 2026
> **Auditor:** Antigravity AI (commissioned by Kirk LaSalle)
> **Archive Size:** 3.2 GB | **Total Files:** 8,554

---

## Executive Summary

UTron is a landmark total conversion mod for Unreal Tournament (1999/GOTY Edition) that translates the world of the classic 1982 film **TRON** into the Unreal Engine. Conceived and led by **Kirk LaSalle** (alias: KennyLives / ViRTUAL INTERACTiVE) beginning in **2000**, the project assembled an international team of coders, modelers, mappers, texture artists, musicians, and beta testers over a 2+ year active development period (2000â€“2002).

The archive contains **8 versioned backup snapshots**, a comprehensive **SDK disk image**, **project images**, and a rich collection of documentation, chat logs, emails, and contact form submissions that chronicle the entire development history.

> [!IMPORTANT]
> This archive is a **historically significant artifact** of early-2000s game modding culture. It documents not just code and assets, but the collaborative process, community building, and creative vision of an era when modding communities shaped the gaming industry.

---

## 1. Archive Structure Overview

```mermaid
graph TD
    A["UTron Archive<br/>3.2 GB / 8,554 files"] --> B["UTron Backups<br/>Version Library"]
    A --> C["UTron SDK<br/>(Disk Image)"]
    A --> D["UTron Project<br/>Images"]
    
    B --> B1["Alpha 3<br/>75 MB / 2 files"]
    B --> B2["Backup 10-9-2001<br/>579 MB / 840 files"]
    B --> B3["Backup 5-15-2002<br/>171 MB / 2,307 files"]
    B --> B4["Backup Complete<br/>(Disk Image)<br/>279 MB / 590 files"]
    B --> B5["Beta<br/>Empty"]
    B --> B6["Development 11-3-2001<br/>174 MB / 425 files"]
    B --> B7["Alpha v4.1<br/>60 MB / 3 files"]
    B --> B8["Studio Dev Backup<br/>12-4-2001<br/>599 MB / 1,744 files"]
    
    C --> C1["Documentation"]
    C --> C2["Graphic Media"]
    C --> C3["Misc. System Files"]
    C --> C4["Mutator Collection"]
    C --> C5["Tools & Utilities"]
    C --> C6["Unreal Script"]
    C --> C7["UMODS & Installs"]
    C --> C8["tron3d / tronthemes"]
```

---

## 2. File Type Distribution Matrix

| File Extension | Count | Size (MB) | Description | UTron Relevance |
|:---:|:---:|:---:|:---|:---:|
| `.uc` | 1,877 | 5.98 | UnrealScript source code | â¬› Core |
| `.JPG` | 1,161 | 84.80 | Screenshots, concept art, reference photos | â¬› Core |
| `.PCX` | 1,152 | 47.71 | Textures (Unreal Engine native format) | â¬› Core |
| `.wav` | 844 | 39.62 | Sound effects and audio | â¬› Core |
| `.bmp` | 813 | 208.37 | Bitmap textures and screenshots | ðŸŸ¨ Mixed |
| `.3d` | 365 | 31.85 | 3D model files (Unreal vertex mesh) | â¬› Core |
| `.zip` | 358 | 706.18 | Compressed archives | ðŸŸ¨ Mixed |
| `.unr` | 308 | 188.05 | Unreal map files | â¬› Core |
| `.utx` | 227 | 534.21 | Unreal texture packages | â¬› Core |
| `.gif` | 154 | 5.20 | Web graphics, presentation images | ðŸŸ¦ Supporting |
| `.txt` | 113 | 0.43 | Documentation, readmes, chat logs | â¬› Core |
| `.exe` | 65 | 126.16 | Executables and tools | ðŸŸ¨ Mixed |
| `.u` | 56 | 75.34 | Compiled Unreal packages | â¬› Core |
| `.umod` | 39 | 726.09 | Unreal mod installer packages | â¬› Core |
| `.uax` | 34 | 33.54 | Unreal audio packages | â¬› Core |
| `.max` | 32 | 7.84 | 3DS Max source models | â¬› Core |
| `.tga` | 29 | 12.49 | Targa textures (high quality) | â¬› Core |
| `.avi` | 27 | 82.22 | Video files, animations | ðŸŸ¦ Supporting |
| `.t3d` | 25 | 3.36 | Unreal Editor brush/actor exports | â¬› Core |
| `.mp3` | 21 | 87.68 | Music tracks | â¬› Core |
| `.3DS` | 19 | 8.54 | 3DS model files | â¬› Core |
| `.ini` | 41 | 0.47 | Configuration files | â¬› Core |
| `.int` | 59 | 0.04 | Internationalization/localization | â¬› Core |
| `.eml` | ~8 | ~0.05 | Email correspondence | ðŸŸ¦ Supporting |
| `.htm/.html` | 68 | 0.71 | Web presentations, documentation | ðŸŸ¦ Supporting |

---

## 3. Version History Timeline

```mermaid
flowchart LR
    A["2000<br/>Project<br/>Inception"] --> B["Alpha 3<br/>~early 2001<br/>75 MB"]
    B --> C["Dev Build<br/>Nov 3, 2001<br/>174 MB"]
    C --> D["Backup<br/>Oct 9, 2001<br/>579 MB"]
    D --> E["Beta<br/>Sep 9-12, 2001<br/>UTron Beta Full"]
    E --> F["Studio Dev<br/>Dec 4, 2001<br/>599 MB"]
    F --> G["Alpha v4.1<br/>~early 2002<br/>60 MB"]
    G --> H["Full Backup<br/>Feb 7, 2002<br/>279 MB"]
    H --> I["Final Backup<br/>May 15, 2002<br/>171 MB"]
```

| Version | Date | Files | Size | Key Milestones |
|:---|:---|:---:|:---:|:---|
| **Alpha 3** | ~Early 2001 | 2 | 75 MB | Alpha UMOD packages |
| **Development Build** | Nov 3, 2001 | 425 | 174 MB | Core engine classes, Unreal 1 source integration |
| **Backup 10-9-2001** | Oct 9, 2001 | 840 | 579 MB | Full development snapshot with complete UT source |
| **Beta (Sep 2001)** | Sep 9â€“12, 2001 | â€” | â€” | First closed beta test distributed to testers |
| **Studio Dev Backup** | Dec 4, 2001 | 1,744 | 599 MB | Most complete single-version snapshot |
| **Alpha v4.1** | ~Early 2002 | 3 | 60 MB | Refined alpha UMOD packages |
| **Complete Disk Image** | Feb 7, 2002 | 590 | 279 MB | Full compiled release candidate |
| **Final Backup** | May 15, 2002 | 2,307 | 171 MB | Last known backup with latest code |

---

## 4. Core Game Systems & Architecture

### 4.1 Character Classes (Tron Universe)

| Character | Class | Base Class | Description |
|:---|:---|:---|:---|
| **Flynn** | `Flynn.uc` | `UTronTournamentMale` | The protagonist "User" â€” Kevin Flynn from the film |
| **Tron** | `Tron.uc` | `UTronTournamentMale` | The heroic security program |
| **Sark** | `Sark.uc` | `UTronTournamentMale` | The villain commander program |
| **Guard** | `Guard.uc` | `UTronTournamentMale` | MCP's enforcement programs |
| **MCP** | `MCP.uc` | (Character class) | The Master Control Program |
| **Grid Bug** | `gridbug.uc` | `Actor` | Roaming NPC creatures on the Game Grid |
| **Recognizer** | (via recogtutor) | NPC/Vehicle | The iconic flying pursuit vehicle |
| **SarkGiant** | `SarkGiant.uc` | `TournamentMale` | Giant Sark boss variant |

### 4.2 Weapons System

| Weapon | Class | Description |
|:---|:---|:---|
| **Deadly Disc** | `DeadlyDisc.uc` | The signature Tron identity disc â€” throwable, lockable, returnable |
| **Disc Flying** | `DiscFlying.uc` | The disc projectile â€” physics-driven with swooping, homing, wall bounces |
| **MPLP** | `MPLP.uc` | Multi-Purpose Laser Projector (staff-like weapon) |
| **Energy Stick** | `EnergyStick.uc` | Melee energy weapon |
| **Energy** | `Energy.uc` | Energy projectile (extends ShockProj) |
| **Diffuser** | `diffuser.uc` | Defensive/utility weapon |
| **EMP** | `EMP.uc` | Electromagnetic Pulse weapon |
| **Logic Probe** | `LogicProbe.uc` | Tron universe tool/weapon |
| **Multiplexer (Mux)** | Referenced in chat logs | Disc that splits into multiple projectiles |

### 4.3 Game Modes

| Mode | Class | Description |
|:---|:---|:---|
| **DeathMatch Plus** | `UTronDeathMatchPlus.uc` (43 KB!) | Full custom DM with Tron scoring/derez mechanics |
| **Team Game Plus** | `UTronTeamGamePlus.uc` (25 KB) | Team-based Tron combat |
| **Assault** | `UTronAS.uc` (29 KB) | Assault game mode adapted for Tron |
| **CTF** | `UTronCTF.uc` (23 KB) | Capture The Flag in the Tron world |
| **Domination** | `UTronDOM.uc` (14 KB) | Control point domination |
| **Last Man Standing** | `UTronLMS.uc` (10 KB) | Elimination mode |
| **Disc Arena** | `DiscArena.uc` | Pure disc combat arena mode |
| **Jai-Lai** | Maps referenced | Tron-themed ball sport mode |
| **Light Cycle** | `LightCycle.uc` series | Light cycle racing/combat |

### 4.4 HUD & UI System

| Component | Class | Description |
|:---|:---|:---|
| **Team HUD** | `UTronTeamHUD.uc` (8 KB) | Custom Tron-themed heads-up display |
| **Tournament Scoreboard** | `UTronTournamentScoreBoard.uc` | Custom scoreboard |
| **Multiplayer Menu** | `UTronMultiplayerMenu.uc` | Custom server browser integration |
| **Browser Tabs** | `UTronBrowserModFact.uc` | Custom game browser factory |
| **Start Match** | `UTronStartMatchCW.uc` | Match configuration window |

### 4.5 Maps Catalog

The archive contains **308 map files (.unr)** across multiple game types:

| Prefix | Game Type | Example Maps | Count |
|:---|:---|:---|:---:|
| `UTron-DDA-` | Deadly DiscArena | UTron-DDA-UTron3-BETA1, DDA-UTRON-Face | ~25 |
| `UTron-DC-` | Disc Combat | UTron-DC-UTron-Tri-ArenaBETA | ~6 |
| `DM-` | DeathMatch | DM-Tron1-Beta2, DM-BattlePlatform | ~15 |
| `DOM-` | Domination | DOM-BattleArena-BETA-1.2 | ~5 |
| `DOT-` | Discs of Tron | DOT-3DiskArena-Beta2 | ~8 |
| `UTron-JL-` | Jai-Lai | UTron-JL-UTron-JaiLai-Beta1.3 | ~4 |
| `UTron-LC-` | Light Cycle | UTron-LC-LightCycleGrid | ~4 |
| `UTron-AST-` | Assault | UTron-AST-UTron-Beta-CommandCenter | ~3 |
| `UTron-Tank-` | Tank/Vehicle | UTron-Tank-IOTower-42 | ~2 |
| `UTronIntro` | Intro/Menu | UTronIntro, UTronIntro2 | ~4 |
| `UTron-MCP-` | MCP themed | UTron-MCP-SkyboxTemplate | ~2 |
| `Cycle-Map` | Light Cycle | Cycle-MapBeta3 | ~5 |
| Development/Test | Various | bigcube, BuildingBoxDev | ~20+ |

---

## 5. Compiled Packages & System Files

| Package | Size | Description |
|:---|:---:|:---|
| `UTron.u` | 3.5 MB | Main game logic package |
| `UTronMedia.u` | 3.7 MB | Media/assets package |
| `UTronPawns.u` | 4.5 MB | Character models and AI |
| `Sark.u` | 1.0 MB | Sark character package |
| `AMEN.u` | 76 KB | Animation/effects package |
| `Disintegration.u` | 16 KB | Derez death effects |
| `UTron.exe` | 242 KB | Custom launcher executable |
| `UTron.ini` | 16 KB | Game configuration |
| `UTron.scr` | 849 KB | Windows screensaver |

---

## 6. Duplicate File Analysis

| Metric | Value |
|:---|:---:|
| **Duplicate groups found** | 50 |
| **Excess duplicate files** | 343 |
| **Duplicate disk waste** | 28.66 MB |

### Top Duplicate Offenders

| File | Copies | Size Each | Total Waste |
|:---|:---:|:---:|:---:|
| `SarkSelect.uc` | 11Ã— | 0.8 KB | 8 KB |
| `GuardSelect.uc` | 11Ã— | 0.8 KB | 8 KB |
| `FlynnSelect.uc` | 10Ã— | 0.9 KB | 8 KB |
| `Tron_a.3d` | 8Ã— | 893.6 KB | 6.25 MB |
| `SarkSkins.utx` | 8Ã— | 438.8 KB | 3.07 MB |
| `DeadlyDisc_a.3d` | 8Ã— | 103.5 KB | 724 KB |
| `FlynnSelect_a.3d` | 8Ã— | 60.5 KB | 423 KB |

> [!NOTE]
> Duplicates are expected across version backups. The 28.66 MB waste is minimal relative to the 3.2 GB archive. Deduplication should focus on **identifying the canonical/latest version** of each file rather than aggressive deletion.

---

## 7. Non-UTron Files Identified

### 7.1 Unreal 1 / UT Native Source Classes (~61 files)
These are base engine classes from Unreal/UT, included for reference/compilation:

- `Zombie.uc`, `Wolfgar.uc`, `Berserker.uc`, `Alric.uc` â€” Unreal 1 monsters
- `BabyCrab.uc`, `Baracuda.uc`, `Bird.uc`, `Beetle.uc` â€” Unreal 1 creatures
- `GiantCrab.uc`, `GiantExplosion.uc` â€” Unreal 1 bosses
- `Axe.uc`, `Bench.uc` â€” Unreal 1 props/weapons

### 7.2 Third-Party Mutators & Mods (~32 items in Mutator collection)
These are reference/utility mods, not UTron-specific:

| Mutator | Purpose |
|:---|:---|
| `Bcc150.zip` | Bot Combat Challenge (LedZep's mod) |
| `elfbot1.6.zip` | ElfBot AI enhancement |
| `fooze-ut.zip` (171 MB!) | Large mod package |
| `oldskool235full.zip` (13 MB) | OldSkool Unreal 1 maps in UT |
| `ColorMatch.zip` (4 MB) | Color matching mod |
| `grapple.umod` | Grappling hook |
| Various `.zip`/`.umod` | Utility and reference mods |

### 7.3 External Tools & Utilities
- 3DS Max plugins, skin makers, texture tools
- `gltron-0.61-win32.exe` â€” GLTron (separate Tron game, reference)
- `tron3d` / `tron-mame.zip` â€” Other Tron games (reference)
- `DiscsOfTROFF_1078.EXE` â€” Discs of Tron emulator

### 7.4 Tron Reference Materials
- Movie screenshots and reference photos
- `BAtron.mov` (12 MB) â€” Tron animation/movie clip
- `familyguy-tron.zip` â€” Family Guy Tron reference
- `Tron2.0` folder â€” Tron 2.0 game screenshots/reference

---

## 8. Contributors Registry

> [!IMPORTANT]
> The following contributor list has been assembled from README files, chat logs, email headers, contact forms, code comments, staff info files, and site updates found throughout the archive.

### 8.1 Core Team

| Name / Alias | Role | Evidence | Notes |
|:---|:---|:---|:---|
| **Kirk LaSalle** (KennyLives / kirklasall) | **Project Lead**, Coder, UI/UX, Game Design | README, all chat logs, emails, contact forms | Founded the project, managed team, coded game types, menus, weapons, managed PlanetUnreal site |
| **Robin Bussell** (zedsquared / robin.b2) | **Lead Programmer**, Network Code | Chat logs, emails (robin.b2@ukonline.co.uk, Robin.Bussell@axa-sunlife.co.uk) | Coded disc physics, multiplexer weapon, network sync, rsync server setup, UK-based |
| **LedZep** | **Coder**, AI Programming, Bot AI | LedZeppCodeDiscussion.txt (37 KB chat log) | Bot Combat Challenge creator, AI specialist, player class system, disc bot AI |
| **WAR Postal** | **Coder**, Vehicle Code, ECM Jammer | postalgroupchat-c4 | Motorcycle/vehicle code, tank AI concepts, ECM jammer for UTron |
| **Mike** (referenced) | **Modeler**, Character Artist | UTronReadME.txt, chat references | Skeletal models for Sark, texture work, face skins |
| **P-Man** (ParticleMan) | **Mapper**, Texture Management | README, site updates, screenshots | Map consolidation, texture organization, mini mod map pack |

### 8.2 Animation & Modeling Team

| Name / Alias | Role | Evidence |
|:---|:---|:---|
| **Stephen "JollyRoger" Jablonski** | Animator | `staff-frameinfo.txt` â€” detailed Staff weapon animation frame data |
| **Patrick RÃ¼hl** (JeDiDrako) | Animator / Modeler | New members.txt â€” Grid Bug animation, new weapon models, player model work |
| **"Ed"** (professional modeler) | 3D Modeler | Chat log â€” professional console game developer, Hash Animation: Master user (http://www.hash.com/users/ed/tron.html) |
| **British GreenWorm** | Character Modeler | New members.txt â€” remodeling and boning player models |
| **C4modeller** | 3D Modeler | postalgroupchat-c4 â€” machine gun nest, vehicle models |

### 8.3 Mapping Team

| Name / Alias | Role | Evidence |
|:---|:---|:---|
| **Tidus** | Mapper | tidus_email.txt chat log |
| **GammingGoblin** | Mapper | Site Update.txt |
| **GranoblasticMan** | Mapper | Site Update.txt |
| **Headhunter420** | Mapper | Site Update.txt |
| **DarkPlanetOnline** | Mapper | Site Update.txt |
| **MaelstrÃ¶m** | Mapper | Site Update.txt |
| **pudddesign** | Mapper | Site Update.txt |
| **Tantalus** | Mapper | Site Update.txt |
| **MatthiasD** | Mapper | Map file: DM-5cubes2-MatthiasD.unr |

### 8.4 Art & Texture Team

| Name / Alias | Role | Evidence |
|:---|:---|:---|
| **Chris** (ZYX2323) | Contributing Mapper | New members.txt â€” working with ParticleMan on mini mod map pack |
| **Denny Unger** (BISHOP) | Mapper / Texture Artist | New members.txt â€” http://members.shaw.ca/humankindmedia/index.html |

### 8.5 Beta Testers (from Closed Beta Email)

The closed beta email (sent by Kirk LaSalle as ViRTUAL INTERACTiVE) lists **35+ beta testers**:

| Alias | Email Domain |
|:---|:---|
| GaryB | home.com |
| Rezo | hotmail.com |
| Wolf | start.com.au |
| Defcon5 | home.com |
| reindeer_flotilla | yahoo.com |
| Sikorsky | military.com |
| SHemlock | bellatlantic.net |
| fingercuffs | bellatlantic.net |
| OCybrManO | hotmail.com |
| Linxeyes | wanadoo.fr |
| Steeljacket | dingoblue.net.au |
| Doubleclick | home.com |
| modsqad | hotmail.com |
| porsche | pino.uk.com |
| Doomer1 | hotmail.com |
| BlueBox | coolmail.net |
| ATR-SUNRISE | home.com |
| OddsAndEnds | yahoo.com |
| drewbacca | hotmail.com |
| Krazy | hotmail.com |
| Giacomo | 37.com |
| ULT_REAL (FRAGADELIC) | yahoo.com |
| TrueKaiser | juno.com |
| gramps\|PuF | home.nl |
| Dexor | hotmail.com |
| Xeno | optonline.net |
| RamdoleKang (Kangus) | PlanetUnreal.com |
| merconi | home.com |
| pcmacman | aol.com |
| Lt_Stryker | hotmail.com |
| modsquad1 | planetunreal.com |
| Atari05 (atari_matt) | hotmail.com |
| DarkReaper (Jason Rodzik) | planetunreal.com |
| Wolverine | nexusfiles.com |
| dawurz | hotmail.com |
| Kyle_Wendt | hotmail.com |
| Lazarus | home.com |
| FUDGONAUT | mediaone.net |

### 8.6 Contact Form Applicants
13 contact form submissions from the UTron website were found, containing additional community member applications (files are in a non-text format and may require hex analysis to extract names).

### 8.7 Organization

| Entity | Role |
|:---|:---|
| **ViRTUAL INTERACTiVE** | Kirk LaSalle's development studio/brand |
| **PlanetUnreal / GameSpy Network** | Hosting partner (UTron@PlanetUnreal.com) |
| **Yahoo Groups** | Team communication (UTron group, UTronMapping group, Tron group) |

---

## 9. Release Packages Found

| Package | Size | Date | Type |
|:---|:---:|:---|:---|
| `UTron Beta Full 9-12-2001.umod` | 43 MB | Sep 12, 2001 | First closed beta |
| `UTron02072002.umod` | 92 MB | Feb 7, 2002 | Updated release candidate |
| `UTronAlpha31test.umod` | 89 MB | Pre-2002 | Alpha 3.1 test build |
| `DDATESTMAPS.umod` | 48 MB | â€” | Deadly DiscArena test maps |
| `DominateTheFlagV01.umod` | 394 KB | Oct 2000 | Dominate The Flag mode |

---

## 10. Recommendations

### 10.1 Archive Organization Plan

1. **KEEP (Core UTron Assets)**
   - All `.uc` files with `UTron`, `Tron`, `Disc`, `Flynn`, `Sark`, `Guard`, `MCP`, `Energy`, `MPLP`, `LightCycle`, `gridbug` prefixes
   - All UTron-prefixed `.unr`, `.utx`, `.uax`, `.u` packages
   - All `.3d`, `.PCX` model/texture files for UTron characters and weapons
   - All documentation, chat logs, emails (historical record)
   - All version backups (historical snapshots)

2. **MOVE TO REFERENCE ARCHIVE**
   - Unreal 1 native source classes (Zombie, Wolfgar, etc.)
   - Third-party mutator collection
   - External tools & utilities
   - Reference materials (Tron 2.0, GLTron, MAME emulator)
   - Temporary/working files (`~$RON OUTLINE.rtf`, `~WRD3400.tmp`, etc.)

3. **DEDUPLICATE**
   - Keep the newest version from each duplicate group
   - Maintain one canonical copy in the SDK/latest backup

### 10.2 Priority Actions for Completion

1. **Code Audit & Compilation** â€” Verify all `.uc` files compile against UT99 GOTY
2. **Map Quality Review** â€” Identify release-ready vs. development maps
3. **Asset Consolidation** â€” Merge texture packages to minimize dependencies
4. **HUD Completion** â€” The HUD was the last blocker before release (per chat logs)
5. **Bot AI Refinement** â€” Disc throwing/recalling AI for bots
6. **Light Cycle Physics** â€” Vehicle code integration and collision detection
7. **Network Testing** â€” Robin's netcode for disc sync, multiplexer weapon

---

*This audit was generated from direct analysis of 8,554 files across 3.2 GB of archive data.*
*Every contributor name was sourced from primary documents within the archive.*
