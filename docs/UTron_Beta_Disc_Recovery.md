# Beta disc recovery and inventory asset findings

**Date:** 2026-11-01  
**Scope:** opt-in UT99 469c+ recovery package, not a complete beta replacement.

## Diagnosis and recovered baseline

The installed `UTron.DeadlyDisc` has no compiled `PlayerViewMesh`/`Mesh`.
Throwing depends on the attack animation's `AnimEnd` callback; without that
mesh/animation, the weapon can enter its throw state without creating a visible
projectile. The native test logged `BASELINE PlayerViewMesh=None`.

The requested archive folder is actually `UMOD\Beta test`. Its older package
exports `firstPerson`, not the newer `Disc`; its raw DeadlyDisc animation has
82 frames. It cannot satisfy the current weapon's 201-frame sequence contract.
The newer working reference at
`G:\utronarcadebeta1x\UTronArcadebeta1\UTronProject\System\UTron.u`
contains the required compiled mesh.

UE Viewer was downloaded from its [publisher](https://www.gildor.org/en/projects/umodel)
and run locally, with no asset uploads. Native UCC cannot export LodMesh to 3D
in this install; UE Viewer successfully recovered the mesh/data pair. Exact
source, exporter and output hashes are in
[asset-provenance.json](../UTronRecovery/asset-provenance.json).

Recovered resources:

- `Disc`: 201 frames; UE Viewer's vertex export expands the LOD representation
  to 724 vertices. Original select/idle/throw/catch/block sequences are retained.
- `DiscPickup` and `DiscProj`: **two** real frames, not three; recovery imports
  use their actual frame counts rather than accepting compiler clamping.
- `GuardStaff`: UTron-owned rod geometry, used as the Cycle Baton's static
  placeholder with the existing disc-metal material.

UE Viewer compacts material slots. Simply importing its output made the compiler
reject slots 1/2 and would break the weapon's team-skin bindings. The tested
[slot-restoration tool](../tools/restore_vertex_slots.py) restores `Disc` slots
`0->1, 1->2` and pickup/projectile slot `0->1` without changing geometry or UVs.
Recovered compatible Disc sources are also present in `UTron\Models` for the
eventual complete source rebuild. Archive originals were never edited.

## Implemented opt-in package

[UTronRecovery](../UTronRecovery) imports the recovered assets and registers
**UTron Beta Disc Restoration**.

- Binds meshes to the existing `UTron.DeadlyDisc` instances, preserving exact
  inventory-class identity and map imports. Does not mutate global class defaults.
- Uses a `DiscFlying` subclass with recovered projectile geometry, a guarded
  dedicated-server HUD access and a reference to the weapon that actually threw
  it. A return/catch no longer targets whichever unrelated weapon is currently
  selected. The corresponding source fix is also in `UTron\Classes\DiscFlying.uc`.
- Reinitializes selection once when repairing an already-created meshless disc;
  it does not repeatedly interrupt a working disc's fire/catch state.
- Repairs existing discs in any ruleset; this does not expand automatic
  weapon grants beyond the combat rulesets below.
- Covers legacy custom game classes that bypass `ModifyPlayer` with an
  authority-only, duplicate-free inventory check every 0.5 seconds.
- Grants the disc in UTron Arcade combat and Jai-Lai in DOT. Skips spectators,
  dead pawns, noncombat hubs and mounted cycles.
- Replicates a client binding helper and adds its package/dependencies to the
  network package map through UT99 469c+'s `bAddToPackageMap`.

This is deliberately a separate package: replacing all current UTron packages
with beta binaries would discard newer game/menu/quest work. The complete
source graph still has missing assets, including UTronIntroHUD logo sources.
The addon does not fix the full build or certify every gametype.

## Validation and remaining gates

- Recovery and regression packages: **0 compiler errors / 0 warnings**.
- **194 native checks / 20 throw-return-block trials**, including actual DOT
  Login, original inventory classes, sequence/material resolution, natural
  animation-driven projectile creation/movement, returning/catching, switching
  away from the throwing weapon, dead-player exclusion and duplicate-free
  live regrant. Trials start the match before throwing, so the engine's initial
  net-ready timeout does not restart the fixture mid-trial.
- An isolated local client rendered the textured first-person disc and arms.
  Simulated Fire press/release created `RestoredDiscFlying0` and entered
  `discaway`; its screenshots/logs are retained as session evidence.
- A separate native stock DeathMatch probe repaired an equipped meshless disc
  through the actual periodic repair path without granting the DOT Jai-Lai
  loadout. Its fixture is [DiscVisualOnlyTest.uc](../tools/unrealscript/DiscVisualOnlyTest.uc).
- Cycle placeholder: **182 native checks / 20 mount-dismount cycles**,
  including non-None baton mesh/material bindings and visible-weapon defaults.

Remaining: multiple renderers/handedness, third-person presentation, two-client
prediction/replication, real death/respawn/reconnect and deflection qualification,
baton screen framing/final artwork, HUD cleanup and owner sign-off.
Legacy game/HUD/skin warnings remain explicitly recorded; the patched projectile
has no `Accessed None` warnings in its native regression. No "perfect" or
complete-release certification is implied.

## Install and use

The validated delivery adds only `UTronRecovery.u`, `UTronRecovery.int` and
`Launch_UTron_JaiLai_Restored.bat` to the installed engine's System directory.
Original `.u`, maps, INIs and archive resources are not overwritten.
The final installed/repository addon SHA-256 is
`23421F63CE442DD2D397965EB6E3F9E4518F887C3D9F77F75E683C6310148594`;
the 194-check regression and local-client proof both used these bytes.

**Restart the game**, then choose **UTron Beta Disc Restoration** in Mutators,
or run the installed restored Jai-Lai launcher. It explicitly selects the
reported Jai-Lai map, `UTron.UTronDOT` and the restoration mutator.
An already-running match cannot use a newly installed package automatically.
For the disc, **press and release primary Fire** to throw; hold AltFire to
block while held or guide it while away, according to the inherited beta logic.

Rebuild/test/install from a **new external workspace**:

```powershell
.\tools\Test-DiscRecovery.ps1 -Workspace 'C:\UTronValidation\Disc-R01'
.\tools\Install-DiscRecovery.ps1 -TestWorkspace 'C:\UTronValidation\Disc-R01'
```

The installer checks the current source, tested baseline and compiled delivery
hashes, and refuses to overwrite different existing recovery deliveries.
To update an explicitly identified earlier addon, provide `-ReplacePackageHash`
with its exact SHA-256; only that addon package may be replaced, and its prior
bytes are backed up in the test workspace first. This never replaces `UTron.u`.
For rollback, disable the mutator and use the original launcher. Original
packages remain unchanged; remove only these three explicitly named addon files
when no game/editor process is using them.

## Jai-Lai and baton catalogue findings

The [managed catalogue](UTron_Resource_Catalogue.md) indexes project/archive and
installed UT99 resources, with hash variants and container coverage.
Jai-Lai's compiled mesh is present, but native `HasAnim('Attack1')` and
`HasAnim('Catch1')` return **False**. The recovery mutator explicitly reports this
when granting the weapon; possession is not proof of working throwing/catching.

Catalogue results identify `JaiLaiAnims` candidates across three package hashes,
but no loose Jai-Lai PSA source. UE Viewer exports its skeletal mesh to PSK,
but the inspected newer beta Animation export emits no PSA. ZIP-member PSA
examples found so far are unrelated; unsupported/corrupt containers remain
inspection-pending/error records, not evidence that no source exists anywhere.
Next: compare the candidate animation payloads and inspect pending containers
before selecting a compatible animation source.
The recovered skeletal source candidate is now
[`UTron\Models\JaiLai.PSK`](../UTron/Models/JaiLai.PSK), with its own
[provenance](../UTron/Models/JaiLai-recovery.json). This restores a model input,
not the missing animation input or weapon behavior. A separate native skeletal
model import compiled with zero errors/warnings; this does not supply or certify
attack/catch animation sequences.

For the Cycle Baton, existing UTron GuardStaff geometry is the selected
placeholder, not a renamed melee weapon. A separate archive `stick_a.3d` has
302 frames and remains a candidate pending sequence/texture review. Stock UT99
alternatives verified in native object lists include `UnrealShare.Flashl`
and `UnrealI.BigFlash` cylindrical pickup meshes; neither provides the desired
animated first-person baton presentation by itself. They are reference
candidates rather than copied assets.
The current source baton has no damage behavior; selected primary Fire still
requests mounting through the existing authority/clearance contract.
