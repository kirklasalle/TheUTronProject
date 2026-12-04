"""Build an organized, de-duplicated view of `UTron Archive` for development.

The archive itself is never modified. Every distinct file (by SHA-256) is
placed once under <library>/Archive/<Category>/<ext>/<name>__<sha8><ext>, and
index.json / index.csv list each file's category, size, every original path and
how many distinct versions share its name.

Files are copied by default. --link uses NTFS hard links instead (no extra
space, but an edit to a linked file would also change the archive original).

    python tools/organize_archive.py --dry-run
    python tools/organize_archive.py
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import re
import shutil
import sqlite3
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path, PureWindowsPath

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DB = ROOT / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3"
CATEGORIES = {
    "Textures": {".pcx", ".bmp", ".tga", ".jpg", ".jpe", ".jpeg", ".gif", ".png", ".psd", ".dds", ".tif", ".tiff", ".ico"},
    "Sounds": {".wav", ".mp3", ".ogg", ".aif", ".aiff", ".voc"},
    "Music": {".umx", ".mod", ".s3m", ".it", ".xm", ".mid", ".midi"},
    "Models": {".3d", ".psk", ".psa", ".pskx", ".3ds", ".max", ".obj", ".lwo", ".ase", ".skme", ".skmm", ".md3", ".mdl"},
    "Scripts": {".uc", ".~uc", ".uci", ".int", ".ini", ".t3d", ".ucl", ".h", ".cpp", ".pas", ".tcl", ".py", ".js"},
    "Packages": {".u", ".utx", ".uax", ".usx", ".ukx"},
    "Maps": {".unr", ".ut2"},
    "Docs": {".txt", ".htm", ".html", ".doc", ".docx", ".rtf", ".pdf", ".md", ".xml", ".csv", ".xls", ".xlsx"},
    "Video": {".avi", ".mpg", ".mpeg", ".mov", ".wmv", ".mp4", ".bik"},
    "Containers": {".zip", ".umod", ".rar", ".7z", ".cab", ".iso"},
    "Programs": {".exe", ".dll", ".bat", ".cmd", ".com", ".msi", ".lnk"},
}
EXT_CATEGORY = {ext: cat for cat, exts in CATEGORIES.items() for ext in exts}
UNSAFE = re.compile(r'[<>:"/\\|?*\x00-\x1f]')


def category(name: str) -> str:
    return EXT_CATEGORY.get(PureWindowsPath(name).suffix.lower(), "Other")


def target_name(name: str, sha: str) -> str:
    p = PureWindowsPath(name)
    stem = UNSAFE.sub("_", p.stem).strip(" .") or "unnamed"
    return f"{stem[:80]}__{sha[:8]}{p.suffix.lower()}"


def collect(db: Path) -> list[dict]:
    con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
    groups: dict[str, dict] = {}
    for root, path, name, size, sha in con.execute(
            "select root, path, name, size, sha256 from files where status='ok' and sha256 is not null "
            "and path like 'UTron Archive%' order by path"):
        g = groups.setdefault(sha, {"sha256": sha, "name": name, "size": size, "paths": []})
        g["paths"].append(path)
    con.close()
    versions = defaultdict(set)
    for g in groups.values():
        versions[g["name"].lower()].add(g["sha256"])
    rows = []
    for g in groups.values():
        cat = category(g["name"])
        ext = PureWindowsPath(g["name"]).suffix.lower().lstrip(".") or "noext"
        rows.append({**g, "category": cat,
                     "library_path": f"Archive/{cat}/{ext}/{target_name(g['name'], g['sha256'])}",
                     "copies": len(g["paths"]), "name_versions": len(versions[g["name"].lower()])})
    return sorted(rows, key=lambda r: r["library_path"].lower())


def build(rows: list[dict], library: Path, project_root: Path, link: bool) -> Counter:
    stats = Counter()
    for r in rows:
        dest = library / r["library_path"]
        if dest.exists():
            stats["present"] += 1
            continue
        src = project_root / r["paths"][0]
        if not src.exists():
            stats["source-missing"] += 1
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        if link:
            os.link(src, dest)
        else:
            shutil.copy2(src, dest)
        stats["linked" if link else "copied"] += 1
    return stats


def write_index(rows: list[dict], library: Path) -> None:
    out = library / "Archive"
    out.mkdir(parents=True, exist_ok=True)
    summary = defaultdict(lambda: {"files": 0, "bytes": 0})
    for r in rows:
        summary[r["category"]]["files"] += 1
        summary[r["category"]]["bytes"] += r["size"]
    (out / "index.json").write_text(json.dumps({
        "generated_utc": datetime.now(timezone.utc).isoformat(),
        "source": "UTron Archive (read-only); distinct files by SHA-256",
        "categories": dict(sorted(summary.items())), "files": rows}, indent=1), encoding="utf-8")
    with (out / "index.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["category", "library_path", "name", "size", "sha256", "copies", "name_versions", "first_original_path"])
        for r in rows:
            w.writerow([r["category"], r["library_path"], r["name"], r["size"], r["sha256"], r["copies"],
                        r["name_versions"], r["paths"][0]])


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--database", type=Path, default=DEFAULT_DB)
    ap.add_argument("--library", type=Path, default=ROOT / "AssetLibrary")
    ap.add_argument("--link", action="store_true", help="hard-link instead of copying")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args(argv)
    rows = collect(args.database)
    cats = Counter(r["category"] for r in rows)
    size = sum(r["size"] for r in rows)
    print(f"{len(rows)} distinct archive files, {size / 1e9:.2f} GB: " + ", ".join(f"{k} {v}" for k, v in sorted(cats.items())))
    if args.dry_run:
        return 0
    stats = build(rows, args.library, ROOT, args.link)
    write_index(rows, args.library)
    print(dict(stats))
    return 0


if __name__ == "__main__":
    sys.exit(main())
