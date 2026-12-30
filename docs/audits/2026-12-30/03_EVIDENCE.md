# KickCD: Evidence (2026-12-30)

HEAD `cef4f19`, standard v2.153.1. Each quoted line below was read from the tree when this file was
written; long lines are cut. Commands ran from the repo root. Heavy runs went through
`~/.claude/dev-copilot/bin/ka0s-bounded`.

## E1: the stand-down (`slash-commands-§7`), `F-01`

**The timer.**

- `modules/Castbar.lua:759`: `function Castbar:EndCast(inst)`
- `modules/Castbar.lua:763`: `if hold <= 0 or not locked or (NS.IsDown and NS.IsDown()) or not _G.C_Timer then`
- `modules/Castbar.lua:770`: `_G.C_Timer.After(hold, function()`
- `modules/Castbar.lua:771`: `if inst.holdToken == token then self:Stop(inst) end`
- `modules/Castbar.lua:776`: `inst.holdToken = nil`
- `modules/Castbar.lua:957`: `function Castbar:Suspend()`
- `modules/Castbar.lua:964`: `self:Stop(inst)`
- `settings/Castbar.lua:227`: `path  = "units."..unit..".castbar.holdAfterEnd", type = "number",`
- `defaults/Profile.lua:234`: `holdAfterEnd = 0,           -- SC-9: seconds the bar stays after its cast ends; 0 hides at once`

`git log -S'C_Timer.After(hold' -- modules/Castbar.lua` prints `d09c85e 2026-12-24 PIL-BLD-KC: cast
bar and position settings (SC-3, SC-5, SC-9, SC-26)`. This was read from the code; no stand-down was
run with the hold armed.

**Timer census.** Scope: tracked Lua under `core/`, `modules/` and `settings/`, comment lines
dropped; `libs/`, `tests/`, `defaults/` and `locales/` not covered.

```
$ git ls-files 'core/*.lua' 'modules/*.lua' 'settings/*.lua' | xargs grep -nE 'NewTimer|NewTicker|\.After\(|:After\(|C_Timer' | grep -vE ':[0-9]+: *--'
core/SimSetup.lua:74:    function sim.After() return nil end
core/SkinSetup.lua:494:            pickerTimer = _G.C_Timer.NewTimer(0, function()
core/Util.lua:207:        local C = _G.C_Timer
core/Util.lua:208:        if C.NewTimer then
core/Util.lua:209:            handle = C.NewTimer(delay, fire)
core/Util.lua:211:            C.After(delay, fire)
modules/Castbar.lua:763:    if hold <= 0 or not locked or (NS.IsDown and NS.IsDown()) or not _G.C_Timer then
modules/Castbar.lua:770:    _G.C_Timer.After(hold, function()
modules/IconGrid_Ticker.lua:254:    if not _cdTicker and _G.C_Timer and _G.C_Timer.NewTicker then
modules/IconGrid_Ticker.lua:255:        _cdTicker = _G.C_Timer.NewTicker(0.1, _tickAllCdIcons)
modules/Probe.lua:356:    local timer = _G.C_Timer
modules/Probe.lua:357:    if not (timer and timer.NewTimer) then return end
modules/Probe.lua:359:    handle = timer.NewTimer(P.AFTER_CAST, function()
modules/SimDrivers.lua:236:        if left > 0 then return sim:After(left, due) end
modules/SimDrivers.lua:241:    sim:After(cast.duration, due)
modules/SimWorld.lua:56:    if NS.Sim and NS.Sim.After then return NS.Sim:After(delay, fn) end
settings/OptionsSetup.lua:120:    return _G.C_Timer.NewTimer(delay, fn)
settings/SchemaSetup.lua:117:    setTimer[path] = _G.C_Timer.NewTimer(SET_LOG_DEBOUNCE, function()
```

Arming calls: five `NewTimer`, one `NewTicker`, `Util.Throttle`'s `After` fallback for a client
without `NewTimer`, and `modules/Castbar.lua:770`. The `Sim:After` calls belong to a simulation
session, which the stand-down stops first. Only `:770` is a feature timer with no handle.
`settings/OptionsSetup.lua:120` is the panel's drag throttle, which the section lets survive.

**The suite.**

- `tests/test_disabled.lua:223`: `test("DISABLED: nothing is left armed to wake up", function()`
- `tests/test_disabled.lua:246`: `assertEqual(#inst.mocks.__timers(), 0, "a disabled addon must have no timer, ticker or OnUpdate armed")`

```
$ grep -cE "holdAfterEnd|EndCast" tests/test_disabled.lua
0
```

**Re-checked because a clean result here is easy to get wrong.** `core/LifecycleSetup.lua` stops the
simulator, State, the probe, every module, the Spells page, SpellInput, the skin picker, the skin
notice and the `[Set]` debounce. Its registration census (load list, `Register*` against
`Unregister*`) left only AceDB's profile callbacks. No SavedVariables write from a game event while
disabled was found. `Castbar:Suspend` hides the bar at once.

## E2: vendored libraries (`library-stack-§7`)

- `CLAUDE.md:44`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.150.0 (MIT).`
- `CLAUDE.md:45`: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, m`
- `CLAUDE.md:46`: `LibKa0s forever: no.`

`git archive v1.150.0` of `../LibKa0s` was compared with `diff -r --strip-trailing-cr` (the option is
needed because an archive is LF and this tree is CRLF). `LibKa0s` against `libs/LibKa0s`: only
library-side extras, the undeclared icons and the Forever data files. `testkit` against
`tests/_kit`: empty.

`LibStub("LibKa0s-…")` lookups were found for every module named in `01_CURRENT_STATE.md`. The
absence of a private console, widget set, dispatcher, harness or test framework is the compliant
state.

## E3: suites, lint, budgets

| Command | Result |
|---|---|
| `lua tests/run.lua` | 2190 passed, 0 failed, 1 skipped, 2191 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2180 passed, 0 failed, 11 skipped, 2191 total |
| `luacheck .` | 0 warnings / 0 errors in 193 files |
| `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | Ran 56 tests, OK |
| `lua tests/perf.lua` | budget: 57 checks, 0 over (factor 2) |

`lua tests/run.lua --list` is identical to `docs/test-cases.md` apart from line endings.

## E4: complexity and the watch list, `F-03`

```
$ bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 46328 NLOC / 6435 funcs, avg NLOC 6.7, avg CCN 2.1 (max 15), avg tokens 56.0 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261226-113815 measured 2faa8d5, 21 commit(s) behind HEAD — its figures describe a tree this one is no longer
```

The `2.2.0` bundle recorded 0 warnings, max CCN 15 and 6426 functions, so there is no drift.

**Band.** Scope: tracked Lua without `libs/` and `tests/_kit/`; `tests/` is included.

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | awk '$1>=1000'
   1140 core/KickCD.lua
   1170 locales/enUS.lua
   1055 modules/Castbar.lua
   1116 modules/IconGrid.lua
   1160 modules/IconGrid_Render.lua
   1289 settings/Spells.lua
   1073 tests/perf.lua
   1048 tests/test_castbar_frame.lua
   1167 tests/test_schema.lua
   1050 tests/test_settings_spells_editor.lua
  73445 total
```

**Accepted at each release tag.** `for t in 2.0.0 2.1.0 2.2.0; do git show
$t-release:docs/automated-tests/RESULTS.md | grep -E '^\| 1000'; done`, file names only:

- 2.0.0: `core/KickCD.lua`, `locales/enUS.lua`, `modules/IconGrid.lua`, `modules/IconGrid_Render.lua`, `settings/Spells.lua`, `tests/test_castbar_frame.lua`, `tests/test_schema.lua` 
- 2.1.0: `core/KickCD.lua`, `locales/enUS.lua`, `modules/Castbar.lua`, `modules/IconGrid.lua`, `modules/IconGrid_Render.lua`, `settings/Spells.lua`, `tests/test_castbar_frame.lua`, `tests/test_schema.lua`, `tests/test_settings_spells_editor.lua` 
- 2.2.0: `core/KickCD.lua`, `locales/enUS.lua`, `modules/Castbar.lua`, `modules/IconGrid.lua`, `modules/IconGrid_Render.lua`, `settings/Spells.lua`, `tests/perf.lua`, `tests/test_castbar_frame.lua`, `tests/test_schema.lua`, `tests/test_settings_spells_editor.lua` 

Seven names are in all three lists. The record's own words, on `core/KickCD.lua`'s row
(`docs/automated-tests/RESULTS.md:193`): "Carried forward at the 2.2.0 release run (third release run:
2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID before the next release (anti-pattern #53)".

## E5: stale statements, `F-02`

- `docs/ARCHITECTURE.md:191`: `Seven unused Ace modules (AceBucket, AceComm, AceHook, AceLo`
  - docs/ARCHITECTURE.md:191:scheduling here is C_Timer throughout (After, plus one NewTimer behind the options drag throttle)
  - docs/module-map.md:554:scheduling here is C_Timer throughout (After, plus one NewTimer behind the options drag throttle)
  - 376:/dev-copilot:wow-settings-rework
  - 376:/dev-copilot:wow-settings-coverage
  - 376:/dev-copilot:wow-settings-review
- `KickCD.toc:182`: `# The WoW Forever port's probe verbs (MKF-KC-16): /kcd debug probe records client facts into`
- `KickCD.toc:184`: `# at call time, when the probe starts or an event reaches its private frame.`
- `modules/Probe.lua:422`: `if not state.target then state.target = NS.NewBusTarget and NS.NewBusTarget() or nil end`
- `core/LifecycleSetup.lua:113`: `-- is not in standDown's module loop -- but its five subscriptions (two bus messages,`
- `core/LifecycleSetup.lua:114`: `-- three game events) are registrations`
- `settings/Spells.lua:1137`: `local PANEL_EVENTS = {`
  - that table has five rows, and `settings/Spells.lua:1164` and `:1174` register two bus messages:
    seven, as `docs/slash-dispatch.md:96` says
- `docs/settings-panel.md:515`: `| How often the countdown, the cooldown opacity and the tint repaint | modules/IconGrid_Ticker.lua:225 | every 0.1 seconds, o`
- `modules/IconGrid_Ticker.lua:225`: `if next(_cdIcons) == nil then`
- `modules/IconGrid_Ticker.lua:255`: `_cdTicker = _G.C_Timer.NewTicker(0.1, _tickAllCdIcons)`
- `docs/settings-panel.md:520`: `| Crop of the cast bar's spell icon | modules/Castbar_Frame.lua:305 | 0.08 each edge (NS.C`
- `modules/Castbar_Frame.lua:305` is an empty line
- `modules/Castbar_Frame.lua:319`: `NS.CropIcon(frame.icon)`

The installed plugin's `commands/` holds `wow-settings.md` and none of the three retired names.

## E6: docs shape, packaging, line endings, `E-06`

```
$ awk '/^## /{if(h)print n, h; h=$0; n=0} {n++} END{print n, h}' docs/ARCHITECTURE.md
52 ## Overview
54 ## Module map
25 ## Namespace, naming, and the module publishing pattern
23 ## Invariants worth not breaking
34 ## External dependencies
16 ## Message bus
33 ## Slash commands
63 ## Settings schema
16 ## Event subscriptions
9 ## The stand-down: disabled is total
22 ## Frame layering
6 ## Skins
4 ## Taint notes
9 ## Known limitations
61 ## Documentation map
62 ## Documented deviations
30 ## Load order

$ wc -l docs/ARCHITECTURE.md
525 docs/ARCHITECTURE.md
```

- **Documentation map.** Every `.md` directly in scope under `docs/` has exactly one row; the
  `docs/seed-research/` bundles are frozen and named as a directory.
- **Missing store.** `grep -c 'pre-release-checklist' docs/ARCHITECTURE.md` prints 0, while `git ls-files
  docs/pre-release-checklist` lists the 2026-12-26 bundle (`F-02`, item 7).
- **Quirks blocks.** The vendored block of `docs/midnight-quirks.md` against `client-quirks.md`, and
  of `docs/forever-quirks.md` against `forever-quirks.md`: `diff` empty for both, both stamped v2.153.1.
- **Packaging.** `AUDIT.md`'s three `.pkgmeta` checks, run as written: no output.
- **Line endings.** `.gitattributes` equals the 85-line canonical body. The working-tree check over
  `git ls-files -z`, no exclusions, counted 0 files that disagree with the pin.

## E7: issue store

`gh issue list --state all --limit 200 --json number,title,state,labels`, read only. #11, #12, #14
and #23 are `state:will-not-do`; #38 is `state:done`. #14's body says "Reopen only if the premise
below stops holding"; items arrived with `ae89207` (KickCD#5). The one item call:

- `core/Items.lua:197`: `NS.Compat.RequestLoadItem(itemID)`
