# Map Catalog & Mapper Guide

The `Maps/` directory contains **77 curated unique `.unr` files** (`0` inspection errors, `0` exact duplicates, `0` missing source classes, `0` package-stem collisions). Redundant historical duplicates and unused legacy packages live safely separated in `Archive/`.

---

## 1. Canonical Gametype Map Prefixes & Menu Routing

`UTronMenu` (`UTronMenuStartMatchClientWindow.uc` and `UTronMenuMapListCW.uc`) enforces exact rosters per mode:

| Gametype Class | Map Allocation | Notes |
|---|---|---|
| `UTron.UTronArcadeClassic` | **Exact 5 Maps:** `UTron-IO-Center2-Beta1`, `UTron-Tank-IOTower-42`, `UTron-LC-LightCycleGrid`, `DOT-gridbug`, `UTron-AST-UTron-Beta-CommandCenter` | I/O Tower hub + 4 arcade disciplines |
| `UTron.UTronDOT` | **Exact 1 Map:** `DOT-$TipTRONicIV` | Cleanest, zero-external-dep DOT ring arena (`43` movers, `11` starts) |
| `UTron.UTronDDA` | **Open Roster:** `DDA-*`, `DM-*`, `DOM-*`, `JL-*`, `UTron-*` | Community mappers can add unlimited arenas |
| `UTron.UTronRedigitized` | **Story & Hubs:** `DC-*`, `DM-UTron-MesaSimulation*`, `UTron-BootSector*`, `UTronIntro` | *Tron Re-Digitized* quests, I/O ports & AIML hubs |

---

## 2. Package-Stem Collision Hygiene (`REG-02`)

UE1 resolves package imports **strictly by base stem in `[Core.System] Paths=` order, ignoring file extension** (so `Paths=../System/*.u` beats `Textures/*.utx`).
- Legacy collisions (`Textures/UTron.utx` vs `System/UTron.u`, and `Sounds/Tron.uax` vs `Textures/tron.utx`) have been audited and archived (`Archive/Textures/UTron.utx`, `Archive/Sounds/Tron.uax`), dropping multi-candidate maps across `Maps/` from **`33` to `0`**.
- **Rule for New Maps:** Always give new texture/sound/mesh packages distinct stems (e.g. `UTron2004TX.utx`, `UTronMapTex.utx`) — never reuse `UTron`, `UTronMedia`, `UTronMenu`, `UTronBrowser`, or `Tron`.

---

## 3. Automated Map Curation & Validation (`tools/curate_maps.py`)

Before committing any new or updated `.unr` map:

```powershell
# Inspect all Maps/*.unr for missing classes, duplicates, or stem collisions
python -c "from pathlib import Path; import sys; sys.path.insert(0, 'tools'); import curate_maps; inv = curate_maps.inventory(Path('.')); print(inv['summary'])"

# Boot-smoke any map in an isolated build workspace
.\tools\Test-ServerSmoke.ps1 -Workspace C:\UTronWork\build-20261204-04 -Map 'DDA-YourNewArena?game=UTron.UTronDDA'
```

Never place unowned `DeadlyDisc` pickups without verifying `0` `Accessed None` warnings via `Test-ServerSmoke.ps1` (remediated at source level in `DeadlyDisc.uc`). See also [`docs/UTron_Map_Curation_Playbook.md`](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/UTron_Map_Curation_Playbook.md).
