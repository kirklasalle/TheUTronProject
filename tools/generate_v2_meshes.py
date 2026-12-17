"""Deterministic generator for missing UTron v2.0 3D meshes and JaiLai.PSA animations.

Generates:
  1. UTron/Models/JaiLai.PSA (145 frames across 11 sequences matching JaiLai.PSK's 22-bone REFSKELT)
  2. UTron/Models/JaiLaiM_a.3d & JaiLaiM_d.3d (3D curved Jai-Lai Cesta world/pickup mesh)
  3. UTron/Models/MCPCore_a.3d & MCPCore_d.3d (32-frame animated MCP Core Cylinder + Face relief)
  4. UTron/Models/MCPShield_a.3d & MCPShield_d.3d (Curved MCP Barrier Shield sector block)
  5. UTron/Models/DigitronCar_a.3d & DigitronCar_d.3d (1982 wedge-canopy Apex Digitron Cyber Car)
  6. Syncs slot-restored 2-frame DiscPickup_a/d.3d and DiscProj_a/d.3d from UTronRecovery/Models/
"""

from __future__ import annotations

import math
from pathlib import Path
import shutil
import struct


ROOT = Path(__file__).resolve().parent.parent
MODELS = ROOT / "UTron" / "Models"


def pack_ue1_vert(x: float, y: float, z: float) -> int:
    ix = max(-1024, min(1023, int(round(x * 8.0)))) & 0x7FF
    iy = max(-1024, min(1023, int(round(y * 8.0)))) & 0x7FF
    iz = max(-512, min(511, int(round(z * 4.0)))) & 0x3FF
    return ix | (iy << 11) | (iz << 22)


def write_ue1_mesh(
    stem: str,
    frames_verts: list[list[tuple[float, float, float]]],
    tris: list[tuple[int, int, int, int, tuple[tuple[int, int], tuple[int, int], tuple[int, int]], int]],
) -> None:
    """Write _d.3d and _a.3d files in James Schmalz UE1 vertex-mesh format."""
    assert frames_verts and frames_verts[0], "Mesh requires at least 1 frame and 1 vertex"
    nframes = len(frames_verts)
    nverts = len(frames_verts[0])
    ntris = len(tris)

    d_buf = bytearray(
        struct.pack("<HHHHIIIIIII12s", ntris, nverts, 0, 0, 0, 0, 0, 0, 0, 0, 0, b"\0" * 12)
    )
    for v0, v1, v2, poly_type, uvs, tex_num in tris:
        assert 0 <= v0 < nverts and 0 <= v1 < nverts and 0 <= v2 < nverts
        (u0, w0), (u1, w1), (u2, w2) = uvs
        d_buf.extend(
            struct.pack("<HHH10B", v0, v1, v2, poly_type, 0, u0, w0, u1, w1, u2, w2, tex_num, 0)
        )

    frame_size = nverts * 4
    a_buf = bytearray(struct.pack("<HH", nframes, frame_size))
    for frame in frames_verts:
        assert len(frame) == nverts
        for vx, vy, vz in frame:
            a_buf.extend(struct.pack("<I", pack_ue1_vert(vx, vy, vz)))

    (MODELS / f"{stem}_d.3d").write_bytes(bytes(d_buf))
    (MODELS / f"{stem}_a.3d").write_bytes(bytes(a_buf))


def quat_mul(a: tuple[float, float, float, float], b: tuple[float, float, float, float]) -> tuple[float, float, float, float]:
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (
        aw * bx + ax * bw + ay * bz - az * by,
        aw * by - ax * bz + ay * bw + az * bx,
        aw * bz + ax * by - ay * bx + az * bw,
        aw * bw - ax * bx - ay * by - az * bz,
    )


def quat_axis_angle(ax: float, ay: float, az: float, radians: float) -> tuple[float, float, float, float]:
    half = radians * 0.5
    s = math.sin(half)
    return (ax * s, ay * s, az * s, math.cos(half))


def quat_norm(q: tuple[float, float, float, float]) -> tuple[float, float, float, float]:
    n = math.sqrt(sum(c * c for c in q)) or 1.0
    return (q[0] / n, q[1] / n, q[2] / n, q[3] / n)


def chunk_header(name: str, flags: int, size: int, count: int) -> bytes:
    raw_name = name.encode("latin1")[:20].ljust(20, b"\0")
    return struct.pack("<20siii", raw_name, flags, size, count)


def build_jailai_psa() -> None:
    """Build UTron/Models/JaiLai.PSA matching JaiLai.PSK's exact 22-bone REFSKELT."""
    psk = (MODELS / "JaiLai.PSK").read_bytes()
    pos = 0
    ref_bones_raw = b""
    bones: list[tuple[str, tuple[float, float, float], tuple[float, float, float, float]]] = []
    while pos + 32 <= len(psk):
        cid, _flags, size, count = struct.unpack_from("<20siii", psk, pos)
        cname = cid.split(b"\0", 1)[0].decode("latin1")
        pos += 32
        payload = psk[pos : pos + size * count]
        if cname == "REFSKELT":
            ref_bones_raw = payload
            for b in range(count):
                rec = payload[b * 120 : (b + 1) * 120]
                bname = rec[:64].split(b"\0", 1)[0].decode("latin1")
                qx, qy, qz, qw, px, py, pz = struct.unpack_from("<7f", rec, 76)
                bones.append((bname, (px, py, pz), (qx, qy, qz, qw)))
            break
        pos += size * count

    assert len(bones) == 22, f"Expected 22 bones in JaiLai.PSK, got {len(bones)}"

    sequences = [
        ("attack1", 0, 12, 15.0),
        ("attack2", 12, 12, 15.0),
        ("attack3", 24, 12, 15.0),
        ("catch1", 36, 15, 15.0),
        ("catch2", 51, 15, 15.0),
        ("select1", 66, 7, 15.0),
        ("select2", 73, 8, 15.0),
        ("idle1", 81, 13, 15.0),
        ("idle2", 94, 27, 15.0),
        ("idle3", 121, 22, 15.0),
        ("still", 143, 2, 15.0),
    ]
    total_frames = 145
    nbones = len(bones)

    anim_infos = bytearray()
    for seq_name, start_f, num_f, rate in sequences:
        nm = seq_name.encode("latin1")[:64].ljust(64, b"\0")
        grp = b"None".ljust(64, b"\0")
        anim_infos.extend(
            struct.pack(
                "<64s64siiiifffiii",
                nm,
                grp,
                nbones,
                0,          # RootInclude
                0,          # KeyCompressionStyle
                num_f * nbones,
                1.0,        # KeyReduction
                float(num_f),
                rate,
                0,          # StartBone
                start_f,
                num_f,
            )
        )

    def seq_for_frame(f: int) -> tuple[str, float]:
        for sname, sf, nf, _r in sequences:
            if sf <= f < sf + nf:
                t = (f - sf) / max(1, nf - 1)
                return sname, t
        return "still", 0.0

    keys = bytearray()
    for f in range(total_frames):
        sname, t = seq_for_frame(f)
        # Keyframe motion curves for Cesta arm (bones 19, 20) and off-hand (bones 1, 2)
        pitch = 0.0
        yaw = 0.0
        lift_z = 0.0
        if sname == "attack1":
            # Overhead Cesta whip hurl
            pitch = -0.35 * math.sin(t * math.pi) if t < 0.35 else 0.75 * math.sin((t - 0.35) / 0.65 * math.pi)
            lift_z = 2.5 * math.sin(t * math.pi)
        elif sname == "attack2":
            # Sidehand Cesta cross-slash hurl
            yaw = 0.60 * math.sin(t * math.pi * 1.2)
            pitch = 0.35 * math.sin(t * math.pi)
        elif sname == "attack3":
            # Underhand scoop launch
            pitch = -0.55 * math.sin(t * math.pi)
            lift_z = 3.0 * math.sin(t * math.pi)
        elif sname in ("catch1", "catch2"):
            # Cesta catch recoil & cradle absorb
            sign = 1.0 if sname == "catch1" else -1.0
            pitch = -0.42 * math.sin(t * math.pi)
            yaw = 0.22 * sign * math.sin(t * math.pi)
            lift_z = -2.0 * math.sin(t * math.pi)
        elif sname in ("select1", "select2"):
            # Equip raise from lower right
            ease = 1.0 - t
            pitch = -0.50 * ease
            lift_z = -8.0 * ease
        elif sname in ("idle1", "idle2", "idle3"):
            # Subtle cybernetic breathing sway
            pitch = 0.05 * math.sin(t * 2.0 * math.pi)
            yaw = 0.04 * math.cos(t * 2.0 * math.pi)
            lift_z = 0.6 * math.sin(t * 2.0 * math.pi)

        for b_idx, (_bname, (px, py, pz), base_q) in enumerate(bones):
            pos_out = (px, py, pz)
            q_out = base_q
            if b_idx == 19:
                pos_out = (px, py, pz + lift_z)
                dq = quat_mul(quat_axis_angle(1.0, 0.0, 0.0, pitch * 0.5), quat_axis_angle(0.0, 0.0, 1.0, yaw * 0.5))
                q_out = quat_norm(quat_mul(base_q, dq))
            elif b_idx == 20:
                dq = quat_mul(quat_axis_angle(0.0, 1.0, 0.0, pitch * 0.7), quat_axis_angle(0.0, 0.0, 1.0, yaw * 0.4))
                q_out = quat_norm(quat_mul(base_q, dq))
            elif b_idx == 1:
                pos_out = (px, py, pz + lift_z * 0.4)
                dq = quat_axis_angle(1.0, 0.0, 0.0, -pitch * 0.25)
                q_out = quat_norm(quat_mul(base_q, dq))
            keys.extend(
                struct.pack("<8f", pos_out[0], pos_out[1], pos_out[2], q_out[0], q_out[1], q_out[2], q_out[3], 1.0 / 15.0)
            )

    psa = bytearray()
    psa.extend(chunk_header("ANIMHEAD", 2003321, 0, 0))
    psa.extend(chunk_header("BONENAMES", 0, 120, nbones))
    psa.extend(ref_bones_raw)
    psa.extend(chunk_header("ANIMINFO", 0, 168, len(sequences)))
    psa.extend(anim_infos)
    psa.extend(chunk_header("ANIMKEYS", 0, 32, total_frames * nbones))
    psa.extend(keys)
    (MODELS / "JaiLai.PSA").write_bytes(bytes(psa))


def build_jailai_3rd_mesh() -> None:
    """Curved Jai-Lai Cesta scoop mesh replacing the 8-vertex Box placeholder."""
    segs = 8
    verts: list[tuple[float, float, float]] = []
    # Build curved cesta trough along X (-24..+36) with U-shaped cross-section
    for i in range(segs + 1):
        t = i / segs
        cx = -24.0 + t * 60.0
        cz = 14.0 * (t ** 1.6)
        w = 7.0 - 2.5 * t
        d = 5.5 - 1.5 * t
        verts.append((cx, -w, cz + d))   # left rim
        verts.append((cx, 0.0, cz - d))  # keel
        verts.append((cx, w, cz + d))    # right rim

    tris = []
    for i in range(segs):
        b = i * 3
        n = (i + 1) * 3
        u0, u1 = int(i * 255 / segs), int((i + 1) * 255 / segs)
        # Left wall (two-sided poly_type=1)
        tris.append((b + 0, n + 0, n + 1, 1, ((u0, 10), (u1, 10), (u1, 128)), 0))
        tris.append((b + 0, n + 1, b + 1, 1, ((u0, 10), (u1, 128), (u0, 128)), 0))
        # Right wall
        tris.append((b + 1, n + 1, n + 2, 1, ((u0, 128), (u1, 128), (u1, 245)), 0))
        tris.append((b + 1, n + 2, b + 2, 1, ((u0, 128), (u1, 245), (u0, 245)), 0))

    write_ue1_mesh("JaiLaiM", [verts], tris)


def build_mcp_core_and_shield() -> None:
    """32-frame animated Master Control Program Core Cylinder + Face & Barrier Shield block."""
    sides = 12
    rings = 5
    radii = [34.0, 28.0, 32.0, 27.0, 20.0]
    zs = [-60.0, -30.0, 0.0, 32.0, 62.0]

    tris = []
    for r in range(rings - 1):
        for s in range(sides):
            sn = (s + 1) % sides
            v00 = r * sides + s
            v01 = r * sides + sn
            v10 = (r + 1) * sides + s
            v11 = (r + 1) * sides + sn
            u0 = int(s * 255 / sides)
            u1 = int(((s + 1)) * 255 / sides)
            w0 = int(r * 255 / (rings - 1))
            w1 = int((r + 1) * 255 / (rings - 1))
            # Front face sectors (s in 0, 1, 11) use material slot 1 (glowing face core), body uses slot 0
            slot = 1 if (r in (1, 2, 3) and s in (0, 1, 11)) else 0
            # poly_type=8 -> unlit neon cyber glow
            tris.append((v00, v01, v11, 8, ((u0, w0), (u1, w0), (u1, w1)), slot))
            tris.append((v00, v11, v10, 8, ((u0, w0), (u1, w1), (u0, w1)), slot))

    top_center_idx = rings * sides
    bot_center_idx = rings * sides + 1
    for s in range(sides):
        sn = (s + 1) % sides
        top_ring = (rings - 1) * sides
        tris.append((top_ring + s, top_ring + sn, top_center_idx, 8, ((64, 64), (192, 64), (128, 128)), 0))
        tris.append((sn, s, bot_center_idx, 8, ((192, 64), (64, 64), (128, 128)), 0))

    frames: list[list[tuple[float, float, float]]] = []
    nframes = 32
    for f in range(nframes):
        phase = (f / nframes) * 2.0 * math.pi
        pulse = 1.0 + 0.08 * math.sin(phase * 2.0)
        jaw = 4.0 * abs(math.sin(phase * 3.0))  # speaking cyber-face pulse on frames 16..31
        fverts: list[tuple[float, float, float]] = []
        for r in range(rings):
            rad = radii[r] * pulse
            z = zs[r]
            for s in range(sides):
                ang = (s / sides) * 2.0 * math.pi
                # Face protrusion on front (+X)
                face_bump = 5.0 if (r in (2, 3) and s in (0, 1, 11)) else 0.0
                if f >= 16 and r == 2 and s in (0, 1, 11):
                    z_mod = z - jaw
                else:
                    z_mod = z
                vx = (rad + face_bump) * math.cos(ang)
                vy = (rad + face_bump) * math.sin(ang)
                fverts.append((vx, vy, z_mod))
        fverts.append((0.0, 0.0, 68.0 * pulse))
        fverts.append((0.0, 0.0, -64.0))
        frames.append(fverts)

    write_ue1_mesh("MCPCore", frames, tris)

    # Curved MCP Barrier Shield arc segment (inner/outer 30-degree wedge block)
    r_in, r_out, h = 42.0, 50.0, 38.0
    a0, a1 = -0.26, 0.26
    s_verts = [
        (r_in * math.cos(a0), r_in * math.sin(a0), -h),
        (r_in * math.cos(a1), r_in * math.sin(a1), -h),
        (r_out * math.cos(a1), r_out * math.sin(a1), -h),
        (r_out * math.cos(a0), r_out * math.sin(a0), -h),
        (r_in * math.cos(a0), r_in * math.sin(a0), h),
        (r_in * math.cos(a1), r_in * math.sin(a1), h),
        (r_out * math.cos(a1), r_out * math.sin(a1), h),
        (r_out * math.cos(a0), r_out * math.sin(a0), h),
    ]
    quads = [
        (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5),
        (3, 0, 4, 7), (4, 5, 6, 7), (3, 2, 1, 0),
    ]
    s_tris = []
    for q0, q1, q2, q3 in quads:
        s_tris.append((q0, q1, q2, 8, ((0, 0), (255, 0), (255, 255)), 0))
        s_tris.append((q0, q2, q3, 8, ((0, 0), (255, 255), (0, 255)), 0))
    write_ue1_mesh("MCPShield", [s_verts], s_tris)


def build_digitron_car() -> None:
    """1982 wedge-canopy Apex Digitron Cyber Pursuit Sports Car."""
    verts = [
        # Lower chassis ring (0..5)
        (58.0, -20.0, -10.0), (58.0, 20.0, -10.0),
        (10.0, 26.0, -10.0), (-54.0, 24.0, -10.0),
        (-54.0, -24.0, -10.0), (10.0, -26.0, -10.0),
        # Beltline ring (6..11)
        (62.0, -18.0, -2.0), (62.0, 18.0, -2.0),
        (12.0, 25.0, 4.0), (-56.0, 23.0, 6.0),
        (-56.0, -23.0, 6.0), (12.0, -25.0, 4.0),
        #Glowing canopy roof (12..15)
        (16.0, -14.0, 18.0), (16.0, 14.0, 18.0),
        (-28.0, 15.0, 18.0), (-28.0, -15.0, 18.0),
    ]
    tris = []
    # Side & nose/tail belt panels (slot 0 = chassis neon trim)
    for i in range(6):
        ni = (i + 1) % 6
        tris.append((i, ni, 6 + ni, 8, ((0, 128), (255, 128), (255, 64)), 0))
        tris.append((i, 6 + ni, 6 + i, 8, ((0, 128), (255, 64), (0, 64)), 0))
    # Hood, windshield, canopy roof, rear deck (slot 1 = canopy glass)
    hood_quads = [
        (6, 7, 13, 12, 1),   # windshield
        (12, 13, 14, 15, 1), # roof
        (15, 14, 9, 10, 1),  # rear louver
        (7, 8, 13, 13, 0),   # right pillar
        (8, 9, 14, 13, 1),   # right side window
        (11, 6, 12, 12, 0),  # left pillar
        (10, 11, 12, 15, 1), # left side window
        (0, 5, 4, 3, 0),     # underbody A
        (0, 3, 2, 1, 0),     # underbody B
    ]
    for a, b, c, d, slot in hood_quads:
        tris.append((a, b, c, 8, ((16, 16), (240, 16), (240, 240)), slot))
        if c != d:
            tris.append((a, c, d, 8, ((16, 16), (240, 240), (16, 240)), slot))

    write_ue1_mesh("DigitronCar", [verts], tris)


def sync_recovery_disc_meshes() -> None:
    rec = ROOT / "UTronRecovery" / "Models"
    for name in ("DiscPickup_a.3d", "DiscPickup_d.3d", "DiscProj_a.3d", "DiscProj_d.3d"):
        src = rec / name
        if src.exists():
            shutil.copy2(src, MODELS / name)


def main() -> None:
    MODELS.mkdir(parents=True, exist_ok=True)
    build_jailai_psa()
    build_jailai_3rd_mesh()
    build_mcp_core_and_shield()
    build_digitron_car()
    sync_recovery_disc_meshes()
    for name in (
        "JaiLai.PSA", "JaiLaiM_d.3d", "JaiLaiM_a.3d",
        "MCPCore_d.3d", "MCPCore_a.3d", "MCPShield_d.3d", "MCPShield_a.3d",
        "DigitronCar_d.3d", "DigitronCar_a.3d", "DiscPickup_d.3d", "DiscProj_d.3d",
    ):
        p = MODELS / name
        print(f"Generated/Synced {p.relative_to(ROOT)} ({p.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
