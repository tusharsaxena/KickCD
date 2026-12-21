Delta: LibKa0s v1.135.0 -> v1.137.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools`, commit `3a37d229`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing; v1.136.0 is on origin): it was cut on LibKa0s's `feat/2026-12-19-perf-loads-windows` and is pushed only at that run's finalize. The run is item PL-RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`M4_REVENDOR_STEP.md`), on KickCD's `feat/2026-12-19-perf-loads-windows`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-16-v1.135.0`, line 1 `Delta: LibKa0s v1.134.0 -> v1.135.0`; the provenance line before its re-vendor commit `89f1e6c` named v1.134.0. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).` before the copy.
- Last payload commit `git log -1 -- libs/LibKa0s tests/_kit`: `89f1e6c` (R8B-RV1), whose line names v1.135.0. The two agree. `diff -rq` of the v1.135.0 extract against both payloads is empty apart from the undeclared icons and sounds the prune removed. Base v1.135.0.
- v1.136.0 lies inside the range and was never vendored here; the range covers it.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`: 41 commits (v1.136.0, the NPC Search round: ForeverDB creature lookups, ItemVendors, QuestsSourcingItem, the Pawn retry bound; v1.137.0, the perf/loads round: LibKa0s#146-#150, #152 and the M2b round X1-X13). `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit`: 33 files, 5520 insertions(+), 417 deletions(-).

## 3b/3c Per-file minors

Every file in the tag's `LibKa0s.xml`, listed where old and new differ:

| File | old | new |
|---|---|---|
| `Stepper.lua` | (new) | `MINOR = 1` (new major `LibKa0s-Stepper-1.0`) |
| `ForeverDB.lua` | `MINOR = 6` | `MINOR = 8` |
| `ForeverDBCreatures.lua` | (new) | `CREATURES_MINOR = 2` |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR = 1` |
| `VerdictScore.lua` | `SCORE_MINOR = 1` | `SCORE_MINOR = 3` |
| `VerdictGear.lua` | `GEAR_MINOR = 2` | `GEAR_MINOR = 4` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 3` | `PREVIEW_MINOR = 4` |
| `Skin.lua` | `MINOR = 19` | `MINOR = 20` |
| `Widgets.lua` | `MINOR = 33` | `MINOR = 34` |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR = 1` |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR = 1` |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR = 1` |
| `DebugLog.lua` | `MINOR = 25` | `MINOR = 26` |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 17` | `DIAG_MINOR = 18` |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR = 1` |
| `Options.lua` | `MINOR = 41` | `MINOR = 42` |
| `OptionsTabbed.lua` | `TABBED_MINOR = 3` | `TABBED_MINOR = 4` |
| `OptionsScroll.lua` | `SCROLL_MINOR = 13` | `SCROLL_MINOR = 14` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 14` | `PICKER_MINOR = 15` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 3` | `QUEUE_MINOR = 4` |
| `OptionsMedia.lua` | `MEDIA_MINOR = 5` | `MEDIA_MINOR = 6` |
| `IconBrowserSources.lua` | `MINOR = 1` | `MINOR = 2` |
| `IconBrowser.lua` | `BROWSER_MINOR = 5` | `BROWSER_MINOR = 6` |

No file removed. The vendored minors before the copy match the v1.135.0 extract file for file (no skew).

## 3d Diffs
Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` (less undeclared media): the 23 files above plus `LibKa0s.xml`. `diff -rq <extract>/testkit tests/_kit`: the eight kit files of the stat (`README.md`, `foreverdb_loads.lua`, `framework.lua`, `inventory.lua`, `mock_foreverdb.lua`, `perf_budget.lua`, `run-automated-tests.sh`, `skin_switch.lua`, `test_foreverdb_loads.lua`). No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, less `libs/` and `tests/`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Widgets. Moved and consumed: DebugLog, Options, Skin, Widgets. Moved and not consumed: ForeverDB, Verdict, Feed, IconBrowser; new and not consumed: Stepper.

## 3f Kit revision
`Kit.VERSION` 76 -> 78. Both payloads move together in one commit. `grep -rnE 'MODULES\.|KIT_VERSION' tests --include='*.lua' | grep -v /_kit/` pins nothing.

## 3g Contract delta
Read for the consumed majors only, against the tag's `CHANGELOG.md` *What a consumer owes* lines (v1.136.0, v1.137.0):
- **Widgets 34 / WidgetsSearchBox 1**: `W.SearchBox` debounces `onChange` by default (0.15 s). `grep -rnE 'SearchBox' core modules settings locales defaults tests` (less `_kit`): no hit. KickCD builds no search box. Not a blocker.
- **Skin 20**: `Skin:Repaint` paints only shown frames, a hidden one on its next `OnShow`. KickCD calls no `Repaint`/`PaintPending`; a suite that reads a hidden frame's paint after a skin change would show at the gate.
- **DebugLog 26 / DebugLogDiagnostics 18**: a degraded console stub gains `CancelReport`. KickCD's `tests/test_surface_parity.lua:111` checks the DebugLog stub by name against the live major, so the gate will say whether `core/DebugLogSetup.lua`'s stub needs it.
- **Options 42 / OptionsTabbed 4**: a degraded Options stub checked with `Kit.assertSurfaceParity` adds `ViewSwitch` and `ForgetTabs`; `tests/test_surface_parity.lua:180` checks `NS.Settings.Helpers` by name, so the gate decides.
- **OptionsScroll 14 / OptionsMedia 6 / OptionsSkinPicker 15**: nothing in code without opt-in (`fontPreload`, `skinPickerWarm`).
- **Kit 78**: `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` joins `tests/run.lua` (the suite inventory goes red without it).
- `__Attach*` sites: `settings/Panel.lua:181` (a comment on `lib.__AttachCompose`'s `LSMValues` read, unchanged since Compose minor 3). No host-supplied member's call site moved.

## 3h Unrecorded vendored tags
None: v1.135.0 has its bundle (`2026-12-16-v1.135.0`).

## 3i Icon declaration
Unchanged (16 names, `CLAUDE.md:45`), the next line under the provenance line. No `LibKa0s sounds:` line; the prune removes the tag's sound files as before.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: `tests/test_mediasetup.lua:109` reads the catalog's names (not files), `tests/test_options_panel.lua:643-650` opens the declared `info.tga`. Unchanged since v1.135.0. No blocker.

## After the copy (recorded with Step 4's commit)
- Both content diffs empty against the whole copy before the prune (`diff -r --strip-trailing-cr`). The prune (`lua <extract>/tools/prune-icons.lua .`) kept the same 16 icon files and removed the 362 sound files (no `LibKa0s sounds:` line); `git status` shows no icon change.
- **Blockers found by the gate**, fixed in the same commit, only as far as green needs:
  1. `tests/test_surface_parity.lua` "the DebugLog stub carries the whole live surface": six members new on the live console (`CancelReport`, DebugLogDiagnostics 18; `OpenTimer`, `TimingNote`, `TimingSection`, `Timings`, `WatchLongFrames`, DebugLogTiming 1). Added to `core/DebugLogSetup.lua`'s library-absent stub as inert answers (`CancelReport` 0, a timer whose `Done` answers nil, an empty list, the section unchanged).
  2. "the Options stub carries every member the host calls": `ViewSwitch`, `ForgetTabs` (OptionsTabbed 4). Added to `settings/OptionsSetup.lua`'s inert no-op list.
  3. `tests/test_disabled.lua`, eight cases (DISABLED set empty, settings change, probe x2, combat reload, LATCH x3): the survivor `frame|PLAYER_ENTERING_WORLD|nil` is LibKa0s-ForeverDB-1.0's load scheduler frame (`ForeverDBLoad.lua`, `__loadFrame`), made at file load for every host. `tests/wow_mock.lua`'s `__registrationSet` already left out the Skin major's shared EUI retry frame for the same reason; it now leaves out the ForeverDB `__loadFrame` and the Stepper `__idleFrame` (made on the first `WhenIdle` job) too. Addon code is unchanged.
  4. `tests/run.lua` lists the kit's new `test_foreverdb_loads` suite (kit 78's inventory duty).
