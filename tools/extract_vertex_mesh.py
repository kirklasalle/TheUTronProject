"""Rebuild Unreal .3d source files (_a.3d/_d.3d) from a compiled UE1 vertex Mesh.

UE Viewer cannot read some early non-LOD `Engine.Mesh` objects (it aborts
with an index error), and UCC has no mesh exporter. This reads the object
straight from the package:

  Verts (packed X:11 Y:11 Z:10, the same layout as _a.3d frames) and
  Tris (vertex indices, UVs, poly flags, texture slot) -> _d.3d triangles.

Material slots are written exactly as compiled, so no slot restoration is
needed. LodMesh objects are not handled; use UE Viewer for those.

    python tools/extract_vertex_mesh.py PACKAGE.u MeshName OUT_DIR
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path

from curate_maps import CurationError, PackageReader

# _d.3d triangle type bits <- compiled PolyFlags
PF_INVISIBLE, PF_MASKED, PF_TRANSLUCENT, PF_MODULATED = 0x1, 0x2, 0x4, 0x40
PF_TWOSIDED, PF_NOSMOOTH, PF_FLAT, PF_ENVIRONMENT, PF_UNLIT = 0x100, 0x800, 0x4000, 0x80000, 0x400000


def tri_type(flags: int) -> int:
    if flags & PF_INVISIBLE:
        t = 8
    elif flags & PF_MODULATED:
        t = 4
    elif flags & PF_MASKED:
        t = 3
    elif flags & PF_TRANSLUCENT:
        t = 2
    elif flags & PF_TWOSIDED:
        t = 1
    else:
        t = 0
    t |= 16 if flags & PF_UNLIT else 0
    t |= 32 if flags & PF_FLAT else 0
    t |= 64 if flags & PF_ENVIRONMENT else 0
    t |= 128 if flags & PF_NOSMOOTH else 0
    return t


class Package:
    def __init__(self, data: bytes):
        self.data = data
        r = PackageReader(data)
        sig, self.version, _lic, _flags, nc, no, ec, eo, ic, io = struct.unpack("<IHHIiiiiii", r.read(36))
        if sig != 0x9E2A83C1 or not 61 <= self.version <= 69:
            raise CurationError("Not a UE1 package")
        r.position = no
        self.names = []
        for _ in range(nc):
            self.names.append(r.name(self.version))
            r.read(4)
        r.position = io
        self.imports = []
        for _ in range(ic):
            cpkg, cname = r.compact(), r.compact()
            outer = struct.unpack("<i", r.read(4))[0]
            self.imports.append((self.names[cpkg], self.names[cname], outer, self.names[r.compact()]))
        r.position = eo
        self.exports = []
        for _ in range(ec):
            cls, _sup = r.compact(), r.compact()
            outer = struct.unpack("<i", r.read(4))[0]
            name = self.names[r.compact()]
            _oflags = struct.unpack("<I", r.read(4))[0]
            size = r.compact()
            offset = r.compact() if size > 0 else 0
            self.exports.append({"class": cls, "outer": outer, "name": name, "size": size, "offset": offset})

    def class_name(self, ref: int) -> str:
        if ref < 0:
            return self.imports[-ref - 1][3]
        if ref > 0:
            return self.exports[ref - 1]["name"]
        return "Class"

    def find(self, name: str, classes=("Mesh",)) -> dict:
        for e in self.exports:
            if e["name"].lower() == name.lower() and self.class_name(e["class"]) in classes:
                return e
        raise CurationError(f"No {'/'.join(classes)} export named {name}")


def read_mesh(pkg: Package, export: dict) -> dict:
    r = PackageReader(pkg.data)
    r.position = export["offset"]
    end = export["offset"] + export["size"]
    # UObject: tagged properties terminated by 'None'; meshes normally have none.
    while True:
        name = pkg.names[r.compact()]
        if name == "None":
            break
        raise CurationError(f"Unexpected property {name} on mesh; not supported")
    r.read(25 + 16)  # UPrimitive BoundingBox, BoundingSphere

    def lazy_count() -> int:
        if pkg.version > 61:
            r.read(4)  # skip offset of the lazy array
        return r.compact()

    nverts = lazy_count()
    verts = list(struct.unpack(f"<{nverts}I", r.read(4 * nverts)))
    ntris = lazy_count()
    tris = []
    for _ in range(ntris):
        v = struct.unpack("<3H", r.read(6))
        uv = struct.unpack("<6B", r.read(6))
        flags, tex = struct.unpack("<Ii", r.read(8))
        tris.append((v, uv, flags, tex))
    nseq = r.compact()
    seqs = []
    for _ in range(nseq):
        seq_name = pkg.names[r.compact()]
        group = pkg.names[r.compact()]
        start, frames = struct.unpack("<ii", r.read(8))
        nnotify = r.compact()
        for _ in range(nnotify):
            r.read(4)
            r.compact()
        rate = struct.unpack("<f", r.read(4))[0]
        seqs.append({"name": seq_name, "group": group, "start": start, "frames": frames, "rate": rate})
    nconn = lazy_count()
    r.read(8 * nconn)
    r.read(25 + 16)
    nlinks = lazy_count()
    r.read(4 * nlinks)
    ntex = r.compact()
    for _ in range(ntex):
        r.compact()
    nbox = r.compact()
    r.read(25 * nbox)
    nsph = r.compact()
    r.read(16 * nsph)
    frame_verts, anim_frames = struct.unpack("<ii", r.read(8))
    if r.position > end:
        raise CurationError("Mesh data overruns its export")
    if frame_verts <= 0 or anim_frames <= 0 or frame_verts * anim_frames != nverts:
        raise CurationError(f"Inconsistent mesh: {nverts} verts != {frame_verts} x {anim_frames}")
    indices = [i for v, *_ in tris for i in v]
    one_based = min(indices) == 1 and max(indices) == frame_verts
    if one_based:
        # Some early exporters wrote 1-based vertex indices; the compiled mesh kept them,
        # so vertex 0 is unused and the last index is out of range. Shift back to 0-based.
        tris = [(tuple(i - 1 for i in v), uv, flags, tex) for v, uv, flags, tex in tris]
    elif max(indices) >= frame_verts:
        raise CurationError("Triangle references a vertex beyond FrameVerts")
    return {"verts": verts, "tris": tris, "frame_verts": frame_verts, "frames": anim_frames,
            "sequences": seqs, "one_based_indices_fixed": one_based}


def write_3d(mesh: dict, name: str, out_dir: Path) -> tuple[Path, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    a, d = out_dir / f"{name}_a.3d", out_dir / f"{name}_d.3d"
    body = struct.pack("<HH", mesh["frames"], mesh["frame_verts"] * 4) + struct.pack(f"<{len(mesh['verts'])}I", *mesh["verts"])
    header = struct.pack("<HHHHiiiiiii", len(mesh["tris"]), mesh["frame_verts"], 0, 0, 0, 0, 0, 0, 0, 0, 0) + bytes(12)
    tris = b"".join(struct.pack("<3HBB6BBB", *v, tri_type(flags), 0, *uv, tex & 0xFF, 0)
                    for v, uv, flags, tex in mesh["tris"])
    for path, data in ((a, body), (d, header + tris)):
        with path.open("xb") as f:
            f.write(data)
    return a, d


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("package", type=Path)
    ap.add_argument("mesh")
    ap.add_argument("out_dir", type=Path)
    args = ap.parse_args(argv)
    try:
        pkg = Package(args.package.read_bytes())
        mesh = read_mesh(pkg, pkg.find(args.mesh))
        a, d = write_3d(mesh, args.mesh, args.out_dir)
    except (OSError, CurationError, struct.error, IndexError) as exc:
        ap.exit(1, f"Mesh extraction failed: {exc}\n")
    print(f"{args.mesh}: {mesh['frame_verts']} verts x {mesh['frames']} frames, {len(mesh['tris'])} tris, "
          f"sequences {[s['name'] for s in mesh['sequences']]} -> {a.name}, {d.name}"
          + (" (1-based indices shifted to 0-based)" if mesh["one_based_indices_fixed"] else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
