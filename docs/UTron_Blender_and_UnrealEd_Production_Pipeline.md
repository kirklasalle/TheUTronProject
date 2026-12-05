# UTron Production Pipeline: Blender & UnrealEd Automation for UT99 (469e/469f) and UT2004 (v3374)

**Document Version:** 1.0  
**Target Engines:** Unreal Engine 1 (*UT99/GOTY* OldUnreal 469e & 469f, UnrealEd 2.2) & Unreal Engine 2.5 (*UT2004* OldUnreal Patch 3374, UnrealEd 3.0)  
**Companion Systems:** `G:\UnrealTournament2004\AgentHarness` (`UAH v1.0.0`), `G:\UnrealTournament2004\AgentBridge` (`UnrealEdController`), `UCC.exe`, Headless Blender (`blender --background --python`)

---

## 1. Executive Architecture: Headless Blender + UnrealEd Automation

Unlike Unreal Engine 5.x (which embeds a native Python interpreter and exposes a live UDP/HTTP Python Remote Execution socket on port `30010`), **UE1 (UT99)** and **UE2.5 (UT2004)** expose **two deterministic automation channels** that replicate 100% of an automated UE5 production workflow when paired with headless **Blender**:

1. **Headless Asset Compile Pipeline (`Blender CLI` $\to$ `UCC.exe`):**
   - `blender --background --python <export_script.py>` builds procedural/kitbashed 3D meshes, bakes collision hulls, assigns material slots/UVs, and exports native engine formats (`.3d`, `.psk/.psa`, `.obj`, `.fbx`, `.ase`, or `.t3d`).
   - `UCC.exe make` compiles `#exec MESH IMPORT` / `#exec TEXTURE IMPORT` / `.u` code packages cleanly in isolated build sandboxes (zero manual clicking).
2. **Live UnrealEd Command-Bar Automation (`AgentBridge` / `AgentHarness`):**
   - Already built in `G:\UnrealTournament2004\AgentBridge\unrealed_controller.py` and `G:\UnrealTournament2004\AgentHarness\`: discovers active `UnrealEd.exe` windows via Win32 enumeration, writes multi-line UnrealEd command batches to `System\AgentExec.txt`, injects `EXEC "AgentExec.txt"` directly into the UnrealEd Command Bar edit control (`WM_SETTEXT` + `WM_KEYDOWN`/`PostMessage`), tracks `Progress` dialogs for asynchronous `MAP REBUILD` / `LIGHT APPLY` / `PATHS BUILD` jobs, and captures viewport screenshots for visual verification.
   - Because **UnrealEd 2.2 (UT99 469e/469f)** and **UnrealEd 3.0 (UT2004 3374)** both accept batch `EXEC` commands for `OBJ LOAD`, `STATICMESH IMPORT`, `TEXTURE IMPORT`, `MAP IMPORT`, `BRUSH IMPORT`, `OBJ SAVE`, `MAP REBUILD`, `LIGHT APPLY`, and `PATHS BUILD`, an AI agent or Python orchestrator can drive end-to-end **Blender $\to$ StaticMesh/SkeletalMesh/CSG $\to$ UnrealEd $\to$ `.usx`/`.ukx`/`.ut2`/`.unr`** without hand-clicking dialogs.

```mermaid
flowchart LR
    B["Blender (Headless CLI Python)"] -->|".3d / .psk+.psa / .fbx / .obj (UT99)"| U1["UCC.exe make / UnrealEd 2.2"]
    B -->|".ase / .obj (v3374) / .psk+.psa / .t3d (UT2004)"| U2["UnrealEd 3.0 Command Bar (EXEC)"]
    H["AgentHarness / AgentBridge (Win32 IPC + EXEC)"] -->|"MAP NEW / OBJ LOAD / STATICMESH IMPORT / REBUILD"| U1
    H -->|"MAP IMPORT / PATHS BUILD / FLUSH"| U2
    U1 -->|".u / .utx / .unr"| G1["UT99 469e / 469f"]
    U2 -->|".usx / .ukx / .utx / .ut2"| G2["UT2004 v3374"]
```

> **Local Environment Note:** On the current workstation (`G:\UnrealTournament` at **469e** and `G:\UnrealTournament2004` at **UT2004 Build 3374**, along with `AgentHarness` and `AgentBridge`), `blender.exe` is not currently on system `PATH` or default `Program Files`. Once Blender (4.x LTS or 3.6 LTS) is installed or pointed via an environment variable (`$env:BLENDER_EXE = "C:\Path\To\blender.exe"`), headless batch exports drop straight into this pipeline.

---

## 2. Coordinate Systems, Scale & Grid Physics (Blender $\leftrightarrow$ UE1 / UE2.5)

Getting scale and axes right upfront prevents flipped normals, crooked vehicles, and off-grid BSP leaks.

| Property | Blender Standard | UE1 (UT99) | UE2.5 (UT2004) |
|---|---|---|---|
| **Handedness** | Right-handed (`+X` Right, `+Y` Forward, `+Z` Up) | Left-handed (`+X` Forward, `+Y` Right, `+Z` Up) | Left-handed (`+X` Forward, `+Y` Right, `+Z` Up) |
| **Scale Conversion** | `1 Blender unit = 1 m` (if modeled in metric) **OR** `1 Blender unit = 1 UU` (recommended for brushes/props) | **`52.5 UU ≈ 1 m`** (`1 UU ≈ 1.905 cm`, `16 UU ≈ 1 ft`) | **`52.5 UU ≈ 1 m`** (`1 UU ≈ 1.905 cm`, `16 UU ≈ 1 ft`) |
| **Player Capsule (Standing)** | `~1.83 m` tall | Height **`78 UU`** (`CollisionHeight=39`), Diameter **`34 UU`** (`CollisionRadius=17`) | Height **`88 UU`** (`CollisionHeight=44`), Diameter **`50 UU`** (`CollisionRadius=25`) |
| **Vehicle / Ceiling Clearances** | Light Cycle / Tank clearance | Corridors `>= 256 UU`, Ceilings `>= 384 UU`, Tank bays `>= 512 UU` | Onslaught roads `>= 768 UU`, Ceiling `>= 768–1024 UU` |
| **Grid Snapping** | Metric / Unit increment | **Mandatory power-of-two grid:** `16, 32, 64, 128, 256, 512, 1024, 2048` | StaticMeshes freeform; BSP shell snapped to `16–256` |

### Golden Export Orientation Rule
- For **Blender modeled directly in Unreal Units (`1 BU = 1 UU`)**: face the front of Light Cycles, Recognizers, Tanks, and Weapons toward **`+X`** (`Forward`), with **`+Z` Up** and **`+Y` Right** (or export with `Forward=+X, Up=+Z` in Blender exporters) and apply all transforms (`Ctrl+A` $\to$ *Rotation & Scale*, ensuring positive determinants cleanly oriented outward) before export.

---

## 3. UT99 / GOTY Pipeline (OldUnreal 469e & 469f — UnrealEd 2.2)

### 3.1 Vertex Meshes (`_d.3d` + `_a.3d`) vs Skeletal Meshes (`.psk`/`.psa`)
UT99 supports two compile-time mesh formats via `#exec`:

1. **UE1 James Vertex Meshes (`_d.3d` data + `_a.3d` animation):**
   - Used by existing UTron models (`Disc_d.3d`/`_a.3d`, `LightCycle`, `panel_lead`).
   - **Hard Quantization Limits:** UV coordinates pack into integers `0..255` (`1 byte`), and frame vertex positions pack tightly into quantized fixed-point fields (`32-bit` packed `X/Y/Z`). Always scale models near maximum dynamic range *before* exporting and shrink back with `#exec MESHMAP SCALE MESHMAP=<name> X=0.1 Y=0.1 Z=0.2` to minimize vertex wobble ("swimming vertices").
   - **Triangle Windings:** Export clockwise/counter-clockwise consistently; validate backfaces (`Recalculate Outside`) in Blender Edit Mode.
2. **UE1 Skeletal Meshes (`.psk` + `.psa` via `io_scene_psk_psa`):**
   - Fully supported in **436 / 469e / 469f** via `#exec MESH MODELIMPORT` + `#exec ANIM IMPORT`.
   - Solves UE1 vertex wobble completely for articulated robots, Characters (Tron, Sark, Guard, Flynn), articulated Tanks/turrets, and 1st-person Cycle arms/cockpits!
   - **LOD & Morph Warning:** Keep skeletal polycounts reasonable (`600–2,500 tris` for 469e netplay) and assign distinct Blender Material Slots in exact ascending order (`NUM=0, 1, 2...` in `#exec MESHMAP SETTEXTURE`).

### 3.2 OldUnreal 469f Modern Mesh & Asset Enhancements
Upgrading an editing/build sandbox to **OldUnreal 469f** unlocks direct editor & commandlet features that slash iteration time vs 469e:
- **Direct Modern Imports in UnrealEd 2.2:** Native **`.fbx`**, **`.obj`**, **`.glb`**, **`.smd`**, **`.md5`**, and **`.md2`** import/export straight into UnrealEd (no legacy MilkShape or intermediate `.3d` converters needed for static/skeletal iteration).
- **Per-Mesh Collision Support & Texture Merging:** Cleaner mesh bounds/collision hulls and `ucc texturemerger` workflows for merging high-resolution diffuse/detail layers cleanly.
- **Compatibility Rule:** Compile distribution `.u`/`.utx`/`.unr` packages with canonical formats (`#exec` `.3d`/`.psk` + DXT/P8 textures) so maps and packages still run smoothly on **469e** players!

### 3.3 Manifold BSP / CSG Brush Synthesis from Blender (`.t3d`)
UE1 (`UT99`) renders world geometry using **CSG (Constructive Solid Geometry) + BSP**:
- **Never export high-poly Subsurf/Bevel organic geometry as CSG brushes!** High-vertex brushes trigger BSP cuts, *Hall of Mirrors (HOM)* artifacts, and invisible collision planes.
- Keep each exported `.t3d` brush **strictly manifold, convex where possible, low-poly, and vertex-snapped to integer coordinates**.
- Use **Semisolid** flags on non-occluding neon trim pillars/ribs (`PolyFlags` / brush solidity) and **Zoning** (`ZonePortal` sheets dividing city sectors/tunnels) to keep frame times crisp and BSP node counts low.

### 3.4 UE1 Textures (`.utx`) & High-Res DDS Pipeline
- **Stock Compat / Masking:** Classic `#exec TEXTURE IMPORT` uses 8-bit indexed **`.pcx`** or **`.bmp`** (`256×256`, `512×512`, `1024×1024`, dimensions strictly powers of 2). Reserve **palette index `0`** exclusively for `FLAGS=2` masked/transparent alpha pixels!
- **OldUnreal 469e/469f High-Res:** `D3D9Drv`/`D3D11Drv`/`OpenGLDrv`/`XOpenGLDrv` natively support **24/32-bit TGA/PNG** imports and **DXT1 / DXT3 / DXT5 / BC7 `.dds`** textures in `.utx` packages, preserving razor-sharp Tron circuit gridlines and alpha emissive glow panels without 8-bit palette banding.

---

## 4. UT2004 Pipeline (UE2.5 / OldUnreal Patch 3374 — UnrealEd 3.0) — World-Class Mastery

**UT2004 (`Build 3374`)** represents a generational leap over UT99: **BSP stops being your visual modeler** and becomes a coarse enclosing shell, while **80–90% of rendered geometry moves onto GPU-batched Static Meshes (`.usx`) and Skeletal/Vehicle Meshes (`.ukx`)**.

### 4.1 The UE2.5 Rendering Architecture (StaticMesh vs BSP + AntiPortals)
1. **Subtractive BSP Shell:** Carve the outer room/skybox enclosure and major flat floorplates on a **coarse `64–256 UU` grid**.
2. **Hardware-Instanced Static Meshes (`.usx`):** Build all modular cyber-architecture—I/O Tower ribs, glowing data conduits, Light Cycle curved ramps, Disc arena cantilevered rings, city skyscrapers, and Recognizer docking bays—once in Blender, import into `.usx`, and **instance repeatedly** (`bStaticLighting`, vertex-lit or projector-lit). Because the GPU caches the vertex buffer, instancing 200 neon ribs costs a fraction of 1 complex BSP brush and **never produces BSP holes**.
3. **Occlusion (`ZonePortal` + `AntiPortalActor`):** Inside city hubs (such as `UTronHubGame` / *UTron Redigitized* sectors), place **`AntiPortalActor`** convex blockers inside solid building cores so UnrealEd hides entire rear city blocks in software before sending draw calls to D3D9!

### 4.2 Static Meshes (`.usx`): Blender $\to$ `.ase` & Native `.obj` (OldUnreal v3374)
OldUnreal **Patch 3374** (installed at `G:\UnrealTournament2004`) adds **native `.obj` + `.ase` Static Mesh import** directly inside UnrealEd 3.0!

#### Best-Practice Exporter Choice
| Format | Strengths in UT2004 (v3374) | When to Use |
|---|---|---|
| **`.ase` (ASCII Scene Export)** | Multi-UV channels (UV0 diffuse + UV1 light/mask), explicit smoothing groups, per-vertex RGBA colors (`alpha` for vertex blending!), multiple material IDs | Hero architecture, multi-layered neon cyber walls, vertex-colored terrain props |
| **`.obj` (Wavefront OBJ — New in v3374)** | Built directly into stock Blender `File -> Export -> Wavefront (.obj)` (zero addons needed); clean materials (`usemtl`) + smoothing + UVs | Fast architectural kitbashing, trims, platforms, props, rapid AI/agent loops |

#### Built-In Custom Convex Collision (`MCDCX_*`)
UnrealEd 3.0 automatically builds exact multi-convex Karma collision hulls when exported in the **same `.ase`/`.obj` file** as sibling mesh objects prefixed with **`MCDCX_`**:
- Example: Your visual bridge mesh is `NeonBridge_01`, and 3 simple box/wedge primitives covering the deck and guardrails are named `MCDCX_NeonBridge_01_00`, `MCDCX_NeonBridge_01_01`, `MCDCX_NeonBridge_01_02` (each **strictly convex**, closed, no overlapping faces).
- During `STATICMESH IMPORT` in UnrealEd 3.0, Unreal strips `MCDCX_*` from visual rendering and converts them into ultra-fast collision hulls so Light Cycles and Identity Discs never snag on decorative polygon edges!

#### Headless UnrealEd 3.0 Batch Command Syntax
UnrealEd 3.0's command bar (driven by `AgentBridge\unrealed_controller.py`) imports Static Meshes non-interactively:
```text
STATICMESH IMPORT FILE="D:\Assets\UTron2004\Export\NeonBridge.obj" PACKAGE="UTron2004SM" GROUP="Architecture" NAME="NeonBridge_01"
OBJ SAVE PACKAGE="UTron2004SM" FILE="..\StaticMeshes\UTron2004SM.usx"
```

### 4.3 Skeletal Meshes, Vehicles & Karma Physics (`.ukx` + `.ka`)
**OldUnreal Patch 3374** specifically fixed the notorious UnrealEd skeletal mesh import crash (Issue `#115`) and undocked mesh browser stability bugs, making automated `.ukx` iteration rock-solid.

#### Exporter: Blender `io_scene_psk_psa`
1. **Armature Rules in Blender:**
   - Single root bone at `(0,0,0)` (`Root` or `Bip01`) with scale `(1,1,1)` applied (`Ctrl+A`).
   - Only deform bones need weights; max **`4` bone influences per vertex** (normalize weights cleanly in Blender).
   - Export **`<Name>.psk`** (bind-pose mesh + skeleton + material IDs) and **`<Name>.psa`** (named `AnimSequence` actions matching `PlayAnim` / `#exec ANIM SEQUENCE` names in `UTron2004`).
2. **Vehicles (`UTronLightCycle`, `UTronTank`, `UTronRecognizer`, `UTronDigitizedSportsCar`):**
   - UT2004 `SVehicle` / `ONSWheeledCraft` / `ONSHoverBike` classes bind wheels, thrusters, turrets, and exhaust sockets directly to **named bones** inside the `.psk`:
     - **`UTronDigitizedSportsCar`** (*Tron Re-Digitized* *Apex Digitron*): Expose `Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR`, `Chassis`, `DriverPos` socket bone so `SVehicleWheel` suspension + steering turn cleanly in UnrealScript.
     - **`UTronTank`**: Separate `Chassis`, `Turret` (`YawBone`), and `Barrel` (`PitchBone`) in the Armature so `AimAt()` rotates turret/barrel independently in netplay!
     - **`UTronLightCycle`**: Front/rear wheel hub bones + rider mount bone + tail trail emitter socket (`TrailOrigin`) so `UTronLightCycle` trail ribbon spawns flush against the rear cowling.
3. **Karma Ragdoll & Vehicle Physics (`KarmaData/*.ka`):**
   - For character ragdolls and multi-body vehicles, configure simple spheres/boxes per bone in **KAt (Karma Authoring Tool)** or reference existing `UT2004/KarmaData/*.ka` templates (`ONS` vehicles, `Human.ka`) by exact matching bone names (`UnrealEd` $\to$ `KParams`).

### 4.4 Tron Neon Shader Graph Architecture in UT2004 (`.utx`)
Unlike UT99's single flat texture + `STY_Translucent` / `DetailTexture`, **UnrealEd 3.0's Material System** creates true glowing *TRON* aesthetics **without custom HLSL shaders**:
- **Material `Shader` Node (Core Pattern for Cycles, Tanks, Suits & Walls):**
  - **`Diffuse`**: Dark obsidian/gunmetal metallic base (`#080C14`) with crisp panel seams (`DXT1`).
  - **`SelfIllumination`**: Bright cyan (`#00F0FF`), arcade orange/red (`#FF2A00`), or program gold neon circuit mask (`DXT1` or **`TexPanner`** / **`TexOscillator`** for animated data streams along circuits!).
  - **`SelfIlluminationMask`**: Black/white mask isolating *only* the circuit lines (`#FFFFFF` = 100% unlit neon glow even in pitch-black shadows; `#000000` = dark metal shaded by dynamic/static level lights!).
  - **`Specular` / `SpecularityMask`**: `Cubemap` (`EnvMap`) + subtle specular mask for glossy obsidian glass floors (`mirror`-like digital grid look at tiny GPU cost!).
- **Additive Volumetric Beams & Trails (`FinalBlend`):**
  - Wrap I/O Tower vertical beams and Light Cycle walls in **`FinalBlend`** (`FrameBufferBlending = FB_Brighten`, `TwoSided = True`, `ZWrite = False`) driven by a scrolling `TexPanner` alpha gradient.
- **Dynamic Projected Circuit Decals (`Projector`):**
  - Cast crisp glowing Tron floor logos and target reticles across Static Meshes + Terrain simultaneously using UT2004 **`Projector`** actors.

### 4.5 Outdoor Worlds, Cutscenes & Bot/Vehicle AI
- **Terrain (`TerrainInfo` + `G16`):** Sculpt *Digital Outlands* (`DM-UTron-MesaSimulation` port) or canyon sectors in Blender using a plane + Multires/Displacement, bake a **16-bit grayscale heightmap (`G16` `.bmp`/`.r16`, `256×256` or `512×512`)**, and import into UT2004 **`TerrainInfo`** with 4–6 splat-alpha weight layers!
- **Matinee Cutscenes (`SceneManager`):** Author *UTron Redigitized* story intro/digitizer sequences via **`SceneManager`** + `InterpolationPoint`s (`SubActionGameSpeed`, `SubActionFOV`, `SubActionFade`) triggering `UTronAIMLBridge` character dialogue and portable digitizer FX!
- **AI Navigation Networks:** Combine `PathNode`, `JumpPad` (`UTJumpPad`), `RoadPathNode` (for *Apex Digitron* / Tank lanes), `FlyingPathNode` (for patrolling `UTronRecognizer`s), and `AssaultPath` (`MCP Barrier` / *Redigitized* objective attack routes).

---

## 5. End-to-End Autonomous Agent Loop & Ready-to-Use Boilerplate

### 5.1 Headless Blender Python Exporter (`export_utron_asset.py`)
Run via: `"$env:BLENDER_EXE" --background scene.blend --python export_utron_asset.py -- --out D:\Assets\Export --name UTronNeonPillar --format OBJ`

```python
import argparse
import os
import sys
import bpy

def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", required=True)
    parser.add_argument("--name", required=True)
    parser.add_argument("--format", choices=["OBJ", "FBX"], default="OBJ")
    args = parser.parse_args(argv)

    os.makedirs(args.out, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")

    # Select exportable mesh objects + optional MCDCX_* collision hulls
    targets = [
        o for o in bpy.context.scene.objects
        if o.type == "MESH" and (o.name == args.name or o.name.startswith(f"MCDCX_{args.name}"))
    ]
    if not targets:
        raise RuntimeError(f"No mesh objects found for {args.name}")

    for obj in targets:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = targets[0]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

    if args.format == "OBJ":
        out_path = os.path.join(args.out, f"{args.name}.obj")
        bpy.ops.wm.obj_export(
            filepath=out_path,
            export_selected_objects=True,
            export_triangulated_mesh=True,
            export_materials=True,
            export_uv=True,
            export_normals=True,
            forward_axis="X",
            up_axis="Z",
        )
    else:
        out_path = os.path.join(args.out, f"{args.name}.fbx")
        bpy.ops.export_scene.fbx(
            filepath=out_path,
            use_selection=True,
            apply_unit_scale=True,
            axis_forward="X",
            axis_up="Z",
            mesh_smooth_type="FACE",
        )
    print(f"Exported: {out_path}")

if __name__ == "__main__":
    main()
```

### 5.2 Automated UnrealEd 3.0 / `AgentBridge` Command Batch (`AgentExec.txt`)
Dispatch directly via `UnrealEdController.execute_batch(...)` (`G:\UnrealTournament2004\AgentBridge\unrealed_controller.py`):
```text
OBJ LOAD FILE="..\Textures\tron.utx" PACKAGE=tron
TEXTURE IMPORT FILE="D:\Assets\Export\T_NeonCircuit_D.tga" NAME="T_NeonCircuit_D" PACKAGE="UTron2004TX" GROUP="Architecture" MIPS=1
TEXTURE IMPORT FILE="D:\Assets\Export\T_NeonCircuit_Mask.tga" NAME="T_NeonCircuit_Mask" PACKAGE="UTron2004TX" GROUP="Architecture" MIPS=1
STATICMESH IMPORT FILE="D:\Assets\Export\UTronNeonPillar.obj" PACKAGE="UTron2004SM" GROUP="Architecture" NAME="UTronNeonPillar"
OBJ SAVE PACKAGE="UTron2004TX" FILE="..\Textures\UTron2004TX.utx"
OBJ SAVE PACKAGE="UTron2004SM" FILE="..\StaticMeshes\UTron2004SM.usx"
MAP NEW
ACTOR ADD CLASS=Engine.ZoneInfo X=0 Y=0 Z=0
ACTOR ADD CLASS=Engine.StaticMeshActor X=0 Y=0 Z=-128 STATICMESH=StaticMesh'UTron2004SM.Architecture.UTronNeonPillar'
MAP REBUILD
LIGHT APPLY
PATHS BUILD
FLUSH
```

### 5.3 Wiring into `G:\UnrealTournament2004\AgentHarness`
To unlock full automated **UT2004 + UTron2004** level synthesis inside Kirk's existing **Unreal Agent Harness (`UAH v1.0.0`)**:
1. Add a `ut2004_utron` profile entry to `G:\UnrealTournament2004\AgentHarness\config\engine_profiles.json` pointing `root_dir` to `G:\UnrealTournament2004`, `editor_args` to `INI=UT2004.ini`, and `signature_classes` to `UTron2004.UTronLightCycle`, `UTron2004.UTronTank`, `UTron2004.UTronRecognizer`, `UTron2004.UTronDigitizedSportsCar`, `UTron2004.UTronIdentityDiscPickup`, `UTron2004.UTronIOPort`, and `UTron2004.UTronLifeTile`.
2. Add a `ui/palette_ut2004_utron.py` quick-action palette reusing `FormulaEngine` templates (`StaticMesh` instanced neon hubs, `RoadPathNode` raceways for the *Apex Digitron*, and *MCP Command Center* assault objectives) plus a pre-export hook calling headless `blender --background --python` whenever new modular kit pieces are requested.
3. Combine with `tools\Test-FullBuild2004.ps1` (`UCC.exe make` + `UCC.exe exportcache`) after any UnrealScript changes so code (`.u`/`.ucl`), meshes (`.usx`/`.ukx`), shaders (`.utx`), and maps (`.ut2`) stay in deterministic 1-command parity!
