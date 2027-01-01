# Settings review 2026-12-31, second pass: proposal

## The target panel

The panel as it draws today: the same pages, tabs, sections and rows. Only tooltips on Units > Icons > Ready glow change.

## Decisions

### D-1. Say on the Ready glow rows that they need the glow trigger

- **Question id:** `SETTINGS:words:Units.Icons/Ready glow needs trigger`
- **Finding:** SR-1.
- **Now:** *Primary lines* says "Number of lines running around the icon. Pixel style only. Default: 8." It is gray while
  *Primary glow trigger* is *Never*, even with *Pixel border* picked, and nothing on it says why.
- **Proposed:** "Number of lines running around the icon. Pixel style only. Default: 8. Needs Primary glow trigger." The
  other knobs and the color rows take the same tail, each naming its own slot's trigger. The two style rows drop "Not read
  while Primary glow trigger is Never." for it, so the tab says it one way.
- **Options:** fix (recommended), or keep as it is.
- **Consequences:** tooltips only. No label, stored value, range or graying changes. One test case pins the tail on every
  row of both slots, and one smoke row covers the hover.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | met |
| options-ui-§3, §13, §14, §15, §16, §17 (pages, strip, band, *Master controls*, blocks) | met, with the ratified rows |
| options-ui-§20 (*Keybindings*) | does not apply: no bindings |
| options-ui-§21, §32 (dependent rows) | SR-1; the library's rows are LibKa0s#187 and #188 |
| options-ui-§22 (hidden sections) | met |
| options-ui-§24, §30 (*Window*, *Advanced*) | met |
| options-ui-§31 (names, orphans) | SL-1, ruled later |
| options-ui-§33, §34, §35 (glossary, density, label length) | met |
| options-ui-§36 (no save box on a settings page) | met |

## Trade-offs

"Needs Primary glow trigger." is shorter and less exact than "Not read while Primary glow trigger is Never." It is the
form options-ui-§21 fixes and the one every other dependent row here uses, so the tab gets it throughout.

## Mockups

None: no tab gains or loses a row.

## Fixed-by-design draft

No new row. The register's 20 rows stay as they are.
