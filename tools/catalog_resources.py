"""Read-only resource discovery with a disposable, local SQLite catalogue."""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import sqlite3
import stat
import struct
import sys
import zipfile

from curate_maps import CurationError, PackageReader, sha256


DEFAULT_ROOT = Path(__file__).absolute().parents[1]
PACKAGES = {".u", ".unr", ".utx", ".uax", ".umx", ".ukx", ".usx", ".ut2", ".u2"}
CONTAINERS = {".zip", ".rar", ".7z", ".umod"}
SKIP_DIRS = {
    ".git", ".cache", "__pycache__", ".pytest_cache", ".mypy_cache",
    ".ruff_cache", "node_modules", ".venv", "venv", ".goliath_logs",
    ".goliath_backups",
}
SECRET_NAME = re.compile(
    r"(^|[._-])(credentials?|secrets?|passwords?|tokens?|id_rsa|id_ed25519|"
    r"private[-_]?key)([._-]|$)", re.I,
)


def credential_like(path: Path) -> bool:
    name = path.name.casefold()
    return (
        name == ".env" or name.startswith(".env.")
        or path.suffix.casefold() in {".pem", ".key", ".pfx", ".p12", ".kdbx"}
        or any(SECRET_NAME.search(part) for part in path.parts)
        or name in {"mcp.json", ".npmrc", ".pypirc", ".netrc", "credentials", "config"}
        or (".mcp" in [p.casefold() for p in path.parts]
            and ("config" in name or "settings" in name) and path.suffix == ".json")
        or any(p.casefold() in {".ssh", ".aws", ".azure"} for p in path.parts)
    )


def is_link(info: os.stat_result) -> bool:
    return stat.S_ISLNK(info.st_mode) or bool(
        getattr(info, "st_file_attributes", 0) & 0x400
    )


def package_symbols(data: bytes) -> tuple[dict, list[tuple[str, str, str]]]:
    """Decode UE1 tables, not serialized objects, geometry or gameplay behavior."""
    reader = PackageReader(data)
    signature, version, licensee, flags, nc, no, ec, eo, ic, io = struct.unpack(
        "<IHHIiiiiii", reader.read(36)
    )
    if signature != 0x9E2A83C1:
        raise CurationError("Not an Unreal package (bad signature)")
    if not 61 <= version <= 69:
        raise UnsupportedPackage(
            f"Unsupported package version {version}; only UE1 61-69 is decoded "
            "(UT2004/UE2 packages are metadata/hash only)"
        )
    for label, count, offset, minimum in (
        ("name", nc, no, 5), ("import", ic, io, 7), ("export", ec, eo, 12)
    ):
        if count < 0 or count > len(data) // minimum:
            raise CurationError(f"Invalid {label} count")
        if count and (offset < 36 or offset + count * minimum > len(data)):
            raise CurationError(f"Invalid or truncated {label} table")
    reader.position = no
    names = []
    for _ in range(nc):
        names.append(reader.name(version))
        reader.read(4)

    def name_at(index: int) -> str:
        if not 0 <= index < nc:
            raise CurationError(f"Invalid name reference {index}")
        return names[index]

    def check_ref(index: int) -> int:
        if not -ic <= index <= ec:
            raise CurationError(f"Invalid object reference {index}")
        return index

    reader.position = io
    imports = []
    for _ in range(ic):
        class_package = name_at(reader.compact())
        class_name = name_at(reader.compact())
        outer = check_ref(struct.unpack("<i", reader.read(4))[0])
        name = name_at(reader.compact())
        imports.append((name, outer, class_name, class_package))
    reader.position = eo
    exports = []
    for _ in range(ec):
        cls = check_ref(reader.compact())
        parent = check_ref(reader.compact())
        outer = check_ref(struct.unpack("<i", reader.read(4))[0])
        name = name_at(reader.compact())
        object_flags = struct.unpack("<I", reader.read(4))[0]
        size = reader.compact()
        offset = reader.compact() if size else 0
        if size < 0 or (size and (offset < 0 or offset + size > len(data))):
            raise CurationError("Invalid export serialized range")
        exports.append((name, outer, cls, parent, object_flags))

    def object_path(index: int) -> str:
        parts, seen = [], set()
        while index:
            if index in seen:
                raise CurationError("Cycle in object outer references")
            seen.add(index)
            entry = imports[-index - 1] if index < 0 else exports[index - 1]
            parts.append(entry[0])
            index = entry[1]
        return ".".join(reversed(parts))

    symbols = []
    for index, entry in enumerate(imports, 1):
        qualified = object_path(-index)
        if entry[2].casefold() == "class":
            symbols.append(("import-class", qualified, entry[2]))
    for index, entry in enumerate(exports, 1):
        cls = object_path(entry[2]) if entry[2] else "Core.Class"
        symbols.append(("export", object_path(index), cls))
    return {
        "kind": "ue1-package", "version": version, "licensee": licensee,
        "package_flags": flags, "names": nc, "imports": ic, "exports": ec,
    }, symbols


class UnsupportedPackage(CurationError):
    """A recognized package version outside the deliberately supported range."""


def uc_symbols(text: str) -> list[tuple[str, str, str]]:
    # Remove comments and strings together, so comment markers in strings cannot
    # expose bogus declarations. This is lexical evidence, not a UC compiler.
    text = re.sub(
        r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'',
        lambda match: "\n" * match.group().count("\n") + " ",
        text, flags=re.S,
    )
    result = []
    for match in re.finditer(
        r"\b(class|struct|enum|state)\s+(?:\([^)]*\)\s*)?(\w+)"
        r"(?:\s+(?:extends|expands)\s+([\w.]+))?", text, re.I,
    ):
        result.append(("uc-" + match[1].lower(), match[2], match[3] or ""))
    for match in re.finditer(
        r"\b(function|event|delegate)\b[^;{}()]*?\b(\w+)\s*\(", text, re.I,
    ):
        result.append(("uc-" + match[1].lower(), match[2], ""))
    for match in re.finditer(r"\bconst\s+(\w+)\s*=", text, re.I):
        result.append(("uc-const", match[1], ""))
    for match in re.finditer(r"\bvar(?:\s*\([^)]*\))?\s+([^;{}]+);", text, re.I):
        for declaration in match[1].split(","):
            name = re.search(r"(\w+)\s*(?:\[[^\]]*\])?\s*$", declaration)
            if name:
                result.append(("uc-var", name[1], ""))
    return result


def inspect(path: Path) -> tuple[dict, list[tuple[str, str, str]]]:
    suffix = path.suffix.casefold()
    if suffix == ".zip":
        # Read only the central directory: never extract/decompress member data.
        with zipfile.ZipFile(path) as archive:
            members = []
            symbols = []
            for member in archive.infolist():
                detail = {
                    "name": member.filename, "size": member.file_size,
                    "compressed_size": member.compress_size, "crc32": f"{member.CRC:08x}",
                    "encrypted": bool(member.flag_bits & 1),
                    "credential_like": credential_like(Path(member.filename.replace("/", "\\"))),
                }
                members.append(detail)
                symbols.append((
                    "zip-member", member.filename,
                    f"size={member.file_size} crc32={member.CRC:08x}",
                ))
        return {"kind": "container", "coverage": "zip-central-directory-only",
                "members": members, "member_count": len(members)}, symbols
    if suffix in CONTAINERS:
        return {"kind": "container", "coverage": "inventory-only",
                "inspection": "pending-unsupported-container", "format": suffix}, []
    if suffix in PACKAGES:
        return package_symbols(path.read_bytes())
    if suffix == ".uc":
        raw = path.read_bytes()
        encoding = "utf-16" if raw.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
        try:
            text = raw.decode(encoding)
        except UnicodeDecodeError:
            text = raw.decode("latin1")
        return {"kind": "unrealscript", "parser": "lexical"}, uc_symbols(text)
    if suffix == ".3d":
        with path.open("rb") as stream:
            first, second = struct.unpack("<HH", stream.read(4))
        if path.stem.casefold().endswith("_a"):
            return {"kind": "model-animation", "frames": first, "frame_bytes": second}, []
        if path.stem.casefold().endswith("_d"):
            return {"kind": "model-data", "polygons": first, "vertices": second}, []
        return {"kind": "model-unknown", "header_u16": [first, second]}, []
    return {"kind": "file"}, []


def connect(database: Path) -> sqlite3.Connection:
    database.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(database)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys=ON")
    version = conn.execute("PRAGMA user_version").fetchone()[0]
    if version not in (0, 1):
        conn.close()
        raise ValueError(f"Unsupported catalogue schema {version}")
    conn.executescript("""
        CREATE TABLE IF NOT EXISTS files (
            id INTEGER PRIMARY KEY, root TEXT NOT NULL, path TEXT NOT NULL,
            name TEXT NOT NULL, size INTEGER NOT NULL, mtime_ns INTEGER NOT NULL,
            sha256 TEXT, status TEXT NOT NULL, error TEXT, metadata TEXT NOT NULL,
            UNIQUE(root,path)
        );
        CREATE INDEX IF NOT EXISTS files_name ON files(name COLLATE NOCASE);
        CREATE INDEX IF NOT EXISTS files_path ON files(path COLLATE NOCASE);
        CREATE INDEX IF NOT EXISTS files_hash ON files(sha256);
        CREATE INDEX IF NOT EXISTS model_frames ON files(
            json_extract(metadata,'$.frames')
        ) WHERE json_extract(metadata,'$.kind')='model-animation';
        CREATE INDEX IF NOT EXISTS model_vertices ON files(
            json_extract(metadata,'$.vertices')
        ) WHERE json_extract(metadata,'$.kind')='model-data';
        CREATE TABLE IF NOT EXISTS symbols (
            file_id INTEGER NOT NULL REFERENCES files(id) ON DELETE CASCADE,
            kind TEXT NOT NULL, name TEXT NOT NULL, class TEXT NOT NULL
        );
        CREATE INDEX IF NOT EXISTS symbols_name ON symbols(name COLLATE NOCASE);
        CREATE INDEX IF NOT EXISTS symbols_class ON symbols(class COLLATE NOCASE);
        CREATE INDEX IF NOT EXISTS symbols_file ON symbols(file_id);
        CREATE VIRTUAL TABLE IF NOT EXISTS search_index USING fts5(
            text, tokenize='trigram'
        );
        CREATE TABLE IF NOT EXISTS runs (
            id INTEGER PRIMARY KEY, started_utc TEXT NOT NULL, report TEXT NOT NULL
        );
        PRAGMA user_version=1;
    """)
    return conn


def walk(root: Path, exclusions: list, errors: list, database: Path):
    """Yield metadata without following links; directory failures inhibit deletion."""
    stack = [root]
    while stack:
        directory = stack.pop()
        try:
            info = directory.lstat()
            if is_link(info):
                exclusions.append({"root": str(root), "path": str(directory),
                                   "reason": "reparse-or-symlink"})
                if directory == root:
                    errors.append({"root": str(root), "path": str(root),
                                   "error": "Root is a reparse point/symlink"})
                continue
            with os.scandir(directory) as entries:
                for entry in entries:
                    path = Path(entry.path)
                    try:
                        info = entry.stat(follow_symlinks=False)
                        if is_link(info):
                            exclusions.append({"root": str(root), "path": str(path),
                                               "reason": "reparse-or-symlink"})
                        elif stat.S_ISDIR(info.st_mode):
                            if entry.name.casefold() in SKIP_DIRS:
                                exclusions.append({"root": str(root), "path": str(path),
                                                   "reason": "git-or-generated-cache"})
                            else:
                                stack.append(path)
                        elif stat.S_ISREG(info.st_mode):
                            if path == database or path.name in {
                                database.name + "-wal", database.name + "-shm",
                                database.name + "-journal",
                            } and path.parent == database.parent:
                                exclusions.append({"root": str(root), "path": str(path),
                                                   "reason": "catalogue-data"})
                            else:
                                yield path, info
                        else:
                            exclusions.append({"root": str(root), "path": str(path),
                                               "reason": "non-regular-file"})
                    except OSError as exc:
                        errors.append({"root": str(root), "path": str(path), "error": str(exc)})
        except OSError as exc:
            errors.append({"root": str(root), "path": str(directory), "error": str(exc)})


def refresh(conn: sqlite3.Connection, roots: list[Path], database: Path,
            verify: bool = False) -> dict:
    started = datetime.now(timezone.utc).isoformat()
    report = {
        "started_utc": started, "roots": [], "scanned": 0, "updated": 0, "unchanged": 0, "hashed": 0,
        "deleted": 0, "exclusions": [], "errors": [], "unsupported": [],
    }
    for raw_root in roots:
        root = Path(os.path.abspath(raw_root))
        if str(root) in report["roots"]:
            continue
        report["roots"].append(str(root))
        previous = {
            row["path"]: row for row in conn.execute("SELECT * FROM files WHERE root=?", (str(root),))
        }
        seen, traversal_errors = set(), []
        for path, info in walk(root, report["exclusions"], traversal_errors, database):
            relative = str(path.relative_to(root))
            seen.add(relative)
            report["scanned"] += 1
            old = previous.get(relative)
            secret = credential_like(path)
            needs_container_inspection = (
                old and path.suffix.casefold() in CONTAINERS and not secret
                and json.loads(old["metadata"]).get("kind") != "container"
            )
            if (old and old["size"] == info.st_size and old["mtime_ns"] == info.st_mtime_ns
                    and old["status"] != "error" and not verify
                    and not needs_container_inspection
                    and (old["status"] == "excluded-content") == secret):
                report["unchanged"] += 1
                if secret:
                    report["exclusions"].append({
                        "root": str(root), "path": relative, "reason": "credential-like-content",
                    })
                if old["status"] == "unsupported":
                    report["unsupported"].append({
                        "root": str(root), "path": relative, "error": old["error"],
                    })
                continue
            digest, error, symbols = None, None, []
            metadata, status = {"kind": "file"}, "ok"
            try:
                current = path.lstat()
                if is_link(current) or not stat.S_ISREG(current.st_mode):
                    raise OSError("File became a link/reparse point or non-regular file")
                if secret:
                    status = "excluded-content"
                    report["exclusions"].append({
                        "root": str(root), "path": relative, "reason": "credential-like-content",
                    })
                else:
                    digest = sha256(path)
                    report["hashed"] += 1
                    try:
                        metadata, symbols = inspect(path)
                    except UnsupportedPackage as exc:
                        status, error = "unsupported", str(exc)
                        metadata = {"kind": "unsupported-package"}
                    except (ValueError, struct.error, zipfile.BadZipFile) as exc:
                        status, error = "error", str(exc)
                        metadata = (
                            {"kind": "container", "coverage": "inspection-failed", "format": path.suffix.casefold()}
                            if path.suffix.casefold() in CONTAINERS else {"kind": "parse-error"}
                        )
                after = path.lstat()
                if (is_link(after) or after.st_size != info.st_size
                        or after.st_mtime_ns != info.st_mtime_ns):
                    raise OSError("File changed during refresh; retry required")
            except (OSError, ValueError, struct.error) as exc:
                status, error, digest, symbols = "error", str(exc), None, []
            if status == "unsupported":
                report["unsupported"].append({"root": str(root), "path": relative, "error": error})
            elif status == "error":
                report["errors"].append({"root": str(root), "path": relative, "error": error})
            conn.execute("""
                INSERT INTO files(root,path,name,size,mtime_ns,sha256,status,error,metadata)
                VALUES(?,?,?,?,?,?,?,?,?)
                ON CONFLICT(root,path) DO UPDATE SET name=excluded.name,size=excluded.size,
                    mtime_ns=excluded.mtime_ns,sha256=excluded.sha256,status=excluded.status,
                    error=excluded.error,metadata=excluded.metadata
            """, (str(root), relative, path.name, info.st_size, info.st_mtime_ns,
                  digest, status, error, json.dumps(metadata)))
            file_id = conn.execute(
                "SELECT id FROM files WHERE root=? AND path=?", (str(root), relative)
            ).fetchone()[0]
            conn.execute("DELETE FROM symbols WHERE file_id=?", (file_id,))
            conn.executemany("INSERT INTO symbols VALUES(?,?,?,?)",
                             [(file_id, *symbol) for symbol in symbols])
            conn.execute("DELETE FROM search_index WHERE rowid=?", (file_id,))
            search_text = "\n".join([str(root), relative, path.name, digest or "",
                                      *(f"{kind} {name} {cls}" for kind, name, cls in symbols)])
            conn.execute("INSERT INTO search_index(rowid,text) VALUES(?,?)", (file_id, search_text))
            report["updated"] += 1
        report["errors"].extend(traversal_errors)
        if not traversal_errors:
            for relative in previous.keys() - seen:
                file_id = previous[relative]["id"]
                conn.execute("DELETE FROM search_index WHERE rowid=?", (file_id,))
                conn.execute("DELETE FROM files WHERE id=?", (file_id,))
                report["deleted"] += 1
    report["counts"] = dict(conn.execute("SELECT status,count(*) FROM files GROUP BY status"))
    report["files"] = conn.execute("SELECT count(*) FROM files").fetchone()[0]
    report["symbols"] = conn.execute("SELECT count(*) FROM symbols").fetchone()[0]
    report["container_coverage"] = [
        dict(row) for row in conn.execute("""
            SELECT root,path,status,json_extract(metadata,'$.coverage') AS coverage,
                json_extract(metadata,'$.member_count') AS member_count
            FROM files WHERE lower(path) LIKE '%.zip' OR lower(path) LIKE '%.rar'
                OR lower(path) LIKE '%.7z' OR lower(path) LIKE '%.umod'
            ORDER BY root,path
        """)
    ]
    report["ok"] = not report["errors"]
    report["finished_utc"] = datetime.now(timezone.utc).isoformat()
    conn.execute("INSERT INTO runs(started_utc,report) VALUES(?,?)", (started, json.dumps(report)))
    conn.commit()
    return report


def search(conn: sqlite3.Connection, query: str, limit: int = 50) -> list[dict]:
    if not query.strip():
        raise ValueError("Search text must not be empty")
    # Trigram MATCH gives indexed, literal, case-insensitive substring matching.
    # One/two-character queries cannot form a trigram and use a bounded LIKE fallback.
    if len(query) >= 3:
        rows = conn.execute("""
            SELECT files.* FROM search_index JOIN files ON files.id=search_index.rowid
            WHERE search_index MATCH ? ORDER BY files.root,files.path LIMIT ?
        """, ('"' + query.replace('"', '""') + '"', limit))
    else:
        literal = query.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
        rows = conn.execute("""
            SELECT files.* FROM search_index JOIN files ON files.id=search_index.rowid
            WHERE search_index.text LIKE ? ESCAPE '\\'
            ORDER BY files.root,files.path LIMIT ?
        """, ("%" + literal + "%", limit))
    results = []
    for row in rows:
        item = dict(row)
        item["metadata"] = json.loads(item["metadata"])
        item["symbols"] = [dict(s) for s in conn.execute(
            "SELECT kind,name,class FROM symbols WHERE file_id=?", (row["id"],)
        )]
        results.append(item)
    return results


def duplicates(conn: sqlite3.Connection, limit: int = 50) -> list[dict]:
    results = []
    for row in conn.execute("""
        SELECT sha256,count(*) AS copies FROM files WHERE sha256 IS NOT NULL
        GROUP BY sha256 HAVING count(*)>1 ORDER BY copies DESC,sha256 LIMIT ?
    """, (limit,)):
        results.append({
            "sha256": row["sha256"], "copies": row["copies"],
            "files": [dict(item) for item in conn.execute(
                "SELECT root,path,size,status FROM files WHERE sha256=? ORDER BY root,path",
                (row["sha256"],),
            )],
        })
    return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    parser.add_argument("--database", type=Path, help="Default: ROOT\\.mcp\\.cache\\utron-catalog\\catalog.sqlite3")
    commands = parser.add_subparsers(dest="command", required=True)
    refreshing = commands.add_parser("refresh")
    refreshing.add_argument("--stock-root", type=Path, action="append", default=[])
    refreshing.add_argument("--verify", action="store_true", help="Rehash even unchanged size/mtime")
    for name in ("search", "duplicates"):
        command = commands.add_parser(name)
        command.add_argument("--limit", type=int, default=50)
        if name == "search":
            command.add_argument("query")
    commands.add_parser("status")
    args = parser.parse_args(argv)
    database = Path(os.path.abspath(
        args.database or args.root / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3"
    ))
    try:
        if getattr(args, "limit", 1) < 1:
            raise ValueError("Limit must be positive")
        if args.command != "refresh" and not database.is_file():
            raise ValueError("Catalogue does not exist; run refresh first")
        conn = connect(database)
        try:
            if args.command == "refresh":
                output = refresh(conn, [args.root, *args.stock_root], database, args.verify)
            elif args.command == "search":
                output = search(conn, args.query, args.limit)
            elif args.command == "duplicates":
                output = duplicates(conn, args.limit)
            else:
                row = conn.execute("SELECT report FROM runs ORDER BY id DESC LIMIT 1").fetchone()
                output = json.loads(row[0]) if row else {"error": "No refresh recorded"}
        finally:
            conn.close()
        print(json.dumps(output, indent=2, ensure_ascii=True))
        return 1 if args.command == "refresh" and not output["ok"] else 0
    except (OSError, ValueError, sqlite3.Error) as exc:
        print(json.dumps({"ok": False, "error": str(exc)}), file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
