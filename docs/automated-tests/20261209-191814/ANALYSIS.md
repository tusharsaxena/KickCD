# Analysis — 20261209-191814

- **Addon:** KickCD 1.5.0
- **Verdict:** green
- **Commit:** `dbb8b62` (feat/2026-12-09-addon-polish)
- **Previous run:** `20261104-042110`

## Headline

All four suites pass. The Retail bundle shows 0/0 lint over 184 files and 1996 passed, 1 skipped, 0 failed of 1997. The out-of-bundle Forever headless run shows 1986 passed, 11 skipped, 0 failed of 1997. Complexity has 0 functions above CCN 15, 0 blind files and 0 crashed files ([`manifest.json`](manifest.json)). There is one thing to act on. The manifest records **0 perf scenarios**, but [`perf.txt`](perf.txt) printed 7. Since `c6f6529` (KCD-5), `tests/perf.lua` prints a sixth column (`book/iter`). The runner only counts five-field rows, so the record undercounts what was measured. This is recorded as written, and it is not corrected by hand. The previous run is 154 commits behind HEAD, so most figures moved, and the moves come from growth rather than density.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042110 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 184 files | [`lint.txt`](lint.txt) | files 158 → 184; still 0/0 |
| tests | pass | 1996 passed, 1 skipped, 0 failed, 1997 total (Retail, the bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 1670 → 1997 (+327); skips 1 → 1 |
| tests (Forever) | pass | 1986 passed, 11 skipped, 0 failed, 1997 total | none: `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle`, run 20261209-192023, writes no bundle (console figure) | the previous run's analysis records no Forever figure, so there is no baseline to diff |
| perf | pass | 0 scenarios per the manifest; 7 rows printed in `perf.txt` (see below) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | manifest scenarios 7 → 0 (a parse miss, not a scenario loss) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 34997 → 41101, functions 4821 → 5698; averages flat |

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

Every value above comes from [`manifest.json`](manifest.json) `suites.complexity`, which agrees with the footer of [`complexity.txt`](complexity.txt). The run is sighted (`blindFiles` 0) and measured (`crashedFiles` 0).

**perf: pass, with a scenario count of 0 that is wrong.** `tests/perf.lua` exited 0 and wrote all seven buckets to [`perf.json`](perf.json): `spellPoll`, `spellState`, `iconApply`, `probeOverheadOff`, `probeOverheadOn`, `castStart` and `cdText`. Its console table in [`perf.txt`](perf.txt) now has six columns: `scenario iters ms/iter api/iter book/iter bytes/iter`. The vendored runner counts and tabulates only rows with exactly five fields (`tests/_kit/run-automated-tests.sh`, the `NF==5` reads in the perf block). So `suites.perf.scenarios` reads 0, and `RESULTS.md`'s `## Perf` says it found no table it could read. This is a regression in the record, introduced by `c6f6529` (KCD-5, 2026-12-08). It is not a regression in what was measured. At the tag, `/dev-copilot:bump-version` reads `perf` as `pass`, so the gate itself is not affected. The scenario count is the part that is wrong. The fix belongs to the addon's `tests/perf.lua` (go back to five columns, or move `book/iter` out of the table) or to the kit (read the column count from the header). The kit must not be patched here. This is filed as side finding KC-AT-1.

**tests: the 1 skip is a pre-existing condition.** It is the kit's diagnostics-contract case for an addon that opts out of logging, and it does not apply because KickCD keeps the default ([`tests.txt`](tests.txt), line 1955). It is counted in the total and not in `passed`. Under Forever, 11 cases skip, which is 10 more than under Retail. Which cases they are is not recorded here: a `--no-bundle` run writes no artifact, and this analysis cites only that run's summary line.

## What moved

- **lint:** 0/0 again. Scope grew from 158 to 184 files. `.luacheckrc` still excludes `libs/`, `docs/audits/`, `_dev/`, `tests/_kit/` and `docs/reviews/` (`RESULTS.md` → `## Lint`).
- **tests:** 1670 → 1997 cases (+327), and 0 failed on both runs. The skip count is unchanged at 1. The 154 commits since `d88fbe5` include the simulator, `docs/test-sim/2026-12-09/` and the settings work. `docs/test-cases.md` and the README badge (`1996/1996`) already match this count at HEAD.
- **perf:** the manifest count fell from 7 to 0 because of the parse miss described above. The same seven scenarios ran. `bytes/iter` moved, and unlike timings it is comparable from one run to the next. `spellPoll` went from 1576.4 to 4992.2 (previous run's [`perf.json`](../20261104-042110/perf.json); this run's [`perf.txt`](perf.txt)), `castStart` from 208.0 to 208.3 and `spellState` stayed at 1.5. The `spellPoll` rise lines up with `c6f6529` loading the Forever world and the rank resolver into the harness. Whether that is a real per-poll allocation increase on Retail or a harness-shape change is not settled by this run. It is listed under Actions. Timings are for orientation only.
- **complexity:** total NLOC 34997 → 41101 and functions 4821 → 5698, which is growth. Avg NLOC went 6.8 → 6.7, avg CCN stayed at 2.1, avg tokens went 55.3 → 55.8, and max CCN stayed at 15. The code grew without getting denser. Warnings stayed at 0. The 1000–1500 band went from 2 files to 7.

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
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1055 | Accepted — 475 NLOC in 60 functions; the rest is comments and blanks, one cohesive per-unit grid manager already peeled twice (carried forward) |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1090 | Accepted, newly crossed: 980 → 1090; 446 NLOC in 42 functions (max CCN 14), already the render half peeled off `modules/IconGrid.lua` |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1002 | Accepted, newly crossed: 969 → 1002; 386 NLOC in 55 functions (max CCN 12), one settings page's composer |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1001 | Accepted, newly crossed: 704 → 1001; case count, not tangle: 796 NLOC in 104 functions, max CCN 4 |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1093 | Accepted — case count, not tangle: 648 NLOC of individual schema cases (carried forward) |

Per-file NLOC, function counts and max CCN come from this bundle's [`complexity.txt`](complexity.txt) rows. The before-line counts are `git show d88fbe5:<file> | wc -l`. No entry has been Accepted across three consecutive release runs. At the release runs `20260910-234511` and `20260927-030444`, `modules/IconGrid.lua` was *Already tracked* (A-2, then #25). At `20261009-191808` neither carried-forward file was in the band.

## Actions

1. **KC-AT-1 (new here):** make the perf scenario count readable again. Either `tests/perf.lua` prints a five-column table (drop `book/iter` from the console table and keep it in `perf.json`), or LibKa0s's runner reads the field count from the header line. Until one lands, every bundle records `scenarios: 0`. The kit is not patched here. This is filed in the 2026-12-09 polish run's side findings.
2. **`spellPoll` bytes/iter, 1576.4 → 4992.2 (new here):** check whether this is the KCD-5 harness change (the Forever world and rank resolver loaded into `tests/perf.lua`) or a real Retail allocation increase. Run `tests/perf.lua` at `c6f6529^` and at `c6f6529` to separate the two. This belongs to the same side-finding row.
3. **Before the next tag:** `core/KickCD.lua` (1107) is the band entry closest to having a real seam. Plan its peel before it grows further, as its disposition says.
4. **At the next version bump, the preview-mode re-look:** this is not a release run, so the release-only `## Preview and simulation data` section is omitted (automated-tests-§5). The re-look in preview-mode, *Kept current at every release*, is still owed at the bump. Its scope already has **43 commits** since `1.5.0-release` that touch the simulator and its suites (`core/SimSetup.lua`, `modules/Sim*.lua`, `tests/sim_support.lua`, `tests/test_sim_*.lua`), and a frozen `docs/test-sim/2026-12-09/` bundle exists to read from. That points toward a **Refreshed** or **Deferred** answer rather than **Current**. `/dev-copilot:bump-version` asks the question. This run does not answer it.
