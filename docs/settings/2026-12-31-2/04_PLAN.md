Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-31, second pass: plan

## Rulings

The owner answered on 2026-12-31, in `docs/pre-release-checklist/attempt.json`.

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SR-1 | `SETTINGS:words:Units.Icons/Ready glow needs trigger` | fix, as recommended | 2026-12-31 |

## Final layout

The panel as it is, with the counts in `01_INVENTORY.md`. D-1 moves no row.

## Claude's calls

- The tail goes on through the page's own `needs` helper and the color composer's `needs`, as the *Show cooldown
  text* and *Show charges* rows take theirs. No library file changes.
- The knob descriptions keep their *Pixel style only.* sentences: the style and the trigger are two conditions.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | fix | `settings/Icons.lua`, `locales/enUS.lua` | `tests/test_settings_review.lua` *Ready glow: every row under a trigger ends by naming its own slot's trigger* | SREV-14 | done | the SR-1 commit of 2026-12-31 |
