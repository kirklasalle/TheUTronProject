# 🔷 UTron — Master Implementation Plan (MIP)

> **Document Type:** Production Engineering Blueprint & Roadmap to Completion  
> **Author:** Kirk LaSalle & Antigravity AI Engineering Team  
> **Development Infrastructure:** Unreal Agent Harness (`D:\Projects\unrealagentharness`)  
> **Target Engines:** Unreal Tournament 99 / GOTY (OldUnreal 469e) & UT2004 (UE2.5 Bridge)  
> **Status:** Active Execution Plan  

---

## 1. Engineering Philosophy & Tooling Architecture

> **P0 update:** [Gameplay standards and restoration plan](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md)
> takes priority: beta-grounded disc repair, LightCycle/baton lifecycle and complete
> Dev Inventory before new HUD/prefix migration and playable-map expansion.

> **2026-11-01 precedence:** The [current audit](docs/UTron_Code_Documentation_Audit_2026-11-01.md)
> and [map-curation playbook](docs/UTron_Map_Curation_Playbook.md) govern active
> map work. Historical roadmap completion labels below are not fresh verification.

### 1.1 The Role of the Unreal Agent Harness (UAH)
The completion of UTron is powered by **Kirk LaSalle’s Unreal Agent Harness** located at `D:\Projects\unrealagentharness` ([kirklasalle/unrealagentharness](https://github.com/kirklasalle/unrealagentharness)).

UAH provides an automated, agentic game development and procedural level synthesis pipeline specifically engineered for classic and modern Unreal engines.

```mermaid
graph TD
    UAH["Unreal Agent Harness<br/>(D:\Projects\unrealagentharness)"] --> EngineProfile["Engine Profile: ut99_utron<br/>(config/engine_profiles.json)"]
    UAH --> Cockpit["Native Win32/Tkinter Cockpit<br/>(<35MB RAM footprint)"]
    UAH --> CSG["2-Stage Synchronized CSG Synthesizer<br/>(OBJ LOAD -> MAP IMPORT -> Carving)"]
    UAH --> NavSynth["Autonomous Navigation Lattice Synthesizer<br/>(50+ Node reachability, +50 UU clearance)"]
    UAH --> SafetyLaw["75% Engine Budget Law<br/>(Prevents 65k node GPF crashes)"]
    UAH --> TestSuite["Automated Test Suites<br/>(test_harness.py)"]
    
    EngineProfile --> UTronCompilation["UT99 System Compiler<br/>(UCC make -nobind)"]
    CSG --> MapGen["Automated DDA & DOT Map Generation"]
    NavSynth --> BotAI["Bot Reachability & Pathing Validation"]
```

### 1.2 Key Architectural Tenets & Safety Laws
1. **Measured budgets:** Brush/node/actor budgets are planning heuristics, not
   proof against BSP errors or GPFs. Measure on a pinned engine and renderer.
2. **Reviewed generation:** Inspect each generator's actual command order,
   package paths, actor classes and properties before dispatching it.
3. **Preservation boundaries:** The curation CLI stages only external working
   copies. Existing harness dispatch does not itself guarantee path isolation
   or successful editor completion.

---

## 2. Archive Sanitization & Asset Relocation Workflow

### 2.1 The Problem
The 3.2 GB archive currently contains **8,554 files**, with:
* **343 excess duplicate files** (28.66 MB of redundancy across version backups).
* **61 native Unreal 1 legacy monster/prop classes** (`Zombie.uc`, `Wolfgar.uc`, `BabyCrab.uc`, etc.).
* **32 third-party mutators** (`fooze-ut.zip` [171 MB], `oldskool235full.zip`, `slv2`, etc.).
* **Temporary Word/RTF files** (`~$RON OUTLINE.rtf`, `~WRD3400.tmp`).

### 2.2 Relocation Architecture

```mermaid
flowchart TD
    Archive["UTron Archive (3.2 GB)"] --> Filter{"Audit Classifier"}
    Filter -->|"UTron Core Assets"| WorkingTree["Active Source Tree<br/>(D:\Projects\GameDevelopment\TheUTronProject\UTron_Source)"]
    Filter -->|"Excess Duplicates"| DupeVault["D:\Projects\GameDevelopment\TheUTronProject\Archive_Duplicates"]
    Filter -->|"Non-UTron Engine Classes"| RefUnreal["D:\Projects\GameDevelopment\TheUTronProject\Archive_Reference\Unreal1_Native"]
    Filter -->|"Third-Party Mutators"| RefMutators["D:\Projects\GameDevelopment\TheUTronProject\Archive_Reference\ThirdParty_Mutators"]
    Filter -->|"Historical Backups"| ColdStorage["D:\Projects\GameDevelopment\TheUTronProject\Archive_ColdStorage_Backups"]
```

### 2.3 Preservation-First Curation (replaces automatic relocation)
The relocation diagram above is a historical proposal, not authorization to move
or delete archive content.
1. Inventory SHA-256 values and provenance without changing original files.
2. Group exact duplicates; retain every historical name and source location.
3. Review playability, dependencies, authorship and intended rules before
   selecting a working candidate. Newest timestamp is never the selection rule.
4. Stage a hash-pinned copy with `tools\curate_maps.py stage`; keep originals
   and third-party archive packages in place. Resolve redistribution separately.

---

## 3. Package Compilation & Build Pipeline

### 3.1 The Four Current UT99 Source Packages

```mermaid
graph LR
    subgraph "Core Packages"
        UTMedia["UTronMedia.u<br/>(Textures, Sounds, Music, Voice)"]
        UTronMain["UTron.u<br/>(Pawns, Weapons, GameModes, HUD, Logic Tiles, FX)"]
        UTMenu["UTronMenu.u<br/>(UWindow menus)"]
        UTBrowser["UTronBrowser.u<br/>(Server browser)"]
    end
    
    UTMedia --> UTronMain
    UTronMain --> UTMenu
```

### 3.2 Clean Build Execution Steps
1. **Isolated target:** Prepare a disposable, licensed UT installation, with the
   pinned patch and declared dependencies. Never clean the shared live install.
2. **Inputs:** Stage current source and import assets; preserve installed binary
   snapshots. Configure stock edit packages followed by UTronMedia, UTron,
   UTronMenu and UTronBrowser. No current `UTronPawns` source package exists.
3. **Compile only in that isolated copy:** Remove generated UTron package outputs
   there when a clean build is required; do not delete input dependencies.
   From its System directory:
   ```powershell
   .\ucc.exe make -nobind INI=UnrealTournament.ini
   ```
4. **Validation:** Retain compiler logs and output hashes, verify exported classes,
   then load/playtest curated maps. Harness generated-text tests do not instantiate
   UnrealScript classes or replace a compiler/runtime test.

---

## 4. Phase-by-Phase Roadmap to Full Release

```mermaid
gantt
    title UTron Master Production Schedule
    dateFormat  YYYY-MM-DD
    section Phase 1: Audit & Ingestion
    Archive Audit & Contributor Citations     :done, 2026-10-28, 1d
    Sanitization & Duplicate Classification    :done, 2026-10-28, 1d
    section Phase 2: Engine & Build
    Clean UCC Compilation (469e)              :active, 2026-11-01, 14d
    UAH Engine Profile Integration            :2026-11-08, 10d
    section Phase 3: The Living Grid
    Robin's Logic Tile Optimization           :2026-11-15, 14d
    Automata Arena Generator in UAH           :2026-11-22, 14d
    section Phase 4: Arcade & Combat
    Deadly DiscArena (DDA) Polish             :2026-12-01, 14d
    Discs of Tron (DOT) Platform Physics      :2026-12-10, 14d
    Light Cycle Solid Wall Trail Engine       :2026-12-20, 21d
    section Phase 5: UI & Cockpit
    Custom Vector HUD Implementation          :2027-01-10, 14d
    UAH Map Server & Browser Tabs Integration :2027-01-20, 14d
    section Phase 6: Campaign & HUBs
    Central Mainframe HUB Level Synthesis     :2027-02-01, 21d
    Quest Directive System & Story Maps       :2027-02-15, 28d
    section Phase 7: v1.0 Launch & UT2004
    Public v1.0 Release Candidate             :2027-03-20, 14d
    UT2004 Bridge Porting (UE2.5)             :2027-04-05, 30d
```

---

## 5. Technical Deep Dive: Priority Systems

### 5.1 System 1: Deadly Disc Combat & Bot AI Overhaul
* **Lead Engineers:** Kirk LaSalle, Robin Bussell (Physics), LedZep (AI Architecture).
* **Objective:** Complete the return-flight homing, wall deflections, and intelligent bot behavior.
* **Bot AI State Machine (`UTronMaleBotPlus.uc`):**
  ```unrealscript
  function EvaluateDiscCombat(pawn Enemy) {
      local float Distance;
      Distance = VSize(Enemy.Location - Location);
      
      // If disc is held and clear line of sight -> Lead target & throw
      if (bDiscReady && LineOfSightTo(Enemy)) {
          TargetLeadVector = PredictLocation(Enemy, DiscVelocity);
          ThrowDeadlyDisc(TargetLeadVector);
          NextDecisionTime = Level.TimeSeconds + 0.6;
      }
      // If disc is flying: check hit probability
      else if (!bDiscReady && DiscActor != None) {
          if (DiscTrajectoryMissed(Enemy) && Level.TimeSeconds > NextDecisionTime) {
              RecallDeadlyDisc(); // Engage digital return tether
          }
      }
      // If enemy throws incoming disc: attempt defensive block
      if (DetectIncomingDiscHazard()) {
          EngageAltFireBlock();
      }
  }
  ```

### 5.2 System 2: Robin’s Living Grid & Logic Tiles
* **Engine Files:** `lifetile.uc`, `LifeTileClock.uc`, `votetile.uc`, `tile.uc`.
* **Objective:** Enable dynamic cellular automata arenas and interactive puzzle rooms.
* **Action Items:**
  1. **Network Replication:** Ensure `lifetile.ScaleGlow` and state transitions (`Alive`, `Dead`, `spinout`) are replicated reliably to network clients via `RemoteRole = ROLE_SimulatedProxy`.
  2. **Performance Capping:** Use UAH’s 75% Engine Budget Law to bound tile matrices to maximum $16 \times 16$ or $24 \times 24$ active cells per room, avoiding `RadiusActors` search spikes during generation ticks.
  3. **Event Linking:** Connect `lifetile` Touch/UnTouch event broadcasts to dynamic platform movers, laser fences, and derez zones in UnrealEd.

### 5.3 System 3: Light Cycle Wall Collision Engine
* **Engine Files:** `LightCycle.uc`, `LightCycleB.uc`, `LightCycleR.uc`, `LightCycleY.uc`.
* **Objective:** Complete solid polygonal light ribbon extrusion and zero-tolerance collision detection.
* **Action Items:**
  1. Instantiate a dedicated ribbon emitter actor (`LightRibbonSection`) extruded every 16 Unreal Units behind the cycle’s rear axle.
  2. Set `bCollideActors = True`, `bBlockPlayers = True`, `bBlockActors = True` on extruded trail segments.
  3. Register front-bumper collision traces; on contact with any active ribbon, trigger `Killed(Instigator, 'Derezzed')` with massive neon spark explosion effects.

### 5.4 System 4: Central Mainframe HUB & Map Server Interconnect
* **Engine Files:** `UTronBrowserModFact.uc`, `UTronStartMatchCW.uc`, `UTronMenu.u`.
* **Objective:** Interconnect cyberspace sectors into a living digital universe.
* **Action Items:**
  1. Build the central landmark level: `UTron-HUB-CentralMainframe.unr`.
  2. Embed **I/O Beam Teleporters** using `Teleporter` actors configured with remote server destinations (`URL="utron.gamegrid.net:7777/UTron-DDA-Face?Class=UTron.Flynn"`).
  3. Maintain player subroutine inventory across server transitions using client-side `.ini` persistence or master server database replication.

---

## 6. Unreal Agent Harness (UAH) Operational Workflows

To accelerate production, Kirk LaSalle and the AI agents will utilize the following automated harness workflows:

### Workflow 1: Launching the Development Cockpit
```cmd
cd /d D:\Projects\unrealagentharness
launch_harness_ut99_utron.bat
```
* Automatically verifies `G:\UnrealTournament\System\UnrealEd.exe`.
* Launches UnrealEd with `INI=UTronEditor.ini`.
* Initializes the native Win32/Tkinter Cockpit UI consuming <35MB RAM.

### Workflow 2: Automated DDA/DOT Arena Room Synthesis
* Using UAH's in-editor Room Synthesizer:
  1. Agent inputs dimensions (e.g., $2048 \times 2048 \times 1024$ UU).
  2. CSG Synthesizer carves outer room brush.
  3. Surface textures mapped to `UTronTextures.utx`.
  4. Robin's `lifetile` grid automatically placed at floor coordinates.
  5. Navigation lattice generated with 50+ reachability nodes, offset +50 UU from floor, with jump pads and player starts.
  6. Automatic validation against the 75% Engine Budget Law.

### Workflow 3: Automated Test Suite Execution
```cmd
cd /d D:\Projects\unrealagentharness
.venv\Scripts\python.exe test_harness.py --engine ut99_utron --suite all
```
* Verifies class resolution, asset imports, map loading, and memory allocations.

---

## 7. Dual-Engine Bridge: UT2004 Expansion (UE2.5)

Once the flagship UT99 GOTY (OldUnreal 469e) release is finalized, the codebase will bridge forward into **Unreal Tournament 2004**:
* **Vehicle Engine Upgrade:** Leverage UT2004’s native `ONSVehicle` (Onslaught vehicle code) for the Light Cycles and Recognizers, providing native 6-DOF physics, suspension, and built-in network vehicle replication!
* **Karma Physics Integration:** Utilize Karma ragdoll derez effects for disintegrated characters.
* **Enhanced Shaders:** Add real-time bloom, glow post-processing, and specular highlight shaders on character armor and weapon trails.

---

## 8. Success Criteria & Release Checklist

- [x] **Full Archive Audit Completed** (8,554 files, 3.2 GB analyzed).
- [x] **All Contributor Credits Reconstructed & Cited** (50+ team members honored).
- [x] **Name Correction Enforced:** **Deadly DiscArena (DDA)** verified across all documentation.
- [x] **Robin's Logic Tile System** fully documented and integrated into game design.
- [x] **Unreal Agent Harness Integration** operationalized with `ut99_utron` profile.
- [ ] **Clean UCC Compilation** of `UTron.u`, `UTronPawns.u`, `UTronMedia.u`.
- [ ] **Deadly Disc Weapon & Bot AI Polish** (rate self, lead targeting, defensive block).
- [ ] **Living Grid Arena Level** created showcasing Conway's Game of Life floor mechanics.
- [ ] **24 Release-Ready Maps Polished** with complete bot pathing.
- [ ] **Central Mainframe HUB** operational with functional I/O Beam teleporters.
- [ ] **Public v1.0 Release** published on GitHub and ModDB.

---

*"Greetings, Program. The Grid is ready for compiling."*
