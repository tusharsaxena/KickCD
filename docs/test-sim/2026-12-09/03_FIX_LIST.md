# Test and sim mode re-look: fix list (2026-12-09)

Phase 2a. Nothing here is executed until the owner approves it. Files 01 to 03 freeze at approval.

**Coverage now.** KickCD has no test mode: the preview-mode exception applies, and unlocking is its
preview. So the question this bundle asks is how much of the 76 drawn rows the unlock preview and
the four scenarios let a player see.

| | Rows | Seen through `U` / `S` | of which `U(real)` only | Headless only | Not covered | n/a |
|---|---|---|---|---|---|---|
| Retail | 76 | 55 | 7 | 14 | 5 | 2 |
| WoW Forever | 76 | 54 | 7 | 6 | 5 | 11 |

The simulator is in good shape against the standard: every preview-mode MUST checked is met.

The gaps are of three kinds:
- one Sim host-contract miss (TS-1);
- the cast bar's states that only a session shows, or nothing shows (TS-2 to TS-5);
- depth (TS-6 to TS-10).

## P1: wrong or unsafe

| ID | Gap and evidence | Cells | Kind | Files | Characterization test (red without the fix) | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **Destructive spell-list resets do not refuse while a session runs.** The Sim document's host contract H5 says destructive host commands refuse during a session. `/kcd resetall` does (`core/KickCD.lua:677-678`). `/kcd spells reset`, `/kcd spells resetall` and the Spells page's **Defaults** popup (`KICKCD_RESET_SPELLS`) do not (`core/KickCD.lua:944-990`, `settings/Spells.lua`). | standards check, H5 | standard finding | `core/KickCD.lua`, `settings/Spells.lua` (the popup's accept), `locales/enUS.lua` (none new: it reuses `End the simulation first (/kcd sim stop).`) | `tests/test_sim_interference.lua`: "`/kcd spells reset`, `/kcd spells resetall` and the Spells Defaults popup refuse while a session runs, and KickCDDB is unchanged". It asserts the refusal line and a byte-identical `db.profile.spells`. `-- red under:` the spells verbs with no `NS.Sim:IsActive()` check. | new SIM-24: during a session each of the three prints the line and resets nothing | both |

## P2: player-visible gaps

| ID | Gap and evidence | Cells | Kind | Files | Characterization test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-2 | **The uninterruptible look is invisible while positioning or styling.** The placeholder draws the interruptible look only (`Castbar.lua:576-586`), so a player editing the Uninterruptible tab while unlocked sees no change. Only `S:miss#3` draws it, and a session needs the grids locked. Under the exception KickCD may not add a test verb or a held state word. | C3 | **(a) doc** (recommended): the Uninterruptible section's tooltip or note and the README name `/kcd sim start miss` as the way to see it. (b) **data**: the placeholder draws the uninterruptible look while the Units page's Cast bar Uninterruptible section is the one in view. | (a) `settings/Castbar.lua` (one note row or tooltip, locale key), `README.md`; (b) `modules/Castbar.lua`, `settings/Castbar.lua` | (a) `tests/test_settings_layout_guard.lua` or the settings suite: the note row exists under the Uninterruptible section and its text names `/kcd sim start miss`. (b) `tests/test_castbar_frame.lua`: "the placeholder draws the uninterruptible look while that section is in view". `-- red under:` `applyPreviewVisuals` alone. | (a) amend SIM-11's lead with the hint; (b) new CAST row | both |
| TS-3 | **Cast pushback has no step and no case.** Castbar routes UNIT_SPELLCAST_DELAYED and CHANNEL_UPDATE to `OnCastDelayed` (`Castbar.lua:127`, `:130`). No scenario fires either, and no suite drives `OnCastDelayed`. | C9 | **step**: a new `Delay` kind (`SimDrivers`: lengthen the held cast through a new `W.DelayCast`, then fire DELAYED, or CHANNEL_UPDATE for a channel, on every unit showing it). Added to `boss` after "cast 4" as "The Hollow King's cast is pushed back". | `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `locales/enUS.lua` (step label, detail) | `tests/test_sim_drivers.lua`: "Delay lengthens the held cast and fires UNIT_SPELLCAST_DELAYED per unit; a channel fires CHANNEL_UPDATE". `tests/test_sim_e2e.lua` boss: the bar's max grows at that step. `-- red under:` no `Delay` driver. **Churn:** the boss step counts in `test_sim_e2e` and `test_sim_clients`. | new SIM-25 | both |
| TS-4 | **The shield coming up mid-cast is never shown.** The driver has the branch (`DRIVERS.Interruptible` with `interruptible = false`) and no timeline uses it. | C5 | **step** in `miss`, after "casts again": "The Shadowcaster's shield goes up", then the existing kick refused as uninterruptible. | `modules/SimScenario.lua`, `locales/enUS.lua` (one label) | `tests/test_sim_e2e.lua` miss: after the new step the cast bar draws the uninterruptible look and the next kick answers `uninterruptible`. `-- red under:` the timeline without the step. **Churn:** the miss step counts and the pace case at `test_sim_e2e.lua:505`. | amend SIM-11's miss half (its Result cleared) | both |
| TS-5 | **An empowered cast has no step.** EMPOWER_* route to the bar on Retail (`Castbar.lua:134-136`). The world's channel tuple carries no empowered positions (`SimWorld.lua:256-262`). | C11 (Retail) | **step** (Retail only, gated `NS.Compat.ForClient({ "retail" })`): an `EmpowerStart` kind and an empowered channel in the world. | `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `locales/enUS.lua` | `tests/test_sim_drivers.lua` (Retail): the step fires UNIT_SPELLCAST_EMPOWER_START and the bar shows. `tests/test_sim_clients.lua` (Forever): no scenario lists the step. | new SIM row, Retail | Retail |

## P3: depth

| ID | Gap and evidence | Cells | Kind | Files | Characterization test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-6 | A friendly caster not opening the grid is covered headless and in game (SIM-2) but never in a session. The world supports `hostile = false` (`SimWorld.lua:85-95`). | V5 | **step** in `pull` or `leave`: target a friendly caster, then swap back | `modules/SimScenario.lua`, `modules/SimDrivers.lua` (`Target` with `friendly`), `locales/enUS.lua` | `tests/test_sim_e2e.lua`: under `target_casting_interruptible` the grid stays hidden for the friendly cast | amend SIM-10 | both |
| TS-7 | "Off cooldown but unusable" is never drawn: `P.IsSpellUsable` always answers usable (`SimWorld.lua:299-302`). | G12 | **step** and a world flag | `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua` | `tests/test_sim_world.lua`: the flag makes `IsSpellUsable` answer false and the icon reads not ready | new SIM row | both |
| TS-8 | A cast whose spell has no name (uncached or unknown) has no case. | C20 | **suite-only** | `tests/test_castbar_frame.lua` | "Start renders a record with a nil name without error and draws an empty name". `-- red under:` a `truncateName` that measures nil. | none | both |
| TS-9 | The seven Retail combat-path cases trap secrets with hand-rolled metatables. These miss indexing, calling and (in some) arithmetic, all of which the kit's `Kit.secret` traps. | CB3 to CB9 | **suite-only**: move them to `T.secret` / `Kit.installSecretValue` | `tests/test_castbar_frame.lua`, `tests/test_castbar_helpers.lua`, `tests/test_icongrid_render.lua`, `tests/test_cooldowns.lua`, `tests/test_icongrid_glowgate.lua`, `tests/test_state.lua`, `tests/test_icongrid_buildlist.lua` | each case keeps its assertion. The kit's trap raises on any operation the hand-rolled one let through. | none | Retail |
| TS-10 | **Stale comments on the simulator's surfaces.** `core/KickCD.lua:358-361` says the sim is "Slash-only ... no launcher entry", but the launcher's *Sim mode* entry exists (`core/LauncherSetup.lua:161-162`). `core/SimSetup.lua:2-3` cites the Sim document "version 2.3.5"; the vendored one is 7.3.12.5. `modules/Sim.lua:372-376` says the library "does not forward a host's `panel.close`", which stopped being true at LibKa0s v1.129.0. The pin stays by hand for the reason in gap row 2. | — | **doc** (comment-only) | the three files | none (comment-only) | none | both |

## Trade-offs

- **One data set against many states.** KickCD may not add a held state word, because the exception
  forbids a test verb. So TS-2 recommends a pointer to the `miss` scenario, which already draws the
  state, over a placeholder that changes with the settings section in view.
- **Overflow without noise.** The grid's full and overflow states come from the player's own list
  (`U(real)`). No sample list is proposed: the grid draws real spells by design (D4), and a fake list
  would be the separate mock preview-mode tells a host to avoid.
- **Determinism.** Every timeline is pure (`test_sim_e2e.lua:242`) and the party is the library's
  fixed set. The new steps keep that.
- **A scenario against a suite case.** Pushback (TS-3) and the shield going up (TS-4) are steps,
  because a player wants to watch the bar react. A nameless spell (TS-8) and the secret traps (TS-9)
  are cases.
- **Per-client scenarios.** TS-5 is Retail-only, gated by the client check, and pinned absent on
  Forever. Every other row runs on both clients.
- **Test churn.** TS-3 moves the `boss` step count (Retail 15 → 16, Forever 14 → 15). TS-4 moves
  `miss` (11 → 12, plus one kick step if the refused kick is new). The cases that pin step counts or
  step positions move with them: `test_sim_e2e` and `test_sim_clients`, and SIM-4's idle preview if
  `pull` changes. TS-6 and TS-7 change `pull` or `leave` the same way.

## Side findings (left alone)

- **The two reset-all routes act differently.** `/kcd resetall` refuses during a session, while the
  panel's **Reset all settings** stops the session and resets (`test_sim_checkbox.lua`, SIM-17).
  options-ui-§15 asks the latter of the *Sim mode* row. The slash route's refusal is the H5 reading.
  Not a defect, but worth one line in `docs/slash-dispatch.md`.

## Upstream items (LibKa0s, never a local patch)

- **U-1.** The step panel's `d.panel.close = false` is fixed for the instance, so it cannot express
  pinned only while a session runs. KickCD keeps reaching the private `closeButton` and
  `UISpecialFrames` (gap row 2).
- **U-2.** The Sim document's H7 and C.11 say slash-only, with no launcher entry and no step-delay
  row. That contradicts preview-mode's three surfaces and options-ui-§15 (gap row 1).
- **U-3.** The Sim document's *What a consumer owes* says a library-absent host "degrades to a copy
  of the rows", against preview-mode rule 6 (gap row 4).
- **Standard:** preview-mode is silent on non-person sample names, such as KickCD's localized enemy
  names (gap row 3).

All four are rows in Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/plan-data/gaps/KickCD.md`, for LibKa0s v1.130.0 and standard v2.129.0.

## Deferred carry-overs

None: this is KickCD's first re-look, and no release answer exists.

## Smoke rows owed sign-off (not this command's to fill)

- SIM-10, 12, 15, 16 and 19 are *not run*.
- SIM-14's amendment and SIM-20 are *pending*.
- SIM-21, 22 and 23 have a blank Result.

## Open decisions (recommendations)

1. **TS-1:** take it, refusing all three routes with the existing line. *Recommended: take.*
2. **TS-2:** option (a), the hint, or option (b), a section-aware placeholder. *Recommended: (a).*
3. **TS-3:** take it, with the step in `boss`, labeled "%s's cast is pushed back". *Recommended: take.*
4. **TS-4:** take it, in `miss`. *Recommended: take.*
5. **TS-5:** empowered step. *Recommended: defer.* Enemy empowered casts are rare, and it needs new
   world shape; CAST-14 covers it live.
6. **TS-6 and TS-7:** *Recommended: defer.* Each is headless or live-covered, and a step costs a
   label, churn and a smoke row.
7. **TS-8 and TS-10:** *Recommended: take.* Both are cheap.
8. **TS-9:** *Recommended: defer* to a kit-adoption pass across the suites.
