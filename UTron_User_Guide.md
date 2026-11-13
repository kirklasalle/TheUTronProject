# ðŸ”· UTron â€” User Guide

> *Welcome to the Game Grid, Program.*

**Disc recovery (2026-11-01):** restart the installed game and enable
**UTron Beta Disc Restoration** in Mutators, or use
`Launch_UTron_JaiLai_Restored.bat`. Press **and release** primary Fire to throw.
Jai-Lai is granted in DOT but its attack/catch animation assets remain incomplete;
the mutator explicitly reports that limitation. See the
[recovery instructions](docs/UTron_Beta_Disc_Recovery.md).

---

## Table of Contents
1. [Installation](#1-installation)
2. [First Launch](#2-first-launch)
3. [Characters](#3-characters)
4. [Weapons](#4-weapons)
5. [Game Modes](#5-game-modes)
6. [Maps](#6-maps)
7. [Controls](#7-controls)
8. [Tips & Strategies](#8-tips--strategies)
9. [Troubleshooting](#9-troubleshooting)

---

## 1. Installation

> **2026-11-01:** The current configured target is GOTY with pinned OldUnreal
> 469e, using the harness `ut99_utron` profile and `UTronProject.ini`.
> Current registered domains include Discs of UTron Arcade, UTron Arcade Classic,
> Deadly Disc Arena, UTron Redigitized and UTron Match.
> Older menu/install examples below are historical, not a certified installer.
> See the [release hold](Release/README.md) and [current status](UTron_STATUS.md).

### Prerequisites
- **Unreal Tournament (1999)** â€” Game of the Year Edition (build 436)
- Windows XP through Windows 11
- 500 MB free disk space

### Method A: UMOD Installer (Recommended)
1. Locate the UTron `.umod` package file
2. **Double-click** the `.umod` file
3. The Unreal Tournament installer will launch automatically
4. Follow the installation prompts
5. Click **Finish** when complete

### Method B: Manual Installation
1. Extract the UTron archive
2. Copy files to your UT installation directory:

| Source Folder | Destination | Files |
|:---|:---|:---|
| `System/` | `{UT}/System/` | `.u`, `.int`, `.ini` files |
| `Textures/` | `{UT}/Textures/` | `.utx` files |
| `Sounds/` | `{UT}/Sounds/` | `.uax` files |
| `Maps/` | `{UT}/Maps/` | `.unr` files |

3. Add UTron to your `UnrealTournament.ini` under `[Engine.GameEngine]` ServerPackages

### Verification
After installation, launch UT99 and check:
- **Mod Menu** â†’ UTron should appear in the game type list
- **Practice Session** â†’ UTron game types should be selectable
- **Player Setup** â†’ UTron characters (Flynn, Tron, Sark, Guard) should be available

---

## 2. First Launch

### Starting a Practice Match
1. Launch **Unreal Tournament**
2. Select **Practice Session** from the main menu
3. Under **Game Type**, scroll to find **UTron** game types:
   - **UTron DeathMatch** â€” Free-for-all disc combat
   - **UTron Team Game** â€” Team-based combat
   - **UTron Disc Arena** â€” Pure disc combat
4. Select a map (maps with `UTron-` prefix are recommended)
5. Configure bot count and difficulty
6. Click **Start**

### Recommended First Experience
- **Game Type:** UTron DeathMatch
- **Map:** `UTron-DDA-UTron3-BETA1` or `UTron-DDA-UTron5-BETA1`
- **Bots:** 3â€“5 at Skilled difficulty
- **Character:** Flynn (balanced, good for learning)

---

## 3. Characters

### Playable Characters

```mermaid
graph LR
    A["Programs<br/>(Blue Team)"] --> A1["Tron<br/>Security Program<br/>Balanced â€¢ Precise"]
    A --> A2["Flynn<br/>The User<br/>Versatile â€¢ Creative"]
    
    B["MCP Forces<br/>(Red Team)"] --> B1["Sark<br/>Commander<br/>Powerful â€¢ Aggressive"]
    B --> B2["Guard<br/>Enforcer<br/>Standard â€¢ Reliable"]
    B --> B3["MCP<br/>Master Control<br/>Boss Character"]
```

| Character | Faction | Strengths | Play Style |
|:---|:---|:---|:---|
| **Flynn** | Users (Blue) | Balanced stats, versatile | Adaptive, creative disc play |
| **Tron** | Programs (Blue) | Precision, disc control | Methodical, defensive player |
| **Sark** | MCP (Red) | Raw power, intimidation | Aggressive, overwhelming force |
| **Guard** | MCP (Red) | Reliability, consistency | Solid fundamentals |
| **MCP** | MCP (Red) | Unique abilities | Boss-tier character |

### Character Selection
1. Open **Player Setup** from the main menu or in-game menu
2. Select your desired character model
3. Choose team skin variant (Blue/Red)
4. Your character will persist across matches until changed

---

## 4. Weapons

> **Current corrections (2026-11-01):** Deadly Disc presentation/control is
> owner-reported broken; the beta is the comparison baseline, not an installed
> fix. EnergyORB is a weapon, `lifetile` is an environmental automaton, and
> `diffuser` is a map tile, not the defensive inventory weapon described below.
> The old "Life Tile" / "Power Level" pickup labels are not verified class
> mappings. Use the [actual inventory table](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md).
> Cycle Baton + Fire mounting and the complete **UTron Dev Inventory** are
> development requirements, not yet certified player features.

> **Cycle prototype controls:** after a rebuilt isolated test package is wired,
> `ExitCycle` dismounts and selects the disc. Select **Cycle Baton** (weapon
> group 8 / weapon cycling) and use primary Fire to mount. `EnterCycle` now
> explains this control; `ExitCycle` no longer toggles back into riding.
> Blocked/falling/dead/hazardous mounts are rejected without consuming inventory.
> Server fixture tests passed; this is not yet deployed or client/artwork-qualified.

### 4.1 The Identity Disc (Primary Weapon)

The **Deadly Disc** is the signature weapon of UTron and the most important tool in your arsenal. Unlike conventional FPS weapons, the disc is a **controllable projectile** that you throw, guide, and catch.

```mermaid
flowchart LR
    A["ðŸ”µ HELD"] -->|"Fire"| B["ðŸŸ¡ THROWN"]
    B -->|"Flies toward target"| C["ðŸ’« FLYING"]
    C -->|"Fire again"| D["â†©ï¸ RETURNING"]
    C -->|"Hits wall"| E["âš¡ BOUNCED"]
    E -->|"Continues"| C
    C -->|"Hits enemy"| F["ðŸ’¥ HIT! Derez!"]
    D -->|"Reaches you"| G["âœ… CAUGHT"]
    G --> A
    A -->|"Alt-Fire"| H["ðŸ›¡ï¸ BLOCK"]
    H -->|"Deflects incoming"| A
```

#### Disc Controls

| Action | Key | Description |
|:---|:---|:---|
| **Throw** | Fire (Left Click) | Launches disc as projectile toward crosshair |
| **Recall** | Fire (while disc is out) | Disc returns to you in an arc |
| **Lock On** | Hold Fire | Disc homes toward locked target (experimental) |
| **Block** | Alt-Fire (Right Click) | Raise disc defensively to block incoming discs |
| **Swoop** | Movement during throw | Disc follows curved trajectory based on movement |

#### Disc Behavior
- **Wall Bounces:** Disc ricochets off walls â€” use this to hit targets around corners
- **Damage:** Direct hit causes significant damage (can derez in 1â€“3 hits depending on settings)
- **Trail:** Disc leaves a glowing light trail as it flies
- **Return Flight:** Returning disc can still damage enemies it passes through
- **Catch:** You must be in position to catch the returning disc; missed catches leave it on the ground

> [!TIP]
> **Advanced Technique:** Throw the disc, then move sideways. The disc's return path will sweep through a wider area, potentially hitting enemies who dodged the initial throw.

### 4.2 MPLP (Multi-Purpose Laser Projector)

The MPLP is a versatile ranged weapon that fires energy bolts. It serves as the secondary weapon for players who want ranged options beyond the disc.

| Fire Mode | Description |
|:---|:---|
| Primary | Single energy bolt â€” accurate, moderate damage |
| Alt-Fire | Boosted shot â€” slower, higher damage |

### 4.3 Energy Stick

A melee-range energy weapon for close-quarters combat. Swing the energy stick to deliver damage at close range. Best used when an opponent's disc is away.

### 4.4 EMP (Electromagnetic Pulse)

Area-of-effect weapon that disrupts programs in a radius. Useful for crowd control in team games.

### 4.5 Diffuser

Defensive utility weapon. Creates energy dispersal to shield against incoming projectiles.

### 4.6 Pickups

| Pickup | Effect |
|:---|:---|
| **Energy ORB** | Restores health/energy |
| **Life Tile** | Full health restoration |
| **Power Level** | Temporary power boost |

---

## 5. Game Modes

> **New curated-map standard:** UTA-GB/TK/LC/MCP for the four UTron Arcade
> environments, DOT for Discs of UTron Arcade, RED for ReDigitized quests and HUB
> for city/server hubs. [Full prefix/HUD policy](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md)
> also retains legacy/testing lanes. Existing originals and menu prefix filters
> remain unchanged; do not rename maps until references are migrated and tested.

### 5.1 Deadly DiscArena (DDA)
**The classic UTron experience.** Free-for-all disc combat in enclosed arenas. Throw your disc, block incoming discs, and derez your opponents.

- **Objective:** Score the most derezzes before time expires
- **Players:** 2â€“16
- **Maps:** `UTron-DDA-*` prefix

### 5.2 Discs of Tron (DOT)
Based on the **Discs of Tron** arcade sequel. Combat takes place on **elevated platforms** at different heights. Hit opponents off platforms or derez them with disc hits.

- **Objective:** Derez opponents on elevated platforms
- **Players:** 2â€“8
- **Maps:** `DOT-*` prefix, `UTron-DC-*` prefix

### 5.3 Team Game
**Team-based disc combat** with Red (MCP) vs Blue (Programs). Work together to derez the opposing team.

- **Objective:** Team with most derezzes wins
- **Players:** 4â€“32
- **Teams:** 2 (Programs vs MCP Forces)

### 5.4 Capture The Flag (CTF)
Capture the enemy team's flag and return it to your base. Defend your own flag with disc combat.

- **Objective:** Capture enemy flag 3 times (configurable)
- **Players:** 4â€“32

### 5.5 Assault
**Objective-based missions** where one team attacks and one defends. Storm the Command Center, breach the I/O Tower, etc.

- **Objective:** Complete objectives within time limit
- **Players:** 6â€“16
- **Maps:** `UTron-AST-*` prefix

### 5.6 Domination
Control key points on the map. Stand on a control point to capture it for your team. Points tick score over time.

- **Objective:** Control the most points for the longest time
- **Players:** 4â€“16
- **Maps:** `UTron-DC-*` prefix

### 5.7 Last Man Standing
No respawns. Last program standing wins. Conserve your energy and make every disc throw count.

- **Objective:** Be the last program alive
- **Players:** 2â€“16

### 5.8 Light Cycle Grid (Experimental)
**Race light cycles** on the Game Grid. Leave light walls behind you. Contact with any wall derezzes you.

- **Objective:** Be the last cycle running
- **Players:** 2â€“8
- **Maps:** `UTron-LC-*`, `Cycle-Map*`

---

## 6. Maps

### Featured Maps

| Map | Type | Description |
|:---|:---|:---|
| **UTron-DDA-UTron3-BETA1** | Disc Arena | Large arena with multiple levels |
| **UTron-DDA-UTron5-BETA1** | Disc Arena | Refined arena design |
| **UTron-DDA-UTRON-Face** | Disc Arena | Face-off arena |
| **UTron-DC-UTron-Tri-ArenaBETA** | Disc Combat | Three-platform arena |
| **UTron-DDA-Discs_Of_Tron** | Discs of Tron | Classic DoT-style elevated platforms |
| **UTron-AST-UTron-Beta-CommandCenter** | Assault | Storm the Command Center |
| **UTron-LC-LightCycleGrid** | Light Cycle | Open grid for cycle races |
| **UTron-DDA-UTron-MesaSimulation-BETA** | Disc Arena | Mesa-themed combat zone |
| **UTron-Tank-IOTower-42** | Special | I/O Tower combat with vehicles |
| **UTron-BootSector-1** | Special | Boot sector themed arena |

---

## 7. Controls

### Default Key Bindings

| Action | Key |
|:---|:---|
| Move Forward | W / â†‘ |
| Move Backward | S / â†“ |
| Strafe Left | A / â† |
| Strafe Right | D / â†’ |
| Jump | Space |
| Crouch | C / Ctrl |
| Fire / Throw Disc | Left Mouse Button |
| Alt-Fire / Block | Right Mouse Button |
| Next Weapon | Mouse Wheel Up |
| Previous Weapon | Mouse Wheel Down |
| Scoreboard | Tab |
| Chat | T |
| Team Chat | Y |

---

## 8. Tips & Strategies

### Disc Combat Fundamentals
1. **Don't spam throw** â€” Your disc is a single projectile. If you miss and it's flying, you're unarmed until it returns.
2. **Use walls** â€” Bounce your disc off walls to hit targets around corners.
3. **Block incoming** â€” Alt-fire raises your disc as a shield. Time it right.
4. **Move after throwing** â€” Your movement affects the disc's return path.
5. **Watch the trail** â€” The disc's light trail shows its path. Predict where it's going.

### Advanced Tactics
- **Disc Swoop:** Throw while strafing to create a curved disc path
- **Wall Trap:** Throw disc at a wall behind your opponent â€” they back up into the ricochet
- **Catch Fake:** Pretend to recall your disc early to bait your opponent out of blocking
- **Energy Management:** Pick up Energy ORBs and Life Tiles between fights

### Team Play
- **Coordinate throws** â€” Multiple discs from different angles are nearly impossible to block
- **Cover teammates** â€” Block for allies while their disc is away
- **Control power-ups** â€” Deny Energy ORBs to the enemy team

---

## 9. Troubleshooting

### Common Issues

| Problem | Solution |
|:---|:---|
| UTron doesn't appear in game types | Verify `.u` files are in `System/` folder; check `UnrealTournament.ini` for package references |
| Missing textures (checkerboard pattern) | Ensure all `.utx` files are in `Textures/` folder |
| No sound | Verify `.uax` files are in `Sounds/` folder |
| Map list doesn't refresh | Close Practice Session and restart; known issue when switching between game types |
| Disc doesn't return | Move closer to the disc's location; it may have bounced into an unreachable area |
| Character skins wrong | Re-select character in Player Setup |
| Game crashes on map load | Ensure all texture packages referenced by the map are installed |

### Performance
- **Low FPS:** Reduce texture detail in UT99 settings; UTron runs well on any modern hardware
- **Network lag:** For best multiplayer experience, keep ping under 150ms
- **Renderer:** Try switching between Direct3D and OpenGL in UT99 settings if you experience visual artifacts

---

*"There's a war going on out there, man. Programs against Programs. I'm caught in the middle." â€” Flynn*
