# Analysis — 20261217-224055

- **Addon:** KickCD 2.0.0 → 2.1.0 (release run, `--release 2.1.0`)
- **Verdict:** green
- **Commit:** `1d2cdf2` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-233344` (the 2.0.0 release run)

## Headline

This is the release run for 2.1.0 and every gate holds: lint 0/0 over 190 files, 2069 passed, 1 skipped and 0 failed of 2070, 7 perf scenarios measured, and 0 functions above CCN 15 with 0 blind and 0 crashed files ([`manifest.json`](manifest.json)). The out-of-bundle Forever headless run, over this commit plus the version edits, has 2059 passed, 11 skipped and 0 failed of 2070. Since the previous run, 67 commits later, the suite grew by 72 cases (items, the fade and the TS and TS2 sim work), and two files newly crossed into the 1000–1500 band, each with a disposition below.

The first release gate run on 2026-12-17 (`20261217-214542` at `0ee5dcd`, not kept in this repo) was refused: `entryText` in `modules/Diagnostics.lua` measured CCN 18. Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/KickCD/`. One commit cleared it: `1d2cdf2` (REL-FIX: split CCN>15 function (entryText) for the 2.1.0 gate), which moved the item row to `itemEntryText()` and the known-spell lookup to `spellKnown()` with the output text unchanged. This run measured that commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233344 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 190 files | [`lint.txt`](lint.txt) | 184 → 190 files, still 0/0 |
| tests | pass | 2069 passed, 1 skipped, 0 failed, 2070 total (Retail, the bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +72 cases (1998 → 2070), passed 1997 → 2069 |
| tests (Forever) | pass | 2059 passed, 11 skipped, 0 failed, 2070 total | none: `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) writes no bundle; console summary line | +72 cases (1998 → 2070), passed 1987 → 2059, 11 skipped unchanged |
| perf | pass | 7 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every `api/iter`, `book/iter` and `bytes/iter` figure identical; `ms/iter` moved within timing noise |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +2176, functions +318, avg tokens 55.8 → 56.0, other averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 43289 |
| Functions | 6017 |
| Avg NLOC / function | 6.7 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 56.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 9 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Tool versions: Lua 5.1.5, Luacheck 1.2.0, lizard 1.24.0 ([`manifest.json`](manifest.json) `host`). The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0).

The one skipped Retail case is the same diagnostics-contract opt-out case as at 2.0.0: this addon keeps the default, so the opt-out branch does not apply. It is a standing skip with its reason, not a pass. The Forever skips are the Retail-only cases.

## What moved

- **lint:** 0/0, now over 190 files. Six new files: `core/FadeSetup.lua` and `tests/test_fade.lua` (the fade, FF-2), `core/Items.lua` and `tests/test_items.lua` (items in the spell lists, KC-5), `tests/test_sim_real_name.lua` (no real name in the sim, RV-KC) and `tests/test_sim_panel_header.lua` (the sim panel's header marks, RV-1311).
- **tests:** 1998 → 2070 cases. The four new suites carry 47 (`test_items` 25, `test_fade` 15, `test_sim_real_name` 5, `test_sim_panel_header` 2). The rest are in the sim suites (`test_sim_drivers` +5, `test_sim_e2e` +5, `test_sim_world` +4, `test_sim_session` +3, `test_sim_clients`, `test_sim_marker` and `test_sim_checkbox` +1 each), `test_schema` +2, `test_unitlabel_apply` +2 (the label that grows up, KC-35) and `test_settings_spells_editor` +1. See [`test-cases.md`](test-cases.md).
- **perf:** 7 scenarios, as before. `api/iter`, `book/iter` and `bytes/iter` are identical in every row. `ms/iter` fell in six rows and rose in one (`castStart` 0.01671 → 0.01904; `spellPoll` 0.03801 → 0.03016, `cdText` 0.00573 → 0.00375). These are wall-clock readings on a shared host and no work-count figure moved with them, so they are noise, not a regression ([`perf.json`](perf.json)).
- **complexity:** NLOC 41113 → 43289, functions 5699 → 6017, from items, the fade and their suites. Avg NLOC 6.7 and avg CCN 2.1 unchanged; avg tokens 55.8 → 56.0. Warnings 0 and Max CCN 15, unchanged.
- **file bands:** 7 → 9. Newly crossed: `modules/Castbar.lua` (980 → 1003, the fade) and `tests/test_settings_spells_editor.lua` (982 → 1018, the item rows). Grew inside the band: `core/KickCD.lua` 1107 → 1122, `locales/enUS.lua` 1012 → 1067, `modules/IconGrid.lua` 1055 → 1105, `modules/IconGrid_Render.lua` 1090 → 1094, `settings/Spells.lua` 1002 → 1048, `tests/test_schema.lua` 1093 → 1126. `tests/test_castbar_frame.lua` stayed at 1001. None is over the cap.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. The release gate enforces zero functions above CCN 15.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1122 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1067 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `modules/Castbar.lua` | 1003 | Accepted, **newly crossed**: 451 NLOC in 39 functions, max CCN 14; peel a seam before the next sizable addition |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1105 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1094 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1048 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1001 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1126 | Accepted (carried). Second release run carrying it |
| 1000–1500 (on notice) | `tests/test_settings_spells_editor.lua` | 1018 | Accepted, **newly crossed**: case count, not tangle (715 NLOC in 102 functions, max CCN 7) |

Two entries newly crossed since `20261210-233344`, and both carry a disposition in `RESULTS.md`. The seven carried entries are on their second release run as Accepted (2.0.0, 2.1.0); 1.5.0 had no band files. None has reached three consecutive release runs (anti-pattern #53), but all seven reach it at the next release unless one is fixed or tracked. The full dispositions are in [`RESULTS.md`](../RESULTS.md#files-by-layout-1-band).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** 20. Test-mode data: none (KickCD has a simulator and no test mode; unlocking is its preview). The heuristic's placeholder-table hits, `defaults/Spells.lua` and `settings/Spells_Header.lua`, are `DEMONHUNTER` class keys, and its name hit `media/screenshots/showcase/social-preview.png` is a showcase image; all three were dropped as false matches. Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimStrip.lua`, `modules/SimWorld.lua`. Suites: `tests/sim_support.lua`, `tests/test_sample_names.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_clients.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_interference.lua`, `tests/test_sim_marker.lua`, `tests/test_sim_panel_header.lua`, `tests/test_sim_real_name.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`.
- **Commits since `2.0.0-release` touching them:** 10 (against 12 that touched `core/`, `modules/` or `settings/`).
- **Note:** refreshed twice since 2.0.0. The 2026-12-14 pass (`docs/test-sim/2026-12-14/`) added the `item` scenario for KC-5 and a large-label strip case for KC-35: `d3d2e55` (TS-1), `da79e39` (TS-2), `fd8dd71` (TS-3), `19a69fa` (TS-6), `41dfb80` (TS-7), `133270d` (TS-REV). The TS2 pass of the 2026-12-16 pre-release run (`docs/test-sim/2026-12-16/`, merged 2026-12-17) covered the fade: `bf90d5e` (TS2-0, the re-look), `07f97ac` (TS2-1, a sim stop finishes its fade-outs), `e4bc1ae` (TS2-2, miss and pull under live fades), `dce8b7c` (TS2-3, the masked fade on Retail's secret flag), `f2c9dae` (TS2-4, the Sim mode box during the panel's fade-out), `0b80206` (TS2-5, docs). D-1 to D-4 stay deferred.

## Showcase

Showcase: captured at 57d6170 (2026-12-12), 13 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The seven Accepted band entries carried since 2.0.0 reach their third release run at the next release (anti-pattern #53): each then needs a fix or a tracked deviation ID. New here; no deviation ID yet.
