# KickCD: Execution Plan (2026-12-30)

Keyed to `02_DEVIATIONS.md` and `04_TECHNICAL_DESIGN.md`. Every row waits for the owner's ruling.

| Row | Deviation | Grade | Work | Files | Done when |
|---|---|---|---|---|---|
| **P1** | `KICKCD-F-01` | Medium, MUST | Cancelable hold timer and its step-4 case (design 1) | `modules/Castbar.lua`, `tests/test_disabled.lua`, `tests/test_settings_coverage.lua`, `docs/test-cases.md`, the README Tests badge | `grep -n 'C_Timer.After' modules/Castbar.lua` prints nothing; the new case is red without the fix and green with it |
| **P2** | `KICKCD-F-03` | Low, MUST | Seven dispositions point at a tracked id and an owner (design 3) | `docs/automated-tests/RESULTS.md` | No row reads *Accepted* for a fourth release run |
| **P3** | `KICKCD-F-02` | Low, MUST | Correct the six stale statements and name the missing store (design 2) | `docs/ARCHITECTURE.md`, `docs/module-map.md`, `docs/settings-panel.md`, `KickCD.toc`, `core/LifecycleSetup.lua` | Each `E5` line reads true against the tree, and the map names `docs/pre-release-checklist/` |
| **P4** | `KICKCD-E-06` | Low, SHOULD | Spill two hub sections (design 4) | `docs/ARCHITECTURE.md`, `docs/schema.md`, `docs/module-map.md` | The hub is near 430 lines and the kit's doc suites pass |

**Order.** P1 first: it is the only row that blocks a release (`releasing-§2.B17`, an open MUST of
Medium grade). P2 belongs before the next release run, which would otherwise carry the rows a fourth
time. P3 goes before P4 because both edit the hub.

**Gate for every row.** `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, all clean. Commit subjects start with the
deviation id, which is how `releasing-§2.B17` finds the closing commit.

**Owner only.** Filing GitHub issues, if that is the chosen tracker for P2. P1 needs no new in-client
check for its effect, since the change is invisible; the existing SCOV-9 row covers the hold itself.
