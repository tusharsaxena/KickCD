# Test and sim mode re-look, 2026-12-09: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, with the fix list's recommendations.** The run lead made this call on the owner's
behalf, under the owner's ruling in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that
this run executes each addon's test-and-sim fix list with the run lead approving. Recorded 2026-12-09,
before any addon code changed. The owner reviews this bundle and the smoke rows before merge, and can
reverse any call below.

The eight open decisions of 03_FIX_LIST.md, answered:

| # | Question | Answer |
|---|---|---|
| 1 | TS-1: refuse the three spell-list reset routes during a session? | Yes, all three, with the existing line `End the simulation first (/kcd sim stop).` |
| 2 | TS-2: (a) the hint, or (b) a section-aware placeholder? | (a), the hint. The exception forbids a held state word, and `miss` already draws the look. |
| 3 | TS-3: pushback step in `boss`? | Yes, after "cast 4", labeled `%s's cast is pushed back`. |
| 4 | TS-4: the shield going up, in `miss`? | Yes. |
| 5 | TS-5: the empowered step? | Deferred, as recommended. |
| 6 | TS-6 and TS-7? | Deferred, as recommended. |
| 7 | TS-8 and TS-10? | Take both. |
| 8 | TS-9? | Deferred, as recommended. |

## Claude's calls

- **TS-1 guards the routes, not the writers.** `Database:ResetSpellList` and `Database:ResetAllSpells` are
  also reached by *Reset all settings*, which stops the session first (options-ui-§15, SIM-17). A refusal
  inside the writers would turn that stop-then-reset into a silent no-op. So the check sits in
  `/kcd spells reset`, `/kcd spells resetall` and the popup's accept. The popup is checked at accept, not
  at show, because a session can start while the popup is open.
- **TS-2 rides the Non-interruptible *Fill* block's *Bar color* tooltip.** The composer's `tooltips`
  override (compose minor 10, options-ui-§16) replaces that row's canonical tooltip with one that keeps
  its sentence and adds the hint. It needs no note row. A note row would be a widget of its own on a
  tab whose blocks are pinned by `test_schema`'s SUBSECTIONS. The README's *Simulator* paragraph names
  the same route.
- **TS-3: a pushed-back cast ends at its new end.** The `Delay` driver lengthens the held cast through a
  new `W.DelayCast`. The end timer `endOnTime` armed at the start would then fire at the old end, so the
  timer now re-arms for the time left when the cast has been pushed past it. The pushback is one story
  second (`D.PUSHBACK`), scaled by the pace like every other story time.
- **TS-4 keeps the "on cooldown" kick.** The kick after "casts again" still meets the cooldown, which is
  half of the scenario's label. The shield goes up after it, and a new kick then meets the shield. The
  second cast runs for `SC.SHIELD_CAST` (5 s), not `SC.CAST` (3 s), so it is still live for that kick and
  for the completion a step later. `miss` grows from 11 steps to 13 on both clients.
- **Commits.** This plan first, then one commit per fix in the order TS-1, TS-3, TS-4, TS-2, then TS-8 with
  TS-10. Every commit updates this ledger.

## Rows left for later

| ID | Why |
|---|---|
| TS-5 | Deferred, as recommended. Enemy empowered casts are rare, the world has no empowered shape to hold one, and CAST-14 covers the bar live on Retail. |
| TS-6 | Deferred, as recommended. A friendly caster not opening the grid is pinned headless and by SIM-2 in game. A step would cost a label, step-count churn and a smoke row for a state no player watches for. |
| TS-7 | Deferred, as recommended. "Off cooldown but unusable" needs a world flag and a step, for a state the live client shows the moment it happens. |
| TS-9 | Deferred, as recommended. Moving seven Retail combat cases onto `Kit.secret` is a kit-adoption pass across the suites, not a test-and-sim gap. Each case already fails on the operation it guards. |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | Spell-list resets refuse during a session (H5) | done: the interference case was red before the fix (`spells reset` reset the list), SIM-24 added | this commit |
| TS-3 | `Delay` step: pushback in `boss` | done: four cases red before the fix (no driver, no step), and the new-end case red under a one-shot end timer; SIM-25 added | this commit |
| TS-4 | Shield-up step in `miss` | done: the miss e2e case and the pace case were red before the step; SIM-11 amended, its new half owing a sign-off | this commit |
| TS-2 | Uninterruptible look: the `/kcd sim start miss` hint | done: the `test_schema` case was red before the override; README, scope, settings-panel and SIM-11's amendment name it | this commit |
| TS-8 | Nameless cast case | done: a characterization case (no fix owed), red under a `truncateName` that measures nil | this commit |
| TS-10 | Stale simulator comments | done: comment-only, in `core/KickCD.lua`, `core/SimSetup.lua` and `modules/Sim.lua` | this commit |
