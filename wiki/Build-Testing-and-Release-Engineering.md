# Build, Testing & Release Engineering

All builds and tests execute inside disposable workspaces under `C:\UTronWork\*` so neither the git working tree, read-only `UTron Archive/`, nor installed `G:\UnrealTournament` / `G:\UnrealTournament2004` roots are mutated.

---

## 1. Automated Verification Matrix

| Script / Suite | Command | Latest Verified Result (2026-12-04) |
|---|---|---|
| **`tools/restore_build_assets.py`** | `python tools/restore_build_assets.py` | **0 missing `#exec` inputs** (`439` inputs restored with `asset-restoration.json` provenance) |
| **`tools/Test-FullBuild.ps1`** | `.\tools\Test-FullBuild.ps1 -Workspace C:\UTronWork\build-next` | **Success:** `0` errors, `5` pre-existing warnings, **4/4** UT99 `.u` packages built |
| **`tools/Test-FullBuild2004.ps1`** | `.\tools\Test-FullBuild2004.ps1 -Workspace C:\UTronWork\build2004-next` | **Success:** `0` errors, `1` warning, `ucl_exit=0` (`UTron2004.u` + `.ucl` on Patch 3374) |
| **`tools/Test-ServerSmoke.ps1`** | `.\tools\Test-ServerSmoke.ps1 -Workspace ... -Map ...` | **9/9** canonical maps `started=True, exited_early=False, issues=0` |
| **`tools/Test-NetplaySoak.ps1`** | `.\tools\Test-NetplaySoak.ps1 -Workspace C:\UTronWork\soak-next` | **PASS:** `45/45` soak checks + **2/2** live sequential 469e clients welcomed & map-loaded (`?numbots=2`) |
| **`tools/Test-RDBenchmarks.ps1`** | `.\tools\Test-RDBenchmarks.ps1 -Workspace C:\UTronWork\rd-next` | **PASS:** `GP BENCH` (**73/73**), `CA BENCH` (**47/47**), `0` compile errors/warnings, `0` `Accessed None` |
| **`tools/Test-DiscRecovery.ps1`** | `.\tools\Test-DiscRecovery.ps1 -Workspace C:\UTronWork\disc-next` | **PASS:** **194** checks, **20** cycles, `0` compile errors/warnings |
| **`tools/Test-CycleLifecycle.ps1`** | `.\tools\Test-CycleLifecycle.ps1 -Workspace C:\UTronWork\cycle-next` | **PASS:** **182** checks, **20** mount/dismount cycles |
| **`pytest -v tools/`** | `pytest -v tools/` | **78 passed, 1 skipped**, **53 subtests passed** |
| **`tools/Backup-UTronArchive.ps1`** | `.\tools\Backup-UTronArchive.ps1 -VerifyOnly` | **8,838** files verified in read-only `UTron Archive/` |
| **`Release/Build_Release.ps1`** | `.\Release\Build_Release.ps1 -Version "1.0.0-Beta.8" -IncludeRecovery` | Manifest-verified ZIP + `SHA256SUMS.txt` (`189+` files) |

---

## 2. Verified Package SHA-256 Checksums (`v1.0.0-Beta.8`)

| File | Size (Bytes) | SHA-256 |
|---|---:|---|
| `System/UTron.u` | `22,103,826` | `7633D615F07CB6440E87D1C14DB262510930C44F0E70A5265DE1705CBA087699` |
| `System/UTronMedia.u` | `22,209,696` | `752A990681E44BE70D85FD54387996EBA3B81F3059596806BE4DE79E46094B11` |
| `System/UTronMenu.u` | `5,904,888` | `700FA21CE14628C79CCAFB42DB7D02B0A22A7E9199AB17ADFEE9B5C6E26ACF58` |
| `System/UTronBrowser.u` | `22,111` | `0F987969EFC7D2AC4ABB0EB3F17EDA4B97FD11D96ED2EE444421B9E694FC5290` |
| `System/UTronRecovery.u` | `630,497` | `2B476979C8F50DC9C86800593235C3FE258ECC78AECFD82B2CF83D24ACCC2319` |
| `Release/UT2004/UTron2004.u` | `90,681` | `3965241F9502D6226C63C661077B1176F434CA3ED903D70DC0A704980BB7B8F5` |
| `Release/UT2004/UTron2004.ucl` | `4,968` | `2744CF7F69F9FE6A7AD59790120ABE3113E15ADE79F291D4E568504C1A897B44` |

---

## 3. Managed Resource Catalogue & MCP Server

Use [`tools/catalog_resources.py`](https://github.com/kirklasalle/TheUTronProject/blob/main/tools/catalog_resources.py) and `tools/catalog_mcp_server.py` to search exports, imports, hashes, and source references across the repo, `UTron Archive/`, and stock UT99 without mutating source assets (`docs/UTron_Resource_Catalogue.md`). Python dependencies for the MCP adapter are hash-pinned in `tools/requirements-catalog-mcp.lock`.
