# Analysis — 20261210-021712

- **Addon:** KickCD 1.5.0
- **Verdict:** green
- **Commit:** `8d16829` (feat/2026-12-10-side-findings)
- **Previous run:** `20261209-191814`

## Headline

All four suites pass. The Retail bundle has 0/0 lint over 184 files, 1996 passed, 1 skipped and 0 failed of 1997, 7 perf scenarios, and 0 functions above CCN 15 with 0 blind and 0 crashed files ([`manifest.json`](manifest.json)). The out-of-bundle Forever headless run has 1986 passed, 11 skipped and 0 failed of 1997. This run was made for the side-findings pass. It closes KC-AT-1: the re-vendored runner (LibKa0s v1.130.1, kit revision 74, `8d16829`) reads the six-column perf table, so `suites.perf.scenarios` is 7 again and `RESULTS.md` → `## Perf` carries the `book/iter` column. `tests/perf.lua` was not changed. The `spellPoll` bytes question from the same finding is also settled: the figure was always 4992.2 bytes per poll, and the 1576.4 at `20261104-042110` was a GC artifact of the measurement (see *What moved*). On every release-gate input (four suites at pass, complexity warnings 0), this bundle passes.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-191814 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 184 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1996 passed, 1 skipped, 0 failed, 1997 total (Retail, the bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever) | pass | 1986 passed, 11 skipped, 0 failed, 1997 total | none: `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) writes no bundle; console summary line | unchanged (1986 / 11 / 0 of 1997 at the previous run) |
| perf | pass | 7 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | manifest scenarios 0 → 7 (the KC-AT-1 parse fix); every `api/iter`, `book/iter` and `bytes/iter` figure identical |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 41101 |
| Functions | 5698 |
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

Every value above comes from [`manifest.json`](manifest.json) `suites.complexity`. The run is sighted (`blindFiles` 0) and measured (`crashedFiles` 0).

**tests: the 1 skip is a pre-existing condition.** It is the kit's diagnostics-contract case for an addon that opts out of logging. It does not apply, because KickCD keeps the default ([`tests.txt`](tests.txt), line 1955). It is counted in the total and not in `passed`. The Forever run skips 11, the same as the previous run's Forever figure. That run writes no artifact, so which cases they are is not recorded here.

## What moved

- **lint:** 0/0 over 184 files, unchanged. `.luacheckrc` still excludes `libs/`, `docs/audits/`, `_dev/`, `tests/_kit/` and `docs/reviews/` (`RESULTS.md` → `## Lint`).
- **tests:** 1997 cases, unchanged, and 0 failed under both profiles. The only commits since the previous run are the smoke-row marking (`b873db3`) and the LibKa0s v1.130.1 re-vendor (`8d16829`). Neither adds a case, so the flat count is expected.
- **perf:** the manifest count went from 0 to 7. The same seven scenarios ran as last time: `spellPoll`, `spellState`, `iconApply`, `probeOverheadOff`, `probeOverheadOn`, `castStart` and `cdText`. The cause was the runner's five-field row parse, not the addon. The re-vendored runner (`tests/_kit/run-automated-tests.sh`, the `isrow()` reader in the perf block) accepts a row of five or more fields, so the six-column table that `c6f6529` introduced is counted and tabulated. Every deterministic figure in [`perf.txt`](perf.txt) matches the previous run's [`perf.txt`](../20261209-191814/perf.txt): `spellPoll` 18.0 api, 6.0 book, 4992.2 bytes; `castStart` 208.3 bytes; `cdText` 2.0 api, 800.0 bytes. Timings are for orientation only.
- **perf, the `spellPoll` bytes question (KC-AT-1's second half):** the side finding asked for a bisect of `c6f6529^` against `c6f6529`. That bisect was run on scratch exports outside the repo, and both read 4992.2, so `c6f6529` is not the cause. Bisecting the first-parent range `d88fbe5..c6f6529^` puts the step at `0223f1f`, the LibKa0s v1.89.0/v1.90.0 re-vendor merge, and within it at `4bd1834` (v1.89.0). That commit touches only `libs/`, `tests/_kit/` and docs. Splitting the two payloads puts the whole step in `libs/`: kit-only reads 1992.3, libs-only reads 4992.2. But the library code is not on the poll path. `measure()` in `tests/perf.lua` collects before and after the loop and leaves the collector running during it. Re-running scratch copies of `d88fbe5`, `56fccbc` and HEAD with `collectgarbage("stop")` around the loop gives 4992.2 for `spellPoll` at all three. So the per-poll allocation has not changed since `d88fbe5`. The earlier, lower readings were the incremental collector reclaiming garbage inside the loop while the heap was smaller. A bigger vendored library raised the post-collect heap and the collector's threshold, and the loop then stopped triggering a cycle. This is a harness-shape effect, not a Retail allocation increase. These scratch figures are not part of this bundle, which records only its own run.
- **complexity:** every figure is unchanged. No source file changed between the two runs.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| None. | | | |

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1107 | Accepted, newly crossed: 994 → 1107 since `d88fbe5`; 488 NLOC in 93 functions (max CCN 15), the rest comments and blanks. Watch: peel a seam before the next sizable addition, not after |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1012 | Accepted, newly crossed: 886 → 1012; a flat locale table (556 `L[...]` keys, no control flow), growth is string count, not tangle |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1055 | Accepted — 475 NLOC in 60 functions; the rest is comments and blanks, one cohesive per-unit grid manager already peeled twice |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1090 | Accepted, newly crossed: 980 → 1090; 446 NLOC in 42 functions (max CCN 14), already the render half peeled off `modules/IconGrid.lua` |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1002 | Accepted, newly crossed: 969 → 1002; 386 NLOC in 55 functions (max CCN 12), one settings page's composer |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1001 | Accepted, newly crossed: 704 → 1001; case count, not tangle: 796 NLOC in 104 functions, max CCN 4 |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1093 | Accepted — case count, not tangle: 648 NLOC of individual schema cases |

The runner carried every disposition forward. No entry is new and none is blank. These are non-release runs, so no entry has moved closer to the three-consecutive-release-runs line.

## Actions

1. **KC-AT-1: closed.** The scenario count is fixed upstream (kit revision 74), and the `spellPoll` bytes rise is explained as a measurement artifact, not a regression. No change to `tests/perf.lua` was needed for the count.
2. **`measure()` lets the collector run inside the loop (new here):** `tests/perf.lua`'s `bytes/iter` can read lower than the true allocation whenever the heap is small enough for a GC cycle to land mid-loop. That is what made 1576.4 → 4992.2 look like a regression. Stopping the collector between `kbBefore` and `kbAfter` would make the figure exact and independent of how big the vendored library is. It is not done here, because this bundle does not show it is needed. It is a candidate for a future perf-harness change, and since every Ka0s addon's `tests/perf.lua` follows the same pattern, possibly for the kit's guidance too.
3. **Carried from the previous run:** `core/KickCD.lua` (1107) is the band entry closest to a real seam. Plan its peel before it grows further. The preview-mode re-look is owed at the next version bump (this is not a release run, so `## Preview and simulation data` is omitted).
