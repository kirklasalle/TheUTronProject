# UTron local resource catalogue

`tools\catalog_resources.py` maintains a **preservation-first discovery index**.
It never edits, extracts, converts, deploys, or launches source assets. Its default
database is:

```text
D:\Projects\GameDevelopment\TheUTronProject\.mcp\.cache\utron-catalog\catalog.sqlite3
```

Existing `.mcp` services, configuration and nested Git repositories are not
modified. The catalogue is disposable generated data, not an authoritative asset
store. No network, engine, external Python dependencies or MCP service is needed.
Python's SQLite must support FTS5 with the `trigram` tokenizer (SQLite 3.34+).

**Local management is distinct from the unrelated network `.mcp` services.**
The directory is the managed storage location, not implicit server registration.
The project already contains an ignored, independently versioned `.mcp` fleet;
this tool neither calls that fleet nor edits its secret-bearing registrations.
The optional `tools\catalog_mcp_server.py` exposes only local read-only
`catalogue_status`, `catalogue_search` and `catalogue_duplicates` tools using
FastMCP **stdio**, not HTTP/SSE. It never refreshes, opens a listening port or
uploads catalogue data. The MCP client receives requested results locally; that
client's own subsequent handling of results is outside this adapter's control.

### Optional local stdio MCP registration

The selected `python` initially lacked `mcp`. Optional dependencies were installed
only under the owned cache from `tools\requirements-catalog-mcp.txt`:

```powershell
py -3.15 -m pip install --require-hashes --no-deps --target '.mcp\.cache\utron-catalog\python-deps' -r tools\requirements-catalog-mcp.lock
$env:PYTHONPATH = 'D:\Projects\GameDevelopment\TheUTronProject\.mcp\.cache\utron-catalog\python-deps'
python tools\catalog_mcp_server.py
```

Dependency installation may contact the package index; serving/querying is local
and has no network calls. The global Python environment and existing nested
`.mcp` service registrations are unchanged. Tested installed MCP version: 1.30.0. `requirements-catalog-mcp.lock` pins every package by version and SHA-256 for CPython 3.15/win_amd64; the cache's binary wheels only load in that interpreter, and `test_catalog_mcp_server.py` launches the adapter with the matching interpreter (via the `py` launcher) or skips with the reason.
The manifest accepts MCP 1.x; future resolutions can differ, so retest after
reinstalling. Deleting the owned cache also removes these optional dependencies.

Add the following **manually to a separate trusted client registration**, adapting
the client-specific top-level schema if needed. This example uses VS Code's
`servers` schema; it is a snippet, not an edit to existing secret-bearing configs.
Set `command` to the absolute Python executable used for the local install if
the client resolves a different `python`.

```json
{
  "servers": {
    "utron-local-catalogue": {
      "type": "stdio",
      "command": "python",
      "args": [
        "D:\\Projects\\GameDevelopment\\TheUTronProject\\tools\\catalog_mcp_server.py"
      ],
      "env": {
        "PYTHONPATH": "D:\\Projects\\GameDevelopment\\TheUTronProject\\.mcp\\.cache\\utron-catalog\\python-deps"
      }
    }
  }
}
```

The database defaults to this project's managed catalogue regardless of client
working directory; `--database` can explicitly select another local catalogue.
Connections use SQLite URI `mode=ro` plus `query_only=ON`: neither schema setup nor
file creation is permitted. Search/duplicate limits must be 1–100. Run CLI
`refresh` separately before querying; missing databases produce tool errors.
Only stdio protocol messages go to stdout; FastMCP diagnostics use stderr.
Finish a CLI refresh before querying or running the live-database MCP tests.
Refresh holds a write transaction; concurrent readers can explicitly fail with
`database is locked`. Retry after refresh completes, not against partial results.

```powershell
$env:PYTHONPATH = 'D:\Projects\GameDevelopment\TheUTronProject\.mcp\.cache\utron-catalog\python-deps'
python -m unittest discover -s tools -p test_catalog_mcp_server.py -v
```

The adapter tests initialize a real subprocess MCP session, verify `tools/list`,
call status/search/duplicates against the real database, reject invalid searches,
and check that database size/mtime do not change. Detailed protocol evidence is
retained in `.mcp\.cache\utron-catalog\mcp-protocol-validation.json`.

## Commands

Run from the project root:

```powershell
python tools\catalog_resources.py refresh --stock-root 'G:\UnrealTournament'
python tools\catalog_resources.py status
python tools\catalog_resources.py search baton --limit 25
python tools\catalog_resources.py search JaiLai --limit 25
python tools\catalog_resources.py search disc --limit 100
python tools\catalog_resources.py search 'Core.Mesh'
python tools\catalog_resources.py search JaiLaiAnims
python tools\catalog_resources.py search Animation
python tools\catalog_resources.py search '.psk'
python tools\catalog_resources.py search '.psa'
python tools\catalog_resources.py duplicates --limit 25
python tools\catalog_resources.py refresh --verify --stock-root 'G:\UnrealTournament'
python -m unittest discover -s tools -p test_catalog_resources.py -v
```

Global `--root` and optional `--database` go **before** the subcommand.
`--stock-root` is repeatable and is optional: omit it for project-only discovery.
External roots are read-only context, never copied into the project. Refresh
every desired root explicitly; roots omitted from a later refresh remain in the
catalogue with their previous snapshot. `status` shows the last refresh report,
including which roots it actually scanned.
“Stock root” describes installation context, not a claim that every file there
is pristine stock: installed mods and backups beneath that root are also included.

All commands emit JSON. Search returns root, relative path, filename, size,
mtime in nanoseconds, SHA-256, status, structured metadata and exported/source
symbols. Search is a literal case-insensitive substring query, not FTS syntax.
Three-or-more-character queries use the trigram index; shorter queries use a
LIKE scan with a result limit. Names, paths, hashes, imported classes, exported
object paths/classes and UC declarations are searchable. Dedicated SQLite indexes
also cover filenames, paths, hashes, symbol names and classes. Duplicate groups
use full SHA-256, not filenames; credential-like files have no hash and cannot
participate. Increase `--limit` when the result count reaches the limit.

Model frame/vertex counts are structured JSON metadata with SQLite expression
indexes. For example, an offline SQL consumer can use:

```sql
SELECT root, path, json_extract(metadata, '$.frames') AS frames
FROM files
WHERE json_extract(metadata, '$.kind') = 'model-animation'
  AND json_extract(metadata, '$.frames') = 12;
```

## Scope and safeguards

The walker includes the **entire `UTron Archive`**, not only active package
directories: original filenames and nested paths remain intact. Code,
documentation, models, textures, maps, screenshots, archives and other regular
project files receive filesystem metadata and, where permitted, hashes.
ZIP containers are indexed as files **and by central-directory member names**,
uncompressed/compressed sizes, CRC32 and encryption flag. No member is opened,
decompressed or extracted, even for traversal-style paths such as `../...`.
Member names appear as `zip-member` symbols and are included in indexed search;
their payload object names/UC declarations are not inspected. Credential-like
member names are flagged; no member contents are read. CRC32 is existing header
metadata, not a verified member hash. Encrypted ZIP metadata may still be visible.
RAR/7z/UMOD files remain hash/name inventory only, with
`inspection: pending-unsupported-container`; installers are never executed.
Every refresh reports `container_coverage`, including file status, coverage and
ZIP member count. A malformed ZIP is an explicit parser error, not a silent
empty-container result. Existing catalogue entries are upgraded on refresh to
inspect containers even when size/mtime have not changed.

Explicit exclusions appear in every refresh report:

* `.git` at any depth, `.cache`, `__pycache__`, `.pytest_cache`, `.mypy_cache`,
  `.ruff_cache`, `node_modules`, `.venv`, `venv`, `.goliath_logs` and
  `.goliath_backups` trees;
* symbolic links and Windows reparse points/junctions, without traversing them;
* non-regular filesystem entries and catalogue database/sidecar files;
* **contents** of credential-like files. These files retain only path/name,
  size and mtime with `excluded-content` status: no content read, hash or parser.

The credential heuristic covers `.env`/`.env.*`, private-key/keystore suffixes,
credential/secret/password/token/private-key path components, common personal
configuration files, `.ssh`/`.aws`/`.azure` paths and `.mcp` JSON files named
like config/settings. It is deliberately filename/path based, **not a secret
scanner**. It cannot detect secrets hidden in arbitrarily named ordinary files.
Ordinary documentation/config content is not full-text indexed; ordinary hashes
still require reading bytes. Do not put unmarked secrets in resource roots.

The walker checks link/reparse flags before reading files and checks size/mtime
afterwards. This is not a security boundary against concurrent malicious
filesystem replacement. Run against trusted, preferably quiescent roots.

## Parsed evidence

* **UE1 packages, versions 61–69:** reuse `curate_maps.PackageReader` (including
  compact indices and UTF-16LE names), decode name/import/export tables, resolve
  outer object paths and imported/exported class references, and validate table
  bounds, object references, outer cycles and serialized export ranges.
* **UT2004/UE2 and other unsupported package versions:** explicit `unsupported`
  status and explanation; preserve filename/path/hash, never pretend UE1 decoding
  succeeded. These appear separately in `unsupported`, not as operational errors.
* **UnrealScript:** lexical class (`extends` or legacy `expands`), struct, enum,
  state, function, event, delegate, variable and constant declarations, with
  comments and quoted strings removed. This is not a compiler or complete AST;
  unusual syntax and conditional compilation are not evaluated.
* **Legacy `.3d`:** `_a.3d` starts with unsigned 16-bit frame count/frame-byte
  size; `_d.3d` starts with unsigned 16-bit polygon/vertex counts. Other `.3d`
  names expose an unknown-kind pair of header values. Geometry, animation
  payload correctness and modern formats are not validated.

No symbol match proves that a package is loadable, a model is correctly
animated/textured, dependencies resolve, a disc weapon works, or gameplay meets
the restoration standards. Catalogue findings are leads for independent engine
and gameplay verification.
Animation sequence names embedded inside serialized mesh payloads are **not**
decoded. A failed `Attack1`/`Catch1` search cannot prove those sequences absent;
exported `Animation` objects and raw PSK/PSA files are only discovery candidates.

## Managed refresh and failures

Unchanged size/mtime reuses the stored hash and parsed symbols. Changed/new files
are rehashed and reparsed; stale symbols are replaced. `--verify` rehashes every
non-excluded file, catching same-size edits whose timestamps were restored.
This fast refresh intentionally cannot detect such edits without `--verify`.

Deleted files are removed from files, symbols and search indexes for successfully
traversed roots. Any traversal/stat failure inhibits deletion for that entire
root, protecting entries from false deletion. Missing, unreadable or reparse
roots produce explicit errors and preserve their earlier entries. A failure
snapshot may therefore contain stale entries; read the report before trusting it.

Read failures, malformed supported packages and files changing during refresh
produce `error` entries and JSON details; refresh exits **1**. Parser failures
retain a completed hash when bytes were read successfully. Read/change failures
discard untrustworthy hashes. Error entries are retried even if size/mtime did not
change; unchanged unsupported versions remain explicitly reported without
reparsing. Exclusions and unsupported versions alone do not cause nonzero exit.
SQLite/filesystem initialization failures also emit JSON to stderr and exit 1.

Each completed refresh report is persisted in SQLite `runs` in the same
transaction as the index changes. Inspect current `files.status/error` and the
last report together; old runs intentionally preserve historical evidence.
Regeneration is safe: remove only the owned `utron-catalog` directory, then
refresh again. Do not remove or change `.mcp` services/configuration.

## Observed local evidence (2026-11-01)

### Final verified snapshot

The final project/archive plus installed-engine `--verify` scan records
**15,649 files and 823,068 symbols**, hashing **15,637 content files**.
The remaining 12 credential-like entries are metadata-only. There are
58 explicit exclusions, one unsupported UE2 package and the six malformed ZIP
errors listed below. All 406 container records remain visible, including
5,655 ZIP member entries and 46 inventory-only containers. Refresh correctly
returns exit 1 for those known input errors; this is not complete payload
inspection or a claim of a pristine archive.

The snapshot includes the recovered Jai-Lai PSK/provenance, final installed
disc addon and non-Arcade visual regression fixture. Catalogue/MCP tests were
rerun after refresh completed: 24 passed, one skipped. Combined with four
material-slot tests and 28 package-reader regressions, **56 passed, one skipped**.
Native gameplay/rendering evidence is tracked separately in the
[recovery report](UTron_Beta_Disc_Recovery.md).

### Historical loose-file snapshot

The complete project plus `G:\UnrealTournament` refresh succeeded without network
access: **15,635 files**, **817,270 symbols**, including **8,860 archive files**.
The project contributed 10,019 files and the external installation 5,616.
There were 58 explicit exclusions (12 metadata-only credential-like files),
zero operational/parser errors and one unsupported version-128 package,
`Release\UT2004\UTron2004.u`. Incremental refresh reused 15,621 entries and
updated/hashed 14 after newly recovered assets and documentation arrived.
These are snapshot counts, not a promise against subsequent filesystem changes.

Indexed substring queries found `baton` in 3 files, `JaiLai` in 74, `disc` in 681,
`JaiLaiAnims` in 6 and `Animation` in 32. The six JaiLai animation candidates
export `JaiLaiAnims` as `Engine.Animation`; matching packages also export
`JaiLaiM` (`Engine.LodMesh`) and `JaiLaiMesh` (`Engine.SkeletalMesh`).
They span three package hashes, each present twice across the project/archive
and external installation. These hashes distinguish package-byte variants, not
necessarily different mesh/animation payloads.

In the initial loose-file snapshot, no raw `.psa` file was catalogued. This does
**not** exclude sources inside containers, especially unsupported ones; use the
current `container_coverage` report and ZIP-member matches before drawing inventory
conclusions. The sole actual loose `.psk` file was the 1,216-byte
archived `UTron Backup 5-15-2002\UTron\Models\Pyramid.PSK`, not JaiLai.
The literal `.psk` substring query also matches stock `GenFluid.utx` exports such
as `Sky.pSky2`; therefore suffix-filtered file results, not substring counts,
establish raw PSK inventory. `Attack1` finds only unrelated archived Rune
`Dwarf.PlayAttack1` declarations/exports; `Catch1` has no indexed match.
Neither result diagnoses JaiLai's serialized animation sequences.

Recovered headers are independently discoverable:

* `UTronRecovery\Models\Disc_a.3d` and `UTron\Models\Disc_a.3d`: 201 frames,
  2,896 bytes/frame; corresponding `_d` files: 724 vertices, 1,064 polygons.
* `UTron\Models\CycleBatonRod_a.3d`: 1 frame, 2,016 bytes/frame; corresponding
  `_d`: 504 vertices, 168 polygons.

Detailed reports live only in `.mcp\.cache\utron-catalog`: `initial-refresh.json`,
`refresh.json`, `queries.json` and `validation.json`, alongside the database.
There are 2,314 duplicate-hash groups in the observed inventory.
The expanded catalogue suite ran 22 tests (21 passed, one actual-Windows-symlink
test skipped; mocked reparse tests passed), and all 28 reused-reader regression
tests passed. All three optional MCP adapter tests passed, including actual
subprocess initialization, listing and tool calls. Pylance syntax checks were
clean. **No gameplay claim follows.**

### Container inspection update

The expanded refresh found **406 containers**: **354 ZIP central directories**
with **5,655 member entries**, **46 unsupported inventory-only containers**, and
**6 malformed ZIPs** explicitly reported as inspection failures. Refresh now
exits **1** for those six pre-existing malformed inputs; earlier zero-error
counts above predate ZIP inspection and are not the current coverage claim.
The malformed files are `longwayout7.zip`, `t-tex-11.zip`, `TRON-Old.zip` and
`maps\DM-Tron2-Alpha.zip`, `maps\squarebox4.zip`, `maps\TriArena.zip` beneath
`UTron Archive\UTron Backups Version Library\UTron Backup Complete (Disk Image)\UTRON COMPLETE`.

ZIP member search finds **two contained PSA sources**, both unrelated modeling
examples in `UTron SDK (Disk Image)\Tool And Utilities\Modeling\ExampleMax.zip`:
`TEST/Models/Piston.PSA` and `TEST/Models/ut_ps2_male.PSA`. That ZIP also lists
`Piston.PSK`, `ut_ps2_male_warmachine.PSK` and `ut_ps2_male_warmachineboss.PSK`.
These are unverified member metadata, not extracted/validated payloads.
There are 115 `disc` member-name matches and three `Jai-Lai` matches, the latter
only reference JPGs in `Graphic media\3Ring_Complete.zip`. `JaiLai` has no member
match. `rod` has 88 substring matches, including unrelated “production” paths;
none should be called a recovered baton solely from that substring.
Nested archives are member names only; their central directories are not
recursively read. Unsupported containers, failed ZIPs and nested containers
leave inspection gaps: absence of a JaiLai PSA candidate is **not proof** that
one does not exist within those uninspected payloads.

Detailed member paths/CRC/sizes, coverage and all failures are retained in
`.mcp\.cache\utron-catalog\container-evidence.json`.
