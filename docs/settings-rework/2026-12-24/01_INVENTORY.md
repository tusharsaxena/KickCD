# Settings rework 2026-12-24: inventory (narrowed)

Standard: Ka0s WoW Addon Standard v2.138.0, read from the clean `../WowAddonStandards` checkout at
`d95e280` (equal to `origin/master`). Run by PIL-BLD-KC as part of the settings coverage run
(`docs/settings-coverage/2026-12-24/`), whose rulings hand two placements here: SC-6 and SC-8.

The inventory is narrowed to the two pages these placements touch. The full row inventory is the
coverage run's (`docs/settings-coverage/2026-12-24/01_INVENTORY.md`); the panel was last reorganized by
`docs/settings-rework/2026-12-09/`.

## General page, before

| Tab (`group`) | Rows | Notes |
|---|---|---|
| Master controls | 8 | `H.MasterControls`, options-ui-§15; holds *General visibility* (`visibility`) |
| Units | 3 | `skipRender`, drawn by the Units page's band; no tab (`untabbedSkipRender`) |
| Simulator | 1 | `sim.stepDelay` |
| Window | 3 | `O.FadeRows`, section `window` |
| Appearance (Skin) | 8 | `skipRender`, drawn by `O.AppearanceTab`; last |

Tabs follow each group's first declared row (`LibKa0s-Options-1.0` OptionsTabbed: partition by
`group`, declaration order). The page has no Keybindings tab. Defaults tooltip: "Restore the Master
controls, Simulator and Window tabs ...".

## Units > Icons, before

| Tab | Rows per unit | Subsections |
|---|---|---|
| Size and layout | 12 | Size, Secondary block, Position (SC-5) |
| Appearance | 14 | States, Border |
| Annotations | 27 | Cooldown text, Charges, Charges font, Tooltip |
| Ready glow | 36 | Effect, Button, Proc, Pixel border, Auto cast sparkles, Offset |

`alwaysPerUnit` rows on the entry: the grid's X/Y position (SC-5), so the strip is live on a linked
Focus.

## What the two items need

- **SC-6, Frame strata.** One row for the whole HUD (grid, cast bar, label), so it belongs to no
  single display's entry. options-ui-§30 puts a setting like this on an *Advanced* tab, last among the
  addon's own General tabs and directly before *Window*.
- **SC-8, Unit visibility.** A per-unit override of *General visibility* that reaches the unit's grid,
  cast bar and label. It sits on no existing Icons tab by subject (none is about when the unit shows),
  and the Units page's Icons entry is where a unit's display settings start.
