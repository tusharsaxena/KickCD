# KickCD: Technical Design (2026-12-30)

Fixes for the four roots in `02_DEVIATIONS.md`. No SavedVariables change, no new setting, no new
string. Nothing here has been applied.

## 1. A cancelable hold (`KICKCD-F-01`)

**Before.** `Castbar:EndCast` arms `_G.C_Timer.After(hold, …)` and guards the callback with
`inst.holdToken`. A stand-down drops the token but cannot cancel the callback.

**After.** The handle replaces the token:

- `EndCast` returns early while `inst.holdTimer` is set, then stores
  `inst.holdTimer = _G.C_Timer.NewTimer(hold, function() inst.holdTimer = nil; self:Stop(inst) end)`.
- One local helper cancels and clears `inst.holdTimer`. `Castbar:Start` and `Castbar:Stop` call it
  where they clear the token now. `Castbar:Suspend` already calls `Stop` for each unit, so both the
  `disabled` and the `perf` hold cancel it with no change to the latch.

What the player sees does not change. A canceled handle never fires, so the token test is not needed.

**Tests.**

- `tests/test_disabled.lua`, step 4: set `holdAfterEnd`, end a cast, assert a timer is live, disable
  with `keepTimers`, assert zero live timers. Falsification comment: red under `C_Timer.After`, or
  under a `Stop` that does not cancel.
- `tests/test_settings_coverage.lua` stubs `mocks.C_Timer.After` to catch the hold (its SC-9 cases),
  so it must stub `NewTimer` and return a handle. `tests/test_sim_e2e.lua` also covers the hold and
  must stay green.

**Risk.** Low. The interrupted-then-stopped event pair must still leave one hold running; the
SC-9 pair cases pin that.

## 2. Stale statements (`KICKCD-F-02`)

| Where | Before | After |
|---|---|---|
| `docs/ARCHITECTURE.md:191`, `docs/module-map.md:554` | "`After`, plus one `NewTimer` behind the options drag throttle" | Scheduling is `C_Timer` through cancelable handles (`NewTimer`, `NewTicker`); no count |
| `docs/ARCHITECTURE.md:376` | three retired settings commands | `/dev-copilot:wow-settings`, noting the three folders are its older stores |
| `docs/ARCHITECTURE.md` `## Documentation map` | `docs/pre-release-checklist/` not named | named once in the list of frozen stores |
| `KickCD.toc:182-184` | "`/kcd debug probe`", "its private frame" | "`/kcd probe`", "its AceEvent target" |
| `core/LifecycleSetup.lua:113-114` | "five subscriptions (two bus messages, three game events)" | "subscriptions (its bus messages and `PANEL_EVENTS`)" |
| `docs/settings-panel.md:515`, `:520` | `modules/IconGrid_Ticker.lua:225`, `modules/Castbar_Frame.lua:305` | the file plus `IconGrid:_RegisterCdIcon`, and the file plus its `NS.CropIcon(frame.icon)` call |

The other `file:line` cells in `## Fixed by design` are allowed by `options-ui-§27` and may stay.
Turning them into symbols in the same pass stops the next drift.

## 3. The watch list (`KICKCD-F-03`)

**Before.** Seven rows read *Accepted* for the third release run.

**After.** Each row's `Disposition` cell, the one authored cell in `docs/automated-tests/RESULTS.md`,
reads "Tracked as `KICKCD-F-03`, owner add1kted2ka0s", with its peel seam named. One id is enough
because the cause is one: file length with no tangled function. If the owner prefers issues, as #24
to #32 were used for earlier peels, the owner files them and the cells point there. `settings/Spells.lua` (1289 lines)
is the nearest to the cap and is the first to peel. No split is proposed for this release.

## 4. The hub (`KICKCD-E-06`)

**Before.** 525 lines.

**After.** `## Settings schema` keeps a short summary and one link to `docs/schema.md`; the names it
holds (registry writers, named non-setting state) move whole, because `documentation-§3` allows them
only one home. `## Module map` keeps a summary and one link to `docs/module-map.md`. That leaves
roughly 430 lines, most of the excess being the two registers that may not spill. The rule is
approximate, so that is a reasonable place to stop.
