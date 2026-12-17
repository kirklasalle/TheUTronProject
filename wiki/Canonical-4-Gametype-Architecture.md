# Canonical 4-Gametype Architecture

UTron organizes all gameplay into **four distinct canonical game modes** enforced directly in `UTronMenu` (`UTronMenuStartMatchClientWindow.uc`, `UTronMenuMapListCW.uc`) and `System/UTronProject.ini`.

---

## 1. UTron Arcade Classic (`UTron.UTronArcadeClassic`) — **5 Maps**

Recreates the **1982 Bally Midway *TRON* arcade cabinet** using an **I/O Tower portal hub** plus **four discipline maps** matching the cabinet's four iconic events:

| Role | Map File | Actors & Mechanics |
|---|---|---|
| **I/O Tower 4-Portal Hub** | `UTron-IO-Center2-Beta1.unr` | Central hub (`4` `Botpack.VisibleTeleporter` portals, `4` `PlayerStart`s) routing players into the 4 arcade games |
| **Game 1: Battle Tanks** | `UTron-Tank-IOTower-42.unr` | Orthogonal circuit maze featuring Tank combat and overhead patrolling `UTron.Recognizer` sentries |
| **Game 2: Light Cycles** | `UTron-LC-LightCycleGrid.unr` | Classic 90-degree orthogonal Light Cycle vector arena |
| **Game 3: The Spiders (Gridbugs)** | `DOT-gridbug.unr` | Restored Gridbug swarm arena (`40` `UTron.Gridbug` spider actors, `8` `PlayerStart`s) |
| **Game 4: MCP Barrier** | `UTron-AST-UTron-Beta-CommandCenter.unr` | Assault against Sark's Command Center and the rotating Master Control Program shield barrier |

---

## 2. Discs of UTron Arcade (`UTron.UTronDOT`) — **1 Map**

Recreates the second arcade classic (**Discs of Tron**):

| Role | Map File | Details |
|---|---|---|
| **Discs of UTron Arena** | `DOT-$TipTRONicIV.unr` | **1 exclusive canonical map** featuring `43` moving ring `Mover`s over the void, `11` `PlayerStart`s, and `0` external third-party package dependencies |

---

## 3. Deadly Disc Arena (`UTron.UTronDDA`) — **Open Mapper Roster**

Team & free-for-all disc tournament gladiator combat (`extends Botpack.TeamGamePlus`; unified registration replacing legacy non-existent `UTronTeamGame`). Unlike the locked arcade rosters above, **Deadly Disc Arena accepts any compatible `DDA-*`, `DM-*`, `DOM-*`, or community-authored arena**:

- **Tournament Standard:** `DDA-UTron4-BETA1.unr`
- **Grand Face Colosseum:** `DDA-UTRON-Face.unr`
- **Sark's Arena:** `DM-UTron-Sarks Arena-Beta2.unr`
- **Multi-Tiered & Concentric Arenas:** `DM-UTron3-BETA1.unr`, `DM-UTron5-Beta2.unr`, `UTron-DC-UTron-Tri-ArenaBETA.unr`
- **Classic Heritage Arenas:** `UTron1-Beta7.unr` (enabled via `UTron.Tronmatch` fallback gametype)

---

## 4. UTron Redigitized (`UTron.UTronRedigitized`) — **Separate SP / Co-Op RPG**

Tied directly to Kirk LaSalle's transmedia short film ***Tron Re-Digitized***:

- **Story & Quest Engine:** Drives the 5-stage quest progression (`REDIG_01` through `REDIG_05`) in `UTronQuestManager.uc`.
- **Open-World Sector Hubs:** `DC-UTron-Cyberic-SECTOR4b.unr`, `UTron-BootSector-1.unr`, `DM-UTron-MesaSimulation-BETA3.unr`, `UTronIntro.unr`.
- **World Systems:** Interactive **Living Grid** floor logic tiles (`lifetile`, `LifeTileClock`), allow-listed **I/O Port** inter-server gateways (`UTronIOPort`), and conversational **AIML NPCs** (`UTronAIMLBridge`).

See **[UTron Redigitized Story & Quests](UTron-Redigitized-Story-and-Quests)** for full storyline details.
