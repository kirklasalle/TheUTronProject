import json
import struct
import tempfile
import unittest
from pathlib import Path

import extract_vertex_mesh as evm
import restore_build_assets as rba


def compact(value: int) -> bytes:
    """UE1 compact index encoding."""
    sign = 0x80 if value < 0 else 0
    value = abs(value)
    out = bytearray([sign | value & 0x3F | (0x40 if value >= 0x40 else 0)])
    value >>= 6
    while value:
        out.append(value & 0x7F | (0x80 if value >= 0x80 else 0))
        value >>= 7
    return bytes(out)


def build_mesh_package(verts: list[int], tris: list[tuple], frames: int = 1) -> bytes:
    """Minimal v69 package with one Engine.Mesh export named 'M'."""
    names = ["None", "Core", "Engine", "Package", "Class", "Mesh", "M", "All"]
    name_index = {n: i for i, n in enumerate(names)}
    body = compact(name_index["None"]) + bytes(25 + 16)
    body += struct.pack("<i", 0) + compact(len(verts)) + struct.pack(f"<{len(verts)}I", *verts)
    body += struct.pack("<i", 0) + compact(len(tris))
    for v, uv, flags, tex in tris:
        body += struct.pack("<3H6BIi", *v, *uv, flags, tex)
    body += compact(1) + compact(name_index["All"]) + compact(name_index["None"]) + struct.pack("<ii", 0, frames)
    body += compact(0) + struct.pack("<f", 30.0)          # AnimSeqs: 1 sequence, no notifies
    body += struct.pack("<i", 0) + compact(0)               # Connects
    body += bytes(25 + 16)                                 # BoundingBox, BoundingSphere
    body += struct.pack("<i", 0) + compact(0)               # VertLinks
    body += compact(0) + compact(0) + compact(0)            # Textures, BoundingBoxes, BoundingSpheres
    body += struct.pack("<ii", len(verts) // frames, frames)
    name_table = b"".join(compact(len(n) + 1) + n.encode() + b"\0" + struct.pack("<I", 0) for n in names)
    # imports: Core.Package Engine, Core.Class Mesh (outer = Engine)
    imports = (compact(name_index["Core"]) + compact(name_index["Package"]) + struct.pack("<i", 0) + compact(name_index["Engine"]) +
               compact(name_index["Core"]) + compact(name_index["Class"]) + struct.pack("<i", -1) + compact(name_index["Mesh"]))
    header_size = 36
    names_off = header_size
    imports_off = names_off + len(name_table)
    exports_off = imports_off + len(imports)
    export_entry_len = len(compact(-2) + compact(0) + struct.pack("<i", 0) + compact(6) + struct.pack("<I", 0) +
                           compact(len(body)) + compact(0x7FFF))
    body_off = exports_off + export_entry_len + 8
    export = (compact(-2) + compact(0) + struct.pack("<i", 0) + compact(name_index["M"]) + struct.pack("<I", 0) +
              compact(len(body)) + compact(body_off))
    export = export.ljust(body_off - exports_off, b"\0")
    header = struct.pack("<IHHIiiiiii", 0x9E2A83C1, 69, 0, 0, len(names), names_off, 1, exports_off, 2, imports_off)
    return header + name_table + imports + export + body


class ExtractVertexMeshTests(unittest.TestCase):
    def test_round_trip_keeps_verts_uvs_and_slots(self):
        tri = ((0, 1, 2), (1, 2, 3, 4, 5, 6), evm.PF_TWOSIDED | evm.PF_MASKED, 2)
        data = build_mesh_package([0x11, 0x22, 0x33], [tri])
        pkg = evm.Package(data)
        mesh = evm.read_mesh(pkg, pkg.find("M"))
        self.assertFalse(mesh["one_based_indices_fixed"])
        with tempfile.TemporaryDirectory() as tmp:
            a, d = evm.write_3d(mesh, "M", Path(tmp))
            frames, size = struct.unpack_from("<HH", a.read_bytes())
            self.assertEqual((frames, size), (1, 12))
            self.assertEqual(struct.unpack_from("<3I", a.read_bytes(), 4), (0x11, 0x22, 0x33))
            raw = d.read_bytes()
            self.assertEqual(len(raw), 48 + 16)
            v0, v1, v2, ttype, _color, *rest = struct.unpack_from("<3HBB6BBB", raw, 48)
            self.assertEqual((v0, v1, v2), (0, 1, 2))
            self.assertEqual(ttype, 3)                       # masked
            self.assertEqual(tuple(rest[:6]), (1, 2, 3, 4, 5, 6))
            self.assertEqual(rest[6], 2)                     # material slot preserved

    def test_one_based_indices_are_shifted(self):
        tris = [((1, 2, 3), (0,) * 6, 0, 0), ((4, 5, 6), (0,) * 6, 0, 0)]
        pkg = evm.Package(build_mesh_package(list(range(6)), tris))
        mesh = evm.read_mesh(pkg, pkg.find("M"))
        self.assertTrue(mesh["one_based_indices_fixed"])
        self.assertEqual([t[0] for t in mesh["tris"]], [(0, 1, 2), (3, 4, 5)])

    def test_out_of_range_indices_are_rejected(self):
        pkg = evm.Package(build_mesh_package([1, 2, 3], [((0, 1, 7), (0,) * 6, 0, 0)]))
        with self.assertRaises(evm.CurationError):
            evm.read_mesh(pkg, pkg.find("M"))


class RestoreBuildAssetsTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / "UTron" / "Classes").mkdir(parents=True)

    def tearDown(self):
        self.tmp.cleanup()

    def write_class(self, text: str) -> None:
        (self.root / "UTron" / "Classes" / "A.uc").write_text(text, encoding="latin1")

    def test_directives_in_block_comments_are_ignored(self):
        self.write_class("/*\n#exec TEXTURE IMPORT NAME=X FILE=Textures\\X.jpg\n*/\n"
                         "#exec TEXTURE IMPORT NAME=Y FILE=Textures\\Y.pcx GROUP=Skins\n"
                         "//#exec TEXTURE IMPORT NAME=Z FILE=Textures\\Z.pcx\n")
        items = rba.exec_inputs(self.root)
        self.assertEqual([(i["object"], i["group"]) for i in items], [("Y", "Skins")])

    def test_obj_load_found_by_name_is_not_missing(self):
        (self.root / "Textures").mkdir()
        (self.root / "Textures" / "Pkg.utx").write_bytes(b"x")
        self.write_class("#exec OBJ LOAD FILE=..\\Textures\\Pkg.utx\n#exec OBJ LOAD FILE=Other.utx\n")
        targets = [rba.resolve_target(self.root, i) for i in rba.exec_inputs(self.root)]
        self.assertIsNone(targets[0])
        self.assertEqual(targets[1], self.root / "Textures" / "Other.utx")

    def test_shipped_export_beats_archive_export_and_loose_copies(self):
        item = {"directive": "TEXTURE IMPORT", "key": "FILE", "file": "Textures\\Y.pcx", "object": "Y",
                "group": "Skins", "target_package": "UTron"}
        shipped = {"file": Path("s/Skins.Y.pcx"), "sha256": "a", "rank": (0, 0)}
        archive = {"file": Path("a/Skins.Y.pcx"), "sha256": "b", "rank": (1, -5)}
        exports = {("utron", "utron.skins.y"): [shipped, archive]}
        loose = {"y.pcx": [(Path("x/Y.pcx"), "c")]}
        self.assertEqual(rba.choose(item, exports, loose), {"status": "exported", "source": shipped})

    def test_loose_copies_with_different_bytes_are_ambiguous(self):
        item = {"directive": "TEXTURE IMPORT", "key": "FILE", "file": "Textures\\Q.pcx", "object": "Q",
                "group": None, "target_package": "UTron"}
        loose = {"q.pcx": [(Path("one/Q.pcx"), "h1"), (Path("two/Q.pcx"), "h2")]}
        self.assertEqual(rba.choose(item, {}, loose)["status"], "ambiguous")
        loose = {"q.pcx": [(Path("one/Q.pcx"), "h1"), (Path("two/Q.pcx"), "h1")]}
        self.assertEqual(rba.choose(item, {}, loose)["status"], "loose")

    def test_apply_never_overwrites_and_records_provenance(self):
        src = self.root / "lib.pcx"
        src.write_bytes(b"pcx")
        existing = self.root / "UTron" / "Textures" / "Old.pcx"
        existing.parent.mkdir(parents=True)
        existing.write_bytes(b"keep")
        rows = [
            {"package": "UTron", "status": "exported", "target": self.root / "UTron" / "Textures" / "New.pcx",
             "source": {"file": src, "sha256": rba.sha256(src), "object": "UTron.New", "loaded_from": "System\\UTron.u",
                        "package_sha256": "p"}, "referenced_by": ["UTron.A:1"]},
            {"package": "UTron", "status": "exported", "target": existing,
             "source": {"file": src, "sha256": rba.sha256(src)}, "referenced_by": ["UTron.A:2"]},
        ]
        restored = rba.apply(rows, self.root)
        self.assertEqual(len(restored), 1)
        self.assertEqual(existing.read_bytes(), b"keep")
        record = json.loads((self.root / "UTron" / "asset-restoration.json").read_text())
        self.assertEqual(record["restorations"][0]["files"][0]["file"], "UTron/Textures/New.pcx")


if __name__ == "__main__":
    unittest.main()
