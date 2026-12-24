# Settings coverage 2026-12-24: inventory

Status: **Phase 1, rulings owed.** Run `PIL-COV-KC` of Ka0sAddonsCommonTasks
`docs/2026-12-24-SETTINGS_RELEASE/00_PLAN.md` (the pilot: LibKa0s and Ka0s KickCD). Written by
`/dev-copilot:wow-settings-coverage` (dev-copilot 2.33.0), read-only on addon code.

- **Standard:** Ka0s WoW Addon Standard **v2.138.0** (2026-12-24), fetched from `master` for this run.
  Parts cited: options-ui-§16, §17, §21 to §34; skinning-§1, §4, §6, §9, §11; savedvariables-§1;
  performance-§9, §13; releasing-§2.B8, B10, B11; anti-patterns #141 to #144.
- **Addon:** KickCD at `feat/2026-12-24-settings-release`, vendoring LibKa0s **v1.140.1**. Clients:
  **retail+forever** (`scripts/roster_clients.py KickCD`). Every surface below exists on both clients;
  where a client differs, the row says so.
- **Owner rulings this run applies** (00_PLAN.md, 2026-12-24): everything configurable except the internal
  geometry of a complex window; look through skin tokens, sizes, positions and what shows as rows;
  defaults keep today; new settings in the profile; rarely used knobs in *Advanced*.
- **Earlier state:** no `docs/settings-coverage/` bundle and no `## Fixed by design` section in
  `docs/settings-panel.md` before this run, so there are no carry-overs and no fired triggers.
- **Issue store:** one open issue, `#2` *Cast bar background animation* (enhancement, `state:triaged`,
  `severity:low`). It asks for a new element (an animated glow texture behind the cast bar), not a change
  to an existing one, so it is not a coverage gap; it is noted beside SC-9. **CurseForge journal:**
  `journal/curseforge/KickCD/` holds releases and downloads only, no comments file.
- **Documented deviations read:** the `options-ui-§15` row (General visibility's own value list) bears
  on SC-8; the `architecture-§5` row (spell-list `enabled` and `category` have no schema row) is why the
  Spells page counts as covered by its own custom body.
- **Completeness check (2026-12-24, before rulings):** a completeness critic read this bundle against the
  code and found six misses, CC-KC-1 to CC-KC-6. Each was verified at the cited lines and folded in: the
  rows marked *(CC)* below, matrix rows G42 to G44, C25 to C28 and B15, and gaps SC-26 to SC-32. One side
  finding came with them (the GCD tooltip, §1.4 item 7).

Per-unit surfaces (icon grid, cast bar, text label) exist once for Target and once for Focus, with the same
rows at `units.target.*` and `units.focus.*` (Focus mirrors Target while *Link to Target* is on). The
inventory lists each element once.

## 1.1 What the player sees

### Surfaces

| # | Surface | Drawn by | Notes |
|---|---|---|---|
| S1 | Icon grid (per unit): a primary interrupt icon and a secondary block | `modules/IconGrid*.lua` | Cooldown swipe, countdown text, charges badge, border, ready glow per icon |
| S2 | Cast bar (per unit) | `modules/Castbar*.lua` | Two stacked status bars (interruptible, non-interruptible) switched by alpha, spark, spell icon, name and time texts, background, border |
| S3 | Text label (per unit) | `modules/UnitLabel.lua` | Identity text on the grid or the cast bar |
| S4 | Icon hover tooltip | `modules/IconGrid_Render.lua:409`, LibKa0s `Tooltip` | The client's spell or item tooltip, placed by the library |
| S5 | Drag handles and the unlocked preview | `modules/IconGrid_Handle.lua`, `modules/Castbar_Handle.lua` over LibKa0s `Widgets.DragHandle` | Library widget; the preview draws a question-mark icon and *KickCD castbar* |
| S6 | Sim strip, sim step panel, debug console, perf panel, launcher tooltip | LibKa0s (`Widgets`, `Sim`, `DebugLog`, `Perf`, `Launcher`) | Library chrome; the LibKa0s pilot run covers its looks |
| S7 | Chat lines | `core/KickCD.lua`, `modules/IconGrid.lua:496` and the slash verbs | Tagged `[KCD]` lines |
| S8 | Settings panel, Spells page list | `settings/Spells*.lua` | A complex window (reorder list, chrome band) |

### Looks, sizes, positions and what shows (from the code)

Discovery: the skill's two greps over tracked `.lua` outside `libs/`, `tests/`, `docs/` (42 look hits,
99 size hits), plus the file-level constants (`core/Constants.lua`, `settings/Spells*.lua`) and the
library spec tables the code passes. Grouped per element:

| Element | Where | Value today | Source | Kind |
|---|---|---|---|---|
| Primary icon size | `modules/IconGrid_Layout.lua:148` | 64 px | profile `icons.primarySize` | size |
| Secondary icon size | `modules/IconGrid_Layout.lua:225` | 0.5 of primary | profile `icons.secondarySize` | size |
| Primary anchor in the block | `modules/IconGrid_Layout.lua:204` | RIGHT_MIDDLE | profile `icons.anchor` | position |
| Gap between icons | `modules/IconGrid_Layout.lua:193` | 0 px | profile `icons.gap` | size |
| Secondary rows, columns, growth, offset | `modules/IconGrid_Layout.lua` | 2, 3, down_right, 0/0 | profile | size, position |
| Grid position | `core/Util.lua:63` | CENTER 0, 120 (Target), 0, 260 (Focus) | profile `units.<u>.anchors.icons`, set by drag | position |
| Grid scale and opacity | `modules/IconGrid.lua:556`, `:559` | 1.0, 1.0 | profile `scale`, `alpha` (Master) | size |
| *(CC)* Countdown and charges text opacity | `modules/IconGrid_Render.lua:356`, `:365` to `:386`; `modules/IconGrid_Ticker.lua:75` to `:80` | follows the icon body: the text layer is a plain child of the button, so it takes the button's *Ready* / *Cooldown opacity* (25% text on a cooling icon at the default 0.25) | derived from profile `icons.cooldownAlpha` | size (opacity) |
| *(CC)* Charge recharge look | `modules/IconGrid_Render.lua:815` to `:820`; `modules/IconGrid_Ticker.lua:66` to `:67` | swipe and countdown drawn over a body kept at *Ready opacity* and untinted (the spell is castable) | literal branch (body from profile `icons.readyAlpha`) | what shows |
| *(CC)* Item stack count | `core/Items.lua:133` | never drawn: an item's state carries `charges = nil`, so the badge stays hidden on a healthstone or potion | literal | what shows |
| Icon zoom (crop) | `modules/IconGrid_Render.lua:909` | 0.10, floored at 0.08 | profile `icons.zoom` | look/size |
| Ready and cooldown opacity | `modules/IconGrid_Render.lua:208` curves | 1.0, 0.25 | profile | size (opacity) |
| Cooldown tint | `modules/IconGrid_Render.lua:240` | 1, 0.4, 0.4 | profile, meaning color (K row) | look |
| GCD swipe and text suppressed | `modules/IconGrid_Render.lua:730` | on | profile `icons.suppressGCDSwipe` | what shows |
| Cooldown swipe drawn | `modules/IconGrid_Render.lua:329` | always drawn while armed | literal (template) | what shows |
| Swipe edge and bling | `modules/IconGrid_Render.lua:335` | both off | literal | what shows |
| Swipe color and darkness | `CooldownFrameTemplate` | the client's | game art | look |
| Icon border | `modules/IconGrid_Render.lua:926` | shown, Blizzard Tooltip, 2 px, black | profile and skin `icon.border` | look/size |
| Countdown text show | `modules/IconGrid_Ticker.lua:90` | on | profile `icons.showCooldownText` | what shows |
| Countdown text font block | `modules/IconGrid_Render.lua:1040` | skin face, 14, From skin flags, skin color and shadow | profile and skin `hud.*` | look/size |
| Countdown text position | `modules/IconGrid_Render.lua:374` | CENTER of the icon, 0, 0 | literal | position |
| Countdown text format | `modules/IconGrid_Ticker.lua:91` | `%.1f` | literal (client limit: secret remaining time) | what shows |
| Charges badge show | `modules/IconGrid_Render.lua:843` | on | profile `icons.showCharges` | what shows |
| Charges badge offsets | `modules/IconGrid_Render.lua:998` | -2, 2 | profile `icons.chargesOffsetX/Y` | position |
| Charges badge anchor corner | `modules/IconGrid_Render.lua:998` | BOTTOMRIGHT | literal | position |
| Charges badge face, color, shadow, flags | `modules/IconGrid_Render.lua:976` | skin `hud.font`, `hud.text`, `hud.shadow`, Font outline | skin | look |
| Charges badge font size | `modules/IconGrid_Render.lua:984` | `NumberFontNormal`'s size, scaled to the skin's HUD face | client font object | size |
| Ready glow trigger, style, color (primary, secondary) | `modules/IconGrid_Render.lua` | never, pixel, skin `kc.glow` | profile and owner token | look/what shows |
| Ready glow style knobs (13 per slot) | `core/Constants.lua` `GLOW_KNOBS` | per knob | profile | size/timing |
| Spell and item icon art | `modules/IconGrid.lua:322` | the game's | game art | look |
| HUD frame strata | `core/Constants.lua` `LAYERS.STRATA.HUD` | MEDIUM | literal | position (layer) |
| HUD frame levels inside the strata | `core/Constants.lua` `LAYERS.LEVEL` | grid 1, cast bar 21, label 25, handle 40 | literal | geometry (layering) |
| Icon tooltip show | `modules/IconGrid_Handle.lua:260` | off | profile `icons.showTooltip` | what shows |
| Icon tooltip placement | `modules/IconGrid_Render.lua:115` | beside the display, else above the icon | LibKa0s `Tooltip.PlaceOr` | position |
| Icon tooltip content | `modules/IconGrid_Render.lua:423` | the client's spell or item tooltip | client | what shows |
| Cast bar width, height, auto-size | `modules/Castbar_Skin.lua:254` | 250, 24, auto on | profile | size |
| *(CC)* Cast bar scale | `modules/Castbar_Frame.lua:234` to `:235` | 1.0: parented to `UIParent`, never `SetScale`d; *Master scale* reaches the grid only (`modules/IconGrid.lua:556`; tooltip `locales/enUS.lua:468`) | literal | size |
| *(CC)* Cast bar whole-bar opacity | `modules/Castbar_Frame.lua:364`, `modules/Castbar.lua:286`, `:783` | 1.0: the fader's resting alpha, the visibility mask's multiplier and the preview's `SetAlpha(1)`; *Master alpha* reaches the grid only (`modules/IconGrid.lua:559`; tooltip `locales/enUS.lua:471`) | literal | size (opacity) |
| *(CC)* Cast bar fill direction | `modules/Castbar.lua:486` to `:492`, `:560` to `:566` | casts fill 0 to total, channels drain total to 0; the unlocked preview (`:775` to `:778`) shows a still half bar | literal | what shows |
| Cast bar anchoring (mode, points, offsets) | `modules/Castbar_Frame.lua:161` | PRIMARY, BOTTOM_LEFT/TOP_LEFT, 0, -1 | profile | position |
| Cast bar free position | `core/Util.lua:63` | CENTER 0, 120 / 0, 260 | profile `anchors.castbar`, set by drag | position |
| Cast bar orientation and growth | `modules/Castbar_Skin.lua` | HORIZONTAL, RIGHT | profile | position |
| Cast bar spell icon size and side | `modules/Castbar_Skin.lua:286` | 24, OFF | profile | size/what shows |
| *(CC)* Cast bar spell icon size cap | `modules/Castbar_Skin.lua:272` to `:275` | capped at the bar's thickness (24 at default height), while the slider runs 0 to 60 (`settings/Castbar.lua:366`); the row's tooltip says so | literal | size |
| Cast bar spell icon crop | `modules/Castbar_Frame.lua:305` | 0.08 (library crop) | literal through `NS.CropIcon` | look |
| Spark show | `modules/Castbar_Skin.lua:303` | on | profile `castbar.showSpark` | what shows |
| Spark size | `modules/Castbar_Skin.lua:314` | bar thickness + 6 by 20 px | literal | size |
| Spark texture | `modules/Castbar_Frame.lua:297` | `UI-CastingBar-Spark` | game art | look |
| Spell name show, position, offsets, truncation | `modules/Castbar_Skin.lua:65` | on, CENTER, 0/0, 0 = no limit | profile | what shows/position |
| Cast time show, position, offsets | `modules/Castbar_Skin.lua:65` | on, CENTER, 0/-20 | profile | what shows/position |
| Cast time format | `modules/Castbar.lua:569` | `%.1f / %.1f` (remaining / total) | literal | what shows |
| Text inset from the bar's end | `core/Constants.lua` `CASTBAR_INSIDE_INSET`, `_OUTSIDE_INSET` | 4 px, 4 px | literal | geometry |
| Cast bar text font block (both texts) | `modules/Castbar_Skin.lua` | skin face, 10, From skin, skin shadow; time color skin `hud.text` | profile and skin | look/size |
| Per-state fill texture, color, opacity | `modules/Castbar_Skin.lua:439` | skin `bar.texture`, yellow / red (meaning, K rows), 1 | profile and skin | look |
| Per-state spell name color | `modules/Castbar.lua:603` | skin `hud.text` | profile and skin | look |
| Per-state background | `modules/Castbar_Skin.lua:431` | skin `bar.bg` | profile and skin | look |
| Per-state border | `modules/Castbar_Skin.lua:91` | shown, skin `icon.border`, 2 px | profile and skin | look/size |
| Label show and text | `modules/UnitLabel.lua` | on, *Target* / *Focus* | profile | what shows |
| Label attach, points, offsets, alignment, rotation | `modules/UnitLabel.lua:153`, `:202` | icons, BOTTOM/TOP, 0/12, CENTER/MIDDLE, 0 | profile | position |
| Label font block | `modules/UnitLabel.lua:121` | skin face, 14, From skin, skin shadow, skin `hud.label` | profile and skin | look/size |
| Drag handle look and size | LibKa0s `Widgets.DragHandle` | library spec | library | look/size |
| Unlocked preview placeholders | `modules/Castbar.lua:759`, `:770` | question-mark icon, *KickCD castbar*, `0.0 / 0.0` | literal (preview content) | what shows |
| Chat prefix and refusal gray | `core/Constants.lua:22`, `:28` | cyan `[KCD]`, gray | literal (K row for the gray) | look |
| Grid truncation warning | `modules/IconGrid.lua:505` | one chat line per class/spec/cap | literal | what shows |
| Spells page row height | `settings/Spells_Rows.lua:436` | 28 px | literal | geometry |
| Spells page column widths | `settings/Spells_Rows.lua:105`, `:178`, `:216`, `:230`, `:359`, `:388` | handle 30x26, icon 28x24, name 238, toggle 40, status 22x24, category 120 | literal | geometry |
| Spells page header heights and gaps | `settings/Spells.lua:69` to `:86` | 40, 44, 12; gaps 6, 3 | literal | geometry |
| Spells page known/not-known marks | `settings/Spells_Rows.lua:50` | ReadyCheck textures | game art | look |

## 1.2 What the addon decides

Discovery: the skill's knob grep (101 hits) read by hand; loop bounds, API constants, indices, migrations,
the simulator's scripted scenarios and the diagnostics dumps dropped.

| Knob | Where | Value today | Unit | Used on | Control today |
|---|---|---|---|---|---|
| Addon on/off | `core/KickCD.lua` | on | | everything | *Enable KickCD* |
| When the HUD shows | `modules/IconGrid_Visibility.lua:70` | when the tracked unit casts an interruptible spell | mode | grid show (`hot`: cast events) | *General visibility*, one value for both units |
| Per-unit on/off | `core/Units.lua:33` | on, on | | grid, bar, label | *Enable this unit* |
| Focus mirrors Target | `core/Units.lua` | on | | Focus look | *Link to Target* |
| Lock | `core/KickCD.lua` | off | | drag, preview, tooltip | *Lock frame* |
| Tracked spells, order, enable, category | `db.profile.spells` | the seeds | list | grid content | Spells page (custom body) |
| Uncastable spells left out | `modules/IconGrid.lua:373` | always | | grid content | none |
| *(CC)* Items not carried or equipped left out | `modules/IconGrid.lua:285`, `core/Items.lua:72` to `:74` | always (count 0 and not equipped hides the icon) | | grid content | none |
| GCD threshold | `core/Constants.lua` `GCD_UPPER` | 1.6 | seconds | curves (`hot`: ticker) | none |
| Countdown ticker interval | `modules/IconGrid_Ticker.lua:225` | 0.1 | seconds | countdown, alpha, tint (`hot`) | none |
| Unlocked view ignores visibility | `modules/IconGrid_Visibility.lua` | always | | preview | none (preview-mode) |
| Tooltip only while locked | `modules/IconGrid_Handle.lua:283` | always | | hover | none |
| Cast bar hides the moment a cast ends | `modules/Castbar.lua:726` | 0 s hold | seconds | cast end | none |
| Simulator pacing | `modules/SimDrivers.lua` | 1 | seconds | `/kcd sim` | *Simulation step delay (seconds)* |
| Window and display fades | LibKa0s fader | on, 0.2, 0.2 | seconds | every show and hide | *Window* tab |
| Minimap button | LibDBIcon | shown | | launcher | *Minimap button* |
| Grid truncation warning | `modules/IconGrid.lua:496` | once per class/spec/cap | | layout | none |
| Sound or output target | none | KickCD plays no sound and sends no chat message to others | | | n/a |

## 1.4 The settings already there (side findings, left alone)

options-ui-§26 to §30 bind only settings added after v2.138.0, so for these existing rows these are notes
for the panel review (`/dev-copilot:wow-settings-review`), not findings:

1. **Opacity rows read as fractions.** *Ready opacity*, *Cooldown opacity* (`settings/Icons.lua:199`, `:207`)
   and each state's *Bar opacity* show `0.25` style readouts; the glossary's Opacity entry (options-ui-§33)
   uses a percent readout (`isPercent`), as *Master opacity* does.
2. **Glossary words.** *Gap (px)* (`settings/Icons.lua:119`) is a *Not* form of Spacing (options-ui-§33);
   *Icon zoom* has no glossary entry; *Texture* alone appears as a label in a composed or hand-built row and
   should name its object.
3. **No "Default: <value>." sentence** on the host's hand-built rows (options-ui-§32 item 4). The composed rows
   get it from the library.
4. **No smoke row per existing setting** in the form options-ui-§28 now asks of a new one; the existing smoke
   checks cover behaviors, not every row.
5. **Hot-path reads are already cached.** The ticker reads `cfgOf(self)` (the unit's resolved config table on
   the icon) and the cast bar's `OnUpdate` reads `current.showTime`, set at cast start. Nothing walks
   `self.db.profile` per tick. No finding.
6. **Scope.** Every row is profile-scoped except the composed session rows (`state.debugConsole`, `state.sim`)
   and the global `global.minimap.shown`, each with its standard-given reason. No finding.
7. **The GCD tooltip contradicts the code** (completeness check). *Suppress GCD swipe and text*'s tooltip
   (`locales/enUS.lua:544`) says it hides the swipe and text "during the global cooldown period (1.6 seconds
   remaining or less)". The code keys off the cooldown's **total** length (`evaluateByTotal`,
   `modules/IconGrid_Render.lua:716`; the curves at `:194` to `:197` and `:234` to `:237`): a cooldown whose
   total is 1.6 s or less is hidden from start to end, and a real cooldown's last 1.6 s is not hidden. The
   *remaining* reading is true only on a client without `EvaluateTotalDuration`, where the code falls back
   to remaining (`:720`). A wording fix for the panel review, not a coverage gap.
   Beside it: *Master scale* and *Master opacity* show the composer's tooltips, "the whole addon's display"
   (`libs/LibKa0s/OptionsComposeMaster.lua:202`, `:208`), but reach the grid only; the cast bar follows
   neither (SC-26). The grid-only locale strings at `locales/enUS.lua:468`, `:471` are not what the panel
   draws.
8. **Spell icon size slider runs past its cap** (completeness check, CC-KC-6). *Icon size (px)* offers 0 to
   60 (`settings/Castbar.lua:366`), but the drawn size stops at the bar's thickness
   (`modules/Castbar_Skin.lua:272` to `:275`), so at the default 24 px height 25 to 60 change nothing. The
   tooltip states the cap. For the panel review: a max that follows *Cast bar height (px)* (or width, when
   vertical), or a readout that shows the drawn size.

## 1.6 The baseline

Run once, output in the session scratchpad, nothing written to the repo:

| Check | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 191 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 2116 passed, 0 failed, 1 skipped (2117) |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 2106 passed, 0 failed, 11 skipped (2117) |
| `ka0s-bounded lua tests/perf.lua` | 56 budget checks, 0 over their ceilings (factor 2) |

The baseline is green, so Phase 2 does not wait on it.
