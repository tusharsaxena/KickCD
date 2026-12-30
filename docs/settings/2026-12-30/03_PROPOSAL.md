# Settings review 2026-12-30: proposal

## The target panel

The panel stays as it is: the same pages, tabs, sections and rows in the same order, with no new setting and no
moved row. Only the words and one slider step below change. No tab gains or loses a row, so there is no mockup.

| Page > tab | Change |
|---|---|
| General (all four tabs) | none |
| Units > Icons > Visibility, Appearance, Annotations | none |
| Units > Icons > Size and layout | the heading *Size* becomes *Size and crop* (D-4, recommended *leave*) |
| Units > Icons > Ready glow | the two Auto cast *frequency* sliders step by 0.025 (D-1) |
| Units > Cast bar > General | one shorter label, one clearer tooltip (D-2) |
| Units > Cast bar > the other four tabs | none |
| Units > Text label > Placement | one label and three tooltips (D-3) |
| Units > Text label > General, Font | none |
| Spells, Profiles | none |

## Decisions

### D-1: let the Auto cast frequency slider reach its own default (SR-1)

- **Question id:** `SETTINGS:words:Units.Icons/Ready glow`
- **Now:** the slider stops at 0.05, 0.10, 0.15 and so on, and starts at 0.125.
- **Proposed:** it moves in steps of 0.025, so 0.125 is a stop. The default, the range and stored values stay.
- **Consequences:** both units, both glow slots, both clients. `tests/test_settings_layout_guard.lua` and
  `docs/schema.md` record the step and move with it. Ka0s Drop Watcher has the same knob and its own review.
- **Recommendation:** fix.

### D-2: Cast bar > General wording (SR-2, SR-3)

- **Question id:** `SETTINGS:words:Units.Cast bar/General`
- **Now:** *Hold after a cast ends (seconds, 0 = hide at once)*, 50 characters; *Enable cast bar* says "Show this
  unit's cast bar."
- **Proposed:** *Hold after a cast (seconds, 0 = off)*; "Turn this unit's cast bar on. While it is off, no bar is
  drawn and the other Cast bar settings do nothing. Default: on."
- **Consequences:** `README.md` and `docs/smoke-tests.md` name the row by its old label and follow. No stored value
  moves.
- **Recommendation:** fix.

### D-3: Text label > Placement wording (SR-4)

- **Question id:** `SETTINGS:words:Units.Text label/Placement`
- **Now:** three tooltips and one label say *widget*.
- **Proposed:** the words under SR-4 in `02_FINDINGS.md`; *Attached widget anchor point* becomes *Attached display
  anchor point*.
- **Consequences:** the smoke step that quotes the old tooltip is updated. No stored value moves.
- **Recommendation:** fix.

### D-4: the heading over Icon crop (SL-1)

- **Question id:** `SETTINGS:move:Units.Icons/Size and layout`
- **Now:** *Icon crop (%)* sits under *Size*.
- **Proposed:** the heading reads *Size and crop*.
- **Consequences:** one heading. The row, its place and its path stay.
- **Recommendation:** leave. The row is easy to find where it is, and a player would not notice the change.

### D-5: report the library's wording gaps (U-1)

- **Question id:** `SETTINGS:words:LibKa0s/composed rows`
- **Now:** some rows LibKa0s writes for every addon say only their own label, and the *Skin* tab does not say its
  defaults.
- **Proposed:** one issue on `LibKa0s`, unless one is already open. Nothing changes in KickCD; it gets the fix at a
  later re-vendor.
- **Recommendation:** report it. It never blocks this release.

The decisions do not depend on one another.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | met: no gap, 20 register rows |
| options-ui-§3, §13, §14 (pages, strip, band) | met, with the ratified §13 and §14 rows; four sub-pages with *Profiles* |
| options-ui-§15 (*Master controls*) | met, with the ratified row for *General visibility*'s values |
| options-ui-§16, §17 (composed blocks, class color) | met, with the ratified *Annotations* row |
| options-ui-§20 (*Keybindings*) | does not apply: no bindings |
| options-ui-§21, §32, §33 (words) | SR-1 to SR-4 |
| options-ui-§22 (hidden sections) | met |
| options-ui-§24 (*Window*, with *Tool window scale*) | met |
| options-ui-§30 (*Advanced*, scope) | met |
| options-ui-§31 (names, orphans) | SL-1 |
| options-ui-§34, §35 (density, label length) | met; one label over (SR-2) |
| skinning-§3, preview-mode, launcher | met; *Lock frame* is the test mode, the §15 exemption |

## Trade-offs

- **A finer step for one knob.** 0.025 gives the Auto cast slider 79 stops. Moving the default to 0.10 or 0.15 would
  keep the step and change every player's glow, which options-ui-§26 forbids.
- **The shorter hold label** loses "hide at once" for "off". The tooltip explains what the bar does at 0.

## Fixed-by-design draft

No new row. The register's 20 rows stay as they are.
