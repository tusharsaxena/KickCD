# Analysis — 20270101-030342

- **Addon:** KickCD 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** e38baea (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-113815 (the 2.2.0 release run)

## Headline

**RELEASE GATE PASSED for 2.3.0.** All four suites pass, no function is above CCN 15, every file was
sighted, and WoW Forever's headless suite is green too. The run was preceded by a green trial on the same
commit. Two watch-list files reach their third release as *Accepted* and are owed a fix or a tracked id;
that is a question for the owner and does not hold the release.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 193 files |
| Tests (Retail) | PASS | 0 failed of 2224 (2223 passed, 1 skipped) |
| Tests (WoW Forever) | PASS | 0 failed of 2224 (2213 passed, 11 skipped) |
| Perf | PASS | 7 scenarios, budgets 58/58 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-113815 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 193 files | [`lint.txt`](lint.txt) | nothing |
| tests | pass | 2223 passed, 1 skipped, 0 failed, 2224 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2185 → 2223 passed (+38); the skip unchanged |
| perf | pass | 7 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 57 → 58 checks (`simStartFriend`); 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 46251 → 47247, functions 6426 → 6522 |

| Metric | Value |
|---|---|
| Total NLOC | 47247 |
| Functions | 6522 |
| Avg NLOC / function | 6.8 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 56.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 10 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Skips.** The one Retail skip is the diagnostics-contract case for an addon that opts out of turning
logging on; KickCD does not opt out, and the case above it covers the default. The Forever suite was run
beside this bundle with `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no artifact here. It skips
that case and ten that test the Cooldown Manager gate, which exists on Retail only.

**Frame budgets.** 58 checks ran and none went over. The slowest check is `spellsEditToggle25` at 6.157 ms
against 32 ms, and the slowest first open is `spellsFirstOpen` at 3.102 ms against 100 ms. Every check also
holds ceilings on bytes, API calls, frames and widgets. Those counts are what protect the client, since the
headless mocks understate milliseconds.

## What moved

- **Tests:** +38 cases since the 2.2.0 release run.
- **Lint:** the same 193 files, still 0/0.
- **Perf:** one new check, `simStartFriend`, for the simulator's new scenario. `unitsLabelTabGeneral` went
  from 121740 to 424844 bytes and `unitsIconsTabVisibility` from 269831 to 105991, with API, frame and widget
  counts unchanged in both. `tests/perf.lua` traces the first to the mock's table growth, moved there by the
  new *Tool window scale* row. The second is a drop, and that file has no note on it. The ceilings re-set since 2.2.0 are
  dated in that file, with reasons. `reportList` prints 396 lines against a ceiling of 396, so the next line
  added to it needs a new ceiling.
- **Complexity:** NLOC +996 and functions +96. Avg NLOC went from 6.7 to 6.8 and avg tokens from 55.7 to 56.5;
  avg CCN and max CCN did not move.

## Complexity watch list

### Functions

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files

None over the cap and none newly crossed. The full dispositions are in [`RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1140 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1191 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `modules/Castbar.lua` | 1071 | Accepted, third release run: asked as `BAND:modules/Castbar.lua` |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1145 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1159 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1289 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/perf.lua` | 1081 | Accepted, second release run |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1045 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1167 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/test_settings_spells_editor.lua` | 1050 | Accepted, third release run: asked as `BAND:tests/test_settings_spells_editor.lua` |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is `docs/test-sim/2026-12-31-3/`,
  made for this release at `35a566a`. It found nothing to fix and rests on this release's three earlier looks
  (`2026-12-30`, `2026-12-31`, `2026-12-31-2`); the first of them changed the simulator.
- **Files reviewed:** simulator: `modules/Sim*.lua` and `core/SimSetup.lua`; data: `defaults/Spells.lua`; what the
  newest look read besides: `modules/IconGrid.lua`, `modules/Cooldowns.lua`, `modules/Probe.lua`,
  `settings/Icons.lua`, `core/Util.lua`, `locales/enUS.lua`; suites: `tests/test_sim_*.lua` and
  `tests/test_sample_names.lua`. KickCD has no test mode: unlocking is its preview.
- **Commits since `2.2.0-release` touching them:** 10, merges not counted
- **Note:** refreshed by b890203, which adds the `friend` scenario: a friendly caster, a kick that is off
  cooldown but not usable and, on Retail, an empowered cast. 0de3115 brought the Retail starter lists up to
  12.1.7.71586. No P1, P2 or P3 row is open.

## Actions

1. `modules/Castbar.lua` and `tests/test_settings_spells_editor.lua`: give each a split or a tracked id. New
   here; saved for the owner as `BAND:modules/Castbar.lua` and `BAND:tests/test_settings_spells_editor.lua`.
