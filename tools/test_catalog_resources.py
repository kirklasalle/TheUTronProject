"""Offline fixtures; scratch data lives only in the project's generated cache."""

from contextlib import contextmanager, redirect_stderr, redirect_stdout
import io
import json
import os
from pathlib import Path
import shutil
import stat
import struct
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import uuid
import zipfile

from catalog_resources import (
    CurationError, UnsupportedPackage, connect, credential_like, duplicates,
    inspect, is_link, main, package_symbols, refresh, search, uc_symbols,
)
from test_curate_maps import compact


def fixture(version=69, unicode_names=False, class_ref=-2, outer=0):
    names = ["Core", "Package", "Class", "Mesh", "JaiLaiBâton", "DiscClass", "Disc"]
    table = bytearray()
    for name in names:
        if unicode_names:
            raw = (name + "\0").encode("utf-16-le")
            table += compact(-(len(raw) // 2)) + raw
        else:
            raw = name.encode("latin1") + b"\0"
            table += (compact(len(raw)) if version >= 64 else b"") + raw
        table += b"\0" * 4
    imports = (
        compact(0) + compact(1) + struct.pack("<i", 0) + compact(0)
        + compact(0) + compact(2) + struct.pack("<i", -1) + compact(3)
    )

    def export(cls, name, owner):
        return (compact(cls) + compact(0) + struct.pack("<i", owner)
                + compact(name) + struct.pack("<I", 0) + compact(0))

    exports = export(class_ref, 4, outer) + export(0, 5, 0) + export(2, 6, 1)
    return (
        struct.pack("<IHHIiiiiii", 0x9E2A83C1, version, 0, 0, len(names), 64,
                    3, 64 + len(table) + len(imports), 2, 64 + len(table))
        + b"\0" * 28 + table + imports + exports
    )


class ParsingTests(unittest.TestCase):
    def test_exports_imported_and_exported_classes_and_outer_paths(self):
        for version, unicode_names in ((61, False), (63, False), (64, False), (69, True)):
            with self.subTest(version=version):
                metadata, symbols = package_symbols(fixture(version, unicode_names))
                self.assertEqual(metadata["exports"], 3)
                self.assertIn(("import-class", "Core.Mesh", "Class"), symbols)
                self.assertIn(("export", "JaiLaiBâton", "Core.Mesh"), symbols)
                self.assertIn(("export", "DiscClass", "Core.Class"), symbols)
                self.assertIn(("export", "JaiLaiBâton.Disc", "DiscClass"), symbols)

    def test_utf16_surrogate_pair_names(self):
        data = fixture(unicode_names=True).replace(
            "JaiLaiBâton".encode("utf-16-le"), "JaiLai🎯ton".encode("utf-16-le")
        )
        self.assertIn(("export", "JaiLai🎯ton", "Core.Mesh"), package_symbols(data)[1])

    def test_invalid_export_reference_and_outer_cycle(self):
        for data in (fixture(class_ref=-3), fixture(class_ref=4), fixture(outer=1)):
            with self.subTest(data=data[-36:]), self.assertRaises(CurationError):
                package_symbols(data)

    def test_invalid_serialized_range_and_truncated_exports(self):
        for data in (fixture()[:-1], fixture()[:-1] + compact(1000) + compact(1)):
            with self.subTest(data=data[-5:]), self.assertRaises(CurationError):
                package_symbols(data)

    def test_unsupported_ut2004_and_bad_signature(self):
        with self.assertRaisesRegex(UnsupportedPackage, "UT2004"):
            package_symbols(fixture(128))
        for data in (b"", b"\0" * 100):
            with self.assertRaises(CurationError):
                package_symbols(data)

    def test_uc_lexical_declarations_ignore_strings_and_comments(self):
        symbols = uc_symbols(
            '// class Fake extends Actor;\n'
            'class Baton expands TournamentWeapon;\n'
            '/* function Wrong(); */\n'
            'var string Label; var int Frames, Vertices[4];\n'
            'const Power = 7;\n'
            'struct DiscInfo { var int Count; };\n'
            'enum Color { Red, Blue }; state Flying {}\n'
            'function int ThrowDisc(int X) { Log("class Bogus extends Actor; //"); }\n'
            'event Touch(Actor Other) {}\n'
        )
        self.assertIn(("uc-class", "Baton", "TournamentWeapon"), symbols)
        self.assertIn(("uc-function", "ThrowDisc", ""), symbols)
        self.assertIn(("uc-event", "Touch", ""), symbols)
        self.assertIn(("uc-var", "Vertices", ""), symbols)
        self.assertIn(("uc-const", "Power", ""), symbols)
        self.assertFalse(any(s[1] in {"Fake", "Wrong", "Bogus"} for s in symbols))

    def test_windows_reparse_flag(self):
        self.assertTrue(is_link(SimpleNamespace(st_mode=stat.S_IFDIR, st_file_attributes=0x400)))
        self.assertTrue(is_link(SimpleNamespace(st_mode=stat.S_IFLNK)))


class CatalogueTests(unittest.TestCase):
    def setUp(self):
        self.base = Path(__file__).absolute().parents[1] / ".mcp" / ".cache" / (
            "utron-catalog-test-" + uuid.uuid4().hex
        )
        self.root = self.base / "project"
        self.root.mkdir(parents=True)
        self.addCleanup(shutil.rmtree, self.base)
        self.database = self.root / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3"
        self.conn = connect(self.database)
        self.addCleanup(self.conn.close)

    def write(self, name, data):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        return path

    def refresh(self, **kwargs):
        return refresh(self.conn, [self.root], self.database, **kwargs)

    def test_incrementality_changes_deletions_and_verify(self):
        path = self.write("UTron Archive\\original\\Disc.u", fixture())
        self.assertEqual(self.refresh()["hashed"], 1)
        with patch("catalog_resources.sha256", side_effect=AssertionError("unneeded hash")):
            self.assertEqual(self.refresh()["unchanged"], 1)
        old_stat = path.stat()
        path.write_bytes(fixture(class_ref=0))
        os.utime(path, ns=(old_stat.st_atime_ns, old_stat.st_mtime_ns + 1000000000))
        self.assertEqual(self.refresh()["updated"], 1)
        self.assertEqual(search(self.conn, "JaiLaiBâton")[0]["symbols"][1]["class"], "Core.Class")
        self.assertEqual(self.refresh(verify=True)["hashed"], 1)
        path.unlink()
        self.assertEqual(self.refresh()["deleted"], 1)
        self.assertEqual(search(self.conn, "Disc"), [])
        self.assertEqual(self.conn.execute("SELECT count(*) FROM symbols").fetchone()[0], 0)

    def test_verify_detects_same_size_same_mtime_edit(self):
        path = self.write("Disc.u", fixture())
        self.refresh()
        stamp = path.stat()
        before = search(self.conn, "Disc")[0]["sha256"]
        path.write_bytes(fixture(class_ref=0))
        os.utime(path, ns=(stamp.st_atime_ns, stamp.st_mtime_ns))
        self.assertEqual(self.refresh()["unchanged"], 1)
        self.assertEqual(search(self.conn, "Disc")[0]["sha256"], before)
        self.refresh(verify=True)
        self.assertNotEqual(search(self.conn, "Disc")[0]["sha256"], before)

    def test_duplicates_across_archive_and_stock_and_indexed_search(self):
        self.write("UTron Archive\\disc.u", fixture(unicode_names=True))
        stock = self.base / "stock"
        stock.mkdir()
        (stock / "stock.u").write_bytes(fixture(unicode_names=True))
        report = refresh(self.conn, [self.root, stock], self.database)
        self.assertEqual(report["files"], 2)
        group = duplicates(self.conn)[0]
        self.assertEqual(group["copies"], 2)
        self.assertEqual(len(search(self.conn, "Core.Mesh")), 2)
        self.assertEqual(len(search(self.conn, group["sha256"])), 2)
        self.assertEqual(len(search(self.conn, "Bâton")), 2)
        self.assertEqual(len(search(self.conn, ".u", 1)), 1)
        self.assertEqual(search(self.conn, '" OR *'), [])

    def test_credential_contents_and_generated_trees_excluded(self):
        secret_paths = (".env", "client_secret.json", ".mcp\\mcp-settings.json",
                        "secrets\\innocent.txt", "private.key")
        for name in secret_paths:
            self.write(name, b"Never index or hash this confidential content")
        self.write(".git\\config", b"excluded")
        self.write("tools\\__pycache__\\bad.pyc", b"excluded")
        self.write(".mcp\\.cache\\other\\generated.json", b"excluded")
        with patch("catalog_resources.sha256", side_effect=AssertionError("credential read")), \
                patch("catalog_resources.inspect", side_effect=AssertionError("credential parse")):
            report = self.refresh()
        self.assertEqual(report["files"], len(secret_paths))
        self.assertEqual(report["hashed"], 0)
        self.assertEqual(report["counts"], {"excluded-content": len(secret_paths)})
        self.assertEqual(search(self.conn, "confidential"), [])
        self.assertEqual(duplicates(self.conn), [])
        self.assertTrue(any(e["reason"] == "git-or-generated-cache" for e in report["exclusions"]))
        self.assertEqual(len(self.refresh()["exclusions"]), len(report["exclusions"]))

    def test_parse_failures_are_persisted_retried_and_cli_nonzero(self):
        self.write("broken.u", b"bad")
        report = self.refresh()
        self.assertFalse(report["ok"])
        self.assertEqual(len(report["errors"]), 1)
        self.assertEqual(self.refresh()["updated"], 1)
        self.assertEqual(search(self.conn, "broken")[0]["status"], "error")
        self.assertIsNotNone(search(self.conn, "broken")[0]["sha256"])
        with redirect_stdout(io.StringIO()):
            self.assertEqual(main(["--root", str(self.root), "refresh"]), 1)

    def test_unsupported_version_is_explicit_hash_only_and_incremental(self):
        self.write("UT2004\\Disc.ut2", fixture(128))
        report = self.refresh()
        self.assertEqual(len(report["unsupported"]), 1)
        item = search(self.conn, "UT2004")[0]
        self.assertEqual(item["status"], "unsupported")
        self.assertIsNotNone(item["sha256"])
        self.assertEqual(item["symbols"], [])
        self.assertEqual(len(self.refresh()["unsupported"]), 1)

    def test_missing_root_preserves_existing_entries(self):
        self.write("Disc.u", fixture())
        self.refresh()
        missing = self.base / "moved"
        self.conn.close()
        self.root.rename(missing)
        self.conn = connect(missing / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3")
        self.addCleanup(self.conn.close)
        report = self.refresh()
        self.assertFalse(report["ok"])
        self.assertEqual(report["deleted"], 0)
        self.assertEqual(report["files"], 1)

    def test_directory_failure_inhibits_root_deletion(self):
        self.write("Disc.u", fixture())
        self.refresh()

        def failed_walk(root, exclusions, errors, database):
            errors.append({"root": str(root), "path": str(root), "error": "Denied"})
            return iter(())

        with patch("catalog_resources.walk", side_effect=failed_walk):
            report = self.refresh()
        self.assertFalse(report["ok"])
        self.assertEqual(report["files"], 1)
        self.assertEqual(report["deleted"], 0)

    def test_link_does_not_index_target(self):
        target = self.base / "outside.txt"
        target.write_bytes(b"outside private contents")
        link = self.root / "linked.txt"
        try:
            link.symlink_to(target)
        except OSError:
            self.skipTest("OS does not permit creating symlinks")
        report = self.refresh()
        self.assertEqual(report["files"], 0)
        self.assertTrue(any(e["reason"] == "reparse-or-symlink" for e in report["exclusions"]))

    def test_reparse_entry_is_excluded_without_reading(self):
        entry = SimpleNamespace(
            name="linked.u", path=str(self.root / "linked.u"),
            stat=lambda **kwargs: SimpleNamespace(
                st_mode=stat.S_IFREG, st_file_attributes=0x400,
            ),
        )

        @contextmanager
        def entries(directory):
            yield [entry]

        with patch("catalog_resources.os.scandir", side_effect=entries), \
                patch("catalog_resources.sha256", side_effect=AssertionError("link read")):
            report = self.refresh()
        self.assertEqual(report["files"], 0)
        self.assertEqual(report["exclusions"][0]["reason"], "reparse-or-symlink")

    def test_model_animation_and_data_headers(self):
        animation = self.write("Models\\Baton_a.3d", struct.pack("<HH", 12, 64))
        model = self.write("Models\\Baton_d.3d", struct.pack("<HH", 20, 16))
        self.assertEqual(inspect(animation)[0]["frames"], 12)
        self.assertEqual(inspect(model)[0]["vertices"], 16)
        self.refresh()
        self.assertEqual(len(search(self.conn, "Baton")), 2)
        query = (
            "SELECT path FROM files "
            "WHERE json_extract(metadata,'$.kind')='model-animation' "
            "AND json_extract(metadata,'$.frames')=12"
        )
        self.assertIn("model_frames", self.conn.execute("EXPLAIN QUERY PLAN " + query).fetchone()[3])
        self.assertEqual(self.conn.execute(query).fetchone()[0], "Models\\Baton_a.3d")

    def test_zip_member_inventory_without_extraction(self):
        archive = self.root / "sources.zip"
        with zipfile.ZipFile(archive, "w") as stream:
            stream.writestr("../../JaiLai/Attack.psa", b"animation bytes")
            stream.writestr("secrets/client_secret.json", b"unindexed confidential text")
        with patch.object(zipfile.ZipFile, "open", side_effect=AssertionError("member read")):
            report = self.refresh()
        self.assertEqual(report["container_coverage"][0]["member_count"], 2)
        item = search(self.conn, "Attack.psa")[0]
        self.assertEqual(item["metadata"]["members"][0]["size"], 15)
        self.assertTrue(item["metadata"]["members"][1]["credential_like"])
        self.assertEqual(search(self.conn, "confidential"), [])
        self.assertFalse((self.base / "JaiLai").exists())
        self.assertEqual(self.refresh()["unchanged"], 1)

    def test_unsupported_and_malformed_containers(self):
        self.write("legacy.umod", b"installer never executed")
        self.write("assets.7z", b"pending inspection")
        self.write("bad.zip", b"not zip")
        report = self.refresh()
        self.assertFalse(report["ok"])
        self.assertEqual(search(self.conn, "legacy.umod")[0]["metadata"]["coverage"], "inventory-only")
        self.assertEqual(search(self.conn, "bad.zip")[0]["status"], "error")

    def test_file_changes_during_hash_is_explicit(self):
        path = self.write("notes.txt", b"before")

        def mutate(file):
            file.write_bytes(b"changed while reading")
            return "a" * 64

        with patch("catalog_resources.sha256", side_effect=mutate):
            report = self.refresh()
        self.assertFalse(report["ok"])
        self.assertIn("changed during refresh", report["errors"][0]["error"])
        self.assertIsNone(search(self.conn, path.name)[0]["sha256"])

    def test_cli_missing_catalogue_and_limit_errors(self):
        with redirect_stderr(io.StringIO()):
            self.assertEqual(main(["--database", str(self.base / "missing.db"), "status"]), 1)
            self.assertEqual(main(["--root", str(self.root), "search", "disc", "--limit", "0"]), 1)
        self.write("Disc.u", fixture())
        self.refresh()
        output = io.StringIO()
        with redirect_stdout(output):
            self.assertEqual(main(["--root", str(self.root), "search", "Disc"]), 0)
        self.assertEqual(len(json.loads(output.getvalue())), 1)


if __name__ == "__main__":
    unittest.main()
