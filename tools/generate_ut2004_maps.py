"""
UTron 2004 Map Generator (Phase 5)
Synthesizes complete, playable Unreal Tournament 2004 T3D level architectures:
  1. JL-JaiLaiColosseum.t3d (Dedicated Jai-Lai Arena with parabolic walls, living floor, and goal rings)
  2. DOT-DiscsOfTron2004.t3d (Elevated pedestal colosseum with deflector plates and identity discs)
  3. ONS-GameGrid2004.t3d (Massive 8192x8192 vehicle grid for Light Cycles and Digitized Sports Cars)
"""

import os
import math
from pathlib import Path


def generate_box_brush(name: str, x: float, y: float, z: float, dx: float, dy: float, dz: float, flags: int = 0, csg_oper: str = "CSG_Subtract") -> str:
    """Generates standard Unreal T3D box brush polygon list."""
    hx, hy, hz = dx / 2.0, dy / 2.0, dz / 2.0
    return f"""Begin Actor Class=Brush Name={name}
    CsgOper={csg_oper}
    PolyFlags={flags}
    Begin Brush Name={name}_Brush
        Begin PolyList
            Begin Polygon Flags={flags}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z-hz:.1f}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z-hz:.1f}
            End Polygon
            Begin Polygon Flags={flags}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z+hz:.1f}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z+hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z+hz:.1f}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z+hz:.1f}
            End Polygon
            Begin Polygon Flags={flags}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z+hz:.1f}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z+hz:.1f}
            End Polygon
            Begin Polygon Flags={flags}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z-hz:.1f}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z+hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z+hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z-hz:.1f}
            End Polygon
            Begin Polygon Flags={flags}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z-hz:.1f}
                Vertex   {x-hx:.1f},{y-hy:.1f},{z+hz:.1f}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z+hz:.1f}
                Vertex   {x-hx:.1f},{y+hy:.1f},{z-hz:.1f}
            End Polygon
            Begin Polygon Flags={flags}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z-hz:.1f}
                Vertex   {x+hx:.1f},{y+hy:.1f},{z+hz:.1f}
                Vertex   {x+hx:.1f},{y-hy:.1f},{z+hz:.1f}
            End Polygon
        End PolyList
    End Brush
End Actor"""


def generate_actor(cls: str, name: str, loc: tuple, props: dict = None) -> str:
    lines = [f"Begin Actor Class={cls} Name={name}"]
    lines.append(f"    Location=(X={loc[0]:.2f},Y={loc[1]:.2f},Z={loc[2]:.2f})")
    if props:
        for k, v in props.items():
            lines.append(f"    {k}={v}")
    lines.append("End Actor")
    return "\n".join(lines)


# =============================================================================
# 1. JL-JaiLaiColosseum.t3d
# =============================================================================
def build_jailai_colosseum() -> str:
    actors = ["Begin Map"]
    
    # Level Info
    actors.append(generate_actor("Engine.LevelInfo", "LevelInfo0", (0, 0, 0), {
        "Title": '"Sector 7: Jai-Lai Colosseum"',
        "Author": '"Kirk LaSalle & ViRTUAL INTERACTiVE"',
        "DefaultGameType": '"UTron2004.UTronJaiLaiGame"',
        "IdealPlayerCount": '"2-8"',
    }))

    # Main Arena Enclosure (3600 x 2400 x 1000)
    actors.append(generate_box_brush("MainArenaChamber", 0, 0, 0, 3600, 2400, 1000))

    # Lighting: Vibrant Neon Cyan & Warm Amber
    actors.append(generate_actor("Engine.Light", "CyanSpotNorth", (0, 900, 250), {
        "LightBrightness": 255, "LightHue": 145, "LightSaturation": 30, "LightRadius": 90
    }))
    actors.append(generate_actor("Engine.Light", "CyanSpotSouth", (0, -900, 250), {
        "LightBrightness": 255, "LightHue": 145, "LightSaturation": 30, "LightRadius": 90
    }))
    actors.append(generate_actor("Engine.Light", "AmberSpotEast", (1200, 0, 250), {
        "LightBrightness": 255, "LightHue": 32, "LightSaturation": 40, "LightRadius": 90
    }))
    actors.append(generate_actor("Engine.Light", "AmberSpotWest", (-1200, 0, 250), {
        "LightBrightness": 255, "LightHue": 32, "LightSaturation": 40, "LightRadius": 90
    }))
    actors.append(generate_actor("Engine.Light", "CentralSupernova", (0, 0, 380), {
        "LightBrightness": 240, "LightHue": 150, "LightSaturation": 20, "LightRadius": 120
    }))

    # Player Starts (Opposing Courts)
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_East1", (1000, -400, -420)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_East2", (1000, 400, -420)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_West1", (-1000, -400, -420)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_West2", (-1000, 400, -420)))

    # Jai-Lai Cesta Weapon Pickups
    actors.append(generate_actor("UTron2004.UTronJaiLaiPickup", "JaiLaiPickup0", (0, -600, -430)))
    actors.append(generate_actor("UTron2004.UTronJaiLaiPickup", "JaiLaiPickup1", (0, 600, -430)))

    # Ammo Pickups along the lateral borders
    actors.append(generate_actor("UTron2004.UTronJaiLaiAmmoPickup", "AmmoPickup0", (600, -800, -430)))
    actors.append(generate_actor("UTron2004.UTronJaiLaiAmmoPickup", "AmmoPickup1", (-600, -800, -430)))
    actors.append(generate_actor("UTron2004.UTronJaiLaiAmmoPickup", "AmmoPickup2", (600, 800, -430)))
    actors.append(generate_actor("UTron2004.UTronJaiLaiAmmoPickup", "AmmoPickup3", (-600, 800, -430)))

    # Living Grid Central Sunken Floor (6 x 6 Automata Matrix)
    for r in range(6):
        for c in range(6):
            tx = (c - 2.5) * 160.0
            ty = (r - 2.5) * 160.0
            st = "Alive" if (r + c) % 2 == 0 else "Dead"
            actors.append(generate_actor(
                "UTron2004.UTronLifeTile",
                f"JaiLaiTile_{r}_{c}",
                (tx, ty, -460.0),
                {"InitialState": st, "Tag": '"JaiLaiLifePulse"'}
            ))

    # Master Pulse Clock
    actors.append(generate_actor("UTron2004.UTronLifeTileClock", "JaiLaiClock", (0, 0, -480), {
        "SleepTime": "0.450000",
        "GridTargetEvent": '"JaiLaiLifePulse"'
    }))

    # Navigation Network (PathNodes)
    nodes = [
        (800, 0, -420), (-800, 0, -420), (0, 700, -420), (0, -700, -420),
        (500, 500, -420), (-500, 500, -420), (500, -500, -420), (-500, -500, -420),
        (0, 0, -420)
    ]
    for idx, pt in enumerate(nodes):
        actors.append(generate_actor("Engine.PathNode", f"PathNode_{idx}", pt))

    actors.append("End Map")
    return "\n".join(actors)


# =============================================================================
# 2. DOT-DiscsOfTron2004.t3d
# =============================================================================
def build_discs_of_tron() -> str:
    actors = ["Begin Map"]

    actors.append(generate_actor("Engine.LevelInfo", "LevelInfo0", (0, 0, 0), {
        "Title": '"Discs of Tron: Sark Colosseum"',
        "Author": '"Kirk LaSalle & ViRTUAL INTERACTiVE"',
        "DefaultGameType": '"UTron2004.UTronDiscArena"',
        "IdealPlayerCount": '"2"',
    }))

    # Vast Dark Abyss (3000 x 3000 x 1600)
    actors.append(generate_box_brush("DiscsAbyssChamber", 0, 0, 0, 3000, 3000, 1600))

    # Solid Elevated Combat Pedestals (384 x 384 x 900 -> top deck at Z=+100)
    actors.append(generate_box_brush("PlayerPedestalBrush", -600, 0, -350, 384, 384, 900, csg_oper="CSG_Add"))
    actors.append(generate_box_brush("SarkPedestalBrush", 600, 0, -350, 384, 384, 900, csg_oper="CSG_Add"))

    # Dual Elevated Combat Pedestal Spawns (Player vs Sark, grounded +60 UU above Z=+100 deck)
    actors.append(generate_actor("Engine.PlayerStart", "PlayerPedestal", (-600, 0, 160)))
    actors.append(generate_actor("Engine.PlayerStart", "SarkPedestal", (600, 0, 160)))

    # Identity Disc Pickups
    actors.append(generate_actor("UTron2004.UTronIdentityDiscPickup", "DiscPickup0", (-500, 0, 132)))
    actors.append(generate_actor("UTron2004.UTronIdentityDiscPickup", "DiscPickup1", (500, 0, 132)))

    # Atmospheric Colosseum Lights
    actors.append(generate_actor("Engine.Light", "AbyssGlowCyan", (-600, 0, 250), {
        "LightBrightness": 255, "LightHue": 145, "LightSaturation": 20, "LightRadius": 80
    }))
    actors.append(generate_actor("Engine.Light", "AbyssGlowRed", (600, 0, 250), {
        "LightBrightness": 255, "LightHue": 0, "LightSaturation": 20, "LightRadius": 80
    }))
    actors.append(generate_actor("Engine.Light", "ChasmBottomGlow", (0, 0, -600), {
        "LightBrightness": 200, "LightHue": 200, "LightSaturation": 40, "LightRadius": 140
    }))

    # Navigation Network
    actors.append(generate_actor("Engine.PathNode", "PathNode_Player", (-600, 0, 120)))
    actors.append(generate_actor("Engine.PathNode", "PathNode_Sark", (600, 0, 120)))

    actors.append("End Map")
    return "\n".join(actors)


# =============================================================================
# 3. ONS-GameGrid2004.t3d
# =============================================================================
def build_onslaught_grid() -> str:
    actors = ["Begin Map"]

    actors.append(generate_actor("Engine.LevelInfo", "LevelInfo0", (0, 0, 0), {
        "Title": '"Game Grid: High-Velocity Sector"',
        "Author": '"Kirk LaSalle & ViRTUAL INTERACTiVE"',
        "DefaultGameType": '"UTron2004.UTronArcadeClassic"',
        "IdealPlayerCount": '"8-16"',
    }))

    # Colossal Grid Arena (8192 x 8192 x 1500)
    actors.append(generate_box_brush("VastGameGrid", 0, 0, 0, 8192, 8192, 1500))

    # Grid Floor Lighting Array (Cyan, Gold, Violet)
    grid_lights = [
        (-2500, -2500, 300, 145), (2500, -2500, 300, 32),
        (-2500, 2500, 300, 32), (2500, 2500, 300, 145),
        (0, 0, 450, 150)
    ]
    for idx, (lx, ly, lz, hue) in enumerate(grid_lights):
        actors.append(generate_actor("Engine.Light", f"GridLight_{idx}", (lx, ly, lz), {
            "LightBrightness": 255, "LightHue": hue, "LightSaturation": 25, "LightRadius": 140
        }))

    # Vehicle Spawners: Digitized Sports Cars & Light Cycles
    actors.append(generate_actor("UTron2004.UTronDigitizedSportsCar", "SportsCar_Cyan", (-1200, -1200, -680)))
    actors.append(generate_actor("UTron2004.UTronDigitizedSportsCar", "SportsCar_Gold", (1200, 1200, -680)))
    actors.append(generate_actor("UTron2004.UTronLightCycle", "LightCycle_0", (-1200, 1200, -680)))
    actors.append(generate_actor("UTron2004.UTronLightCycle", "LightCycle_1", (1200, -1200, -680)))
    actors.append(generate_actor("UTron2004.UTronRecognizer", "Recognizer_0", (0, 2400, -550)))
    actors.append(generate_actor("UTron2004.UTronTank", "Tank_0", (0, -2400, -680)))

    # Central I/O Port Gateway
    actors.append(generate_actor("UTron2004.UTronIOPort", "CentralIOPort", (0, 0, -670), {
        "PortTitle": '"Central Game Grid Uplink"',
        "URL": '"127.0.0.1:7777"'
    }))

    # Player Starts
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_0", (-1500, -1500, -680)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_1", (1500, 1500, -680)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_2", (-1500, 1500, -680)))
    actors.append(generate_actor("Engine.PlayerStart", "PlayerStart_3", (1500, -1500, -680)))

    # Navigation Network across the vast grid
    for r in range(-2, 3):
        for c in range(-2, 3):
            if r == 0 and c == 0:
                continue
            actors.append(generate_actor("Engine.PathNode", f"GridNode_{r+2}_{c+2}", (c * 1500, r * 1500, -680)))

    actors.append("End Map")
    return "\n".join(actors)


def main():
    target_dirs = [
        Path(__file__).resolve().parent.parent / "Maps" / "UT2004"
    ]

    for d in target_dirs:
        d.mkdir(parents=True, exist_ok=True)

    maps = {
        "JL-JaiLaiColosseum.t3d": build_jailai_colosseum(),
        "DOT-DiscsOfTron2004.t3d": build_discs_of_tron(),
        "ONS-GameGrid2004.t3d": build_onslaught_grid(),
    }

    for name, content in maps.items():
        for d in target_dirs:
            out_file = d / name
            out_file.write_text(content, encoding="utf-8")
            print(f"Generated: {out_file} ({len(content)} bytes)")


if __name__ == "__main__":
    main()

