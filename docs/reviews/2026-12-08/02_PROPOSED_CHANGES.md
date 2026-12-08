# 02 — Proposed changes (KickCD review, 2026-12-08)

**Standard resolved:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, from the sibling checkout
`../WowAddonStandards` at `969d90b`. The checkout was clean and equal to `origin/master`, so no
network fetch was made. The rules cited below are from that copy.

## HLD — themes

### T1. One stood-down question, asked everywhere (F-001, F-004, F-007)

`NS.IsDown()` (`core/LifecycleSetup.lua:229`) is the addon's only answer to "is the addon stood
down". Three places get around it today. The skin notice asks a name that does not exist (F-001).
The probe never asks (F-004). The Spells page registers without asking when its build runs late
(F-007). The theme is to route all three through the latch the addon already has, and to add
**no second teardown path** (anti-patterns #85; slash-commands-§7 *one latch, named holds*).

- *Alternative rejected:* define `NS.IsStoodDown = NS.IsDown` as an alias, so the copied sibling code
  works unchanged. Two names for one question is the drift that produced F-001. Use the one the
  addon already exports.
- *Alternative rejected:* teach `P.Record` to early-return while down. That is a draw gate
  (anti-patterns #85): the events would stay registered. The probe has to be **stopped** by
  `standDown`.

### T2. Get the release gate back to zero warnings (F-002)

Lower `fitBlock`'s decisions by **removing** them, not by moving them into a helper with no
meaningful name (anti-patterns #52). The two edge picks are symmetric, so one named function,
`edgeFrame(edgeName)`, can answer both. That leaves `fitBlock` as plain sequencing.

- *Alternative rejected:* record the warning as an accepted Disposition. automated-tests-§3 gates
  the tag on zero warnings, and a Disposition does not lift the gate.
- The two new band files (`core/KickCD.lua` 1079, `modules/IconGrid_Render.lua` 1090) need a
  Disposition at the next release's regeneration, not a split now (layout-§1: on notice, not over).

### T3. Measure the Forever hot path (F-003)

Give `tests/perf.lua` the Forever world when `KA0S_KIT_CLIENT=forever`, the same way `tests/run.lua`
stamps it, so the runner measures what a Forever player runs. The load list stays TOC-derived
(testing-§9). The runner stays outside the green gate (performance-§9).

### T4. Probe hygiene (F-005, F-006)

These are small and local: prune fired timers, derive the signature from `P.SPELL_LOCK`, and reset
`lastBook` on clear.

### T5. Text and docs consistency (F-008, F-009, F-010)

Rename "Grid" to "Units" in the TOC comment and the smoke checklist. Route the debug rows and the
probe's lines through `NS.L`. Guard `NS.Slash.cli` in the sim refusal.

## Upstream change-set

None. No finding traces into `libs/` or `tests/_kit/`.

## LLD — per change

### C-01 (F-001): the skin notice asks `NS.IsDown`

- **File:** `core/SkinSetup.lua`, `noticeGlobal` and `NS.MaybeShowSkinNotice`.
- **Before → after:**

  ```lua
  -- :500
  local d = NS.db or (NS.addon and NS.addon.db)      -- before
  local d = NS.db                                    -- after (NS.addon was removed; core/KickCD.lua:29)
  -- :512
  if NS.IsStoodDown and NS.IsStoodDown() then        -- before
  if NS.IsDown and NS.IsDown() then                  -- after
  ```

- **Also:** in the combat retry closure (`:521-524`), re-ask `NS.IsDown()` before calling back in, so
  a stand-down during combat ends the retry chain.
- **Tests (new, in `tests/test_disabled.lua` or `tests/test_skinsetup.lua`):**
  1. With `enabled = false` and a fresh `db.global.skinNotice`, `NS.MaybeShowSkinNotice()` answers
     `nil, "standdown"` and the picker is not shown. The claim is still recorded through the
     record-only path. Comment: `-- red under: reverting :512 to NS.IsStoodDown`.
  2. With `enabled = false` and in combat, no `C_Timer.After` is scheduled.
- **Test count:** +2 cases. `docs/test-cases.md` and the README `[tests]` badge move in the same change.
- **Risk:** low. The branch already exists and is exercised in every sibling.
- **Standards:** slash-commands-§7 (total stand-down). Nothing new is introduced.

### C-02 (F-002): split `fitBlock`'s symmetric edge picks into one named function

- **File:** `modules/IconGrid_Handle.lua`, `fitBlock` (`:133-150`).
- **Sketch:**

  ```lua
  -- The frame bounding one vertical edge of the unit's block: the label on the icons, else (a bar
  -- anchored on this edge) the label on the bar or the bar itself, else nil.
  local EDGE_READER = { TOP = "FrameAbove", BOTTOM = "FrameBelow" }   -- file scope: no per-call table
  local function edgeFrame(lbl, unit, edgeName, barEdgeName, bar)
      local reader = lbl and lbl[EDGE_READER[edgeName]]
      local onIcons = reader and reader(lbl, unit, "icons")
      if onIcons then return onIcons end
      if not (bar and barEdgeName == edgeName) then return nil end
      return (reader and reader(lbl, unit, "castbar")) or bar
  end

  local function fitBlock(inst)
      local block, grid = inst.handleBlock, inst.grid
      if not (block and grid) then return end
      local unit = inst.unit
      local lbl = NS:GetModule("UnitLabel", true)
      local edge = barEdge(unit)
      local Castbar = edge and NS:GetModule("Castbar", true)
      local bar = Castbar and Castbar.GetCastbarFrame and Castbar:GetCastbarFrame(unit) or nil
      NS.Util.FitHandleBlock(block, grid,
          edgeFrame(lbl, unit, "TOP", edge, bar), edgeFrame(lbl, unit, "BOTTOM", edge, bar))
  end
  ```

- **Before writing it:** add a characterization test that pins today's `top`/`bottom` choice for
  the six cases the header comment lists (`:111-115`). Use `tests/test_icongrid_handle.lua`, with
  a label above or below, a bar on TOP or BOTTOM, and neither. The refactor is then mechanical, and
  the test proves it.
- **Side effect:** the per-call `label` closure is gone.
- **Expected direction:** `fitBlock` falls below CCN 15, and the warnings count returns to 0. The next
  release's regeneration confirms this. Nothing is regenerated now.
- **Test count:** + the characterization cases (about 6). The inventory and badge move in the same change.
- **Standards:** anti-patterns #52 (no nameless helper: `edgeFrame` says what it answers),
  automated-tests-§3.

### C-03 (F-003): the Forever world in the offline runner

- **File:** `tests/perf.lua`, the environment block (`:28`, `:61-70`).
- **After:** read `os.getenv("KA0S_KIT_CLIENT")`. When it is `forever`, load
  `tests/wow_mock_forever.lua` and apply it to `mocks` after `makeEnv`, exactly as `tests/run.lua:161-165`
  does. Then pick a Forever class whose seed list has a known rank. Keep both load lists derived.
- **Then add one scenario,** `spellPollRanks`: `Cooldowns:Refresh` on the Forever world with a ranked
  family (for example Rogue Kick, 4 ranks) known at rank 4. Assert the deterministic API count per
  watched spell, the way `spellPoll` already asserts 3 on Retail. No wall-clock assertion.
- **Docs:** `docs/performance.md`'s offline table gains the Forever row, with today's measured
  number written in the same change.
- **Risk:** none at runtime. The runner is ungated (performance-§9). Scenarios are not test cases
  (testing-§7), so the badge does not move.

### C-04 (F-004): `standDown` stops the probe

- **Files:** `core/LifecycleSetup.lua` `standDown` (`:118-140`) and `modules/Probe.lua`.
- **After:**

  ```lua
  -- core/LifecycleSetup.lua, standDown, beside NS.HideSkinPicker():
  if NS.Probe and NS.Probe.IsRunning and NS.Probe.IsRunning() then NS.Probe.Stop() end
  -- modules/Probe.lua, P.Start: refuse while stood down, like the simulation refusal
  if NS.IsDown and NS.IsDown() then return false, "stood down" end
  ```

  The probe is session-only by design, so it is **not** restarted on stand-up. The owner restarts
  it. The `stop` entry that `P.Stop` writes is a write from a player action (`/kcd disable`), not
  from a game event.
- **Tests:** in `tests/test_probe.lua`, start the probe, set `enabled = false`, then assert that the
  probe frame's registration set is empty and that firing `UNIT_SPELLCAST_START` on target adds no
  entry. Comment: `-- red under: dropping the Probe line from standDown`. Assert `P.Start()` answers
  `false, "stood down"` while disabled. +2 cases. The inventory and badge move.
- **Standards:** slash-commands-§7, anti-patterns #85 (stopped, not gated).

### C-05 (F-005, F-006): probe timers and signature

- **File:** `modules/Probe.lua`.
- `playerCast` (`:342-353`): let the callback remove its own handle from `state.timers` (or keep
  at most one pending read and cancel the previous one, since only the newest cast's read matters).
- `spellbookEvent` (`:357-365`): build `sig` by walking `P.SPELL_LOCK` instead of literal ids.
- `P.Clear` (`:440-448`): set `state.lastBook = nil`.
- **Tests:** one case asserting `#P._state.timers` stays bounded after 10 fired casts. +1 case.

### C-06 (F-007): the Spells page registers only while up

- **File:** `settings/Spells.lua`, `ensurePanel` (`:831`) and `Spells.StandUp` (`:960-962`).
- **After:** at `:831`, `if not (NS.IsDown and NS.IsDown()) then Spells.RegisterPanelEvents() end`. The
  stand-up path still calls `RegisterPanelEvents`, so a page built while down gets its events on
  the next stand-up.
- **Test:** in `tests/test_disabled.lua`, load disabled, simulate a parked registration (build the
  page after the hold), and assert that the Spells target has no registrations. +1 case.

### C-07 (F-008): "Grid" to "Units" in the text

- `KickCD.toc:209`: `… so the tree reads General, Units, Spells, Profiles.`
- `docs/smoke-tests.md`: PANEL-3 (`:256`) and the other "Grid page" / "Open Grid" step text
  (`:115`, `:326`, `:547`) say "Units". The page key `grid` stays as it is: it is a code identifier,
  and `docs/ARCHITECTURE.md:589` already writes it that way.
- The README changelog row for 1.4.0 (`README.md:153`) stays. It records what shipped then.

### C-08 (F-009): route the debug rows and probe lines

- `core/KickCD.lua:474-538` and `modules/Probe.lua:469-486`: wrap each user-visible string in
  `NS.L[...]`. Add the keys to `locales/enUS.lua`, under a `-- /kcd debug` group, with no dead keys
  (localization-§3).
- Keep format strings whole (`L["probe not started: %s"]:format(why)`), never concatenated fragments.

### C-09 (F-010): guard the sim refusal

- `modules/Sim.lua:137`:
  `local cli = NS.Slash and NS.Slash.cli; return (cli and cli:DisabledLine()) or L["KickCD is disabled."], "stood down"`.
  Reuse an existing locale key if one carries the disabled wording. Otherwise add one.

## Standards conformance (per change)

| Change | Conformance |
|---|---|
| C-01 | Restores slash-commands-§7. It uses the existing latch, adds no alias, and leaves `libs/` alone (library-stack-§5). |
| C-02 | anti-patterns #52 avoided: the helper is named for what it answers. The file-scope `EDGE_READER` table avoids a per-call allocation (anti-patterns #43). A characterization test comes first. |
| C-03 | performance-§9: outside the gate, no wall-clock assertion, load lists derived (testing-§9). Scenarios are not counted as cases (testing-§7). |
| C-04 | slash-commands-§7 / anti-patterns #85. The probe is stopped by the one latch, not gated. No second teardown. |
| C-05, C-06 | Local, with no new deviation. C-06 keeps the one stand-up path. |
| C-07 | documentation consistency only. |
| C-08 | localization-§3 (*Routed* stays routed; no dead keys). |
| C-09 | No new deviation. |

None of these changes touches `libs/` or `tests/_kit/`.
