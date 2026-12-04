# UTron Asset Provenance, Package Collision & Archive Register

**Audit Date:** 2026-12-04  
**Scope:** Tracking `LIC-01`, `NOV-07`, `NOV-08`, `REG-02`, and `UTron Archive/` preservation & backup workflow.

---

## 1. Prebuilt Third-Party Binaries (`NOV-07`, `LIC-01`)

The repository ships prebuilt Unreal Engine 1 packages in `System/` with no accompanying `.uc` source trees in the repository:

| Package | Size (bytes) | SHA-256 | Importing Maps in `Maps/` | Provenance & Clearance Status |
|---|---:|---|---|---|
| `System/REDScripts.u` | 5,401 | `f96fc2f4a11b5d1064487e16a7e4777aeeed2437d62392a4b9e28f0fd3b72984` | None (0 direct imports in `Maps/*.unr`) | `[UNVERIFIED]` 1999-12-27 timestamp; origin & redistribution terms unrecorded. |
| `System/Utrdev.u` | 643,997 | `4316682b485ef082b1f57f313fa0755396ec818530eafe1bda84b7a0ef28ffc9` | 2 (`DM-UTron-bigcube-Test.unr` as `Utrdev`, `DM-Tron1-Beta3.unr` as `UTrdev`) | `[UNVERIFIED]` 2001-02-27 timestamp; legacy UTron dev/shared package without tracked source. |
| `System/drivable.u` | 1,317,748 | `a8353b50c9ee6dc28188405a167c01fe865a3c498d2b1dc6835677fa8877c840` | 2 (`UTron-DDA-VehicleDemo.unr` as `Drivable`, `UTron-DDA-Drivable test.unr` as `drivable`) | `[UNVERIFIED]` 2001-11-20 timestamp; third-party UT vehicle mod (`drivable.int` SHA-256 `00f1f5a606ac9089179185573f99e248d2d4ea413ac5ac385344c9cd04f717e7`). |

**Required Clearance Action:** Before any public distribution or UMOD release, confirm original author attribution and permission for `drivable.u`, `Utrdev.u`, and `REDScripts.u`, or replace the two demo maps importing `drivable`/`Utrdev` with native UTron vehicle/actor classes.

---

## 2. Non-Stock Map Texture/Resource Imports (`NOV-08`, `LIC-01`)

Static inspection of all 76 `.unr` files in `Maps/` (`curate_maps.inventory`) identified the following non-stock external package imports requiring provenance verification before public redistribution:

| Imported Package | Map Count | Importing Maps | Risk / Clearance Note |
|---|---:|---|---|
| `Q3Demon1Beta` | 1 | `DC-UTron-Cyberic-SECTOR4b.unr` | `[SUSPECTED THIRD-PARTY / Q3 PORT]` Likely Quake III Arena community asset port; verify author license. |
| `dean-pk2` | 1 | `DM-UTron-FirstEncounter.unr` | `[UNVERIFIED]` Community texture pack (`dean-pk*`). |
| `dean-pk5` | 6 | `DDA-UTron5-Beta.unr`, `DDA-UTron5-BETA1.unr`, `DM-UTron-FirstEncounter.unr`, `DM-UTron5-Beta2.unr`, `UTron-DC-UTron-Tri-ArenaBETA.unr`, `UTron5-Beta2.unr` | `[UNVERIFIED]` Community texture pack (`dean-pk*`). |
| `t-tex-1` | 6 | `DC-UTron-Cyberic-SECTOR4b.unr`, `DC-UTron-Domination.unr`, `DM-UTron-MesaSimulation-BETA3.unr`, `JL-UTron-JaiLai-BETA1.unr`, `UTron-DiskArena.unr`, `UTron-JL-UTron-JaiLai-Beta1.3.unr` | `[UNVERIFIED]` External texture pack; check origin/license. |
| `t-tex-2` | 1 | `DC-UTron-Cyberic-SECTOR4b.unr` | `[UNVERIFIED]` External texture pack. |
| `t-tex-3` | 1 | `DC-UTron-Cyberic-SECTOR4b.unr` | `[UNVERIFIED]` External texture pack. |
| `a3text` | 2 | `DM-UTron-Citytest2.unr`, `DM-UTron-Citytest3.unr` | `[UNVERIFIED]` External texture pack. |
| `cf_mansion` | 2 | `DM-UTron-Citytest2.unr`, `DM-UTron-Citytest3.unr` | `[UNVERIFIED]` External texture pack (classic UT community mansion pack). |
| `eol` | 2 | `DM-UTron-Citytest2.unr`, `DM-UTron-Citytest3.unr` | `[UNVERIFIED]` External texture pack. |
| `JWSky` | 5 | `DM-Tron1-Alpha.unr`, `DM-Tron1-Beta3.unr`, `DM-UTron1-Beta1.unr`, `DM-UTron1-Beta2.unr`, `DM-UTron1-Beta4.unr` | `[UNVERIFIED]` Community skybox texture pack. |
| `Phantom` | 1 | `Cycle-Map2.unr` | `[UNVERIFIED]` External package import. |
| `Scripted` | 1 | `DM-Discs_Of_Tron.unr` | `[UNVERIFIED]` External package import (check against stock `UnrealShare` / community script pack). |

### IP & Positioning Alignment (`LIC-01`)
- *TRON* and associated marks are registered trademarks of The Walt Disney Company; *Unreal Tournament* is a registered trademark of Epic Games, Inc.
- `README.md` establishes strict **non-commercial, open-source fan tribute and historical preservation** status with zero revenue or donations. Any residual phrasing in status/planning documents implying "commercial-grade" distribution refers strictly to engineering stability and must not contradict the non-commercial legal notice.

---

## 3. Package-Name Collisions (`REG-02`)

Unreal Engine 1 resolves package imports **by base stem in `[Core.System] Paths=` order, regardless of file extension**. Because `Paths=../System/*.u` precedes `Paths=../Textures/*.utx` and `Paths=../Sounds/*.uax` in `UTronProject.ini`, two stem collisions exist in the current tree:

### 3.1 `UTron` (`System/UTron.u` vs `Textures/UTron.utx`)
21 maps directly import package stem `UTron`:
- `Cycle-Map-Beta3.unr`, `Cycle-Map2.unr`, `Cycle-MapBeta2.unr`, `DM-Tron1-Beta3.unr`, `DM-UTron-3DiskArena-Beta1.unr`, `DM-UTron-glowfloor.unr`, `DM-UTron-MesaSimulation-Beta2.unr`, `DM-UTron-Sarks Arena-Beta2.unr`, `DM-UTron1-Beta4.unr`, `DM-UTron2-Beta2.unr`, `DM-UTron4-BETA2.unr`, `DM-UTron5-Beta2.unr`, `UTron-AST-UTron-Beta-CommandCenter.unr`, `UTron-BootSector-1.unr`, `UTron-DDA-Disctutor.unr`, `UTron-DDA-Drivable test.unr`, `UTron-DiskArena.unr`, `UTron-LC-LightCycleGrid.unr`, `UTron1-Beta7.unr`, `UTronIntro.unr`, `UTronIntro2.unr`.

### 3.2 `Tron` (`Textures/tron.utx` vs `Sounds/Tron.uax`)
13 maps directly import `Tron` or `TRON`:
- **As `Tron` (6):** `UTron-DC-UTRON-BattleArena-BETA-1.2.unr`, `UTron-DDA-Disc_of_UTron_Alpha1.unr`, `UTron-DDA-UTron-MesaSimulation-BETA(WORKING).unr`, `UTron-DDA-UTron-MesaSimulation-BETA(WORKING2).unr`, `UTron-DDA-UTron-MesaSimulation-BETA.unr`, `UTronIntro2.unr`.
- **As `TRON` (7):** `DC-UTron-Cyberic-SECTOR4b.unr`, `DDA-UTron-Test1.2-Alpha.unr`, `DM-BattleArena.unr`, `DM-UTron-Citytest3.unr`, `DOM-UTron-BattleArena.unr`, `UTron-DC-UTron-BattleArena31.unr`, `UTron-DC-UTron-Tri-ArenaBETA.unr`.

### 3.3 Why Blind Renaming Breaks Maps & Safe Migration Path
Do **not** simply rename `Textures/UTron.utx` or `Sounds/Tron.uax` on disk: every `.unr` import table binds object paths by exact package stem (`UTron.<Group>.<Texture>` or `Tron.<Sound>`). Renaming the file without migrating maps causes `Failed to load` crashes.

**Safe UnrealEd Migration Procedure (per colliding map):**
1. Stage the map in an isolated workspace using `python tools/curate_maps.py stage`.
2. Export or copy the colliding textures/sounds into uniquely named target packages (e.g., `Textures/UTronTex.utx` and `Sounds/TronSnd.uax`).
3. Open the staged map in UnrealEd 2.x (OldUnreal 469e/469f), use *Search for Actors / Replace Textures* (and Sound references) to repoint imports from `UTron.utx`/`Tron.uax` to `UTronTex.utx`/`TronSnd.uax`, rebuild geometry/lighting, and save as a new revision.
4. Confirm with `curate_maps.py inventory` that `multiple_package_candidates` drops to 0 before removing the legacy colliding package.

> **Engine Root Precedence Note:** When `G:\UnrealTournament` also has older copies of UTron `.utx`/`.uax`/`.u` packages installed, 72 of 76 maps show multiple candidates across the repo and engine root. Always test against a clean stock UT99 469e install or use `tools/Test-FullBuild.ps1` / `tools/Test-ServerSmoke.ps1` which strip prebuilt UTron `.u` files in an isolated workspace.

---

## 4. `UTron Archive/` Preservation, Backup & Read-Only Export Workflow

`UTron Archive/` (~3.5 GB, 8,838 files) contains the sole digitized CD backup library of historical 1999–2002 development snapshots and is git-ignored.

### Mandatory Handling Rules
1. **Strictly Read-Only:** Never edit, move, rename, or delete files inside `UTron Archive/`.
2. **Off-Machine Backup:** Maintain at least two independent copies outside this working tree (e.g., external SSD/NAS + immutable cold archive) verified by SHA-256 manifest.
3. **Organized Development View (`AssetLibrary/`):** Use the non-destructive Python pipeline to index, deduplicate, and export assets into the git-ignored `AssetLibrary/` directory:
   - `python tools/catalog_resources.py refresh` — updates the local SQLite catalogue (`.mcp/.cache/utron-catalog/catalog.sqlite3`).
   - `python tools/organize_archive.py` — copies (by SHA-256 deduplication) all **5,776 distinct archive files** (2,353 textures, 573 sounds, 1,597 scripts, 137 models, 134 maps, 159 packages, 336 containers, etc.) into `AssetLibrary/Archive/<Category>/<ext>/` with `index.json` and `index.csv`.
   - `python tools/export_assets.py` — exports textures, audio, scripts, and vertex meshes (`extract_vertex_mesh.py`) from compiled UE1 packages into `AssetLibrary/Exported/`.
   - `python tools/restore_build_assets.py --apply` — restores missing `#exec` inputs into `UTron/` and `UTronMenu/` with provenance JSON (`asset-restoration.json`).
