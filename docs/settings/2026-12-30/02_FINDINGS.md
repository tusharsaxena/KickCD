# Settings review 2026-12-30: findings

## Coverage now

113 elements and knobs on both clients: 75 reached by a row, 7 by a library row or spec, 2 by a skin allow row,
20 on the register, 9 not applicable. **No gap.** The 2026-12-24 bundle's 12 settings are all drawn, and its 20
register rows all have a *Why* and a *Re-open when*. No trigger has fired.

## Missing (SC)

None.

## Misplaced (SL)

- **SL-1.** Units > Icons > Size and layout > Size: *Icon crop (%)* (`units.<u>.icons.zoom`,
  `settings/Icons.lua`) is not a size. It sets how much of the art's edge is cut off, and the icon stays the
  same size. Rule: options-ui-§31 (a row sits where its section's name says). PF-7 of the 2026-12-25 review
  fixed its label and left the section open. Fix: name the section *Size and crop* (options-ui-§21 joins two
  subjects with *and*). No other tab fits the row better: *Appearance* holds *States* and *Border*. Kind: move.

## Badly worded (SR)

### Units > Icons > Ready glow

- **SR-1.** *Primary frequency (laps per second)* and *Secondary frequency (laps per second)* under *Auto cast
  sparkles* (`units.<u>.icons.primaryGlowAutocastFrequency` and `secondary...`, `core/Constants.lua:126`): the
  slider runs from 0.05 in steps of 0.05, and the default is 0.125, which is between two stops. Once a player
  moves the slider, a drag can never put it back; only a Defaults button or `/kcd set` can. Rule: options-ui-§32
  (units and range: the steps cover every value a player could want). It is the only number in the schema whose
  default is off its own steps. Fix: a step of 0.025. The range, the default and every stored value stay.
  Kind: definition.

### Units > Cast bar > General

- **SR-2.** *Hold after a cast ends (seconds, 0 = hide at once)* (`units.<u>.castbar.holdAfterEnd`,
  `settings/Castbar.lua:228`) is 50 characters, over the 40 of options-ui-§35, so it is likely to wrap in its
  half of the page. The 2026-12-25 review noted it and left it. It is the only label over the budget. Fix:
  *Hold after a cast (seconds, 0 = off)*, 36 characters. The tooltip already says what the bar does. Kind: wording.
- **SR-3.** *Enable cast bar* (`units.<u>.castbar.enabled`) says "Show this unit's cast bar.", which is the *Show*
  pattern on an *Enable* row and does not say what stops. Rule: options-ui-§33 (Enable), anti-pattern #147. Fix:
  "Turn this unit's cast bar on. While it is off, no bar is drawn and the other Cast bar settings do nothing.
  Default: on." Kind: wording.

### Units > Text label > Placement

- **SR-4.** Three tooltips say *widget*, a programmer's word, and leave the glossary's Anchor pattern
  (`settings/Label.lua:160`, `:167`, `:173`): *Attach to* ("Which widget the label anchors to."), *Attached widget
  anchor point* ("Which point of the widget chosen in Attach to the label attaches to.") and *Label anchor point*
  ("Which point of the label attaches."). Rule: options-ui-§33 (Anchor), anti-pattern #147. Fix, the default and
  *Needs* tails unchanged:
  - *Attach to*: "Which display the label is attached to, the icon grid or the cast bar."
  - *Attached display anchor point*: "The point of the display chosen in Attach to that the label is pinned to."
  - *Label anchor point*: "The point of the label pinned to that display."

  The middle label names both ends on purpose (item 020, KIC-L24), and the fix keeps that; only *widget* becomes
  *display*. Kind: wording.

### Checks with no hit

- **Tooltips and defaults.** Every row has a tooltip. Every host row says its default, and every composed row
  does through the library, except three color swatches whose color has no short name, which options-ui-§32 allows.
  Every schema default equals the AceDB default on both clients.
- **Dependent rows, tails and location texts.** Every row that needs another is grayed or hidden and names it,
  tails run in order, and every location text names a page, tab and control that exists.
- **Names and order.** No tab or section is named for code or by a catch-all. The General strip reads *Master
  controls*, *Advanced*, *Window*, *Skin*. *Annotations* is the ratified options-ui-§16 row.
- **Density.** No breach (`01_INVENTORY.md`).
- **Live and safe.** Every write goes through the one seam. *Tool window scale* is wired through the registered
  `general` table, and the library resizes its open windows.

## Upstream items

- **U-1** (LibKa0s, options-ui-§32 and §33). What is left of PF-32 of the 2026-12-25 review after LibKa0s#168 added
  the default sentences:
  - the class-color pair's swatch says only its own label (`libs/LibKa0s/OptionsCompose.lua:751`: "The spell name
    color.", "The background color."), where the glossary says "The color <the object> is drawn in.";
  - *Bar opacity* says "How opaque the bar's fill is." for "Opacity of <the object>.";
  - the *Skin* tab's rows (`libs/LibKa0s/OptionsAppearance.lua:123` to `:164`) have no default sentence, because
    that tab draws its widgets by hand and not through a composer.

## Side findings

- **The register cites more old lines than the audit lists.** KICKCD-F-02 of `docs/audits/2026-12-30/` names two
  rows of `docs/settings-panel.md`. Three more have drifted: the countdown's decimals (`IconGrid_Ticker.lua:91`, now
  121), the charge recharge look (`IconGrid_Render.lua:815` to `:820`, now 823 to 829, and `IconGrid_Ticker.lua:66`,
  now 94) and the bar's direction (one line each in `Castbar.lua`). Not asked again: it is the same finding, and the
  fix for KICKCD-F-02 should cover all five.

## Taste notes

- *Enable this unit* says "Track this unit: ... Off hides all three." It says everything the Enable pattern asks for,
  in other words.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| PF-5, *Unit visibility* on the Icons entry | keep, 2026-12-25 | Placed by the owner's SC-8 ruling; its tooltip names all three displays. |
| PF-28, *Cast time color* under *Font (both texts)* | keep, 2026-12-25 | Part of a composed block, and its label says what it colors. |
| PF-33, tails that name the entry and not the page | keep, 2026-12-25 | On a railed page the entry stands for the page. |
| PF-7, no glossary entry for an icon crop | for the next standard release | options-ui-§33 still has none in v2.153.1. |
| The two 2026-12-25 taste notes (the glow offsets, *Remove* on Spells) | no change, 2026-12-25 | Unchanged since. |
| The Spells page's *Category* column, which drives nothing | ratified | The `architecture-§5` row in `docs/ARCHITECTURE.md`. |
