# Living Grid Cellular Automata & Genetic Programming AI

![Living Grid Concept](https://raw.githubusercontent.com/kirklasalle/TheUTronProject/main/docs/images/living_grid_tiles.jpg)

Originally authored by UTron Lead Systems Engineer **Robin Bussell (`Malaclypse`)**, these two experimental subsystems turn the Unreal Engine 1 actor graph into both a **parallel cellular-automaton computer** (`NOV-05`) and an **evolutionary Genetic Programming (GP) bot engine** (`NOV-04`). Both subsystems were source-remediated and verified with dedicated headless UCC benchmarks in December 2026 (`docs/UTron_RD_Track_GP_and_Living_Grid.md`).

---

## 1. Living Grid Cellular Automata (`NOV-05`)

### State Machine & Two-Phase Barrier Synchronization
- **`lifetile` (Conway's Game of Life B3/S23):** Caches up to `8` Moore neighbors within `SearchRad = 120.0`. Live cells (`Alive`) survive with `2` or `3` live neighbors; `Dead` cells birth on `3`.
- **Dormancy Optimization (`verydead`):** Cells with `0` live neighbors enter `verydead` and immediately `untrigger` without scanning neighbors until an adjacent cell births (`Wake`).
- **Majority Rule Variant (`votetile`):** Implements the 4-6-7-8-9 vote rule across each tile plus its own state.
- **Two-Phase Barrier (`LifeTileClock` & `sync_clock`):** Synchronizes global generation ticks across the entire map using a **Trigger $\to$ WaitAlive/WaitDead $\to$ UnTrigger Barrier $\to$ Retrigger Commit** handshake so all tiles evaluate generation $t$ before committing generation $t+1$.
- **Neural / Signal Mesh (`diffuser`, `wirenode`, `exploder`, `randomiser`):** Propagates continuous energy charges (`charge * transfer`, `TT_Normal`, `TT_Switcher`, `TT_Toggler`, `TT_Neuron`, `TT_Delayed`) across 26-neighbor 3D clusters with exponential refractory decay.

### 2026 Fixes & Verified Conway Benchmark (`CA BENCH`)
- **Fixed integer truncation in `LifeTileClock.uc` & `sync_clock.uc`:** Replaced `sleep(sleeptime/1000)` with `sleep(FMax(0.01, float(sleeptime)/1000.0))` so millisecond tick intervals `< 1000 ms` don't truncate to zero.
- **Fixed neighbor bounds in `lifetile.uc` & `Tile.uc` / `diffuser.uc`:** Added `i < 8` and `num_neighbours < 26` guards plus `None` checks and removed noisy touch log spam.
- **Headless Benchmark (`tools/Test-RDBenchmarks.ps1`):** `[CA BENCH] RESULT: PASS; checks=47; failures=0` (`0` `Accessed None` warnings) — validates exact **Blinker** period-2 oscillation, **Glider** 4-generation diagonal translation `(+1, +1)`, and `verydead` corner transitions on a live 6×6 lattice.

---

## 2. Genetic Programming Light Cycle Bots (`NOV-04`)

### Expression-Tree Bot Architecture
- **`GPMaster.uc` (`config(Genes)`):** Maintains a persistent `pool[600]` genome database serialized across matches (`Genes.ini`), supporting fitness ranking, single-point tree crossover, and subtree mutation.
- **`GPCyclebot.uc`:** Pulls genomes into live **`GPnode` AST trees** spanning 21 subclasses:
  - **Operators (`+ - * % < Q N X`):** `GPFplus`, `GPFminus`, `GPFmultiply`, `GPFsafeDivide`, `GPFlessThan`, `GPFSqrt`, `GPFMin`, `GPFmax`
  - **Steering & Constants (`R L K`):** `GPFrightTurn`, `GPFleftTurn`, `GPTconstant`
  - **8-Way Wall Sensors (`A..J`):** `GPTlookAhead`, `GPTlookAheadRight`, `GPTlookRight`, `GPTlookBackRight`, `GPTlookBack`, `GPTlookBackLeft`, `GPTlookLeft`, `GPTlookAheadLeft`, `GPTCountRights`, `GPTCountLefts`

### 2026 Fixes & Verified Evolution Benchmark (`GP BENCH`)
- **Fixed `GPMaster.uc`:** Fixed bubble-sort inner loop index (`i` $\to$ `j`) in `sortgenes()`, started `breednewpool()` at index `0` instead of `1`, guarded `<2`-node trees in `crossover()` / `mutate()`, updated `parent` / `childnum` pointers cleanly, and added `FMin(0.25, timespentplaying * 0.001)` survival fitness gradient to `eval()`.
- **Fixed `GPnode.uc` & `GPTlookAhead.uc`:** Added `None` child/string guards across tree operations and parenthesized raytrace operator precedence.
- **Headless Benchmark (`tools/Test-RDBenchmarks.ps1`):** `[GP BENCH] RESULT: PASS; checks=73; failures=0` (`0` `Accessed None` warnings) — verifies `RandomGrow` + `WriteToString`/`ReadFromString` round-trip parity across 16 genomes, monotonic `sortgenes()` ranking, valid `crossover`/`mutate` AST trees, and live 10-tick actor evaluation.
