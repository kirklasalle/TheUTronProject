# UTron map-curation playbook for UnrealAgentHarness

**Version:** 1.0, 2026-11-01  
**Scope:** UT99/GOTY UTron total conversion, harness profile `ut99_utron`.  
**Companion:** [current audit and blockers](UTron_Code_Documentation_Audit_2026-11-01.md).

**Owner clarification:** [beta reference and newest-working queue](UTron_Beta_Reference_and_Curation_Queue.md)
defines the three product lanes: UTron Arcade (Gridbugs, Tank Battle, Lightcycles,
MCP), Discs of UTron Arcade (platform-disc combat), and ReDigitized (player/NPC
RPG quest maps connected through I/O ports and server/city hubs). Keep the newest
**tested working** family revision active, retain a working fallback and repair
the broken revisions. Preserve older originals outside the active rotation.

## 1. Non-negotiable preservation rules

**New prerequisite:** follow the [gameplay standard](UTron_Gameplay_Standards_and_Restoration_Plan.md).
Disc/cycle restoration is P0. Prefix/HUD decisions are formalized there; existing
original names remain untouched until curated-copy references and menu discovery
are migrated. Dev Inventory sessions do not qualify balance/progression results.
The cycle/baton authority fixture now passes 181 checks / 20 cycles; retain
separate client/HUD/artwork and Disc restoration gates before map qualification.

- Originals in [Maps](../Maps), packages, model sources and the historical
  archive are inputs, never automatic cleanup targets.
- A filename, suffix (`missing`, `copy`, `beta`) or modification date is not a
  verdict. SHA-256 establishes byte identity, not quality or authorship.
- One map job owns one new workspace and one explicitly selected editor.
  Never send commands to an editor with somebody else's unsaved work.
- Do not run `MAP NEW`, a non-additive `MAP IMPORT`, package recompilation or
  `MAP SAVE` on the original. Generation and restoration are different jobs.
- No uploads of project packages, private archive correspondence or screenshots
  to external AI services without authorization. Local inventory needs no AI.
- The one-off `update_player.py` / `update_console.py` helpers are inert on
  import and dry-run by default (2026-12-04). Only run them with `--apply` on
  explicitly named copies, never on the installed engine tree.
- Unsupported formats or missing evidence are **blocked**, not successful.

## 2. Executable actions available now

[The curation CLI](../tools/curate_maps.py) requires Python 3.10+ and only the
standard library. Tested in this audit with CLI Python 3.15.0. Use a writable
scratch location outside the source and installed engine. No command below
launches UnrealEd, copies dependencies or rewrites map bytes.

### INVENTORY: read all top-level UT99 maps

```powershell
Set-Location D:\Projects\GameDevelopment\TheUTronProject
New-Item -ItemType Directory -Path D:\UTronCuration -Force | Out-Null
python tools\curate_maps.py inventory --engine-root G:\UnrealTournament --output D:\UTronCuration\inventory-001.json
```

The output filename must not exist. Omitting `--engine-root` deliberately checks
only repository package locations; stock-package absences are then expected.

Report fields include `schema_version`, `summary`, `maps`, SHA-256 values,
`direct_package_imports`, imported class names, missing direct packages,
all same-name package locations and exact duplicate groups.

**Limits:** UE1 versions 61-69, name/import tables only. No `.ut2`/UE5 support;
no export-body or actor-property validation; no recursive dependency solver;
no GUID/network compatibility guarantee; no parsing of INI `Paths` search order;
no automatic canonical selection. Multiple package locations require review
even if they later prove byte-identical. Imported source names do not prove
that a compiled `.u` exports compatible classes.

Exit codes: `0` = inspection completed without reported dependency blockers;
`1` = report written, map/package/source-class blockers found;
`2` = malformed CLI input, protected output path, existing output or I/O error.
**Neither 0 nor 1 means playable or release-ready.**

### STAGE: create one hash-pinned working copy

Start with a small DOT pilot, not the whole library:

```powershell
$inventory = Get-Content D:\UTronCuration\inventory-001.json -Raw | ConvertFrom-Json
$map = $inventory.maps | Where-Object { $_.file -eq 'DM-Discs_Of_Tron.unr' }
if (@($map).Count -ne 1) { throw 'Expected exactly one inventoried pilot map' }
if ($map.error -or $map.missing_direct_packages.Count -gt 0 -or $map.classes_absent_from_source.Count -gt 0) {
    throw 'Resolve inventory blockers before selecting this pilot'
}
python tools\curate_maps.py stage --map $map.file --sha256 $map.sha256 --engine-root G:\UnrealTournament --workspace D:\UTronCuration\dot-pilot-001
```

This creates `Maps\<original-name>.unr` and `curation-job.json` in a **new**
workspace, verifying both source and copied hashes. A stale source hash, invalid
package, traversal path, existing workspace or destination under either supplied
protected root is rejected. Always supply `--engine-root` to protect that tree.
The CLI does not discover/protect arbitrary engine installations by itself.

Staging is not a release gate: it may be used to investigate dependency-blocked
maps and its job always starts `staged-unverified`. A failed copy may leave a
partial job for investigation; never reuse that directory as a successful job.

### CHECK-T3D: inspect proposed harness actors before dispatch

```powershell
python tools\curate_maps.py check-t3d --file D:\UTronCuration\dot-pilot-001\generated\UTronDiscActors.t3d
```

Checks project-qualified actor/class references against source declarations,
including legacy `expands`, and basic Map/Actor delimiter counts. External and
unqualified classes are explicitly listed as unchecked. `IdentityDisc` usage
produces a semantic warning: it is not the `DeadlyDisc` weapon.

This is **not a complete T3D grammar validator**. Property existence, nested
structure, weapon ancestry, tag logic, textures, transforms, collision,
navigation and compiled class availability require the following review gates.
`ok=true` never upgrades `release_ready=false`.

## 3. Job states, authority and evidence

Record state changes in the job's review record; the CLI does not implement
editor-state transitions or a release approval service.

| State/action | Preconditions | Work | Required evidence to advance |
| --- | --- | --- | --- |
| `inventoried` | Source readable | Hash and inspect without loading engine | Inventory filename/hash, source commit, parser scope |
| `triaged` | Import report reviewed | Assign historical family, intended domain, authorship, blockers | Reasons for classification; no "newest wins" rule |
| `staged-unverified` | Pin source SHA | STAGE one copy | Job JSON, matching original/copy hashes |
| `dependency-ready` | File candidates identified | Resolve direct **and transitive** imports and objects in a disposable UT installation | Ordered `Paths`, package filenames/hashes/GUIDs where relevant, source/binary class evidence |
| `editor-opened` | Correct profile/editor, no unsaved work | Open the working copy; capture map check and new log interval | Correct map title, no unresolved package/object/class errors, screenshots |
| `rebuilt` | Reviewed change proposal | Save As a new revision; rebuild geometry, lighting and paths separately | Revision hash, rebuild logs, collision/zone/visibility checks |
| `playtested` | Declared game class | Solo/spawn, mode mechanics, bots and multiplayer tests | Test matrix below with actual results, not just commands |
| `curated-candidate` | All applicable tests pass | Curator reviews content, balance and rights | Reviewed manifest entry, provenance and outstanding waivers |
| `release-approved` | Clean install/build and approval | Release engineer assembles only approved content | Install log, dependency allowlist, package hashes and approval |
| `blocked` / `quarantined-for-review` | Any gate fails | Keep originals; retain failing evidence separately | Explicit failure and next diagnostic action; no silent fallback |

For every job record: source filename/hash; archive provenance/credits;
UTron and harness commits; engine patch/build and renderer; selected profile;
working map path/hash; game class; ordered package paths/hashes; change intent;
generator name/arguments/seed; planned command list; editor/log evidence;
solo/bot/network results; reviewer; next action. Never store account credentials.

Also record the reviewed family, newest candidate, active working revision,
fallback and repair candidates. For ReDigitized add quest/NPC roles, inbound
arrival tags, outbound I/O destinations and progress ownership/persistence.
Use the beta comparison command and contract in the companion queue; a historical
`DOT-` prefix also occurs on Gridbug and Lightcycle content.

Rollback means reopen the untouched baseline and abandon the failed revision,
not overwrite an original with an automatically selected backup.

## 4. Harness capabilities and safe invocation

The [UTron palette](../../../unrealagentharness/ui/palette_ut99_utron.py)
already offers disc arena, cycle grid, tank maze, MCP core, carrier, city hub,
diffuser/wirenode circuits and Living Grid generators.

**Generation-only example**, run from the harness root:

```powershell
Set-Location D:\Projects\unrealagentharness
@'
from pathlib import Path
import json
from core.formula_engine import FormulaEngine

out = Path(r"D:\UTronCuration\dot-prototype-001")
out.mkdir(parents=True, exist_ok=False)
commands = FormulaEngine.generate_utron_disc_arena(system_dir=out)
(out / "commands.json").write_text(json.dumps(commands, indent=2), encoding="utf-8")
print("Generated a proposal only. No editor commands were dispatched.")
'@ | python -
```

Give every generator an explicit fresh `system_dir`: it writes intermediate T3D
files there. Do not use the live game System folder as a generation scratchpad.
For a preservation job, use a different workspace from this new-map prototype.

**Current hold points:**

- The disc generator uses `IdentityDisc` pickups and lacks an explicit game
  class; review it before use. Its command list includes `MAP NEW`.
- Living Grid clock Tag/Event/acknowledgement behavior is blocked by audit A04.
  The no-directory generation branch also omits the pattern/property wiring.
- Actor manifests and transport `success` are insufficient evidence. Missing
  files, unknown properties, missing textures and editor errors block progress.
- `PATHS BUILD` auto-generates navigation nodes. Prefer deliberately placed
  nodes and the editor's rebuild/define-paths workflow for restored maps; do not
  replace curated navigation blindly. Confirm commands on the chosen editor build.
- `MAP IMPORT ... ADDITIVE=1` is only appropriate for a reviewed actor addition
  to the working map. Check for unwanted LevelInfo/brush actors and duplicate
  names first. Plain `MAP IMPORT` may replace map contents.
- `OBJ LOAD` should refer to explicitly reviewed package paths. A successful
  load by name may choose a different package from another `Paths` entry.
- `execute_batch_staged`, `run_map_preflight`, viewport capture and build
  manifests are available in the [controller](../../../unrealagentharness/core/engine_controller.py);
  none replaces editor completion detection, human geometry review or runtime tests.

The companion harness skill is a coding-agent workflow, **not a new palette
button**, an automatic Academy import, or an enforced runtime permission layer.
Load it explicitly when automatic skill discovery is unavailable.

## 5. Game-design lanes: keep the sources distinct

| Lane | Reference identity | UTron mapping and acceptance focus |
| --- | --- | --- |
| **1982 film-inspired adventure** | Programs/Users, identity discs, luminous circuitry, monumental spaces, I/O towers, recognizers and constrained game arenas | Use the visual language without promising scene-for-scene reproduction. Film-inspired traversal, identity-disc combat and electronic jai-alai are distinct activities. |
| **UTron Arcade / TRON arcade (1982)** | Four disciplines: Light Cycles, Battle Tanks, Grid Bugs/I/O Tower and MCP cone | `UTronArcadeClassic` is a starting ruleset, not evidence that all four stages work. Specify per-discipline input, win/loss, timer, score, lives and complete-four-to-advance rules. |
| **Discs of Tron arcade (1983)** | Disc duels against Sark across platforms, deflection and aiming elevation | `UTronDOT` is the UTron domain. Separate move, aim, throw and deflect functions; test platform layouts and knock-off outcomes. Mouse/keyboard multiplayer is an adaptation of the cabinet, not the original control hardware or single-player rules. |
| **Deadly Disc Arena** | UTron's own arena-combat interpretation | `UTronDDA`; spawn/respawn with `DeadlyDisc`, readable ricochets, valid hit/return/block behavior, fair spawn exposure. |
| **Jai-lai** | Film-inspired energy-ball/cesta contest, expanded by UTron | Not interchangeable with Discs of Tron. Keep an explicit rules specification even while the menu groups JL maps under the DOT domain. Goal sensors, rebounds and victory rules require separate validation. |
| **UTron ReDigitized RPG** | Players/NPCs, main quests, multi-quest maps and sidequests linked through I/O ports to maps and server/city hubs | `UTronRedigitized` is not the same class as noncombat `UTronHubGame`. Redigitized does not inherit the hub's damage suppression. Validate the quest/port graph, ownership and cross-server state, not just travel URLs. |

UT99 uses UE1 BSP/CSG, UnrealScript, vertex meshes and its own networking.
Do not prescribe UE2 Karma/Onslaught, UE5 Nanite/Lumen or modern material
workflows for this lane. The 1982 aesthetic does not require mirror floors,
heavy bloom, unrestricted vehicles or every later-film visual convention.

Design priorities: distinguish walkable surfaces from void; keep projectile and
opponent silhouettes readable; encode team/hazard information with shape and
sound as well as color; expose controls; offer comfortable brightness/flash
choices; keep spectator presentation from obscuring play. Use original geometry
and properly authorized assets rather than extracting cabinet ROMs or film media.

## 6. Proposed acceptance matrix

These are **initial project QA targets**, not historical arcade specifications
or proven UE1 limits. Record hardware, renderer, resolution, patch, player count
and test duration with every result; adjust performance targets explicitly.

| Area | Required test / measurable starting criterion |
| --- | --- |
| Preservation | Every original SHA unchanged; no overwritten package or map; copied source matches inventory |
| Dependencies | Zero unresolved direct/transitive packages or object imports; record selected hash for each same-name package |
| Editor/BSP | Zero unresolved imports, fatal errors or uninvestigated rebuild warnings; inspect every playable route, void boundary, zone and moving platform |
| Player spawns | Exercise every start; at least 20 respawns per pilot with zero stuck/out-of-world/immediate-wall deaths |
| Disc arena | At least 20 throw/return cycles, 10 block/deflect trials, death while disc is away, respawn and reconnect; no permanently lost weapon or duplicated inventory |
| Cycle grid | Every cardinal turn, trail collision, speed/boost/brake, trail toggle and dismount; test translated arena coordinates as well as origin-centered layouts. These optional controls are UTron extensions, not assumed arcade rules |
| Living Grid | Known block remains stable; blinker returns after two generations; verify start/stop and 3/5/8 corner/edge/interior neighbors. For planar spacing `s`, start with `sqrt(2)*s < SearchRad < 2*s`, then verify actual radius hits and no extra layers |
| Bot support | Confirm bots actually spawn, then a 10-minute observed run at pilot count with no repeatable stuck point or unreachable required objective. A placed PathNode or `AddBot=True` is not proof |
| Multiplayer | Dedicated server + two clients, at least 15 minutes, including late join, death/respawn and map travel; verify authority, disc/trail state and replicated tile behavior |
| Performance | Proposed pilot target: 60 FPS (16.7 ms frame budget) at declared hardware/settings; capture worst-view observations. Measure, do not infer from brush count. Use a separately agreed server tick/latency budget |
| Presentation/accessibility | 4:3, 16:9 and ultrawide HUD checks; no obscured aiming/critical text; controls discoverable; team/hazard meaning does not rely on color alone |
| Arcade circuit | All four disciplines have independently testable completion/loss rules, life consumption, scoring and next-stage selection; test each transition and game-over |
| Hub/travel | Intended combat policy, invalid/unreachable destination, cancellation, reconnect and player-state handoff tested in local test servers; no unattended public-server travel |
| ReDigitized quests | Two players on different quests: no cross-completion or wrong rewards; more than eight sequential activations; main/sidequest coexistence; disconnect, same-server travel and cross-server handoff preserve the intended state exactly once |
| Release | Fresh licensed UT installation with only declared dependencies; game registration and documented launch succeed; asset provenance/redistribution review recorded |

If Living Grid tiles are moving/destroyable, cached neighbors and network state
need additional tests. Do not generalize a stationary 8x8 generation test to every
layout or claim multiplayer correctness from a standalone test.

## 7. First actionable curation batch

1. **DOT pilot:** `DM-Discs_Of_Tron.unr`, with explicit `UTron.UTronDOT`.
   Resolve package precedence; stage only; editor review comes next.
2. **Cycle family:** compare `Cycle-Map-Beta3.unr` and `Cycle-MapBeta3.unr`
   as known byte-identical aliases before choosing a working copy. Test with
   `UTron.LightCycleGame`, not a mode inferred solely from filename.
3. **Legacy-import queue:** the eight maps in audit A01; preserve and investigate
   archive/class provenance separately from release candidates.
4. **Living Grid prototype:** new disposable map only after A04/A05 are resolved.
5. **Broader release selection:** after the pilot gates work, curate one family
   at a time. Never auto-promote all 131 filenames.

## 8. Tutorial and reference ladder

Sources inspected on 2026-11-01; community pages may mix editor generations.
Check each instruction against the pinned UT99 build.

1. [OldUnreal UT99 patches](https://github.com/OldUnreal/UnrealTournamentPatches):
   official patch project, installation/backups and release provenance. Pin a
   release; do not silently upgrade the editor during a curation job.
2. [Basic Bot Pathing](https://beyondunrealwiki.github.io/pages/basic-bot-pathing.html):
   intentional node placement, path rebuild and viewing connections.
3. [Bot Pathing](https://beyondunrealwiki.github.io/pages/bot-pathing.html):
   navigation semantics and why automatic node generation is not a quality guarantee.
4. [Unreal package format](https://beyondunrealwiki.github.io/pages/package-file-format.html)
   and [data details](https://beyondunrealwiki.github.io/pages/package-file-format-data-de.html):
   versions, names, imports and compact indices; basis of the inventory reader,
   not a full engine validation specification.
5. [Disney's TRON film entry](https://movies.disney.com/tron):
   1982 film reference/provenance, not a redistribution license.
6. [TRON arcade](https://www.arcade-museum.com/Videogame/tron):
   1982 four-discipline structure and control descriptions.
7. [Discs of Tron](https://www.arcade-museum.com/Videogame/discs-of-tron):
   1983 platform-disc game and rotary elevation/fire/deflect controls.

Keep tutorial provenance in each job: link, engine generation, what was applied,
and the observed result. Never copy unverified polygon flags or declare
"guaranteed zero BSP crashes" based on a generic tutorial or generator.
