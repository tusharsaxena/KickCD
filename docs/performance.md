# Measuring the addon's performance

Two harnesses answer two different questions, and neither substitutes for the other.

| | Question | How | Where the output lands |
|---|---|---|---|
| **Offline** ([`tests/perf.lua`](../tests/perf.lua)) | Does a hot path allocate more than it used to? | `lua tests/perf.lua`, under the headless mock | the run bundle, `docs/automated-tests/<run>/perf.txt` + `perf.json` |
| **In-game** (`/kcd perf`) | What does this addon actually cost a live client, and is that cost even ours? | a guided A/B in a real client | a frozen bundle under [`docs/perf-analysis/`](perf-analysis/) |

WoW's built-in Addon Profiler cannot answer the second one. It bills a **shared** library's dispatch
frame to whichever addon created it, so enabling and disabling addons moves the blame around and the
first-alphabetical Ace addon in an install absorbs cost belonging to its siblings. The only
trustworthy answer is an A/B on the **same fight** with load order and shared-frame ownership held
fixed — which is what the `perf` verb's suspend/resume contract provides.

## Where the cost actually is

Worth saying plainly, because a bucket list is easy to misread as a claim that everything in it is
expensive. KickCD has almost no hot path. There is exactly one true 60 Hz handler — the cast bar's
`OnUpdate`, and it only runs *during* a cast — no combat-log parsing, and the per-unit dispatch
frames are `RegisterUnitEvent`-filtered so a raid does not spray them.

Until KickCD#9 the measurable cost lived in `iconApply`, at a rate forced by an **API constraint**
rather than by frame rate. `C_Spell.GetSpellCooldownDuration` mints a **fresh handle per call**
([midnight-quirks.md](midnight-quirks.md)), and `Cooldowns:StateChanged` compared handle identity,
so every poll re-emitted for every spell parked on cooldown: roughly 100 applies/second with a
seven-spell list mid-fight, each doing three curve evaluations and a cooldown write.

Since KickCD#9 the emit carries only a plain state change, and the 0.1 s ticker
(`modules/IconGrid_Ticker.lua`) owns time. One `cdText` pass per tick visits every icon on a
cooldown, re-fetches its handle and re-runs the curves and the countdown text; the swipe is re-armed
only once it has stopped. `iconApply` should read about 0 calls/sec in steady combat, and `cdText`
is where a capture shows the cost now.

## The buckets

Declared once, in [`core/PerfSetup.lua`](../core/PerfSetup.lua), with their nesting **on the
descriptor** rather than left as prose — a reader comparing two captures months apart cannot be
expected to know which totals overlap, and a parent must never be summed with its children.

| Bucket | Inside | What it brackets |
|---|---|---|
| `spellPoll` | — | `Cooldowns:Refresh`, the coalesced pass over the whole watched set |
| `pollSpell` | `spellPoll` | `Cooldowns:PollSpell`, per watched spell — **both** exits instrumented |
| `stateEmit` | `spellPoll` | the poll's `SPELL_STATE` publish, per emitting spell, table constructor included |
| `spellState` | `stateEmit` | `IconGrid:OnSpellState` — `SendMessage` dispatches inline, so it really does run inside the publish; on the Rebuild path it runs inside `rebuildEmit` instead, see below |
| `iconApply` | `spellState` | `Icon:Apply`, per icon per unit |
| `cdText` | — | the 0.1 s cooldown ticker pass: per icon on a cooldown, the handle re-fetch, the body alpha / tint curves, the GCD-suppression alpha and the countdown text (KickCD#9; the name is kept from when it drove only the text, so older captures stay comparable) |
| `castEvent` | — | `IconGrid:OnUnitCastEvent` |
| `glowGate` | — | `IconGrid:RefreshAllGlows` — **not** nested: only one of its five call sites runs inside `castEvent` |
| `visibility` | — | `IconGrid:RefreshVisibility` — deliberately **not** nested, see below |
| `castTick` | — | the cast bar's `OnUpdate`, per frame while a cast is running |
| `rebuildEmit` | — | `Cooldowns:Rebuild`'s `SPELL_STATE` publish, per watched spell, outside any poll |

`visibility` used to declare `within = "castEvent"`, taken from its dominant in-combat caller.
`RefreshVisibility` has seven call sites and six of them are not cast events, so out of combat the
declared parent may not run at all and the report would indent a bucket under something that never
executed. That is worse than declaring nothing: nesting exists to tell a reader which totals overlap.

`spellState` has two real parents. The steady-state one is `stateEmit`, and that is what the
descriptor declares. `Cooldowns:Rebuild` also publishes, on spell and spec changes and never inside
`Refresh`, so its emit is the root bucket `rebuildEmit` rather than a second `stateEmit` (which would
move the false claim up a level, since `stateEmit` declares itself within `spellPoll`). The payload
carries `rebuild = true` on that path and `IconGrid:OnSpellState` passes the matching parent to
`Note()`, so a capture that saw a Rebuild reports `spellState` as observed inside more than one
parent instead of silently claiming `stateEmit` for every call.

## 1. Offline

```sh
lua tests/perf.lua                                    # print the table
lua tests/perf.lua --out /tmp/kcd.json --label wip    # also emit a record
KA0S_KIT_CLIENT=forever lua tests/perf.lua            # the WoW Forever world (KCD-5)
```

**Both clients** (clients-§6). Under `KA0S_KIT_CLIENT=forever` the runner loads the WoW Forever world
the way `tests/run.lua`'s `{ world = "forever" }` does (the kit's forever profile, then
`tests/wow_mock_forever.lua`), with a Rogue who knows every rank, so the Forever seed and the rank
resolver (`core/SpellRanks.lua`) are measured. The header names the client, and the table carries a
`book/iter` column, the `C_SpellBook` reads per iteration, beside `api/iter` (the `C_Spell` calls).

**Outside the green gate** (`performance-§9`). `lua tests/run.lua` does not invoke it and no commit
depends on it. The vendored runner drives it as its `perf` suite and keeps the output in the run
bundle; the suite is recorded, never gating.

It asserts on the **deterministic** half only — WoW API calls and bytes allocated per iteration,
isolated by a full collect either side of the measured loop. Never on wall-clock time: timings move
with the machine, the CPU governor and whatever else is running, and an assertion on them is a flake
generator that trains people to ignore the suite. The frame-budget checks below are the one
exception: they judge wall clock against a budget times a machine factor of 2, as the kit does.

### Scenarios

| Scenario | What it drives | What is asserted |
|---|---|---|
| `spellPoll` | `Cooldowns:Refresh` over the watched set | exactly 3 WoW API calls per watched spell |
| `spellPollRanks` / `spellPollRanksCold` | WoW Forever only: the same pass through the rank resolver, the cache warm, then dropped before each pass as `SPELLS_CHANGED` drops it | warm: exactly 1 `C_SpellBook` read per watched spell (the base rank's live availability, never a walk over its ranks) and 3 `C_Spell` calls per watched spell; cold: more spellbook reads than warm. Measured 2026-12-08 over 3 watched spells: warm 3.0 book / 9.0 api / 2496.1 bytes per pass, cold 14.0 book / 9.0 api / 3584.1 bytes |
| `spellState` | `IconGrid:OnSpellState`, fanning out to every enabled unit | recorded only |
| `iconApply` | `Icon:Apply` in steady state — same logical state re-applied, so the plain-state gate holds and only the charges badge is refreshed | recorded only |
| `probeOverheadOff` / `probeOverheadOn` | the same `Icon:Apply` path with the brackets dormant, then armed | the **zero-overhead** assertions below |
| `castStart` | `Castbar:Start` / `Castbar:Stop`, one cast start and its teardown | that both starts install the **same** `OnUpdate` handler object, plus a byte ceiling (288 bytes/pair; measured 208.0) |
| `cdText` | `Icon:_TickCooldown` for one icon on a full cooldown, the handle held constant (KickCD#9); the cooldown is parked on the resolved id (the spell on Retail, its highest known rank on WoW Forever) | exactly 2 WoW API calls per tick (the plain `isActive` read and the handle fetch), on both clients; the bytes column is mostly the mock's own recording and is not asserted |

The `probeOverheadOff` / `probeOverheadOn` pair is the one `performance-§9` requires by name (it is
no longer the last row in that table), and it carries three assertions:

- the dormant arm stays under an **absolute byte ceiling** (32 bytes/pass; measured 0.0 over three
  runs on 2026-10-01, re-baselined under KickCD#9 from 900 / 848.0, because the steady-state apply
  no longer paints the curves, the swipe or the text). The relation alone is not enough — if a
  regression adds allocation to `Icon:Apply` itself, both arms rise together and `off <= on` still
  holds. The 32-byte margin is narrower than one empty table (64 bytes/pass on this path,
  measured), so the smallest realistic regression trips it. **A rise
  in that figure IS the finding**; raise the ceiling only with a recorded reason.
- the dormant arm allocates no more than the armed one, which is what `performance-§2`'s gating
  idiom (one upvalue read, one field read, one boolean test — no call, no allocation) buys.
- the probe does not change how many API calls a pass makes.

`castStart` is the odd one out and deliberately so. Cast starts are **event**-rate — one per cast —
so this scenario is not here because the path is hot; the per-frame half of the cast bar is
`castTick`, which only the in-game probe sees. It exists because `M4-22` would not let the
allocation fix land without a measurement of it, and because the property it pins is not really a
number: `Castbar:Start` used to build `function() onUpdate(inst) end` on every cast start, and
`EnsureFrame` now builds `inst.onUpdateScript` once per unit for the session. **The identity
assertion is the load-bearing one** — a handler object is the same on every interpreter and cannot
drift with the live heap. The byte ceiling is the backstop for a shape that caches the handler and
then allocates something else per cast; it is set at 288 against a measured 208.0, wide enough for
one added table (65 bytes/pass here) and still 16 bytes under the 304.0 the defect measured. The
same identity is pinned inside the green gate by `tests/test_castbar_frame.lua`'s "cast start
installs ONE cached OnUpdate handler, per unit, not one per cast", because this runner is not.

### Frame budgets (performance-§13)

After the hot-path table, the runner runs the frame-budget checks through the kit's
`tests/_kit/perf_budget.lua` (LibKa0s#149). Each prints one `budget:` line, and any breach makes
the runner exit 1. The wall-clock `ms` is the largest iteration, judged against the owner's budgets
(first open 50 ms, a transition, repaint or any other frame 16 ms) times the kit's machine factor
(2, or `KA0S_PERF_FACTOR`). The deterministic figures are held strictly to the `BUDGET_CEIL`
table in `tests/perf.lua`: bytes, client API calls, AceGUI widgets acquired, frames created, Spells
rows built and report lines. There is one table per kit profile, measured 2026-12-20, plus about 2%.

KickCD has no window of its own, so the checks cover these surfaces:

- the library windows it configures (debug console, perf panel, sim step panel, skin picker), on
  first open and re-open;
- its settings pages:
  - About and General: first draw, and every General tab;
  - Units: first draw, re-show, each rail entry and its tabs, and the band's unit switch;
  - Spells, at the default list and at 25 rows: first draw (default list only), re-show, a dirty
    re-show (the list changed while hidden), an enable toggle through its commit, a list change
    through its commit, a `SPELLS_CHANGED` while shown, and the add box's kind switch;
- the report verbs `/kcd diagnostics`, `list`, `profile`, `spells list` and `debug spells`;
- `/kcd unlock` and every sim scenario's start. The sim borrows `tests/sim_support.lua`'s duration
  fake, because this runner's world has no `C_DurationUtil`.

The 25-row Spells edit and game-event rows were the audit's over-budget rows
(Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md`): every edit, event and show
rebuilt the whole page. The run's fixes (PL-R-KickCD, the Spells page's *What each change redraws* in
[settings-panel.md](settings-panel.md#custom-body-tabs-spells--profiles)) moved them. Before and after,
Retail profile (Forever alike), widgets acquired and the largest iteration's ms on this machine:

| Check | Before | After |
|---|---|---|
| spellsEditToggle / 25 rows | 63 widgets, 6.8 ms / 234, 22.9 ms | 0, 2.9 ms / 0, 8.2 ms |
| spellsGameEvent / 25 rows | 63, 6.6 ms / 234, 25.6 ms | 0, 2.5 ms / 0, 8.5 ms |
| spellsKindSwitch / 25 rows | 63, 4.4 ms / 234, 23.7 ms | 9, 0.8 ms / 9, 1.4 ms |
| spellsReshow / 25 rows | 63, 4.2 ms / 234, 16.4 ms | 0, 0.04 ms / 0, 0.04 ms |
| spellsListChange / 25 rows (new) | 63, 8.2 ms / 234, 27.0 ms (the old full rebuild) | 54, 6.8 ms / 225, 18.3 ms |
| spellsDirtyShow / 25 rows (new) | (every show was this) | 63, 3.8 ms / 234, 16.3 ms |
| skinPickerFirstOpen | built in OnEnable's frame at login | 359 KB, 19 frames, on `/kcd skin` or the idle job; faces pre-warmed |

**Met since LibKa0s#161: a 25-row list change.** The rows sit on LibKa0s-Widgets' `ReorderPool`
(IR-R-KickCD): the library owns one row frame a data row, with its handle and box, made once a
session, and each row carries the AceGUI group `Spells.BuildRow` makes, built on the row's first
bind. A list change (add, remove, drop, reset, a slash write) rebinds the rows in place and builds
nothing unless the list grew past the pool: `spellsListChange25` went from 225 widgets and about
18 ms offline to 0 widgets and about 8 ms, most of it the HUD's own re-read of the list, and
`tests/perf.lua`'s `spellsPool25` asserts a 25-row list change makes no pooled row and binds 25.
A full render (a spec pick, a skin switch, a show of a page dirtied while hidden) still builds
the rows' widgets afresh in the skin of the moment, on the kept pool's frames: about 16 ms at 25
rows offline, under the 50 ms open budget for the first show and at the 16 ms transition budget
for a dirty show. The in-game `[TIMING]` lines *Spells rows* and *Spells page* (`/kcd debug on`)
and the diagnostics report's `timing` section give the client's own figure.

**A kept tree reads the documented drag state.** A hide releases the Spells tree only while a drag
is held, read through the controller's `IsDragging()` (LibKa0s WidgetsReorder 8, LibKa0s#161,
adopted by IR-R-KickCD), the documented read that replaced the undocumented `dragging` field.

### Login, world entry and regen (performance-§13)

- `NS:OnEnable` (PLAYER_LOGIN's frame) builds the addon's own event frames and HUD, which the player
  asked for by enabling it. It no longer shows the first-run skin picker: that waits on
  LibKa0s-Stepper-1.0's idle queue (`NS.FIRST_RUN_IDLE_KEY`), a few seconds after the world entry and
  out of combat. A start held through combat shows on the frame after `PLAYER_REGEN_ENABLED`.
- The Options descriptor queues the LibSharedMedia font preload and the skin picker's face warm on
  the same queue (`fontPreload = "idle"`, `skinPickerWarm = "idle"`).
- No timer walks SavedVariables. The timers are the cooldown ticker, the settings write throttles
  and the set-log debounce.
- **Large data: none** (performance-§14): no LoadOnDemand dependency, no ForeverDB or QuestieDB read.
  `tests/run.lua` declares the kit's `test_foreverdb_loads`.

### Measured in game

The Spells page's renders run under `LibKa0s-DebugLog-1.0`'s open timer (`NS.TimeOpen`,
core/DebugLogSetup.lua): *Spells page* (the full draw: `open` the first time in a session, then
`transition`), *Spells rows* (a list change) and *Spells band* (the add box's Type pick). With
`/kcd debug on` each prints a `[TIMING]` line, and the long-frame watch is on. `/kcd diagnostics`
prints every timer's count, last and worst time in its `timing` section, logging on or off.

### Reading the output

Compare scenarios **within one run**. Never compare absolute numbers across machines — the header
says so and means it. `bytes/iter` is the load-bearing column: allocation in a path running at combat
frequency matters more than its wall time.

Exit code is non-zero on an assertion failure, so this is CI-usable even though nothing gates on it
today.

## 2. In-game

```
/kcd perf                      # usage
/kcd perf start [label]        # begin a run; zeroes the counters, stamps who/where you are
/kcd perf measure a            # arm Experiment A — addon ACTIVE; records for the next combat
/kcd perf measure b            # arm Experiment B — same, with the addon SUSPENDED first
/kcd perf finish               # end the run, save it to KickCDPerfDB, lift any suspend
/kcd perf report               # totals for the run
/kcd perf dump                 # the raw record, ready to paste
/kcd perf cancel               # abandon the run; nothing is saved
/kcd perf show | hide | toggle # the clickable step panel
```

The probe, the guided run, the record schema and the clickable step panel are
**`LibKa0s-Perf-1.0`'s** — vendored, not hand-rolled. `core/PerfSetup.lua` supplies only what this
addon can know: which paths are worth measuring, and what "inert" means here.

Output is **not** gated on `NS.State.debug`, unlike `NS.Debug`. That gate exists to keep the addon
free when idle; a perf run is explicit user action and none of it executes unless someone typed
`/kcd perf start`. Gating it once meant a user who started a run without first enabling debug logging
watched an empty console while a capture plainly ran.

### Suspend — one of two holds on the stand-down latch

The A/B's B-arm makes the addon inert **without a `/reload`**. Reloading, or disabling the addon
through the AddOns list, shifts shared-frame ownership — the exact confound that makes the built-in
profiler untrustworthy. So the flip happens in place, live, mid-session.

**It is no longer this file's own teardown.** Since the LibKa0s v1.42.0 re-vendor the suspended arm takes the
`perf` **hold** on `LibKa0s-Lifecycle-1.0`, the same latch `/kcd disable` takes the `disabled` hold
on, and the host's own `standDown` / `standUp` (`core/LifecycleSetup.lua`) are what run on the edge.
`core/PerfSetup.lua` passes `lifecycle = NS.Lifecycle` and no longer carries `suspend` / `resume`
callbacks at all. The full picture is
[slash-dispatch.md → The disabled state](slash-dispatch.md#the-disabled-state); what matters
here is the part that is about captures:

- **The addon is down while ANY hold is taken and comes back only when the LAST one is released.**
  `/kcd disable` is a live verb, so a player really can switch the addon off mid-capture — and
  `/kcd enable` there too. A `resume` that stood the addon up directly would resurrect it under a
  player who had just turned it off; a `disable` that stood it down on its way out would ruin the
  run. Both go through release-and-re-evaluate.
- **`NS.Perf.suspended` still answers and still means the same thing.** It is a **view** of the
  `perf` hold rather than a boolean beside it, and assigning to it raises — the second copy is
  precisely what made the bug above reachable.
- **The two holds have different lifetimes.** `perf` is session-only and is never persisted;
  `disabled` is the stored `enabled` path and surviving a `/reload` is the whole point of it.
- **`finish` releases its OWN hold rather than standing the addon up** (`performance-§6`). An addon
  the player left disabled at the end of a run stays disabled.

The two halves the teardown itself needs are unchanged, and both are still needed:

1. **The show decisions consult the latch as step 0** of their ladder — `IconGrid`'s
   `shouldBeVisible` and `Castbar`'s `isVisible` ask `NS.IsDown()`. Nothing (a combat transition, a
   target swap, a settings change) can re-show a grid behind the latch's back. It does **not** work
   by hiding frames from a setup file.
2. **Each module's `Suspend()` releases the work** — its game events, its bus subscriptions *and*
   its private per-unit cast filters (disarmed, kept for the next arm), which AceEvent's `UnregisterAllEvents` cannot reach — and
   every timer it owns is canceled.

`standUp` rebuilds from **current** state, not from a snapshot: a unit toggled while suspended comes
back correctly (`performance-§6`). No `CONFIG_CHANGED` is published from the latch — the modules'
own resume paths re-anchor and re-render, so neither setup file becomes a sixth sender of a message
[message-bus.md](message-bus.md) governs.

### The A/B protocol

1. Pick a **repeatable** fight — a training dummy with a fixed rotation, not a raid pull. The two
   arms must be the same work, not the same clock.
2. Hold everything else fixed: same zone, same group state, same addons loaded and in the same order.
   Suspend is what holds shared-frame ownership fixed; you hold the rest.
3. `/kcd perf start <label>`, then `measure a`, fight, then `measure b`, fight the same fight. Each
   arm records **only** while combat is up, so the panel's steps and the pull are what pace the run
   — or just click through the step panel, which runs the identical code path.
4. `/kcd perf finish`, then `/kcd perf report` for totals and `/kcd perf dump` for the record.
   `/reload` to flush `KickCDPerfDB` to disk.
5. Press **Copy** on the debug-log window and commit the run as a bundle under
   [`docs/perf-analysis/`](perf-analysis/) if it is worth keeping. One paste carries the report, the
   dump and the run's lifecycle lines, which is all three of the bundle's artifacts.

Caveat worth knowing before you read a delta: `fps.deltaMsPerFrame` has a resolution floor. Treat a
delta below roughly 0.5 ms/frame as **unresolved** rather than as zero, and read the bucket figures
instead — those measure the addon directly and are unaffected by arm mismatch or frame pacing. A
client with a frame limiter pinned produces an unusable delta and the record cannot tell you so;
judge that from the arms (two arms at the same frame time, or at a round one like 8.33 ms).

## 3. Where the numbers go

- **In-game captures worth keeping** → [`docs/perf-analysis/`](perf-analysis/), standing and
  cumulative, so captures compare across addon versions. One **frozen bundle per capture** at
  `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` — the stamp is local time taken from the record's own
  `timestamp`, so a capture written up a week later still sorts where it happened — holding exactly
  three artifacts: `report.md` (what the client printed, plus the run's lifecycle lines),
  `dump.json` (the record, verbatim, one line) and `ANALYSIS.md` (the write-up). That directory's
  `README.md` documents the naming, the artifacts and the schema, and indexes the captures taken so
  far.
- **Offline runs** → the bundle for the run that produced them, under
  [`docs/automated-tests/`](automated-tests/). They are reproducible from the repo, so they do not
  need a standing store.
- **An interpretation without its record is an assertion** (`performance-§8`). If a decision is taken
  off a capture, the capture gets committed and the decision cites its bundle. `core/PerfSetup.lua`
  carries a note saying exactly which of its decisions predate this rule and therefore quote no
  figures.

## 4. Complexity

Cyclomatic complexity is measured by the same runner, as its `complexity` suite:

```sh
bash tests/_kit/run-automated-tests.sh --suite complexity
```

Never the raw `lizard -l lua -x ...` command: lizard 1.24.0's Lua reader loses whole functions over
`#` and the bare words `it`, `class`, `module`, `begin` and `unless`. Since kit revision 35 the suite
measures a sanitized shadow of the tree and fails (`blindFiles` above 0) when any file's `function`
tokens and the functions lizard listed differ (`automated-tests-§3`).

Recorded and compared, never thresholded into a build failure (`performance-§10`) — though a release
does gate on zero functions above CCN 15. See [testing.md](testing.md).
