# Test and sim mode re-look: fix list (2026-12-16)

Phase 2a. Files 01 to 03 freeze at approval. The approval is recorded below, and Phase 2b writes
`04_PLAN.md`.

**Coverage now.** The focus is the fade, the one release change since `2.0.0-release` with no
earlier re-look (KC-5 and KC-35 were closed by `docs/test-sim/2026-12-14/`). It has 18 rows
(`02_COVERAGE.md`). Retail: 15 seen through `U` / `S` (one of them only by clicking steps inside a
fade), 1 headless or smoke only, 1 wrong, 1 n/a. WoW Forever: 15, 0, 1, 2. The unlock preview and
every scenario already drive the fader, because a session plays the real engine. The gaps are the
stop (one row wrong), and the pairing of the simulator with live fades, which no case and no smoke
row exercises.

## Owner approval

**The owner's instruction, in the run's conversation (2026-12-16):** "update test/sim mode data
(we'll be releasing changes soon) for all addons that support it".

The run lead applies it to this list as follows:

- **APPROVED:** every P1 row (there are none), and every P2 or P3 row that closes a gap on a feature
  changed since `2.0.0-release`. Each kind counts: test or sim data, a state word, a scenario or step,
  a characterization case, a smoke row or a doc line.
- **DEFERRED:** rows only about older, unchanged features, for the owner to choose later.

The open decisions the command would otherwise ask through AskUserQuestion were made by Claude. They
are listed under *Claude's calls* below.

| ID | Priority | Status |
|---|---|---|
| TS-1 | P2 | **APPROVED** (the fade, FF-2) |
| TS-2 | P3 | **APPROVED** (the fade, FF-2) |
| TS-3 | P3 | **APPROVED** (the fade, FF-2) |
| TS-4 | P3 | **APPROVED** (the fade, FF-2; Sim document 9.3.13.8) |
| TS-5 | P3 | **APPROVED** (the fade, FF-2) |
| D-1 to D-4 | P2 / P3 | **DEFERRED** (older features; carried from 2026-12-09 through 2026-12-14) |

## P1: wrong or unsafe

None. No marker is missing while a session runs, no id is invented, nothing is sent or saved, every
start route shows the step panel, and every scenario plays to its end on both clients (the baseline,
`01_INVENTORY.md` §1.7).

## P2: player-visible gaps

| ID | Gap and evidence | Cells | Kind | Files | Characterization test (red without the fix) | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **A stop mid-cast leaves the cast bar fading out with the session's spell and no strip.** The stop hides the cyan strips first (`modules/Sim.lua:528-530`, step a0), then re-syncs (`:544-550`, step b): `PLAYER_TARGET_CHANGED` with the seam off reaches `Castbar:Reevaluate` → `Stop` → `hideBar` (`modules/Castbar.lua:301-305`, `:726-742`), a **fade-out** outside the masked mode. `Stop` empties the bar but keeps its name and icon, so the session's cast stays on screen for up to `general.fadeOut` (0.2 s default, 1 s max) unmarked. The same holds for a grid the re-sync or the combat end (step c) hides under *In combat*, though its icons are already the real ones. | FD16 | **sim** (a stop step) | `modules/Sim.lua`: a last `OnStop` step (d), after (b) and (c), that finishes every grid's and cast bar's fade-out the re-sync started (`NS.Fade.HideNow` on each instance whose fader reads `Fading == "out"`), so the displays leave with the strip, as a stand-down already does (FF-2's call). A fade-**in** to real data is left alone. Its header comment and the stop's block comment. | `tests/test_sim_session.lua` (or `test_fade.lua`, beside its `live` helper): "with fades live (1 s) and visibility *Always*, `/kcd sim stop` while `pull`'s first cast runs leaves the target bar hidden, no fade running (`W.FadeActive() == 0`) and no strip". `-- red under:` no step (d): the bar is still shown and fading after the stop. A second case: "in the masked mode the same stop already hides at once" (a characterization, green before). | new SIM-31 | both |

## P3: depth

| ID | Gap and evidence | Cells | Kind | Files | Characterization test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-2 | **No case plays a scenario under live fades, and no smoke row asks the player to watch one.** Every `test_sim_*` suite runs the kit's instant fades (01 §F). `miss` is the one way a player sees the masked fade on demand (FD7, FD9, FD11); FADE-7 needs a real uninterruptible caster. | FD7, FD8, FD9, FD11 | **suite-only** + **smoke** | `tests/test_sim_e2e.lua` (a fades-live block: `W.FadeMode("live")`, stepped with `W.FadeStep`, restored with `W.FadeMode(nil)`), `docs/smoke-tests.md` | "`miss` with fades live in the masked mode: after step 3 the grid and bar stay at alpha 0 through the whole fade-in; after step 5 both reach their resting alpha; step 9 played **inside** a fade-in drops both to 0 at the next step; step 11 hides both at once with no fade running". "`pull` under *Always* with fades live: the first cast's bar fades in and its kick fades it out to hidden". `-- red under:` a grid writer that reads the cast's flag once at the fade's start (step 9 mid-fade keeps the ramp), and the existing `:184` mutant (the fader on the frame itself). | new SIM-30: Fade-in and Fade-out 1, default visibility, `/kcd lock`, `/kcd sim start miss`, pause on step 2, click step 3 → for the whole second no icon or bar shows; click 5 → both come up over the second; click 7, then click 9 within the second → both drop to nothing at once; click 11 → gone at once. Then visibility *Always*, `/kcd sim start pull` → the bar fades in at each cast and out after each kick. | both |
| TS-3 | **The masked fade cases feed plain booleans.** `test_fade.lua:184`, `:208`, `:271` set `notInterruptible` to `true` / `false`; no fade case hands the fade's writer a `Kit.secret`. | FD17 | **suite-only** | `tests/test_fade.lua` | Retail-pinned (`T.retailClient`, `T.typedSecrets`, as `test_items.lua`'s TS-4 cases): "with a `Kit.secret` flag, every masked fade step of the grid and the cast bar hands `SetAlphaFromBoolean` that same secret, and nothing raises". `-- red under:` `Compat.InterruptFlag` coercing (`flag and true or false`), which hands the setter `true` in place of the secret. Lua 5.1 cannot trap a boolean test (the kit header), so the identity of the setter's argument is the assertion. | none (FADE-7 is the in-game check) | Retail |
| TS-4 | **The Sim mode box during the step panel's fade-out.** KickCD reads `IsPanelShown` (logical), but repaints only on the library's `onShown`. A pinned KickCD check is owed for the part KickCD owns; the late notify on the close mark is the library's (upstream U-1). | FD18 | **suite-only** + **smoke** | `tests/test_sim_checkbox.lua` | "with fades live, `/kcd sim panel` then `/kcd sim panel` again (HidePanel): `NS.IsSimMode()` reads false while the panel is still fading, and the open page repaints at once". `-- red under:` an `NS.IsSimMode` that reads the frame's `IsShown()`. | a step in SIM-30: close the idle panel with `/kcd sim panel` at Fade-out 1 → the Sim mode box unticks at once | both |
| TS-5 | **Docs: the simulator and the fade.** Nothing says a session's displays fade with the Window tab, which scenario shows the masked fade, or what the stop does. The Window tab's rows are the library's composed rows (options-ui-§24), so the hint cannot go in a tooltip. | FD7-FD11, FD16 | **doc** | `README.md` (the *Simulator* paragraph: the grid and bar fade with the Window tab; `miss` shows the interruptible-only mode's fade), `docs/scope.md` (the simulator's stop), `docs/testing.md` (the sim suites' fades-live block and the new cases), `docs/smoke-tests.md` (the FADE intro names SIM-30), `docs/test-cases.md` and the README badge regenerated | none (doc only) | — | both |

## Claude's calls (the open decisions)

1. **TS-1 fixes the stop rather than recording it.** The stop is a mode switch, like the stand-down
   FF-2 already hides at once: the session's last frame should leave with its strip. Finishing only
   fade-**outs** keeps a display the real world shows (a real target casting) fading in to real data,
   which needs no marker. The alternative, keeping the strip up until every fade ends, would make the
   strip outlive the session the step panel says has stopped.
2. **TS-1 is P2, not P1.** The session has ended, the content is on its way out, and the default
   visibility (the masked mode) already hides at once. It is still a player-visible frame of
   simulated data with no marker, so it is fixed now.
3. **No new scenario and no new step.** Every event that drives the fade is already a step. TS-2
   uses `miss` and `pull` as they are, so no step count moves.
4. **SIM-30 is driven by clicking steps, not by a pace change.** The pace floor and the fade ceiling
   would have to cross for a flip to land mid-fade on its own; clicking a step inside a 1 s fade-in
   is the reliable way, and the step panel already holds on a clicked step.
5. **No held state word.** The exception rules one out (anti-pattern #80), and the unlock preview
   already draws every non-masked fade at the player's settings.
6. **TS-4's KickCD part is the logical read and the repaint on `HidePanel`.** The close mark's late
   notify is the library's (U-1), filed upstream, never patched here (no hook on the library's frame).

## Trade-offs

- **One data set against many states.** No data set is added: the masked states are steps in `miss`,
  and a player clicks to hold on any of them.
- **Overflow without noise.** Not touched by the fade.
- **Determinism.** The fades-live cases step the fader by hand (`W.FadeStep`), so they are exact; the
  scenarios stay pure functions of the client and the list.
- **A scenario against a suite case.** The masked fade is something a player wants to watch, so it
  gets a smoke row on an existing scenario (TS-2). The secret path and the box are edge paths, so
  they get cases (TS-3, TS-4).
- **Per-client scenarios.** Unchanged: all five run on both clients, and the fade is one code path.
  TS-3 is Retail only, because WoW Forever has no secrets.
- **Test churn.** None of the existing cases changes: the new cases restore `W.FadeMode(nil)` and add
  rows. `docs/test-cases.md` and the README badge move with the case count.

## Side findings (left alone)

- None of the rows is a render bug in the displays. TS-1 is a stop-order issue on a simulator
  surface, fixed here because the command owns the simulator's stop.

## Upstream items (LibKa0s)

| ID | Item | Evidence |
|---|---|---|
| U-1 | **The step panel's close mark tells the host it closed only at the fade-out's end.** The close mark calls the renderer's `panel.Hide` (`SimPanelRender.lua` 8, `buildChrome`, `close = panel.Hide`), which starts `W.FadeHide`; the host's `panel.onShown` fires from `shownEdge`, hooked on the frame's `OnHide` (`SimPanel.lua` 13, `hookDrag`), which runs at the real `Hide` when the fade ends. `HidePanel` checks the edge after its call, so it is not affected. A host box (KickCD's Sim mode, options-ui-§15) therefore stays ticked for the fade-out's length after the close mark, against standalone-windows' *Fading in and out* (a row that reports whether a window is open reads the logical state). Fix in the library: the close mark (and the toggle) run the shown-edge check after the hide call, as `HidePanel` does. By code reading at v1.135.0; owed a smoke check in game. | `git -C ../LibKa0s show v1.135.0:LibKa0s/SimPanelRender.lua` (`panel.Hide`, `:470-474`), `…:LibKa0s/SimPanel.lua` (`shownEdge`, `hookDrag`) |
| U-2 | **The Sim document 9.3.13.8 relabels three older entries as 9.3.13.7.** *The default title says SIM* (`LK-78`), *the tooltip title follows the skin* (`FS-L2`) and *the peels* (`LK-M2-PEEL`) read "What changed at version 9.3.13.7", though none shipped there. Documentation only. | `git -C ../LibKa0s diff v1.135.0:docs/api/Sim/version-9.3.13.7-docs.md v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md` |

## Deferred carry-overs (older features, for the owner to choose later)

| ID | From | Gap | Why deferred |
|---|---|---|---|
| D-1 | 2026-12-09 TS-5 | An enemy **empowered cast** has no step (Retail) | Older feature, unchanged since `2.0.0-release`. Rare; the world has no empowered shape; CAST-14 covers the bar live. |
| D-2 | 2026-12-09 TS-6 | A **friendly caster** not opening the grid, in a session | Older, unchanged. Pinned headless and by SIM-2 in game. |
| D-3 | 2026-12-09 TS-7 | **Off cooldown but unusable** is never drawn | Older, unchanged. It needs a world flag and a step for a state the live client shows the moment it happens. |
| D-4 | 2026-12-09 TS-9 | Seven Retail combat-path cases trap secrets by hand, not with `Kit.secret` | Older paths, unchanged. A kit-adoption pass across the suites; TS-3 does the fade's paths only, because they are new. |

## Smoke rows this owes (Results blank)

- **New:** SIM-30 (TS-2, with TS-4's step) and SIM-31 (TS-1). Both clients.
- **Amended:** none. The FADE section's intro gains a pointer to SIM-30 (TS-5); no FADE row's steps
  change, so their owner passes stand.
