# UTron Research & Development Track: GP Bots (`NOV-04`) & Living Grid Cellular Automata (`NOV-05`)

**Status:** Source Defects Remediated & Verified via Headless UCC Benchmarks (`tools/Test-RDBenchmarks.ps1`)  
**Primary Author of Legacy Subsystems:** Robin Bussell (`Malaclypse`)  
**Updated:** 2026-12-04

---

## 1. Subsystem A: Genetic Programming Light Cycle Bots (`NOV-04`)

### 1.1 Architecture & Code Inventory
The GP subsystem (`UTron/Classes/`) implements an in-engine **genetic programming (GP) expression-tree engine** inspired by the 1999 Java Tron animat applet (Funes, Sklar, Hugues, Pollack):

- **Controller & Population Store:**
  - `GPMaster.uc` (`extends Info config(Genes)`): Manages a persistent `pool[600]` of `gene` structs (`code`, `PoolIdx`, `trials`, `rank`, `fitnessstats`) stored in `Genes.ini` via `saveconfig()`.
  - `GPMgamebot.uc` (`extends GPMaster`): Empty subclass placeholder for game-bot fitness configuration.
  - `GPinfo.uc` (`extends Info`): Per-bot runtime carrier (`code`, `ID`, win/loss counters vs humans and bots).
- **Bot Agent:**
  - `GPCyclebot.uc` (`extends Actor`): Light-cycle bot (`thinkrate` timer) that pulls a `GPinfo` genome from `utronArcadeGame(Level.Game).GPM`, parses it into an actor tree (`rootnode.ReadFromString`), executes `rootnode.evaluate()` on each think tick, counts `lefts` vs `rights` votes, and turns 90° (`Dodge`). After `trials > 10` restarts, it serializes profiling counts (`WriteToString`) and returns the gene to `GPMaster`.
- **AST / Parse Tree (`GPnode.uc` + 21 subclasses):**
  - **Functions (`+-*%<QNX`):** `GPFplus`, `GPFminus`, `GPFmultiply`, `GPFsafeDivide`, `GPFlessThan`, `GPFSqrt`, `GPFMin`, `GPFmax`.
  - **Steering & Constant Terminals (`RLK`):** `GPFrightTurn`, `GPFleftTurn`, `GPTconstant`.
  - **Sensor Terminals (`A..J`):** 8-directional ray/look sensors (`GPTlookAhead`, `GPTlookAheadRight`, `GPTlookRight`, `GPTlookBackRight`, `GPTlookBack`, `GPTlookBackLeft`, `GPTlookLeft`, `GPTlookAheadLeft`) plus `GPTCountRights`, `GPTCountLefts`.

```mermaid
flowchart LR
    INI["Genes.ini (pool[600])"] -->|PullGene| GPM["GPMaster"]
    GPM -->|GPinfo.code| Bot["GPCyclebot"]
    Bot -->|ReadFromString| AST["GPnode Tree (Actor hierarchy)"]
    AST -->|evaluate() on Timer| Steer["lefts / rights votes -> 90 deg Dodge"]
    Bot -->|After >10 trials: WriteToString + stats| GPM
    GPM -->|Every trials_per_generation: sortgenes -> crossover + mutate| INI
```

### 1.2 Invariants, Provable Defects & Fragilities Discovered in Source
Inspecting `GPMaster.uc` and `GPnode.uc` line-by-line uncovered the following concrete defects that block reliable evolution:

1. **Broken Bubble Sort (`GPMaster.uc:216-225`):**
   ```unrealscript
   for(i=0;i<599;i++)
     for(j=0;j<(599-i);J++)
         if(eval(pool[i+1]) > eval(pool[i])) swap(i,i+1);
   ```
   The inner comparison uses `i` instead of `j`, so `sortgenes()` never sorts `pool[0..599]`. `breednewpool()` therefore breeds `pool[0..15]` regardless of fitness!
2. **Unsafe Crossover Indexing (`GPMaster.uc:252-267`):**
   `n1 = rand(nc1 - 1) + 2` can select `root1` itself or fail when `nc1 <= 1`, leaving `node1 == None` or `node1.parent == None` and causing `Accessed None` in `node1.parent.children[node1.childnum]`.
3. **Actor Spawning Cost per AST Node (`GPnode.uc:208`):**
   Every GP node is spawned as a full Unreal `Actor` (`spawn(childclass)`). A pool evaluation with large `maxdepth` creates dozens of Actors per bot per genome reload; leaked/unpruned trees accumulate Actors across generations.
4. **Mutation Loop Off-by-One (`GPMaster.uc:197-203`):**
   `for(i=1;i<16;i++)` skips index `0` (so `pool[512]`, `pool[528]`, `pool[544]`, `pool[560]` retain stale prior-generation entries).
5. **Fitness Formula (`GPMaster.uc:74-80`):**
   `result = (gameswonVbots / playedvbots) + 2 * (gameswonVhumans / playedVhumans)` sets `played* = 1` when zero games were played, which keeps fitness at `0.0` until a win occurs, giving zero gradient for survival duration (`timespentplaying` is in `fitnessstats` but unused in `eval()`).

### 1.3 Remediation Applied & Verified Bench Results (`NOV-04`)
- **Source Fixes Applied:**
  - `UTron/Classes/GPMaster.uc`: Fixed inner bubble-sort index (`i` $\to$ `j`) in `sortgenes()`, started `breednewpool()` at index `0`, added `<2`-node bounds/null guards in `crossover()`/`mutate()` with swapped `parent`/`childnum` metadata updates, and added `FMin(0.25, g1.stats.timespentplaying * 0.001)` survival reward to `eval()`.
  - `UTron/Classes/GPnode.uc` & `UTron/Classes/GPTlookAhead.uc`: Guarded `evaluate`, `WriteToString`, `RandomGrow`, `ReadFromString`, `addchild`, `prune`, `countnodes`, `cloneme`, `findnode`, and `testnode` against `None` children/strings; parenthesized wall-trace precedence in `GPTlookAhead.uc`.
- **Headless Benchmark (`tools/unrealscript/GPBenchTest.uc` + `GPBenchMaster.uc` via `tools/Test-RDBenchmarks.ps1`):**
  - **Result:** `[GP BENCH] RESULT: PASS; checks=73; failures=0` (0 compile errors, 0 compile warnings, 0 `Accessed None` warnings).
  - Covers `RandomGrow` + `WriteToString` $\to$ `ReadFromString` round-trip parity across 16 genomes, monotonic `sortgenes()` ordering across synthetic pool fitnesses, valid parseable trees from `crossover()` and `mutate()`, and 10-iteration tree evaluation.
- **Future Architecture Candidate:** Replace `Actor`-per-node AST objects with lightweight `Object` subclasses (`new class'...'`) or a flat postfix array if match-scale GP populations grow beyond 16 concurrent bots.

---

## 2. Subsystem B: Living Grid Cellular Automata (`NOV-05`)

### 2.1 Architecture & Code Inventory
The Living Grid (`UTron/Classes/`) implements both **2D discrete cellular automata** and **continuous-charge neural/wire meshes**:

- **Conway's Game of Life (`lifetile.uc`, `LifeTileClock.uc`, `UTronLivingTileManager.uc`):**
  - `lifetile` (`extends Actor`) caches up to 8 neighbors (`neighbours[8]`) within `SearchRad=120.0` (`ScaleGlow > DeadBright` determines live neighbor state).
  - Implements standard **Conway B3/S23** (`Alive` survives with 2 or 3 live neighbors; `Dead` births on exactly 3 live neighbors).
  - **Optimization (`verydead` state):** Dead cells with `count == 0` live neighbors enter `verydead`, where `Trigger()` immediately ACKs without scanning neighbors, waking back to `Dead` only when an adjacent cell transitions to `Alive`.
  - **Damage interaction:** Weapon damage `>= DamageThreshold` (`10.0`) toggles `Alive <-> Dead` (buffered via `LatentDamage` if hit mid-phase in `WaitAlive`/`WaitDead`).
- **Critters / Majority-Rule Automaton (`votetile.uc`):**
  - Subclasses `lifetile`; includes self (`count + 1` when `Alive`) and transitions to `WaitDead` when `count < 4 || count == 5`, else `WaitAlive` (standard 4-6-7-8-9 Vote rule).
- **Synchronized Two-Phase Clock (`LifeTileClock.uc` & `sync_clock.uc`):**
  - Uses a **Trigger / UnTrigger barrier handshake** across `AllActors(class'Actor', Target, Event)` so all tiles compute `CountLives()` from generation $t$ before any tile commits generation $t+1$:
    1. `Dispatch`: waits `sleeptime/1000`, triggers all matching tiles (`trigcounter++`), then enters `waitthenretrig`. Each tile computes next state (`WaitAlive`/`WaitDead`) and calls `other.untrigger()`.
    2. `waitthenretrig`: ticks until `untrigcounter == trigcounter` (with a `samecount >= 5` watchdog fallback), then calls `retrigger()` to commit all tiles to `Alive`/`Dead`/`Verydead` simultaneously.
- **Excitable Neural / Signal Mesh (`diffuser.uc`, `Tile.uc`, `exploder.uc`, `randomiser.uc`):**
  - `diffuser` (`extends tile`) caches up to `26` neighbors (`SearchRadius=48.0`) and supports 5 modes (`TT_Normal`, `TT_Switcher`, `TT_Toggler`, `TT_Neuron`, `TT_Delayed`). Upon receiving charge (`TakeDamage`, `Touch`, or `Trigger`), it sleeps `steptime`/`delaytime`, propagates `charge * transfer` to neighbors, and decays in `refractory` (`charge = charge / faderate`).

```mermaid
stateDiagram-v2
    [*] --> verydead: auto state
    verydead --> Dead: Neighbor becomes Alive / Damage
    Dead --> WaitAlive: Trigger & Count == 3
    Dead --> WaitDead: Trigger & Count != 3
    Alive --> WaitAlive: Trigger & Count in {2,3}
    Alive --> WaitDead: Trigger & (Count < 2 or Count >= 4)
    WaitAlive --> Alive: Retrigger
    WaitDead --> Dead: Retrigger (Count > 0)
    WaitDead --> verydead: Retrigger (Count == 0)
    Alive --> spinout: exploder
    Dead --> spinout: exploder
```

### 2.2 Invariants, Complexity & Fragilities Discovered in Source
1. **Integer Sleep Division (`LifeTileClock.uc:63`, `sync_clock.uc:64`):**
   `sleeptime` is declared `var() int sleeptime;` and passed to `sleep(sleeptime/1000);`. Integer division truncates any `sleeptime < 1000` to `0`, making the clock sleep `0` seconds instead of `0.45s`! (Compare `UTron2004/Classes/UTronLifeTileClock.uc`, where `SleepTime` is a float).
2. **Unbounded `AllActors` Broadcasts per Step:**
   Each clock tick runs `foreach AllActors(class'Actor', Target, Event)` twice (Trigger phase + Retrigger phase), and every `lifetile` changing state runs `foreach AllActors` (`lifetile.uc:89, 197`) plus `foreach RadiusActors` (`lifetile.uc:97`) when waking `verydead` neighbors. On a large grid (e.g., 20×20 = 400 tiles), this creates $O(N_{\text{actors}})$ scans per state flip.
3. **Bounds Safety on Neighbor Arrays:**
   `lifetile.uc:39` (`neighbours[8]`) and `Tile.uc:71` (`neighbours[26]`) increment `i`/`num_neighbours` inside `RadiusActors` with **no array-bounds check** (`i < 8` / `num_neighbours < 26`). Overlapping or tightly spaced tiles in UnrealEd will overflow the static array and trigger runtime log errors/memory overwrite warnings.
4. **Watchdog Drift (`LifeTileClock.uc:108-130`):**
   If a tile misses `untrigger` (e.g., destroyed via `spinout` mid-cycle), `samecount >= 5` forces a retrigger after 5 ticks, and line 64 initializes `trigcounter = -1` specifically to offset one non-tile target.

### 2.3 Remediation Applied & Verified Bench Results (`NOV-05`)
- **Source Fixes Applied:**
  - `UTron/Classes/LifeTileClock.uc` & `UTron/Classes/sync_clock.uc`: Changed integer `sleep(sleeptime/1000)` to `sleep(FMax(0.01, float(sleeptime)/1000.0))` so millisecond periods (`sleeptime < 1000`) sleep accurately instead of truncating to `0`.
  - `UTron/Classes/lifetile.uc`, `UTron/Classes/Tile.uc`, & `UTron/Classes/diffuser.uc`: Added bounds checks (`i < 8` on `neighbours[8]` and `num_neighbours < 26` on `neighbours[26]`), added `None` actor guards in neighbor/scan loops, and silenced noisy per-touch debug logging.
- **Headless Benchmark (`tools/unrealscript/LivingGridBenchTest.uc` via `tools/Test-RDBenchmarks.ps1`):**
  - **Result:** `[CA BENCH] RESULT: PASS; checks=47; failures=0` (0 compile errors, 0 compile warnings, 0 `Accessed None` warnings).
  - Spawns a 6×6 `lifetile` lattice with `LifeTileClock`, validates exact **Conway B3/S23 Blinker** period-2 oscillation (`gen0` horizontal $\to$ `gen1` vertical + `verydead` corner transition $\to$ `gen2` restored horizontal), and verifies **4-generation Glider** diagonal translation (`(+1, +1)` with all 5 live cells intact).
