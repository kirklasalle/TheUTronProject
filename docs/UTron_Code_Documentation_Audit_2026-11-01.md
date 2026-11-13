# UTron code, documentation and map-curation audit

**Date:** 2026-11-01  
**UTron baseline:** `14496ff9fa3bc11435ebf7efe8ae98a96e9339c2`  
**UnrealAgentHarness baseline:** `db4b806bb1992d54ccec83330d6e0a452e42a832`  
**Disposition:** preservation-ready for controlled investigation; **not release-certified**.

This report supersedes earlier readiness percentages and blanket "all maps
playable" claims for current operational decisions. It does not erase historical
reports or certify a clean UnrealScript build. Use the
[map-curation playbook](UTron_Map_Curation_Playbook.md) for execution.

**Owner clarification and supplied beta:** See the
[beta comparison and curation queue](UTron_Beta_Reference_and_Curation_Queue.md).
The beta adds 11 distinct map hashes beyond the current library; product lanes
and newest-working selection are documented there, including ReDigitized's
quest/NPC and inter-map/inter-server I/O requirements.

## 1. Scope and evidence

**Post-audit owner report:** Deadly Disc visuals/animations/control are reported
broken in the current build and working in the supplied beta. This supersedes
historical weapon-readiness labels but is not yet a reproduced engine diagnosis.
The [follow-up restoration standard](UTron_Gameplay_Standards_and_Restoration_Plan.md)
defines the P0 response, LightCycle/baton contract and developer-loadout limits.
The source counts in this audit precede the new mutator prototype.
Follow-up native package exports and a full-source build reproduced an asset
blocker: beta DeadlyDisc has the first-person Disc mesh binding, current export
does not; the corresponding 201-frame model source is missing. The 82-frame
DeadlyDisc source cannot supply those sequences. The installed native batch
exporter cannot export LodMesh as 3d. The full-tree build additionally stops on
missing UTronIntroHUD UTNLogo11 source. See the restoration standard for evidence
and recovery gates; none of this certifies repaired runtime gameplay.
The subsequent Cycle Baton/source lifecycle passed an isolated authority-side
UT99 server fixture (181 checks / 20 cycles). This is scoped runtime evidence,
not a full-source package rebuild, two-client test or Disc/HUD/artwork approval.

The audit inventoried the tracked repository, scanned all tracked Markdown for
local link targets and duplicate document drift, scanned all UnrealScript source
for qualified project class literals, parsed active Python syntax, inspected
every top-level UT99 map's name/import tables, and traced the UTron-specific
harness profile, generators, palette, editor dispatch and validation paths.
Focused source review covered mode selection, disc pickup/inventory, cycle
spawning, Living Grid, hub/AI integration and packaging.

This is a repository-wide static audit with focused executable checks, **not
line-by-line formal verification of every method**. No UnrealEd window was
controlled, map rebuilt, game server started, source package compiled, ROM
executed, or asset modified. Ignored archive contents received a filesystem
inventory only; nested archives/disk images, private correspondence, external
MCP trees, the separate website and film projects were not deeply inspected.

The harness had pre-existing modifications to `config/engine_profiles.json` and
an untracked `.mcp/` tree. Those were left intact. Its `ut99_utron` profile declares
parent `ut99_goty`, generation `UE1`, with:

```text
Engine root: G:\UnrealTournament
Editor arguments: INI=UTronEditor.ini
Game arguments: UTronIntro.unr INI=UTronProject.ini USERINI=UTronUser.ini
```

The editor and compiler executables exist there. This establishes availability,
not runtime health or compatibility with every historical UT patch.
The config's `active_engine` was `ut99_goty`, not `ut99_utron`; it was not changed.
Explicit profile selection is therefore a precondition for a future UTron edit.

### Measured inventory

| Item | Observed | Interpretation |
| --- | ---: | --- |
| Tracked files before audit changes | 943 | Excludes ignored archives and local MCP data |
| Tracked Markdown before changes | 33 | 12 root/docs pairs, three byte-divergent pairs |
| UT99 UnrealScript files | 394 | UTron 273, Media 20, Menu 92, Browser 9 |
| UT2004 UnrealScript files | 38 | Separate UE2.5 implementation; not UT99-compatible |
| Top-level UT99 maps | 131 | 130 package version 69; one version 68 |
| Unique map SHA-256 values | 82 | 34 duplicate groups contain 49 additional copies |
| Maps with unresolved current-source class imports | 8 | Review blockers, not proof of a reproduced load failure |
| Maps missing direct package files across project + installed engine | 0 | Does not establish exported object availability or transitive closure |
| Maps with multiple locations for imported package names | 124 | Search-order review required; not 124 proven content conflicts |
| Texture / sound / music packages | 52 / 15 / 5 | File counts, not asset-quality certification |
| UTron vertex-model `.3d` files | 81 | Files, not 81 independently complete animated models |
| Ignored historical archive | 8,711 files; 3,613,521,824 bytes | Includes 317 `.unr` and 1,902 `.uc`; not extracted/recompiled |

All four primary repository `.u` files matched the installed copies by SHA-256:
UTron (18,475,682 bytes), Media (22,209,696), Menu (5,903,630), Browser (22,110).
Matching binaries **do not prove that current source reproduces those binaries**.

### Verification performed

- 28 new offline curation tests passed, exercising compact indices, legacy and Unicode
  names, invalid packages, dependency reporting, exact duplicates, class checks,
  hash-pinned staging, beta comparison, path boundaries and overwrite refusal.
- A real current map was staged and its overwrite refused in a temporary
  workspace; a real generated disc T3D passed the limited source check while
  explicitly warning about `IdentityDisc`. The beta's first disc pilot was
  staged separately as an unverified working copy, without changing the reference.
- Seven existing harness generator tests passed, using temporary output folders:
  disc arena, MCP core, tank maze, Sark carrier, Living Grid, Living Grid arena,
  and hub city. These assert generated text/content, not playable geometry.
- Python AST parsing passed for 38 active UTron/harness files in the initial
  scan. This is syntax validation on CLI Python 3.15.0, not certification of all
  supported interpreters or editor-selected Python environments.
- All 131 top-level map name/import tables were readable by the new UE1 parser.
  Actor properties, BSP trees and package export bodies are outside its scope.

No historical full-suite total (129/129, 131/131 or 132/132) was adopted as a fresh result.
The entire harness suite was deliberately not run against shared live config:
some tests instantiate configuration managers and persist changes.

## 2. Prioritized findings

`P1` blocks the affected map/release workflow; `P2` is substantial correctness,
coverage or documentation debt. Findings below are **open unless explicitly
marked mitigated**. This audit adds guardrails; it does not silently rewrite
historical gameplay or repair every legacy class.

| ID | Priority | Evidence and consequence | Required action / acceptance |
| --- | --- | --- | --- |
| A01 | P1 | Eight maps import project classes absent from current source; see the next table. Name/import readability is not loadability. | Inspect compiled exports and archive provenance; reproduce in a disposable engine. Restore a genuinely compatible class or migrate a copy; never substitute by similar name alone. |
| A02 | P1 | [ZIP packager](../Release/Build_Release.ps1), System collection, copies only `UTron*.u`, not `.int` or `.ini`. All maps are copied without qualification. Auxiliary binaries are omitted. [UMOD manifest](../Release/UTron_Installer_Manifest.ini) also lacks the project launch INI. | Build from an approved map/package manifest; account for auxiliary and transitive dependencies, registration and launch configs. Test install into a clean licensed UT copy. Do not publish the current raw archive as a certified release. |
| A03 | P1 | [IdentityDisc](../UTron/Classes/IdentityDisc.uc) extends `TournamentPickup`; its local `I` is never assigned, so `PickupFunction` does not equip a weapon. The [disc generator](../../../unrealagentharness/core/formula_engine.py), around line 1378, places it as weaponry and sets no `DefaultGameType`. [DiscArena](../UTron/Classes/DiscArena.uc) and [registration](../System/UTron.int) still use `DiskAmmo`, while source declares `DiscAmmo`. | Distinguish the identity-token pickup from `DeadlyDisc`. Repair weapon/mutator registrations with source and compiled-export verification; test pickup, spawn, respawn and multiplayer equipment. |
| A04 | P1 | [Living Grid generator](../../../unrealagentharness/core/formula_engine.py), around line 4566, assigns the clock the same Tag and Event as its tiles. [LifeTileClock](../UTron/Classes/LifeTileClock.uc) dispatches to all matching actors; its own dispatch-state `Trigger` sets `bLoop=False`. The acknowledgement count also assumes an extra non-acknowledging trigger-light target. | Separate clock control from tile event channels and explicitly reconcile the acknowledgement contract. Test at least two complete generations and stop/restart; do not import this template into a heritage map as "verified". |
| A05 | P1 | [lifetile](../UTron/Classes/lifetile.uc), `CountLives`, writes every radius hit into `neighbours[8]` without a bound. Generator `searchrad=120` is fixed even when spacing changes. | Validate actual neighbor counts, spacing, layers and grid separation before placement. Add bounded source logic in a separately compiled change; verify edge/corner counts and behavior after tile movement. |
| A06 | P1 | [Editor controller](../../../unrealagentharness/core/engine_controller.py), `execute_command`, reports message dispatch, not confirmed editor completion. Log validation recognizes five phrases, not all missing-package/import/BSP errors; a missing actor manifest can skip the manifest check. | Treat transport success as dispatch only. Require new output files, scoped logs, inspected rebuild results and runtime gates. The playbook now makes these separate gates explicit. |
| A07 | P2 | [FormulaEngine](../../../unrealagentharness/core/formula_engine.py) declares `generate_utron_hub_city` **11 times** (1189 through 4781); Python uses the last definition. `generate_ut2004_arena` appears twice. | Consolidate deliberately, preserving chosen behavior with generator snapshots and tests. An edit to an earlier definition is otherwise ineffective. |
| A08 | P2 | [Arcade Classic](../UTron/Classes/UTronArcadeClassic.uc) declares stage names, scores and current stage but implements no four-discipline stage transition in that class; inventory always grants disc and tank gun. [LightCycleGame](../UTron/Classes/LightCycleGame.uc) `AddBot()` simply returns true without creating a bot. | Treat the four-game circuit and cycle bot readiness as unverified/incomplete. Implement explicit win/loss/lives/progression contracts and mode-specific bots; confirm actual bot spawning and round transitions. |
| A09 | P2 | [AIML bridge](../UTron/Classes/UTronAIMLBridge.uc) is an `Actor` producing local canned replies; it does not issue HTTP/TCP requests. Config defaults to 8080; the [Python service](../tools/utron_aiml_server.py) listens on 8088/8089. [Chat tests](../tools/test_aiml_server.py) never assert `expected_persona`. | Describe this as local dialogue scaffolding, not a verified inference bridge. Add transport/framing/timeouts and response assertions as a separate integration task. A server health response is not an in-engine end-to-end test. |
| A10 | P2 | Menu prefix logic is repeated in [start-game](../UTronMenu/Classes/UTronStartGameCW.uc), [start-match](../UTronMenu/Classes/UTronMenuStartMatchClientWindow.uc), and [map rotation](../UTronMenu/Classes/UTronMenuMapListCW.uc). Names containing `missing` or `copy` are not a quality gate. DDA-prefixed cycle maps may appear in multiple domains. | Create an approved per-map domain manifest and test all three menus against it. Keep prefix discovery distinct from curated compatibility. Preserve historical filenames; use explicit game classes in tests. |
| A11 | P1 | [Implementation plan](../UTron_Master_Implementation_Plan.md) previously chose canonical assets by newest timestamp and instructed deleting installed binaries. [Migration helpers](../tools/update_player.py) and [console helper](../tools/update_console.py) write both source and installed trees at import time; player replacement has a first-closing-brace fallback. | **Documented procedure mitigated:** use hashes/provenance and isolated working copies. Do not execute/import those one-off helpers in automated discovery. Refactor them separately before reuse. |
| A12 | P2 | [DomainSubnet](../UTron/Classes/DomainSubnet.uc), default properties around line 1593, references `UTron.DeathMatchMessage`; current source declares `UTronDeathMatchMessage`. | Confirm intended superclass/message behavior and clean-build from isolated source. The qualified class-literal scan is not a compiler and does not resolve unqualified/dynamic strings. |
| A13 | P2 | Historical status/GDD claim 382 classes, 49 texture packages, four music packages, 131 playable maps, complete networking and zero errors; current file counts and executable evidence differ. PRD says planning, README Phase 4, status Phase 5; mirrored docs drift. | **Entry-point mitigation added:** current audit/status precedence and current map process. Treat historical percentages as dated assertions, not test evidence. Track source SHA, engine build, command, log and result for future claims. |
| A14 | P2 | Baseline link scan found 19 missing local targets: 18 image links in the mirrored docs README and one governance reference. Existing advanced-editor skill also has internally inconsistent polygon-flag numbers and blanket "no crashes" claims. | **README image paths repaired.** Governance text remains unchanged. Verify flags against the selected UE1 build; neither a brush-count heuristic nor a claimed "75% law" proves BSP or runtime safety. |
| A15 | P1 for RPG | [Quest manager](../UTron/Classes/UTronQuestManager.uc) uses a global eight-entry active array with no reclamation; [quest actors](../UTron/Classes/UTronQuest.uc) do not retain player ownership. Completion matches a tag, not the initiating player. No external initial activation/objective-notification caller was found, and no persistent I/O handoff was verified. | Before ReDigitized map promotion: implement per-player/shared quest ownership deliberately, objective/NPC integration, slot lifecycle, idempotent rewards and persistence/travel contracts. Test two players and more than eight sequential quests. |

### A01: exact map review queue

| Map filename(s) | Imported class absent from current source |
| --- | --- |
| `DM-Tron1-Beta3.unr`, `DM-Tron1-Beta3-missing.unr`, `DM-UTron1-Beta3.unr`, `DM-UTron1-Beta3-missing.unr` | `UTron.TronHealth` |
| `DOM-UTron test.unr`, `DOM-Utron-Underground.unr` | `UTron.DomainControlPoint` |
| `UTron-DDA-UTron-BoX_Test.unr` | `UTron.LightCycle` |
| `UTron-DDA-UTron-DiscFight-Beta(Remix).unr` | `UTron.BlueDisc`, `GreenDisc`, `RedDisc`, `YellowDisc` |

The corrected source scanner recognizes **both `extends` and legacy `expands`**.
All UTron class references in the audited harness signatures/generator/palette
strings resolve to source declarations. Early missing-name results caused by
ignoring `expands` were rejected, not retained as findings.

Exact duplicates are evidence, not deletion instructions. For example,
`DM-Tron-DiskArena-ReMix.unr`, `DM-UTron-DiskArena-ReMix.unr`, and
`UTron-JL-UTron-JaiLai-Beta1.3.unr` share bytes despite different mode labels.
Do not infer game rules from a filename or nominate the newest timestamp as
canonical. Preserve all names and record a reviewed alias relationship.

## 3. Documentation and architecture disposition

| Surface | Audit disposition |
| --- | --- |
| Root/docs READMEs and status dashboards | Current audit and playbook take operational precedence; historical completion claims retained with an explicit notice. |
| Root/docs developer guides | Active target and package ordering corrected; other legacy architecture examples need consolidation. UTF-8/mojibake cleanup should be a dedicated, reviewed edit. |
| Root/docs implementation plans and roadmaps | Unsafe archive/build procedure superseded; UT99 curation is the immediate lane. UT2004 and UE5 remain separately tested tracks. |
| Root/docs PRD, GDD and user guides | Requirements, implementation claims and certified capabilities were conflated. Domain names must follow current registration, not historical examples. No automatic "ready" promotion. |
| Due-diligence and archive reports | Historical assertions only. Archive filesystem counts changed; no repeat of their compile, model-integrity, BSP or stress-test conclusions is claimed. |
| Three changelog entry points | Root `CHANGELOG.md` is the current engineering log; other histories remain historical rather than silently synchronized. |
| Market research | Positioning hypotheses, not validated market data. "Only playable 3D TRON", market-size, availability and competitor-feature claims require dated sources before external publication. |
| Image catalog, historical/concept imagery and film documents | Preserve source credits and historical/concept distinction. Images are not gameplay evidence. Rights review required before redistribution; no screenplay, licensed artwork or ROM assets were generated/copied by this audit. |
| UT2004 port guide and UE5 modernization design | Planning/reference material; `.ut2`, Karma/Onslaught and UE5 systems are not UT99 capabilities. No UE5 project/build was verified. |
| Governance files | Read and preserved unchanged; one missing `GOVERNANCE.md` link remains explicitly out of scope for modification. |
| Harness Academy and skills | Files under `.agents/skills` serve coding-agent workflows. No loader was found that automatically turns them into cockpit palette actions or runtime enforcement. |

### Recommended release architecture

1. **Immutable heritage:** original maps/packages plus checksums and authorship.
2. **Working copy:** one job, one source hash, one engine/profile/INI context.
3. **Review evidence:** package versions, T3D changes, logs, screenshots, runtime results.
4. **Curated set:** approved map revisions with explicit game domains and package hashes.
5. **Release assembly:** install/config/registration/dependency allowlist, then a clean-install test.

No change to combat behavior, maps, compiled assets, launch INIs or existing
harness generators was made as part of this audit. New tooling and the harness
curation skill support this architecture without pretending to enforce editor
runtime behavior.

The supplied beta was compared read-only without launching its executables.
All four beta code packages differ from current ones; nine maps have no same-name
current counterpart and two are same-name/different-content variants. Its
extraction timestamps do not establish revision order. Prefix-only menu routing
would put historical `DOT-gridbug` and `DOT-LightCycleDemo` in the wrong product
lane; explicit curation metadata is required.

## 4. Action order and owners

| Order | Owner role | Deliverable | Exit criterion |
| --- | --- | --- | --- |
| 1 | Preservation curator | Run inventory; record duplicate/legacy-import review queues | All 131 source hashes recorded; zero original writes |
| 2 | UT99 integration engineer | Resolve A01-A06 in isolated packages/templates | No unresolved imports; correct weapon; repeatable two-generation grid test |
| 3 | Level designer + gameplay engineer | One DOT pilot, then a separate cycle pilot | Playbook editor, spawn, gameplay, bot and multiplayer gates pass |
| 4 | Gameplay engineer | Four-discipline arcade state machine and cycle bot tests | Lives, scoring, transitions and actual spawns proven |
| 5 | Release engineer | Curated manifest, clean build and clean installation | No undeclared dependency on developer-installed content |
| 6 | Documentation/rights steward | Consolidated live docs and asset provenance review | Every release claim linked to evidence; redistribution decisions recorded |

These are role assignments, not additional autonomous agents launched by this
audit. Do not parallelize writers against the same map/editor instance.

## 5. Reproduction and limitations

From the project root:

```powershell
python -m unittest discover -s tools -p test_curate_maps.py -v
python tools\curate_maps.py inventory --engine-root G:\UnrealTournament --output D:\UTronCuration\inventory-2026-11-01.json
```

Create the output parent first and choose an unused filename. Inventory exit
`1` means the report was written but review blockers were found; `2` means an
input/I/O failure. It intentionally does not declare release readiness.
The full generated JSON contains all filenames, hashes, direct imports,
candidate locations and duplicate groups.

Before a release, still required: isolated clean UCC compilation, compiled
export/class verification, recursive dependency closure, editor load/rebuild/save,
renderer tests, source-model import review, dedicated-server/two-client play,
map-specific bot behavior, gameplay balance/accessibility tests, installation and
rights review. These are not completed by syntax scans or generated-text tests.
