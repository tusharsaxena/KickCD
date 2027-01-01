# Analysis — 20270101-112736

- **Addon:** KickCD 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** 34770e4 (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-030342 (this morning's 2.3.0 release run, on e38baea)

## Headline

**RELEASE GATE PASSED for 2.3.0.** All four suites pass, no function is above CCN 15, every file was
sighted, and WoW Forever's headless suite is green too. This run replaces this morning's, because
comments in 12 Lua files and `.luacheckrc` changed after it. No code line did, and no counted figure moved
beyond one byte in the simulator checks. There is nothing to act on.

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

| Suite | Status | Result | Artifact | Moved since 20270101-030342 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 193 files | [`lint.txt`](lint.txt) | nothing |
| tests | pass | 2223 passed, 1 skipped, 0 failed, 2224 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | nothing |
| perf | pass | 7 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | timings, and 1 byte in each `simStart*` check; 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | nothing |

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
logging on; KickCD does not opt out. The Forever suite was run beside this bundle with
`KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no artifact here. It skips that case and ten that
test the Cooldown Manager gate, which exists on Retail only.

**Frame budgets.** 58 checks ran and none went over. The slowest check is `spellsListChange25` at 5.604 ms
against 32 ms, and the slowest first open is `spellsFirstOpen` at 4.818 ms against 100 ms. Every check also
holds ceilings on bytes, API calls, frames and widgets. Those counts are what protect the client, since the
headless mocks understate milliseconds.

## What moved

- **Lint and tests:** nothing. `lint.txt`, `tests.txt` and `test-cases.md` match the previous bundle's byte for byte.
- **Perf:** each of the six `simStart*` checks reads 1 byte more, all within their ceilings. Every other count
  is the same. Timings moved both ways; the largest rise is `spellsFirstOpen`, 3.102 to 4.818 ms. `reportList`
  still prints 396 lines against a ceiling of 396, so the next line added to it needs a new ceiling.
- **Complexity:** no figure moved.
- **Since the 2.2.0 release run** (20261226-113815): 2185 → 2223 cases passed, 57 → 58 budget checks, NLOC
  46251 → 47247 and functions 6426 → 6522. Average CCN and max CCN are unchanged.

## Complexity watch list

### Functions

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files

None over the cap and none newly crossed. `modules/Castbar.lua` and `tests/test_settings_spells_editor.lua`,
which this morning's run asked about, are now tracked under `KICKCD-F-03` by the owner's answer. The full
dispositions are in [`RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1140 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1191 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `modules/Castbar.lua` | 1071 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1145 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1159 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1289 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/perf.lua` | 1081 | Accepted, second release (2.2.0, 2.3.0) |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1045 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1167 | Already tracked as `KICKCD-F-03` |
| 1000–1500 (on notice) | `tests/test_settings_spells_editor.lua` | 1050 | Already tracked as `KICKCD-F-03` |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is `docs/test-sim/2026-12-31-3/`,
  made for this release at `35a566a`. It found nothing to fix and rests on this release's three earlier looks
  (`2026-12-30`, `2026-12-31`, `2026-12-31-2`); the first of them changed the simulator. The look was not made
  again for this run. The pre-release helper no longer holds that bundle, because `2b58437` touched `core/` and
  `modules/`; that commit changed comments only, and none of the files listed below.
- **Files reviewed:** simulator: `modules/Sim*.lua` and `core/SimSetup.lua`; data: `defaults/Spells.lua`; what the
  newest look read besides: `modules/IconGrid.lua`, `modules/Cooldowns.lua`, `modules/Probe.lua`,
  `settings/Icons.lua`, `core/Util.lua`, `locales/enUS.lua`; suites: `tests/test_sim_*.lua` and
  `tests/test_sample_names.lua`. KickCD has no test mode: unlocking is its preview.
- **Commits since `2.2.0-release` touching them:** 10, merges not counted
- **Note:** refreshed by b890203, which adds the `friend` scenario: a friendly caster, a kick that is off
  cooldown but not usable and, on Retail, an empowered cast. 0de3115 brought the Retail starter lists up to
  12.1.7.71586. No P1, P2 or P3 row is open.

## Actions

None.
