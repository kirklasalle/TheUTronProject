# UTron Total Conversion — Official Wiki

![UTron Hero Banner](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/hero_banner.jpg)

> *"On the other side of the screen, it all looks so easy."* — Kevin Flynn, *TRON* (1982)

Welcome to the **TheUTronProject Official Wiki** — the central encyclopedia, player manual, mapper reference, and multi-engine engineering knowledgebase for the **UTron Total Conversion** across **Unreal Tournament 99 / GOTY** (OldUnreal **469e** / **469f**) and **Unreal Tournament 2004** (OldUnreal **Patch 3374** Stage 2 port).

---

## Verified Baseline (`v2.0.0` Clean-Core)

| Track / Metric | Verified State (2026-12-17) |
|---|---|
| **UT99 / GOTY Target** | **OldUnreal 469e** canonical baseline (`469f` supported as forward-compatibility target for 64-bit & UnrealEd 2.2 `FBX`/`OBJ` workflows) |
| **UT2004 Port Target** | **OldUnreal Patch v3374** (`UTron2004.u` `717,669` B + `.ucl` rebuilt cleanly with **`0` errors, `0` warnings**, embedded UTron meshes/textures/audio) |
| **Core UT99 Packages** | `UTron.u` (`202` classes), `UTronMedia.u` (`10`), `UTronMenu.u` (`70`), clean-room MIT `UTronBrowser.u` (`3`), `UTronRecovery.u` (`3`) — all **5/5** rebuilt with **`0` errors, `0` warnings** |
| **Curated Map Library** | **`77` active `.unr` maps** (`0` inspection errors, `0` exact duplicates, `0` missing source classes, `0` retail package collisions) |
| **Automated Verification** | **11/11** `UTronProject.ini` server smoke checks (`issues=0`), **45/45** netplay soak checks + **2/2** live 469e client sessions (`0` load warnings), **73/73** GP Bot & **47/47** Living Grid CA benchmarks, **3/3** UAH `v3.4.0` watertight T3D checks |

---

## The Four Canonical Product Lanes

1. **[UTron Arcade Classic](Canonical-4-Gametype-Architecture#1-utron-arcade-classic-utronutronarcadeclassic--5-maps)** (`UTron.UTronArcadeClassic`) — **5 Maps:** The **I/O Tower 4-Portal Hub** (`UTron-IO-Center2-Beta1`) connecting **Battle Tanks**, **Light Cycles**, **The Spiders (Gridbugs)**, and the **MCP Barrier**.
2. **[Discs of UTron Arcade](Canonical-4-Gametype-Architecture#2-discs-of-utron-arcade-utronutrondot--1-map)** (`UTron.UTronDOT`) — **1 Map:** Exclusive canonical platform ring disc combat over the digital void (`DOT-$TipTRONicIV`).
3. **[Deadly Disc Arena (DDA)](Canonical-4-Gametype-Architecture#3-deadly-disc-arena-utronutrondda--open-mapper-roster)** (`UTron.UTronDDA`) — **Open Community Roster:** Team and deathmatch gladiator disc arenas open to all `DDA-*`, `DM-*`, `DOM-*`, and mapper maps.
4. **[UTron Redigitized](UTron-Redigitized-Story-and-Quests)** (`UTron.UTronRedigitized`) — **Standalone SP / Co-Op RPG:** 5-stage *Tron Re-Digitized* story campaign (`UTronQuestManager`), Cyberic City Sector hubs, Living Logic Tiles, AIML NPCs, and allow-listed I/O Ports.

---

## Complete Wiki Directory

### Players & Setup
- **[Quick Start & Installation](Quick-Start-and-Installation)** — UT99 469e/469f & UT2004 setup, batch launchers, 4K/ultrawide HUD scaling, and controls
- **[Canonical 4-Gametype Architecture](Canonical-4-Gametype-Architecture)** — Game rules and exact map rosters
- **[Weapons, Disc Physics & Jai-Lai](Weapons-Disc-Physics-and-Jai-Lai)** — Deadly Disc, predictive lock-on, shield block, Jai-Lai Cesta, Guard Staff, MPLP, EMP
- **[Light Cycles & Vehicles](Light-Cycles-and-Vehicles)** — 90° snap turns, server-authoritative boost/airbrake, bounded trail walls, Baton mount/dismount, Tanks & Recognizers
- **[UTron Redigitized Story & Quests](UTron-Redigitized-Story-and-Quests)** — *Tron Re-Digitized* 5-stage campaign, Cyberic City Hubs, I/O Ports & AIML dialogue

### Engineering, Architecture & Modding
- **[Living Grid & Genetic Programming AI](Living-Grid-and-Genetic-Programming-AI)** — Conway's Game of Life (`lifetile` / `LifeTileClock`), `diffuser` buses & GP `GPMaster` bots
- **[UT2004 Stage 2 Edition](UT2004-Stage-2-Edition)** — UE2.5 Patch 3374 port, Karma/`SVehicle` light cycles, *Apex Digitron* sports car, launchers
- **[Blender & UnrealEd Production Pipeline](Blender-and-UnrealEd-Production-Pipeline)** — Headless Blender + UnrealEd 2.2 / 3.0 + `AgentHarness` workflows
- **[Map Catalog & Mapper Guide](Map-Catalog-and-Mapper-Guide)** — All `77` curated maps, prefixes, UTron actors, and `curate_maps.py` checks
- **[Build, Testing & Release Engineering](Build-Testing-and-Release-Engineering)** — Isolated `UCC` builds, netplay soak, R&D benchmarks, MCP catalogue & SHA-256 checksums
- **[Historical Archive, Credits & Legal](Historical-Archive-Credits-and-Legal)** — 1999–2003 heritage preservation gallery, full team credits, `LIC-01`, and contributing guide
