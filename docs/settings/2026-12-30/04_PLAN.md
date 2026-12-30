Status: building
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner answered all five on 2026-12-31, in `docs/pre-release-checklist/attempt.json`.

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SR-1 | `SETTINGS:words:Units.Icons/Ready glow` | fix, as recommended | 2026-12-31 |
| D-2 | SR-2, SR-3 | `SETTINGS:words:Units.Cast bar/General` | fix, as recommended | 2026-12-31 |
| D-3 | SR-4 | `SETTINGS:words:Units.Text label/Placement` | fix, as recommended | 2026-12-31 |
| D-4 | SL-1 | `SETTINGS:move:Units.Icons/Size and layout` | leave: not in this release. The row is easy to find where it is | 2026-12-31 |
| D-5 | U-1 | `SETTINGS:words:LibKa0s/composed rows` | report it on LibKa0s, as recommended | 2026-12-31 |

## Final layout

The panel's pages, tabs, sections and rows stay where they are, and so do the counts in `01_INVENTORY.md`: D-4, the
only decision that touched the arrangement, is left. What changes is one slider step (D-1), two labels and four
tooltips (D-2, D-3), on Target and Focus alike.

## Claude's calls

- The four *frequency* rows are pinned by one case that also walks every number row in the schema, so no later slider
  can ship with a default between its own stops.
- The new smoke rows take SREV-11 to SREV-13, in a section of their own, so the passed 2026-12-25 rows keep their table.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | fix | `core/Constants.lua` | `tests/test_settings_review.lua` SR-1 | SREV-11 | done | the SR-1 commit |
| D-2 | SR-2, SR-3 | fix | `settings/Castbar.lua`, `locales/enUS.lua` | `tests/test_settings_review.lua` SR-2, SR-3 | SREV-12 | done | the SR-2 + SR-3 commit |
| D-3 | SR-4 | fix | `settings/Label.lua`, `locales/enUS.lua` | `tests/test_settings_review.lua` SR-4 | SREV-13 | done | the SR-4 commit |
| D-4 | SL-1 | later | none | none | none | left | |
| D-5 | U-1 | report upstream | none here | none | none | handed off on 2026-12-31 | `d98ccaa` |
