# 🔷 UTron — Master Game Design Document (GDD)

**Version:** 2.0.0-Revival  
**Date:** October 29, 2026  
**Project Lead:** Kirk LaSalle (KennyLives / ViRTUAL INTERACTiVE)  
**Lead Systems Engineer:** Robin Bussell (zedsquared)  
**Target Engines:** Unreal Tournament 99 GOTY (UE1 / 469e) ➔ Unreal Tournament 2004 (UE2.5) ➔ Unreal Engine 5.8+  
**Transmedia Film Project:** *Tron Re-Digitized* (`D:\Projects\Filmmaking\Tron Re-Digitized`)  
**Official Portal:** `D:\Projects\Websites\TheUTronProject`  

---

## 1. Executive Vision & Core Philosophy

### Current gameplay contract

Follow the [formal prefix/HUD and restoration standard](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md).
Disc presentation and control are owner-reported broken and release-blocking.
LightCycle must implement the distinct Cycle Baton inventory/remount lifecycle.
Dev Inventory is opt-in development instrumentation, not ordinary arcade/RPG
balance. Per-domain HUDs and all four Arcade environments require observed tests.

> **Design intent vs. implementation:** This document expresses the project
> vision. Its completion, playability and network/AI claims are superseded by
> the [2026-11-01 evidence audit](docs/UTron_Code_Documentation_Audit_2026-11-01.md).
> Use the [curation playbook](docs/UTron_Map_Curation_Playbook.md) to distinguish
> film, 1982 arcade, 1983 Discs of Tron and original UTron rules.

**UTron** is a complete, multi-generational **Total Conversion mod** originally developed from **1999 to 2003** and revived in **2026** to bring the definitive, uncompromising 1982 *TRON* arcade and cinematic universe to life within the Unreal Engine ecosystem.

### Core Tenets:
1. **Authentic Cybernetic Combat:** Translating the lethal physics of the Identity Disc, 90-degree Light Cycle navigation, Discs of Tron platform duels, and high-velocity Jai-Lai plasma sport into responsive, competitive gameplay.
2. **Living Logic Systems:** Empowering arena environments with Robin Bussell's cellular automata (`lifetile.uc`, `votetile.uc`, `LifeTileClock.uc`), dynamic void drops, and signal bus circuits.
3. **Persistent Community Metropolis:** Developing giant, non-lethal **City Hub Servers** (`UTronHubGame`) where players congregate, socialize, chat, and access quantum I/O Ports to launch into remote game servers.
4. **Conversational AI Programs:** Introducing an AIML / LLM natural language bridge via the engine's internal HTTP socket, giving sentry bots and companion programs dynamic in-game dialogue.
5. **Multi-Engine Evolution:** Establishing a simultaneous dual-track pipeline advancing from UT99 GOTY to the resurgent **UT2004** community, and ultimately into **Unreal Engine 5.8+**.

---

## 2. Multi-Engine Roadmap & Film Synergy

```mermaid
flowchart TD
    subgraph Engine Tracks
        E1["Unreal Tournament 99 / GOTY<br/>(UE1 - OldUnreal 469e)<br/>Canonical Foundation"]
        E2["Unreal Tournament 2004<br/>(UE2.5)<br/>Karma Vehicles & Resurgence"]
        E3["Unreal Engine 5.8+<br/>(UE5.8+)<br/>Nanite, Lumen & Chaos"]
    end

    subgraph Motion Picture Track
        F1["Transmedia Short Film:<br/>'Tron Re-Digitized'<br/>(D:\Projects\Filmmaking\Tron Re-Digitized)"]
        F2["Portable Handheld Digitizer"]
        F3["High-Performance Cyber Sports Car"]
    end

    E1 --> E2
    E2 --> E3
    F1 --> F2
    F1 --> F3
    F3 -.->|Vehicle Mesh & Physics| E2
    F3 -.->|Nanite Vehicle Asset| E3
```

### Stage 1: Unreal Tournament 99 / GOTY (OldUnreal v469e)
- The canonical foundation: 4 compiled packages (`UTron.u`, `UTronMedia.u`, `UTronMenu.u`, `UTronBrowser.u`) with 0 errors.
- 131 playable maps, 77 3D vertex meshes, 49 texture packages, 15 audio packages.
- Full support for Deadly DiscArena, Discs of Tron, Light Cycles, Jai-Lai, and Living Grid automata.

### Stage 2: Unreal Tournament 2004 (UE2.5) — Community Resurgence
- UT2004 is currently enjoying a strong global renaissance among arena shooter communities.
- **Porting Directives:**
  - Full conversion of `UTron.u` classes to UE2.5 native UnrealScript.
  - Integration of **Karma Ragdoll & Rigid Body Physics** for Light Cycles, Recognizers, and Tanks.
  - Expansive Onslaught-style Game Grid terrains with energy node links.
  - Migration of vertex meshes to native Skeletal Meshes with complex multi-bone animations.

### Stage 3: Unreal Engine 5.8+ — Ultimate Fidelity
- Rebuilding UTron in modern UE5.8+:
  - **Nanite Virtualized Geometry:** Rendering monumental I/O Towers, MCP Citadels, and city sectors down to microscopic circuit micro-facets.
  - **Lumen Dynamic Global Illumination:** Authentic neon light bounces illuminating dark circuit floors in real time.
  - **Chaos Physics & Destruction:** Volumetric voxel shattering when light cycles hit walls or programs derez.
  - **Niagara VFX:** True volumetric ribbon trails and particle disintegration fields.

### Stage 4: Transmedia Short Film — *Tron Re-Digitized*
- Path: `D:\Projects\Filmmaking\Tron Re-Digitized`
- **Core Concept:** A brilliant engineer invents a **portable handheld digitizer**, enabling immediate physical-to-digital translation of matter on demand.
- **Key Feature:** Introduces new digital vehicles, most notably an **ultra-high-performance digital sports car** born within the system.
- **Synergy:** 3D vehicle designs and visual assets developed for the film will be imported directly as drivable vehicle classes in the UT2004 and UE5.8+ versions of UTron!

---

## 3. Elevated Game Mode: Jai-Lai

Jai-Lai is elevated to a premier, high-speed gladiatorial sport within UTron:

### Gameplay Dynamics:
- **The Cesta Arm Launcher (`JaiLai.uc`):** An authentic curved scoop mounted directly to the player's forearm, capable of catching and hurling plasma spheres (`JaiLaiBall.uc`).
- **Reactive Rebound Physics:** Projectiles bounce elastically off walls, ceiling deflectors, and angled ramps. Projectile velocity and damage scale with the number of consecutive bank shots executed before striking an opponent!
- **Specialized Stadiums:** Custom court arenas featuring tiered spectator balconies, goal scoring sensors, and electric hazard trenches (`JL-UTron-JaiLai-BETA1.unr`).

---

## 4. Phase 4: Interactive City Hubs & I/O Ports

City Hubs are designed to host hundreds of concurrent programs in a persistent, non-combat social environment:

### Architecture (`UTronHubGame`):
- **Safety Laws:** Combat is disabled (`ReduceDamage` returns 0). Players explore, chat, meet clanmates, and organize scrims.
- **Scale:** Massive digital metropolises (6144×6144 units) featuring soaring skyscrapers, luminous circuit roadways, and elevated social catwalks.

### The 4 I/O Teleportation Gateways:
1. **Quantum Random I/O Port (`UTronRandomIOPort`):**
   - Cycles through a dynamic array of registered community servers (`ServerPool[16]`).
   - Stepping into the beam instantly teleports the player to an active public match!
2. **Operator Designated Port 1 (`UTronIOPort`):**
   - Configured by the server administrator to link to an official Deadly DiscArena colosseum.
3. **Operator Designated Port 2 (`UTronIOPort`):**
   - Configured by the server host to route to a high-speed Light Cycle tournament server.
4. **Central Custom I/O Console (`UTronCustomIOPort`):**
   - An interactive terminal in the central I/O Tower plaza.
   - Players can type any IP address or domain directly to launch themselves to private clan servers or custom tournament matches!

---

## 5. Conversational AI & AIML Bridge (`UTronAIMLBridge`)

- **HTTP Sockets:** Leverages the engine's internal HTTP server port (8080/8888) to establish bi-directional communication between UT99 game events and external AIML/LLM inference engines.
- **Program Sentience:** Sentry bots, Central Scrutiniser, and Bit interact with players in natural language, imparting world lore, announcing server tournaments, and reacting dynamically to game state changes.

---

## 6. Robin's Living Grid (Cellular Automata)

- **Engine Core:** `lifetile.uc`, `votetile.uc`, `LifeTileClock.uc`.
- **States:** `Alive` (glowing cyan), `Dead` (dark grey), `WaitAlive`, `WaitDead`, and `Spinout` (detaching, tilting, falling into void).
- **Procedural Formulas:** Fully supported via `FormulaEngine.generate_utron_living_grid` across classic automata presets (`glider`, `blinker`, `pulsar`, `checkerboard`).
