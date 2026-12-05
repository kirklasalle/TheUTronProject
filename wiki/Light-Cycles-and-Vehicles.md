# Light Cycles & Vehicles

![Light Cycle Grid Concept](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/lightcycle_grid.jpg)

| Historical In-Game Cockpit HUD (2001) | Historical UnrealEd Preview (2001) |
|---|---|
| ![Light Cycle HUD](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_lightcycle_ingame_hud.jpg) | ![Light Cycle UEd](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_lightcycle_ued_preview.jpg) |

---

## 1. Server-Authoritative Light Cycle Architecture (`CyclePawn.uc` & `Wall.uc`)

Legacy client-trusting cycle physics suffered from speed desyncs, 180° self-kill reversals, missing skins at compile time, and $O(N_{\text{actors}})$ trail destruction scans. All of these are hardened in `UTron.u`:

1. **90° Orthogonal Turning & Reversal Protection (`CRIT-06`, `SEC-08`):**
   - Spawn headings are preserved (`BeginState` no longer resets East), and `SnapRotation` masks/rounds headings to the nearest orthogonal grid axis (`0`, `16384`, `32768`, `49152` Unreal Rotator units).
   - `TrailBike.Dodge` validates input direction first and rejects 180° instant reversals *before* mutating rotation or spawning walls.
2. **Server-Authoritative Throttle & Trail RPCs (`CRIT-04`):**
   - `ServerSetCycleSpeed(Mode, Dir)` drives `+35%` Turbo Boost, `-50%` Airbrake, and Cruise (`BaseArenaSpeed`) server-side (`CycleTargetSpeed`, `TickCycleTurbo`), throttling `ServerMoveInfo` to `<= 1 Hz` per pawn (`SEC-07`).
   - `ServerToggleCycleWall()` toggles light-wall trail emission authoritatively on the server.
3. **Bounded Intrusive Linked-List Trail Walls (`CRIT-03`):**
   - `Wall.uc` carries an intrusive `NextRiderWall` pointer managed by `CyclePawn.RegisterTrailWall`.
   - Active trail count per rider is strictly capped (`MaxTrailWalls = 120`): the oldest segment transitions cleanly to `FadingOut` when exceeded, eliminating unbounded actor exhaustion in long matches.
   - `DestroyWalls()` unlinks and clears only the owning rider's chain in $O(N_{\text{rider}})$ time instead of scanning `AllActors(class'Wall')`.
4. **On-Demand Skin Resolution & Cycle Baton Lifecycle (`Test-CycleLifecycle.ps1`):**
   - Team textures from `Textures/UTronPawns.utx` load dynamically at runtime (solving `#exec` class shadowing across `CyclePawn` subclasses).
   - **Mount / Dismount (`CycleBaton`):** Verified across **182 native checks & 20 full mount/dismount cycles**: dismounting seals the active trail, restores walking collision/speed/skins and equips `CycleBaton` + `DeadlyDisc`; firing `CycleBaton` checks spatial clearance before remounting cleanly.

---

## 2. Tanks, Recognizers & Vehicle Prototypes

| Historical Recognizer Render (2001) | Historical Tank Combat Arena (2001) |
|---|---|
| ![Recognizer](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_recognizer_model.jpg) | ![Tank Arena](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_tank_combat_arena.jpg) |

- **Recognizers (`UTron.Recognizer`, `UTron2004.UTronRecognizer`):** Hovering MCP enforcement patrols firing twin plasma bolts over Sector Hubs and Tank Mazes (`UTron-Tank-IOTower-42.unr`).
- **Digital Tanks (`UTron.TankMesh`, `UTron.TankGun`, `UTron2004.UTronTank`):** Heavy turreted armored units built for Stage 2 arcade warfare and Onslaught-scale UT2004 grids.
- **UT2004 Karma Vehicles (`UTron2004/`):** In Stage 2 (UT2004 Patch 3374), cycles, tanks, recognizers, and the *Apex Digitron* cyber sports car upgrade to full `SVehicle` / Karma physics. See [UT2004 Stage 2 Edition](UT2004-Stage-2-Edition).
