Delta: LibKa0s v1.150.0 -> v1.151.0

The `libka0s` step of `/dev-copilot:wow-pre-release`, orchestrated. The payload is the tag's, by `git archive`. The tag
was local to `../LibKa0s` (`ac03634a`) and not pushed yet on the day of this run.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0, and so does the line at the last commit that touched either payload
(`git log -1 -- libs/LibKa0s tests/_kit`: `cef4f19`). The v1.150.0 bundle states its own base, v1.149.0, correctly
(`git show cef4f19^:CLAUDE.md`). The vendored-against-recorded listing printed nothing, so no span bundle is owed.

## Payload before the copy

`diff -rq --strip-trailing-cr` of the v1.150.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons
and sounds and the ten Forever files are missing here. Nothing had forked.

## What moved

`diff -rq` of the two tags' `LibKa0s/` and `testkit/`: five files, all in `LibKa0s/`.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` (`WIDGETS_MINOR`) | 49 | 50 |
| `OptionsSaveBox.lua` (`SAVEBOX_MINOR`) | - | 1, new |
| `WidgetsSaveBox.lua` (`SAVE_MINOR`) | - | 1, new |
| `LibKa0s.xml` | - | Loads the two new files |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

KickCD looks up Options (`settings/OptionsSetup.lua:71`) and Widgets (`core/FadeSetup.lua:44` and others). Read from
`docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md:20-55`:

- **Every `dialogControl = "EditBox"` row becomes a save box.** On a page here that is Label text, one row per unit
  (`settings/Label.lua:133`). The Skin tab's `skin.font` and `skin.texture` rows are drawn as pickers by the library.
- The unsaved text is kept by the table `d.get` answers for the row's parent path. Ours is `Store.Get`
  (`settings/OptionsSetup.lua:170`), which answers the `units.<unit>.label` table quietly. Nothing to change.
- `set` answers `true` or `false` through `Helpers.SetAndRefresh`. Nothing to change.

## Blockers

Each has one right fix, made in the re-vendor commit.

1. The profile handler owes `O.DropSaveDrafts()`. Without it, text typed for one profile stays over the next one's.
2. The Units page's Defaults is this addon's own reset (`Helpers.RestoreGridSection`, KickCD#33), not
   `O.RestoreDefaults`. The library's forgets the unsaved text of the rows it resets, so this one has to as well.
3. The Options stub owes the three new members (`tests/test_surface_parity.lua`).
4. `tests/test_options_panel.lua` counts the major's files: 26 -> 27.
5. Two byte ceilings in `tests/perf.lua` are passed: `unitsRailLabel` (98,900 over 98,800, the save box's closures) and
   Forever's `reportDiagnostics` (162,526 over 161,700, one more line). Re-set with the reason beside them.

## Declarations

- **Icons:** kept. The save box draws Media's `confirm`, which the line already names.
- **Forever:** `no.` kept. No TOC line names `LibKa0sForever.xml`, and no addon file reads a Forever-only member.
