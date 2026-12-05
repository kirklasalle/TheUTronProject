# UTron Redigitized — Storyline, Quests, I/O Ports & AIML

**`UTron.UTronRedigitized`** is UTron's single-player and co-op **cybernetic RPG mode**, expanding on Kirk LaSalle's transmedia short film ***Tron Re-Digitized*** ([Production Bible](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/film/Production_Bible.md) · [Screenplay](https://github.com/kirklasalle/TheUTronProject/blob/main/docs/film/Screenplay_Tron_ReDigitized.md)).

---

## 1. The 5-Stage Story Campaign (`UTronQuestManager.uc`)

The campaign follows a User/Program caught inside an unstable I/O digitization experiment fighting to recover the portable digitizer hardware, unlock an experimental high-performance digital sports car, and break through the Master Control Program's I/O barriers back to the real world:

| Stage ID | Quest Title | Objective Summary |
|---|---|---|
| **`REDIG_01`** | *The Portable Digitizer* | Locate and initialize the portable matter-to-code digitizer components inside high-security I/O Sector facilities |
| **`REDIG_02`** | *Securing The Apex Digitron* | Unlock and energize the digitized high-performance cyber sports car (`UTronDigitizedSportsCar` / *Apex Digitron*) |
| **`REDIG_03`** | *Corridor Transit* | Navigate high-velocity digital transport corridors and bypass patrolling MCP security programs |
| **`REDIG_04`** | *I/O Pipeline Breach* | Defeat Sark's guards, overload core diffuser/Living Grid circuit locks, and breach the hardened I/O Tower pipeline |
| **`REDIG_05`** | *Escape to the Real World* | Reach the synchronized extraction I/O beam to re-materialize back through the digitizer laser into physical reality |

> **Engineering Note (`A15`):** `UTronQuestManager.uc` currently stores up to `8` active quest entries globally; before large multi-player campaign releases, expanding per-player quest state and travel persistence is tracked on the roadmap.

---

## 2. Digital City Hubs & Allow-Listed I/O Ports (`SEC-06`)

```text
                ┌───────────────────────────┐
                │   Central Custom I/O      │
                │   Player-Entered Target   │
                └─────────────┬─────────────┘
                              │ IsAllowedDestination() Allow-List
      ┌───────────────────────┼───────────────────────┐
      ▼                       ▼                       ▼
┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐
│  Quantum Random  │    │ Operator Port 1  │    │ Operator Port 2  │
│     I/O Port     │    │  Deadly Disc DDA │    │ Light Cycle Grid │
└──────────────────┘    └──────────────────┘    └──────────────────┘
```

- **`DC-UTron-Cyberic-SECTOR4b.unr` (`UTronHubGame`):** Non-lethal social metropolis with Living Grid logic floors, vendor/quest terminals, and I/O portals (`UTronIOPort`, `UTronRandomIOPort`, `UTronCustomIOPort`).
- **Travel Security (`SEC-06`):** Both `UTron/Classes/UTronIOPort.uc` (UT99) and `UTron2004/Classes/UTronIOPort.uc` (UT2004 v3374) enforce `IsAllowedDestination(DestURL)` before calling `ClientTravel`/`SendPlayer`. With default `bAllowExternalTravel = False`, portals accept local map names (`.unr`), `#Tag` anchors, `127.0.0.1` / `localhost`, and hosts explicitly listed in `AllowedHosts[16]`, blocking arbitrary external server redirects, non-`unreal://` schemes, path traversal (`..` / `\`), and control characters.

---

## 3. Conversational AIML NPCs (`UTronAIMLBridge` & `tools/utron_aiml_server.py`)

In Hub cities and story stages, Programs communicate via `UTronAIMLBridge` paired with the local Python AIML HTTP/TCP microservice (`tools/utron_aiml_server.py`, ports `8088` HTTP / `8089` TCP):

- **6 Canonical Personas:** `Bit` (*"Yes, yes, yes!" / "No, no, no!"*), `Tron` (*"I fight for the Users!"*), `Flynn`, `Sola`, `Commander Sark`, and `Master Control Program` (*"End of Line."*).
- **Hardened Server (`SEC-03`):** `ThreadingHTTPServer`, `4 KB` request cap (`413` on oversize/negative `Content-Length`), `5 s` socket timeouts, fault-tolerant TCP accept loop, whole-word keyword routing, deterministic `crc32` quote selection, and zero wildcard CORS (`tools/test_aiml_server.py` verified via `pytest`).
