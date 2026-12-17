# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-224055`](20261217-224055/) | `1d2cdf2` | clean | 2.0.0 → 2.1.0 | 0/0 | 190 | 2069/1/2070 | pass | 43289 | 6017 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261210-233344`](20261210-233344/) | `5244d70` | clean | 1.5.0 → 2.0.0 | 0/0 | 184 | 1997/1/1998 | pass | 41113 | 5699 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261210-021712`](20261210-021712/) | `8d16829` | clean | 1.5.0 | 0/0 | 184 | 1996/1/1997 | pass | 41101 | 5698 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261209-191814`](20261209-191814/) | `dbb8b62` | clean | 1.5.0 | 0/0 | 184 | 1996/1/1997 | pass | 41101 | 5698 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261104-042110`](20261104-042110/) | `d88fbe5` | clean | 1.5.0 | 0/0 | 158 | 1669/1/1670 | pass | 34997 | 4821 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261103-024220`](20261103-024220/) | `691a52f` | clean | 1.5.0 | 0/0 | 157 | 1643/1/1644 | pass | 34451 | 4739 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261102-023505`](20261102-023505/) | `ae802c1` | clean | 1.5.0 | 0/0 | 156 | 1638/1/1639 | pass | 34270 | 4715 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261101-201900`](20261101-201900/) | `b65518e` | clean | 1.5.0 | 0/0 | 156 | 1638/1/1639 | pass | 34262 | 4714 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261101-144405`](20261101-144405/) | `90bebcc` | clean | 1.5.0 | 0/0 | 155 | 1609/1/1610 | pass | 33956 | 4663 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261101-025914`](20261101-025914/) | `e15d81b` | clean | 1.5.0 | 0/0 | 154 | 1582/1/1583 | pass | 33159 | 4572 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261101-001951`](20261101-001951/) | `3a1837b` | clean | 1.5.0 | 0/0 | 154 | 1582/1/1583 | pass | 33161 | 4574 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261031-212139`](20261031-212139/) | `9085fff` | clean | 1.5.0 | 0/0 | 153 | 1576/1/1577 | pass | 33031 | 4560 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261031-202020`](20261031-202020/) | `f97114c` | clean | 1.5.0 | 0/0 | 154 | 1577/1/1578 | pass | 33092 | 4570 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261009-191808`](20261009-191808/) | `c6470e7` | clean | 1.4.0 → 1.5.0 | 0/0 | 127 | 1319/1/1320 | pass | 26160 | 3616 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20260927-030444`](20260927-030444/) | `bcf9e51` | clean | 1.3.0 → 1.4.0 | 0/0 | 112 | 1201/0/1201 | pass | 24073 | 3089 | 6.7 | 2.0 | 15 | 0 | **green** |
| [`20260926-193108`](20260926-193108/) | `99211f0` | clean | 1.3.0 | 0/0 | 112 | 1201/0/1201 | pass | 24073 | 3089 | 6.7 | 2.0 | 15 | 0 | **green** |
| [`20260926-160251`](20260926-160251/) | `cdff980` | clean | 1.3.0 | 0/0 | 111 | 1201/0/1201 | pass | 24060 | 3089 | 6.7 | 2.0 | 15 | 0 | **green** |
| [`20260924-132214`](20260924-132214/) | `55a1f12` | clean | 1.3.0 | 0/0 | 106 | 1141/0/1141 | pass | 22684 | 2906 | 6.7 | 2.0 | 15 | 0 | **green** |
| [`20260916-184417`](20260916-184417/) | unknown | unknown | 1.3.0 | 0/0 | 97 | 973/0/973 | pass | 19884 | 2494 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20260916-094252`](20260916-094252/) | unknown | unknown | 1.3.0 | 0/0 | 95 | 936/0/936 | pass | 19345 | 2390 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 1.2.1 → 1.3.0 | 0/0 | 94 | 870/0/870 | pass | 18164 | 2288 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20260908-181321`](20260908-181321/) | unknown | unknown | 1.2.1 | 0/0 | 93 | 860/0/860 | pass | 17805 | 2268 | 6.6 | 2.1 | 15 | 0 | **green** |
| [`20260825-103417`](20260825-103417/) | unknown | unknown | 1.2.1 | 0/0 | 35 | 780/780 | pass | 15802 | 2099 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20260807-114618`](20260807-114618/) | unknown | unknown | 1.2.1 | 0/0 | 33 | 756/756 | pass | 15533 | 2059 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20260807-110522`](20260807-110522/) | unknown | unknown | 1.2.1 | 0/0 | 33 | 756/756 | pass | 15533 | 2059 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20260807-022824`](20260807-022824/) | unknown | unknown | 1.2.1 | 0/0 | 33 | 756/756 | pass | 15533 | 2059 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20260804-233245`](20260804-233245/) | unknown | unknown | 1.2.1 | 0/0 | 32 | 737/737 | skip | 15430 | 2051 | 6.5 | 2.1 | 15 | 0 | **green** |
| [`20260804-214315`](20260804-214315/) | unknown | unknown | 1.2.1 | 0/0 | 32 | 737/737 | skip | 15430 | 2051 | 6.5 | 2.1 | 0 | 0 | **green** |
| [`20260804-182144`](20260804-182144/) | unknown | unknown | 1.2.1 | 0/0 | 32 | 648/648 | skip | 14283 | 1804 | 6.8 | 2.3 | 36 | 20 | **green** |

## Test suite

**2070 cases** — 2069 passed, 0 failed, 1 skipped. The generated inventory
[`20261217-224055/test-cases.md`](20261217-224055/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1998 → 2070** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 190 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `_dev/`, `tests/_kit/`, `docs/reviews/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**7 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-224055/perf.json`](20261217-224055/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `book/iter` | `bytes/iter` |
|---|---|---|---|---|---|
| `spellPoll` | 2000 | 0.03016 | 18.0 | 6.0 | 4992.2 |
| `spellState` | 2000 | 0.00071 | 0.0 | 0.0 | 1.5 |
| `iconApply` | 2000 | 0.00023 | 0.0 | 0.0 | 0.0 |
| `probeOverheadOff` | 2000 | 0.00023 | 0.0 | 0.0 | 0.0 |
| `probeOverheadOn` | 2000 | 0.00044 | 0.0 | 0.0 | 0.1 |
| `castStart` | 2000 | 0.01904 | 0.0 | 0.0 | 208.3 |
| `cdText` | 2000 | 0.00375 | 2.0 | 0.0 | 800.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-224055`](20261217-224055/) — **this run's measurement, not its diff.** Max CCN **15** across 6017
functions, **0** of them warned on; 9 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/KickCD.lua` | 1122 | Accepted, newly crossed: 994 → 1107 since `d88fbe5`; 488 NLOC in 93 functions (max CCN 15), the rest comments and blanks. Watch: peel a seam before the next sizable addition, not after. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1067 | Accepted, newly crossed: 886 → 1012; a flat locale table (556 `L[...]` keys, no control flow), growth is string count, not tangle. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `modules/Castbar.lua` | 1003 | Accepted, newly crossed at the 2.1.0 release run: 980 → 1003 with the fade (FF-2); 451 NLOC in 39 functions (avg CCN 5.1, max 14), one per-unit cast bar manager, the rest comments and blanks. Watch: peel a seam before the next sizable addition |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1105 | Accepted — 475 NLOC in 60 functions; the rest is comments and blanks, one cohesive per-unit grid manager already peeled twice. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1094 | Accepted, newly crossed: 980 → 1090; 446 NLOC in 42 functions (max CCN 14), already the render half peeled off `modules/IconGrid.lua`. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1048 | Accepted, newly crossed: 969 → 1002; 386 NLOC in 55 functions (max CCN 12), one settings page's composer. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1001 | Accepted, newly crossed: 704 → 1001; case count, not tangle: 796 NLOC in 104 functions, max CCN 4. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1126 | Accepted — case count, not tangle: 648 NLOC of individual schema cases. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_settings_spells_editor.lua` | 1018 | Accepted, newly crossed at the 2.1.0 release run: 982 → 1018 with the item rows (KC-5, TS-7); case count, not tangle: 715 NLOC in 102 functions, max CCN 7. Split by topic (spell rows, item rows) if it grows toward the cap |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

