# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.**

The run lead approved this on the owner's behalf, under the owner ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md` (*Settings-rework Phase 2 approval*).
The owner reviews this bundle and the smoke list before merge, and can reverse any call below.

What was checked: `02_PROPOSAL.md` and `01_INVENTORY.md` against `settings/General.lua`,
`settings/Castbar.lua`, `settings/Label.lua` and `settings/Icons.lua` as they stand, and against
`options-ui-§13`, `options-ui-§16`, `options-ui-§21` and `skinning-§3` of standard v2.128.0. The
proposal's claims hold. The Simulator row is declared after the eight skin rows, so the host tab
takes the `Appearance` slot and Skin lands second. Each state tab declares `Bar`, `Background`,
`Spell name`, `Border` in that order. *Show spell name*'s tooltip says nothing about color.
`Label.lua` overrides `fontColor` to *Label color*.

## The four questions

- **Easier to find?** Yes, in small ways. The spell name's color gets a pointer from the Text tab,
  which is where a player starts looking. The state tabs read in the house order. Skin returns to
  the slot it has in every other adopted addon.
- **Every schema path kept?** Yes. Only `group`, `subgroup`, declaration order, one tooltip and one
  label override change. There is no migration and no `SCHEMA_VERSION` change.
- **Standard or muscle memory broken for no gain?** No. D1 clears a MUST break (`skinning-§3`).
  Simulator and Skin trade places on a three-tab strip, and Skin moves to where players of the
  other addons already expect it. The *Bar* to *Fill* rename and the block reorder are SHOULDs. They
  cost one heading's position on two tabs and buy the order the rest of the collection uses.
- **Churn for its own sake?** No. The proposal leaves the Units band, the rail, the strips, the
  four sub-pages and the two state tabs alone. Item 020 already settled those, and this pass
  rightly does not reopen them.

## What is approved as proposed

- **D1.** Declare the Simulator row ahead of the skin rows, so the strip reads
  `Master controls | Simulator | Skin`.
- **D3.** Keep the per-state spell name color on the state tabs, and add the proposed pointer
  sentence to *Show spell name*'s tooltip.
- **D4.** On both state tabs, rename *Bar* to *Fill* and order the blocks `Fill | Spell name |
  Background | Border`.
- The Phase 2b test additions in section 5, the test churn and the smoke rows in section 4
  (PANEL-31 and PANEL-34 rewritten, each owing a new sign-off).
- D2, D6 and D8 stay with upstream, as proposed.

## Rulings on the open decisions

- **Q1 (*Annotations*): (a), keep *Annotations* and ratify a register row. This differs from the
  proposal's recommendation (b).** Option (b), *Text and tooltip*, is word for word `KIC-L15`. The
  owner declined it on 2026-10-24, and the proposal itself says that decline is not re-litigated.
  A delegate does not reverse an explicit owner decline on the same wording. The `options-ui-§16`
  MUST bullet came from the same item 020 cross-addon findings (LAYOUT_CROSS_ADDON U-10), so the
  owner's decline is not overtaken by a rule they had not seen. Option (c) moves *Show tooltip on
  hover* to a tab where, as the proposal says, it fits badly. That trades one finding problem for
  another. Phase 2b writes the row under `docs/ARCHITECTURE.md` → `## Documented deviations`
  against `options-ui-§16` (*A show toggle leads its block*, the *Text* tab name). The row cites
  the owner's `KIC-L15` decline as the ratification and names the tab's three subsections. The
  owner may switch this to (b) at merge review. The switch is a one-word `group` change plus PANEL-33
  and two GRID step paths, all listed in the proposal's section 4.
- **Q2 (*Label color*): (a), as recommended.** Drop the `labels` override so the row reads *Font
  color*. That is a MUST (`options-ui-§16`, *The canonical labels bind*), the block colors one
  text, and no owner decline covers it. PANEL-35 owes a new sign-off.

## Amendments for Phase 2b

1. **Q1 is (a), not (b).** Write the register row described above. Leave the Icons tab name, the
   Icons rail tooltip, PANEL-33 and the GRID step paths at `docs/smoke-tests.md:608` and `:629`
   unchanged.
2. **Q2's companion row.** The `colorFromSkin` companion at `settings/Label.lua:218` passes
   `L["Label color"]` as the row it follows. Change it to `L["Font color"]` in the same change as
   the override at `:213`, so the companion's tooltip names the row the player now sees. Then remove
   the *Label color* locale key, as section 4 says.
3. **The Simulator block's comment.** `settings/General.lua` at the `sim.stepDelay` row says
   *"the General page's last tab, Simulator"*. Once D1 lands that is false. Reword it to say
   Simulator sits before Skin, which stays last (`skinning-§3`). Rewrite the file header (S1) to
   list three tabs in their new order: Master controls, Simulator, Skin.
4. **S2 is approved.** PANEL-8 and PANEL-9 (`docs/smoke-tests.md:276-283`) describe a layout that
   no longer exists, and they still read as live steps. Phase 2b already edits this file, so fold
   them into PANEL-31 to PANEL-35 or mark them superseded with a pointer. Whichever is done, they
   no longer read as live steps.
5. **S3 is approved.** Reword the *Suppress GCD swipe and text* tooltip (`settings/Icons.lua:232`)
   to say *opacity* rather than *alpha* and to write the unit in words (*1.6 seconds*, not *1.6s*)
   (`options-ui-§21`). This is one string, and no path or layout change.
6. **The *Bar* locale key.** Remove it only if no other row, heading or tab still uses `L["Bar"]`
   after the rename. Let the unused-key case in `tests/test_locale.lua` decide, not a grep of
   `settings/Castbar.lua` alone.

No other change is approved. Spells, Profiles, the Units band and the rail stay as they are.
