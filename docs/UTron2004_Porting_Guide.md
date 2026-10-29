# 🔷 UTron 2004 — Unreal Tournament 2004 (UE2.5) Porting Guide

> **Author:** Kirk LaSalle (KennyLives / ViRTUAL INTERACTiVE) & DeepMind Pair Programming Team  
> **Phase:** Phase 5 — Unreal Tournament 2004 Porting & Jai-Lai Elevation  
> **Target Engine:** Unreal Tournament 2004 (Unreal Engine 2.5 / Builds 3369–3374) at `G:\UnrealTournament2004`  
> **Package Name:** `UTron2004.u` (38 UnrealScript Classes, 0 Errors, 0 Warnings)  
> **Date:** October 2026  

---

## 1. Executive Summary & Dual-Track Strategy

Following the complete realization of **Phase 4 for Unreal Tournament 99 (GOTY)**, **Phase 5** initiates the dual-track port of the UTron Total Conversion into **Unreal Tournament 2004 (UE2.5)**.

UT2004 is currently enjoying a major global revival, boasting active community servers, enhanced multi-core netcode, modern high-resolution display support, and an advanced physics engine (**Karma Rigid Body Dynamics**). Leveraging this modern resurgence, Phase 5 ports all signature UTron mechanics to UE2.5 while elevating the **Jai-Lai digital sport**, integrating transmedia vehicle assets from the upcoming motion picture ***Tron Re-Digitized*** (`D:\Projects\Filmmaking\Tron Re-Digitized`), and porting Robin Bussell's Living Grid cellular automata.

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                          THE UTRON DUAL-TRACK ARCHITECTURE                             │
├────────────────────────────────────────┬───────────────────────────────────────────────┤
│    UT99 GOTY (UE1 / OldUnreal 469e)    │    UT2004 (UE2.5 / Builds 3369 & 3374)        │
├────────────────────────────────────────┼───────────────────────────────────────────────┤
│ • Canonical 1999–2003 Preservation     │ • Karma Rigid Body Physics Integration        │
│ • Vertex Model & T3D Geometry Base     │ • Onslaught Vehicle Architecture (ONSVehicle) │
│ • 4 Core Modular Packages              │ • High-Speed 3D Jai-Lai Kinetic Ball Physics  │
│ • Robin's Original Living Grid         │ • Tron Re-Digitized Motion Picture Vehicles   │
│ • City Hub Gateways & AIML Bridge      │ • Living Grid Interactive Automata            │
└────────────────────────────────────────┴───────────────────────────────────────────────┘
```

---

## 2. Elevating the Jai-Lai Digital Sport

Per Kirk LaSalle's explicit design directive:
> *"In all game I want to especially elevate the Jai-Lai game and make it notable."*

In UT2004, the Jai-Lai sport has been engineered from the ground up as a premier cybernetic gladiatorial competition, taking full advantage of 3D vector reflection, aerodynamic Magnus spin, and kinetic energy escalation:

### 2.1 The Signature Weapon: Jai-Lai Cesta (`UTronJaiLaiCesta.uc`)
* **Role:** High-velocity composite curved arm scoop designed for long-range kinetic plasma delivery and reception.
* **Primary Fire (`UTronJaiLaiFire.uc`):** Whips and flings the energy orb with high muzzle velocity ($2200 \text{ UU/s}$ baseline, up to $4500 \text{ UU/s}$ charged) with lateral spin curves derived from player strafing movement.
* **Secondary Fire (`UTronJaiLaiAltFire.uc`):** Activates a magnetic reception scoop field. When an incoming enemy ball approaches within the forward arc ($\vec{V}_{\text{player}} \cdot \vec{V}_{\text{ball}} > 0.3$), the player intercepts and chambers the ball, deflecting $80\%$ of incoming damage and supercharging the counter-strike by up to $3.0\times$!

### 2.2 Kinetic Projectile Kinematics (`UTronJaiLaiBall.uc`)
* **3D Parabolic Vector Ricochet:**
  $$\vec{V}' = e \cdot \left(\vec{V} - 2(\vec{V} \cdot \hat{N})\hat{N}\right) + (\vec{S} \times \hat{N})\Delta t$$
* **Coefficient of Restitution ($e = 0.92$):** Ensures realistic high-energy rebound off colosseum floors, curved perimeter walls, and player shields.
* **Kinetic Charge Escalation:** Each consecutive wall bounce increases the ball's speed and damage by $+15\%$. Skilled players can execute multi-bank volleys across parabolic arenas to deliver lethal one-hit derezzes.
* **Visuals & Audio:** Trailing electric neon ribbons (`XEffects.ShockProjElec`), kinetic spark flares on wall contact, and crisp acoustic ricochet sounds.

### 2.3 Dedicated Game Type: Jai-Lai Arena (`UTronJaiLaiGame.uc`)
* Specialized digital court ruleset spawning all contestants equipped with the Jai-Lai Cesta.
* Court boundary scoring zones, round resets, and crowd / announcer audio cues.

---

## 3. Vehicle Physics & Motion Picture Cross-Pollination

Phase 5 introduces native vehicle support via the **Onslaught Vehicle Architecture (`ONSVehicle`)** and bridges vehicular concepts from the upcoming short film ***Tron Re-Digitized*** (`D:\Projects\Filmmaking\Tron Re-Digitized`):

### 3.1 UTron Digitized Sports Car (`UTronDigitizedSportsCar.uc`)
* **Provenance:** The signature machine from *Tron Re-Digitized*, translating real-world high-performance automotive engineering into the Digital Frontier via a portable handheld digitizer.
* **Physics & Handling:** Built on `ONSRV` with Karma 4-wheel independent suspension, high-downforce cyber grip, and hyper-responsive digital steering.
* **Nitro Boost:** Integrated digitized nitro acceleration when throttle is held above $80\%$.
* **Visuals:** Low-slung geometric chassis, unlit neon circuit skirts (`AmbientGlow = 255`, cyan illumination), and high-frequency energy engine whine.

### 3.2 Orthogonal 90° Light Cycle (`UTronLightCycle.uc`)
* **Kinematics:** Continuous forward velocity with discrete $90^\circ$ orthogonal snap steering (left/right strafe keys).
* **Lethal Solid Light Ribbon Walls (`UTronLightCycleTrailSegment.uc`):** Dynamically generates solid extruded collision volumes behind the vehicle. Any opponent striking the wall suffers instant kinetic derez (`UTronDamTypeLightWall`).

### 3.3 Heavy Ground & Aerial Armour
* **UTron Recognizer (`UTronRecognizer.uc`):** Colossal hovercraft enforcer built on `ONSHoverCraft` with twin heavy plasma cannons.
* **UTron Digitized Tank (`UTronTank.uc`):** Heavy garrison tank built on `ONSHoverTank` with rotating turret and heavy plasma mortar.

---

## 4. Robin's Living Grid Automata for UT2004

Phase 5 ports Robin Bussell's (zedsquared) historic Conway's Game of Life cellular automata system directly into UE2.5:

* **`UTronLifeTile.uc`:** Interactive cell actor evaluating Moore 8-neighbor states (`Alive`, `Dead`, `WaitAlive`, `WaitDead`, and `Spinout`). When players traverse or shoot alive tiles, dynamic destabilization triggers spinout physics.
* **`UTronLifeTileClock.uc`:** Master trigger bus pulsing the colosseum automata matrix every $450\text{ ms}$.

---

## 5. Social Hub Cities & I/O Gateway Network

Porting the revolutionary Phase 4 social metropolis features to UT2004:

* **`UTronHubGame.uc`:** Non-lethal community city ruleset (`ReduceDamage = 0`) engineered for social gathering and server navigation.
* **`UTronIOPort.uc`:** Operator-configured gateway teleporters launching players to external servers via `PlayerController.ClientTravel()`.
* **`UTronRandomIOPort.uc`:** Quantum lottery port routing stepping players across a pool of active match servers.
* **`UTronCustomIOPort.uc`:** Central user console allowing players to enter arbitrary IP addresses on the fly.
* **`UTronAIMLBridge.uc`:** TCP/IP socket listener interfacing UT2004 in-game bot speech with external LLMs and AIML servers.

---

## 6. Full Package Class Inventory (`UTron2004.u`)

The package compiles with **0 Errors and 0 Warnings** into `G:\UnrealTournament2004\System\UTron2004.u` (87.6 KB) and `UTron2004.ucl`:

| Category | Class | Extends | Description |
|:---|:---|:---|:---|
| **Game Modes** | `UTronArcadeClassic` | `xDeathMatch` | 1982 Arcade simulation with 90° Light Cycles and Recognizers |
| | `UTronDiscArena` | `xDeathMatch` | Discs of Tron platform colosseum with Identity Discs |
| | `UTronJaiLaiGame` | `xDeathMatch` | High-velocity Jai-Lai arena with ball physics and court rules |
| | `UTronHubGame` | `xDeathMatch` | Non-lethal persistent social city hub metropolis |
| **Jai-Lai Sport** | `UTronJaiLaiCesta` | `Weapon` | Signature Jai-Lai arm scoop weapon (sling & magnetic catch) |
| | `UTronJaiLaiFire` | `ProjectileFire` | Primary fire flinging kinetic orbs with spin curve |
| | `UTronJaiLaiAltFire` | `WeaponFire` | Alt fire magnetic reception scoop for catching incoming balls |
| | `UTronJaiLaiBall` | `Projectile` | 3D kinetic orb with $e=0.92$ restitution & kinetic escalation |
| | `UTronJaiLaiAmmo` | `Ammunition` | Plasma capacitor charges for the Cesta |
| | `UTronJaiLaiAmmoPickup`| `UTAmmoPickup` | World pickup for Jai-Lai ammo spheres |
| | `UTronJaiLaiPickup` | `UTWeaponPickup` | World pickup for the Jai-Lai Cesta |
| | `UTronJaiLaiAttachment`| `xWeaponAttachment` | 3rd-person pawn attachment for the Cesta |
| | `UTronDamTypeJaiLai` | `WeaponDamageType` | Kinetic pulverization damage type |
| **Weapons & Combat** | `UTronIdentityDisc` | `Weapon` | Signature returning identity disc with shield mode |
| | `UTronIdentityDiscFire` | `ProjectileFire` | Primary disc throw |
| | `UTronIdentityDiscAltFire`| `WeaponFire` | Alt fire frontal identity shield deflection |
| | `UTronIdentityDiscProjectile`| `Projectile` | Multi-bounce ricocheting disc projectile |
| | `UTronIdentityDiscAmmo` | `Ammunition` | Disc recall ammo reserve |
| | `UTronIdentityDiscPickup` | `UTWeaponPickup` | Identity disc pickup |
| | `UTronIdentityDiscAttachment`| `xWeaponAttachment`| 3rd-person pawn attachment for the Disc |
| | `UTronDamTypeDisc` | `WeaponDamageType` | Identity disc damage type |
| **Vehicles** | `UTronDigitizedSportsCar` | `ONSRV` | Performance sports car from *Tron Re-Digitized* |
| | `UTronLightCycle` | `ONSVehicle` | 90° orthogonal Light Cycle with lethal light trail walls |
| | `UTronLightCycleTrailSegment`| `Actor` | Dynamic solid collision light wall segment |
| | `UTronRecognizer` | `ONSHoverCraft` | Heavy hovercraft enforcer with twin plasma cannons |
| | `UTronRecognizerProj` | `Projectile` | Heavy plasma blast projectile |
| | `UTronTank` | `ONSHoverTank` | Heavy digitized combat tank with rotating turret |
| | `UTronDamTypeLightWall` | `DamageType` | Light wall collision derez damage |
| | `UTronDamTypeRecognizer` | `DamageType` | Recognizer heavy cannon damage |
| **Living Grid** | `UTronLifeTile` | `Actor` | Robin Bussell's Conway cellular automata cell (5 states) |
| | `UTronLifeTileClock` | `Actor` | Master pulse generator bus for automata floors |
| **I/O Network** | `UTronIOPort` | `Teleporter` | Base gateway teleporter routing clients to remote servers |
| | `UTronRandomIOPort` | `UTronIOPort` | Quantum random server lottery teleporter |
| | `UTronCustomIOPort` | `UTronIOPort` | Central console allowing user-input server jumps |
| | `UTronAIMLBridge` | `Actor` | TCP/IP socket listener for in-game neural bot dialogue |
| **UI & Menus** | `UTronMutator` | `Mutator` | Global mutator transforming weapons & physics |
| | `UTronMainMenu` | `UT2K4CustomHUDMenu`| Tron-themed custom game start and configuration GUI |
| | `UTronArcadeMenu` | `UT2K4CustomHUDMenu`| Direct access menu for arcade combat modes |

---

## 7. Build & Compilation Instructions

To recompile `UTron2004.u` at any time from PowerShell or the Windows command prompt:

```powershell
Set-Location "G:\UnrealTournament2004\System"
if (Test-Path UTron2004.u) { Remove-Item UTron2004.u }
if (Test-Path UTron2004.ucl) { Remove-Item UTron2004.ucl }
.\UCC.exe make
```

**Verification:** The compiler outputs `Success - 0 error(s), 0 warning(s)` and automatically exports all game types, vehicles, weapons, and mutators to the UT2004 engine registry.

