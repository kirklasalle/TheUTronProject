# ðŸ”· UTron â€” Developer Guide

> *Technical reference for contributors to the UTron Total Conversion.*

**Current asset workflow:** use the
[local managed resource catalogue](docs/UTron_Resource_Catalogue.md) for
hash/object/container discovery, and the
[beta Disc recovery procedure](docs/UTron_Beta_Disc_Recovery.md) for source
provenance, material-slot restoration and isolated native validation.
The opt-in addon is deployed separately; the complete source build is still
asset-incomplete. Cycle Baton source now uses a recovered GuardStaff rod
placeholder, not a renamed melee weapon.

---

## Table of Contents
1. [Development Environment](#1-development-environment)
2. [Project Architecture](#2-project-architecture)
3. [UnrealScript Guide](#3-unrealscript-guide)
4. [Weapon Systems](#4-weapon-systems)
5. [Game Modes](#5-game-modes)
6. [Character System](#6-character-system)
7. [HUD Development](#7-hud-development)
8. [Map Creation](#8-map-creation)
9. [Textures & Models](#9-textures--models)
10. [Build Process](#10-build-process)
11. [Network Replication](#11-network-replication)
12. [Bot AI](#12-bot-ai)
13. [Debugging](#13-debugging)
14. [Coding Standards](#14-coding-standards)

---

## 1. Development Environment

> **Core-feature development:** [Gameplay standard and restoration gates](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md).
> `UTronDevInventory` is a source prototype registered in both project INT files;
> compile/deploy only in an isolated test install. Existing custom inventory
> overrides skip the ordinary mutator hook, so automatic spawn loadouts require
> integration. Diffuser and pickup HUD/effects are still pending. The new Cycle
> Baton is conditional on on-foot CyclePawn and needs client/artwork qualification.

### Isolated cycle lifecycle regression

Run [Test-CycleLifecycle.ps1](tools/Test-CycleLifecycle.ps1) from the project root
with `-EngineRoot G:\UnrealTournament -Workspace C:\UTronCycleQA-R01`.
The workspace must be new and outside the project/engine trees. The native
fixture passed 181 checks over 20 cycles with existing binary assets; it is not
a full-tree rebuild or two-client/artwork/HUD certification. The test process
is stopped by PID, and logs/report remain in the workspace. Do not deploy the
new INT entries alone without a rebuilt production package containing the class.

> **2026-11-01 operational correction:** Follow the
> [curation playbook](docs/UTron_Map_Curation_Playbook.md) and
> [audit](docs/UTron_Code_Documentation_Audit_2026-11-01.md).
> Later package diagrams/examples in this guide include historical architecture,
> not a verified current build recipe. Never clean or compile in the shared
> installed engine as part of map inventory.

### 1.1 Required Software

| Tool | Version | Purpose |
|:---|:---|:---|
| **Unreal Tournament** | GOTY + pinned OldUnreal 469e target | Current configured UT99 lane; older patch compatibility unverified |
| **UCC** | From the pinned UT99 installation | UnrealScript compiler; use an isolated build copy |
| **UnrealEd** | From the same pinned UT99 installation | Do not mix editor/engine generations |
| **3DS Max** | 3â€“5 | 3D modeling (optional) |
| **Text Editor** | Any (WOTgreal, Notepad++, VS Code) | Code editing |
| **GIMP/Photoshop** | Any | Texture creation |

### 1.2 Setting Up the Development Environment

```
{UT_Install}/
â”œâ”€â”€ System/
â”‚   â”œâ”€â”€ ucc.exe                    # UnrealScript compiler
â”‚   â”œâ”€â”€ UnrealTournament.ini       # Engine config
â”‚   â”œâ”€â”€ UTron.ini                  # UTron config
â”‚   â”œâ”€â”€ UTron.int                  # Localization
â”‚   â””â”€â”€ [compiled .u packages]
â”œâ”€â”€ Textures/
â”‚   â””â”€â”€ [.utx texture packages]
â”œâ”€â”€ Sounds/
â”‚   â””â”€â”€ [.uax audio packages]
â”œâ”€â”€ Maps/
â”‚   â””â”€â”€ [.unr map files]
â””â”€â”€ UTron/
    â””â”€â”€ Classes/                   # SOURCE CODE (.uc files)
        â”œâ”€â”€ DeadlyDisc.uc
        â”œâ”€â”€ DiscFlying.uc
        â”œâ”€â”€ UTronDeathMatchPlus.uc
        â””â”€â”€ [all .uc files]
```

### 1.3 Configuring the Compiler

In an isolated build copy, retain the stock edit packages and append the current
source packages to the compiler INI in dependency order:

```ini
[Editor.EditorEngine]
EditPackages=UTronMedia
EditPackages=UTron
EditPackages=UTronMenu
EditPackages=UTronBrowser
```

### 1.4 Build Script

The active source layout has no separate `UTronPawns` package. Actor classes
reside in `UTron`. The editor launch INI and compiler INI serve different purposes;
inspect both rather than assuming a palette test checks package compilation.

Create `UCC Make UTron.bat` only in the isolated build's `System/` directory:

```batch
@echo off
ucc make -nobind INI=UnrealTournament.ini
pause
```

---

## 2. Project Architecture

### 2.1 Package Structure

```mermaid
graph TD
    A["UTron.u<br/>(Main Package)"] --> B["Weapons"]
    A --> C["Game Types"]
    A --> D["HUD / UI"]
    A --> E["Effects / FX"]
    A --> F["Utilities"]
    
    G["UTronPawns.u<br/>(Characters)"] --> H["Player Classes"]
    G --> I["Bot AI Classes"]
    G --> J["NPC Actors"]
    
    K["UTronMedia.u<br/>(Assets)"] --> L["Sounds"]
    K --> M["Music"]
    K --> N["Textures"]
    
    O["Sark.u<br/>(Sark Package)"] --> P["Sark Character"]
    
    Q["Disintegration.u"] --> R["Derez Effects"]
    
    S["AMEN.u"] --> T["Animations"]
```

### 2.2 Key Source Files

| File | Size | Description |
|:---|:---:|:---|
| `UTronDeathMatchPlus.uc` | 44 KB | Core deathmatch game type â€” largest single file |
| `UTronTeamGamePlus.uc` | 25 KB | Team game logic |
| `UTronAS.uc` | 29 KB | Assault mode |
| `UTronCTF.uc` | 23 KB | CTF mode |
| `DeadlyDisc.uc` | 24 KB | Disc weapon (1st person) |
| `DiscFlying.uc` | 18 KB | Disc projectile physics |
| `UTronTournamentGameInfo.uc` | 14 KB | Base game info class |
| `UTronDOM.uc` | 14 KB | Domination mode |
| `UTronLMS.uc` | 10 KB | Last Man Standing |
| `Flynn.uc` | 9 KB | Flynn character (675 animation frames) |
| `Tron.uc` | 9 KB | Tron character |
| `UTronTeamHUD.uc` | 8 KB | Custom HUD |

---

## 3. UnrealScript Guide

### 3.1 UTron Class Hierarchy

```
Engine.Actor
â”œâ”€â”€ Engine.Pawn
â”‚   â””â”€â”€ Botpack.TournamentPlayer
â”‚       â””â”€â”€ Botpack.TournamentMale
â”‚           â””â”€â”€ UTronPawns.UTronTournamentMale      â† UTron base character
â”‚               â”œâ”€â”€ UTronPawns.Flynn
â”‚               â”œâ”€â”€ UTronPawns.Tron
â”‚               â”œâ”€â”€ UTronPawns.Sark
â”‚               â””â”€â”€ UTronPawns.Guard
â”‚
â”œâ”€â”€ Engine.Inventory
â”‚   â””â”€â”€ Engine.Weapon
â”‚       â””â”€â”€ Botpack.TournamentWeapon
â”‚           â””â”€â”€ UTron.DeadlyDisc                     â† Identity Disc weapon
â”‚
â”œâ”€â”€ Engine.Projectile
â”‚   â””â”€â”€ UTron.DiscFlying                             â† Disc projectile
â”‚   â””â”€â”€ Botpack.ShockProj
â”‚       â””â”€â”€ UTron.Energy                             â† Energy projectile
â”‚
â”œâ”€â”€ Engine.GameInfo
â”‚   â””â”€â”€ Botpack.DeathMatchPlus
â”‚       â””â”€â”€ UTron.UTronDeathMatchPlus                â† Base game type
â”‚           â”œâ”€â”€ UTron.UTronTeamGamePlus
â”‚           â”œâ”€â”€ UTron.UTronCTF
â”‚           â”œâ”€â”€ UTron.UTronAS
â”‚           â”œâ”€â”€ UTron.UTronDOM
â”‚           â””â”€â”€ UTron.UTronLMS
â”‚
â””â”€â”€ Engine.HUD
    â””â”€â”€ Botpack.ChallengeHUD
        â””â”€â”€ UTron.UTronTeamHUD                       â† Custom HUD
```

### 3.2 Key UnrealScript Concepts for UTron

#### States
UTron heavily uses UnrealScript's **state** system for the disc weapon:

```unrealscript
// DeadlyDisc weapon states
state NormalFire {
    function Fire(float F) {
        // Throw disc
        ProjectileFire(ProjectileClass, ProjectileSpeed, bWarnTarget);
    }
}

state DiscAway {
    // Disc is in flight â€” player cannot throw again
    function Fire(float F) {
        // Recall disc
        disc.GotoState('Returning');
    }
    
    function AltFire(float F) {
        // Cannot block while disc is away
    }
}

state Blocking {
    // Player is blocking with disc raised
    function AnimEnd() {
        // Return to ready state
    }
}
```

#### Replication
Network synchronization for the disc:

```unrealscript
class DiscFlying expands Projectile;

replication {
    reliable if(Role == ROLE_Authority)
        ServerLocation, ServerVelocity;
}
```

---

## 4. Weapon Systems

### 4.1 DeadlyDisc â€” Implementation Deep Dive

The disc weapon (`DeadlyDisc.uc`) is the most complex weapon in UTron. Key variables:

```unrealscript
// Key properties
var DeadlyDisc OwnerWeapon;       // Reference back to weapon
var int NumWallHits;              // Wall bounce counter
var bool bCanHitInstigator;       // Can disc hit owner
var bool bSwooping, bSwoop;      // Swoop flight mode
var bool bReturnFlightDamage;    // Damage during return
var float return_time;            // Time before auto-return
var float outward_time;           // Outward flight duration
var float maxdv, homingdv;        // Homing parameters
var float fastseek;               // Lock-on seek speed
var float pull_in_radius;         // Return capture radius
var actor seektarget;             // Current lock target
var class<effects> blockeffect;   // Block visual effect
var bool hostile;                 // Disc turned against owner
```

### 4.2 DiscFlying â€” State Machine

```mermaid
stateDiagram-v2
    [*] --> Outward: Spawned
    Outward --> Flying: outward_time elapsed
    Flying --> Swooping: bSwoop triggered
    Swooping --> Flying: Swoop complete
    Flying --> Returning: Fire pressed / return_time
    Flying --> WallBounce: Hit wall
    WallBounce --> Flying: Ricochet
    Flying --> HitTarget: Hit enemy Pawn
    Returning --> Caught: Reached owner
    Returning --> HitTarget: Hit enemy during return
    Caught --> [*]: Weapon re-armed
    HitTarget --> [*]: Damage applied, disc destroyed or returns
```

### 4.3 Adding a New Weapon

1. Create a new `.uc` file extending `TournamentWeapon`:
```unrealscript
class MyNewWeapon expands TournamentWeapon;

// Import mesh
#exec MESH IMPORT MESH=MyWeapon ANIVFILE=MODELS\MyWeapon_a.3d DATAFILE=MODELS\MyWeapon_d.3d
#exec MESH ORIGIN MESH=MyWeapon X=0 Y=0 Z=0
// ... animation sequences, textures, etc.
```

2. Add it to the weapon list in your game type class
3. Place pickup actors on maps
4. Implement bot AI rating in `RateSelf()`:
```unrealscript
simulated function float RateSelf(out int bUseAltMode) {
    // Return priority rating for bot weapon selection
    return 0.6; // 0.0 to 1.0
}
```

---

## 5. Game Modes

### 5.1 UTronDeathMatchPlus Architecture

This is the largest and most complex class (44 KB). Key overrides:

```unrealscript
class UTronDeathMatchPlus expands DeathMatchPlus;

// Custom scoring
function ScoreKill(pawn Killer, pawn Other) {
    // "Derez" instead of "Kill"
    // Custom scoring rules for disc combat
}

// Custom spawn with disc
function AddDefaultInventory(Pawn PlayerPawn) {
    // Give player a DeadlyDisc
    // Apply UTron-specific loadout
}

// Custom messages
function BroadcastDeathMessage(pawn Killer, pawn Other, name damageType) {
    // "Player was DEREZZED by OtherPlayer"
}
```

### 5.2 Creating a New Game Mode

1. Extend `UTronDeathMatchPlus` (or the appropriate base):
```unrealscript
class UTronMyMode expands UTronDeathMatchPlus;

defaultproperties {
    GameName="My UTron Mode"
    MapPrefix="UTron-MY"
}
```

2. Register in the `.int` file:
```ini
[Public]
Object=(Name=UTron.UTronMyMode,Class=Class,MetaClass=Botpack.TournamentGameInfo)
```

3. Create map list class:
```unrealscript
class MyModeMapList expands MapList;
defaultproperties {
    Maps(0)="UTron-MY-FirstMap"
}
```

---

## 6. Character System

### 6.1 Character Class Structure

Each character requires 3 classes:

| Class | Base | Purpose |
|:---|:---|:---|
| `Flynn.uc` | `UTronTournamentMale` | Player model with mesh, animations, skins |
| `FlynnBot.uc` | `UTronMaleBotPlus` | Bot configuration for this character |
| `FlynnSelect.uc` | `SelectionDude` | Preview mesh for character selection screen |

### 6.2 Animation Frame Reference

All UTron characters share a standard animation set:

| Animation | Frames | Description |
|:---|:---|:---|
| Breath1 | 15 | Idle breathing |
| AimDnSm/AimUpSm | 1 each | Weapon aim poses |
| RunSmFr | 10 | Running with weapon fire |
| StillSmFr | 15 | Standing fire |
| BackRun | 10 | Running backward |
| BlockSm | 1 | Blocking pose |
| DodgeF/B/L/R | 1 each | Dodge animations |
| JumpLgFr | 1 | Jump |
| Dead1â€“Dead8 | 13â€“25 each | Death/derez animations |
| Taunt1 | 20 | Taunt animation |
| ThroatCut | 15 | Victory animation |
| Wave | 20 | Wave gesture |

### 6.3 Adding a New Character

1. Create 3D model with all required animation sequences
2. Export as `_a.3d` (animation) and `_d.3d` (data) files
3. Create texture skins as `.PCX` files (256Ã—256 standard)
4. Write the 3 class files (character, bot, selection)
5. Register in `.int` file

---

## 7. HUD Development

### 7.1 UTronTeamHUD

The custom HUD extends `ChallengeHUD`:

```unrealscript
class UTronTeamHUD expands ChallengeTeamHUD;

// Override to draw Tron-styled elements
simulated function PostRender(canvas Canvas) {
    Super.PostRender(Canvas);
    // Draw custom health bar (circuit-line style)
    // Draw disc status indicator
    // Draw energy meter
    // Draw team colors (neon glow)
}
```

### 7.2 HUD Elements Needed

> [!WARNING]
> The HUD was the #1 release blocker. These elements need implementation:

| Element | Priority | Description |
|:---|:---:|:---|
| **Disc Status** | P0 | Show if disc is held, thrown, or returning |
| **Derez Health Bar** | P0 | Circuit-line health bar with Tron aesthetic |
| **Energy Display** | P0 | Current program energy level |
| **Lock-On Reticle** | P1 | Visual indicator when disc is locked on target |
| **Crosshair** | P0 | Custom Tron-styled crosshair |
| **Kill/Derez Feed** | P1 | Custom message display for derez events |
| **Team Score** | P1 | Team score with Tron colors |

---

## 8. Map Creation

### 8.1 Naming Convention

All UTron maps **must** follow this naming pattern:

```
UTron-{GameType}-{MapName}.unr
```

| Prefix | Game Type |
|:---|:---|
| `UTron-DDA-` | Deadly DiscArena |
| `UTron-DC-` | Disc Combat |
| `UTron-DOT-` | Discs of Tron |
| `UTron-LC-` | Light Cycle |
| `UTron-AST-` | Assault |
| `UTron-JL-` | Jai-Lai |
| `UTron-Tank-` | Tank/Vehicle |

### 8.2 Design Guidelines

1. **Texture Packages:** Use `UTronTextures.utx` and related UTron texture packs
2. **Lighting:** Dark ambient with bright neon accent lights (cyan, blue, orange)
3. **Architecture:** Clean geometric shapes â€” cubes, cylinders, platforms
4. **Scale:** Larger than typical UT maps â€” disc combat needs open sightlines
5. **Bot Pathing:** Place path nodes for bot navigation; test with 4+ bots
6. **Game Type:** Set the correct game type class in level properties

### 8.3 Essential Map Actors

| Actor | Purpose |
|:---|:---|
| `PlayerStart` | Spawn points (8â€“16 per map) |
| `PathNode` | Bot navigation waypoints |
| `InventorySpot` | Pickup spawn locations |
| `NavigationPoint` | Additional bot navigation |

---

## 9. Textures & Models

### 9.1 Texture Specifications

| Property | Standard |
|:---|:---|
| Format | `.PCX` (256 colors) or `.BMP` |
| Resolution | 256Ã—256 (standard), 512Ã—512 (large), 64Ã—64 (small) |
| Color Palette | Tron neon: cyan (#00FFFF), blue (#0088FF), orange (#FF8800), black (#000000) |
| Flags | `FLAGS=2` for two-sided skins |

### 9.2 Model Specifications

| Property | Standard |
|:---|:---|
| Format | Vertex mesh (`.3d` pairs: `_a.3d` animation, `_d.3d` data) |
| Alternative | `.3DS` (3DS Max export) |
| Scale | `MESHMAP SCALE X=0.1 Y=0.1 Z=0.2` (standard character scale) |
| LOD | `LODPARAMS STRENGTH=0.1` |

---

## 10. Build Process

### 10.1 Compiling

```batch
cd {UT}\System
ucc make
```

### 10.2 Common Build Errors

| Error | Cause | Fix |
|:---|:---|:---|
| `Failed to find object` | Missing dependency package | Add `EditPackages=` line to `.ini` |
| `Bad class name` | Typo in `extends` clause | Check class name spelling |
| `Error importing texture` | Missing `.PCX` file | Ensure texture file exists at specified path |
| `Can't find file` | Missing model `.3d` file | Verify model paths in `#exec` directives |

### 10.3 UMOD Packaging

Use `ucc master` or the UMOD Wizard tool to create distributable packages:

```batch
ucc master UTron.umod
```

---

## 11. Network Replication

### 11.1 Disc Replication

The disc projectile uses custom replication for smooth network play:

```unrealscript
replication {
    reliable if(Role == ROLE_Authority)
        ServerLocation, ServerVelocity, seektarget, bSwooping;
}
```

### 11.2 Key Principles
- Server is authoritative for disc position and damage
- Client predicts disc position between server updates
- Lock-on target must be replicated to client for visual feedback
- Disc state changes (thrown/returning/caught) must be reliable

---

## 12. Bot AI

### 12.1 Current Bot Behavior

Bots extend `UTronMaleBotPlus` which provides basic combat AI. Current issues:
- Bots treat disc like a rapid-fire gun (throw/recall too fast)
- Bots don't use lock-on
- Bots don't block incoming discs

### 12.2 Proposed AI Design (from LedZep)

```
1. Bot throws disc at target
2. Bot continues to move and dodge
3. Bot evaluates:
   - Distance between disc and target
   - Probability of hit based on trajectory
   - Time disc has been flying
4. If hit probability LOW â†’ recall disc
5. If hit probability HIGH â†’ let disc fly / guide with lock
6. Bot leads target (aims ahead of movement)
7. Bot attempts block when enemy disc is incoming
```

### 12.3 Implementing Bot AI

Override in the weapon class:
```unrealscript
function float RateSelf(out int bUseAltMode) {
    // Rate disc based on distance to target
    // Close range: prefer melee
    // Medium range: high disc rating
    // Long range: moderate disc rating
}

function float SuggestAttackStyle() {
    // Return negative for defensive (stay back, throw disc)
    return -0.4;
}
```

---

## 13. Debugging

### 13.1 Console Commands

| Command | Purpose |
|:---|:---|
| `showlog` | Display log window |
| `set UTron.DeadlyDisc bDebug true` | Enable debug logging |
| `stat all` | Show performance statistics |
| `ghost` | No-clip mode for map inspection |
| `fly` | Flight mode |
| `god` | Invulnerability |
| `summon UTron.DeadlyDisc` | Spawn disc pickup |

### 13.2 Log Files
- Engine log: `{UT}/System/UnrealTournament.log`
- Compiler output: Console window during `ucc make`

---

## 14. Coding Standards

### 14.1 File Naming
- Classes: `PascalCase.uc` (e.g., `DeadlyDisc.uc`)
- One class per file
- Filename must match class name exactly

### 14.2 Code Style
```unrealscript
// Comment describing the class purpose
class MyClass expands ParentClass;

// Variables grouped by purpose
var int SomeCounter;
var bool bSomeFlag;
var float SomeValue;

// Replication block (if needed)
replication {
    reliable if(Role == ROLE_Authority)
        SomeCounter;
}

// Functions with descriptive names
function DoSomething(float Value) {
    local int LocalVar;
    
    // Clear logic with comments
    if (Value > 0) {
        LocalVar = int(Value);
    }
}
```

### 14.3 Contribution Workflow

1. Fork/clone the repository
2. Create a feature branch: `feature/my-feature`
3. Make changes with clear commit messages
4. Test: compile with `ucc make`, test in-game
5. Submit pull request with description of changes

---

*"Greetings, Program." â€” Sark*
