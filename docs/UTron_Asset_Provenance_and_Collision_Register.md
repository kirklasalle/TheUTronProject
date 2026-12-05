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

Static inspection of all 77 `.unr` files in `Maps/` (`curate_maps.inventory`) identified the following non-stock external package imports requiring provenance verification before public redistribution:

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

## 3. Package-Name Collisions (`REG-02` — CLOSED)

Unreal Engine 1 resolves package imports **by base stem in `[Core.System] Paths=` order, regardless of file extension**. Because `Paths=../System/*.u` precedes `Paths=../Textures/*.utx` and `Paths=../Sounds/*.uax` in `UTronProject.ini`, two legacy stem collisions existed:
- **`UTron` (`System/UTron.u` vs `Textures/UTron.utx`)**
- **`Tron` (`Textures/tron.utx` vs `Sounds/Tron.uax`)**

### Resolution Verified (2026-12-04)
Inspection of the UE1 export/import tables across all active maps proved that:
1. `Textures/UTron.utx` was actually a misnamed legacy 59-class UnrealScript code package (`0` texture exports/imports used by any `.unr` map; all 21 `UTron` imports resolve cleanly to classes in `System/UTron.u`).
2. `Sounds/Tron.uax` had `0` sound imports across all maps (all 13 `Tron`/`TRON` map imports bind textures in `Textures/tron.utx`).

**Action Applied:** Moved `Textures/UTron.utx` $\to$ `Archive/Textures/UTron.utx` and `Sounds/Tron.uax` $\to$ `Archive/Sounds/Tron.uax` via `git mv`.
- **`curate_maps.inventory(Path('.'))` verification:** `77` active maps (including canonical Gridbugs stage `Maps/DOT-gridbug.unr`), `0` errors, `0` absent classes, `0` exact duplicate groups, and **`maps_with_multiple_package_candidates: 33 -> 0`**.

> **Engine Root Precedence Note:** When running directly inside an unmanaged `G:\UnrealTournament` folder that still contains older copies of UTron `.utx`/`.uax`/`.u` packages alongside the repository, 72+ maps can resolve multiple candidates across both roots. Always build and soak-test against an isolated stock UT99 469e workspace (`tools/Test-FullBuild.ps1`, `tools/Test-ServerSmoke.ps1`, `tools/Test-NetplaySoak.ps1`).

---

## 4. `UTron Archive/` Preservation, Backup & Read-Only Export Workflow

`UTron Archive/` (~3.5 GB, 8,838 files) contains the sole digitized CD backup library of historical 1999–2002 development snapshots and is git-ignored.

### Mandatory Handling Rules & Backup Tooling (`tools/Backup-UTronArchive.ps1`)
1. **Strictly Read-Only:** Never edit, move, rename, or delete files inside `UTron Archive/`.
2. **Off-Machine Backup:** Use `.\tools\Backup-UTronArchive.ps1 -Destination "<ExternalDriveOrNAS>\UTronArchiveBackup"` to mirror `UTron Archive/` non-destructively (read-only source handle + SHA-256 verification manifest) to external SSD/NAS storage, and run `.\tools\Backup-UTronArchive.ps1 -VerifyOnly` locally to audit source readability and file/byte totals (`8,838` files, `~3.5 GB`) without touching external media.
3. **Organized Development View (`AssetLibrary/`):** Use the non-destructive Python pipeline to index, deduplicate, and export assets into the git-ignored `AssetLibrary/` directory:
   - `python tools/catalog_resources.py refresh` — updates the local SQLite catalogue (`.mcp/.cache/utron-catalog/catalog.sqlite3`).
   - `python tools/organize_archive.py` — copies (by SHA-256 deduplication) all **5,776 distinct archive files** (2,353 textures, 573 sounds, 1,597 scripts, 137 models, 134 maps, 159 packages, 336 containers, etc.) into `AssetLibrary/Archive/<Category>/<ext>/` with `index.json` and `index.csv`.
   - `python tools/export_assets.py` — exports textures, audio, scripts, and vertex meshes (`extract_vertex_mesh.py`) from compiled UE1 packages into `AssetLibrary/Exported/`.
   - `python tools/restore_build_assets.py --apply` — restores missing `#exec` inputs into `UTron/` and `UTronMenu/` with provenance JSON (`asset-restoration.json`).
