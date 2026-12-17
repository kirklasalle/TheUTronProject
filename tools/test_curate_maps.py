"""Offline curation tests; no engine, network, archive or live configuration writes."""

from contextlib import redirect_stderr, redirect_stdout
import io
import json
from pathlib import Path
import struct
import tempfile
import unittest

from curate_maps import (
    CurationError, PackageReader, check_t3d, compare_reference, inspect_package, inventory, main,
    sha256, source_classes, stage, write_report,
)


def compact(value: int) -> bytes:
    negative = value < 0
    value = abs(value)
    first = value & 0x3F
    value >>= 6
    output = bytearray([first | (0x80 if negative else 0) | (0x40 if value else 0)])
    while value:
        byte = value & 0x7F
        value >>= 7
        output.append(byte | (0x80 if value else 0))
    return bytes(output)


def package(version: int = 69, unicode_names: bool = False,
            classname: str = "DeadlyDisc") -> bytes:
    names = ["Core", "Package", "UTron", "Class", classname]
    table = bytearray()
    for name in names:
        if unicode_names:
            table.extend(compact(-len(name) - 1))
            table.extend((name + "\0").encode("utf-16-le"))
        else:
            raw = name.encode("ascii") + b"\0"
            if version >= 64:
                table.extend(compact(len(raw)))
            table.extend(raw)
        table.extend(b"\0" * 4)
    imports = (
        compact(0) + compact(1) + struct.pack("<i", 0) + compact(2)
        + compact(0) + compact(3) + struct.pack("<i", -1) + compact(4)
    )
    return (
        struct.pack("<IHHIiiiiii", 0x9E2A83C1, version, 0, 0,
                    len(names), 64, 0, 0, 2, 64 + len(table))
        + b"\0" * 28 + bytes(table) + imports
    )


class PackageTests(unittest.TestCase):
    def test_compact_boundaries(self):
        for value in (0, 1, -1, 63, 64, -64, 8191, 8192, 2**27, 2**31 - 1, -(2**31)):
            with self.subTest(value=value):
                self.assertEqual(PackageReader(compact(value)).compact(), value)

    def test_invalid_compact_overflow_and_truncation(self):
        for value in (b"\x40", b"\x40\x80\x80\x80\xe0", b"\x40\x80\x80\x80\x10"):
            with self.subTest(value=value), self.assertRaises(CurationError):
                PackageReader(value).compact()

    def test_versions_and_unicode_names(self):
        for version, unicode_names in ((61, False), (63, False), (64, False), (69, False), (69, True)):
            with self.subTest(version=version, unicode=unicode_names):
                result = inspect_package(package(version, unicode_names))
                self.assertEqual(result["direct_package_imports"], ["UTron"])
                self.assertEqual(result["imported_classes"], ["UTron.DeadlyDisc"])

    def test_bad_header(self):
        for data in (b"", b"wrong" * 20, package(100)):
            with self.subTest(data=data[:8]), self.assertRaises(CurationError):
                inspect_package(data)

    def test_invalid_table_offsets_and_counts(self):
        for offset, value in ((12, -1), (12, 1000000), (16, 0), (16, 100000), (28, -1), (32, 100000)):
            data = bytearray(package())
            struct.pack_into("<i", data, offset, value)
            with self.subTest(offset=offset, value=value), self.assertRaises(CurationError):
                inspect_package(bytes(data))

    def test_invalid_import_name_reference(self):
        data = bytearray(package())
        data[-1] = 62
        with self.assertRaisesRegex(CurationError, "name reference"):
            inspect_package(bytes(data))

    def test_import_outer_range_and_cycles(self):
        for value in (-3, 1, -2):
            data = bytearray(package())
            struct.pack_into("<i", data, len(data) - 5, value)
            with self.subTest(value=value), self.assertRaises(CurationError):
                inspect_package(bytes(data))

    def test_invalid_name_encodings(self):
        for data in (b"\0", b"\x02AB", b"\x81A\x01", b"\x82\x00\xd8\0\0"):
            with self.subTest(data=data), self.assertRaises(CurationError):
                PackageReader(data).name(69)
        with self.assertRaises(CurationError):
            PackageReader(b"unterminated").name(61)


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.base = Path(self.temporary.name)
        self.root = self.base / "project"
        (self.root / "Maps").mkdir(parents=True)
        classes = self.root / "UTron" / "Classes"
        classes.mkdir(parents=True)
        (classes / "Disc.uc").write_text(
            "// class Fake extends Actor;\n/* class Other extends Actor; */\n"
            "class DeadlyDisc extends TournamentWeapon;", encoding="utf-8",
        )
        self.map = self.root / "Maps" / "DM-Test.unr"
        self.map.write_bytes(package())

    def test_declarations_not_filenames_or_comments(self):
        self.assertEqual(source_classes(self.root), {"utron.deadlydisc": "UTron.DeadlyDisc"})

    def test_legacy_expands_is_a_class_declaration(self):
        legacy = self.root / "UTron" / "Classes" / "Legacy.uc"
        legacy.write_text("class Flynn expands TournamentPlayer;", encoding="utf-8")
        self.assertIn("utron.flynn", source_classes(self.root))

    def test_inventory_missing_package_not_success(self):
        report = inventory(self.root)
        self.assertEqual(report["summary"]["maps_missing_direct_packages"], 1)
        self.assertEqual(report["maps"][0]["status"], "blocked-dependency-review")
        self.assertFalse(report["release_ready"])

    def test_resolution_and_duplicate_groups(self):
        engine = self.base / "engine"
        (engine / "System").mkdir(parents=True)
        (engine / "System" / "utron.u").write_bytes(b"placeholder-index-only")
        (self.root / "Maps" / "Copy of DM-Test.unr").write_bytes(package())
        report = inventory(self.root, engine)
        self.assertEqual(report["summary"]["maps"], 2)
        self.assertEqual(report["summary"]["exact_duplicate_groups"], 1)
        self.assertEqual(report["summary"]["maps_missing_direct_packages"], 0)
        self.assertEqual(report["maps"][0]["status"], "needs-editor-review")
        self.assertFalse(report["release_ready"])

    def test_multiple_candidates_not_silently_selected(self):
        engine = self.base / "engine"
        for root in (self.root, engine):
            (root / "System").mkdir(parents=True)
            (root / "System" / "UTron.u").write_bytes(b"same")
        report = inventory(self.root, engine)
        self.assertEqual(report["summary"]["maps_with_multiple_package_candidates"], 1)
        self.assertEqual(report["maps"][0]["status"], "needs-package-precedence-review")

    def test_unknown_class_and_corrupt_map_are_recorded(self):
        self.map.write_bytes(package(classname="MissingWeapon"))
        (self.root / "Maps" / "Bad.unr").write_bytes(b"bad")
        report = inventory(self.root)
        self.assertEqual(report["summary"]["inspection_errors"], 1)
        self.assertEqual(report["summary"]["maps_with_classes_absent_from_source"], 1)

    def test_empty_map_directory_and_missing_engine_rejected(self):
        self.map.unlink()
        with self.assertRaises(CurationError):
            inventory(self.root)
        with self.assertRaises(CurationError):
            inventory(self.root, self.base)

    def test_report_is_exclusive_and_outside_protected_roots(self):
        output = self.base / "report.json"
        write_report(output, {"ok": False}, [self.root])
        with self.assertRaises(FileExistsError):
            write_report(output, {"ok": True}, [self.root])
        self.assertEqual(json.loads(output.read_text()), {"ok": False})
        with self.assertRaises(CurationError):
            write_report(self.root / "report.json", {}, [self.root])

    def test_stage_preserves_source_and_creates_job(self):
        digest = sha256(self.map)
        workspace = self.base / "job"
        result = stage(self.root, self.map.name, digest, workspace)
        self.assertEqual(sha256(self.map), digest)
        self.assertEqual(sha256(Path(result["working_copy"])), digest)
        self.assertEqual(json.loads((workspace / "curation-job.json").read_text()), result)
        self.assertFalse(result["release_ready"])
        self.assertFalse(result["dependencies_copied"])

    def test_stage_rejects_stale_hash_before_writing(self):
        workspace = self.base / "job"
        with self.assertRaises(CurationError):
            stage(self.root, self.map.name, "0" * 64, workspace)
        self.assertFalse(workspace.exists())

    def test_stage_rejects_traversal_and_bad_hash(self):
        for filename, digest in (("../DM-Test.unr", sha256(self.map)),
                                 ("..\\DM-Test.unr", sha256(self.map)),
                                 ("DM-Test.unr:stream.unr", sha256(self.map)),
                                 ("DM-Test.unr", "not-a-hash")):
            with self.subTest(filename=filename, digest=digest), self.assertRaises(CurationError):
                stage(self.root, filename, digest, self.base / "job")

    def test_stage_rejects_existing_and_protected_directories(self):
        engine = self.base / "engine"
        engine.mkdir()
        for workspace in (self.base, self.root / "job", engine / "job"):
            with self.subTest(workspace=workspace), self.assertRaises(CurationError):
                stage(self.root, self.map.name, sha256(self.map), workspace, engine)

    def test_stage_rejects_corrupt_map(self):
        self.map.write_bytes(b"invalid")
        with self.assertRaises(CurationError):
            stage(self.root, self.map.name, sha256(self.map), self.base / "job")
        self.assertFalse((self.base / "job").exists())

    def test_check_t3d_references_and_scope(self):
        t3d = self.base / "actors.t3d"
        t3d.write_text(
            "Begin Map\nBegin Actor Class=UTron.DeadlyDisc Name=Disc0\n"
            "End Actor\nBegin Actor Class=Engine.PlayerStart Name=Start0\n"
            "End Actor\nEnd Map\n", encoding="utf-8",
        )
        result = check_t3d(t3d, self.root)
        self.assertTrue(result["ok"])
        self.assertFalse(result["release_ready"])
        self.assertEqual(result["external_classes_not_checked"], ["Engine.PlayerStart"])
        t3d.write_text(
            "Begin Map\nBegin Actor Class=UTron.Unknown Name=Disc0\n"
            "DefaultGameType=Class'UTron.UnknownGame'\nEnd Actor\nEnd Map\n", encoding="utf-8",
        )
        result = check_t3d(t3d, self.root)
        self.assertFalse(result["ok"])
        self.assertEqual(result["classes_absent_from_source"], ["UTron.Unknown", "UTron.UnknownGame"])

    def test_empty_and_unbalanced_t3d_fail(self):
        t3d = self.base / "actors.t3d"
        for text in ("", "Begin Map\nBegin Actor Class=UTron.DeadlyDisc\nEnd Map"):
            t3d.write_text(text, encoding="utf-8")
            with self.subTest(text=text):
                self.assertFalse(check_t3d(t3d, self.root)["ok"])

    def test_cli_retains_report_and_distinguishes_errors(self):
        report = self.base / "report.json"
        args = ["inventory", "--root", str(self.root), "--output", str(report)]
        with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            self.assertEqual(main(args), 1)
            self.assertTrue(report.exists())
            self.assertEqual(main(args), 2)

    def test_reference_hashes_not_filenames_establish_identity(self):
        reference = self.base / "reference"
        (reference / "Maps").mkdir(parents=True)
        (reference / "Maps" / "Renamed.unr").write_bytes(package())
        (reference / "Maps" / self.map.name).write_bytes(package(classname="OtherDisc"))
        (reference / "Maps" / "NewFamily.unr").write_bytes(package(68))
        report = compare_reference(self.root, reference)
        self.assertEqual(report["summary"]["reference_maps"], 3)
        self.assertEqual(report["summary"]["exact_content_matches"], 1)
        self.assertEqual(report["summary"]["same_name_different_content"], 1)
        self.assertEqual(report["summary"]["reference_only_content"], 1)
        self.assertEqual(report["summary"]["maps_with_classes_absent_from_current_source"], 1)
        self.assertFalse(report["release_ready"])
        renamed = next(r for r in report["maps"] if r["file"] == "Renamed.unr")
        self.assertEqual(renamed["current_exact_matches"], [self.map.name])

    def test_reference_binaries_are_compared_not_replaced(self):
        reference = self.base / "reference"
        (reference / "Maps").mkdir(parents=True)
        (reference / "Maps" / self.map.name).write_bytes(package())
        for root, content in ((self.root, b"current"), (reference, b"historical")):
            (root / "System").mkdir()
            (root / "System" / "UTron.u").write_bytes(content)
        report = compare_reference(self.root, reference)
        self.assertFalse(report["binary_comparison"][0]["identical"])
        self.assertEqual((self.root / "System" / "UTron.u").read_bytes(), b"current")
        self.assertEqual((reference / "System" / "UTron.u").read_bytes(), b"historical")

    def test_reference_empty_or_invalid_package(self):
        reference = self.base / "reference"
        (reference / "Maps").mkdir(parents=True)
        with self.assertRaises(CurationError):
            compare_reference(self.root, reference)
        (reference / "Maps" / "Broken.unr").write_bytes(b"not-a-map")
        report = compare_reference(self.root, reference)
        self.assertEqual(report["summary"]["inspection_errors"], 1)

    def test_reference_cli_and_protected_output(self):
        reference = self.base / "reference"
        (reference / "Maps").mkdir(parents=True)
        (reference / "Maps" / self.map.name).write_bytes(package())
        args = ["compare-reference", "--root", str(self.root),
                "--reference-root", str(reference), "--output"]
        with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            self.assertEqual(main(args + [str(self.base / "comparison.json")]), 0)
            self.assertEqual(main(args + [str(reference / "report.json")]), 2)

    def test_retail_collision_detector_catches_stock_overwrites(self):
        from curate_maps import DEFAULT_ROOT, find_retail_collisions
        self.assertEqual(find_retail_collisions(self.root), [])
        (self.root / "Music").mkdir(exist_ok=True)
        (self.root / "Music" / "Nali.umx").write_bytes(b"clobber")
        (self.root / "System").mkdir(exist_ok=True)
        (self.root / "System" / "Botpack.u").write_bytes(b"clobber")
        self.assertEqual(
            find_retail_collisions(self.root),
            ["Music/Nali.umx", "System/Botpack.u"],
        )
        # Live repository invariant: zero retail UT99 package collisions.
        self.assertEqual(find_retail_collisions(DEFAULT_ROOT), [])


if __name__ == "__main__":
    unittest.main()
