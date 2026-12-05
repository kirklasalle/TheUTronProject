# Weapons, Disc Physics & Jai-Lai

![Deadly Disc Arena Concept](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/deadly_disc_combat.jpg)

---

## 1. The Deadly Identity Disc (`UTron.DeadlyDisc` & `UTron.Discflying`)

Every Program enters the Grid carrying an Identity Disc provisioned automatically via `EnsureDeadlyDisc()` and `AddDefaultInventory()`.

### Core Architecture & 2026 Remediations
- **Rewritten Bot Evaluation (`CRIT-01`):** `DeadlyDisc.RateSelf()` uses a guarded decision tree combining `AIRating` with range/health/block heuristics (alt-fire defensive shielding at close range).
- **Safe Projectile Tick (`CRIT-02`) & Jitter (`CRIT-08`):** `Discflying.Tick()` parenthesizes death checks, guards `Instigator`/`Leader`/swoop casts against `None`, and fixes ricochet jitter (`Rand(2)`).
- **Unowned Pickup Guard:** Map-placed `DeadlyDisc` actors enter `Pickup` cleanly (`Super.BeginState()`) when `Owner == None` instead of ticking `idle`/`CheckTarget()` with null pawns — verified with `0` warnings across all `9/9` canonical smoke maps (`DOT-gridbug` clean).
- **Prediction & Lock-On:** Holding aim over a target accumulates lock charge (`locklevel` up to `10`), scaling curve pursuit (`seektarget`, `maxdv + dv_per_lock * locklevel`) on throw.

### Opt-In Beta Disc Recovery (`UTronRecovery`)
- Extracted compatible 201-frame vertex meshes (`Disc_a/d.3d`, `DiscPickup_a/d.3d`, `DiscProj_a/d.3d`) and restored Jai-Lai launcher bindings inside opt-in package **`UTronRecovery.u`** (leaving `UTron.u` untouched by external binary drops unless opted in).
- Verified via `tools/Test-DiscRecovery.ps1`: **194 native checks across 20 throw/return/block cycles, 0 compile errors, 0 compile warnings**. See [`docs/UTron_Beta_Disc_Recovery.md`](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/UTron_Beta_Disc_Recovery.md).

---

## 2. Jai-Lai Cesta Launcher (`UTron.JaiLai`)

| Historical Concept Sketch (2001) | Historical 3D Weapon Model (2001) |
|---|---|
| ![Jai-Lai Design Sketch](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_jailai_design_sketch.jpg) | ![Jai-Lai 3D Model](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/historical/historical_jailai_arm_weapon.jpg) |

- **Primary Fire:** Launches high-velocity kinetic plasma orbs that maintain momentum across banking wall & ceiling ricochets in dedicated parabolic courts (`JL-UTron-JaiLai-BETA1.unr`, `UTron-JL-UTron-JaiLai-Beta.unr`).
- **Scope Honesty:** `UTronRecovery` grants Jai-Lai explicitly in `DiscRecovery`, while flagging remaining missing native attack/catch `.3d` animation frames transparently rather than masking them.

---

## 3. Extended Arsenal (`UTron/Classes/`)

| Weapon Class | Role & Mechanics |
|---|---|
| **`GuardStaff`** | Electrified melee/shock staff carried by Commander Sark's Red Guards |
| **`MPLP`** | Multi-Phase Laser Pistol (`UTron Dev Inventory` prototype) |
| **`EMP`** | Electromagnetic Grid-disruption grenade (`MetaClass=class'UTron.UTronTournamentWeapon'`) |
| **`TankGun`** | Heavy digitized plasma cannon for Battle Tank arenas |
| **`CycleBaton`** | Held mounting/dismounting rod that spawns/recalls the rider's Light Cycle (`Test-CycleLifecycle.ps1`) |
