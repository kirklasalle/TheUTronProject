# Build, Testing & Release Engineering

All builds and tests execute inside disposable workspaces under `C:\UTronWork\*` so neither the git working tree, read-only `UTron Archive/`, nor installed `G:\UnrealTournament` / `G:\UnrealTournament2004` roots are mutated.

---

## 1. Automated Verification Matrix

| Script / Suite | Command | Latest Verified Result (2026-12-17 — `v2.0.0`) |
|---|---|---|
| **`tools/restore_build_assets.py`** | `python tools/restore_build_assets.py` | **0 missing `#exec` inputs** (including `ANIMFILE` / `MODELFILE` skeletal PSK/PSA checks) |
| **`tools/Test-FullBuild.ps1`** | `.\tools\Test-FullBuild.ps1 -Workspace C:\UTronWork\build-next -FailOnWarnings` | **Success:** `0` errors, **`0` warnings**, **5/5** UT99 `.u` packages built |
| **`tools/Test-FullBuild2004.ps1`** | `.\tools\Test-FullBuild2004.ps1 -Workspace C:\UTronWork\build2004-next` | **Success:** `0` errors, **`0` warnings**, `ucl_exit=0` (`UTron2004.u` `717,669` B + `.ucl` on Patch 3374) |
| **`tools/Test-ServerSmoke.ps1`** | `.\tools\Test-ServerSmoke.ps1 -Workspace ... -Map ... -UseProjectIni` | **11/11** canonical maps `started=True, exited_early=False, issues=0` (direct `UTronProject.ini` boot) |
| **`tools/Test-NetplaySoak.ps1`** | `.\tools\Test-NetplaySoak.ps1 -Workspace C:\UTronWork\soak-next` | **PASS:** `45/45` soak checks + **2/2** live sequential 469e clients welcomed & map-loaded (`0` load/script warnings) |
| **`tools/Test-RDBenchmarks.ps1`** | `.\tools\Test-RDBenchmarks.ps1 -Workspace C:\UTronWork\rd-next` | **PASS:** `GP BENCH` (**73/73**), `CA BENCH` (**47/47**), `0` compile errors/warnings, `0` `Accessed None` |
| **`tools/Test-DiscRecovery.ps1`** | `.\tools\Test-DiscRecovery.ps1 -Workspace C:\UTronWork\disc-next` | **PASS:** **194** checks, **20** cycles, `JaiLai attack=True catch=True`, `0` `Accessed None` |
| **`tools/Test-CycleLifecycle.ps1`** | `.\tools\Test-CycleLifecycle.ps1 -Workspace C:\UTronWork\cycle-next` | **PASS:** **182** checks, **20** mount/dismount cycles |
| **`pytest -v tools/`** | `pytest -v tools/` | **76 passed, 4 skipped, 53 subtests passed** (`0` failed) |
| **`tools/Backup-UTronArchive.ps1`** | `.\tools\Backup-UTronArchive.ps1 -VerifyOnly` | **8,838** files verified in read-only `UTron Archive/` |
| **`Release/Build_Release.ps1`** | `.\Release\Build_Release.ps1 -Version "2.0.0" -IncludeRecovery` | Manifest-verified ZIP + `REL-01` retail collision check + `SHA256SUMS.txt` (`193` files, `121.32 MB`) |

---

## 2. Verified Package SHA-256 Checksums (`v2.0.0`)

| File | Size (Bytes) | SHA-256 |
|---|---:|---|
| `System/UTron.u` | `21,759,219` | `A3932A4CE3076C7FDE02FD1B581F986286E268E3C2946BC3D2D947D9BE5F8831` |
| `System/UTronMedia.u` | `22,212,939` | `3336CAB67B290100E1F67E71C91A842072C6E87FA038620FDB589DAD2C387731` |
| `System/UTronMenu.u` | `5,586,067` | `2AFB220C4A5EF35A6CE008D699364CA8C5C1FD04A97E50D9517620633164F6BB` |
| `System/UTronBrowser.u` | `2,489` | `DF47C91992D964C753587B4A8323262EB8D7CA72D4E772387101B622150BEE81` |
| `System/UTronRecovery.u` | `630,494` | `78706F70AC116A32AF6BF4A3B9B0CB3E8D751C35B68A2D2E25D22449996FA1E5` |
| `Release/UT2004/UTron2004.u` | `717,669` | `CD52858D4615A554EC4ED9569E60CF561D66E2927A1F8CC75A4964BA70BD7D11` |
| `Release/UT2004/UTron2004.ucl` | `4,975` | `9898DADC63AAD6172676E3243F86D2D1C38E64BA2F854AED92AFBCD17EBE5524` |

---

## 3. Managed Resource Catalogue & MCP Server

Use [`tools/catalog_resources.py`](https://github.com/kirklasalle/TheUTronProject/blob/main/tools/catalog_resources.py) and `tools/catalog_mcp_server.py` to search exports, imports, hashes, and source references across the repo, `UTron Archive/`, and stock UT99 without mutating source assets (`docs/UTron_Resource_Catalogue.md`). Python dependencies for the MCP adapter are hash-pinned in `tools/requirements-catalog-mcp.lock`.
