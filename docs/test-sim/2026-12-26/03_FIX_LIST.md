# Test and sim mode re-look: fix list (2026-12-26)

Phase 2a. Files 01 to 03 freeze at approval. Nothing here has been approved yet; the run lead
records the owner's go-ahead here and Phase 2b writes `04_PLAN.md`.

**Coverage now.** The focus is the 2026-12-24 settings coverage build (SC-1 to SC-9, SC-26, SC-27,
SC-31), the only player-visible display change since `2.1.0` with no re-look. 20 rows
(`02_COVERAGE.md`): 17 seen through the unlock preview or a scenario on both clients, 1 Retail row
reached only headless (the secret count, which no mode can show), 2 event-driven gaps (the item
count moving, the client's end pair after a kick), and 2 correct-by-code rows with no case (a stop
during a hold, the unlock overriding a unit's own visibility). No P1.

## P1: wrong or unsafe

None. No marker is missing, no id is invented, nothing is sent or saved, every start route shows the
step panel, every scenario plays to its end on both clients (baseline green, `01_INVENTORY.md` §1.7),
and every new setting's path is read by its renderer.

## P2: player-visible gaps

| ID | Gap and evidence | Cells | Kind | Files | Characterization test (red without the fix) | Smoke | Effort | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | **The `item` scenario cannot show the SC-31 count moving.** The world answers `GetItemCount` with `owned and 1 or 0` (`modules/SimWorld.lua:421-426`) and `ItemUse` changes no count (`modules/SimDrivers.lua:460-480`), so with *Show item count* on a session reads 1, 0, 1 and never a stack a use takes down, which is what SCOV-6 checks live. | N7 (and N6's "1 only") | **data** (the world's item record) + **step** (an existing step fires one more event) | `modules/SimWorld.lua`: `W.AddItem` gives an unworn item a `count` (3) and a worn one 1; `P.GetItemCount` answers `it.owned and it.count or 0`; `W.UseItem` takes one from an unworn stack (never below 1, so the story's later steps still have the item). `modules/SimDrivers.lua`: `EVENTS.ItemUse` adds `BAG_UPDATE_DELAYED`, fired after `BAG_UPDATE_COOLDOWN`; `ItemBack` restores the stack. `modules/SimScenario.lua`: the `item` header comment. | `tests/test_sim_drivers.lua` (beside the `item` cases): "with `showItemCount` on, `item` on an unworn item: the badge reads 3 after `target`, 2 after `ItemUse`, hidden after `ItemGone`, 2 after `ItemBack`; a worn item reads 1 throughout". `-- red under:` the world answering `owned and 1 or 0`. Churn: any `item` case pinning `ItemUse`'s fired events list gains `BAG_UPDATE_DELAYED`. | new SIM-32: tick *Show item count*, track a Healthstone or potion, `/kcd sim start item`: the badge reads 3, drops to 2 on "You use your item", goes with "You no longer have your item", returns at 2 | M | both |

## P3: depth

| ID | Gap and evidence | Cells | Kind | Files | Characterization test | Smoke | Effort | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-2 | **The sim's kick ends a cast with `UNIT_SPELLCAST_INTERRUPTED` alone**, where the client sends the pair (INTERRUPTED and STOP). PBR-KC-1 (a held bar ignores the pair's second, `modules/Castbar.lua:758-760`) never runs in a session, so a regression there would show only live. | N13 | **step** (two drivers fire one more event) | `modules/SimDrivers.lua`: `DRIVERS.Kick` (`:316`) and `DRIVERS.PartyKick` (`:370`) fire `UNIT_SPELLCAST_STOP` after `_INTERRUPTED` for a non-channel cast; both `EVENTS` lists gain it | `tests/test_sim_e2e.lua`: "with `holdAfterEnd` 1.5, `pull`'s first kick leaves the target bar held (a `holdToken`, shown) after both events; it hides when the hold ends". `-- red under:` PBR-KC-1 reverted (the second end drops the hold, so the bar hides at the kick). Churn: cases asserting the kick's exact fired-event list. | a step in SIM-33 (TS-3) | S | both |
| TS-3 | **The SC-9 hold inside a session: no case for the stop, no SIM row.** The hold's timer is `C_Timer.After` (`Castbar.lua:770`), not `sim:After`; a stop is clean only because the re-sync's `Stop` drops `inst.holdToken` (`:776`). Nothing pins that, and no smoke row asks for the hold in a scenario, though the unlock preview cannot draw it (skipped while unlocked, `:763`). | N11, N14 | **suite-only** + **smoke** | `tests/test_sim_session.lua` | "with `holdAfterEnd` 3, `/kcd sim stop` one step after `pull`'s first kick: the target bar is hidden, `holdToken` is nil, and advancing the clock 3 s calls no `Stop` on a hidden bar and shows nothing". `-- red under:` an `EndCast` whose timer runs `Stop` without the token check, or a re-sync that skips `Stop` on a unit with no cast. | new SIM-33: set *Hold after a cast ends* to 1.0 on Target, `/kcd sim start pull`: each kicked cast's bar stays frozen for about a second, then goes; the recast replaces a frozen bar at once; `/kcd sim stop` during a frozen bar takes it away with the strip | S | both |
| TS-4 | **No SC-8 case runs unlocked.** Placement outranks a unit's own visibility (preview-mode, *Placement outranks a visibility rule out of combat*) by code (`modules/IconGrid_Visibility.lua:70`, `modules/Castbar.lua:258`), but `test_settings_coverage.lua:445` runs locked only. | N20 | **suite-only** | `tests/test_settings_coverage.lua` | "unlocked, Focus's own visibility *In combat* and Target's *Target casting an interruptible spell*, out of combat with no cast: both grids shown and both cast bars on their preview; re-locked, both hidden". `-- red under:` the unit's mode read before the unlocked check. | none (the unlock is SCOV-14's setting in game) | S | both |
| TS-5 | **The hold and the item count are drawn only by a scenario, and their rows do not say so** (preview-mode, *Kept current at every release*, Coverage: such a row **SHOULD** name the scenario). | N7, N11 | **doc** | `locales/enUS.lua`: the SC-9 tooltip gains "Watch it with `/kcd sim start pull`."; the SC-31 tooltip gains "`/kcd sim start item` shows it." (in the tooltip pattern options-ui-§32 sets, before the default sentence); `README.md` *Simulator* paragraph: one clause each; `docs/test-cases.md` and the badge if case counts moved | `tests/test_settings_review.lua` (the tooltip pins, if it pins these strings) moves with them | none | S | both |
| TS-6 | **SC-3's *Remaining* branch is fed plain durations.** `SetFormattedText("%.1f", d:GetRemainingDuration())` (`Castbar.lua:572-573`) runs in Retail combat with a secret. | N9 (Retail combat) | **suite-only** | `tests/test_castbar_frame.lua` | Retail-pinned (`T.retailClient`, `T.typedSecrets`): "with `timeFormat` `remaining` and a duration object answering `Kit.secret` values, the tick hands that secret to `SetFormattedText` and nothing raises". `-- red under:` a format choice made from the duration (`if d:GetRemainingDuration() < 10`). | none | S | Retail |

## Claude's calls (the open decisions the command would ask)

1. **TS-1 is P2.** A player who ticks *Show item count* meets the moving badge only after a real use;
   the scenario that exists for items is the place to watch it. A held state word is ruled out by the
   exception (anti-pattern #80).
2. **TS-1's stack is 3 and a use takes one.** A worn item (a trinket) keeps 1, because using a trinket
   consumes nothing. The world never goes below 1 on a use, so `ItemGone` stays the step that shows 0.
3. **TS-2 is P3, not P2.** With or without the second event the bar looks the same; the gain is that a
   PBR-KC-1 regression shows in a session as it would live.
4. **No new scenario.** The hold rides `pull` and `leave` (TS-3), the count rides `item` (TS-1).
5. **SIM-32 and SIM-33 are new rows**, not amendments of SCOV-6 and SCOV-9, so those signed-off live
   rows keep their passes.

## Trade-offs

- **One data set against many states.** No data set; the states are steps in existing scenarios.
- **Overflow without noise.** A stack of 3 fits the badge at every size; a two-digit stack is not
  needed to show the move.
- **Determinism.** The stack is a constant; the scenarios stay pure functions of the client and list.
- **A scenario against a suite case.** The moving count is worth watching (TS-1, a step); the hold's
  stop, the unlock override and the secret format are edge paths (cases).
- **Per-client scenarios.** Unchanged: all five on both clients; TS-6 is Retail only.
- **Test churn.** TS-1 and TS-2 add one event each to two `EVENTS` lists; any case pinning those lists
  or `item`'s per-step event order moves. No step count moves.

## Side findings (left alone)

- None.

## Upstream items (LibKa0s)

Carried from 2026-12-16, still unfiled (`gh issue list -R tusharsaxena/LibKa0s` finds neither) and
still true at v1.142.0 (the Sim files are unchanged since v1.135.0):

| ID | Item |
|---|---|
| U-1 | The step panel's close mark tells the host it closed only at the fade-out's end (`SimPanelRender.lua` `panel.Hide` → `SimPanel.lua` `shownEdge` on `OnHide`), so a host's *Sim mode* box stays ticked for the fade-out. |
| U-2 | The Sim document 9.3.13.8 relabels three older entries as "What changed at version 9.3.13.7". Documentation only. |

## Deferred carry-overs

| ID | From | Gap | Why deferred |
|---|---|---|---|
| D-1 | 2026-12-09 TS-5 | An enemy empowered cast has no step (Retail) | Older feature, unchanged; CAST-14 covers it live. |
| D-2 | 2026-12-09 TS-6 | A friendly caster not opening the grid, in a session | Older, unchanged; pinned headless and by SIM-2. |
| D-3 | 2026-12-09 TS-7 | Off cooldown but unusable is never drawn | Older, unchanged; needs a world flag for a state shown the moment it happens. |
| D-4 | 2026-12-09 TS-9 | Seven Retail combat-path cases trap secrets by hand, not with `Kit.secret` | Older paths; a kit-adoption pass. |

## Smoke rows this owes (Results blank)

- **New:** SIM-32 (TS-1), SIM-33 (TS-3, with TS-2's held kick). Both clients.
- **Amended:** none.
