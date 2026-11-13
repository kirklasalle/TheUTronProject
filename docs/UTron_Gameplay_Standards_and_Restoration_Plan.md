# UTron gameplay standards and core-feature restoration plan

**Owner:** Kirk LaSalle  
**Effective:** 2026-11-01  
**Current phase:** UT99 core-gameplay restoration and development instrumentation.  
**Next phase:** per-gametype HUD integration and curated playable-map pilots.

This decision record supersedes historical completion claims for the affected
features. It formalizes the owner's five requirements without claiming that
documentation, a compiler pass or a generated map proves playable behavior.
Companions: [audit](UTron_Code_Documentation_Audit_2026-11-01.md),
[beta queue](UTron_Beta_Reference_and_Curation_Queue.md),
[curation workflow](UTron_Map_Curation_Playbook.md).

**Active DOT map repair gate:** `DOT-Discs_OF_UTron2002.unr` reproduces
`Failed to spawn player actor` at its sole original PlayerStart. Isolated
stock/UTron spawn comparisons and a successful DOT Login with a temporary
replacement start localize this to spawn placement/clearance. Preserve the
original; inspect geometry and repair a curated revision before promotion.
See the [queue diagnosis](UTron_Beta_Reference_and_Curation_Queue.md#current-map-launch-failure-dot-discs_of_utron2002unr).

## 1. Formal map-prefix policy

New **curated UT99 copies** use `PREFIX-UTron-MapName-Rnn.unr`: `MapName` is
descriptive, uses ASCII letters/digits/hyphens, and `Rnn` is a reviewed revision.
For example: `DOT-UTron-PlatformDuel-R01.unr`.

Historical originals keep their names and hashes. Do not bulk-rename them.
Record original -> curated copy, source SHA, revision SHA, intended game class,
and any local-map/teleporter/menu/rotation references. Update and test those
references together before publishing a rename. Do not rename `.ut2` into `.unr`.

| Product / ruleset | Formal prefix | Game-class association | Notes |
| --- | --- | --- | --- |
| UTron Arcade | `UTA-` | `UTron.UTronArcadeClassic` | Four environments; stage code in the name does not implement its rules |
| Arcade / Gridbugs | `UTA-GB-` | UTron Arcade environment contract | Example `UTA-GB-UTron-Hive-R01.unr` |
| Arcade / Tank Battle | `UTA-TK-` | UTron Arcade environment contract | Standalone legacy testing may use `UTron.TankGame`; not proof of arcade integration |
| Arcade / Lightcycles | `UTA-LC-` | UTron Arcade environment contract | Standalone legacy testing may use `UTron.LightCycleGame` |
| Arcade / MCP Battle | `UTA-MCP-` | UTron Arcade environment contract | Completion, lives and stage transition required |
| Discs of UTron Arcade | `DOT-` | `UTron.UTronDOT` | Platform-disc game, not every old DOT-prefixed file |
| UTron ReDigitized quest/adventure map | `RED-` | `UTron.UTronRedigitized` | Main/multiple/sidequest roles belong in metadata, not incompatible extra game classes |
| ReDigitized city/server hub | `HUB-` | `UTron.UTronHubGame` for noncombat hubs | Hub is a world/server role; combat-capable quest hubs must declare their actual rules explicitly |
| Legacy Deadly Disc Arena | `DDA-` | `UTron.UTronDDA` | Retained adaptation, outside the three primary product definitions |
| Legacy UTron Match | `UTM-` | `UTron.Tronmatch` | General legacy/adaptation combat |
| Jai-lai adaptation | `JL-` | Existing DOT-menu grouping pending a dedicated rules contract | Do not equate energy-ball play with the Discs arcade |
| Standalone cycle testing | `LC-` | `UTron.LightCycleGame` | Different from the integrated UTA-LC stage |
| Standalone tank testing | `TK-` | `UTron.TankGame` | Different from integrated UTA-TK stage |
| Retained team/CTF/Assault/Domination | `TDM-` / `CTF-` / `AS-` / `DOM-` | Record the actual reviewed legacy class in the manifest | No new game class is implied by this prefix decision |
| Intro/entry/logo/index support | `SYS-` | Actual boot/menu class or no playable rules | Never list as a playable quest or arcade arena |

**Implementation status:** this is the formal curation naming standard, not yet
a change to `MapPrefix`, menu discovery, `.int`, level defaults or server rotation.
Existing menus recognize legacy prefixes and would not discover all new names.
Do not deploy new curated names until the manifest/menu migration is complete.
Retain `DOT-` and other historical aliases for compatibility without assuming
their contents are correctly categorized.

## 2. Formal HUD/UI contract

Every gametype gets a distinct presentation profile, built on shared rendering
helpers where appropriate. A HUD profile name below is a design ID, **not a
claim that a corresponding UnrealScript class already exists**.

### Shared requirements

- Scale/layout from viewport dimensions; readable at 4:3, 16:9 and ultrawide.
  Keep center aim and critical interaction prompts unobstructed.
- Match server-authoritative state: health/energy, ammo, equipped item, score,
  lives, objectives and inventory. Do not invent client-only counters.
- Display held / thrown / returning / blocking disc states distinctly; show
  meaningful ammo/availability rather than disguising a missing weapon.
- Explicit inventory cycling/selection and discoverable fire/alt-fire controls.
- Shape/text/audio cues supplement team and hazard colors. Define safe flash,
  brightness and HUD scale settings; test visibility against dark/neon maps.
- Spectator, pause, dead/respawning and reconnect states must not show stale
  player inventory or quest data. Keep match UI separate from main menus.
- No duplicate radar/frame overlays, unrelated orders popups or blank textures.
- Developer status is visible while Dev Inventory is enabled; scores/progression
  from that session are not accepted as balance, competitive or quest evidence.

| HUD profile | Required unique information | Current-source reference, not certification |
| --- | --- | --- |
| `HUD-UTA` | Four-discipline selector/progress, stage name, stage score, total score, lives, game-over; Gridbug wave/time/I/O target, tank status/aim, cycle telemetry, MCP shield/objective as appropriate | `UTronHUD`, `ArcadeHiScoreBoard`, mode-specific cycle HUD |
| `HUD-DOT` | Platform/round context, disc aim/elevation/throw/return/deflect state, lives/score, opponent/round outcome | `UTronHUD`, `UTronDOTScoreBoard` |
| `HUD-RED` | Energy/health, equipped disc/tool, quest journal and tracked main/side objective, NPC interaction prompt, map/sector identity, I/O destination/connection feedback | `UTronHUD`; quest/ownership/transport integration still incomplete |
| `HUD-HUB` | City/sector and services, NPC/social interactions, server/port directory, route availability, arrival/safe-return feedback; omit misleading combat scoring | `UTronHubGame`; separate hub HUD profile required |
| `HUD-DDA` / `HUD-UTM` | Disc availability, health/energy, frags/round/time and kill/respawn feedback; team/score where applicable | `UTronHUD`, `UTronTeamHUD`, existing scoreboards |
| `HUD-JL` | Energy-ball held/in-flight/catch state, team/goal/volley score and match clock; different controls from disc combat | Existing jai-lai content needs a verified scoring contract |
| `HUD-LC` | Speed, turn/trail status, survival/round result, boost/brake and dismount availability; on foot show disc/baton inventory | `LightCycleHUD` and CyclePawn telemetry require integration review |
| `HUD-TK` | Vehicle state, turret/aim, weapon/ammo, health and battle outcome | Existing tank rules need validation |
| Legacy team/CTF/AS/DOM variants | Team objective, flag state / ordered assault objectives / control-point ownership respectively | Actual map/class manifest required; do not use a generic deathmatch scoreboard |

**Acceptance:** screenshots plus actual state transitions at 1024x768,
1920x1080, 2560x1440 and 3440x1440, with spectator/death/reconnect and two
clients. These are proposed QA configurations, not historical engine guarantees.

## 3. P0: restore Deadly Disc before expanding content

**Owner runtime report (2026-11-01):** current Deadly Disc does not display or
function correctly: textures, animations and controls are reported broken.
The owner identifies the supplied beta as working. This is a release-blocking
regression; earlier "guaranteed equipped" or "signature weapon complete" labels
must not override the observation.

Reference content:
`G:\utronarcadebeta1x\UTronArcadebeta1\UTronProject`.
Keep its launchers separate: the owner reports a historical executable-version
problem. Neither launcher was run in the prior audit.

### Restoration procedure

1. Reproduce both current and beta weapon behavior in separate copies of the
   same supported UT99 engine/settings/map context. Capture logs/video,
   selected renderer, handedness, current weapon/ammo and package hashes.
2. Inspect the beta's compiled DeadlyDisc, DiscFlying and mesh/texture/animation
   exports and dependencies; export legally held script/assets locally where
   necessary. Compare actual exported defaults with current source/binaries.
3. Trace mesh import, mesh sequences, texture slot binding, player/pickup/
   third-person meshes, draw scale/offset, view overlays, ammo, weapon selection,
   input/state-machine behavior and server authority. Identify the failing
   producer, not merely the pawn's equip fallback.
4. Repair current source/assets in isolation. Never replace all current packages
   with beta binaries: quest/menu/gameplay changes differ. Restore compatible
   behavior and provenance deliberately.
5. Compile the complete affected package graph; compare resulting exports;
   playtest solo and dedicated-server/two-client before deployment.

Source facts: `DeadlyDisc` is the weapon; `IdentityDisc` is a
`TournamentPickup`, not a substitute. `DiscAmmo` is the current declared ammo
class. Legacy `DiskAmmo` strings in DiscArena and both INT registrations have
been corrected to `DiscAmmo` in source. This addresses that lookup defect only,
not the reported texture/animation/control failure; binary deployment is pending.
`EnsureDeadlyDisc()` equips an item but does not prove correct textures,
animation, control or replication.

### Release gate

- Correct textured first-person, third-person, pickup and projectile presentation
  for supported handedness and renderers; no missing import/animation warnings.
- Select/idle/throw/return/catch/block transitions coherent and input responsive.
- 20 consecutive throw/return trials and 10 block/deflect trials per pilot;
  death with disc away, respawn, weapon switching and reconnect never strand it.
- No duplicate disc/inventory/ammo; normal default disc retained whether or not
  Dev Inventory is enabled.
- Dedicated server/two clients reproduce the same authoritative state. Beta
  comparison and owner playtest sign-off required before "restored" status.

### Follow-up native export/build diagnosis

Both owned packages were exported locally with UT99
`Editor.BatchExportCommandlet` in a disposable install. Their DeadlyDisc script
logic is unchanged apart from defaults/capitalization. The beta export includes
`PlayerViewMesh=LodMesh'UTron.Disc'` and `Mesh=LodMesh'UTron.Disc'`; the current
export lacks both bindings (the weapon parent defines neither). Current source
contains those defaults, but its required `Models\Disc_a.3d` and
`Models\Disc_d.3d` are absent. A full-source compiler attempt reproduced
DeadlyDisc mesh-origin/sequence warnings.

The similarly named `DeadlyDisc_a.3d` is **not** a valid replacement: its native
header reports 82 frames, whereas this weapon defines 201 frames, including
selection/catch/block sequences beyond frame 82. No compatible `Disc_a.3d`
was found as loose source in the initially searched trees. The installed UT99
batch exporter reports **no 3d exporter for LodMesh**; its zero-error footer
does not mean it recovered any mesh.

The full-source build also stops at missing `UTNLogo11` in UTronIntroHUD:
the project does not contain the sibling `UTronMenu\Textures` source path.
The logo is still a source-completeness blocker, not a reason to replace current
packages wholesale.

**Subsequent recovery:** local UE Viewer export recovered the compatible
201-frame Disc pair from the newer arcade beta, with tested restoration of
material slots compacted by the exporter. The separate opt-in `UTronRecovery`
package passed **194 native checks / 20 throw-return-block trials**, including
catch while another weapon is selected. A local client rendered textured disc/
arms and created the flying projectile on Fire release. Complete source rebuild,
multi-renderer/handedness and two-client acceptance remain unqualified.
See [recovery, installation and Jai-Lai findings](UTron_Beta_Disc_Recovery.md).

## 4. P0: LightCycle and cycle-baton inventory lifecycle

The LightCycle is a core UTron feature, not optional map decoration.

Required lifecycle:

```text
Mounted cycle
  -> explicit dismount: stop movement, seal trail, safely enter on-foot mode
  -> on-foot player retains DeadlyDisc and exactly one Cycle Baton
  -> select Cycle Baton + primary Fire
  -> server validates clearance/rules, mounts cycle, enters riding state
```

- The cycle baton is distinct from the Energy Stick/Guard Staff combat weapon.
  Do not rename one to mask the absent vehicle item.
- On-foot primary Fire with the disc selected still throws the disc. Remount
  only through the selected baton, not every weapon's Fire.
- No duplicate batons on repeated dismount; mounting must not destroy the
  player's other inventory. Define death/respawn and map-travel retention.
- Server validates the request and mounted/on-foot states; the client does not
  independently transform. A rejected mount leaves the player and inventory
  intact and communicates the reason.
- Obstructed, low-ceiling, invalid-zone, falling/dead and disallowed-stage
  mounting cases need explicit tests. Record the supported behavior.
- Define transition camera/mesh/skin/collision, speed, trail start/end, controls
  and HUD changes. Cycle travel/turn/trail/boost/brake behavior must remain correct.
- Test 20 dismount/baton-fire/remount cycles, all team appearances, death while
  mounted/on foot, reconnect and two-client replication.

### Implemented authority-side lifecycle (2026-11-01 follow-up)

`CycleBaton` is now a distinct TournamentWeapon-derived mount tool, not a renamed
GuardStaff or cycleMorph. Dismount runs on the server, grants one baton and the
default disc if absent, seals rather than destroys the active trail, restores
on-foot collision/scale/speed/skins, and selects the disc. Selecting the baton
and primary Fire requests an authoritative mount; disc Fire is not remount input.

Mount validates walking/alive/dry/nonhazardous state and collision/forward
clearance. It retains inventory, restores cycle collision/scale/speed, snaps a
cardinal heading and restarts the trail. Rejections notify the rider without
consuming the baton. `ExitCycle` is now **dismount-only**; `EnterCycle` explains
the baton control instead of bypassing it. Owner mode/location notifications
and replicated dismount state are wired; two-client behavior is not certified.

The on-foot appearance uses the actual `UTronPawns.flyn*t_*` textures rather than
the missing FlynnSkins path. The project server INI now includes `UTronPawns`.
The baton currently has a centered text input prompt, **not finished 3D artwork
or animations**. No rebuilt production UTron package has been deployed.

**Verified:** an isolated native package build and a bounded local UT99 server
fixture initially passed **181 checks across 20 mount/dismount cycles**; the
subsequent GuardStaff-derived baton placeholder passed **182 checks / 20 cycles**,
including actual mesh/material bindings. Tests cover
one-disc/one-baton invariants, unrelated inventory retention, floor height,
collision/scale/speed, resolved skins for all four teams, blocked/falling/dead/
dying-state rejection, shortcut rejection and trail sealing. Compilation had
0 errors and 17 pre-existing unused-local warnings; no object-resolution warnings.
The existing compiled DeadlyDisc still emits its known "No mesh" animation
warning in this fixture; the cycle pass is not a disc fix.

Reproduce with [Test-CycleLifecycle.ps1](../tools/Test-CycleLifecycle.ps1):

```powershell
.\tools\Test-CycleLifecycle.ps1 -EngineRoot G:\UnrealTournament -Workspace C:\UTronCycleQA-R01
```

Use a **new** external workspace. The runner copies dependencies, masks mesh/
texture reimport directives while retaining explicit object loads, compiles a
separate `UTronCycleCheck` package, runs the local server and stops only its own
process. Reports/logs stay in the workspace. It does not rebuild the full art
tree, change the installed engine, or certify client/HUD/artwork behavior.

## 5. UTron Dev Inventory

**Exact UI name:** `UTron Dev Inventory`.  
**Source prototype class:** `UTron.UTronDevInventory`.  
**Purpose:** opt-in weapons/pickups test loadout, never the default competitive,
arcade-scoring or RPG progression rules.

Required loadout: default DeadlyDisc, JaiLai, MPLP, EMP, Diffuser utility,
Energy Stick/Guard Staff and EnergyORB; approved inventory pickups and the cycle
baton once implemented. Spawn and respawn must retain the ordinary default
DeadlyDisc and avoid duplicates.

### Actual inventory mapping and outstanding blockers

| Requested item | Actual source | Implementation meaning |
| --- | --- | --- |
| Deadly Disc | `UTron.DeadlyDisc` / `UTron.DiscAmmo` | Default weapon; grant only if absent, initialize ammo/selection |
| Jai-lai / MPLP / EMP | `UTron.JaiLai`, `MPLP`, `EMP` | Existing weapon classes; presence does not certify firing |
| Energy Stick (Guard Staff) | `UTron.GuardStaff` | Owner's requested combat slot; `EnergyStick` is a separate legacy melee implementation, not a second compulsory duplicate |
| Energy Orb | `UTron.EnergyORB` | Existing **weapon**, not the health pickup described in the old guide |
| Diffuser | `UTron.diffuser` extends `tile` | Not inventory; inventing an unrelated defensive weapon is prohibited. A real inventory controller/tool and its use behavior must be designed/implemented |
| Cycle Baton | `UTron.CycleBaton` | Dedicated CyclePawn mount tool; authority-side fixture passed; final artwork/client qualification pending |
| Inventory pickup set | `PowerCycle`, `DMP`, `EMS`, `NMP`, `Mux`, `GridSnap`, `OmniBlock`, `overclocker`, `MPLPbooster`, `MPLPGuardmode`, `Flightator` | Concrete existing inventory classes; initialize HUD/docking and effect lifecycle, then test |
| Old-guide "Life Tile" / "Power Level" | No matching health/power inventory contract | `lifetile` is an environmental automaton, not a full-health item; document actual pickup behavior rather than spawning actors into Inventory |

Implementation must:

1. Run authoritatively, skip spectators/dead pawns, grant inventory-safe classes,
   log/notify any grant failure, retain the mutator chain and avoid duplicates.
2. Initialize weapon ammo and switching; give usable development ammo within
   each class's defined maximum, not infinite-ammo behavior by default.
3. Respect noncombat hub policy and mounted-cycle controls; use permitted test
   maps/rules, not a silent bypass of hub or arcade mechanics.
4. Register the exact label in both active `.int` registration surfaces. Ensure
   all custom `AddDefaultInventory` overrides actually invoke the mutator hook.
5. Integrate dockable pickups with the actual UTron HUD, test late HUD creation,
   respawn and client replication; inventory attachment alone does not activate
   health/boost/flight effects.
6. Treat Diffuser as a **pending slot**, not a successful grant. Grant the baton
   only to on-foot CyclePawn; normal combat pawns do not yet have a vehicle
   transformation contract.

The source prototype accompanying this decision exposes the existing loadout
through standard `ModifyPlayer` and an explicit development `mutate
UTronDevInventory` command. It does not yet claim full spawn-hook integration,
working Diffuser or full pickup HUD/effect behavior. Its follow-up conditionally
grants the new baton to on-foot CyclePawn. The command is development-only;
it reports the remaining pending integration rather than hiding it.

**Validation evidence:** `UTronDevInventory` and the corrected `DiscArena`
compiled as a separate
`UTronDevCheck` validation package against copied installed UT99/UTron binary
dependencies using `Editor.MakeCommandlet`: **0 errors, 0 warnings**.
This establishes prototype syntax/API compatibility only; it does not rebuild
the current UTron source tree or verify behavior. Existing live/beta packages
were not replaced. Do not deploy the updated INT registrations alone: the
current compiled UTron package does not yet contain the new class.

## 6. Current and next phases

### Current: UT99 core-gameplay restoration (P0)

1. Reproduce and restore DeadlyDisc against the beta reference.
2. Qualify the implemented LightCycle/baton lifecycle in solo and two-client
   play, complete baton artwork and on-foot/cycle HUD transitions.
3. Complete Dev Inventory, spawn hooks, usable Diffuser tool, pickup/HUD
   initialization and isolated package build.
4. Use the formal prefix/HUD contracts to drive tests, not to bulk-edit originals.

**Exit gate:** owner verifies textured/animated/controllable disc and dependable
cycle/baton in solo and two-client play; complete opt-in loadout survives
spawn/respawn without duplicates or policy bypass.

### Next: gametype HUD and curated vertical slices (P1)

1. Implement shared HUD helpers and the per-gametype profiles above.
2. Migrate prefix/menu/manifest/port references for curated copies only.
3. Produce one tested DOT arena and one LightCycle arena, then all four Arcade
   environment pilots with explicit scoring/lives/progression.
4. ReDigitized vertical slice: one quest map, one sidequest/NPC, one city hub and
   validated I/O route; per-player ownership, idempotent rewards and persistent
   handoff precede larger world expansion.

Then address full map-family repair, Living Grid fixes, clean-install release
qualification and provenance review. UT2004/UE5 expansion must not displace the
UT99 P0 restoration gate or inherit unsupported "complete" claims.
