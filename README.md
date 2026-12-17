```text
  _   _  ______   ____     ___    _    _ 
 | | | ||_    _| |___ \   / _ \  | \  | |
 | | | |  |  |    ___\_| | / \ | |  \_| |
 | |_| |  |  |   |  _ \  | \_/ | | |~\  |
  \___/   |__|   |_| \_\  \___/  |_|  \_|
>> TOTAL CONVERSION // UNREAL TOURNAMENT 1999 <<
```

# UTron — Total Conversion for Unreal Tournament (1999 / GOTY)


> [!IMPORTANT]
> ### ⚠️ Legal & Fan Tribute Notice
> **TRON** and all associated titles, characters, names, environments, and distinctive likenesses are registered trademarks and copyright of **The Walt Disney Company**.  
> **TheUTronProject** is an independent, non-commercial, open-source fan tribute and total conversion for *Unreal Tournament (1999)* created solely for historical preservation, digital archaeology, and community gameplay. This project is **not** affiliated with, authorized by, sponsored by, or endorsed by Disney, Epic Games, or Digital Extremes. No commercial rights are claimed, and zero revenue or donations are accepted.


> ### ✅ Verified Public Release Baseline (`v2.0.0` Clean-Core — 2026-12-17)
> - **Documentation & Guides:** Browse the **[Official GitHub Wiki](https://github.com/kirklasalle/TheUTronProject/wiki)** (mirrored in [`wiki/`](wiki/Home.md)), the **[UTron v2.0 Master Blueprint](docs/UTron_v2_Master_Blueprint.md)**, and [`LICENSE.md`](LICENSE.md).
> - **Canonical 4-Gametype Architecture:**
>   1. **UTron Arcade Classic (`UTron.UTronArcadeClassic`) — 5 Maps:** I/O Tower 4-portal hub (`UTron-IO-Center2-Beta1`) wired directly to **Battle Tanks** (`UTron-Tank-IOTower-42`), **Light Cycles** (`UTron-LC-LightCycleGrid`), **Gridbugs / Spiders** (`DOT-gridbug`), and **MCP Barrier Boss** (`UTron-AST-UTron-Beta-CommandCenter`, featuring the animated `UTronMCPCoreBoss` and 8-sector `UTronMCPShieldRing`).
>   2. **Discs of UTron Arcade (`UTron.UTronDOT`) — 1 Map:** Exclusive canonical platform disc ring arena (`DOT-$TipTRONicIV`).
>   3. **Deadly Disc Arena (`UTron.UTronDDA`) — Open Community & Jai-Lai Roster:** Team & free-for-all disc combat (`TeamGamePlus` subclass; includes all `DDA-*`, remaining `DOT-*`, and **Jai-Lai** `JL-*` / `UTron-JL-*` arenas with 22-bone skeletal `JaiLai.PSA` animations and `UTronWeaponReplaceMutator` stock-weapon conversion).
>   4. **UTron Redigitized (`UTron.UTronRedigitized`) — Standalone SP / Co-Op RPG Storyline:** 5-stage *Tron Re-Digitized* campaign (`UTronQuestManager.uc` + travel-persistent `UTronQuestInventory`), `UTronDigitronCar` (*Apex Digitron*), Cyberic City hubs (`DC-UTron-Cyberic-SECTOR4b`), Living Logic Tiles, live `TcpLink` AIML NPCs (`127.0.0.1:8089`), and allow-listed I/O Ports.
> - **Reproducible Clean-Core Source & Verification:** **5/5** UT99 469e packages (`UTron.u` 202 classes, `UTronMedia.u` 10, `UTronMenu.u` 70, clean-room MIT `UTronBrowser.u` 3, `UTronRecovery.u` 3) + **UT2004 Patch 3374** (`Release/UT2004/UTron2004.u` 40 classes + `.ucl`) compiled from source with **`0` errors and `0` warnings**; **`77`** curated `.unr` maps (`0` inspection errors, `0` duplicates, `0` retail collisions); **11/11** `UTronProject.ini` server smoke checks (`issues=0`), **45/45** netplay soak checks + **2/2** live 469e client sessions (`0` load/script warnings), **73/73** GP Bot & **47/47** Living Grid CA benchmarks, and full `pytest` + UAH `v3.4.0` watertight T3D certification.
> - **Engineering & Modding Manuals:** [v2.0 Master Blueprint](docs/UTron_v2_Master_Blueprint.md) · [Status Dashboard](UTron_STATUS.md) · [Due-Diligence Report](docs/UTron_Engineering_Due_Diligence_2026-12-04.md) · [Blender & UnrealEd Pipeline](docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md) · [Asset Provenance & Collision Register](docs/UTron_Asset_Provenance_and_Collision_Register.md) · [GP & Living Grid R&D Track](docs/UTron_RD_Track_GP_and_Living_Grid.md) · [Resource Catalogue](docs/UTron_Resource_Catalogue.md).

![UTron Hero Banner](docs/images/hero_banner.jpg)
*⚡ Note on Visuals: Above image is a 2026 AI Concept Illustration (Revival Art).*

> *"On the other side of the screen, it all looks so easy."* — Kevin Flynn, TRON (1982)

[![Version](https://img.shields.io/badge/Release-v2.0.0--CleanCore-00f0ff.svg)](UTron_STATUS.md)
[![UT99 Engine](https://img.shields.io/badge/UT99-OldUnreal%20v469e%20%2F%20v469f-ff6600.svg)](UTron_STATUS.md)
[![UT2004 Engine](https://img.shields.io/badge/UT2004-Patch%20v3374%20(Stage%202)-00ff66.svg)](docs/UTron2004_Porting_Guide.md)
[![Preservation](https://img.shields.io/badge/Heritage-1999--2003%20Archive%20Preserved-yellow.svg)](docs/UTron_Asset_Provenance_and_Collision_Register.md)
[![Wiki](https://img.shields.io/badge/Wiki-14%20Documentation%20Pages-blue.svg)](https://github.com/kirklasalle/TheUTronProject/wiki)

---

## ⚡ Heritage Notice & The 2026 Revival

> [!IMPORTANT]
> **A 25-Year Journey: From 1999–2003 to 2026**  
> All foundational UnrealScript code, 3D vertex models, textures, sound packages, and original maps in this project originate from the historic **1999–2003** development era. Conceived and led by **Kirk LaSalle (KennyLives)** and engineered with **Robin Bussell (zedsquared)**, **LedZep**, **WAR Postal**, **P-Man**, and an extraordinary international community, UTron was one of the most ambitious total conversions in Unreal Tournament history.  
>  
> Active development paused in 2002 upon the announcement of Monolith's *Tron 2.0*. **We are restarting now in 2026 to complete the original, uncompromising total conversion vision!**  
>  
> **🤝 WE ARE RECRUITING CONTRIBUTORS:** We are actively looking for UnrealScript developers, UT99 / UT2004 / UE5 level designers, 3D artists, and sound engineers. **If you were part of the original 2000–2003 team, we warmly invite you to reunite with us as we bring UTron to completion!**

> [!NOTE]
> **Visual Media Disclaimer:**  
> To maintain complete historical integrity, this project clearly distinguishes between:  
> 1. `[1999–2003 Historical Archive]` — Authentic, unedited historical screenshots, 3D model renders, wireframes, hand-drawn concept sketches, and print magazine scans from 2001–2002.  
> 2. `[2026 AI Concept Illustration]` — High-fidelity conceptual mockups generated during the 2026 revival to visualize future graphical fidelity and cinematic aesthetics.

---

## 🌐 Multi-Engine Vision & Roadmap

UTron is designed as a multi-generational total conversion spanning three engine eras and a transmedia motion picture:

```mermaid
flowchart LR
    A["Stage 1: UT99 / GOTY<br/>(UE1 - OldUnreal 469e)<br/>Foundational Release"] --> B["Stage 2: UT2004<br/>(UE2.5)<br/>Karma Vehicles & Resurgence"]
    B --> C["Stage 3: Unreal Engine 5.8+<br/>(UE5.8+)<br/>Nanite, Lumen & Chaos"]
    A -.-> D["Transmedia Short Film:<br/>'Tron Re-Digitized'<br/>Portable Digitizer & Cyber Sports Car"]
    D -.-> B
    D -.-> C
```

1. **Stage 1: Unreal Tournament 99 / GOTY (OldUnreal v469e canonical / v469f forward target):**  
   Full completion of the original 1999–2003 total conversion vision: 5 compiled UT99 packages (`0` build errors), `77` curated `.unr` maps (`0` duplicates or collisions), restored 3D models and skins, Robin's Living Grid & GP bots, and I/O port city hub servers.
2. **Stage 2: Unreal Tournament 2004 (UE2.5 — OldUnreal Patch v3374):**  
   Dual-development track porting UTron to UE2.5 (`UTron2004.u` + `.ucl`, rebuilt cleanly against Patch 3374): `SVehicle` / Karma physics for Light Cycles, Tanks, Recognizers, and the *Apex Digitron* sports car, StaticMesh neon architecture, and Blender + UnrealEd 3.0 pipelines.
3. **Stage 3: Unreal Engine 5.8+ — The Ultimate Horizon:**  
   Rebuilding UTron as a modern high-fidelity AAA experience: Nanite geometry for colossal I/O Towers, Lumen real-time cybernetic illumination, Chaos physics, and neural AI agent programs.
4. **Stage 4: Transmedia Short Film — *Tron Re-Digitized*:**  
   An independent live-action / CGI sci-fi short film exploring the creation of a portable digitizer capable of translating real-world matter into digital code on the fly, featuring the ultra-performance digital sports car (*Apex Digitron*) whose story quests and assets anchor `UTronRedigitized` and Stage 2/3 builds.

---

## 🏑 Elevation of the Jai-Lai Game Mode

In all editions of UTron, the **Jai-Lai** mode is being elevated into a signature, high-velocity cybernetic sport:

![Jai-Lai Arm Model](docs/images/historical/historical_jailai_arm_weapon.jpg)
*▲ [1999–2003 Historical Archive] Authentic 2001 3D Model: Jai-Lai Cesta Arm Launcher.*

![Jai-Lai Design Sketch](docs/images/historical/historical_jailai_design_sketch.jpg)
*▲ [1999–2003 Historical Archive] Original 2001 Concept Sketch: Cesta Launcher & Energy Sphere.*

- **Arm-Mounted Cesta Launcher:** Players wield an authentic curved energy basket (`JaiLai.uc`) that channels and hurls plasma spheres at extreme velocities.
- **Dynamic Rebound Physics:** Energy spheres ricochet off reactive arena boundary walls and ceiling deflectors, allowing skilled players to execute impossible angle shots.
- **Custom Stadiums:** Dedicated Jai-Lai arenas (`JL-UTron-JaiLai-BETA1.unr`) with elevated score goals, curved rebound ramps, and team defense perches.

---

## 🏙️ Phase 4: Interactive City Hub Servers & I/O Ports

Phase 4 introduces persistent **Digital City Hubs** (`UTronHubGame`) — massive, non-combat metropolitan maps where players socialize, chat, explore, and access global servers:

```
                          ┌───────────────────────────┐
                          │   Central Custom I/O      │
                          │   Player-Entered Address  │
                          └─────────────┬─────────────┘
                                        │
        ┌───────────────────────────────┼───────────────────────────────┐
        ▼                               ▼                               ▼
┌──────────────────┐          ┌──────────────────┐          ┌──────────────────┐
│  Quantum Random  │          │ Operator Port 1  │          │ Operator Port 2  │
│     I/O Port     │          │  Deadly Disc DDA │          │ Light Cycle Grid │
│ (Random Server)  │          │ (Designated IP)  │          │ (Designated IP)  │
└──────────────────┘          └──────────────────┘          └──────────────────┘
```

1. **Massive City Hub Maps:** Sizable digital cityscapes designed for community hangouts, clans, and social activities with non-lethal rules (`ReduceDamage = 0`).
2. **The 4 I/O Teleportation Ports:**
   - **🌀 Quantum Random I/O Port (`UTronRandomIOPort`):** Steps the player into a randomly selected active community game server.
   - **🎯 Operator Port 1 (`UTronIOPort`):** Configured by the server host to route to a designated match server (e.g., official DDA colosseum).
   - **🏍️ Operator Port 2 (`UTronIOPort`):** Configured by the host to connect directly to the Light Cycle Grand Prix.
   - **⌨️ Central Custom I/O Console (`UTronCustomIOPort`):** An interactive terminal where players enter any custom IP address or domain to launch themselves.
3. **🤖 In-Game AIML / Conversational AI (`UTronAIMLBridge`):**
   - Originally conceived to connect to an AIML server over UT99's HTTP port (8080/8888).
   - In Hub cities and solo play, bots engage in natural, lore-rich conversations, answer lore questions, and respond dynamically to player chat queries!

---

## 📰 Press Coverage & Historical Archive Gallery (1999–2003)

UTron garnered major media attention during the golden era of PC gaming:

### PC Gamer Magazine Scans (2001–2002)

| PC Gamer Article Feature (Page 6) | PC Gamer Magazine Cover Edition |
|:---:|:---:|
| ![PC Gamer Article Page 6](docs/images/historical/historical_pcgamer_article_page6.jpg) | ![PC Gamer Cover](docs/images/historical/historical_pcgamer_cover.jpg) |
| *▲ [1999–2003 Historical Archive] Page 6 scan covering UTron.* | *▲ [1999–2003 Historical Archive] Official PC Gamer Cover.* |

![PC Gamer UTron Feature](docs/images/historical/historical_pcgamer_utron_feature.jpg)
*▲ [1999–2003 Historical Archive] PC Gamer print feature highlighting Kirk LaSalle and the UTron development initiative.*

---

### In-Game Beta Screenshots & 3D Models (1999–2003)

| Discs of Tron In-Game Net Test (2001) | Light Cycle In-Game Pilot Cockpit HUD (2001) |
|:---:|:---:|
| ![DOT Net Test](docs/images/historical/historical_discs_of_tron_nettest.jpg) | ![Light Cycle Cockpit HUD](docs/images/historical/historical_lightcycle_ingame_hud.jpg) |
| *▲ [1999–2003 Historical Archive] Early closed beta multiplayer test of the elevated pedestal Discs of Tron arena.* | *▲ [1999–2003 Historical Archive] Authentic in-game cockpit & HUD view while piloting the Light Cycle across the arena grid.* |

| Light Cycle UnrealEd 3D Viewport Preview | Light Cycle Combat Pit Arena Map |
|:---:|:---:|
| ![Light Cycle UnrealEd Preview](docs/images/historical/historical_lightcycle_ued_preview.jpg) | ![Light Cycle Combat Pit](docs/images/historical/historical_lightcycle_arena_pit.jpg) |
| *▲ [1999–2003 Historical Archive] UnrealEd 2.0 3D editor viewport preview of the Light Cycle vehicle model on the textured grid.* | *▲ [1999–2003 Historical Archive] In-game arena map screenshot of the dedicated Light Cycle combat pit.* |

| Grid Bug Spider 3D Render | Grid Bug Low-Poly Mesh Wireframe | Grid Bug In-Game Test Arena |
|:---:|:---:|:---:|
| ![Gridbug Render](docs/images/historical/historical_gridbug_render.jpg) | ![Gridbug Wireframe](docs/images/historical/historical_gridbug_wireframe.jpg) | ![Gridbug Ingame](docs/images/historical/historical_gridbug_ingame_test.jpg) |
| *▲ [1999–2003 Historical Archive] Original 3D render of the Grid Bug digital spider.* | *▲ [1999–2003 Historical Archive] Low-poly vertex mesh wireframe for the Grid Bug entity.* | *▲ [1999–2003 Historical Archive] Early in-game test of the Grid Bug actor roaming the arena.* |

---

## 🎨 2026 AI Concept Mockup Gallery

*The following images are high-fidelity AI concept illustrations created during the 2026 revival to visualize future graphical fidelity across our multi-engine roadmap:*

| Deadly Disc Gladiatorial Combat | Light Cycle 90° Arena Grid |
|:---:|:---:|
| ![Deadly Disc Arena](docs/images/deadly_disc_combat.jpg) | ![Light Cycle Grid](docs/images/lightcycle_grid.jpg) |
| *⚡ [2026 AI Concept] 1v1 circular arena duel.* | *⚡ [2026 AI Concept] Multi-color light walls & voxel detonation.* |

| Robin's Living Grid Automata | Master Control Program (MCP) Core |
|:---:|:---:|
| ![Living Grid](docs/images/living_grid_tiles.jpg) | ![MCP Core](docs/images/mcp_core.jpg) |
| *⚡ [2026 AI Concept] Conway automata states & spinout.* | *⚡ [2026 AI Concept] Monumental red MCP fortress encounter.* |

---

## 🏛️ System Architecture

![UTron Architecture Diagram](docs/images/utron_architecture.jpg)
*⚡ [2026 AI Concept] System blueprint of the 4 compiled packages and subsystem linkages.*

```
                           ┌───────────────────────────┐
                           │          UTron.u          │
                           │   Core Gameplay Engine    │
                           │ 276 Classes / 0 Errors    │
                           └─────────────┬─────────────┘
                                         │
        ┌────────────────────────────────┼────────────────────────────────┐
        ▼                                ▼                                ▼
┌──────────────────┐           ┌──────────────────┐           ┌──────────────────┐
│   UTronMedia.u   │           │   UTronMenu.u    │           │  UTronBrowser.u  │
│  21.18 MB Media  │           │  5.63 MB UI/HUD  │           │ 22 KB Net Server │
│ Skins, FX, Loops │           │ HUD, Setup, WRI  │           │ Master Browser   │
└──────────────────┘           └──────────────────┘           └──────────────────┘
```

---

## 🧬 Robin's Living Grid (Cellular Automata)

Engineered by core developer **Robin Bussell**, the **Living Grid** is an interactive floor logic system powered by Conway's Game of Life cellular automata:

- **State Hierarchy:** Tiles transition through `Alive`, `Dead`, `WaitAlive`, `WaitDead`, and `Spinout`.
- **Conway Automata Rules:** Each tile calculates its 8 cardinal and diagonal neighbors every cycle of the central `LifeTileClock`.
- **Spinout Physics:** When tiles derez, `tile.uc` calculates procedural tilts, glow intensity shifts, detachment physics, and plummet animations into the cyber abyss.
- **Circuit Bus Interlocking:** `wirenode.uc` and `diffuser.uc` route signal pulses from tile transitions to environmental movers, blast doors, and deadly flux traps.

---

## 📂 Repository & Installation Structure

```
TheUTronProject/
├── LICENSE.md                   # Non-commercial fan notice + MIT tooling license
├── System/                      # Compiled UT99 packages (.u), INI & INT manifests
│   ├── UTron.u                  # Core gameplay package (22.1 MB, 276 classes)
│   ├── UTronMedia.u             # Audio & graphic textures package (22.2 MB, 20 classes)
│   ├── UTronMenu.u              # UWindow custom UI, HUD & menus (5.9 MB, 92 classes)
│   ├── UTronBrowser.u           # Server browser tab & GameSpy links (22 KB, 9 classes)
│   └── UTronRecovery.u          # Opt-in 201-frame Deadly Disc recovery package (3 classes)
├── UTron/                       # Core UnrealScript source, restored #exec models & audio
├── UTronMedia/Classes/          # Media loader classes
├── UTronMenu/Classes/           # UWindow UI, HUD, and 4-gametype roster classes
├── UTronBrowser/Classes/        # Server browser classes
├── UTron2004/Classes/           # Stage 2 Unreal Tournament 2004 (v3374) UnrealScript source
├── Maps/                        # 77 curated TRON-themed .unr arena, grid & hub maps
├── Textures/                    # 51 .utx neon circuit and skin packages
├── Sounds/                      # 14 .uax digital sound effect packages
├── Music/                       # 5 .umx tracker music soundtracks
├── Release/                     # UT99 ZIP/UMOD & UT2004 (v3374) launchers & packages
├── tools/                       # Build, soak, R&D benchmark, AIML, and MCP catalogue scripts
├── wiki/                        # 14-page GitHub Wiki source mirror
└── docs/                        # Technical docs, audits, production guides & historical gallery
```

---

## 👥 Credits & Citations

UTron is the collective achievement of a passionate international developer community:

### Core Leadership
- **Kirk LaSalle (KennyLives / ViRTUAL INTERACTiVE)** — Project Lead, Director, Lead Designer, Programmer, UI/UX Architect.
- **Robin Bussell (zedsquared)** — Lead Systems Engineer, Network Code, Disc Dynamics, Living Grid Logic Tiles.
- **LedZep** — AI Architecture, Bot Combat Engineering, Player Class Systems.
- **WAR Postal** — Vehicle Physics, Light Cycle Logic, Electronic Countermeasure (ECM) Systems.
- **Mike** — Character Modeler, Skeletal & Mesh Systems.
- **P-Man (ParticleMan)** — Lead Level Designer, Environmental Mapping, Texture Curation.

### Art, Animation & Audio
- **Stephen "JollyRoger" Jablonski** — Weapon Modeling & Disc Throw Animation.
- **Patrick Rühl (JeDiDrako)** — Character Meshes & Rigging.
- **Ed** — High-Resolution 3D Asset Modeling.
- **British GreenWorm** — Avatar Modeling & Grid Bug Design.
- **Denny Unger (BISHOP)** — Texture Artistry & Cyber Architecture.

### Map Architecture & Arena Design
- **Tidus**, **GammingGoblin**, **GranoblasticMan**, **Headhunter420**
- **DarkPlanetOnline**, **Maelström**, **pudddesign**, **Tantalus**
- **MatthiasD**, **Chris (ZYX2323)**

### Elite Beta Testing Division
GaryB, Rezo, Wolf, Defcon5, reindeer_flotilla, Sikorsky, SHemlock, fingercuffs, OCybrManO, Linxeyes, Steeljacket, Doubleclick, modsqad, porsche, Doomer1, BlueBox, ATR-SUNRISE, OddsAndEnds, drewbacca, Krazy, Giacomo, ULT_REAL, TrueKaiser, gramps|PuF, Dexor, Xeno, RamdoleKang, merconi, pcmacman, Lt_Stryker, modsquad1, Atari05, DarkReaper (Jason Rodzik), Wolverine, dawurz, Kyle_Wendt, Lazarus, FUDGONAUT.

---

## 📜 Historical Notice & Trademark

*TRON* is a registered trademark of The Walt Disney Company. *Unreal Tournament* is a registered trademark of Epic Games, Inc. UTron is an educational, non-commercial preservation and community total conversion mod. All historical code and original assets remain property of their respective creators.
