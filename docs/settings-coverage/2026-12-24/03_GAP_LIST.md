# Settings coverage 2026-12-24: gap list

Status: **Phase 2a, rulings owed.** One row per `—` cell of 02_COVERAGE.md (32 items over 34 cells; SC-26 to
SC-32 came from the completeness check, CC-KC-1 to CC-KC-6, before any ruling). No
register row has a fired trigger (there is no register yet) and no earlier bundle exists, so there are no
re-opened rows and no carry-overs.

**Ruling asked of the owner for each item:** **build**, **fixed** (a register row) or **later** (with the
reason). Rulings go in `06_PLAN.md`; nothing is built before them.

## Summary

| ID | Priority | Element | Recommended | Control in one line |
|---|---|---|---|---|
| SC-1 | P2 | Countdown text position (G26) | **build** | two sliders *Cooldown text X offset (px)*, *Cooldown text Y offset (px)*, -32 to 32, step 1, default 0, Icons > Annotations > Cooldown text |
| SC-2 | P2 | Charges badge font size (G32) | **build** | the composed Font block (`H.FontGroup`, every companion on), Icons > Annotations > Charges; size defaults to today's `NumberFontNormal` size |
| SC-3 | P2 | Cast time format (C14) | **build** | dropdown *Cast time format*: *Remaining / total* (default) or *Remaining*, Cast bar > Text > Cast time |
| SC-4 | P2 | Cooldown swipe drawn (G17) | **build** | checkbox *Show cooldown swipe*, default on, Icons > Appearance > States |
| SC-5 | P3 | Typed X/Y position for the grid (G9) and the free cast bar (C5) | **build** | *X position (px)*, *Y position (px)* over the stored `anchors.*.x/y`, Icons > Size and layout > Position and Cast bar > Size and position > Position (Free only) |
| SC-6 | P3 | HUD frame strata (G38) | **build**, `rework` | dropdown *Frame strata*, BACKGROUND to HIGH, default MEDIUM, one row for the whole HUD, General > Advanced (a new tab) |
| SC-7 | P3 | Charges badge anchor corner (G30) | **later** | (dropdown *Charges anchor point*, default Bottom right) |
| SC-8 | P3 | When the HUD shows, per unit (B3) | **later**, `rework` | (a per-unit *Visibility* subsection) |
| SC-9 | P3 | Cast bar hold after a cast ends (C24) | **later** | (slider *Hold after a cast ends (seconds)*, default 0) |
| SC-10 | P3 | Countdown text format `%.1f` (G27) | **fixed** | register: client limit |
| SC-11 | P3 | Swipe edge and bling off (G18) | **fixed** | register: a setting would draw over the countdown and the glow |
| SC-12 | P3 | Countdown ticker interval 0.1 s (G40) | **fixed** | register: no player meaning beyond the one-decimal readout |
| SC-13 | P3 | GCD threshold 1.6 s (G41) | **fixed** | register: tied to the client's 1.5 s GCD ceiling |
| SC-14 | P2 | Icon tooltip placement (T3) | **fixed** | register: the library's placement, shared by the collection |
| SC-15 | P3 | Cast bar spark size (C10) | **fixed** | register: game art sized to the bar |
| SC-16 | P3 | Cast bar text inset 4 px (C15) | **fixed** | register: the text offset rows already move the text |
| SC-17 | P3 | Cast bar spell icon crop 0.08 (C8) | **fixed** | register: skinning-§11's crop |
| SC-18 | P3 | HUD frame levels inside the strata (G39) | **fixed** | register: a setting would break the band order |
| SC-19 | P3 | Grid truncation warning in chat (B14) | **fixed** | register: an error report, not a notice |
| SC-20 | P3 | Uncastable spells left out of the grid (B8) | **fixed** | register: an uncastable interrupt has no ready state |
| SC-21 | P3 | Unlocked view ignores the visibility mode (B9) | **fixed** | register: it is the preview (preview-mode) |
| SC-22 | P3 | Icon tooltip only while locked (T2) | **fixed** | register: the unlocked grid takes the mouse for dragging |
| SC-23 | P3 | Spells page row height 28 px (P1) | **fixed** | register: complex window geometry |
| SC-24 | P3 | Spells page column widths (P2) | **fixed** | register: complex window geometry |
| SC-25 | P3 | Spells page header heights and gaps (P3) | **fixed** | register: complex window geometry |
| SC-26 | P2 | Cast bar scale and whole-bar opacity (C25, C26) | **build** | slider *Cast bar scale*, 0.5 to 2.0, step 0.05, default 1.0, and slider *Cast bar opacity*, 0 to 100%, step 5, default 100%, Cast bar > Size and position > Size |
| SC-27 | P2 | Countdown and charges text dim with the icon (G42) | **build** | checkbox *Dim text with the icon*, default on, Icons > Appearance > States |
| SC-28 | P3 | Charge recharge look (G43) | **fixed** | register: the spell is castable, so the body stays ready; swipe and text follow SC-4 and *Show cooldown text* |
| SC-29 | P3 | Cast bar fill direction, channels drain (C27) | **fixed** | register: the client's own cast bar convention |
| SC-30 | P3 | Items not carried or equipped left out (B15) | **fixed** | register: an item the player does not have cannot be used |
| SC-31 | P3 | Item stack count never drawn (G44) | **later** | (checkbox *Show item count*, default off, Icons > Annotations > Charges) |
| SC-32 | P3 | Cast bar spell icon size capped at the bar's thickness (C28) | **fixed** | register: the icon never overflows the bar; the slider's range is a panel-review note |

**By priority:** P1 0, P2 7 (SC-1 to SC-4, SC-14, SC-26, SC-27), P3 25. **By recommendation:** build 8,
later 4, fixed 20.

No P1: the one open issue (`#2`, *Cast bar background animation*) asks for a new element, not a change to
an existing one, and the CurseForge journal has no comments for KickCD.

## Build items

### SC-1: Countdown text position

| Field | Holds |
|---|---|
| Element | The cooldown countdown on each icon sits dead center with no way to move it. `modules/IconGrid_Render.lua:374` (`cdText:SetPoint("CENTER", btn, "CENTER", 0, 0)`). |
| Kind | `row` (position) |
| Control | two sliders on one line |
| Label | *Cooldown text X offset (px)*, *Cooldown text Y offset (px)*, the object first, as *Charges X offset (px)* is (options-ui-§21, glossary *Anchor*, options-ui-§33). Tooltips: 'Horizontal offset from the icon's center, in pixels. Default: 0 px. Needs Show cooldown text.' and the vertical form. |
| Default | 0 and 0, exactly today's literal (options-ui-§26) |
| Range and units | -32 to 32, step 1, px (the charges offsets' range, and `CHARGES_OFFSET_LIMIT`'s clamp shape for a hand-edited value) |
| Scope | profile, per unit: `units.<u>.icons.cooldownTextOffsetX`, `...OffsetY` |
| Placement | Units > Icons > Annotations > **Cooldown text**, after the composed Font block (options-ui-§16 lets rows of the same kind follow the block). The section goes from 10 to 12 rows (at the ceiling); the tab keeps 3 sections. |
| Hot path | no: applied in `Icon:ApplyTextConfig` on a config change, never per tick |
| Apply | live (the config pass re-anchors every pooled icon) |
| Stored key | new (additive, no schema step) |
| Test | `tests/test_icongrid_render.lua`: *cooldown text offset: the default anchors CENTER 0,0 as before*; *a set offset reaches SetPoint on every pooled icon*; *`/kcd set` clamps to -32..32*. Red under: the anchor left as the literal. |
| Smoke | Set *Cooldown text X offset (px)* to 10 and Y to -10 on Target: the countdown moves right and down on every icon, at once. Back to 0/0: it sits exactly where it did before. |
| Clients | Retail and Forever |
| Follow-ups | test-sim: the sim's cooldown scenario should show the countdown so an offset can be judged (`/dev-copilot:wow-test-sim-mode-data`). |

### SC-2: Charges badge font

| Field | Holds |
|---|---|
| Element | The charges number on a multi-charge interrupt has no size control; it draws at `NumberFontNormal`'s size. `modules/IconGrid_Render.lua:976` to `:991` (`applyChargesFont`). |
| Kind | `row` for the size; the look (face, color, shadow, flags) already follows the skin (`T:hud.font`, `hud.text`, `hud.shadow`, Font outline) and keeps doing so through the companions |
| Control | the **whole composed Font block**, `H.FontGroup{ fromSkin = true, ... }` (options-ui-§16 *Every font setting is the whole block*). A size row alone is not allowed here: §16's size-only carve-out is for text drawn in a host frame's face, and the badge is the addon's own text. |
| Label | the composer's: *Font*, *Font size*, *Font color*, *Use class color*, *Font flags*, *Font shadow*, with the companions *Use the skin's font*, *Use the skin's color*, *Use the skin's shadow*; the composer's `needs = "Show charges"` tail |
| Default | today, exactly: face companion on (`hud.font`), color companion on (`hud.text`), shadow companion on (`hud.shadow`), flags *From skin*, class color off, and **size = the size `NumberFontNormal` reports at load** on each client (the value `applyChargesFont` reads today), still scaled by `NS.SkinHudSize` while the face follows the skin. The stored swatch defaults to white and the shadow to off, which nothing draws while their companions are on. |
| Range and units | the composer's font size range |
| Scope | profile, per unit: `units.<u>.icons.chargesFont`, `chargesFontFromSkin`, `chargesSize`, `chargesFlags`, `chargesColor`, `chargesColorFromSkin`, `useClassColorCharges` (`classColorSource = "player"`: the badge counts the player's own charges), `chargesShadow`, `chargesShadowFromSkin` |
| Placement | Units > Icons > Annotations > **Charges**, after *Show charges* and the two offsets (show toggle leads, options-ui-§16). The section goes from 3 to 12 rows (at the ceiling). |
| Hot path | no: applied on config, skin and profile change (`ApplyTextConfig`), never on the charge-count paint |
| Apply | live |
| Stored key | new (additive). The `chargesSize` default is computed once at file load from the client's font object, so the AceDB default and the row's default are one value; the build checks the composer takes a computed number (it is a plain number at declaration time). |
| Test | `tests/test_icongrid_render.lua`: *charges font: defaults draw the template's size and the skin's face, color, shadow and flags as before*; *a set size reaches chargesText*; *turning the face companion off draws the stored face*. `tests/skin_facts.lua`: the charges badge stays a `Kit.skinSwitch` surface. Red under: the size still read off `NumberFontNormal` at draw time. |
| Smoke | On a two-charge interrupt, set *Font size* under Charges to 20: the badge grows at once, on both units' grids. Pick another skin: the badge's face and color move with it. *Defaults* on the page: the badge looks exactly as before. |
| Clients | Retail and Forever (the default differs per client only if the two clients' `NumberFontNormal` sizes differ, which is the point of reading it) |
| Follow-ups | test-sim: a sim scenario with a charge spell so the badge can be judged at both ends of the size range. |

### SC-3: Cast time format

| Field | Holds |
|---|---|
| Element | The cast time always reads *remaining / total* (`2.1 / 3.0`). `modules/Castbar.lua:569` (`"%.1f / %.1f"`). |
| Kind | `row` (what shows) |
| Control | dropdown |
| Label | *Cast time format*. Entries: *Remaining / total* (`2.1 / 3.0`), *Remaining* (`2.1`). Tooltip: 'What the cast time shows. Default: Remaining / total. Needs Show cast time.' plus the Enable-cast-bar tail the tab's rows carry. |
| Default | *Remaining / total*, today's format string exactly |
| Range and units | the two entries |
| Scope | profile, per unit: `units.<u>.castbar.timeFormat` (`"remaining_total"`, `"remaining"`) |
| Placement | Units > Cast bar > Text > **Cast time**, after *Show cast time*. One row; the section stays well under 12. |
| Hot path | **hot**: the cast bar's `OnUpdate` formats the time every frame. Cache plan: resolve the format string once into `current.timeFmt` at `Castbar:Start` (beside `current.showTime`, which is cached the same way) and in `OnConfigChanged` for a running cast; `OnUpdate` reads the field. Every route (profile switch, copy from Target, *Reset all settings*, page Defaults, `/kcd set`) reaches `OnConfigChanged` or `OnProfileChanged`, which already refresh `current.showTime`. Offline, the `castStart` scenario (`tests/perf.lua`) measures the start path where the string is cached; the per-frame half is the in-game probe's `castTick`. The change touches `OnUpdate`, so the release after it owes a fresh in-game capture (releasing-§2.B11). |
| Apply | live (a running cast switches format on the next frame) |
| Stored key | new (additive) |
| Test | `tests/test_castbar.lua`: *cast time: the default formats "%.1f / %.1f" as before*; *Remaining formats "%.1f"*; *the format is read off current, not the profile, inside OnUpdate*; *a profile switch mid-cast refreshes it*. Red under: the literal kept in `onUpdate`. |
| Smoke | On a target dummy cast, pick *Remaining*: the time reads `2.1`, not `2.1 / 3.0`, from the next frame. Back to *Remaining / total*: it reads exactly as before. |
| Clients | Retail and Forever. The format string is chosen before the call, never from the (secret on Retail) remaining value, so it is legal under the secret-value rules (`docs/midnight-quirks.md`). |
| Follow-ups | test-sim: the unlocked preview's `0.0 / 0.0` placeholder (`modules/Castbar.lua:770`) follows the format (`0.0` under *Remaining*). |

### SC-4: Show cooldown swipe

| Field | Holds |
|---|---|
| Element | The radial cooldown swipe always draws while an interrupt is on cooldown. `modules/IconGrid_Render.lua:329` (`CooldownFrameTemplate`; only `suppressGCDSwipe` gates it, for the GCD). |
| Kind | `row` (what shows) |
| Control | checkbox |
| Label | *Show cooldown swipe*. Tooltip: 'Show the radial swipe over an icon while its spell is on cooldown. While it is off, the cooldown opacity, tint and text still show the cooldown. Default: on.' |
| Default | on (today: always drawn) |
| Range and units | boolean |
| Scope | profile, per unit: `units.<u>.icons.showCooldownSwipe` |
| Placement | Units > Icons > Appearance > **States**, after *Cooldown opacity* (the other rows that say how a cooldown looks). States goes up by one row, under 12. |
| Hot path | no: `SetDrawSwipe` is a property set on each pooled cooldown frame on a config change and on acquire; the state work and the ticker do not read it |
| Apply | live |
| Stored key | new (additive) |
| Test | `tests/test_icongrid_render.lua`: *swipe: default draws the swipe as before*; *off calls SetDrawSwipe(false) on every pooled icon, including one acquired later*; *GCD suppression still applies with the swipe on*. Red under: no SetDrawSwipe call. |
| Smoke | Untick *Show cooldown swipe* and kick: the icon dims and tints, the countdown runs, and no swipe draws. Tick it: the swipe draws exactly as before. |
| Clients | Retail and Forever |
| Follow-ups | none |

### SC-5: Typed X/Y position for the grid and the free cast bar

| Field | Holds |
|---|---|
| Element | The grid, and the cast bar while *Anchor mode* is Free, are placed by drag only; there is no way to type an exact position. `core/Util.lua:63` reads `units.<u>.anchors.icons` / `.castbar`. |
| Kind | `row` (position) |
| Control | two sliders on one line, per display |
| Label | *X position (px)*, *Y position (px)* (options-ui-§21, glossary *Position*). Tooltips: 'Where the icon grid sits, in pixels from its anchor point on the screen. Dragging the grid sets it too. Default: 0 px.' (Y: 120 for Target, 260 for Focus), and the cast bar's form. |
| Default | the stored defaults exactly: x 0, y 120 (Target) and 260 (Focus), for both displays (`defaults/Profile.lua`) |
| Range and units | -2000 to 2000, step 1, px (covers a 4K screen at scale 1 either side of center) |
| Scope | profile, per unit, at the **existing** keys `units.<u>.anchors.icons.x/y` and `units.<u>.anchors.castbar.x/y` |
| Placement | Units > Icons > Size and layout > **Position** (a new third subsection; the tab goes from 2 to 3 sections). Units > Cast bar > Size and position > **Position**, `shownWhen` *Anchor mode* = Free (options-ui-§22), so the subsection never shows more than 5 rows at once. Both rows are `alwaysPerUnit`: anchors are per unit even while Focus is linked (`core/Units.lua:10`). |
| Hot path | no |
| Apply | live: the write re-anchors through `Util.ApplyAnchor`; a drag refreshes the on-screen page (options-ui-§11) |
| Stored key | existing keys gain a row, no move, no schema step |
| Test | `tests/test_grid.lua` / `tests/test_castbar_frame.lua`: *position rows: defaults read the stored anchor as before*; *a set X reaches SetPoint*; *a drag writes the same key the row reads*; *the cast bar rows hide while Anchored*. Red under: no row at the path. |
| Smoke | Type *X position (px)* 200 for Target's grid: it jumps 200 px right. Drag it: the slider follows when the panel is open. *Reset position*: both go back. |
| Clients | Retail and Forever |
| Follow-ups | none |

### SC-6: HUD frame strata

| Field | Holds |
|---|---|
| Element | Every HUD frame draws in MEDIUM strata, fixed. `core/Constants.lua` `LAYERS.STRATA.HUD`, read at `modules/IconGrid.lua:606` and `modules/Castbar_Frame.lua:237`; the label is reparented to the grid (`modules/UnitLabel.lua:145`) and takes its strata. |
| Kind | `row` (layer) |
| Control | dropdown, frame-layering-§1's player-chosen strata set, `O.StrataTooltip(values)` as its tooltip (options-ui-§16 *A strata row*) |
| Label | *Frame strata* |
| Default | MEDIUM, today's literal |
| Range and units | BACKGROUND, LOW, MEDIUM, HIGH |
| Scope | profile, addon-wide: `general.strata`. One row for all three displays, because the cast bar's band is placed over the grid's and the label over both (frame-layering-§3, KIC-Z05); a strata per display could put a grid over its own cast bar. |
| Placement | **`rework`**: General > **Advanced**, a new tab between *Simulator* and *Window* (options-ui-§30). Handed to `/dev-copilot:wow-settings-rework` for the tab; if the owner prefers no new tab, the fallback is a *Layer* subsection on Units > Cast bar > Size and position, which would still set the whole HUD and say so in its tooltip. |
| Hot path | no |
| Apply | live: `SetFrameStrata` on the grid and the cast bar (the label follows its parent) and the drag handles, then the levels re-applied (a strata change resets a frame's level) |
| Stored key | new (additive) |
| Test | `tests/test_layers.lua`: *strata: default MEDIUM on every HUD frame as before*; *a set strata reaches all three and their handles*; *the band order grid < cast bar < label holds after the change*. Red under: the constant still read. |
| Smoke | Pick *HIGH*: the grid and cast bar draw over a MEDIUM frame they sat under. Back to *MEDIUM*: as before. |
| Clients | Retail and Forever |
| Follow-ups | rework: the Advanced tab. |

### SC-26: Cast bar scale and opacity

| Field | Holds |
|---|---|
| Element | The cast bar has no scale and no whole-bar opacity. It is parented to `UIParent` and never scaled (`modules/Castbar_Frame.lua:234` to `:235`); its resting alpha is the literal 1 (the fader at `:364`, the visibility mask's `alpha or 1` at `modules/Castbar.lua:286`, the preview's `SetAlpha(1)` at `:783`). *Master scale* and *Master opacity* reach the icon grid only (`modules/IconGrid.lua:556`, `:559`). The locale strings say grid only (`locales/enUS.lua:468`, `:471`), but the rows the panel draws carry the composer's tooltips, 'Scales the whole addon's display.' and 'Opacity of the whole addon's display.' (`libs/LibKa0s/OptionsComposeMaster.lua:202`, `:208`), which the cast bar does not follow. Found by the completeness check (CC-KC-1). |
| Kind | `row` (size, opacity) |
| Control | two sliders on one line |
| Label | *Cast bar scale*, *Cast bar opacity* (options-ui-§21, glossary *Scale* and *Opacity*, options-ui-§33; percent readout, `isPercent`). Tooltips: 'Scale of this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0.' and 'Opacity of this unit's whole cast bar. The interruptible and non-interruptible states keep their own Bar opacity inside it. Default: 100%.' |
| Default | 1.0 and 100%, exactly today's literals (options-ui-§26) |
| Range and units | scale 0.5 to 2.0, step 0.05 (the *Master scale* row's range); opacity 0 to 100%, step 5 |
| Scope | profile, per unit: `units.<u>.castbar.scale`, `units.<u>.castbar.alpha` |
| Placement | Units > Cast bar > Size and position > **Size**, after *Cast bar width (px)* and *Cast bar height (px)*. The section goes from 3 to 5 rows. |
| Why own rows, not Master | Extending *Master scale* / *Master alpha* to the bar would change the bar for every player whose Master values are not 1 today, which the defaults-keep-today rule (options-ui-§26) forbids; own rows at 1.0 / 100% leave every existing profile drawing as before. *Auto-size to icon grid* already corrects for a scale difference between grid and bar (`modules/Castbar.lua:314` to `:323`, `autoSizeLong`), so the auto-sized bar keeps the grid's on-screen length at any bar scale. |
| Hot path | no: the scale is set on config; the opacity is the fader's resting alpha and the mask's multiplier, read on show, on a fade step and on an interruptible flag flip, never in `OnUpdate`. The fader takes a function for its resting alpha, as the grid's does (`modules/IconGrid.lua:634`). |
| Apply | live (`SetScale` on the frame, the mask re-applied) |
| Stored key | new (additive) |
| Test | `tests/test_castbar_frame.lua`: *scale and opacity: the defaults leave the bar at scale 1 and alpha 1 as before*; *a set scale reaches SetScale*; *a set opacity is the fader's resting alpha and multiplies the interruptible mask (a non-interruptible cast stays at 0)*; *Master scale and alpha still leave the bar alone*; *auto-size still matches the grid's on-screen length at bar scale 1.5*. Red under: the literal 1 kept. |
| Smoke | Set *Cast bar scale* to 1.5 and *Cast bar opacity* to 50% on Target: the bar grows and fades to half at once; a non-interruptible cast still hides it. Back to 1.0 / 100%: it draws exactly as before. |
| Clients | Retail and Forever. The opacity is a plain profile number passed as the mask's "true" arm, so the secret flag still picks it C-side. |
| Follow-ups | test-sim: the preview (`modules/Castbar.lua:783`) shows the bar at the set opacity. |

### SC-27: Dim the countdown and charges text with the icon

| Field | Holds |
|---|---|
| Element | The countdown and the charges badge sit on a text layer that is a plain child of the icon button (`modules/IconGrid_Render.lua:356`, `:365` to `:386`), so they take the button's alpha, which the ticker writes from the *Cooldown opacity* curve (`modules/IconGrid_Ticker.lua:75` to `:80`). At the default 0.25 the countdown draws at 25%. Found by the completeness check (CC-KC-2). |
| Kind | `row` (opacity, what shows) |
| Control | checkbox |
| Label | *Dim text with the icon*. Tooltip: 'Dim the countdown and the charges number along with the icon while its spell is on cooldown. Off: the text stays fully opaque over a dimmed icon. Default: on.' |
| Default | on (today: the text dims with the body) |
| Range and units | boolean |
| Scope | profile, per unit: `units.<u>.icons.dimTextWithIcon` |
| Placement | Units > Icons > Appearance > **States**, after *Show cooldown swipe* (SC-4). States goes from 6 to 7 rows with SC-4 built, under 12. |
| Build note | Off cannot be `SetIgnoreParentAlpha` on the text layer: that would also ignore *Master alpha*, the grid's fade and the hidden state. The build moves the cooldown dim from the button onto the icon's art (the icon texture, the border and the swipe) while the toggle is off, so the text keeps only the parents' alpha. The secret curve value is passed straight to `SetAlphaFromBoolean` on each target, as today. |
| Hot path | **hot**: the body alpha is written per tick (0.1 s) on every cooling icon. Cache plan: the toggle is resolved into the icon's cached cfg (`cfgOf(self)`, already read per tick), and the per-tick write goes to one target (the button) or a fixed set (the art) chosen on config, not per tick. Offline, the ticker scenario in `tests/perf.lua` measures it; the release after it owes a fresh in-game capture of the `cdText` probe (releasing-§2.B11). |
| Apply | live (the next tick) |
| Stored key | new (additive) |
| Test | `tests/test_icongrid_render.lua`: *text dim: the default dims the text with the body as before*; *off leaves the text layer at alpha 1 while the icon dims to Cooldown opacity*; *off still fades the text with Master alpha and the grid fade*; *the charge recharge branch is unchanged*. Red under: the dim still written only to the button. |
| Smoke | Untick *Dim text with the icon* and kick: the icon dims to *Cooldown opacity* and the countdown stays bright. Tick it: the countdown dims with the icon exactly as before. |
| Clients | Retail and Forever |
| Follow-ups | none |

## Later

| ID | Element | Reason |
|---|---|---|
| SC-7 | Charges badge anchor corner (`modules/IconGrid_Render.lua:998`, BOTTOMRIGHT) | The two offset rows already move the badge 32 px either way. A corner dropdown changes what the offsets mean (they become relative to the new corner), so it wants its own default and clamp design rather than a row added beside them. Build when the icon gains a second corner element or a player asks. |
| SC-8 | When the HUD shows, per unit (`modules/IconGrid_Visibility.lua:35`, one mode for both) | The value list is a ratified deviation (`docs/ARCHITECTURE.md` → *Documented deviations*, `options-ui-§15`), and a per-instance *Visibility* subsection belongs on the instance's General tab (options-ui-§21 *Shared family names*), which the Icons entry does not have. Placement is a rework; the stored shape (a per-unit override over the global mode) is a design call. |
| SC-9 | Cast bar hold after a cast ends (`modules/Castbar.lua:726`, hides at once) | A hold is a new behavior: the held bar would need to say how the cast ended (interrupted, failed, finished), which nothing draws today. Pairs with issue `#2` (an animated cast bar background); both belong to one cast bar feature run. |
| SC-31 | Item stack count never drawn (`core/Items.lua:133`, `charges = nil`) | A new element, not a hidden value: a healthstone or potion count would need a secret-safe count read (`Items.Owned` already refuses a secret count, `core/Items.lua:73`) and a repaint on `BAG_UPDATE_DELAYED`, which today only rebuilds on possession change. The proposed control when built: checkbox *Show item count*, default off, under Icons > Annotations > Charges, drawn by the charges badge. Build when a player asks or an item with real stacks joins the seeds. |

## Fixed (register draft)

SC-10 to SC-25 and SC-28, SC-29, SC-30, SC-32: see 04_FIXED_BY_DESIGN.md, one draft row each, *Ruled*
`pending`.

**SC-28 and SC-4.** SC-4's *Show cooldown swipe* would reach the charge recharge too: both branches arm the
same `Cooldown` frame (`armCooldown`, `modules/IconGrid_Render.lua:799`), so `SetDrawSwipe` on it covers a
full cooldown and a recharge alike. *Show cooldown text* already covers the recharge countdown, and
*Suppress GCD swipe and text* applies on both branches (`applyGcdSuppressionAlpha`).

## Trade-offs, and the choice made

- **Row against register.** Twenty of 32 gaps go to the register (SC-28 to SC-30 and SC-32 joined from the
  completeness check): fine timings (SC-12, SC-13), the Spells
  page's geometry (SC-23 to SC-25), values a setting would break (SC-11, SC-18) and behaviors that are the
  design (SC-20 to SC-22). Each carries a trigger that would bring it back. The six builds are things a
  player meets on the HUD every pull.
- **Token against row.** No new look row. The charges badge's look already follows four skin tokens; SC-2
  adds the composed block only because §16 makes a font setting the whole block, and every companion
  starts on, so the badge keeps following the skin.
- **One row against several.** SC-1 uses one offset pair, not an anchor point and a pair. SC-5 reuses the
  stored keys instead of adding a second position. SC-6 is one strata row for the whole HUD, not one per
  display, because the three displays' band order depends on sharing a strata.
- **Advanced.** Only SC-6 goes there; it is the one knob most players never touch. The tab does not exist,
  so SC-6 is the run's only `rework` build.
- **Hot-path cost.** Only SC-3 is read per frame; it is cached on the cast record the way `showTime` already
  is. SC-27 touches the 0.1 s ticker's alpha write; its target is chosen on config and the toggle rides the
  cached cfg. SC-1, SC-2, SC-4, SC-5, SC-6 and SC-26 apply on config change (SC-26's opacity also on show and
  fade steps).
- **Own rows against Master.** SC-26 gives the cast bar its own scale and opacity rather than extending
  *Master scale* / *Master alpha* to it, because extending Master would change the bar for players whose
  Master values are not 1 (options-ui-§26).
- **Panel cost.** SC-1 and SC-2 add 11 rows to Icons > Annotations and SC-5 adds a section to Icons > Size and
  layout. The offline tab-open scenarios run close to their ceilings today (`unitsIconsTabAnnotations`
  widgets 43 of 44, bytes 453440 of 461200; `unitsIconsTabSizeandlayout` widgets 28 of 29), so they will
  pass their ceilings with the rows in. These scenarios are measured, not gating, and they measure a panel
  open, not a hot path; Phase 2 re-baselines them openly and records the new numbers, and the owner is asked
  to confirm that (or to rule that a re-baseline needs a `## Documented deviations` row, per options-ui-§29's
  reading for hot paths).
- **Library first.** The tooltip placement (SC-14) is the library's; a setting for it would be a library spec
  field (U-1), so the register is recommended rather than an addon row.

## Upstream items (LibKa0s)

- **U-1 (conditional): a host-facing placement preference on `LibKa0s-Tooltip`.** The icon tooltip's place
  is the library's `Tooltip.PlaceOr` (beside the display, else above the icon; never the cursor). SC-14
  recommends the register. If the owner rules SC-14 *build*, the control is a library spec field (for
  example a side preference) filed on LibKa0s, not a KickCD patch (options-ui-§25 *The library first*).
- **U-2: library chrome.** The drag handles, sim strip and step panel, debug console, copy window, perf panel
  and launcher tooltip (X1 to X4) are the LibKa0s pilot's to cover (`PIL-COV-LK`); nothing is filed from here.

## Side findings (reported, left alone)

From 01_INVENTORY.md §1.4, for `/dev-copilot:wow-settings-review`:

1. Opacity rows (*Ready opacity*, *Cooldown opacity*, each state's *Bar opacity*) read as fractions, not the
   percent readout the glossary's Opacity entry uses (options-ui-§33).
2. *Gap (px)* is a *Not* form of *Spacing* (options-ui-§33); *Icon zoom* has no glossary entry.
3. Hand-built rows carry no 'Default: <value>.' sentence (options-ui-§32).
4. Existing settings have no one-smoke-row-per-setting coverage (options-ui-§28 binds new settings only).
5. Icons > Ready glow sits at 6 sections, the ceiling (options-ui-§34): no new section may join it.
6. **The GCD tooltip contradicts the code** (completeness check). `locales/enUS.lua:544` says the swipe and
   text hide "1.6 seconds remaining or less"; the code keys off the cooldown's total length
   (`modules/IconGrid_Render.lua:716`, curves at `:194` to `:197` and `:234` to `:237`), so a GCD-length
   cooldown hides throughout and a real cooldown's last 1.6 s does not. Wording fix for the panel review.
   Beside it, *Master scale* / *Master opacity* show the composer's "whole addon's display" tooltips
   (`libs/LibKa0s/OptionsComposeMaster.lua:202`, `:208`) but do not reach the cast bar (SC-26).
7. **Spell icon size slider runs past its cap** (CC-KC-6, beside SC-32). 0 to 60 offered
   (`settings/Castbar.lua:366`), drawn size capped at the bar's thickness (`modules/Castbar_Skin.lua:272` to
   `:275`). A max that follows the height, or a readout of the drawn size, is the panel review's call.

No code defect was found along the way (item 6 is wrong text, not wrong behavior).

## Carry-overs

None: this is KickCD's first settings coverage bundle.
