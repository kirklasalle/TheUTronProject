"""Restore missing `#exec` build inputs for the UTron packages, with provenance.

For every `#exec ... FILE=/ANIVFILE=/DATAFILE=` input that is absent from the
source tree, candidates are taken in this order:

  1. the same object exported from the shipped package in System/ (exact match
     for what players have today),
  2. the same object exported from the newest other compiled version of that
     package (archive backups, reference installs),
  3. a loose file with the expected name in `UTron Archive`, if every copy has
     the same bytes.

`#exec OBJ LOAD FILE=` packages are restored the same way from loose copies.
Nothing is overwritten. Ambiguous or unavailable inputs are reported, not
guessed. A provenance record is written next to each package source.

    python tools/restore_build_assets.py            # report only
    python tools/restore_build_assets.py --apply
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import sqlite3
import sys
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path, PureWindowsPath

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DB = ROOT / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3"
PACKAGES = ("UTron", "UTronMedia", "UTronMenu", "UTronBrowser", "UTronRecovery")
FILE_ARG = re.compile(r'(?i)\b(FILE|ANIVFILE|DATAFILE|ANIMFILE|MODELFILE)\s*=\s*(?:"([^"]+)"|(\S+))')
KEY_ARG = r'(?i)\b{}\s*=\s*(?:"([^"]+)"|(\S+))'
# Directories searched by name for OBJ LOAD packages (the build's Paths=).
PACKAGE_DIRS = ("System", "Textures", "Sounds", "Music")


def _arg(line: str, key: str) -> str | None:
    m = re.search(KEY_ARG.format(key), line)
    return (m.group(1) or m.group(2)) if m else None


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def exec_inputs(root: Path) -> list[dict]:
    """Every file input of every #exec directive in the UTron package sources."""
    out = []
    for pkg in PACKAGES:
        for uc in sorted((root / pkg / "Classes").glob("*.uc")):
            in_block = False
            for ln, line in enumerate(uc.read_text(encoding="latin1").splitlines(), 1):
                s = line.strip()
                # UCC ignores directives inside /* */ blocks.
                if in_block:
                    in_block = "*/" not in s
                    continue
                if s.startswith("/*"):
                    in_block = "*/" not in s
                    continue
                if not s.lower().startswith("#exec"):
                    continue
                words = s.split()
                directive = " ".join(words[1:3]).upper() if len(words) > 2 else ""
                for m in FILE_ARG.finditer(s):
                    rel = (m.group(2) or m.group(3)).replace("/", "\\")
                    obj = _arg(s, "MESH") if directive.startswith("MESH") else _arg(s, "NAME")
                    out.append({
                        "package": pkg, "class": uc.stem, "line": ln, "directive": directive, "key": m.group(1).upper(),
                        "file": rel, "object": obj, "group": _arg(s, "GROUP"),
                        "target_package": _arg(s, "PACKAGE") or pkg,
                    })
    return out


def resolve_target(root: Path, item: dict, engine_root: Path | None = None) -> Path | None:
    """Where the build will look for this input; None if an OBJ LOAD package is found by name.

    OBJ LOAD packages are resolved by name through the build's Paths, which
    include the project's and the engine's content folders.
    """
    rel = PureWindowsPath(item["file"])
    if item["directive"] == "OBJ LOAD":
        direct = (root / "System" / rel)
        if direct.exists():
            return None
        for base in (root, engine_root) if engine_root else (root,):
            if any((base / d / rel.name).exists() for d in PACKAGE_DIRS):
                return None
        return direct if ".." in rel.parts else root / {".utx": "Textures", ".uax": "Sounds", ".umx": "Music"}.get(rel.suffix.lower(), "System") / rel.name
    target = root / item["package"] / rel
    return None if target.exists() else target


def load_exports(library: Path, project_root: Path) -> dict:
    """(package, object path lowercased) -> list of exported candidates, best first."""
    idx = defaultdict(list)
    for marker in (library / "Exported").glob("*/*/export.json"):
        r = json.loads(marker.read_text(encoding="utf-8"))
        loaded = PureWindowsPath(r["loaded_from"])
        shipped = (not loaded.is_absolute() and loaded.parts[0].lower() == "system") or \
            str(loaded).lower().startswith(str(project_root / "System").lower())
        mtime = 0
        src = Path(r["loaded_from"]) if loaded.is_absolute() else project_root / r["loaded_from"]
        if src.exists():
            mtime = src.stat().st_mtime_ns
        entries = list(r["files"])
        mesh_marker = marker.parent / "meshes.json"
        if mesh_marker.exists():
            for f in json.loads(mesh_marker.read_text(encoding="utf-8"))["files"]:
                entries.append({"class": "Mesh", "object": f"{r['package']}.{Path(f['file']).name}", **f})
        for f in entries:
            key = (r["package"].lower(), f["object"].lower())
            idx[key].append({"rank": (0 if shipped else 1, -mtime), "package_sha256": r["sha256"],
                             "loaded_from": r["loaded_from"], "file": marker.parent / f["file"],
                             "sha256": f["sha256"], "object": f["object"], "shipped": shipped})
    for v in idx.values():
        v.sort(key=lambda c: c["rank"])
    return idx


def loose_files(db: Path) -> dict:
    con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
    idx = defaultdict(list)
    for root, path, name, sha in con.execute("select root, path, name, sha256 from files where status='ok'"):
        if path.lower().startswith("utron archive") and sha:
            idx[name.lower()].append((Path(root) / path, sha))
    con.close()
    return idx


def export_keys(item: dict) -> list[tuple[str, str]]:
    pkg = item["target_package"].strip('"').lower()
    obj = (item["object"] or "").strip('"')
    name = PureWindowsPath(item["file"]).name
    if item["directive"].startswith("MESH"):
        suffix = "_a.3d" if item["key"] == "ANIVFILE" else "_d.3d"
        return [(pkg, f"{pkg}.{obj}{suffix}".lower())]
    group = item["group"]
    keys = []
    if group:
        keys.append((pkg, f"{pkg}.{group}.{obj}".lower()))
    keys.append((pkg, f"{pkg}.{obj}".lower()))
    return keys


def choose(item: dict, exports: dict, loose: dict) -> dict:
    wanted_ext = PureWindowsPath(item["file"]).suffix.lower()
    if item["directive"] != "OBJ LOAD":
        cands = [c for key in export_keys(item) for c in exports.get(key, [])]
        for cand in cands:
            if cand["file"].suffix.lower() == wanted_ext or item["directive"].startswith("MESH"):
                return {"status": "exported", "source": cand}
        if cands:
            # e.g. the source imports a .jpg; UCC exports .pcx. Needs a source-side path change.
            return {"status": "exported-other-format", "source": cands[0]}
    copies = loose.get(PureWindowsPath(item["file"]).name.lower(), [])
    hashes = sorted({h for _p, h in copies})
    if len(hashes) == 1:
        return {"status": "loose", "source": {"file": copies[0][0], "sha256": hashes[0],
                                              "copies": len(copies)}}
    if hashes:
        return {"status": "ambiguous", "candidates": [{"file": str(p), "sha256": h} for p, h in copies][:10]}
    return {"status": "unavailable"}


def plan(root: Path, library: Path, db: Path, engine_root: Path | None = None) -> list[dict]:
    exports, loose = load_exports(library, root), loose_files(db)
    seen, rows = {}, []
    for item in exec_inputs(root):
        target = resolve_target(root, item, engine_root)
        if target is None:
            continue
        key = str(target).lower()
        if key in seen:
            seen[key]["referenced_by"].append(f"{item['package']}.{item['class']}:{item['line']}")
            continue
        row = dict(item, target=target, referenced_by=[f"{item['package']}.{item['class']}:{item['line']}"],
                   **choose(item, exports, loose))
        seen[key] = row
        rows.append(row)
    return rows


def apply(rows: list[dict], root: Path) -> list[dict]:
    restored = []
    for row in rows:
        if row["status"] not in ("exported", "loose"):
            continue
        src, target = Path(row["source"]["file"]), Path(row["target"])
        if target.exists():
            continue
        if sha256(src) != row["source"]["sha256"]:
            raise RuntimeError(f"Library file changed since export: {src}")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, target)
        restored.append(row)
    by_pkg = defaultdict(list)
    for row in restored:
        src = row["source"]
        by_pkg[row["package"]].append({
            "file": str(Path(row["target"]).relative_to(root)).replace("\\", "/"),
            "sha256": src["sha256"], "method": row["status"],
            "object": src.get("object"), "from_package": src.get("loaded_from"),
            "from_package_sha256": src.get("package_sha256"),
            "from_file": None if row["status"] == "exported" else str(Path(src["file"]).relative_to(root)),
            "referenced_by": row["referenced_by"],
        })
    for pkg, files in by_pkg.items():
        record = root / pkg / "asset-restoration.json"
        data = json.loads(record.read_text(encoding="utf-8")) if record.exists() else {"restorations": []}
        data["restorations"].append({"date_utc": datetime.now(timezone.utc).isoformat(),
                                     "tool": "tools/restore_build_assets.py", "files": files})
        record.write_text(json.dumps(data, indent=1), encoding="utf-8")
    return restored


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--library", type=Path, default=ROOT / "AssetLibrary")
    ap.add_argument("--database", type=Path, default=DEFAULT_DB)
    ap.add_argument("--engine-root", type=Path, default=Path(r"G:\UnrealTournament"))
    ap.add_argument("--apply", action="store_true", help="copy restorable inputs into the source tree")
    ap.add_argument("--report", type=Path, help="write the full plan as JSON")
    args = ap.parse_args(argv)
    rows = plan(ROOT, args.library, args.database, args.engine_root)
    counts = defaultdict(int)
    for r in rows:
        counts[(r["package"], r["status"])] += 1
    for (pkg, status), n in sorted(counts.items()):
        print(f"{pkg:12} {status:22} {n}")
    if args.report:
        args.report.write_text(json.dumps(rows, indent=1, default=str), encoding="utf-8")
    if args.apply:
        restored = apply(rows, ROOT)
        print(f"restored {len(restored)} file(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
