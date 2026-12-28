Delta: LibKa0s v1.145.0 -> v1.148.0

Item RV-KC of Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`. The tag is local to `../LibKa0s` (annotated, at
`6e7b6354`) until that run merges.

## Base

`CLAUDE.md`'s provenance line named v1.145.0, and so did it at the last commit that touched either payload:

```sh
c=$(git log -1 --format=%h -- libs/LibKa0s tests/_kit)                       # 3c3d3aa
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'    # v1.145.0
```

This addon never vendored the two tags in between, and the vendored list minus the recorded list is empty, so no span
bundle is owed.

## Payload before the copy

`diff -r --strip-trailing-cr` of the v1.145.0 tag against `libs/LibKa0s/` and `tests/_kit/`: the only differences are the undeclared icons and
sounds and the eight Forever files the `LibKa0s forever: no.` line leaves out.
Nothing had forked.

## Per-file minors

Old is this addon's copy, new is the tag. Every file not listed is at the same minor in both.

| File | Old | New |
|---|---|---|
| `TooltipBlockRoles.lua` | 2 | 4 |
| `StepperIndex.lua` | new | 1 |
| `Verdict.lua` | 4 | 5 |
| `VerdictConstants.lua` | 1 | 2 |
| `VerdictCollect.lua` | 1 | 2 |
| `VerdictFacts.lua` | 1 | 2 |
| `VerdictSettings.lua` | 3 | 4 |
| `CalloutSettings.lua` | 8 | 9 |
| `WaypointArrowSettings.lua` | 4 | 5 |
| `ChartsHeatmap.lua` | new | 1 |
| `WidgetsCopyWindow.lua` | 9 | 10 |
| `WidgetsMarker.lua` | new | 1 |
| `WidgetsToolScale.lua` | new | 1 |
| `ExportWindow.lua` | 4 | 5 |
| `DebugLog.lua` | 27 | 28 |
| `DebugLogWindow.lua` | 6 | 7 |
| `OptionsWidgets.lua` | 48 | 49 |
| `OptionsCompose.lua` | 22 | 23 |
| `OptionsComposeMaster.lua` | 4 | 5 |
| `OptionsAppearance.lua` | 9 | 10 |
| `OptionsSkinPicker.lua` | 15 | 16 |
| `OptionsDefaultLine.lua` | new | 1 |
| `OptionsWindowTab.lua` | new | 1 |
| `IconBrowser.lua` | 6 | 7 |
| `PerfPanel.lua` | 15 | 16 |
| `SimPanel.lua` | 13 | 14 |
| `SimPanelRender.lua` | 8 | 9 |

Pruned here under `forever: no`, so their moves do not reach this addon: ForeverDB 12, ForeverDBCreatures 5,
ForeverDBLoad 3, ForeverDBSpots 1, ForeverDBStore 1 (new), ForeverDBSources 1 (new), Recipes 5, RecipesForever 2,
GatherNodes 2.

## Test kit

Revision 82 -> 83 (`grep -n 'Kit.VERSION' <tag>/testkit/framework.lua tests/_kit/framework.lua`). `lizard_sighted.lua`
counts a loop whose header spans lines, `degradation.lua` is new (ForeverDB and Recipes stubs only) and the ForeverDB
fixture gains rows. Both payloads move together, as the pairing rule asks.

## Majors this addon looks up

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' . --include='*.lua'`, without `libs/` and `tests/`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Stepper and Widgets.
Not looked up: Callout, Charts, Export, Feed, ForeverDB, IconBrowser, Item, Recipes, Role, Toast, Tooltip, TooltipBlock, Verdict and WaypointArrow.

## Contract changes under those majors

Read by comparing each moved major's API document at the two tags (`docs/api/<Major>/version-<minors>-docs.md`).

| Major | Version | What moved under an existing surface | Here |
|---|---|---|---|
| Options | `43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.1` | A composed row's tooltip gains `Default: <value>.` at the hover | No composed row's own words held `Default: `. The rows this addon gives words of its own after the composer have to restamp `defaultAfter`, or the library leaves the sentence out: General visibility (`settings/General.lua`), done in this commit |
| Widgets | `35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1` | The fade source is also asked for `toolScale` | `core/FadeSetup.lua` hands over the stored table, so it answers |
| DebugLog | `28.19.2.7.1` | The console takes the tool window scale | None without `toolScale` |
| Perf | `19.1.1.16` | The panel takes the tool window scale | The same |
| Sim | `9.3.14.9` | The step panel takes the tool window scale | The same |
| Stepper | `3.1` | Nothing, one new member | None |

## Blockers

None. `settings/Panel.lua` names `__AttachCompose` in a comment only; the member it is about, `LSMValues`, is called as before.

## Declarations

- **Icons:** the line is kept. The tag's table of library-drawn icons names nothing it lacks.
- **Forever:** `no.` is kept. No code outside `libs/` and `tests/` reads ForeverDB, Recipes or GatherNodes, and no TOC line
  names `LibKa0sForever.xml`.
- **Dead mirrors:** none (`grep -rn '__releaseChrome'`).

## Suites that pin what moves

`tests/test_options_panel.lua` pins how many of the library's Options files take the locale: 24 -> 26 with the two new
files, the one suite the payload alone turned red. The row itself moves `tests/test_settings_layout_guard.lua` (the stored
paths), `tests/test_schema.lua` (the Window tab's row count) and `tests/test_settings_log.lua` (the rows General's Defaults
walks).
