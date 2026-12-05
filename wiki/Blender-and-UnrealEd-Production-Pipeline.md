# Blender & UnrealEd Production Pipeline (UT99 469e/469f & UT2004 v3374)

Full engineering guide: [`docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md`](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/UTron_Blender_and_UnrealEd_Production_Pipeline.md)

---

## 1. Dual-Channel Automation Architecture

Modern workflows pairing **Blender** with **UT99** (UnrealEd 2.2) and **UT2004** (UnrealEd 3.0) match UE5 automation capability through two deterministic channels:

1. **Headless Blender CLI $\to$ `UCC.exe`:** `blender --background scene.blend --python export_utron_asset.py` exports geometry/rigs/collision hulls cleanly into `.3d`, `.psk/.psa`, `.ase`, `.obj`, `.fbx`, or `.t3d`, followed by `UCC.exe make` / `exportcache`.
2. **Live Win32 Command-Bar Injection (`Unreal Agent Harness` / `AgentBridge`):** Enumerates `UnrealEd.exe` Win32 handles, writes command batches to `System\AgentExec.txt`, injects `EXEC "AgentExec.txt"` directly into the UnrealEd Command Bar, and monitors `Progress` dialogs across asynchronous `MAP REBUILD`, `LIGHT APPLY`, and `PATHS BUILD` jobs.

---

## 2. Coordinate & Scale Standards

- **Unit Scale:** `1 Unreal Unit (UU) ≈ 1.905 cm` (`52.5 UU ≈ 1 m`; `16 UU ≈ 1 ft`).
- **Orientation:** Blender models intended for direct `1 BU = 1 UU` export should face **`+X` Forward, `+Y` Right, `+Z` Up** (or match exporter axis mapping) with rotation and scale applied (`Ctrl+A`).
- **Character Capsules:** UT99 Pawn = `78 × 34 UU` (`CollisionHeight=39, CollisionRadius=17`); UT2004 `xPawn` = `88 × 50 UU`. Keep UT99 BSP brushes strictly on a power-of-two grid (`16..2048 UU`).

---

## 3. Target-Specific Asset Pipelines

### UT99 / GOTY (OldUnreal 469e & 469f)
- **Vertex Meshes (`_d.3d` / `_a.3d`):** Quantized UVs (`0..255`) and vertex bounds — model large and scale down via `#exec MESHMAP SCALE`.
- **Skeletal Meshes (`.psk` / `.psa`):** Export via Blender `io_scene_psk_psa` and import via `#exec MESH MODELIMPORT` — removes vertex swimming for articulated characters and 1st-person hands.
- **OldUnreal 469f Advantages:** Direct native **`.fbx`**, **`.obj`**, **`.glb`**, **`.smd`**, and **`.md5`** support in UnrealEd 2.2 plus `ucc texturemerger` and DXT/BC7 `.dds` support.

### UT2004 (OldUnreal Patch 3374 — UnrealEd 3.0)
- **80–90% Static Meshes (`.usx`) + Minimal BSP Shell:** Replace complex BSP trim with GPU-instanced Static Meshes + `AntiPortalActor` occlusion in City Hubs.
- **`.ase` & Native `.obj` (v3374):** Patch 3374 adds native `.obj` StaticMesh import directly alongside `.ase`. Bundle convex **`MCDCX_<MeshName>_00`** Karma collision primitives in the same file.
- **Vehicles & Skeletal Meshes (`.ukx` + `.ka`):** Export rigged `UTronLightCycle`, `UTronTank`, `UTronRecognizer`, and `UTronDigitizedSportsCar` armatures via `io_scene_psk_psa` (benefiting from Patch 3374's `#115` skeletal import crash fix).
- **Tron Neon `Shader` Materials (`.utx`):** Combine a dark metal `Diffuse`, glowing cyan/orange/gold `SelfIllumination` (or scrolling `TexPanner`), and crisp `SelfIlluminationMask`, plus `FinalBlend` (`FB_Brighten`) volumetric beams and `Projector` floor decals.
