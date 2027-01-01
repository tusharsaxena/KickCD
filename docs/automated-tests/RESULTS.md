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
| [`20270101-112736`](20270101-112736/) | `34770e4` | clean | 2.2.0 → 2.3.0 | 0/0 | 193 | 2223/1/2224 | pass (budgets 58/58) | 47247 | 6522 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20270101-030342`](20270101-030342/) | `e38baea` | clean | 2.2.0 → 2.3.0 | 0/0 | 193 | 2223/1/2224 | pass (budgets 58/58) | 47247 | 6522 | 6.8 | 2.1 | 15 | 0 | **green** |
| [`20261226-113815`](20261226-113815/) | `2faa8d5` | clean | 2.1.0 → 2.2.0 | 0/0 | 193 | 2185/1/2186 | pass (budgets 57/57) | 46251 | 6426 | 6.7 | 2.1 | 15 | 0 | **green** |
| [`20261226-111832`](20261226-111832/) | `bd7aa56` | clean | 2.1.0 → 2.2.0 | 0/0 | 193 | 2184/1/2186 | fail (budgets 56/57) | 46251 | 6426 | 6.7 | 2.1 | 15 | 0 | **red** |
| [`20261226-111400`](20261226-111400/) | `eb10cc1` | clean | 2.1.0 → 2.2.0 | 0/0 | 193 | 2185/1/2186 | fail (budgets 56/57) | 46251 | 6426 | 6.7 | 2.1 | 15 | 0 | **amber** |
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

**2224 cases** — 2223 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-112736/test-cases.md`](20270101-112736/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 2224 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 193 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `_dev/`, `tests/_kit/`, `docs/reviews/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**7 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-112736/perf.json`](20270101-112736/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `book/iter` | `bytes/iter` |
|---|---|---|---|---|---|
| `spellPoll` | 2000 | 0.02656 | 18.0 | 6.0 | 4992.2 |
| `spellState` | 2000 | 0.00073 | 0.0 | 0.0 | 1.5 |
| `iconApply` | 2000 | 0.00024 | 0.0 | 0.0 | 0.0 |
| `probeOverheadOff` | 2000 | 0.00025 | 0.0 | 0.0 | 0.0 |
| `probeOverheadOn` | 2000 | 0.00045 | 0.0 | 0.0 | 0.1 |
| `castStart` | 2000 | 0.01907 | 0.0 | 0.0 | 208.3 |
| `cdText` | 2000 | 0.00328 | 2.0 | 0.0 | 800.0 |

**Frame budgets: 58 of 58 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `debugConsoleFirstOpen` | open | ok | `ms=0.763/100 bytes=150817/153900 api=95/97 frames=16/17 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.032/32 bytes=1156/1200 api=4/4 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.547/100 bytes=164630/168300 api=112/115 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.054/32 bytes=7972/8000 api=4/4 frames=0/0 widgets=0/0` |
| `simPanelFirstOpen` | open | ok | `ms=1.942/100 bytes=603876/614200 api=275/275 frames=45/46 widgets=0/0` |
| `simPanelReopen` | frame | ok | `ms=0.237/32 bytes=31263/31500 api=5/6 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=1.530/100 bytes=359354/365900 api=364/368 frames=19/20 widgets=5/6` |
| `skinPickerReopen` | frame | ok | `ms=0.855/32 bytes=118741/121300 api=275/280 frames=0/0 widgets=5/6` |
| `aboutPageFirstOpen` | open | ok | `ms=0.459/100 bytes=285660/294700 api=2/4 frames=0/0 widgets=29/30` |
| `generalPageFirstOpen` | open | ok | `ms=0.473/100 bytes=327438/352400 api=8/9 frames=6/7 widgets=22/23` |
| `generalTabAdvanced` | transition | ok | `ms=0.346/32 bytes=149436/152500 api=1/2 frames=0/0 widgets=12/13` |
| `generalTabWindow` | transition | ok | `ms=0.323/32 bytes=113466/124600 api=9/10 frames=0/0 widgets=8/8` |
| `generalTabAppearance` | transition | ok | `ms=1.216/32 bytes=567870/576000 api=1/2 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=0.727/32 bytes=228011/237800 api=1/2 frames=0/0 widgets=20/21` |
| `unitsPageFirstOpen` | open | ok | `ms=0.578/100 bytes=248412/517800 api=13/13 frames=11/11 widgets=7/38` |
| `unitsPageReshow` | repaint | ok | `ms=0.137/32 bytes=704/800 api=1/2 frames=0/0 widgets=0/0` |
| `unitsIconsTabSizeandlayout` | transition | ok | `ms=1.077/32 bytes=501300/510800 api=1/2 frames=0/0 widgets=35/36` |
| `unitsIconsTabAppearance` | transition | ok | `ms=1.096/32 bytes=418471/511800 api=5/6 frames=0/0 widgets=38/39` |
| `unitsIconsTabAnnotations` | transition | ok | `ms=2.158/32 bytes=799008/811600 api=9/10 frames=0/0 widgets=73/74` |
| `unitsIconsTabReadyglow` | transition | ok | `ms=1.801/32 bytes=870471/887000 api=1/2 frames=0/0 widgets=61/63` |
| `unitsIconsTabVisibility` | transition | ok | `ms=0.393/32 bytes=105991/275300 api=1/2 frames=0/0 widgets=5/6` |
| `unitsCastbarTabSizeandposition` | transition | ok | `ms=1.347/32 bytes=410584/416500 api=1/2 frames=0/0 widgets=37/38` |
| `unitsCastbarTabText` | transition | ok | `ms=1.574/32 bytes=551699/570900 api=5/6 frames=0/0 widgets=52/53` |
| `unitsCastbarTabInterruptible` | transition | ok | `ms=1.358/32 bytes=567484/657300 api=7/8 frames=0/0 widgets=54/56` |
| `unitsCastbarTabNoninterruptible` | transition | ok | `ms=1.397/32 bytes=608448/656000 api=7/8 frames=0/0 widgets=54/56` |
| `unitsCastbarTabGeneral` | transition | ok | `ms=0.857/32 bytes=181622/518800 api=1/2 frames=0/0 widgets=13/13` |
| `unitsLabelTabPlacement` | transition | ok | `ms=1.456/32 bytes=749070/762500 api=1/2 frames=0/0 widgets=26/27` |
| `unitsLabelTabFont` | transition | ok | `ms=1.455/32 bytes=244393/579500 api=5/6 frames=0/0 widgets=21/22` |
| `unitsLabelTabGeneral` | transition | ok | `ms=1.384/32 bytes=424844/433400 api=1/2 frames=0/0 widgets=6/7` |
| `unitsRailCastbar` | transition | ok | `ms=1.627/32 bytes=182342/508100 api=2/3 frames=0/0 widgets=13/13` |
| `unitsRailLabel` | transition | ok | `ms=0.638/32 bytes=98404/98800 api=2/3 frames=0/0 widgets=6/7` |
| `unitsRailIcons` | transition | ok | `ms=0.683/32 bytes=107623/387800 api=2/3 frames=0/0 widgets=5/36` |
| `unitsBandSwitch` | transition | ok | `ms=1.016/32 bytes=132720/164400 api=1/2 frames=0/0 widgets=8/13` |
| `spellsFirstOpen` | open | ok | `ms=4.818/100 bytes=1074456/1079100 api=135/138 rows=6/7 frames=23/24 widgets=66/67` |
| `spellsReshow` | repaint | ok | `ms=0.084/32 bytes=704/800 api=1/2 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsDirtyShow` | transition | ok | `ms=2.553/32 bytes=649724/897900 api=42/49 rows=6/7 frames=0/0 widgets=64/65` |
| `spellsEditToggle` | transition | ok | `ms=2.396/32 bytes=100078/102400 api=591/603 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsGameEvent` | frame | ok | `ms=2.626/32 bytes=90029/90400 api=541/552 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsListChange` | transition | ok | `ms=2.859/32 bytes=96885/99200 api=577/595 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsKindSwitch` | transition | ok | `ms=0.766/32 bytes=123885/126500 api=16/17 rows=0/0 frames=0/0 widgets=9/10` |
| `spellsReshow25` | repaint | ok | `ms=0.046/32 bytes=704/800 api=1/2 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsDirtyShow25` | transition | ok | `ms=5.346/32 bytes=2292985/3332100 api=118/146 rows=25/26 frames=0/0 widgets=235/239` |
| `spellsEditToggle25` | transition | ok | `ms=5.320/32 bytes=281798/288100 api=1853/1891 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsGameEvent25` | frame | ok | `ms=5.010/32 bytes=278230/284500 api=1858/1896 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsListChange25` | transition | ok | `ms=5.604/32 bytes=297842/304500 api=1951/2016 rows=0/0 frames=0/0 widgets=0/0` |
| `spellsKindSwitch25` | transition | ok | `ms=1.055/32 bytes=121069/123600 api=16/17 rows=0/0 frames=0/0 widgets=9/10` |
| `reportDiagnostics` | frame | ok | `ms=4.555/32 bytes=213940/217000 api=126/129 frames=1/2 lines=83/85 widgets=0/0` |
| `reportList` | frame | ok | `ms=2.735/32 bytes=259797/263100 api=0/0 frames=0/0 lines=396/396 widgets=0/0` |
| `reportProfile` | frame | ok | `ms=0.094/32 bytes=1773/1900 api=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `reportSpellsList` | frame | ok | `ms=0.326/32 bytes=9004/9200 api=21/21 frames=0/0 lines=8/9 widgets=0/0` |
| `reportDebugSpells` | frame | ok | `ms=0.334/32 bytes=9965/10000 api=21/21 frames=0/0 lines=8/9 widgets=0/0` |
| `unlockStart` | transition | ok | `ms=1.268/32 bytes=33553/34500 api=250/255 frames=0/0 widgets=0/0` |
| `simStartPull` | transition | ok | `ms=3.407/32 bytes=267871/273100 api=838/853 frames=2/3 widgets=0/0` |
| `simStartBoss` | transition | ok | `ms=4.536/32 bytes=284314/287100 api=846/861 frames=2/3 widgets=0/0` |
| `simStartMiss` | transition | ok | `ms=3.919/32 bytes=225712/227900 api=810/825 frames=0/0 widgets=0/0` |
| `simStartLeave` | transition | ok | `ms=2.965/32 bytes=201578/203300 api=786/800 frames=0/0 widgets=0/0` |
| `simStartItem` | transition | ok | `ms=3.592/32 bytes=213591/215400 api=801/815 frames=0/0 widgets=0/0` |
| `simStartFriend` | transition | ok | `ms=3.505/32 bytes=219604/224600 api=804/821 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-112736`](20270101-112736/) — **this run's measurement, not its diff.** Max CCN **15** across 6522
functions, **0** of them warned on; 10 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `core/KickCD.lua` | 1140 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the `/kcd spells` handlers (`tokenize` to `runSpells`) into their own `core/` file. Why it is long: it grew 994 → 1107 since `d88fbe5`; 488 NLOC in 93 functions (max CCN 15), the rest comments and blanks. Watch: peel a seam before the next sizable addition, not after |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1191 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the *Simulator* block into its own locale file. Why it is long: it grew 886 → 1012; a flat locale table (556 `L[...]` keys, no control flow), growth is string count, not tangle |
| 1000–1500 (on notice) | `modules/Castbar.lua` | 1071 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.1.0, 2.2.0 and 2.3.0; no split owed for this release). Split seam: the *Module lifecycle* section (`Castbar:EnableUnit` to `Castbar:OnDisable`) into its own file. Why it is long: it grew 980 → 1003 with the fade (FF-2); 496 NLOC in 44 functions (avg CCN 5.0, max 12), one per-unit cast bar manager, the rest comments and blanks. Watch: peel a seam before the next sizable addition |
| 1000–1500 (on notice) | `modules/IconGrid.lua` | 1145 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the *Message / event handlers* section into its own file, as `modules/Castbar_Events.lua` did for the cast bar. Why it is long: 475 NLOC in 60 functions; the rest is comments and blanks, one cohesive per-unit grid manager already peeled twice |
| 1000–1500 (on notice) | `modules/IconGrid_Render.lua` | 1159 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the *Ready glow* section into its own file. Why it is long: it grew 980 → 1090; 446 NLOC in 42 functions (max CCN 14), already the render half peeled off `modules/IconGrid.lua` |
| 1000–1500 (on notice) | `settings/Spells.lua` | 1289 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the add path (`notify` to `addFromBox`) into its own file. First of the seven to split, when it is next worked on. Why it is long: it grew 969 → 1002; 386 NLOC in 55 functions (max CCN 12), one settings page's composer |
| 1000–1500 (on notice) | `tests/perf.lua` | 1081 | Accepted, ruled at the 2.2.0 release run: two per-client ceiling tables (58 checks each) and their dated re-baseline record, most of it comments; the scenario drivers are flat. Split the record into `tests/perf_record.md` if it grows toward the cap. Carried forward at the 2.3.0 release run (second release run: 2.2.0, 2.3.0) |
| 1000–1500 (on notice) | `tests/test_castbar_frame.lua` | 1045 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the drag strip cases into their own suite. Why it is long: it grew 704 → 1001; case count, not tangle: 796 NLOC in 104 functions, max CCN 4 |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1167 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.0.0, 2.1.0 and 2.2.0; no split owed for this release). Split seam: the tab and strip structure cases into their own suite. Why it is long: case count, not tangle: 648 NLOC of individual schema cases |
| 1000–1500 (on notice) | `tests/test_settings_spells_editor.lua` | 1050 | Tracked as `KICKCD-F-03`, owner add1kted2ka0s (accepted at 2.1.0, 2.2.0 and 2.3.0; no split owed for this release). Split seam: the spell rows and the item rows into separate suites. Why it is long: it grew 982 → 1018 with the item rows (KC-5, TS-7); case count, not tangle: 729 NLOC in 102 functions, max CCN 7 |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

