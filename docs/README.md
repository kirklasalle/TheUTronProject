# UTron — Total Conversion for Unreal Tournament (1999 / GOTY)

![UTron Hero Banner](docs/images/hero_banner.jpg)

> *"On the other side of the screen, it all looks so easy."* — Kevin Flynn, TRON (1982)

[![Status](https://img.shields.io/badge/Status-In%20Active%20Development-00f0ff.svg)]()
[![Engine](https://img.shields.io/badge/Engine-Unreal%20Tournament%2099%20%2F%20GOTY%20(v469e)-ff6600.svg)]()
[![Architecture](https://img.shields.io/badge/Packages-4%20Compiled%20(0%20Errors)-00ff66.svg)]()
[![License](https://img.shields.io/badge/License-Community%20Project-blue.svg)]()

---

## 🔷 What is UTron?

**UTron** is a complete, full-scale **Total Conversion mod** for **Unreal Tournament (1999 / GOTY Edition)** that transports players into the iconic digital universe of **TRON** — the pioneering 1982 Disney film that redefined computer imaging and cybernetic aesthetics.

Conceived and led by **Kirk LaSalle (KennyLives)** and developed with **Robin Bussell (zedsquared)**, **LedZep**, and the **ViRTUAL INTERACTiVE** team, UTron faithfully translates classic arcade gaming into a 3D arena combat experience:

- ⚡ **Deadly Disc Arena Combat** — High-velocity identity disc physics with curve throwing, wall ricochets, auto-tracking locks, and defensive parrying.
- 🏍️ **Light Cycle Grid Racing** — Full-throttle light cycle arena combat with dynamic solid light trail generation and lethal wall closures.
- 🖲️ **Discs of Tron (DOT)** — Vertical multi-tiered platform duels inspired by Bally Midway's 1983 arcade classic.
- 🧬 **Robin Bussell's Living Grid** — Dynamic cellular automata floors driven by Conway's Game of Life logic, with reactive touch triggers and void spinout physics.
- 👤 **Iconic Playable Avatars** — Flynn, Tron, Commander Sark, MCP Guards, and roaming Grid Bugs.
- 🤖 **Central Scrutiniser & TronBot AI** — Dedicated bot navigation and combat routines designed for predictive disc throwing and obstacle evasion.

---

## 🏛️ System Architecture

![UTron Architecture Diagram](docs/images/utron_architecture.jpg)

The UTron runtime is engineered into four modular UnrealScript packages, cleanly separated between core engine mechanics, audio-visual media, user interface, and master server communication:

```
                           ┌───────────────────────────┐
                           │          UTron.u          │
                           │   Core Gameplay Engine    │
                           │ 261 Classes / 0 Warnings  │
                           └─────────────┬─────────────┘
                                         │
        ┌────────────────────────────────┼────────────────────────────────┐
        ▼                                ▼                                ▼
┌──────────────────┐           ┌──────────────────┐           ┌──────────────────┐
│   UTronMedia.u   │           │   UTronMenu.u    │           │  UTronBrowser.u  │
│  21.18 MB Media  │           │   5.62 MB UI     │           │ 22 KB Net Server │
│ Skins, FX, Loops │           │ HUD, Setup, WRI  │           │ Master Browser   │
└──────────────────┘           └──────────────────┘           └──────────────────┘
```

---

## ⚔️ Deadly Disc Combat

![Deadly Disc Combat Arena](docs/images/deadly_disc_combat.jpg)

The signature weapon of UTron is the **Deadly Disc** — an authentic identity disc engineered with multi-state flight physics:

- **Primary Fire:** Linear high-speed throw that rebounds off world geometry, dealing lethal damage on impact before returning to the thrower's hand.
- **Secondary / Alt-Fire:** Guided curved throw with homing locks on opposing program signatures.
- **Defensive Parrying:** Active blocking stance deflects incoming hostile discs, creating dynamic counter-attack opportunities.
- **Deresolution FX:** Fatal impacts trigger instantaneous disintegration into glowing voxel fragments and sound pulses.

---

## 🏍️ Light Cycle Game Grid

![Light Cycle Grid Arena](docs/images/lightcycle_grid.jpg)

The **Light Cycle Grid** translates classic arcade and cinematic light cycle action into Unreal Engine 1:

- **Solid Light Trails:** Cycles dynamically spawn continuous impassable light ribbon meshes that persist across the arena.
- **Instantaneous 90-Degree Cornering:** Snappy grid-aligned navigation designed for tactical boxing and corridor traps.
- **Multi-Team Support:** Red, Blue, Green, and Yellow combat factions with color-coordinated cycle meshes and ribbon materials.
- **Dynamic Explosions:** Wall collisions trigger volumetric voxel detonations with customized shockwave physics.

---

## 🧬 Robin's Living Grid (Cellular Automata)

![Robin's Living Grid System](docs/images/living_grid_tiles.jpg)

Engineered by core developer **Robin Bussell**, the **Living Grid** is an interactive floor logic system powered by Conway's Game of Life cellular automata:

- **State Hierarchy:** Tiles transition through `Alive`, `Dead`, `WaitAlive`, `WaitDead`, `VeryDead`, and `Spinout`.
- **Conway Automata Rules:** Each tile calculates its 8 cardinal and diagonal neighbors every cycle of the central `LifeTileClock`.
- **Spinout Physics:** When tiles derez, `tile.uc` calculates procedural tilts, glow intensity shifts, detachment physics, and plummet animations into the cyber abyss.
- **Circuit Bus Interlocking:** `wirenode.uc` and `diffuser.uc` route signal pulses from tile transitions to environmental movers, blast doors, and deadly flux traps.

---

## 👾 Master Control Program (MCP) Core

![Master Control Program Core](docs/images/mcp_core.jpg)

The ultimate endgame objective: deep penetration into the heart of the system to confront the **MCP Core** — a multi-tiered fortress of rotating geometric shields, defensive data conduits, and deadly beam arrays.

---

## 🎮 Game Modes

| Mode Identifier | Full Name | Description |
|:---|:---|:---|
| **DDA** | **Deadly DiscArena** | Pure gladiator disc combat in custom hexagonal, circular, and multi-level arenas (namesake to the Deadly Disc). |
| **DOT** | **Discs of Tron** | Authentic recreation of Bally Midway's 1983 arcade sequel featuring suspended platforms, chasm voids, and energy deflectors. |
| **LC** | **Light Cycle Grid** | High-velocity team vehicular combat focused on perimeter enclosure and corridor trapping. |
| **AS** | **UTron Assault** | Multi-stage objective missions: infiltrate I/O Towers, bypass recognizer patrols, and overload the MCP Core. |
| **CTF** | **UTron Capture The Flag** | High-speed data packet interception and delivery across mirrored circuit grid maps. |
| **DOM** | **UTron Domination** | Hold key system subnets and memory registers against enemy program incursions. |
| **JL** | **Jai-Lai** | Fast-paced energetic sports arena combat utilizing custom ball-launcher mechanics and bounce walls. |

---

## 📂 Repository & Installation Structure

This repository directly reflects the exact folder structure required for installation inside Unreal Tournament:

```
TheUTronProject/
├── System/                      # Compiled packages (.u) & configuration manifests
│   ├── UTron.u                  # Main gameplay package (17.29 MB)
│   ├── UTronMedia.u             # Audio & graphic textures package (21.18 MB)
│   ├── UTronMenu.u              # UWindow custom UI & menus (5.62 MB)
│   └── UTronBrowser.u           # Server browser tab & game spy links (22 KB)
├── UTron/                       # Core UnrealScript source, models, and audio
│   ├── Classes/                 # 261 clean .uc source files
│   ├── Models/                  # 77 3D vertex mesh pairs (_a.3d, _d.3d)
│   ├── Textures/                # 112 source PCX skins and UI assets
│   └── Sounds/                  # Raw WAV audio effects
├── UTronMedia/Classes/          # Media loader classes
├── UTronMenu/Classes/           # 92 UWindow UI, HUD, and config classes
├── UTronBrowser/Classes/        # 9 GameSpy and server browser classes
├── Maps/                        # 131 TRON-themed .unr arena and grid maps
├── Textures/                    # 49 .utx neon circuit and skin packages
├── Sounds/                      # 15 .uax digital sound effect packages
├── Music/                       # 4 .umx tracker music soundtracks
├── Release/                     # UMOD and ZIP release build scripts
└── docs/                        # Complete technical documentation suite
    ├── images/                  # High-resolution illustrations & diagrams
    ├── UTron_Archive_Full_Audit_Report.md
    ├── UTron_Game_Design_Document.md
    ├── UTron_Master_Implementation_Plan.md
    ├── UTron_Master_Roadmap.md
    ├── UTron_PRD.md
    ├── UTron_Developer_Guide.md
    ├── UTron_User_Guide.md
    ├── UTron_STATUS.md
    └── UTron_CHANGELOG.md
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
