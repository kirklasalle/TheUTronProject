"""Export compiled UTron packages into a browsable, hash-indexed asset library.

Every distinct UTron-related .u/.utx/.uax package found by the resource
catalogue (project tree and `UTron Archive`) is exported with UCC
`batchexport` from an isolated copy of the engine's System folder:

    textures -> .pcx (lossless for 8-bit palettised textures)
    sounds   -> .wav
    classes  -> .uc   (code packages only)

Sources are never modified. Output goes to <library>/Exported/<Package>/<sha12>/
with an export.json per package and an index.json across all packages.
UCC cannot export meshes; pass --umodel to export them with UE Viewer as
Unreal .3d pairs (UE Viewer compacts material slots; see restore_vertex_slots.py).

    python tools/export_assets.py --dry-run
    python tools/export_assets.py --scope project
    python tools/export_assets.py --scope all
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import sqlite3
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path, PureWindowsPath

sys.path.insert(0, str(Path(__file__).resolve().parent))
import extract_vertex_mesh as evm  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DB = ROOT / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3"
PACKAGE_EXTS = (".u", ".utx", ".uax")
EXPORTED_LINE = re.compile(r"^Exported (\S+) (\S+) to (.+?)\s*$")
EXPORT_PLAN = {
    ".u": [("texture", "pcx", "Textures"), ("sound", "wav", "Sounds"), ("class", "uc", "Classes")],
    ".utx": [("texture", "pcx", "Textures")],
    ".uax": [("sound", "wav", "Sounds")],
}


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _inside(path: Path, parent: Path) -> bool:
    try:
        path.resolve().relative_to(parent.resolve())
        return True
    except ValueError:
        return False


def discover_packages(db: Path, project_root: Path, scope: str, extra_roots=()) -> list[dict]:
    """Distinct-by-hash packages, excluding byte-identical copies of engine-only packages."""
    con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
    rows = con.execute("select root, path, sha256, size, mtime_ns from files where status='ok' and sha256 is not null").fetchall()
    con.close()
    proj = str(project_root)
    engine_hashes = {sha for root, _p, sha, _s, _m in rows if not root.lower().startswith(proj.lower())}
    project_stems = {PureWindowsPath(p).stem.lower() for root, p, _h, _s, _m in rows
                     if root.lower().startswith(proj.lower()) and not p.lower().startswith("utron archive")
                     and PureWindowsPath(p).suffix.lower() in PACKAGE_EXTS}
    by_hash: dict[str, dict] = {}
    for root, path, sha, size, mtime in rows:
        if not root.lower().startswith(proj.lower()):
            continue
        ext = PureWindowsPath(path).suffix.lower()
        if ext not in PACKAGE_EXTS:
            continue
        in_archive = path.lower().startswith("utron archive")
        if scope == "project" and in_archive:
            continue
        if scope == "archive" and not in_archive:
            continue
        stem = PureWindowsPath(path).stem
        if sha in engine_hashes and stem.lower() not in project_stems:
            continue  # a stock or third-party engine package copied into the archive
        entry = by_hash.setdefault(sha, {"sha256": sha, "name": stem, "ext": ext, "size": size, "paths": []})
        entry["paths"].append({"path": str(project_root / path), "mtime_ns": mtime, "archive": in_archive})
    if scope != "project":
        # Reference trees outside the catalogue (e.g. a newer working beta install).
        for extra in extra_roots:
            for f in sorted(Path(extra).rglob("*")):
                if f.suffix.lower() not in PACKAGE_EXTS or not f.is_file():
                    continue
                sha = sha256(f)
                if sha in engine_hashes and f.stem.lower() not in project_stems:
                    continue
                entry = by_hash.setdefault(sha, {"sha256": sha, "name": f.stem, "ext": f.suffix.lower(),
                                                 "size": f.stat().st_size, "paths": []})
                entry["paths"].append({"path": str(f), "mtime_ns": f.stat().st_mtime_ns, "archive": True})
    for entry in by_hash.values():
        # Prefer the live project copy, then the newest archive copy, as the load location.
        entry["paths"].sort(key=lambda p: (p["archive"], -p["mtime_ns"]))
        # UE1 names a package after its file, so the load copy decides the name.
        entry["name"] = PureWindowsPath(entry["paths"][0]["path"]).stem
    return sorted(by_hash.values(), key=lambda e: (e["name"].lower(), e["sha256"]))


def prepare_engine(workspace: Path, engine_root: Path) -> Path:
    system = workspace / "System"
    if (system / "ucc.exe").exists():
        return system
    system.mkdir(parents=True)
    for pattern in ("ucc.exe", "*.dll", "*.u", "*.int", "Default.ini", "User.ini"):
        for f in (engine_root / "System").glob(pattern):
            shutil.copy2(f, system / f.name)
    localized = engine_root / "SystemLocalized"
    if localized.is_dir():
        shutil.copytree(localized, workspace / "SystemLocalized")
    return system


def search_paths(package_path: Path, project_root: Path, engine_root: Path) -> list[str]:
    dirs = [package_path.parent]
    # Archive backups mirror the UT layout; resolve dependencies from the same backup first.
    for parent in (package_path.parent.parent, package_path.parent.parent.parent):
        for sub in ("System", "Textures", "Sounds", "Music"):
            if (parent / sub).is_dir():
                dirs.append(parent / sub)
    for base in (project_root, engine_root):
        dirs += [base / "System", base / "Textures", base / "Sounds", base / "Music"]
    out, seen = [], set()
    for d in dirs:
        key = str(d).lower()
        if key in seen or not d.is_dir():
            continue
        seen.add(key)
        # Code packages first so 'UTron' resolves to UTron.u before UTron.utx.
        out += [f"Paths={d}\\*.u", f"Paths={d}\\*.utx", f"Paths={d}\\*.uax", f"Paths={d}\\*.umx"]
    return out


def write_ini(system: Path, paths: list[str]) -> Path:
    ini = (system / "Default.ini").read_text(encoding="latin1")
    if "[Core.System]" not in ini:
        raise RuntimeError("Unsupported Default.ini layout")
    ini = re.sub(r"(?m)^Paths=.*\r?\n", "", ini)
    ini = ini.replace("[Core.System]", "[Core.System]\r\n" + "\r\n".join(paths), 1)
    target = system / "Export.ini"
    target.write_text(ini, encoding="latin1")
    return target


def run_export(system: Path, package: Path, cls: str, ext: str, out_dir: Path, timeout: int) -> tuple[int, str]:
    out_dir.mkdir(parents=True, exist_ok=True)
    cmd = [str(system / "ucc.exe"), "batchexport", str(package), cls, ext, str(out_dir), "INI=Export.ini", "-nohomedir"]
    try:
        proc = subprocess.run(cmd, cwd=system, capture_output=True, text=True, errors="replace", timeout=timeout)
        return proc.returncode, proc.stdout + proc.stderr
    except subprocess.TimeoutExpired as e:
        return -1, (e.stdout or "") + "\nTIMEOUT"


def export_package(entry: dict, library: Path, system: Path, project_root: Path, engine_root: Path, timeout: int) -> dict:
    out = library / "Exported" / entry["name"] / entry["sha256"][:12]
    marker = out / "export.json"
    if marker.exists():
        return json.loads(marker.read_text(encoding="utf-8"))
    source = Path(entry["paths"][0]["path"])
    # Load from a private copy whose name equals the package name; nothing writes to the source.
    stage = system.parent / "stage" / entry["sha256"][:12]
    stage.mkdir(parents=True, exist_ok=True)
    staged = stage / source.name
    if not staged.exists():
        shutil.copy2(source, staged)
    if sha256(staged) != entry["sha256"]:
        raise RuntimeError(f"Source changed since cataloguing: {source}")
    write_ini(system, search_paths(source, project_root, engine_root))
    result = {"package": entry["name"], "ext": entry["ext"], "sha256": entry["sha256"], "size": entry["size"],
              "sources": [p["path"] for p in entry["paths"]], "loaded_from": entry["paths"][0]["path"],
              "exported_utc": datetime.now(timezone.utc).isoformat(), "runs": [], "files": []}
    for cls, ext, sub in EXPORT_PLAN[entry["ext"]]:
        code, log = run_export(system, staged, cls, ext, out / sub, timeout)
        exported = 0
        for line in log.splitlines():
            m = EXPORTED_LINE.match(line.strip())
            if not m:
                continue
            f = Path(m.group(3))
            if f.exists():
                exported += 1
                result["files"].append({"class": m.group(1), "object": m.group(2),
                                        "file": str(f.relative_to(out)).replace("\\", "/"),
                                        "bytes": f.stat().st_size, "sha256": sha256(f)})
        errors = [l.strip() for l in log.splitlines() if re.search(r"(?i)failed|error|can't find|timeout", l)
                  and "0 error(s)" not in l][:10]
        result["runs"].append({"class": cls, "ext": ext, "exit": code, "exported": exported, "errors": errors})
        if exported == 0 and (out / sub).exists() and not any((out / sub).iterdir()):
            (out / sub).rmdir()
    result["ok"] = all(r["exit"] == 0 for r in result["runs"])
    out.mkdir(parents=True, exist_ok=True)
    marker.write_text(json.dumps(result, indent=1), encoding="utf-8")
    shutil.rmtree(stage, ignore_errors=True)
    return result


UMODEL_LINE = re.compile(r"^Exporting (\w+) (\S+) to (.+?)\s*$")


def _umodel(cmd: list[str], timeout: int) -> tuple[int, str]:
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=timeout)
        return proc.returncode, proc.stdout + proc.stderr
    except subprocess.TimeoutExpired:
        return -1, "TIMEOUT"


LIST_LINE = re.compile(r"^\s*\d+\s+[0-9A-Fa-f]+\s+[0-9A-Fa-f]+\s+(Mesh|LodMesh)\s+(\S+)\s*$")


def export_meshes(library: Path, umodel: Path, timeout: int) -> int:
    """Export vertex/LOD meshes of every exported package with UE Viewer (UCC cannot).

    A whole-package export aborts on the first unreadable object, so on failure
    each mesh is exported individually and per-mesh failures are recorded.
    """
    done = 0
    for marker in sorted((library / "Exported").glob("*/*/export.json")):
        r = json.loads(marker.read_text(encoding="utf-8"))
        target = marker.parent / "meshes.json"
        if r["ext"] not in (".u", ".utx") or target.exists():
            continue
        source = Path(r["loaded_from"])
        if not source.is_absolute():
            source = ROOT / source
        if not source.exists() or sha256(source) != r["sha256"]:
            continue
        tmp = marker.parent / "_umodel"
        shutil.rmtree(tmp, ignore_errors=True)
        base = [str(umodel), "-export", "-notex", "-nooverwrite", f"-out={tmp}", f"-path={source.parent}", str(source)]
        code, log = _umodel(base, timeout)
        failed, extracted = [], []
        if code != 0:
            pkg_reader = evm.Package(source.read_bytes())
            _c, listing = _umodel([str(umodel), "-list", f"-path={source.parent}", str(source)], timeout)
            names = [m.group(2) for m in map(LIST_LINE.match, listing.splitlines()) if m]
            for name in names:
                if list(tmp.rglob(f"{name}_d.3d")):
                    continue
                c, one = _umodel(base + [name], timeout)
                log += one
                if c != 0 or not list(tmp.rglob(f"{name}_d.3d")):
                    error = next((l for l in one.splitlines() if "ERROR" in l.upper()), "no output")
                    try:
                        # Non-LOD meshes UE Viewer cannot read are decoded directly.
                        mesh = evm.read_mesh(pkg_reader, pkg_reader.find(name))
                        evm.write_3d(mesh, name, tmp / "extracted")
                        extracted.append({"mesh": name, "umodel_error": error,
                                          "one_based_indices_fixed": mesh["one_based_indices_fixed"]})
                    except Exception as exc:  # noqa: BLE001 - recorded, not fatal
                        failed.append({"mesh": name, "error": error, "extractor_error": str(exc)})
        files = []
        meshes = marker.parent / "Meshes"
        for f in sorted(tmp.rglob("*.3d")) if tmp.exists() else []:
            meshes.mkdir(exist_ok=True)
            dest = meshes / f.name
            if not dest.exists():
                shutil.move(str(f), dest)
            files.append({"file": f"Meshes/{f.name}", "bytes": dest.stat().st_size, "sha256": sha256(dest)})
        shutil.rmtree(tmp, ignore_errors=True)
        exported = sorted({m.group(2) for m in map(UMODEL_LINE.match, log.splitlines()) if m})
        target.write_text(json.dumps({"tool": str(umodel), "tool_sha256": sha256(umodel), "whole_package_exit": code,
                                      "meshes": exported, "extracted_directly": extracted,
                                      "failed": failed, "files": files}, indent=1), encoding="utf-8")
        done += 1
        if files or failed:
            print(f"meshes {r['package']}{r['ext']} {r['sha256'][:12]}: {len(files)} file(s), "
                  f"{len(extracted)} decoded directly, {len(failed)} failed", flush=True)
    return done

def write_index(library: Path) -> dict:
    packages = []
    for marker in sorted((library / "Exported").glob("*/*/export.json")):
        r = json.loads(marker.read_text(encoding="utf-8"))
        packages.append({"package": r["package"], "ext": r["ext"], "sha256": r["sha256"], "ok": r["ok"],
                         "dir": str(marker.parent.relative_to(library)).replace("\\", "/"),
                         "sources": r["sources"], "counts": {x["class"]: x["exported"] for x in r["runs"]},
                         "mesh_files": len(json.loads((marker.parent / "meshes.json").read_text(encoding="utf-8"))["files"])
                         if (marker.parent / "meshes.json").exists() else 0,
                         "errors": [e for x in r["runs"] for e in x["errors"]][:5]})
    index = {"generated_utc": datetime.now(timezone.utc).isoformat(), "packages": packages,
             "totals": {"packages": len(packages), "ok": sum(p["ok"] for p in packages),
                        "files": sum(sum(p["counts"].values()) for p in packages)}}
    (library / "Exported" / "index.json").write_text(json.dumps(index, indent=1), encoding="utf-8")
    return index


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--database", type=Path, default=DEFAULT_DB)
    ap.add_argument("--library", type=Path, default=ROOT / "AssetLibrary")
    ap.add_argument("--engine-root", type=Path, default=Path(r"G:\UnrealTournament"))
    ap.add_argument("--workspace", type=Path, default=Path(r"C:\UTronWork\export-engine"))
    ap.add_argument("--scope", choices=["project", "archive", "all"], default="project")
    ap.add_argument("--only", help="comma-separated package names")
    ap.add_argument("--extra-root", action="append", default=[], type=Path,
                    help="additional read-only reference tree to export from (scope archive/all)")
    ap.add_argument("--timeout", type=int, default=300)
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--umodel", type=Path, help="UE Viewer executable; exports meshes from code packages")
    args = ap.parse_args(argv)

    for protected in (ROOT, args.engine_root):
        if _inside(args.workspace, protected):
            ap.error("--workspace must be outside the project and engine trees")
    packages = discover_packages(args.database, ROOT, args.scope, args.extra_root)
    if args.only:
        wanted = {n.strip().lower() for n in args.only.split(",")}
        packages = [p for p in packages if p["name"].lower() in wanted]
    print(f"{len(packages)} distinct package(s) in scope '{args.scope}'")
    if args.dry_run:
        for p in packages:
            print(f"  {p['name']}{p['ext']}  {p['sha256'][:12]}  {p['paths'][0]['path']}")
        return 0
    system = prepare_engine(args.workspace, args.engine_root)
    failures = 0
    for i, p in enumerate(packages, 1):
        r = export_package(p, args.library, system, ROOT, args.engine_root, args.timeout)
        failures += not r["ok"]
        print(f"[{i}/{len(packages)}] {p['name']}{p['ext']} {p['sha256'][:12]} ok={r['ok']} files={len(r['files'])}", flush=True)
    if args.umodel:
        export_meshes(args.library, args.umodel, args.timeout)
    index = write_index(args.library)
    print(json.dumps(index["totals"]))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
