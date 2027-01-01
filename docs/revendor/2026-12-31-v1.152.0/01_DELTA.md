# Delta: LibKa0s v1.151.0 -> v1.152.0

Item SB-SET of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`), after the owner's ruling of
2026-12-31 that a settings page keeps plain text boxes. The payload comes from the `v1.152.0` tag, which was local on this
day. If it moves before it is pushed, this is a refresh (`06_REFRESH_1.md`).

## Base

`CLAUDE.md` named v1.151.0, and the newest bundle (`2026-12-31-v1.151.0`) ends there. No base needs correcting.

## Payload before the copy

Every file of `libs/LibKa0s/` and `tests/_kit/` had the blob id it has at the v1.151.0 tag. Nothing had forked.

## Per-file minors

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 46 |
| `OptionsWidgets.lua` | 50 | 52 |
| `OptionsSaveBox.lua` | 1 | removed |
| `WidgetsSaveBox.lua` | 1 | 3 |
| `LibKa0s.xml` | | no longer loads `OptionsSaveBox.lua` |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

- **`O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and `row.draftKey` are gone.** Label text, the one text row a page draws, goes back by the copy; the profile handler and the Units page's Defaults drop no drafts; `tests/test_options_panel.lua` counts twenty-six files of the major again.
- **A text row is AceGUI's own box again**: Enter or its Okay button stores.
- **`W.SaveBox`** (`WidgetsSaveBox` 3) stays, for an addon's own windows. No window of this addon uses it.

## Declarations

The icons and forever lines are kept, and the payload keeps exactly the files it had but `OptionsSaveBox.lua`.
