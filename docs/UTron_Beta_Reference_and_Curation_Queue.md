# UTron beta reference and newest-working curation queue

**Date:** 2026-11-01  
**Owner direction:** Kirk LaSalle: keep the newest working maps, repair the
nonworking revisions, and curate by the three intended game experiences.

## 1. Product lanes are authoritative; filename prefixes are not

**Owner's follow-up:** [Gameplay standards and restoration plan](UTron_Gameplay_Standards_and_Restoration_Plan.md)
formalizes map prefixes and HUD/UI per ruleset and promotes Deadly Disc and
LightCycle/baton restoration to P0. The owner reports Deadly Disc works in this
beta but is broken in the current build. Establish that behavioral comparison
before map expansion; a hash/import comparison did not certify the weapon.
The subsequent cycle/baton server fixture passed 181 checks / 20 cycles in an
isolated validation package. Client/HUD/artwork qualification and the Disc asset
recovery gate remain open; no beta/current heritage map has been promoted by it.

**Subsequent weapon/resource follow-up:** the
[opt-in beta disc recovery](UTron_Beta_Disc_Recovery.md) recovered the compatible
201-frame model and passed 194 native checks / 20 trials plus local-client
rendering/projectile creation. The [managed catalogue](UTron_Resource_Catalogue.md)
indexes archive/package/container variants for Jai-Lai and baton searches.
Jai-Lai animation recovery and complete release/client acceptance remain open.

| Product lane | Intended game | Current implementation reference |
| --- | --- | --- |
| **UTron Arcade** | UTron's interpretation of TRON's four arcade environments: Gridbugs, Tank Battle, Lightcycle Arenas and MCP Battle | `UTron.UTronArcadeClassic` currently displays "UTron Arcade Classic"; individual environment rules require verification |
| **Discs of UTron Arcade** | UTron's interpretation of the classic Discs of Tron platform-disc game | `UTron.UTronDOT` |
| **UTron ReDigitized** | Full player/NPC RPG: maps carry main quests, multiple quests or sidequests; I/O ports connect maps and server/city hubs | `UTron.UTronRedigitized`; `UTron.UTronHubGame` is a separate existing noncombat ruleset, not the whole RPG |

Existing DDA and jai-lai content is retained as legacy/adaptation content, not
silently deleted or treated as another definition of either classic arcade.
Assign its eventual destination deliberately.

Servers may host a quest/environment map or a city hub. A hub is a hosting/world
role, not evidence that every ReDigitized map should disable combat.

## 2. What the supplied beta actually contains

Reference root supplied by Kirk:

```text
G:\utronarcadebeta1x
  UTronArcadebeta1
    System                     historical launchers, INIs and registration
    t3d                        16 brush/geometry exports
    UTronProject
      Maps                     11 map packages
      System                   four historical UTron .u packages
      Textures / Sounds / Music / Help
```

The usable **content root** for comparison/staging is:
`G:\utronarcadebeta1x\UTronArcadebeta1\UTronProject`.

Read-only observations:

- All 11 map name/import tables parse as supported UE1 packages.
- **Zero** share SHA-256 with any of the current 131 map files.
- Nine have no same-name current map. Two have the same filename but different
  bytes: `UTronIntro.unr` and `UTron-Logo-Map.unr`.
- All four beta `.u` packages differ from the current repository packages.
  Keep the beta package set as a separate baseline; do not overwrite current
  System packages to make an old map load.
- No beta imported UTron class name is absent from the current source scan.
  This does not verify compiled exports, texture/object imports or gameplay.
- Many filesystem dates are the 2026 extraction date, not the original revision
  date. They cannot establish which map is newest.
- The historical registration calls `UTronDOT` "UTron Arcade" and comments out
  the separate tank/lightcycle registrations. That naming is historical and
  must not override the owner's clarified three-lane design.
- `UTronReadMe.txt` explicitly describes itself as a placeholder, but contains
  useful original mapper guidance on exposing logic through diffuser/wirenode
  interactions. Use it as heritage implementation context, not proof of a
  complete release.
- T3D files such as `SarksCarrierFinish`, `Tank01` and `Tank02` are brush exports,
  not automatically complete playable maps. Do not feed them to a whole-map
  actor validator or promote them as working arenas.

**Executable issue:** Kirk reports an executable-version error in this beta.
Neither historical executable was launched. Their Windows version resources did
not provide a version string. The inspected setup log shows installation/copy
activity, not sufficient evidence to diagnose that runtime error. Preserve the
launchers as reference; test content using an isolated supported UT99 engine.

## 3. Complete beta review queue

### Current-map launch failure: `DOT-Discs_OF_UTron2002.unr`

**Disposition: repair required; not a working-map candidate.** This is the
underscore-named current map, not beta `DOT-DiscsOfUTron2002.unr`.
Its SHA-256 is
`87771f77d138387e326021f2c29f965d72666058dce356f5381ec97525b4fc21`.

The live UT99 469e log identifies `UTron.UTronDOT`, then failure to spawn the
player at `PlayerStart0`. An isolated native probe reproduced the actual
`Game.Login` failure with `UTron.Tron`. The map exposes only one PlayerStart,
at `(7890.554199, -2362.340332, 309.013367)`. Both Tron and stock `TMale1`
fail to spawn there; Tron also fails at vertical offsets 0 through 400 units
in 40-unit steps. The same failures occur under stock `DeathMatchPlus`.

Tron spawns at the diagnostic offset `(-400, 0, +120)`. Disabling the original
start and creating a temporary nonstatic PlayerStart there makes the actual
`UTronDOT.Login` succeed without an error. This localizes the launch blocker to
the original start's placement/clearance, not the selected pawn class or DOT
Login logic. Exact offending BSP/geometry still needs editor inspection.

**Repair action:** preserve the original and move/recreate the start in a new
curated revision with verified floor/headroom, safe platform access and intended
spawn orientation. The diagnostic coordinate is not an approved gameplay
spawn: landing safety, platform navigation, multiplayer starts and disc combat
remain untested. Rebuild/validate in UEd, then rerun Login and client play tests.
Do not apply a global pawn collision hack or publish the probe as a workaround.
No map or production package was changed; repository, installed and probe map
hashes matched. Missing `EnergyOrbAnims` errors for the differently named beta
candidate are a separate dependency investigation, not this reproduced crash.

These are candidate assignments for investigation, **not certified active maps**.
Where intent is unclear, keep the assignment open instead of guessing.

| Beta map | Intended lane / investigation | Initial action |
| --- | --- | --- |
| `DOT-Discs-Of-UTron-1.unr` | Discs of UTron Arcade; imports `UTronDOT` | First small beta pilot; stage against pinned hash and test with explicit rules |
| `DOT-DiscsOfUTron2002.unr` | Disc-family candidate | Compare with current `DOT-Discs_OF_UTron2002.unr`; differing spelling/hashes need geometry and provenance review |
| `DOT-DiscsOfUTron][.unr` | Disc-family candidate; imports EnergyORB | Determine actual combat rules; the name alone cannot distinguish disc and energy-ball mechanics |
| `DOT-Grid1.unr` | Unclassified grid environment | Inspect geometry/objectives before assigning a discipline |
| `DOT-gridbug.unr` | UTron Arcade / Gridbugs | Explicitly not assigned to Discs just because the name starts `DOT-`; inspect spawn/wave/I/O-goal logic |
| `DOT-LightCycleDemo.unr` | UTron Arcade / Lightcycles | Verify actual cycle starts, trails and win/loss rules; compare current cycle families |
| `DOT-sarkscarrier.unr` | ReDigitized location candidate | Inspect traversal, NPC/quest suitability and ports; do not infer a working quest or MCP encounter |
| `UTron-Logo-Map.unr` | System/frontend support | Compare with current same-name revision; never replace it merely because this was in a beta |
| `UTronEntry.unr` | Entry/bootstrap support | Preserve separately; establish engine launch role |
| `UTronIndex.unr` | Index/bootstrap support | Preserve separately; establish routing role |
| `UTronIntro.unr` | Intro/frontend support | Compare with current same-name revision and menu/INI behavior |

Frontend/entry maps are support assets, not playable quest maps.

Additional current-tree family queues:

| Family | Candidate investigation order | Selection rule |
| --- | --- | --- |
| Mesa Simulation | `DM-UTron-MesaSimulation-BETA3`, then Beta2/BETA1; compare `BETA(WORKING)` / `BETA(WORKING2)` aliases | Numeric version labels suggest a review order, not proof of newer working content |
| Sark arena | `DM-UTron-Sarks Arena-Beta2` and `UTron-DDA-UTron-SarksArena-Beta2`, then older Sark arena aliases | Hash grouping first; keep gameplay-lane assignment separate from naming |
| Cycle map | Beta3 aliases, Beta2 and earlier Cycle-Map variants; compare beta LightCycleDemo separately | Never merge different layouts just because they share "Cycle" |
| Tank discipline | `UTron-Tank-IOTower-42` and available tank geometry as references | A tank weapon, brush or filename is not a verified tank battle |
| MCP discipline | Command-center/Assault and MCP-generation proposals | Explicit objective and progression design required; no beta map is established here as a complete MCP battle |
| ReDigitized I/O/city | I/O Center, I/O Tower and Citytest families | Require quest/NPC/arrival-port contracts, not just a deathmatch-to-RPG label change |
| Broken legacy imports | Eight maps in [audit A01](UTron_Code_Documentation_Audit_2026-11-01.md) | Keep a repair candidate even if an older revision is selected for play |

## 4. Newest-working selection algorithm

Use the formal prefixes only on reviewed curated copies. The disc/cycle/HUD
restoration gates must pass before a candidate becomes the active revision.

For each **reviewed map family**, record separate fields:

- `newest_candidate`: most recent supported revision by release/source history,
  version labels and author/provenance evidence; may remain unknown.
- `active_revision`: newest candidate that has actually passed its game-lane
  acceptance tests. Initially **none**, not the first parseable file.
- `working_fallback`: older tested revision kept available if the newest fails.
- `repair_candidates`: nonworking/newer regressions, with reproduced symptom,
  engine/package context, source hash, next action and retest status.
- `preserved_aliases`: every historical filename/hash relationship.

Decision table:

| Evidence | Active set | Repair/preservation set |
| --- | --- | --- |
| Newest revision passes | Select newest working revision | Preserve older revisions and aliases outside the published rotation |
| Newest fails; older passes | Keep older working fallback active | Repair newest; promote only after equal or better coverage passes |
| None tested or none passes | No certified active revision | Test or repair; never label "working" from a filename |
| Byte-identical duplicates | One reviewed release entry, unless distinct aliases are needed for compatibility | Preserve every original name; record links/redirect requirements |
| Same name, different bytes | Isolated version slots and explicit package context | Never overwrite or silently choose search-path precedence |

"Keep" means keep in the curated active rotation; it does **not** require deleting
older originals. No map has been deleted, repaired in place, or certified playable
by this static comparison.

## 5. ReDigitized map/quest/I/O contract

Each playable ReDigitized map needs a catalog record, independent of its old
`DM-`, `DOT-` or `DC-` prefix:

```json
{
  "map_id": "stable-reviewed-map-id",
  "revision_sha256": "record-the-actual-64-character-sha256",
  "lane": "utron-redigitized",
  "world_role": "quest-map",
  "quest_ids": ["stable-quest-id"],
  "quest_roles": ["main", "side"],
  "npc_roles": ["quest-giver", "opponent"],
  "arrival_tags": ["reviewed-entry-tag"],
  "outbound_ports": [
    {
      "port_tag": "reviewed-exit-tag",
      "destination_map_id": "reviewed-neighbor-map-id",
      "destination_arrival_tag": "reviewed-neighbor-entry-tag",
      "server_route_id": "operator-approved-route-id"
    }
  ],
  "progress_scope": "per-player",
  "status": "design-example-not-release-data"
}
```

This is a design example, not an implemented game schema. Resolve every
placeholder from real map/quest data before use.

World graph requirements:

1. Stable map/quest IDs independent of file renames and beta suffixes.
2. Each exit resolves to a known map and arrival tag; define deliberate one-way
   edges, return routes and hub links. Distinguish same-server map travel from
   joining another server. A server endpoint is not a permanent map identity.
3. Per-player quest/NPC interaction ownership; explicitly mark shared/party
   quests. One player reaching a tag must not complete another player's quest.
4. Idempotent rewards and objective completion; reconnect/travel must not award
   duplicate rewards or lose progress.
5. Defined authority/persistence for cross-server handoff. A Teleporter URL does
   not transfer arbitrary RPG state; do not trust a client-supplied quest state.
6. Graceful unreachable/full-server and missing-arrival handling; no player
   trapped in an I/O loop or stranded without a safe return.
7. City hubs need spawn, NPC/service, route-discovery and combat-policy review;
   ordinary quest-map combat remains governed by its own rules.

**Current implementation gap:** `UTronQuestManager` owns a single eight-entry
active-quest array; quests do not store their initiating player. The manager
matches completion by tag alone and never reclaims completed slots. Its startup
rewrites five fixed story entries. No external caller of `NotifyObjectiveReached`
or initial quest activation was found in the current source scan. There is no
verified persistent quest-state handoff across I/O/server travel. Treat these as
RPG implementation blockers, not something map renaming can fix.

## 6. Reproducible reference comparison

From the current UTron project:

```powershell
python tools\curate_maps.py compare-reference --reference-root G:\utronarcadebeta1x\UTronArcadebeta1\UTronProject --output D:\UTronCuration\beta-comparison-001.json
```

Create the output parent first; the output must not already exist or lie under
either content root. This reads maps and `.u` hashes, does not run executables,
does not mix dependency sets and does not infer version ordering.

To stage a beta repair/test candidate, select its hash from that report:

```powershell
$reference = Get-Content D:\UTronCuration\beta-comparison-001.json -Raw | ConvertFrom-Json
$map = $reference.maps | Where-Object { $_.file -eq 'DOT-Discs-Of-UTron-1.unr' }
if (@($map).Count -ne 1) { throw 'Expected exactly one beta pilot' }
python tools\curate_maps.py stage --root $reference.reference_root --map $map.file --sha256 $map.sha256 --engine-root G:\UnrealTournament --workspace D:\UTronCuration\beta-dot-pilot-001
```

Then apply the [editor/gameplay gates](UTron_Map_Curation_Playbook.md) in an
isolated engine context. Resolve dependencies separately for the historical
baseline and current-source migration; retain the logs from both.
