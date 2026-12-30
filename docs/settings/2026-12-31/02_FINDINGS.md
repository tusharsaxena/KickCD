# Settings review 2026-12-31: findings

## Coverage now

113 elements and knobs on both clients: 75 reached by a row, 7 by a library row or spec, 2 by a skin allow row, 20 on
the register, 9 not applicable. **No gap.** Nothing drawn or decided by the code changed since the 2026-12-30 bundle, and
no register trigger has fired.

## Missing (SC)

None.

## Misplaced (SL)

None new. SL-1 of the 2026-12-30 bundle is carried forward.

## Badly worded (SR)

None. What was checked again, because its code changed:

- **The seven reworded or redefined rows.** Each keeps its default sentence, its *Needs* tail and its stored path. No
  label in the schema is over 40 characters now, every slider's default is one of its own stops, and no label or tooltip
  says *widget* (cases SR-1 to SR-4 of `tests/test_settings_review.lua`).
- **Label text as a save box.** The row is grayed while *Show label* is off, as before. A write still goes through the one
  seam, which refuses it in combat. The library draws the *Save* button and its states, so their words are the library's.
- **Resets.** The page's Defaults, *Reset all settings* and a profile switch, copy or reset drop unsaved text
  (`settings/Panel_Render.lua`, `settings/OptionsSetup.lua`, `tests/test_savebox.lua`).
- **Location texts.** None names a renamed row. The README and the smoke steps follow the new labels.

## Upstream items

None new. U-1 of the 2026-12-30 bundle is LibKa0s#187.

## Side findings

None. The register's old line references, noted on 2026-12-30, were fixed under KICKCD-F-02 (`89bc9c1`).

## Taste notes

None new.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| SL-1, *Icon crop (%)* under the heading *Size* (`SETTINGS:move:Units.Icons/Size and layout`) | later, 2026-12-31 | Not in this release: the row is easy to find where it is. |
| U-1, thin tooltips on some library rows (`SETTINGS:words:LibKa0s/composed rows`) | reported, 2026-12-31 | LibKa0s#187. KickCD gets the fix at a later re-vendor. |
| PF-5, *Unit visibility* on the Icons entry | keep, 2026-12-25 | Placed by the owner's SC-8 ruling; its tooltip names all three displays. |
| PF-28, *Cast time color* under *Font (both texts)* | keep, 2026-12-25 | Part of a composed block, and its label says what it colors. |
| PF-33, tails that name the entry and not the page | keep, 2026-12-25 | On a railed page the entry stands for the page. |
| PF-7, no glossary entry for an icon crop | for the next standard release | options-ui-§33 still has none in v2.153.1. |
| The taste notes of 2026-12-25 and 2026-12-30 | no change | Unchanged since. |
| The Spells page's *Category* column, which drives nothing | ratified | The `architecture-§5` row in `docs/ARCHITECTURE.md`. |
