# Analysis — 20261226-113815

- **Addon:** KickCD 2.1.0 → 2.2.0 (release run, `--release 2.2.0`)
- **Verdict:** green
- **Commit:** 2faa8d5 (master)
- **Previous run:** 20261226-111832 (refused release run); previous release run 20261217-224055 (2.1.0)

## Headline

All four suites pass and the release gate holds: 0 lint findings, 2185 cases passed with 0 failed, 57 of
57 frame budgets within, and no function above CCN 15 with every file sighted. Two earlier attempts at this
release were refused (20261226-111400 on a simStartPull byte ceiling set from a bare perf run,
20261226-111832 on that and an LF checkout); both causes were fixed in 2faa8d5 before this run. The one
thing to act on is the watch list: seven on-notice files have now carried *Accepted* across three release
runs.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-224055 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 193 files | [`lint.txt`](lint.txt) | 190 → 193 files, still 0/0 |
| tests | pass | 2185 passed, 1 skipped, 0 failed, 2186 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2069 → 2185 passed (+116); the skip unchanged |
| perf | pass | 7 scenarios, budgets 57/57 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budget checks added with the settings coverage tabs; 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 43289 → 46251, functions 6017 → 6426, averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 46251 |
| Functions | 6426 |
| Avg NLOC / function | 6.7 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 55.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 10 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the same skip every run since 2.0.0 records (`tests.txt`); Forever's headless
suite, run beside this bundle under `KA0S_KIT_CLIENT=forever`, read 2175 passed, 0 failed, 11 skipped.
Perf's largest window is `spellsListChange25` at 10.9 ms against 32 ms; every check holds its widget,
frame, row and API counts, which is what protects the client, since the mocks understate ms.

## What moved

- Tests +116 cases since the 2.1.0 release run: settings coverage (SC-1..31), the settings review
  (PF-1..31), the pooled Spells list (#161), the perf fixes (PL-R) and the test and sim re-look (TS3).
- Lint scope grew by 3 files, still clean.
- Complexity grew in size only (NLOC +2962, functions +409); avg NLOC, avg CCN and max CCN did not move.
- Perf: simStartPull's ceilings were re-set from the release battery's arguments in 2faa8d5 (Retail
  265,600 → 273,100 bytes; Forever 277,200 → 285,600); this run reads it within them, no count moved.

## Complexity watch list

Functions: None. Files: ten in the 1000–1500 band, none over the cap (RESULTS.md carries the table and
its dispositions). `tests/perf.lua` (1067) was ruled at this run. `core/KickCD.lua`, `locales/enUS.lua`,
`modules/IconGrid.lua`, `modules/IconGrid_Render.lua`, `settings/Spells.lua`,
`tests/test_castbar_frame.lua` and `tests/test_schema.lua` have carried *Accepted* across three
consecutive release runs (2.0.0, 2.1.0, 2.2.0): each is owed a fix or a tracked deviation ID
(anti-pattern #53).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the release lead)
- **Files reviewed:** test-mode data: `defaults/Spells.lua`, `settings/Spells_Header.lua`,
  `tests/test_sample_names.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`,
  `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimStrip.lua`, `modules/SimWorld.lua`;
  suites: `tests/sim_support.lua` and the twelve `tests/test_sim_*.lua`
- **Commits since the previous release touching them:** 4 (28 commits touched `core/`, `modules/` or
  `settings/`)
- **Note:** refreshed by 71f8175 (TS3-1 to TS3-6, the test and sim re-look of 2026-12-26,
  docs/test-sim/2026-12-26/): the item scenario's stack of 3, kicks ending INTERRUPTED then STOP, a stop
  during the hold, placement over each unit's visibility while unlocked, tooltips naming the scenario that
  shows them, and Retail's Remaining format on secret durations.

## Showcase

Showcase: captured at 57d6170 (2026-12-12), 42 UI commits since
Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. Seven on-notice files (listed above) owe a fix or a tracked deviation ID before the next release
   (anti-pattern #53); new here.
2. Refresh the CurseForge gallery with `/dev-copilot:wow-screenshot-showcase` (42 UI commits since the
   captures).
