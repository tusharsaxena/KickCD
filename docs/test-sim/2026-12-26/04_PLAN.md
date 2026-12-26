# Test and sim mode re-look: plan and ledger (2026-12-26)

Phase 2b. Files 01 to 03 are frozen from approval on; only the ledger below moves.

## Approval

The owner asked for every roster addon's test and sim data to be refreshed for the 2026-12-26 release
and said "use your best judgement for this, dont wait for my approval". The run lead recorded the
rulings in Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: for KickCD, **TS-1 to
TS-6 taken**, nothing deferred. The work ran on the release branch, `feat/2026-12-26-release`, not
a separate `feat/<date>-test-sim` branch.

## Rows

| ID | Ruling | Commit id |
|---|---|---|
| TS-1 | Taken | TS3-1 |
| TS-2 | Taken | TS3-2 |
| TS-3 | Taken | TS3-3 |
| TS-4 | Taken | TS3-4 |
| TS-5 | Taken | TS3-5 |
| TS-6 | Taken | TS3-6 |

Deferred carry-overs D-1 to D-4 and the upstream items U-1 and U-2 stay as `03_FIX_LIST.md` records
them. This run filed nothing upstream.

## Claude's calls during the build

- **TS-3's case sits in `tests/test_sim_e2e.lua`, not `tests/test_sim_session.lua`.** The session suite
  plays the injected `test` scenario. The case needs `pull`'s real kick, and the e2e suite already has
  the harness for that. The assertion is the one the fix list names.
- **The case pins the stop one step after the kick.** That step is a party kick on the Focus cast, so
  the Target bar is still held when `/kcd sim stop` runs. The case asserts this before stopping.
- **TS-1's floor case** (a use never takes a stack below 1) passes before the fix as well, because
  the old world always answered 1. It guards the floor against later changes. The case that fails
  without the fix is the badge case (3, 2, gone, 2).
- **TS-2 fires the pair per unit.** `fireCast` delivers each event to every unit showing the cast, so
  a cast on both Target and Focus gets INTERRUPTED twice, then STOP twice. Both handlers key on the
  unit, so the order between units does not matter.
- **TS-5's tooltips have no backticks.** A tooltip draws them literally. The wording follows the
  existing *Add type* tooltip ("/kcd sim start item shows one in a made-up fight.") and sits before
  the default sentence. The README *Simulator* sub-section went from 292 to 294 words, under the
  300-word cap, after trimming elsewhere in the section to fit the two clauses.

## Test churn

- `tests/test_sim_drivers.lua`: the `ItemUse` case now pins `BAG_UPDATE_COOLDOWN,BAG_UPDATE_DELAYED`.
  The `Kick` lands, `Kick` charge and `PartyKick` cases now pin the extra `UNIT_SPELLCAST_STOP`, and two
  of them were renamed to match.
- `tests/test_sim_world.lua`: a listed unworn item answers `W.ITEM_STACK` (3), not 1.
- `tests/test_settings_coverage.lua`: PBR-KC-3's hold-tooltip pin includes the new sentence.

## Smoke rows owed (Results blank)

- New: **SIM-32** (TS-1), **SIM-33** (TS-2 and TS-3). Both clients.
- Amended or cleared: none.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the `TS3-1 + … + TS3-6:` commit on `feat/2026-12-26-release` |
| TS-2 | Done | same commit |
| TS-3 | Done | same commit |
| TS-4 | Done | same commit |
| TS-5 | Done | same commit |
| TS-6 | Done | same commit |

Gate at the commit: Retail 2185 passed, 0 failed, 1 skipped (2186); WoW Forever 2175 passed, 0 failed,
11 skipped (2186); the same with `--jobs auto`; luacheck 0 warnings / 0 errors; seed tests OK.

The next `/dev-copilot:bump-version` asks Step 1b's question. This bundle and its commit are the
evidence for a *Refreshed* answer.
