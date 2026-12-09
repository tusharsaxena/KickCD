# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework` for Ka0s KickCD, checked against Ka0s WoW Addon
Standard **v2.128.0** and LibKa0s **v1.129.0**. The evidence is in `01_INVENTORY.md`. No addon code
is changed in this phase.

**Scope.** This is a small proposal. Item 020 (2026-10-24) already reorganized every page. The
Units page with its band, rail and strip is sound, and so are the four sub-pages. What remains is
one MUST break that came in after item 020 (D1), one cast bar subject whose two halves sit on
different tabs (D3, D4), two naming questions for the owner (D5, D7), and two places where the
standard cannot be satisfied as written (D2, D8). Those two are filed upstream and not worked
around here.

## 1. What is confusing now

| # | Row(s) | Tab now | What the player meets |
|---|---|---|---|
| D1 | `sim.stepDelay` (row 20) and the eight `skin.*` rows (12–19) | General: `Master controls \| Skin \| Simulator` | Skin is drawn between the addon-wide tabs and the addon's own Simulator tab. In every other adopted Ka0s addon, Skin is the last tab on the page (`skinning-§3`). |
| D3 | `castbar.showName` (row 179), `interruptible.nameTextColor` (205), `uninterruptible.nameTextColor` (223) | Cast bar > Text > Spell name, and the color on Interruptible / Non-interruptible > Spell name | Text holds every spell-name control except its color. The font block there offers only *Cast time color*, and nothing points to the state tabs. |
| D4 | The four blocks on each state tab (rows 197–232) | Cast bar > Interruptible / Non-interruptible | The blocks read `Bar \| Background \| Spell name \| Border`, so the text color sits between two backdrop blocks. The house order puts Fill, then Font, then Background, then Border, and calls the first block *Fill*. |
| D5 | Rows 43–56 | Icons > Annotations | Someone looking for the cooldown numbers will not think of "Annotations". |
| D7 | `label.style.color` (row 313) | Text label > Font | Labeled *Label color*, where every other single-text font block in the collection reads *Font color*. |

D2 (Simulator is a one-row tab), D6 (a one-row *Tooltip* subsection) and D8 (*Text label > Font*
against the *Text* naming) are recorded in `01_INVENTORY.md` (*1.3 Diagnosis*). None of them can be cleared
without D5's answer or an upstream ruling.

## 2. The proposed layout

Only `group`, `subgroup` and declaration order move. **No schema path moves**, so stored values and
profiles need no migration (`savedvariables`). Page keys are unchanged.

### General page (key `general`)

| Tab, in strip order | Rows | Change |
|---|---|---|
| Master controls | rows 1–8, plus the reset pair | stays (`options-ui-§15`) |
| **Simulator** | `sim.stepDelay` | **moves ahead of Skin.** The row block at `settings/General.lua:350-358` is declared before the skin rows at `:303-345`. |
| **Skin** (key `Appearance`) | rows 12–19, drawn by `O.AppearanceTab` | **is now last** (`skinning-§3`) |
| (Units, not drawn) | rows 9–11, `skipRender`, drawn by the Units band | stays (`untabbedSkipRender`) |

The Defaults tooltip (`settings/General.lua:401`) still names *Master controls and Simulator*, and
what it resets is unchanged. Only the order moves. The file's header comment changes from *TWO
tabs* to the three it has.

### Units page (key `grid`)

**Icons:** `Size and layout | Appearance | Annotations | Ready glow`. No row moves. The tab name
depends on open decision Q1 (*8. Open decisions*).

**Cast bar:** `General | Size and position | Text | Interruptible | Non-interruptible`. No tab
changes. Inside each state tab:

| Subsection, new order | Rows (Interruptible; Non-interruptible mirrors) | Change |
|---|---|---|
| **Fill** | Bar texture \| Bar opacity, Bar color \| Use class color, Use the skin's texture | **renamed from *Bar*** (`options-ui-§16`, *One tab per styled surface*) |
| **Spell name** | Spell name color \| Use class color, Use the skin's color | **moves up, ahead of Background** (`options-ui-§16`, *Block order*: Font before Background) |
| Background | Background color \| Use class color, Use the skin's color | stays |
| Border | Show border, Border style \| Border thickness (px), Border color \| Use class color, the two skin companions | stays |

On **Text > Spell name**, *Show spell name* keeps its place. Its tooltip gains one sentence saying
where the color is set (D3). The proposed wording is *"Display the cast spell's name on the bar.
Its color is set for each cast state, under Spell name on the Interruptible and Non-interruptible
tabs."* That keeps the per-state color where the code reads it, and the player is told where to
look.

**Text label:** `General | Placement | Font`. No row moves. The tab name stays *Font* (D8 is
filed upstream). The color row's label depends on open decision Q2.

### Spells and Profiles

Unchanged.

## 3. Why it stays inside the standard

| Check | Section | Result |
|---|---|---|
| Landing page | `options-ui-§5` | Not touched. |
| General page and its first tab | `options-ui-§15`, anti-pattern #68 | Master controls stays first and composed. No row is added to the set, and Simulator is not made an extra (`options-ui-§15`: "a simulator or developer knob is never an extra"). |
| Keybindings tab | `options-ui-§20`, anti-pattern #98 | Not applicable: KickCD ships no `Bindings.xml`. |
| Skin tab | `skinning-§3` | **Fixed by this proposal**: Skin goes last on a page with no Keybindings tab. Its words stay the library's. |
| Profiles page | `options-ui-§3` | Not touched. |
| Tab strip | `options-ui-§13`, anti-pattern #69 | Every row keeps a `group`. General has three labels. Each rail entry has at most five against the ceiling of six. Defaults stays page-wide (the register's `options-ui-§13` row is unchanged), and tab state stays session-only. The one-row Simulator tab still misses the two-line SHOULD. That is D2, filed upstream. |
| Subsection headings | `options-ui-§7`, anti-pattern #71 | Each subgroup stays contiguous. The moved *Spell name* block is one composer call, declared whole. No subsection restates its tab: *Fill* under *Interruptible* does not. The one-row *Tooltip* subsection is unchanged (D6). |
| Sub-page count | `options-ui-§4` | Four sub-pages, General · Units · Spells · Profiles. No page is added. |
| Labels | `options-ui-§21` | The new tooltip sentence names tabs and subsections by their on-screen labels. *Fill* is sentence case. If Q2 is taken, *Font color* restores `options-ui-§16`'s canonical label. |
| Hidden sections | `options-ui-§22` | Not touched. The `shownWhen` keys on Ready glow and Cast bar > Position are unchanged. |
| Class-color companions | `options-ui-§17` | Every swatch keeps its companion directly to its right. The moved *Spell name* block takes its companion with it. |
| Reorder lists | `options-ui-§18`, anti-pattern #75 | Spells reorder is not touched. |
| Composed groups | `options-ui-§16`, anti-pattern #73 | Every block stays composed. The subgroup rename is an argument to the composer call. |
| Test mode and Sim mode | `preview-mode`, `options-ui-§15` | Not touched: `lockIsPreview`, and *Sim mode* sits beside *Lock frame*. |
| Default keys | `launcher` | Not applicable (no bindings). |
| Defaults | `savedvariables` | No path, default or `SCHEMA_VERSION` changes. |
| Case inventory and badge | `testing-§5` | Regenerated if the case count moves (one new strip-order case per changed page, see *5. What Phase 2b would add to the tests*). |
| Doc homes | `documentation-§3` | `docs/settings-panel.md`, `docs/smoke-tests.md` and `docs/testing.md` change. `docs/schema.md` changes only if Q2 is taken (it names labels). |

No proposed change deviates. **No register row is needed** unless the owner picks Q1 (a).

## 4. Trade-offs

- **Two state tabs, not one *Bar* tab.** `options-ui-§16` (*One tab per styled surface*, SHOULD)
  would fold the cast bar's look into one *Bar* tab with Fill, Background and Border. KickCD styles
  two looks of the one surface, one per cast state, and each look is a full set. One tab would
  carry every heading twice and about 36 rows. **Choice:** keep the two state tabs, and take the
  part of the rule that still applies, the *Fill* name and the block order. This was the layout
  item 020 kept, and it is unchanged here.
- **Spell name color: move it or point to it.** Moving the two state colors onto Text would put
  every spell-name control in one place. But they would sit far from the bar colors they are
  matched against, and the Text tab's composed font block can carry only one color row.
  **Choice:** leave them on the state tabs, where the code switches them per state through one
  curve (`modules/Castbar.lua`'s `ApplyState`), and add the pointer on Text.
- **Defaults blast radius.** Nothing moves between pages, so no Defaults button gains or loses a
  row. General's tooltip still names Simulator, and the Units page's tooltip is unchanged.
- **Cross-addon consistency.** Simulator ahead of Skin matches the order the standard prescribes
  for every adopted addon. It also matches the shape AbsorbTracker and DpsRace, the two other
  addons with the same `sim.stepDelay` row, owe under `skinning-§3`. Their order was not checked
  from this repo.
- **Library-owned words.** None change. The Skin tab's label and rows, the Master controls words
  and the composers' labels stay the library's. Q2 changes the color label by dropping the host's
  `labels` override, which hands the label back to the composer. It does not add an override.
- **Tabs against subsections.** No tab is added or split.
- **Test churn.** These cases pin the layout and move with it:
  - `tests/test_schema.lua`: the General strip and counts (`:279`), the `SUBSECTIONS` table
    (`:297-306`), and `TAB_SINGLE_SUBJECT`'s Simulator reason (`:960`), which is unchanged.
  - `tests/test_options_panel_degraded.lua:195-207`: the three-tab General case's comment.
  - `tests/test_locale.lua`: the unused-key case. *Bar* goes unused once the subgroup is *Fill*,
    and *Label color* goes unused if Q2 is taken. Both keys are removed in the same change.

  The thing to check is a case that only ever exercised the first tab. No case reads the
  Simulator tab by position, so none is expected to break that way. The Phase 2b gate confirms it.
- **Smoke records.**
  - **PANEL-31** (`docs/smoke-tests.md:370`) already describes two tabs and is stale. It is the
    row for the General layout, so it is rewritten for `Master controls | Simulator | Skin` and
    owes a new sign-off.
  - **PANEL-34** is the Cast bar layout row. Its state-tab line becomes `Fill`, `Spell name`,
    `Background`, `Border`, and it owes a new sign-off.
  - If Q1 (b) or (c) is taken, **PANEL-33** and the Icons rail tooltip change. The step paths in
    the GRID rows that say *Annotations →* (`docs/smoke-tests.md:608` and `:629`) change too, and
    those rows keep their sign-offs.
  - If Q2 is taken, **PANEL-35** gains *Font color* and owes a sign-off.

## 5. What Phase 2b would add to the tests

- A case pinning General's strip order, `Master controls | Simulator | Skin`. `-- red under:` the
  Simulator row declared after the skin rows.
- The `SUBSECTIONS` entries for both state tabs become `Fill`, `Spell name`, `Background`,
  `Border`. That is already an order pin, `-- red under:` the Spell name block declared after
  Background.
- A case pinning the *Show spell name* tooltip's pointer: it names both state tabs by their labels.

## 6. Side findings (reported, changed only on the owner's word)

| # | Where | What | Section |
|---|---|---|---|
| S1 | `settings/General.lua:1-7` | The header says *TWO tabs*, but there are three since R3-SIM-KC. Phase 2b rewrites it with D1 in any case. | `documentation-§5` |
| S2 | `docs/smoke-tests.md:276-283` (PANEL-8, PANEL-9) | These still describe the pre-item-020 layout: `General → Master controls \| Units`, the old Grid tabs, and `Icon`, `Font`, `Charges` under Annotations. PANEL-31 to PANEL-35 supersede them, but they still read as live steps. | `testing-§6` |
| S3 | `settings/Icons.lua:231-233` | The *Suppress GCD swipe and text* tooltip says "ready alpha/tint" and "1.6s". `options-ui-§21` says opacity, and it writes units in words. | `options-ui-§21` |
| S4 | `settings/Label.lua:213`, `:218` | D7. This is a label against a MUST, which is why it is asked as Q2 rather than left as a side note. | `options-ui-§16` |

## 7. Upstream (gap ledger rows written)

- **Standard:** a lone simulator pacing row has no compliant home on a General page with no other
  schema tab (`options-ui-§13` against `options-ui-§21` and `options-ui-§15`) (D2).
- **Standard:** on a surface that is itself a text (a label entry), the *Text* tab name of
  `options-ui-§16` does not hold the text's own content row (D8).
- **Library:** `collectTabs` gives a host tab keyed by a group that group's slot, so
  `O.AppearanceTab` cannot keep Skin last by itself once a later group is declared. `before` is
  ignored for it (`libs/LibKa0s/OptionsTabbed.lua:83-113`). D1 is fixed here by declaration order
  alone.

## 8. Open decisions

- **Q1. Icons > *Annotations*.** `options-ui-§16`'s MUST bullet names a tab that styles a
  surface's text *Text*. You declined `KIC-L15` (*Text and tooltip*) on 2026-10-24.
  (a) Keep *Annotations* and ratify a register row against `options-ui-§16`.
  (b) Rename it *Text and tooltip*, keeping the three subsections.
  (c) Rename it *Text* and move *Show tooltip on hover* elsewhere. Every other Icons tab is about
  how the icon looks, so it would sit badly anywhere.
  **Recommendation: (b).** It says what the tab holds, it satisfies the rule's intent, and a
  register row for a tab name is a weak deviation.
- **Q2. Text label's *Label color*.** (a) Drop the `labels` override so the row reads *Font color*,
  as `options-ui-§16` requires. (b) Keep *Label color* and ratify a register row.
  **Recommendation: (a).**

Everything else above is decided: D1, D3 and D4 are taken, and D2, D6 and D8 are left for upstream.
