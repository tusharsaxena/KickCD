# Settings rework 2026-12-24: proposal (approved)

Approved by the owner's recorded rulings of 2026-12-24 ("RECOMMENDED PLUS THE LATER FOUR"),
`docs/settings-coverage/2026-12-24/06_PLAN.md`, with the coverage bundle's mockups
(`05_MOCKUPS.md`, *Added with the rulings*) as the approved layout. Frozen from approval.

## The layout

1. **General > Advanced, a new tab** holding one row, *Frame strata* (`general.strata`, Background,
   Low, Medium, High; default Medium). Strip: Master controls | Simulator | **Advanced** | Window |
   Skin. The owner accepts a one-row tab. Declared after the Simulator row and before the fade rows.
2. **Units > Icons > Visibility, a new first tab** holding one row, *Unit visibility*
   (`units.<unit>.visibility`: Same as General visibility, the default, then General visibility's
   four), `alwaysPerUnit`. Strip: **Visibility** | Size and layout | Appearance | Annotations | Ready glow.

No existing row moves, no schema path moves, no migration: both rows are new paths whose defaults draw
what the addon drew before (options-ui-§26).

## Standards check

- options-ui-§30: Advanced last among the addon's own tabs, directly before Window, then Skin; no
  Keybindings tab on this page.
- options-ui-§13 (tabbed pages): the General strip goes to five tabs, Icons to five, both under the
  ceiling. Each new tab is one row; the minimum tab size is waived by the owner's ruling for Advanced,
  and Visibility is the same shape (one row, one subject). Recorded as owner-accepted, not as a
  deviation row.
- options-ui-§12 (page-wide Defaults): the General page's Defaults tooltip names the new tab. The
  Units page's Defaults already restores "every tab of the entry".
- options-ui-§14: the Unit picker still scopes Icons; Visibility is per unit.
- options-ui-§15: *General visibility*'s value list is KickCD's ratified deviation
  (`docs/ARCHITECTURE.md`, Documented deviations); *Unit visibility* reuses that list and adds *Same as
  General visibility*. **Flagged** for the owner: the ratified row describes General visibility only;
  this extends the same list to a per-unit row. The register is not edited here.
- options-ui-§16 (a strata row): labeled *Frame strata*, the library's `O.StrataTooltip` over the row's
  own values.
- options-ui-§21 / §32: labels, the default sentence, the override sentence on General visibility.

## Trade-offs

- **Visibility as its own tab** rather than a row on Size and layout: it is the one question that
  governs the unit's three displays, and it is the first thing a player asks of a unit. A one-row tab is
  the cost; the owner's mockup chose it.
- **One strata for the HUD** rather than one per display: the cast bar's band is placed over the
  grid's and the label over both (frame-layering-§3), so a per-display strata could invert them.
