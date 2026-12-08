Delta: LibKa0s v1.124.1 -> v1.129.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools`, tag object `a47890cf`, commit `1e8cca11`, pushed (`git -C ../LibKa0s ls-remote --tags origin v1.129.0` answers it). This is item RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6). It runs Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive: the run's spec (`01_SPEC.md` §6) pre-decides the mandated adoptions, the run lead's standing rules decide the rest, and a decline is a row in the run's `DECLINES.md`, never a GitHub issue (owner ruling, LibKa0s `docs/adoption-prompt.md` step 12).

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-02-v1.124.1`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`. The re-vendor commit `5f026c5` rolled the line to v1.124.1 from v1.124.0 (the spec's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md`). Result: ok, so there is no base correction. Only this addon was checked; the other roster rows are their own M6 executors'.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `5f026c5`, whose CLAUDE.md names v1.124.1. The two agree.
- `diff -rq --strip-trailing-cr <v1.124.1 extract>/LibKa0s libs/LibKa0s` lists only the undeclared icons and `media/sounds/callout`, which the declaration prunes; `diff -rq <v1.124.1 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` gives 69 commits. `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0` gives 317 files changed, 247085 insertions(+), 2118 deletions(-). Limited to the payloads (`-- LibKa0s testkit`): 56 files changed, 3727 insertions(+), 610 deletions(-). Library tags in the range this addon never vendored (v1.125.0 to v1.128.0) are covered by the range.

## 3b/3c Per-file minors that moved (old = this addon, new = v1.129.0)
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`. 3b: the constants in `libs/LibKa0s/*.lua` agree with the v1.124.1 claim. Nothing is behind, so there is no cross-major skew.

| File | Old | New |
|---|---|---|
| Core.lua | Core 20 | 21 |
| CorePixel.lua | PIXEL_MINOR 2 | 3 |
| TooltipBlock.lua | TooltipBlock 1 | 2 |
| Lifecycle.lua | Lifecycle 3 | 4 |
| Bus.lua | Bus 2 | 3 |
| Schema.lua | Schema 3 | 4 |
| ForeverDB.lua | ForeverDB 4 | 6 |
| Recipes.lua | (new) | Recipes 2 |
| RecipesForever.lua | (new) | DATA_MINOR 1 |
| GatherNodes.lua | (new) | GATHER_MINOR 1 |
| Verdict.lua | Verdict 3 | 4 |
| VerdictSettings.lua | SETTINGS_MINOR 2 | 3 |
| Toast.lua | Toast 4 | 5 |
| Feed.lua | Feed 4 | 5 |
| FeedModel.lua | MODEL_MINOR 6 | 8 |
| FeedRow.lua | ROW_MINOR 5 | 8 |
| FeedRowFit.lua | FIT_MINOR 2 | 3 |
| FeedPreview.lua | PREVIEW_MINOR 2 | 3 |
| CalloutSettings.lua | SETTINGS_MINOR 6 | 7 |
| Charts.lua | Charts 3 | 4 |
| Skin.lua | Skin 18 | 19 |
| SkinAce.lua | ACE_MINOR 9 | 10 |
| Widgets.lua | Widgets 31 | 32 |
| WidgetsDragHandle.lua | DRAG_MINOR 18 | 19 |
| WidgetsCopyWindow.lua | COPY_MINOR 7 | 8 |
| WidgetsHeader.lua | HEADER_MINOR 3 | 4 |
| WidgetsDragPlace.lua | PLACE_MINOR 2 | 3 |
| Export.lua | (new) | Export 1 |
| ExportWindow.lua | (new) | WINDOW_MINOR 1 |
| DebugLog.lua | DebugLog 23 | 24 |
| DebugLogDiagnostics.lua | DIAG_MINOR 15 | 17 |
| DebugLogGates.lua | GATES_MINOR 1 | 2 |
| Slash.lua | Slash 23 | 24 |
| Launcher.lua | Launcher 11 | 12 |
| Options.lua | Options 39 | 40 |
| OptionsWidgets.lua | WIDGETS_MINOR 46 | 47 |
| OptionsAppearance.lua | APPEARANCE_MINOR 7 | 8 |
| OptionsSkinPickerQueue.lua | QUEUE_MINOR 1 | 2 |
| OptionsMedia.lua | MEDIA_MINOR 4 | 5 |
| OptionsIconChooser.lua | CHOOSER_MINOR 1 | 2 |
| IconBrowser.lua | BROWSER_MINOR 3 | 4 |
| IconBrowserLease.lua | (new) | LEASE_MINOR 1 |
| Perf.lua | Perf 16 | 17 |
| Sim.lua | Sim 6 | 7 |
| SimPanel.lua | SIM_PANEL_MINOR 11 | 12 |
| SimPanelRender.lua | RENDER_MINOR 4 | 5 |

Six files are new in the range (Recipes, RecipesForever, GatherNodes, Export, ExportWindow, IconBrowserLease). No file was removed upstream. No `NEEDS_*` floor rises (the tag's CHANGELOG blocks v1.125.0 to v1.129.0).

## 3d Diffs
Before the copy, the content diff is the files above, the six new ones as `Only in <extract>` lines, and the undeclared icons plus `media/sounds/callout`. There is no `Only in libs/LibKa0s` line, so no file is deleted against the diff. After the copy, both content diffs must be empty, before the prune. After the prune, the only difference allowed is the undeclared icons and `media/sounds/callout` (no `LibKa0s sounds:` line).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`: Bus 1, Compat 2, Core 1, DebugLog 1, Env 1, Glow 1, Launcher 1, Lifecycle 1, Media 1, Options 1, Perf 1, Pool 1, Schema 1, Sim 3, Skin 4, Slash 1, Widgets 4. Of the moved majors, KickCD looks up Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options, Perf and Sim. It looks up none of TooltipBlock, ForeverDB, Recipes, Verdict, Toast, Feed, Callout, Charts, Export or IconBrowser. (The v1.124.1 bundle's 3e counted Widgets 38, Feed 5 and Callout 3: its `grep -v '/libs/'` let the vendored copy's own `libs/...` paths through. With `--exclude-dir` the host's own lookups are the ones above, and Feed and Callout have none.)

## 3f Kit revision
`grep -n 'Kit.VERSION'` gives 72 in the tag's `testkit/framework.lua` and 68 in `tests/_kit/framework.lua`. The kit moves 68 -> 72 (69: the ForeverDB fixture ore; 70: `mock_recipes.lua`; 71: `afterSuite`; 72: the lint receivers, `flush_notes.lua`, a cheaper `M.__fire`, `M.__hooks` / `M.__fireHooks`). No new kit suite is added, so `tests/run.lua`'s suite inventory needs no new row. Both payloads are copied whole, so the pairing rule holds by construction.

## 3g Contract delta
Read: the tag's CHANGELOG blocks v1.125.0 to v1.129.0 (each block's *What a consumer owes* line) and the new API documents for the consumed majors that moved. For each, what changed under a surface KickCD already uses:

- **Core 21 / CorePixel 3:** `Core.PixelStop` / `Core.RefreshPixels` are new and opt-in; with no stop the pixel walk is byte-for-byte the old one. Core 21's private `positive` (behind `MakeResizable`'s size read) asks `issecretvalue` first. Nothing a host supplies is called at a new point.
- **Lifecycle 4, Bus 3, Schema 4, Skin 19 / SkinAce 10, Launcher 12, Perf 17, DebugLog 24 / DebugLogDiagnostics 17, Slash 24, Options 40, WidgetsDragHandle 19, WidgetsCopyWindow 8:** LKA-7 renamed each unread colon receiver to `_`; colon calls land as before. No member, argument, return, string or floor moved.
- **Widgets 32 / WidgetsDragPlace 3:** `place.width` and `Footer` `pixelStopAt` are opt-in; without `width`, plain placement is unchanged. `dhNumber` asks `issecretvalue` first. KickCD's drag strips (`modules/Castbar_Handle.lua`, `modules/IconGrid_Handle.lua`) pass no `place.width` and read plain geometry.
- **WidgetsHeader 4:** `btn:SetTint` / `GetTint` added; a mark with no tint rests as before.
- **Options 40 / OptionsWidgets 47 / OptionsAppearance 8 / OptionsMedia 5 / OptionsSkinPickerQueue 2 / OptionsIconChooser 2:** `TextRow` `gapBelow`, `Section` `gapAbove`, function tooltips, `CreateMediaPicker` and `SkinNoticeArm` are new and opt-in. OptionsAppearance 8 adds one `ROW_VSPACER` under the library-built Skin tab's note (owner-visible, 8 px, reaches on the copy; class A). `O.SkinNotice` is unchanged.
- **DebugLogGates 2:** `unchangedSuffix` is opt-in; without it `DebugChanged` writes as before.
- **Slash 24:** the descriptor's `isPerfHeld` is opt-in; with it absent the dispatcher refuses nothing new.
- **Sim 7 / SimPanel 12 / SimPanelRender 5:** the descriptor's `panel.onShown` and `panel.close` are new; `panel.close` defaults to true, and then the renderer behaves as before (close mark drawn, frame put on `UISpecialFrames` once). KickCD's descriptor (`modules/Sim.lua`, `PANEL`) passes only keys Sim 6 already accepted (`title`, `stepLabel`, `stepTip`, `startTip`, `stopTip`, `anchorTo`, `check`), so Sim 7's `New` accepts it. Its composed pin (`Host.PinPanel` / `Host.UnpinPanel`, reaching the frame by `<name>SimPanel`) still finds the frame's `closeButton` and its `UISpecialFrames` entry, because with `close` absent the renderer still makes both.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds one comment, `settings/Panel.lua` (a `keep:` note on `lib.__AttachCompose`'s row-declaration read), against OptionsCompose, which did not move in this range.

**Blockers:** none.

## 3h Unrecorded vendored tags
The spec's listing (vendored tags since the store's horizon `2026-08-25`, minus the tags the bundles record) prints nothing. No span bundle.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` It is the next non-blank line under the provenance line and stays unchanged: the tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* adds no name a KickCD surface draws (`search` is the icon browser's, which KickCD does not build). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua`, WhatGroup's); the owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank. The tag's `tools/prune-icons.lua` prunes to the line. The shipped sets stay Open Iconic and Phosphor, so the README credits need no edit.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua` reads `Media.ICONS` as a name set (no file opened per name), and `tests/test_options_panel.lua` opens `media/icons/info.tga`, a declared name. Neither assumes the whole folder. No blocker.

## Test and doc pins
- `grep -rnE 'KIT_VERSION|Kit.VERSION|MODULES|_MINOR|1\.124' tests --include='*.lua'` (kit excluded): no suite pins a moved minor or the kit revision. `tests/test_options_panel.lua` pins the Options file count (24); v1.129.0 adds no `Options*.lua` file, so it holds. The harness derives the library load list from `libs/LibKa0s/LibKa0s.xml` (`tests/run.lua`, `Loader.xmlFiles`), so the six new files need no hand-typed entry.
- Doc lines that state the bundled version as current: `CLAUDE.md:44` (the provenance line), `docs/testing.md:17` (the kit's revision and source tag) and `DEPENDENCIES.md:55` (kit revision 68 as the revision carrying `test_toc_paths`, a history fact that stays). The provenance line and `docs/testing.md:17` roll.

## Step 4, recorded after the copy
- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`. Both content diffs (`diff -r --strip-trailing-cr`) and both byte diffs were empty against the whole copy, before the prune. No file was deleted against an `Only in libs/LibKa0s` line (there was none).
- Provenance: `CLAUDE.md:44` rolled to v1.129.0; the `LibKa0s icons:` line under it is unchanged.
- `lua <extract>/tools/prune-icons.lua .`: the 14 declared icons kept (17 files with the two license notes and the `phosphor/` mark), every other icon removed, and `media/sounds/callout` removed (362 files, no `LibKa0s sounds:` line). A second run prints `kept 17 file(s), removed 0`. After it the only difference from the extract is the undeclared icons and `media/sounds/callout`.
- Surface parity, found by the gate after the copy (the kit's `assertSurfaceParity` reads the live manifest): three degradation stubs owed a new member. `settings/Slash.lua`'s Slash stub gains `PerfHeldLine` (Slash minor 24), answering the new enUS key `Not available during a performance capture.` rather than a second verbatim library copy (slash-commands-§1 allows one, `DISABLED_LINE_FORMAT`); `tests/test_slash_degraded.lua` pins the answer to `lib.PERF_HELD_LINE` with `Kit.assertLibraryConstant`. `settings/OptionsSetup.lua`'s Options stub gains `SkinNoticeArm` (OptionsSkinPickerQueue minor 2), a handle whose `Ask` answers `nil, "unavailable"` with nothing armed. `core/SkinSetup.lua`'s degraded Skin facade gains `Escape` (Skin minor 19), the token's escape from the host copy, else the text alone.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 183 files. `ka0s-bounded lua tests/run.lua` 1973 passed, 0 failed, 1 skipped, 1974 total. `KA0S_KIT_CLIENT=forever` 1963 passed, 0 failed, 11 skipped, 1974 total. Seed tests OK. The count moved by the one new pin case, so `docs/test-cases.md` is regenerated and the README badge reads 1973/1973.
- Doc pins rolled: `docs/testing.md:17` (kit revision 72, from v1.129.0).
