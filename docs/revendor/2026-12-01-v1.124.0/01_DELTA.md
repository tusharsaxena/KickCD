Delta: LibKa0s v1.113.0 -> v1.124.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools`, tag commit `d77d4858`, pushed. This is item RV124-KC of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. It runs Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`. The run's M2 milestone owns candidates and adoptions (Steps 5 to 7), and the owner ruled on them upfront. For KickCD that is PS-KC, the DragHandle place spec.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-11-24-v1.113.0`, line 1 `Delta: LibKa0s v1.112.0 -> v1.113.0`. The re-vendor commit `32d8576` rolled the line to v1.113.0 from v1.112.0. Result: ok, so there is no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `555c304` (GLYPH-01), whose CLAUDE.md names v1.113.0. The two agree.
- `diff -rq --strip-trailing-cr <v1.113.0 extract>/{LibKa0s,testkit}` against `libs/LibKa0s` and `tests/_kit`: the only differences are the undeclared icons and `media/sounds/callout`, which the declarations prune (no `LibKa0s sounds:` line, so none). The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` gives 93 commits. `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0` gives 319 files changed, 477441 insertions(+), 657 deletions(-). Most of that is the ForeverDB data payload.

## 3b/3c Per-file minors that moved (old = this addon, new = v1.124.0)
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`. 3b: the 86 constants in `libs/LibKa0s/*.lua` agree with the v1.113.0 claim. Nothing is behind, so there is no cross-major skew.

| File | Old | New |
|---|---|---|
| CorePixel.lua | PIXEL_MINOR 1 | 2 |
| Tooltip.lua | Tooltip 1 | 2 |
| TooltipBlock.lua | (new) | TooltipBlock 1 |
| ForeverDB.lua | (new) | ForeverDB 4 |
| Verdict.lua + 10 Verdict* files | (new) | Verdict 3, CONSTANTS 1, CLASSDATA 1, TIERTOKENS 1, EVALUATE 1, READS 1, COLLECT 1, FACTS 1, SCORE 1, GEAR 2, SETTINGS 2 |
| Feed.lua + 5 Feed* files | (new) | Feed 3, MODEL 5, ROW 4, FIT 1, INPUT 2, PREVIEW 1 |
| Media.lua | 13 | 14 |
| Widgets.lua | 30 | 31 |
| WidgetsDragHandle.lua | DRAG 17 | 18 |
| WidgetsHeader.lua | HEADER 2 | 3 |
| WidgetsDragPlace.lua | (new) | PLACE 1 |
| DebugLogDiagnostics.lua | DIAG 11 | 15 |
| Options.lua | 38 | 39 |
| OptionsTabs.lua | TABS 17 | 18 |
| OptionsSwitch.lua | SWITCH 1 | 2 |
| OptionsIconChooser.lua | (new) | CHOOSER 1 |
| IconBrowser.lua | BROWSER 2 | 3 |
| Sim.lua | 5 | 6 |

## 3d Diffs
Before the copy, the content diff is the minor table above plus the new files. The kit has `test_toc_paths.lua`, `toc_paths.lua` and `mock_foreverdb.lua` only in the tag. After the copy, both content diffs must be empty, before the prune.

## 3e Consumption
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` shows the addon looks up Bus, Callout, Charts, Compat, Core, DebugLog, Env, Glow, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Tooltip, WaypointArrow and Widgets. It does not look up the new majors ForeverDB, Verdict, Feed or TooltipBlock.

## 3f Kit revision
`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua` gives 60 -> 68. Both payloads are copied whole in one commit, so the pairing rule (kit 11 or newer with v1.9.0 or newer) holds by construction.

## 3g Contract delta
The majors that moved and that the addon consumes are Core (CorePixel), Tooltip, Media, Widgets (DragHandle, Header, DragPlace), DebugLog (Diagnostics), Options (Tabs, Switch, IconChooser), IconBrowser and Sim. The v1.123.0 CHANGELOG *Re-vendor notes (REL-01)* says every change is additive and no `NEEDS_*` floor rises. `grep -rn '__Attach' --exclude-dir=libs --exclude-dir=_kit` finds only a comment, `settings/Panel.lua:181`, about `__AttachCompose`, and OptionsCompose did not move.

### Blockers (fixed in the re-vendor commit)
1. **Kit suite entry.** Kit revision 68 adds the kit suite `test_toc_paths`, and `Kit.assertSuiteInventory` fails until `tests/run.lua` declares `{ name = "test_toc_paths", dir = "tests/_kit/" }` (REL-01, *The kit suite entry*). Every core/, modules/ and settings/ path named in a `KickCD.toc` comment resolves, so the TOC needs no edit.
2. **Options 39's five IconChooser instance members.** `lib.__AttachIconChooser` (v1.124.0 `LibKa0s/Options.lua:1278`) adds `O.IconChooser` (`OptionsIconChooser.lua:448`), `O.IconChooserLease` (`:215`), `O.IconChooserStandDown` (`:221`), `O.IconChooserStandUp` (`:226`) and `O.IconChooserIsStoodDown` (`:231`). `tests/test_surface_parity.lua`'s by-name case "the Options stub carries every member the host calls" fails until the degraded stub in `settings/OptionsSetup.lua` carries them. Fix: add four to the stub's no-op loop (`IconChooserLease` then answers nil, as it does with no browser) and give `IconChooserIsStoodDown` its own `return false`.

Not blockers, checked:
- Library files load from `libs/LibKa0s/LibKa0s.xml` in `tests/run.lua` and `tests/perf.lua`. No test carries a majors table, so the new files load with no test edit.
- No suite outside `tests/_kit` pins an exact library minor or reads the `LibKa0s running:` diagnostics line, so the REL-01 re-pins and the DebugLogDiagnostics 15 line change owe nothing.
- DragHandle 18 keeps `DRAG_HANDLE.GAP` / `CLOSE_GAP` and `__DragHandleMeasurer`. The strip right-click reconciliation from DragHandle 17 is already pinned (`tests/test_icongrid_handle.lua:185`, `tests/test_castbar_frame.lua:663`). Widgets 31's `dock = "anchor"` is opt-in.
- Sim 6 adds `lib:Cover`, which is lib-level and not on the session instance, so `tests/test_sim_seam.lua` is unaffected.
- No `__releaseChrome` mirror remains. `settings/OptionsSetup.lua:504` names it only as history.

## 3h Unrecorded tags
The spec's 3h walk (horizon 2026-08-25) prints `v1.109.0` and `v1.111.0`, vendored in `113d545` / `0c911f2` and `62a1398` with no bundle. Both are recorded in the span bundle `docs/revendor/2026-12-01-v1.109.0-v1.111.0/`.

## 3i Icons
`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 45, directly under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` The line is kept as written, because this run adds no drawn name in M1. There is no `LibKa0s sounds:` line, so the prune removes every sound pack. Hand lists have drifted before (`tests/test_mediasetup.lua:28`). The owner's in-client smoke is the backstop for a name the host forgot to declare.

## 3j Tests over the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds `tests/test_mediasetup.lua:109`, which builds a set of catalog names from `Media.ICONS` and opens no files, and `tests/test_options_panel.lua:642-649`, which opens `info.tga`. `info` is declared, so neither is a blocker.
