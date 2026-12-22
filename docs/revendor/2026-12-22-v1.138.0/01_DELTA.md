Delta: LibKa0s v1.137.0 -> v1.138.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools`, commit `7ad5fbc1`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-21-is-redesign-lk140` and is pushed only at that run's finalize. The run is item IR-RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` (M3), on KickCD's `feat/2026-12-21-is-redesign-lk140`, following `/dev-copilot:wow-revendor-libka0s` with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-20-v1.137.0`, line 1 `Delta: LibKa0s v1.135.0 -> v1.137.0`; the provenance line at `00c4300^` (the parent of its re-vendor commit, PL-RV-KickCD) named v1.135.0. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).` before the copy.
- Last payload commit `git log -1 -- libs/LibKa0s tests/_kit`: `00c4300` (PL-RV-KickCD), whose line names v1.137.0; `git log 00c4300..HEAD -- CLAUDE.md` lists nothing. The two agree. `diff -rq` of the v1.137.0 extract against both payloads is empty apart from the undeclared icons and sounds the earlier prune removed. Base v1.137.0.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`: 22 commits (LibKa0s #140-#143, #153-#162 and the 0.08 icon crop). `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit`: 42 files changed, 4992 insertions(+), 1255 deletions(-).

## 3b/3c Per-file minors

Every file in the tag's `LibKa0s.xml` and `LibKa0sForever.xml`, listed where old and new differ:

| File | old | new |
|---|---|---|
| `CoreIcon.lua` | (new) | `ICON_MINOR = 1` |
| `TooltipBlock.lua` | `MINOR = 3` | `MINOR = 4` |
| `TooltipBlockRoles.lua` | (new) | `ROLES_MINOR = 1` |
| `FeedModel.lua` | `MODEL_MINOR = 8` | `MODEL_MINOR = 9` |
| `FeedRow.lua` | `ROW_MINOR = 8` | `ROW_MINOR = 9` |
| `WaypointArrowProvider.lua` | (new) | `PROVIDER_MINOR = 1` |
| `SkinPaintExtras.lua` | `EXTRAS_MINOR = 19` | `EXTRAS_MINOR = 20` |
| `SkinPaintTitle.lua` | (new) | `TITLE_MINOR = 1` |
| `SkinPaintControls.lua` | `CONTROLS_MINOR = 21` | `CONTROLS_MINOR = 22` |
| `SkinEUI.lua` | `EUI_MINOR = 5` | `EUI_MINOR = 6` |
| `Widgets.lua` | `MINOR = 34` | `MINOR = 35` |
| `WidgetsReorder.lua` | `REORDER_MINOR = 7` | `REORDER_MINOR = 8` |
| `WidgetsAutocomplete.lua` | `AUTOCOMPLETE_MINOR = 8` | `AUTOCOMPLETE_MINOR = 9` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 7` | `HEADER_MINOR = 8` |
| `WidgetsReorderPool.lua` | (new) | `POOL_MINOR = 1` |
| `WidgetsVirtualBand.lua` | (new) | `BAND_MINOR = 1` |
| `Export.lua` | `MINOR = 1` | `MINOR = 2` |
| `ExportWindow.lua` | `WINDOW_MINOR = 2` | `WINDOW_MINOR = 3` |
| `DebugLog.lua` | `MINOR = 26` | `MINOR = 27` |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 18` | `DIAG_MINOR = 19` |
| `Options.lua` | `MINOR = 42` | `MINOR = 43` |
| `OptionsFlow.lua` | `FLOW_MINOR = 4` | `FLOW_MINOR = 5` |
| `OptionsIdSuggest.lua` | `SUGGEST_MINOR = 2` | `SUGGEST_MINOR = 3` |
| `OptionsIdList.lua` | `IDLIST_MINOR = 9` | `IDLIST_MINOR = 10` |
| `OptionsTabbed.lua` | `TABBED_MINOR = 4` | `TABBED_MINOR = 5` |
| `OptionsScroll.lua` | `SCROLL_MINOR = 14` | `SCROLL_MINOR = 15` |
| `OptionsNav.lua` | `NAV_MINOR = 7` | `NAV_MINOR = 8` |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR = 2` | `CHOOSER_MINOR = 3` |
| `IconBrowserWindow.lua` | `WINDOW_MINOR = 3` | `WINDOW_MINOR = 4` |
| `ForeverDB.lua` (Forever aggregate) | `MINOR = 8` | `MINOR = 10` |
| `ForeverDBCreatures.lua` (Forever aggregate) | `CREATURES_MINOR = 2` | `CREATURES_MINOR = 3` |
| `ForeverDBLoad.lua` (Forever aggregate) | `LOAD_MINOR = 1` | `LOAD_MINOR = 2` |
| `Recipes.lua` (Forever aggregate) | `MINOR = 2` | `MINOR = 3` |
| `RecipesForever.lua` (Forever aggregate) | `DATA_MINOR = 1` | `DATA_MINOR = 2` |

No file removed upstream. The six Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`) move from `LibKa0s.xml` to the new `LibKa0sForever.xml`. The vendored minors before the copy match the v1.137.0 extract file for file (no skew).

## 3d Diffs
Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` (less undeclared media): the files above plus `LibKa0s.xml`, `LibKa0sForever.xml` (new), `docs`-free payload otherwise unchanged. `diff -rq <extract>/testkit tests/_kit`: the kit files the tag moved (kit revision 78 -> 81). No `Only in libs/LibKa0s` line, so nothing is deleted on the diff's say-so.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults --include='*.lua'`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Stepper, Widgets. Moved and consumed: Core (CoreIcon), DebugLog, Options, Skin, Widgets. Moved and not consumed: TooltipBlock, Feed, WaypointArrow, Export, IconBrowser, ForeverDB, Recipes. KickCD reads neither Forever major (its only mentions are `tests/wow_mock.lua:173-186`, which looks the ForeverDB major up with `silent` to exclude its load frame, and a comment at `tests/run.lua:366`).

## 3f Kit revision
`Kit.VERSION` 78 -> 81 (`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`). Both payloads move together in one commit. `grep -rnE 'MODULES\.|KIT_VERSION' tests --include='*.lua' | grep -v /_kit/` pins nothing.

## 3g Contract delta
Read for the consumed majors only, against the tag's `CHANGELOG.md` `## v1.138.0` *What a consumer owes* lines:
- **Core / CoreIcon 1**: `lib.ICON_CROP = 0.08`, `CropIcon`, `SetIcon`, `IsIconArt`, `IconFloor`; `W.IconText` now crops `0:0:100:100:8:92:8:92`. A Core stub answering `Kit.assertSurfaceParity` adds the five members. KickCD's own crops (`settings/Spells_Rows.lua:137` at 0.07, `settings/Spells_Header.lua:71` `64:64:5:59:5:59`) are addon code, unchanged by the copy; moving them to the library is IR-R-KickCD's adoption (R10/R18). Its suites pinning 0.07 and `5:59` (`tests/test_skin_settings.lua:397-479`) test the addon's own constants and stay green until that adoption.
- **Widgets 35 / WidgetsReorder 8 / WidgetsReorderPool 1**: `IsDragging()` documented; `.dragging` still set. KickCD reads `.dragging` at `settings/Spells.lua:985` and `tests/test_settings_spells_editor.lua:722`; moving it is IR-R-KickCD's #161 adoption. Not a blocker.
- **Options 43 / OptionsScroll 15 / OptionsFlow 5 / OptionsTabbed 5 / OptionsNav 8**: kept bodies and a stepped first visit; a suite that gives a scroll a height and reads every row of a first visit in the same call drains first; a stub answering parity adds `KeepProbe` (`tests/test_surface_parity.lua:180` checks `NS.Settings.Helpers`). The gate decides.
- **DebugLog 27 / DebugLogDiagnostics 19**: steps only when opted in (`stepReports`), chat note while writing; nothing in code. KickCD is opted in (PL-R-KickCD); a suite reading the console straight after a long report drains first. The gate decides.
- **Skin (SkinPaintTitle 1, Extras 20, Controls 22, EUI 6)**: nothing in code; header titles bounded by the library.
- **LibKa0sForever.xml (#153)**: KickCD declares `LibKa0s forever: no.` (run plan M3: `no` everywhere but TradeCraft and Item Search), the prune removes the aggregate and its six files, and `KickCD.toc` must not list it (it lists only `libs\LibKa0s\LibKa0s.xml`, `KickCD.toc:28`).
- `__Attach*` sites: `settings/Panel.lua:186` (a comment on `lib.__AttachCompose`'s `LSMValues` read, unchanged). No host-supplied member's call site moved.

## 3h Unrecorded vendored tags
None. The listing reports v1.15.0, v1.25.0 and v1.30.0 only if the undated bundles `2026-08-25`, `2026-09-03` and `2026-09-12` are read by folder name alone; their line 1 names those tags, so they are recorded.

## 3i Icon declaration
Unchanged (16 names, `CLAUDE.md:45`), the next line under the provenance line. No `LibKa0s sounds:` line. New: `LibKa0s forever: no.` goes directly under the icons line (the kit's `VendorSync.foreverDeclaration` reads it under the sounds line, else the icons line).

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: `tests/test_mediasetup.lua:109` reads the catalog's names (not files), `tests/test_options_panel.lua:643-650` opens the declared `info.tga`. Unchanged. No blocker.

## After the copy (recorded with Step 4's commit)
- Both content diffs empty against the whole copy before the prune (`diff -r --strip-trailing-cr`). `CLAUDE.md:44` rolled to v1.138.0; `LibKa0s forever: no.` written at `CLAUDE.md:46`, directly under the icons line.
- The prune (`lua <extract>/tools/prune-icons.lua .`): icons `16 icon(s) declared; kept 19 file(s), removed 5823` (the same 16 icons as before, so `git status` shows no icon change); sounds `none (no LibKa0s sounds: line); kept 0, removed 362`; Forever `forever no; kept 0 file(s), removed 7`: `LibKa0sForever.xml` and the six files it lists. Six of the seven were tracked here and leave git: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`. `KickCD.toc` lists only `libs\LibKa0s\LibKa0s.xml`.
- README credits: unchanged (the same Open Iconic and Phosphor icons ship). No dead stub mirror (`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds only history).
- **Blockers found by the gate**, fixed in the same commit, only as far as green needs:
  1. `tests/test_surface_parity.lua` "the Options stub carries every member the host calls": `KeepProbe` (Options 43, OptionsTabbed 5) is new on the live instance. Added to `settings/OptionsSetup.lua`'s inert no-op list.
  2. The eol and client-globals suites read every tracked file and failed on the six pruned Forever files until the deletions were staged; staging the prune (as this commit does) clears them. No code change.
  3. `tests/perf.lua` (exit 1, 2 over): `debugConsoleFirstOpen` measured 93 API calls on Retail and 95 on Forever (ceilings 92 and 94), `generalTabSimulator` 68,909 bytes on both (ceiling 67,800), every frame, widget and row count unchanged. Moved with the library copy alone; ceilings re-set by the file's own rule (94 and 96 calls, 70,300 bytes) with a dated note under the ceilings comment.
- `tests/wow_mock.lua:173-186` still names `LibKa0s-ForeverDB-1.0`'s `__loadFrame` in the registration survey's library-frame list; with the major absent `libField` answers nil and the entry is inert. Left as it is (not needed for green).
