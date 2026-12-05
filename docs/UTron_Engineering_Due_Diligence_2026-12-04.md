# UTron Project: Engineering Due-Diligence Report

**Audit date:** 2026-12-04. Read-only audit of repo HEAD `1947756`. Findings describe that commit; see section 9 for what has been fixed since.

## 1. Executive verdict and architecture

**Verdict: not ready to release. It is a credible preservation project, but its build can't be reproduced and the docs overstate what is verified.** The gameplay code shows real engineering effort. The problem is that the compiled binaries, the source, the INI/INT registrations and the docs no longer match each other.

**Stack:**
- Legacy game modding in **UnrealScript (UE1, package version 69, OldUnreal UT99 469e)**: 5 packages, 399 `.uc` files.
- A secondary **UT2004 (UE2.5)** port: 38 `.uc` files.
- **Python 3.14/3.15 tooling**: package parsers, a SQLite catalogue, an MCP stdio adapter, and an AIML chat server on localhost.
- **PowerShell/batch** harnesses for building, testing and launching.
- No ML, Transformer or GPU code. The "AIML / Neural server" is a keyword lookup table.

**Entry points and trust boundaries:**
- **Client → server (UE1 replication):** RPCs `ServerMoveInfo`, `ServerDismountCycle`, `ServerMountCycle`, and the overridden `ServerMove`.
- **Map files → engine:** `.unr` files are untrusted when downloaded through `AllowDownloads=True`.
- **INI/INT → registration:** these decide which classes the engine loads.
- **Localhost sockets:** ports 8088 (HTTP) and 8089 (TCP).
- **Tooling → a live engine install** at `G:\UnrealTournament`.

**State ownership:**
- The server owns walls, disc flight and inventory.
- The client owns the cycle speed modifiers. See CRIT-04: this is a defect.

**Main strengths:**
- The curation and catalogue tools are well built: they check offsets and cycles, refuse to overwrite, and pin hashes.
- The newer cycle mount/dismount code checks every failure path.
- The test harnesses scope their own claims honestly (`release_ready=false`).

**Biggest risks:**
1. **REPRO-01:** The shipped `UTron.u` doesn't contain the current source, and the source can't be rebuilt from the repo.
2. **REG-01/02:** Game types are registered against classes that don't exist, and package names collide.
3. **DOC-01:** Docs claim a clean rebuild and 129/129 tests passing; neither is true.

**Coverage:**

| Area | Depth |
|---|---|
| All 13 Python tools, 3 PS1 scripts, 12 batch files, both release manifests, `UTronProject.ini`, all `.int` files | Exhaustive |
| `CyclePawn`, `Wall`, `LightCycleGame`, `CycleBaton`, `Discflying` (full), `DeadlyDisc` lines 1–800 | Exhaustive |
| `LightCycleHUD` | 800 of 866 lines |
| Whole-corpus pattern scans of all 399 + 38 `.uc` files (sinks, replication, `#exec` assets, class registrations) | Automated, exhaustive |
| All 76 maps (package/import inspection, with and without the engine root) | Exhaustive |
| Binary vs source class comparison for all 5 UE1 packages | Exhaustive |
| Other ~270 UTron classes, UTronMenu UI, UTron2004 logic, UTronRecovery logic | Sampled through scans only |
| The 3.5 GB `UTron Archive`, gameplay at runtime, UCC compilation | Not audited: no runtime launch was performed (read-only rule) |

## 2. Critical and security threat ledger

| ID | Type | Attack or failure path | Blast radius | Exploitability | Immediate fix |
|---|---|---|---|---|---|
| REPRO-01 | KNOWN · CONFIRMED | `System/UTron.u` (commit 10-31) has no `CycleBaton`, `TryMountCycle`, `ServerDismountCycle` or `EnsureCycleInventory`. Those landed in source on 11-12. 171 `#exec` asset files can't be found anywhere, even in the archive. | Every documented cycle/baton feature is missing from what ships, and nobody can rebuild it. | Certain | Freeze the binaries as legacy, recover the assets, run a scripted UCC build in CI. |
| SEC-01 | KNOWN · CONFIRMED | `UTronProject.ini:1114-1115` contains `AdminUsername=admin` / `AdminPassword=admin`. `UWeb.WebServer` is in `ServerActors`; it is only off because `bEnabled=False`. | Full remote server admin if anyone flips the flag. | Low today, critical once enabled | Blank the credentials; force them to be set before WebAdmin can start. |
| SEC-02 | KNOWN · CONFIRMED (string) / SUSPECTED (effect) | `GamePassword="mrredwood"` is hard-coded in the defaultproperties of `LightCycleGame.uc:218`, `TankGame.uc:194`, `UTronDDA.uc:461`, `UtronArcadeGame.uc:1069`, and compiled into `UTron.u`. | Leaked credential. Any INI missing the globalconfig override would silently password-lock public servers. | Medium | Remove it from defaultproperties. |
| SEC-03 | KNOWN · CONFIRMED | AIML server (`utron_aiml_server.py`): `int(Content-Length)` is unbounded, so a negative or huge value means read-to-EOF or memory exhaustion. Single-threaded `HTTPServer`. The TCP loop has no per-client timeout, and any exception breaks the accept loop for good (line 218). `Access-Control-Allow-Origin: *` lets any web page drive it. | Local denial of service. Any browser tab can reach the bridge. | Local only | Cap the body (e.g. 4 KB), use `ThreadingHTTPServer`, add socket timeouts, `continue` on exceptions, drop the wildcard CORS header. |
| SEC-04 | KNOWN · CONFIRMED | `tools/update_console.py` and `update_player.py` run their file rewrites at module level: importing them modifies `G:/UnrealTournament/...` and the repo source. | Silent corruption of the live install or source. | Accidental | Add a `__main__` guard and a dry-run mode, or delete them. |
| SEC-05 | KNOWN · CONFIRMED | Supply chain: `.mcp/.cache` holds about 290 MB of vendored wheels. `requirements-catalog-mcp.txt` is unpinned (`mcp>=1.0,<2`) with no hashes. The vendored `pydantic_core` doesn't match the running Python ABI (see VER-02). | Unverifiable dependencies; the MCP adapter is broken. | Not applicable | Use a lockfile with hashes and rebuild per interpreter. |
| SEC-06 | EMERGENT · SUSPECTED | Engine behaviour, verified by me: `UTronIOPort` (UT2004) calls `ClientTravel` with a URL supplied by the mapper. Combined with `AllowDownloads=True`, a hostile downloaded map could redirect clients to any server. | Client redirection or phishing server. | Low | Allow-list destinations or ask the user to confirm. |
| SEC-07 | EMERGENT · SUSPECTED | `CyclePawn.ServerMoveInfo` is a reliable client→server RPC that logs 8 lines per call (`CyclePawn.uc:973`). A modded client can flood the server log. | Disk/log denial of service on the server. | Needs a modded client | Remove it from replication or rate-limit it. |
| SEC-08 | EMERGENT · SUSPECTED | `ServerMove` accepts whatever `DodgeMove` the client sends, and `Dodge` sets an absolute yaw. A crafted client can do an instant 180° reversal, which the game rules forbid. | Gameplay integrity | Needs a modded client | Reject a reversal relative to the current heading on the server. |
| SEC-09 | KNOWN · CONFIRMED | Agent-governance files (`AGENTIC_PRIME_DIRECTIVE.md`, `AGENTIC_SACRED_COVENANT.md`, `Permanent_Active_Directives.txt`) are committed and addressed to AI agents. | Indirect prompt-injection surface for any agent tooling run against the repo. I treated them as data and did not follow them. | Not applicable | Keep them out of tool-indexed paths, or clearly label them as non-normative. |
| LIC-01 | KNOWN · SUSPECTED | Maps import third-party packages (`Q3Demon1Beta`, `dean-pk2/5`, `t-tex-*`, `cf_mansion`, `a3text`, `JWSky`). TRON is a Disney trademark. `UTron_STATUS.md:102` says "commercial-grade", which sits awkwardly next to README's "non-commercial". | Takedown or licence risk. | Not applicable | Build an asset provenance ledger per imported package. |

No real secrets turned up in tracked files. `.mcp/` and `ScreenCapture/` are git-ignored. I didn't print any credential values beyond the default and placeholder strings above.

## 3. Full risk matrix

| ID | Severity | Confidence | Blast radius | Effort to fix |
|---|---|---|---|---|
| REPRO-01 | Critical | Confirmed | Whole product | High |
| REG-01 | High | Confirmed | Menus and game types | Low |
| REG-02 | High | Confirmed collision / suspected impact | Map loading | Medium |
| REL-01 | High | Confirmed | Release package | Low |
| CFG-01 | High | Confirmed | Default and menu maps | Low |
| DOC-01 | High | Confirmed | Trust and decisions | Low |
| TEST-01 | High | Confirmed | CI signal | Low |
| SEC-01 | High (latent) | Confirmed | Server | Low |
| CRIT-01 | Medium | Confirmed | Bot AI | Low |
| CRIT-02 | Medium | Confirmed | Disc netplay | Low |
| CRIT-03 | Medium | Suspected | Performance, bandwidth | Medium |
| CRIT-04 | Medium | Suspected | Cycle netplay | Medium |
| CRIT-05 | Medium | Confirmed | HUD in listen/netplay | Low |
| SEC-02 | Medium | Confirmed | Servers | Low |
| SEC-03 | Medium | Confirmed | Local bridge | Low |
| SEC-04 | Medium | Confirmed | Install and source | Low |
| VER-02 | Medium | Confirmed | Tooling | Low |
| CRIT-06 | Low | Confirmed | Cycle spawn heading | Low |
| CRIT-07 | Low | Confirmed | Logs | Low |
| CRIT-08 | Low | Confirmed | Disc bounce | Low |
| MAP-01 | Low | Confirmed | 1 map | Low |
| SEC-05 | Low | Confirmed | Tooling | Low |
| SEC-06 | Low | Suspected | Clients | Low |
| SEC-07 | Low | Suspected | Server | Low |
| SEC-08 | Low | Suspected | Gameplay | Low |
| SEC-09 | Low | Confirmed | Agent tooling | Low |
| LIC-01 | Medium | Suspected | Legal | Medium |

## 4. Deep findings by layer

### 4.1 Correctness and invariants (UnrealScript)

- **CRIT-01, bot disc AI is dead code (CONFIRMED by trace).** In `DeadlyDisc.RateSelf`:
  - `P.Weapon` is dereferenced before `P` is checked (line 165).
  - `if ((P != None) || ...)` is always true.
  - `EnemyDir/EnemyDist` is computed while both are still zero (line 180), so the division by zero produces NaN.
  - `return Rating;` at line 188 returns the uninitialised value 0.0, and everything after it is unreachable.
  - The missing braces around the `if` blocks mean `CheckTarget()` runs unconditionally.

  **Effect:** bots rate the disc at 0. **Fix:** rewrite it as a guarded decision tree and return `AIRating` plus the adjustments.

- **CRIT-02, disc Accessed None and an operator-precedence bug (CONFIRMED by trace).** In `Discflying.Tick:242`:
  - The condition `pawn(owner)!=none && pawn(owner).isinstate('Dying') || pawn(owner).isinstate('GameEnded')` dereferences a None owner when the owner is gone.
  - Line 246 dereferences `instigator.Location` with no None check.
  - Line 249 dereferences `leader` with no check.

  **Fix:** parenthesise the condition and guard every reference.

- **CRIT-03, trail actors grow without bound (SUSPECTED, needs a runtime test).**
  - `DropWall` spawns one replicated `Wall` actor per 128 uu. With `trailtime=0`, walls are only removed when the rider crashes or dies. At 600–1000 uu/s that is roughly 5–8 actors per second per rider.
  - Every tick, `CheckObstaclesAhead` runs a world trace, `TraceActors` and `VisibleCollidingActors`.
  - `DestroyWalls` scans `AllActors(class'Wall')`, which is O(W).

  **Effect:** a long survival round degrades the actor channel, bandwidth and CPU. **Fix:** cap the segment count per rider, merge collinear segments into one stretched wall, and keep a per-rider linked list instead of `AllActors`.

- **CRIT-04, cycle speed state lives only on the client (SUSPECTED).**
  - `TrailBike.PlayerMove` sets `GroundSpeed`/`Velocity`, including the turbo and air-brake double-tap. On a remote client that code runs client-side only.
  - `exec CycleTurbo/CycleBrake/ToggleCycleWall` aren't replicated, so the server's `GroundSpeed` and `bDroppingTrail` never change.

  **Effect in netplay:** constant `ClientAdjustPosition` rubber-banding, and the trail toggle does nothing online (though it works as a cheat offline). **Fix:** carry turbo/brake/toggle in a server RPC and let the server own `GroundSpeed`.

- **CRIT-05, the HUD can bind to the wrong player (CONFIRMED by trace).**
  - `LightCycleHUD.PostBeginPlay/Tick` does `ForEach AllActors(class'PlayerPawn', P) PlayerOwner = P;`, which takes the *last* PlayerPawn found and shadows the HUD's proper owner.
  - On a listen server, the host's HUD can show another player's telemetry.

  **Fix:** use `PlayerOwner = PlayerPawn(Owner)`.

- **CRIT-06, spawn heading is reset (CONFIRMED by trace).** In `TrailBike.BeginState`, the loop `while (Rotation.Yaw<0)` adds 65536 to a *zero-initialised* local `NewRotation`, so any negative yaw becomes East. Separately, `SnapRotation` masks yaw and then overwrites the masked value (dead code), and it truncates instead of rounding. **Fix:** compute `((Yaw & 65535) + 8192) / 16384 * 16384`.

- **CRIT-07, debug logging left on (CONFIRMED).**
  - `Discflying` ships with `bDebug=True`.
  - `DeadlyDisc.Timer:648` logs every lock tick with no guard.
  - `FreeBike.UpdateRotation:1238` logs every frame.

  **Effect:** log growth, which is worse on dedicated servers.

- **CRIT-08, deterministic "random" bounce (CONFIRMED).** In `Discflying.HitWall:529/533`, `Rand(1)` always returns 0, so the perpendicular-bounce jitter always goes the same way.

- **Light Cycle collision model.** UE1 only has cylinder collision. A 128 uu panel with a 64 uu radius is solid 64 uu sideways, and `SizeLeadWall` centres the lead cylinder at `from` while giving it radius distance/2, so it overhangs behind the wall. The traces in `CheckObstaclesAhead` make up for this. More in NOV-02.

- **Numeric checks (spot-checked):**
  - Rotator arithmetic uses the 16-bit unit circle correctly.
  - `ServerMove` keeps UT's `TimeMargin` speed-hack guard.
  - No integer overflow risks found in the code paths I traced.
  - Bug: `ViewRotation.Yaw` is never masked in `UpdateRotation` and drifts without limit. The value is masked wherever it's consumed, so the effect is harmless but sloppy.

### 4.2 Tooling (Python and PowerShell)

- **TEST-01, false-green tests (CONFIRMED).** `test_aiml_server.py` catches every exception and returns `False`. Pytest ignores return values, so all 3 tests reported **PASSED** while nothing was listening on ports 8088/8089 (I checked with `Get-NetTCPConnection`). They also never assert the persona. **Fix:** let the assertions raise, start the server in a fixture, and assert the persona mapping.
- **VER-02, interpreter drift (CONFIRMED).** `python --version` reports 3.15.2, pytest ran under 3.14.7, and `__pycache__` holds cpython-315 files. `test_real_stdio_protocol` fails with `ImportError: cannot import name 'ArgsKwargs' from 'pydantic_core._pydantic_core'`: the vendored native wheel doesn't match the ABI.
- **Python parsers.** `curate_maps.PackageReader` and `catalog_resources.package_symbols` are solid. They bound the compact-index width and signed range, check table counts against file length, guard against outer-chain cycles, cap name length at 1024, and validate UTF-16 termination. `catalog_resources` refuses to follow symlinks or reparse points, checks for TOCTOU changes before and after hashing, excludes credential-like files, and parameterises SQL, including FTS5 escaping.
- **Small tooling gaps:**
  - `generate_ut2004_maps.py` writes directly into `G:\UnrealTournament2004\Maps`.
  - The AIML server picks quotes with `hash(msg)`, which varies per process because of PYTHONHASHSEED, so replies aren't deterministic.
  - Keyword routing matches substrings ("IS" matches "THIS", "BIT" matches "ORBIT").
  - `Test-DiscRecovery.ps1:39` copies `SystemLocalized` without checking it exists, unlike the cycle script.
- **PowerShell harnesses** (`Test-CycleLifecycle`, `Test-DiscRecovery`, `Install-DiscRecovery`): well designed. They isolate the workspace outside the project and engine trees, refuse to overwrite, verify SHA-256 hashes in both directions, back up before replacing, bind to `MULTIHOME=127.0.0.1`, and strip master-server uplinks.

### 4.3 Architecture, build and release

- **REG-01, registrations point at missing classes (CONFIRMED).**
  - `UTron.int`, `UTronProject.int` and `UTronProject.ini` register `UTron.UTronTeamGame` (the "Deadly Disc Arena" game type and the Botmatch default). No such class exists in source or in the `UTron.u` exports.
  - `EMP` is declared with `MetaClass=Botpack.UTronTournamentWeapon`, which doesn't exist.
  - `UTron.CycleBaton` and `UTron.UTronDevInventory` are registered but missing from the binary.
  - Browser filters reference `UTronTeamGamePlus`.
- **REG-02, package-name collisions (CONFIRMED collision, SUSPECTED impact).** UE1 resolves a package by base name in `Paths=` order, whatever the file extension.
  - `System/UTron.u` and `Textures/UTron.utx` are both "UTron". `Textures/tron.utx` and `Sounds/Tron.uax` are both "Tron".
  - Maps import both names (21 and 13 maps), so loads can resolve to the wrong package.
  - With `G:\UnrealTournament` added, 72 of 76 maps also have duplicate candidates across the two trees.
- **REL-01, release packaging (CONFIRMED).**
  - `Build_Release.ps1` copies `UTron*.u`. It leaves out every `.int` file, so no game types show up in menus. It also leaves out `drivable.u` and `Utrdev.u`, which some maps import, and the INI.
  - The UMOD manifest lists 4 packages (no `UTronRecovery`) and claims "130+ maps"; there are 76.
  - The manifest requires UT version 436, but the INI needs 469 (`D3D11Drv`, `FirstRun=469`).
  - `Build_UTron2004.bat` deletes the old outputs before running `UCC make`, so a failed build leaves nothing behind.
- **CFG-01, configured maps are missing (CONFIRMED).**
  - `[URL] Map=UTronIndex.unr` is missing.
  - The menu defaults `DOT-3DiskArena-Beta2`, `DDA-Domain-BETA2`, `DOT-1_TestBox_1on1` and `DM-UTron-IO-Center2-Beta1` are missing from both `Maps/` and `Archive/`.
  - The INI also has duplicate keys, e.g. `[UTron.UTronDDA]` `FragLimit`/`GoalTeamScore` defined twice with conflicting values, which leaves the effective config ambiguous.
  - `UTronProject.ini` is a committed runtime file (`RunCount=493`, high-score tables, a GeForce4 device ID).
- **MAP-01 (CONFIRMED).** `DM-Tron1-Beta3.unr` imports `UTron.TronHealth`, which exists in neither source nor binary.
- **Observability.** Both the Python and UnrealScript code mostly fail through `log()` and keep going. The tools do report errors properly (non-zero exit, error lists).

### 4.4 Single points of failure

- The 3.5 GB git-ignored `UTron Archive` is the only source for 268 of the missing build assets. No manifest or backup policy for it is in the repo.
- Everything assumes a fixed `G:\UnrealTournament` path.

## 5. Doc and artifact drift ledger

| ID | Claim (where) | What I actually found |
|---|---|---|
| DOC-01a | "Full clean rebuild of UTron.u … 0 errors, 0 warnings" (`UTron_STATUS.md:20`, baseline 2026-11-12) | `UTron.u` was last committed 10-31 and lacks the 11-12 classes. The repo can't rebuild it (REPRO-01). |
| DOC-01b | "129/129 tests passing" (`UTron_Due_Diligence_Audit.md:25,107`) | 60 tests collected: 58 passed, 1 failed, 1 skipped, and 3 of the passes are false greens. |
| DOC-01c | "production stability", "100% Operational", "382 .uc, 100% parsed & syntax-clean" | There are 437 `.uc` files; 1 class is unresolved and the registrations are broken. |
| DOC-01d | "130+ maps" (installer manifest) | 76 maps (55 were archived at HEAD). |
| DOC-01e | `Requires UnrealTournament 436` | The INI requires 469e. |
| DOC-01f | "Robin Bussell's living grid cellular automata" | `lifetile`/`LifeTileClock` exist, but I didn't verify they work at runtime. |
| DOC-01g | "non-commercial" (README) vs "commercial-grade" (`STATUS:102`) | Contradictory positioning (LIC-01). |
| DOC-01h | The AIML server presented as "Neural" | Keyword lookup table, no ML. |
| DOC-01i | Duplicate docs at the root and in `docs/` (`README`, `CHANGELOG`, `Developer_Guide` …) | Sizes differ (e.g. `UTron_CHANGELOG.md` is 7189 bytes vs 14897), so the copies have already diverged. |
| DOC-01j | README:14-22 warns the UMOD manifest is unverified and not to publish it | Accurate. This is the most trustworthy status statement in the repo. |

## 6. Novelty, specialised and unknowns register

| ID | Class | Element | First-principles assessment | Intent vs risk |
|---|---|---|---|---|
| NOV-01 | Rare stack | UE1 package format v61–69, compact indices, the `.3d` `_a`/`_d` vertex-mesh format | Matches the published UE1 package and Unreal 3D vertex mesh layouts as documented by community reverse-engineering (UT Package Tool / UE Viewer lineage); I didn't re-check those sources on the web this session. The parsers' bounds are correct. `restore_vertex_slots.py` assumes 48-byte header + 16-byte triangles with the material slot at byte 14, consistent with the UE1 `_d.3d` layout. | Intentional, sound |
| NOV-02 | Bespoke algorithm | Grid-snapped 90° Light Cycle physics: modular 128 uu wall segments plus a growing lead segment, layered collision (world trace + `TraceActors` + proximity + Bump/Touch) | A reasonable workaround for UE1's cylinder-only collision. Weak points: unbounded segments (CRIT-03), the lead-cylinder offset, a client-authoritative speed (CRIT-04). | Intentional but fragile |
| NOV-03 | Bespoke algorithm | Identity Disc flight (Robin Bussell): lock levels raise `maxdv`, mouse-steered "swoop", hostile slap-back, clone fan-out (Mux), timed return | Coherent state machine (Flying → Returning → Dud). Defects: CRIT-02, CRIT-08, and the `ServerLocation` snap replication causes visible jitter. | Intentional; has provable defects |
| NOV-04 | Experimental architecture | `GP*` classes (21 `GPnode` subclasses, `GPMaster`, `GPCyclebot`): genetic-programming expression trees for cycle bots | Rare in UT mods. Not deep-audited. | [UNVERIFIED / QUESTION FOR AUTHOR] Is GP evolution done offline, or live in-engine? What is the fitness function, and how are evolved trees saved? |
| NOV-05 | Bespoke algorithm | Cellular-automaton floor (`lifetile`, `diffuser`, `exploder`, `randomiser`, `sync_clock`, `votetile`) | Event-driven tiles on a clock. Not runtime-verified. | [QUESTION] What are the update rules (Conway B3/S23 or custom)? Is the update synchronous? What does it cost on a large grid? |
| NOV-06 | Custom protocol | AIML bridge: HTTP JSON over 8088 plus raw TCP over 8089 between UT `TcpLink` and Python | No framing beyond a single 1024-byte `recv`; no auth or versioning. | Prototype (SEC-03) |
| NOV-07 | Opaque/unknown | `REDScripts.u` (1999), `Utrdev.u` (2001), `drivable.u` (2001): prebuilt third-party binaries with no source | Maps import `Drivable`/`UTrdev`. | [QUESTION] Where did these come from, and under what licence? Can they be redistributed? |
| NOV-08 | Opaque/unknown | `Q3Demon1Beta`, `dean-pk*`, `t-tex-*` texture packages | Possibly ripped assets. | [QUESTION] Provenance and permission? |
| NOV-09 | Custom tooling | Hash-pinned, outside-tree validation harnesses that boot a headless UCC server and parse `[CYCLE TEST]` markers | Good pattern. The evidence is only as good as the marker strings that the fixtures themselves print. | Intentional, sound |

Further questions for the author:
1. Which 469 sub-version is canonical: 469d or 469e?
2. Should `UTronTeamGame` be restored, or should its registrations be removed?
3. Is `UTron Archive` backed up anywhere?
4. Why is `UTron.utx` named the same as the `UTron` code package?

## 7. Verification log

| Check | Command | Result |
|---|---|---|
| Unit tests | `pytest -v tools/` | **58 passed, 1 failed** (`test_real_stdio_protocol`: pydantic_core ABI `ImportError`), 1 skipped, 3 warnings (`PytestReturnNotNoneWarning`), 53 subtests passed. Interpreter: Python 3.14.7. |
| AIML false green | `Get-NetTCPConnection -LocalPort 8088,8089` | No listener, yet the 3 AIML tests passed (TEST-01). |
| Map inventory | `curate_maps.inventory(.)` | 76 maps; 0 inspection errors; 0 duplicates; 76 missing stock packages without the engine root, 0 with `G:\UnrealTournament`; 1 map with a class missing from source (`UTron.TronHealth`); 72 with duplicate package candidates. |
| UT2004 T3D files | `check_t3d` on 3 files | All `ok` (delimiter and class-name checks only). |
| Binary vs source | `package_symbols` per `.u` | UTron: 273 binary classes vs 275 source (missing from binary: `cyclebaton`, `utrondevinventory`). Media, Menu, Browser and Recovery match 1:1. |
| String probes | Searched `UTron.u` | `ServerDismountCycle`/`TryMountCycle`/`CycleBaton`: absent. `CycleTurbo`/`DrawCycleTelemetry`: present. `mrredwood`: present. |
| Rebuildability | `#exec FILE=` resolution | UTron 132 missing, UTronMenu 299, UTronMedia 8. 268 recoverable by name from the archive; 171 not recoverable. |
| UT2004 build | Timestamp and string probes | No sources newer than `UTron2004.u`. The `.ucl` lacks `AIMLBridge`/`ArcadeMenu` entries, although `UTron2004.u` contains those classes (cosmetic drift). |
| Secret scan | `git grep` for password/secret/token assignments | Only the defaults listed in SEC-01/02. |
| Engine run, UCC compile, netplay | Not performed | Would write into the engine or workspace and launch processes. The harnesses exist for when you approve that. |

**External sources.** I didn't use web lookups in this session. These rely on established UE1/UT99 engine behaviour and are labelled SUSPECTED where they matter:
- Package-by-name resolution
- `globalconfig` overriding defaults
- `exec` functions running client-side
- Cylinder-only collision

These should be checked against the OldUnreal 469 changelog and the UnrealWiki before acting on REG-02, SEC-02 and CRIT-04.

## 8. Prioritized roadmap

**Immediate blockers**
1. REPRO-01: inventory and restore the 439 missing `#exec` assets (268 from the archive, 171 to recreate). Add a scripted, isolated UCC build that fails on any warning, and commit binaries only from that build.
2. REG-01, MAP-01, CFG-01: remove or implement `UTronTeamGame`, fix the `EMP` MetaClass, point every default map at files that exist, and de-duplicate the INI keys. Ship a clean template INI and git-ignore the runtime INI.
3. TEST-01, VER-02: make the tests raise on failure, pin one interpreter, rebuild the MCP dependencies with a hashed lockfile, and put the test suite in CI.
4. DOC-01: replace every unverified claim with the evidence from section 7.

**Security hardening**
1. SEC-01/02: strip `admin/admin` and `mrredwood`; make the admin password mandatory.
2. SEC-03: bound the AIML server and add timeouts, or keep it dev-only.
3. SEC-04: add `__main__` guards and dry-run modes, or delete the one-off patch scripts.
4. SEC-07/08: tighten the server-side RPCs (no logging RPC, validate turn direction).
5. SEC-06: allow-list `IOPort` destinations.
6. LIC-01, NOV-07/08: build a provenance ledger and remove assets that can't be cleared.

**Architecture upgrades**
1. REG-02: rename the colliding packages (e.g. `UTronTex.utx`, `TronSnd.uax`) and repoint the maps.
2. CRIT-03/04: move to server-owned speed state, cap and merge wall segments, keep per-rider wall lists, then run a 4-player, 20-minute netplay soak through the existing harness.
3. CRIT-01/02/05/06/07/08: the gameplay fixes listed in 4.1.
4. REL-01: generate the release package from a single manifest that covers `.int`, `.ini`, third-party `.u` files and the target version; validate it with a clean-install test on 469e.
5. Start an R&D track for NOV-04 and NOV-05 (GP bots and the cellular-automaton floor) with written specs and bench tests.

## 9. Remediation status (2026-12-04, after the audit)

Updated through full isolated UCC compilation, dedicated-server smoke testing, regression harnesses, and author decisions (canonical baseline: **OldUnreal 469e**, with **469f** noted as the optional forward-compatibility target for 64-bit / Editor 2.2+ workflows; team play retained via `UTron.UTronDDA` with 0 maps importing `UTron.UTronTeamGame`; `UTron Archive/` kept strictly read-only).

### Verified Rebuilt Binaries (`System/` & `Release/UT2004/`)
| Package | Bytes | SHA-256 | Target / Classes |
|---|---:|---|---|
| `System/UTron.u` | 22,103,826 | `7633D615F07CB6440E87D1C14DB262510930C44F0E70A5265DE1705CBA087699` | UT99 469e — 276 / 276 |
| `System/UTronMedia.u` | 22,209,696 | `752A990681E44BE70D85FD54387996EBA3B81F3059596806BE4DE79E46094B11` | UT99 469e — 20 / 20 |
| `System/UTronMenu.u` | 5,904,888 | `700FA21CE14628C79CCAFB42DB7D02B0A22A7E9199AB17ADFEE9B5C6E26ACF58` | UT99 469e — 92 / 92 |
| `System/UTronBrowser.u` | 22,111 | `0F987969EFC7D2AC4ABB0EB3F17EDA4B97FD11D96ED2EE444421B9E694FC5290` | UT99 469e — 9 / 9 |
| `System/UTronRecovery.u` | 630,497 | `2B476979C8F50DC9C86800593235C3FE258ECC78AECFD82B2CF83D24ACCC2319` | UT99 469e — 3 / 3 |
| `Release/UT2004/UTron2004.u` | 90,681 | `3965241F9502D6226C63C661077B1176F434CA3ED903D70DC0A704980BB7B8F5` | UT2004 v3374 |
| `Release/UT2004/UTron2004.ucl` | 4,968 | `2744CF7F69F9FE6A7AD59790120ABE3113E15ADE79F291D4E568504C1A897B44` | UT2004 v3374 cache |

### Verification Runs (2026-12-04)
- **Full UT99 UCC build** (`tools/Test-FullBuild.ps1` $\to$ `C:\UTronWork\build-20261204-04`): `Result: Success; errors=0; warnings=5; built 4/4` (including `DeadlyDisc.uc` unowned-pickup state guard, GP & Living Grid fixes, and 4-gametype `UTronMenu` map roster).
- **Full UT2004 Patch 3374 build** (`tools/Test-FullBuild2004.ps1` $\to$ `C:\UTronWork\build2004-03`): `Result: Success; errors=0; warnings=1; ucl_exit=0`; verified `IsAllowedDestination`, `UTronAIMLBridge`, and `UTronArcadeMenu` present in `UTron2004.u`.
- **Canonical 9-map dedicated-server smoke test** (`tools/Test-ServerSmoke.ps1` across `DOT-$TipTRONicIV`, `UTron-IO-Center2-Beta1`, `UTron-Tank-IOTower-42`, `UTron-LC-LightCycleGrid`, `DOT-gridbug`, `UTron-AST-UTron-Beta-CommandCenter`, `DDA-UTron4-BETA1`, `DC-UTron-Cyberic-SECTOR4b`, `UTronIntro`): **9/9** `started=True`, `exited_early=False`, **`issues=0`**.
- **2-Client UT99 469e netplay soak** (`tools/Test-NetplaySoak.ps1` $\to$ `C:\UTronWork\netplay-soak-04`): **PASS** (`soak_checks=45; failures=0`), plus **2/2** sequential live `UnrealTournament.exe` loopback sessions welcomed (`Welcomed by server`), map-loaded (`LoadMap: 127.0.0.1`), and clean (`crashed=false`) against the persistent dedicated server with active bots (`?numbots=2`), respecting UT99 469e's OS-wide `UnrealIsRunning-` single-instance mutex.
- **R&D GP & Living Grid benchmarks** (`tools/Test-RDBenchmarks.ps1` $\to$ `C:\UTronWork\rd-bench-04`): `GP BENCH` **PASS** (`73/73 checks, failures=0`), `CA BENCH` **PASS** (`47/47 checks, failures=0`, period-2 Blinker + 4-gen Glider translation + `verydead` dormancy wakeup), `compile_errors=0`, `compile_warnings=0`, `0` `Accessed None`.
- **Cycle lifecycle regression** (`tools/Test-CycleLifecycle.ps1` $\to$ `C:\UTronWork\cycle-20261204-03`): **PASS** (`checks=182; cycles=20`).
- **Disc recovery regression** (`tools/Test-DiscRecovery.ps1` $\to$ `C:\UTronWork\disc-20261204-03`): **PASS** (`checks=194; failures=0; throw_return_block_cycles=20; compile_errors=0; compile_warnings=0`).
- **Python test suite** (`pytest -v tools/`): **78 passed, 1 skipped** (`test_link_does_not_index_target`), **53 subtests passed**.
- **Map, collision & asset checks**: `restore_build_assets.py` reports 0 missing `#exec` inputs; `curate_maps.inventory(.)` reports **77 maps**, **0 inspection errors**, **0 exact duplicates**, **0 maps with classes absent from source**, **0 maps with multiple package candidates** (`REG-02` closed), and 0 maps importing `UTronTeamGame`.

| ID | Status | Change |
|---|---|---|
| REPRO-01 | Fixed & rebuilt | Missing `#exec` inputs restored with provenance (`restore_build_assets.py`, `asset-restoration.json`) and `DomainSubnetPlus.uc` fixed; isolated `Test-FullBuild.ps1` + `Test-ServerSmoke.ps1` ran cleanly (0 errors) and rebuilt binaries committed to `System/`. |
| SEC-01 | Fixed (config) | `[UTServerAdmin.UTServerAdmin]` credentials blanked. WebAdmin stays disabled; `Release/README.md` says to set credentials before enabling it. The engine does not enforce this. |
| SEC-02 | Fixed & rebuilt | `GamePassword="mrredwood"` removed from `LightCycleGame`, `TankGame`, `UTronDDA`, `UtronArcadeGame` and absent from the rebuilt `System/UTron.u`. |
| SEC-03 | Fixed | AIML server: 4 KB body cap (413 on negative or oversized `Content-Length`), `ThreadingHTTPServer`, 5 s socket timeouts, TCP accept loop continues after client errors, wildcard CORS removed, whole-word routing, `crc32` quote choice. |
| SEC-04 | Fixed | `update_console.py` / `update_player.py`: `__main__` guard, explicit paths, dry run unless `--apply`, idempotence check; `update_player.py` refuses the unsafe first-brace fallback. |
| SEC-05 / VER-02 | Fixed | Added SHA-256-pinned `tools/requirements-catalog-mcp.lock` (CPython 3.15/win_amd64) and ABI-aware `cache_interpreter()` in `tools/test_catalog_mcp_server.py`. |
| SEC-06 | Fixed & rebuilt (UT99 & UT2004) | Added `IsAllowedDestination()` allow-list (`bAllowExternalTravel=False`, `AllowedHosts[16]`, local maps/tags/`127.0.0.1`/`localhost` permitted) to `UTron/Classes/UTronIOPort.uc` (compiled into `UTron.u`) and `UTron2004/Classes/UTronIOPort.uc` (compiled cleanly against UT2004 Patch 3374 into `Release/UT2004/UTron2004.u` + `.ucl`). |
| SEC-07 | Fixed & rebuilt | `ServerMoveInfo` throttled to once per second per pawn. |
| SEC-08 | Fixed & rebuilt | `TrailBike.Dodge` rejects a 180-degree reversal before touching walls or rotation. |
| TEST-01 | Fixed | `test_aiml_server.py` starts the server on ephemeral ports in a fixture, uses a no-proxy opener for localhost requests, and asserts personas, replies, CORS absence, 413s and loop survival. |
| CRIT-01 | Fixed & rebuilt | `DeadlyDisc.RateSelf` rewritten as a guarded decision tree returning `AIRating` plus adjustments; alt-fire (block) at close range. |
| CRIT-02 | Fixed & rebuilt | `Discflying.Tick`: parenthesised death check; None guards for `instigator`, `leader` and the swoop `PlayerPawn` cast. |
| CRIT-03 | Fixed & rebuilt | Added per-rider intrusive linked list (`Wall.NextRiderWall`), bounded live segment cap (`MaxTrailWalls=120` via `RegisterTrailWall`), and O($N_{\text{rider}}$) `DestroyWalls()` cleanup in `CyclePawn.uc` / `Wall.uc`. |
| CRIT-04 | Fixed & rebuilt | Server-authoritative `ServerSetCycleSpeed`, `ServerToggleCycleWall`, `TickCycleTurbo`, and `CycleTargetSpeed` added in `CyclePawn.uc`; on-demand `UTronPawns` skin loading resolves compile-time class shadowing. |
| CRIT-05 | Fixed & rebuilt | `LightCycleHUD` uses `PlayerPawn(Owner)`. |
| CRIT-06 | Fixed & rebuilt | `TrailBike.BeginState` no longer resets heading; `SnapRotation` masks then rounds to the nearest axis. |
| CRIT-07 | Fixed & rebuilt | `Discflying.bDebug=False`; lock-level log guarded by `bDebug`; per-frame `FreeBike` log commented out. |
| CRIT-08 | Fixed & rebuilt | `Rand(1)` changed to `Rand(2)`. |
| REG-01 | Fixed (registration) | Deadly Disc Arena and the Botmatch default now use `UTron.UTronDDA`; `EMP` MetaClass is `UTron.UTronTournamentWeapon`; browser filters use `UTronDDA` / stock `TeamGamePlus`. `CycleBaton` and `UTronDevInventory` are now compiled into `System/UTron.u`. |
| CFG-01 | Fixed | `[URL] Map=UTronIntro.unr`; menu defaults use `DOT-Discs_OF_UTron2002`, `DDA-UTron4-BETA1`, `UTron-IO-Center2-Beta1`. Duplicate keys removed keeping the last occurrence of each. The runtime INI is still committed. |
| MAP-01 | Fixed & rebuilt | `TronHealth.uc` restored from the archive and compiled into `System/UTron.u`; `curate_maps.inventory` reports 0 absent classes. |
| REL-01 | Fixed (packaging) | Manifest-driven `Build_Release.ps1` (fails on missing files or collisions, writes `SHA256SUMS.txt`, `-IncludeRecovery`); UMOD manifest targets 469 and lists INI, `drivable`, `Utrdev`, optional `UTronRecovery`; `Build_UTron2004.bat` restores the previous package on failure. |
| DOC-01 | Fixed | Status, due-diligence, README and changelog claims corrected and synchronized with verified evidence. |
| REG-02 | Closed (verified 0 collisions) | Proved `Textures/UTron.utx` was an unused 59-class code package and `Sounds/Tron.uax` had 0 sound imports; archived both via `git mv` to `Archive/` and verified `maps_with_multiple_package_candidates: 33 -> 0` across all 77 active maps. |
| NOV-04, NOV-05 | Fixed & bench-verified | Remediated `GPMaster`/`GPnode`/`GPTlookAhead` and `LifeTileClock`/`sync_clock`/`lifetile`/`Tile`/`diffuser` defects; passed headless `Test-RDBenchmarks.ps1` (`GP 73/73`, `CA 47/47`, 0 warnings). |
| LIC-01, NOV-07, NOV-08 | Documented / backup scripted | Updated `docs/UTron_Asset_Provenance_and_Collision_Register.md` and added read-only `tools/Backup-UTronArchive.ps1` (`-VerifyOnly` & external mirror + SHA-256 manifest); added `docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md`. |
| Remaining External Follow-ups | Operator / external only | Obtain third-party author permission or replace residual `LIC-01` external map imports before any public UMOD redistribution; run `tools/Backup-UTronArchive.ps1 -Destination <ExternalDrive>` to mirror `UTron Archive/` off-machine. |
