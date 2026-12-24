# Settings coverage 2026-12-24: plan and rulings

Status: **rulings owed.** Phase 1 and the proposal (01 to 05) are written. Nothing is built until the owner
rules each item below: **build**, **fixed** or **later**. The owner may rule a group, or the whole list, "as
recommended" in one answer. Once the rulings are in, 01 to 05 freeze and only the ledger below moves.

## Rulings

| ID | Priority | Element | Recommended | Owner's ruling | Note |
|---|---|---|---|---|---|
| SC-1 | P2 | Countdown text position | build | pending | |
| SC-2 | P2 | Charges badge font (composed block) | build | pending | |
| SC-3 | P2 | Cast time format | build | pending | |
| SC-4 | P2 | Show cooldown swipe | build | pending | |
| SC-5 | P3 | Typed X/Y position, grid and free cast bar | build | pending | |
| SC-6 | P3 | HUD frame strata | build, `rework` | pending | Advanced tab or the fallback place |
| SC-7 | P3 | Charges badge anchor corner | later | pending | |
| SC-8 | P3 | When the HUD shows, per unit | later, `rework` | pending | |
| SC-9 | P3 | Cast bar hold after a cast ends | later | pending | with issue #2 |
| SC-10 | P3 | Countdown format | fixed | pending | |
| SC-11 | P3 | Swipe edge and bling | fixed | pending | |
| SC-12 | P3 | Countdown ticker interval | fixed | pending | |
| SC-13 | P3 | GCD threshold | fixed | pending | |
| SC-14 | P2 | Icon tooltip placement | fixed | pending | build means LibKa0s U-1 |
| SC-15 | P3 | Spark size | fixed | pending | |
| SC-16 | P3 | Cast bar text inset | fixed | pending | |
| SC-17 | P3 | Cast bar spell icon crop | fixed | pending | |
| SC-18 | P3 | HUD frame levels | fixed | pending | |
| SC-19 | P3 | Grid truncation warning | fixed | pending | |
| SC-20 | P3 | Uncastable spells left out | fixed | pending | |
| SC-21 | P3 | Unlocked view ignores visibility | fixed | pending | |
| SC-22 | P3 | Tooltip only while locked | fixed | pending | |
| SC-23 | P3 | Spells page row height | fixed | pending | |
| SC-24 | P3 | Spells page column widths | fixed | pending | |
| SC-25 | P3 | Spells page header heights | fixed | pending | |

## Questions beside the list

1. **Panel scenario ceilings.** SC-1, SC-2 and SC-5 will take `unitsIconsTabAnnotations` and
   `unitsIconsTabSizeandlayout` past their offline ceilings (03_GAP_LIST.md, *Trade-offs*). Re-baseline them
   openly in Phase 2, or record a `## Documented deviations` row?
2. **SC-6 placement.** A new General > *Advanced* tab (through `/dev-copilot:wow-settings-rework`), or the
   fallback *Layer* subsection on Units > Cast bar > Size and position?

## Ledger

Filled in Phase 2, one row per approved item (Status, Commit).

| ID | Status | Commit |
|---|---|---|
