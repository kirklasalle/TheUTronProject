"""Preservation-first UT99 inventory, beta comparison, staging and T3D checks.

Uses only the standard library. Never dispatches editor commands or modifies
source assets. Package inspection covers UE1 name/import tables, not BSP,
serialized actor properties, transitive dependencies or runtime compatibility.
"""

from __future__ import annotations

import argparse
from collections import defaultdict
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import shutil
import struct
import sys


PACKAGE_DIRS = {
    "Maps": ".unr", "System": ".u", "Textures": ".utx",
    "Sounds": ".uax", "Music": ".umx",
}
SOURCE_PACKAGES = ("UTron", "UTronMedia", "UTronMenu", "UTronBrowser")
DEFAULT_ROOT = Path(__file__).resolve().parents[1]

# Canonical UT99 / Unreal retail package stems that a Total Conversion must never overwrite.
RETAIL_PACKAGE_STEMS = frozenset(s.casefold() for s in (
    # Core / Engine / UI / Net code packages
    "Core", "Engine", "Editor", "Fire", "IpDrv", "IpServer", "UBrowser",
    "UMenu", "UTMenu", "UTBrowser", "UWindow", "UWeb", "UnrealShare",
    "UnrealI", "Botpack", "de", "MultiMesh", "Relics", "RelicsBindings",
    "EpicCustomModels",
    # Stock UT99 Music (.umx)
    "Nali", "Foregone", "Mech8", "Seeker", "Skyward", "Cannon", "Lock",
    "Run", "SaveMe", "Suprfist", "Superfist", "Underworld", "Uttitle",
    "Razor-ub", "Organic", "Phantom", "Course", "Colossus", "Mission",
    "Enigma", "Strider", "Botmca9", "Botpck10", "Credits", "Ending",
    # Stock UT99 Skins / Textures (.utx)
    "Palettes", "SoldierSkins", "CommandoSkins", "FCommandoSkins",
    "SGirlSkins", "BossSkins", "Female1Skins", "Female2Skins", "Male1Skins",
    "Male2Skins", "Male3Skins", "SkTrooperSkins", "TCowMeshSkins",
    "TNaliMeshSkins", "TSkMSkins", "LadrStatic", "LadrArrow", "LadderFonts",
    "Belt_fx", "AlfaFX",
    # Stock UT99 Sounds (.uax) & Boot Maps (.unr)
    "Activates", "AmbAncient", "AmbCity", "AmbModern", "AmbOutside",
    "Addon1", "Announcer", "BossVoice", "DoorsAnc", "DoorsMod", "Extro",
    "Female1Voice", "Female2Voice", "FemaleSounds", "LadderSounds",
    "Male1Voice", "Male2Voice", "Male3Voice", "MaleSounds", "noxxsnd",
    "openingwave", "Pan1", "rain", "TutVoiceAS", "TutVoiceCTF",
    "TutVoiceDM", "TutVoiceDOM", "VRikers",
    "Entry", "CityIntro", "UT-Logo-Map", "EOL_Statues",
))


def find_retail_collisions(root: Path) -> list[str]:
    """Return relative paths of any shipped package file that collides with a retail UT99 stem."""
    collisions: list[str] = []
    for folder, ext in PACKAGE_DIRS.items():
        directory = root / folder
        if not directory.is_dir():
            continue
        for candidate in sorted(directory.iterdir()):
            if candidate.is_file() and candidate.suffix.casefold() == ext:
                if candidate.stem.casefold() in RETAIL_PACKAGE_STEMS:
                    collisions.append(f"{folder}/{candidate.name}")
    return sorted(collisions)


class CurationError(ValueError):
    """An input failed an explicit curation gate."""


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


class PackageReader:
    def __init__(self, data: bytes) -> None:
        self.data = data
        self.position = 0

    def read(self, size: int) -> bytes:
        end = self.position + size
        if size < 0 or end > len(self.data):
            raise CurationError(f"Truncated package at offset {self.position}")
        result = self.data[self.position:end]
        self.position = end
        return result

    def compact(self) -> int:
        first = self.read(1)[0]
        value = first & 0x3F
        more = bool(first & 0x40)
        shift = 6
        for index in range(1, 5):
            if not more:
                break
            byte = self.read(1)[0]
            if index == 4:
                if byte & 0xE0:
                    raise CurationError("Compact index exceeds 32 bits")
                value |= byte << shift
                more = False
            else:
                value |= (byte & 0x7F) << shift
                more = bool(byte & 0x80)
                shift += 7
        result = -value if first & 0x80 else value
        if not -(2**31) <= result < 2**31:
            raise CurationError("Compact index exceeds signed 32-bit range")
        return result

    def name(self, version: int) -> str:
        if version < 64:
            end = self.data.find(b"\0", self.position)
            if end < 0 or end - self.position > 1024:
                raise CurationError("Unterminated or oversized legacy name")
            return self.read(end - self.position + 1)[:-1].decode("latin1")
        length = self.compact()
        if not 0 < abs(length) <= 1024:
            raise CurationError("Invalid name length")
        if length < 0:
            raw = self.read(-length * 2)
            if raw[-2:] != b"\0\0":
                raise CurationError("Unterminated UTF-16 name")
            try:
                return raw[:-2].decode("utf-16-le")
            except UnicodeDecodeError as exc:
                raise CurationError("Invalid UTF-16 name") from exc
        raw = self.read(length)
        if raw[-1:] != b"\0":
            raise CurationError("Unterminated name")
        return raw[:-1].decode("latin1")


def inspect_package(data: bytes) -> dict:
    reader = PackageReader(data)
    signature, version, licensee, flags, nc, no, ec, eo, ic, io = struct.unpack(
        "<IHHIiiiiii", reader.read(36)
    )
    if signature != 0x9E2A83C1:
        raise CurationError("Not an Unreal package (bad signature)")
    if not 61 <= version <= 69:
        raise CurationError(f"Unsupported package version {version}; expected UE1 61-69")
    for label, count, offset, minimum_size in (
        ("name", nc, no, 5), ("export", ec, eo, 12), ("import", ic, io, 7)
    ):
        if count < 0 or count > len(data) // minimum_size:
            raise CurationError(f"Invalid {label} table count")
        if count and not 36 <= offset < len(data):
            raise CurationError(f"Invalid {label} table offset")
        if count and offset + count * minimum_size > len(data):
            raise CurationError(f"Truncated {label} table")
    reader.position = no
    names = []
    for _ in range(nc):
        names.append(reader.name(version))
        reader.read(4)

    def name_at(index: int) -> str:
        if not 0 <= index < len(names):
            raise CurationError(f"Invalid name reference {index}")
        return names[index]

    reader.position = io
    imports = []
    for _ in range(ic):
        class_package = name_at(reader.compact())
        class_name = name_at(reader.compact())
        outer = struct.unpack("<i", reader.read(4))[0]
        object_name = name_at(reader.compact())
        if not -ic <= outer <= ec:
            raise CurationError(f"Invalid import outer reference {outer}")
        imports.append((class_package, class_name, outer, object_name))
    dependencies = sorted({
        entry[3] for entry in imports
        if entry[1].casefold() == "package" and entry[2] == 0
    }, key=str.casefold)
    imported_classes = set()
    for index, entry in enumerate(imports):
        parts = [entry[3]]
        seen = {index}
        outer = entry[2]
        while outer < 0:
            parent = -outer - 1
            if parent in seen:
                raise CurationError("Cycle in import outer references")
            seen.add(parent)
            owner = imports[parent]
            parts.append(owner[3])
            outer = owner[2]
        if entry[1].casefold() == "class":
            imported_classes.add(".".join(reversed(parts)))
    return {
        "version": version, "licensee": licensee, "package_flags": flags,
        "name_count": nc, "export_count": ec, "import_count": ic,
        "direct_package_imports": dependencies,
        "imported_classes": sorted(imported_classes, key=str.casefold),
    }


def source_classes(root: Path) -> dict[str, str]:
    classes = {}
    for package in SOURCE_PACKAGES:
        for path in sorted((root / package / "Classes").glob("*.uc")):
            text = path.read_text(encoding="utf-8-sig", errors="replace")
            text = re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.DOTALL)
            match = re.search(r"\bclass\s+(\w+)\s+(?:extends|expands)\b", text, re.IGNORECASE)
            if match:
                qualified = f"{package}.{match[1]}"
                classes[qualified.casefold()] = qualified
    if not classes:
        raise CurationError(f"No UT99 source class declarations under {root}")
    return classes


def missing_project_classes(references: list[str], classes: dict[str, str]) -> list[str]:
    packages = {name.casefold() for name in SOURCE_PACKAGES}
    return sorted({
        name for name in references
        if name.split(".")[0].casefold() in packages and name.casefold() not in classes
    }, key=str.casefold)


def package_index(roots: list[Path]) -> dict[str, list[str]]:
    index: dict[str, list[str]] = defaultdict(list)
    for root in roots:
        for folder, suffix in PACKAGE_DIRS.items():
            directory = root / folder
            if directory.is_dir():
                for path in sorted(directory.iterdir()):
                    if path.is_file() and path.suffix.casefold() == suffix:
                        resolved = str(path.resolve())
                        if resolved not in index[path.stem.casefold()]:
                            index[path.stem.casefold()].append(resolved)
    return dict(index)


def inventory(root: Path, engine_root: Path | None = None) -> dict:
    root = root.resolve(strict=True)
    if not (root / "Maps").is_dir():
        raise CurationError(f"Missing Maps directory: {root}")
    classes = source_classes(root)
    roots = [root]
    if engine_root is not None:
        engine_root = engine_root.resolve(strict=True)
        if not (engine_root / "System").is_dir():
            raise CurationError(f"Engine root has no System directory: {engine_root}")
        roots.append(engine_root)
    packages = package_index(roots)
    records = []
    duplicates: dict[str, list[str]] = defaultdict(list)
    for path in sorted((root / "Maps").iterdir(), key=lambda p: p.name.casefold()):
        if not path.is_file() or path.suffix.casefold() != ".unr":
            continue
        data = path.read_bytes()
        digest = hashlib.sha256(data).hexdigest()
        duplicates[digest].append(path.name)
        record = {
            "file": path.name, "bytes": len(data), "sha256": digest,
            "status": "needs-editor-review",
            "name_flags": [flag for flag in ("missing", "copy", "alpha", "beta", "test")
                           if flag in path.stem.casefold()],
        }
        try:
            details = inspect_package(data)
        except CurationError as exc:
            record.update(status="blocked-package-inspection", error=str(exc))
        else:
            candidates = {
                name: packages.get(name.casefold(), [])
                for name in details["direct_package_imports"]
            }
            missing = [name for name, paths in candidates.items() if not paths]
            multiple = [name for name, paths in candidates.items() if len(paths) > 1]
            absent_classes = missing_project_classes(details["imported_classes"], classes)
            record.update(
                package=details, package_candidates=candidates,
                missing_direct_packages=missing, multiple_package_candidates=multiple,
                classes_absent_from_source=absent_classes,
            )
            if missing or absent_classes:
                record["status"] = "blocked-dependency-review"
            elif multiple:
                record["status"] = "needs-package-precedence-review"
        records.append(record)
    if not records:
        raise CurationError("No .unr maps found; refusing an empty success report")
    return {
        "schema_version": 1, "generated_utc": datetime.now(timezone.utc).isoformat(),
        "project_root": str(root), "engine_root": str(engine_root) if engine_root else None,
        "scope": "Maps/*.unr; direct imports only; package candidates are not load verification",
        "release_ready": False,
        "summary": {
            "maps": len(records),
            "inspection_errors": sum("error" in record for record in records),
            "maps_missing_direct_packages": sum(bool(r.get("missing_direct_packages")) for r in records),
            "maps_with_classes_absent_from_source": sum(bool(r.get("classes_absent_from_source")) for r in records),
            "maps_with_multiple_package_candidates": sum(bool(r.get("multiple_package_candidates")) for r in records),
            "exact_duplicate_groups": sum(len(names) > 1 for names in duplicates.values()),
        },
        "exact_duplicate_groups": [
            {"sha256": digest, "files": names}
            for digest, names in sorted(duplicates.items()) if len(names) > 1
        ],
        "maps": records,
    }


def write_report(path: Path, report: dict, protected_roots: list[Path]) -> None:
    resolved = path.resolve()
    for root in protected_roots:
        if resolved.is_relative_to(root.resolve()):
            raise CurationError(f"Output must be outside source/engine root: {root}")
    with resolved.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(report, stream, indent=2, ensure_ascii=True)
        stream.write("\n")


def compare_reference(root: Path, reference_root: Path) -> dict:
    root = root.resolve(strict=True)
    reference_root = reference_root.resolve(strict=True)
    classes = source_classes(root)
    for directory in (root / "Maps", reference_root / "Maps"):
        if not directory.is_dir():
            raise CurationError(f"Missing Maps directory: {directory}")
    current_by_hash: dict[str, list[str]] = defaultdict(list)
    current_by_name = {}
    for path in sorted((root / "Maps").iterdir()):
        if path.is_file() and path.suffix.casefold() == ".unr":
            digest = sha256(path)
            current_by_hash[digest].append(path.name)
            current_by_name[path.name.casefold()] = digest
    if not current_by_name:
        raise CurationError("No current maps to compare")
    records = []
    for path in sorted((reference_root / "Maps").iterdir(), key=lambda p: p.name.casefold()):
        if not path.is_file() or path.suffix.casefold() != ".unr":
            continue
        data = path.read_bytes()
        digest = hashlib.sha256(data).hexdigest()
        same_name = current_by_name.get(path.name.casefold())
        matches = current_by_hash.get(digest, [])
        record = {
            "file": path.name, "bytes": len(data), "sha256": digest,
            "current_exact_matches": matches,
            "current_same_name_sha256": same_name,
            "relationship": ("exact-content-match" if matches else
                             "same-name-different-content" if same_name else
                             "reference-only-content"),
            "status": "needs-version-and-gameplay-review",
        }
        try:
            details = inspect_package(data)
        except CurationError as exc:
            record.update(status="blocked-package-inspection", error=str(exc))
        else:
            absent = missing_project_classes(details["imported_classes"], classes)
            record.update(package=details, classes_absent_from_current_source=absent)
            if absent:
                record["status"] = "blocked-current-class-review"
        records.append(record)
    if not records:
        raise CurationError("No reference .unr maps found")
    binaries = []
    for path in sorted((reference_root / "System").glob("*.u")):
        current = root / "System" / path.name
        reference_hash = sha256(path)
        current_hash = sha256(current) if current.is_file() else None
        binaries.append({
            "file": path.name, "reference_sha256": reference_hash,
            "current_sha256": current_hash, "identical": reference_hash == current_hash,
        })
    return {
        "schema_version": 1, "generated_utc": datetime.now(timezone.utc).isoformat(),
        "project_root": str(root), "reference_root": str(reference_root),
        "scope": "Read-only map hashes/imports and .u hashes; no executable launch or package mixing",
        "version_order": "Not inferred: filenames and extraction timestamps do not prove newer or working",
        "release_ready": False,
        "summary": {
            "reference_maps": len(records),
            "exact_content_matches": sum(r["relationship"] == "exact-content-match" for r in records),
            "same_name_different_content": sum(r["relationship"] == "same-name-different-content" for r in records),
            "reference_only_content": sum(r["relationship"] == "reference-only-content" for r in records),
            "inspection_errors": sum("error" in r for r in records),
            "maps_with_classes_absent_from_current_source": sum(
                bool(r.get("classes_absent_from_current_source")) for r in records
            ),
        },
        "maps": records, "binary_comparison": binaries,
    }


def stage(root: Path, filename: str, expected_sha256: str, workspace: Path,
          engine_root: Path | None = None) -> dict:
    root = root.resolve(strict=True)
    if (Path(filename).name != filename or any(c in filename for c in '/\\:<>\"|?*')
            or Path(filename).suffix.casefold() != ".unr"):
        raise CurationError("--map must be a single .unr filename, not a path")
    source = (root / "Maps" / filename).resolve(strict=True)
    if not source.is_relative_to(root / "Maps"):
        raise CurationError("Map resolves outside the project's Maps directory")
    if not re.fullmatch(r"[0-9a-fA-F]{64}", expected_sha256):
        raise CurationError("--sha256 must contain exactly 64 hexadecimal characters")
    destination = workspace.resolve()
    protected = [root]
    if engine_root is not None:
        protected.append(engine_root.resolve(strict=True))
    if any(destination.is_relative_to(path) for path in protected):
        raise CurationError("Working directory must be outside source and engine roots")
    if destination.exists():
        raise CurationError("Working directory already exists; refusing to overwrite")
    before = sha256(source)
    if before != expected_sha256.lower():
        raise CurationError("Source hash changed since inventory; re-inventory before staging")
    inspect_package(source.read_bytes())
    destination.mkdir(parents=True, exist_ok=False)
    maps = destination / "Maps"
    maps.mkdir()
    copied = maps / source.name
    shutil.copy2(source, copied)
    if sha256(copied) != before or sha256(source) != before:
        raise CurationError("Copy verification failed; retain workspace for investigation")
    report = {
        "schema_version": 1, "status": "staged-unverified", "release_ready": False,
        "source": str(source), "source_sha256": before, "working_copy": str(copied),
        "dependencies_copied": False,
        "required_gates": [
            "resolve-direct-and-transitive-packages", "verify-ini-search-order",
            "editor-load-and-log-review", "save-as-new-revision",
            "bsp-lighting-paths-review", "mode-specific-playtest",
            "dedicated-server-two-client-test", "rights-and-release-review",
        ],
    }
    write_report(destination / "curation-job.json", report, protected)
    return report


def check_t3d(path: Path, root: Path) -> dict:
    text = path.read_text(encoding="utf-8-sig")
    classes = source_classes(root)
    actor_classes = re.findall(
        r"^\s*Begin\s+Actor\s+Class\s*=\s*([A-Za-z_]\w*(?:\.\w+)*)",
        text, flags=re.IGNORECASE | re.MULTILINE,
    )
    references = actor_classes + re.findall(
        r"\bClass'([\w.]+)'", text, flags=re.IGNORECASE
    )
    absent = missing_project_classes(references, classes)
    errors = []
    if not actor_classes:
        errors.append("No actor declarations found")
    for kind in ("Map", "Actor"):
        starts = len(re.findall(rf"^\s*Begin {kind}\b", text, re.IGNORECASE | re.MULTILINE))
        ends = len(re.findall(rf"^\s*End {kind}\b", text, re.IGNORECASE | re.MULTILINE))
        if starts != ends or (kind == "Map" and starts != 1):
            errors.append(f"Unbalanced or missing {kind} delimiters")
    if absent:
        errors.append("Project class references absent from source")
    return {
        "schema_version": 1, "file": str(path.resolve()), "ok": not errors,
        "release_ready": False, "errors": errors, "actor_count": len(actor_classes),
        "classes_absent_from_source": absent,
        "external_classes_not_checked": sorted({
            name for name in references
            if name.split(".")[0].casefold() not in {p.casefold() for p in SOURCE_PACKAGES}
        }),
        "warnings": (["IdentityDisc is a TournamentPickup, not the DeadlyDisc weapon"]
                     if any(c.casefold() == "utron.identitydisc" for c in actor_classes) else []),
        "scope": "Source class names and delimiter counts only; not property, geometry or engine validation",
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    scan = commands.add_parser("inventory", help="Inspect all top-level UT99 maps read-only")
    scan.add_argument("--engine-root", type=Path)
    scan.add_argument("--output", type=Path, required=True)
    copy = commands.add_parser("stage", help="Copy one hash-pinned map to a new workspace")
    copy.add_argument("--map", required=True)
    copy.add_argument("--sha256", required=True)
    copy.add_argument("--workspace", type=Path, required=True)
    copy.add_argument("--engine-root", type=Path)
    check = commands.add_parser("check-t3d", help="Check a generated T3D against UT99 source")
    check.add_argument("--file", type=Path, required=True)
    compare = commands.add_parser("compare-reference", help="Compare an extracted beta's Maps/System folders")
    compare.add_argument("--reference-root", type=Path, required=True)
    compare.add_argument("--output", type=Path, required=True)
    for command in (scan, copy, check, compare):
        command.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    args = parser.parse_args(argv)
    try:
        if args.command == "compare-reference":
            report = compare_reference(args.root, args.reference_root)
            write_report(args.output, report, [args.root, args.reference_root])
            print(json.dumps(report["summary"], indent=2))
            return 1 if (
                report["summary"]["inspection_errors"]
                or report["summary"]["maps_with_classes_absent_from_current_source"]
            ) else 0
        if args.command == "inventory":
            report = inventory(args.root, args.engine_root)
            roots = [args.root] + ([args.engine_root] if args.engine_root else [])
            write_report(args.output, report, roots)
            print(json.dumps(report["summary"], indent=2))
            return 1 if any(
                report["summary"][key] for key in (
                    "inspection_errors", "maps_missing_direct_packages",
                    "maps_with_classes_absent_from_source",
                )
            ) else 0
        if args.command == "stage":
            report = stage(args.root, args.map, args.sha256, args.workspace, args.engine_root)
        else:
            report = check_t3d(args.file, args.root)
        print(json.dumps(report, indent=2))
        return 0 if report.get("ok", True) else 1
    except (CurationError, OSError, UnicodeError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
