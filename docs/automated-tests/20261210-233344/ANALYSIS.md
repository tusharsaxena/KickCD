# Analysis — 20261210-233344

- **Addon:** KickCD 1.5.0 → 2.0.0 (release run, `--release 2.0.0`)
- **Verdict:** green
- **Commit:** `5244d70` (feat/2026-12-10-release-2.0.0)
- **Previous run:** `20261210-021712`

## Headline

This is the release run for 2.0.0 and every gate holds: lint 0/0 over 184 files, 1997 passed, 1 skipped and 0 failed of 1998, 7 perf scenarios measured, and 0 functions above CCN 15 with 0 blind and 0 crashed files ([`manifest.json`](manifest.json)). The out-of-bundle Forever headless run has 1987 passed, 11 skipped and 0 failed of 1998. Since the previous run the suite grew by one case (the skin picker close pin, `6a9373e`), and nothing crossed a threshold. Nothing to act on.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-021712 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 184 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1997 passed, 1 skipped, 0 failed, 1998 total (Retail, the bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +1 case (1997 → 1998), passed 1996 → 1997 |
| tests (Forever) | pass | 1987 passed, 11 skipped, 0 failed, 1998 total | none: `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) writes no bundle; console summary line | +1 case (1986 → 1987 passed, 11 skipped unchanged) |
| perf | pass | 7 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | every `api/iter`, `book/iter` and `bytes/iter` figure identical; `ms/iter` moved within timing noise |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +12, functions +1, averages unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 41113 |
| Functions | 5699 |
| Avg NLOC / function | 6.7 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 55.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 7 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Tool versions: Lua 5.1.5, Luacheck 1.2.0, lizard 1.24.0 ([`manifest.json`](manifest.json) `host`). The complexity run is sighted (`blindFiles` 0, `crashedFiles` 0).

The one skipped Retail case is the diagnostics-contract opt-out case: this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch does not apply and the case above it holds the contract ([`tests.txt`](tests.txt), line 1956). It is a standing skip with its reason, not a pass. The 11 Forever skips are the Retail-only cases, unchanged from the previous run.

## What moved

- **lint:** unchanged, 0/0 over 184 files.
- **tests:** 1997 → 1998 cases. The new case is in `tests/test_skin_picker.lua` (`6a9373e`, pinning the first-run skin picker's close on the client default after the LibKa0s v1.131.0 re-vendor). `tests/test_client_shape.lua` was edited for the Interface 120107 line (`0d91b7e`) without changing its case count.
- **perf:** 7 scenarios, as before. `api/iter`, `book/iter` and `bytes/iter` are identical in every row. `ms/iter` moved both ways (`spellPoll` 0.04096 → 0.03801, `cdText` 0.00408 → 0.00573, `probeOverheadOn` 0.00058 → 0.00082); these are wall-clock readings on a shared host and no work-count figure moved with them, so they are noise, not a regression ([`perf.json`](perf.json)).
- **complexity:** NLOC 41101 → 41113, functions 5698 → 5699, all averages and Max CCN unchanged. Band files 7 → 7, same files and LOC.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. The release gate enforces zero functions above CCN 15.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1107 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1012 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1055 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1090 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1002 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1001 | Accepted (carried). First release run carrying it |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1093 | Accepted (carried). First release run carrying it |

Nothing newly crossed since `20261210-021712`. The previous release run (`20261009-191808`, 1.5.0) had 0 band files, so no entry has yet carried *Accepted* across three consecutive release runs (anti-pattern #53). The full dispositions are in [`RESULTS.md`](../RESULTS.md#files-by-layout-1-band).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** 18. Test-mode data: none (KickCD has a simulator and no test mode; unlocking is its preview). The heuristic's two placeholder-table hits, `defaults/Spells.lua` and `settings/Spells_Header.lua`, were `DEMONHUNTER` class keys and were dropped as false matches. Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimStrip.lua`, `modules/SimWorld.lua`. Suites: `tests/sim_support.lua`, `tests/test_sample_names.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_clients.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_interference.lua`, `tests/test_sim_marker.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`.
- **Commits since the previous release touching them:** 43 since `1.5.0-release` (against 134 that touched `core/`, `modules/` or `settings/`).
- **Note:** refreshed by the 2026-12-09 test-sim pass, `docs/test-sim/2026-12-09/`. Its fix commits since `1.5.0-release` that touched the listed files: `62054dd` (TS-1, spell-list resets refuse during a session; `tests/test_sim_interference.lua`), `a3605d6` (TS-3, a Delay step pushes back the boss scenario's fourth cast; `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`), `2262a61` (TS-4, the miss scenario raises a shield mid-cast; `modules/SimScenario.lua`, `tests/test_sim_e2e.lua`) and `c82c955` (TS-8 and TS-10; `core/SimSetup.lua`, `modules/Sim.lua`). `6523f9f` (TS-2, the Bar color tooltip hint) was part of the same pass but touched none of the listed files. TS-5, TS-6, TS-7 and TS-9 were deferred in that bundle's `04_PLAN.md`.

## Actions

None.
