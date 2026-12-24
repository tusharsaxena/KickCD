# Settings coverage 2026-12-24: coverage matrix

Status: **Phase 1, rulings owed.** Standard v2.138.0, LibKa0s v1.140.1, clients retail+forever.

Marks (from the skill): `R:<path>` a settings row; `T:<token>` a skin token; `L:<major>.<field>` a library
spec or composed row; `K:<row>` a `Kit.skinValues` allow row (`tests/skin_facts.lua`); `F` a
`## Fixed by design` row (none exist yet); `/:<verb>` slash only; `—` a gap; `n/a` cannot apply.
`hot` marks a value read on a hot path. Paths under a unit are written `u.` for `units.<unit>.`. The
first mark is the one counted in the totals; a row reached by both a row and a token counts as `R` and
names the token after it.

## 3.1 Icon grid (per unit)

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| G1 | Primary icon size | `modules/IconGrid_Layout.lua:148` | 64 px | size | R:u.icons.primarySize |
| G2 | Secondary icon size | `modules/IconGrid_Layout.lua:225` | 0.5 of primary | size | R:u.icons.secondarySize |
| G3 | Primary anchor in the block | `modules/IconGrid_Layout.lua:204` | RIGHT_MIDDLE | position | R:u.icons.anchor |
| G4 | Gap between icons | `modules/IconGrid_Layout.lua:193` | 0 px | size | R:u.icons.gap |
| G5 | Secondary rows | `modules/IconGrid_Layout.lua` | 2 | what shows | R:u.icons.secondaryRows |
| G6 | Secondary columns | `modules/IconGrid_Layout.lua` | 3 | what shows | R:u.icons.secondaryCols |
| G7 | Secondary growth direction | `modules/IconGrid_Layout.lua` | down_right | position | R:u.icons.secondaryGrow |
| G8 | Secondary block offsets | `modules/IconGrid_Layout.lua` | 0, 0 | position | R:u.icons.secondaryOffsetX/Y |
| G9 | Grid position (drag) | `core/Util.lua:63` | CENTER 0, 120 / 0, 260 | position | — SC-5 (drag and *Reset position* only; no typed X/Y row) |
| G10 | Grid scale | `modules/IconGrid.lua:556` | 1.0 | size | R:scale (Master scale) |
| G11 | Grid opacity | `modules/IconGrid.lua:559` | 1.0 | size | R:alpha (Master opacity) |
| G12 | Icon zoom | `modules/IconGrid_Render.lua:909` | 0.10 (floor 0.08) | look | R:u.icons.zoom |
| G13 | Ready opacity | `modules/IconGrid_Render.lua:208` | 1.0 | size | R:u.icons.readyAlpha (hot: curve, rebuilt on config) |
| G14 | Cooldown opacity | `modules/IconGrid_Render.lua:208` | 0.25 | size | R:u.icons.cooldownAlpha (hot: curve) |
| G15 | Cooldown tint | `modules/IconGrid_Render.lua:240` | 1, 0.4, 0.4 | look | R:u.icons.cooldownTint, K:`cooldownTint = {` (meaning color) |
| G16 | GCD swipe and text suppressed | `modules/IconGrid_Render.lua:730` | on | what shows | R:u.icons.suppressGCDSwipe |
| G17 | Cooldown swipe drawn | `modules/IconGrid_Render.lua:329` | always | what shows | — SC-4 |
| G18 | Swipe edge and bling | `modules/IconGrid_Render.lua:335` | off, off | what shows | — SC-11 |
| G19 | Swipe color and darkness | `CooldownFrameTemplate` | the client's | look | n/a (game art: cooldown sweep, skinning-§9) |
| G20 | Icon border show, style, thickness | `modules/IconGrid_Render.lua:926` | on, Blizzard Tooltip, 2 px | look/size | R:u.icons.borderShow/borderTexture/borderSize, T:icon border via borderTextureFromSkin |
| G21 | Icon border color | `modules/IconGrid_Render.lua:933` | black | look | R:u.icons.borderColor, T:icon.border (borderColorFromSkin) |
| G22 | Countdown text show | `modules/IconGrid_Ticker.lua:90` | on | what shows | R:u.icons.showCooldownText (hot: read off the cached cfg) |
| G23 | Countdown font face | `modules/IconGrid_Render.lua:1021` | skin | look | R:u.icons.cooldownTextFont, T:hud.font |
| G24 | Countdown font size | `modules/IconGrid_Render.lua:1039` | 14 | size | R:u.icons.cooldownTextSize |
| G25 | Countdown color, flags, shadow | `modules/IconGrid_Render.lua:1040` | skin | look | R:u.icons.cooldownTextColor/Flags/Shadow, T:hud.text, hud.shadow, Font outline |
| G26 | Countdown position | `modules/IconGrid_Render.lua:374` | CENTER, 0, 0 | position | — SC-1 |
| G27 | Countdown format | `modules/IconGrid_Ticker.lua:91` | `%.1f` | what shows | — SC-10 |
| G28 | Charges show | `modules/IconGrid_Render.lua:843` | on | what shows | R:u.icons.showCharges |
| G29 | Charges offsets | `modules/IconGrid_Render.lua:998` | -2, 2 | position | R:u.icons.chargesOffsetX/Y |
| G30 | Charges anchor corner | `modules/IconGrid_Render.lua:998` | BOTTOMRIGHT | position | — SC-7 |
| G31 | Charges face, color, shadow, flags | `modules/IconGrid_Render.lua:976` | skin | look | T:hud.font, hud.text, hud.shadow, Font outline |
| G32 | Charges font size | `modules/IconGrid_Render.lua:984` | `NumberFontNormal`'s size | size | — SC-2 |
| G33 | Ready glow trigger (primary, secondary) | `modules/IconGrid_Render.lua` | never, never | behavior | R:u.icons.primaryGlowTrigger/secondaryGlowTrigger |
| G34 | Ready glow style | `modules/IconGrid_Render.lua` | pixel | look | R:u.icons.primaryGlowType/secondaryGlowType |
| G35 | Ready glow color | `modules/IconGrid_Render.lua` | skin `kc.glow` | look | R:u.icons.primaryGlowColor/secondaryGlowColor, T:kc.glow (owner token) |
| G36 | Ready glow style knobs (13 per slot) | `core/Constants.lua` `GLOW_KNOBS` | per knob | size/timing | R:u.icons.<slot>Glow<Knob> |
| G37 | Spell and item icon art | `modules/IconGrid.lua:322` | the game's | look | n/a (game art, skinning-§9) |
| G38 | HUD frame strata | `core/Constants.lua` `LAYERS.STRATA.HUD` | MEDIUM | position | — SC-6 (shared by grid, cast bar, label) |
| G39 | HUD frame levels inside the strata | `core/Constants.lua` `LAYERS.LEVEL` | 1 / 21 / 25 / 40 | geometry | — SC-18 |
| G40 | Countdown ticker interval | `modules/IconGrid_Ticker.lua:225` | 0.1 s | behavior | — SC-12 (hot) |
| G41 | GCD threshold | `core/Constants.lua` `GCD_UPPER` | 1.6 s | behavior | — SC-13 (hot) |
| G42 | Countdown and charges text opacity | `modules/IconGrid_Render.lua:356`, `:365` to `:386`; `modules/IconGrid_Ticker.lua:75` to `:80` | follows the body (25% at the default *Cooldown opacity*) | size | — SC-27 (hot: the body alpha is written per tick) |
| G43 | Charge recharge look | `modules/IconGrid_Render.lua:815` to `:820`; `modules/IconGrid_Ticker.lua:66` to `:67` | swipe and countdown over a ready, untinted body | what shows | — SC-28 |
| G44 | Item stack count | `core/Items.lua:133` | never drawn | what shows | — SC-31 |

## 3.2 Icon tooltip

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| T1 | Tooltip shown on hover | `modules/IconGrid_Handle.lua:260` | off | what shows | R:u.icons.showTooltip |
| T2 | Tooltip only while locked | `modules/IconGrid_Handle.lua:283` | always | behavior | — SC-22 |
| T3 | Tooltip placement | `modules/IconGrid_Render.lua:115` | beside the display | position | — SC-14 (the library's `Tooltip.PlaceOr`) |
| T4 | Tooltip content | `modules/IconGrid_Render.lua:423` | the client's spell or item tooltip | what shows | n/a (the client draws it) |

## 3.3 Cast bar (per unit)

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| C1 | Cast bar on/off | `modules/Castbar.lua:804` | on | what shows | R:u.castbar.enabled |
| C2 | Width, height | `modules/Castbar_Skin.lua:254` | 250, 24 | size | R:u.castbar.width/height |
| C3 | Auto-size to icon grid | `modules/Castbar.lua:321` | on | size | R:u.castbar.autoSize |
| C4 | Anchor mode, points, offsets | `modules/Castbar_Frame.lua:161` | PRIMARY, BOTTOM_LEFT/TOP_LEFT, 0, -1 | position | R:u.castbar.anchorMode/anchorPoint/castbarPoint/anchorOffsetX/Y |
| C5 | Free position (drag) | `core/Util.lua:63` | CENTER 0, 120 / 0, 260 | position | — SC-5 (drag only while *Anchor mode* is Free) |
| C6 | Orientation, growth | `modules/Castbar_Skin.lua` | HORIZONTAL, RIGHT | position | R:u.castbar.orientation/growDirection |
| C7 | Spell icon size, side | `modules/Castbar_Skin.lua:286` | 24, OFF | size | R:u.castbar.iconSize/iconPosition |
| C8 | Spell icon crop | `modules/Castbar_Frame.lua:305` | 0.08 | look | — SC-17 |
| C9 | Spark show | `modules/Castbar_Skin.lua:303` | on | what shows | R:u.castbar.showSpark |
| C10 | Spark size | `modules/Castbar_Skin.lua:314` | thickness + 6 by 20 px | size | — SC-15 |
| C11 | Spark texture | `modules/Castbar_Frame.lua:297` | `UI-CastingBar-Spark` | look | n/a (game art: cast spark, skinning-§9) |
| C12 | Spell name show, position, offsets, truncation | `modules/Castbar_Skin.lua:65` | on, CENTER, 0/0, 0 | what shows | R:u.castbar.showName/namePosition/nameOffsetX/Y/nameTruncate |
| C13 | Cast time show, position, offsets | `modules/Castbar_Skin.lua:65` | on, CENTER, 0/-20 | what shows | R:u.castbar.showTime/timePosition/timeOffsetX/Y |
| C14 | Cast time format | `modules/Castbar.lua:569` | `%.1f / %.1f` | what shows | — SC-3 (hot: `OnUpdate`) |
| C15 | Text inset from the bar's end | `core/Constants.lua` `CASTBAR_*_INSET` | 4 px | geometry | — SC-16 |
| C16 | Text font block (both texts) | `modules/Castbar_Skin.lua` | skin face, 10, From skin, skin shadow | look/size | R:u.castbar.font/fontSize/fontFlags/fontShadow, T:hud.font, hud.shadow, Font outline |
| C17 | Cast time color | `modules/Castbar_Skin.lua:458` | skin | look | R:u.castbar.textColor, T:hud.text |
| C18 | Fill texture (per state) | `modules/Castbar_Skin.lua:439` | skin | look | R:u.castbar.<state>.statusBarTexture, T:bar.texture |
| C19 | Fill color (per state) | `modules/Castbar_Skin.lua:439` | yellow / red | look | R:u.castbar.<state>.barColor, K:`barColor = {` (cast state, meaning color) |
| C20 | Fill opacity (per state) | `modules/Castbar.lua:599` | 1 | size | R:u.castbar.<state>.barAlpha |
| C21 | Spell name color (per state) | `modules/Castbar.lua:603` | skin | look | R:u.castbar.<state>.nameTextColor, T:hud.text |
| C22 | Background (per state) | `modules/Castbar_Skin.lua:431` | skin | look | R:u.castbar.<state>.bgColor, T:bar.bg |
| C23 | Border (per state) | `modules/Castbar_Skin.lua:91` | on, skin, 2 px | look/size | R:u.castbar.<state>.borderShow/borderTexture/borderSize/borderColor, T:icon.border |
| C24 | Hide the moment a cast ends | `modules/Castbar.lua:726` | 0 s hold | behavior | — SC-9 |
| C25 | Cast bar scale | `modules/Castbar_Frame.lua:234` to `:235` | 1.0 (on `UIParent`; *Master scale* reaches the grid only) | size | — SC-26 |
| C26 | Cast bar whole-bar opacity | `modules/Castbar_Frame.lua:364`, `modules/Castbar.lua:286`, `:783` | 1.0 (*Master alpha* reaches the grid only) | size | — SC-26 |
| C27 | Fill direction (casts fill, channels drain) | `modules/Castbar.lua:486` to `:492`, `:560` to `:566` | fill / drain | what shows | — SC-29 (hot: `OnUpdate`) |
| C28 | Spell icon size capped at the bar's thickness | `modules/Castbar_Skin.lua:272` to `:275` | thickness (24 at default) | size | — SC-32 (C7's row reaches the size up to the cap; above it the slider does nothing) |

## 3.4 Text label (per unit)

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| L1 | Label show | `modules/UnitLabel.lua` | on | what shows | R:u.label.show |
| L2 | Label text | `modules/UnitLabel.lua` | *Target*, *Focus* | what shows | R:u.label.text |
| L3 | Attach, points, offsets | `modules/UnitLabel.lua:153` | icons, BOTTOM/TOP, 0/12 | position | R:u.label.style.attach/point/relPoint/offsetX/offsetY |
| L4 | Alignment, rotation | `modules/UnitLabel.lua:202` | CENTER/MIDDLE, 0 | position | R:u.label.style.justifyH/justifyV/rotation |
| L5 | Font face, size, flags, shadow | `modules/UnitLabel.lua` | skin, 14, From skin, skin | look/size | R:u.label.style.font/size/flags/shadow, T:hud.font, hud.shadow |
| L6 | Label color | `modules/UnitLabel.lua:121` | skin | look | R:u.label.style.color, T:hud.label |

## 3.5 Behavior (addon-wide)

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| B1 | Addon on/off | `core/KickCD.lua` | on | behavior | R:enabled |
| B2 | When the HUD shows | `modules/IconGrid_Visibility.lua:70` | interruptible cast | behavior | R:visibility (hot: cast events, read at the show decision) |
| B3 | When the HUD shows, per unit | `modules/IconGrid_Visibility.lua:35` | one mode for both units | behavior | — SC-8 |
| B4 | Unit on/off | `core/Units.lua:33` | on, on | behavior | R:u.enabled |
| B5 | Focus mirrors Target | `core/Units.lua` | on | behavior | R:units.focus.link |
| B6 | Lock | `core/KickCD.lua` | off | behavior | R:locked |
| B7 | Tracked spells, order, enable, category | `db.profile.spells` | the seeds | what shows | R:spells (Spells page custom body; `architecture-§5` deviation) |
| B8 | Uncastable spells left out | `modules/IconGrid.lua:373` | always | behavior | — SC-20 |
| B9 | Unlocked view ignores visibility | `modules/IconGrid_Visibility.lua` | always | behavior | — SC-21 |
| B10 | Simulator pacing | `modules/SimDrivers.lua` | 1 s | behavior | R:sim.stepDelay |
| B11 | Window and display fades | LibKa0s fader | on, 0.2, 0.2 | behavior | L:Options.FadeRows (R:general.fade/fadeIn/fadeOut) |
| B12 | Minimap button | LibDBIcon | shown | behavior | R:global.minimap.shown |
| B13 | Debug console | LibKa0s `DebugLog` | hidden | behavior | R:state.debugConsole (session) |
| B14 | Grid truncation warning | `modules/IconGrid.lua:496` | one line per class/spec/cap | what shows | — SC-19 |
| B15 | Items not carried or equipped left out | `modules/IconGrid.lua:285`, `core/Items.lua:72` to `:74` | always | behavior | — SC-30 (B8 / SC-20 cover spells only) |

## 3.6 Library surfaces and chrome

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| X1 | Drag handles (look, size, label) | LibKa0s `Widgets.DragHandle` | library spec | look/size | L:Widgets.DragHandle (skin tokens; the LibKa0s pilot covers its spec) |
| X2 | Sim strip and sim step panel | LibKa0s `Widgets`, `Sim` | library spec | look/size | L:Sim panel (skin tokens) |
| X3 | Debug console, copy window, perf panel | LibKa0s `DebugLog`, `Perf` | library spec | look/size | L:DebugLog/Perf windows (skin tokens, *Window* fades) |
| X4 | Launcher tooltip and menu | LibKa0s `Launcher` | library spec | what shows | L:Launcher descriptor |
| X5 | Unlocked preview placeholders | `modules/Castbar.lua:759` | question mark, *KickCD castbar*, `0.0 / 0.0` | what shows | n/a (preview content; `/dev-copilot:wow-test-sim-mode-data` owns it) |
| X6 | Chat prefix color | `core/Constants.lua:22` | cyan `[KCD]` | look | n/a (chat lines: slash-commands fixes them, skinning-§9 Leave class) |
| X7 | Refusal gray | `core/Constants.lua:28` | `9d9d9d` | look | K:`NS.GRAY = "|cff9d9d9d"` |

## 3.7 Settings panel, Spells page (complex window)

| # | Element or knob | Where | Today | Kind | Control |
|---|---|---|---|---|---|
| P1 | Row height | `settings/Spells_Rows.lua:436` | 28 px | geometry | — SC-23 |
| P2 | Column widths | `settings/Spells_Rows.lua:105` to `:388` | 30, 28, 238, 40, 22, 120 px | geometry | — SC-24 |
| P3 | Header heights and gaps | `settings/Spells.lua:69` to `:86` | 40, 44, 12; 6, 3 px | geometry | — SC-25 |
| P4 | Known and not-known marks | `settings/Spells_Rows.lua:50` | ReadyCheck textures | look | n/a (game art) |
| P5 | Row tints for marks with no color | `settings/Spells_Rows.lua:88` | white | look | K:`local WHITE = { 1, 1, 1 }` |

## Totals

**109** matrix rows: 44 icon grid, 4 tooltip, 28 cast bar, 6 label, 15 behavior, 7 library and chrome,
5 Spells page (eight rows, G42 to G44, C25 to C28 and B15, added by the completeness check, CC-KC-1 to
CC-KC-6). The three per-unit surfaces count once and exist twice, for Target and Focus. 01_INVENTORY.md
lists some elements in finer pieces (a look and a size apart) that this matrix holds as one row.

| Mark | Rows | Notes |
|---|---|---|
| `R` (settings row) | 60 | 13 of them also name the skin token the look follows (`T` behind a `<key>FromSkin` companion) |
| `T` (skin token only) | 1 | G31, the charges badge's look |
| `L` (library spec or composed row) | 5 | B11, X1 to X4 |
| `K` (skin allow row only) | 2 | X7, P5 (G15 and C19 count as `R` and carry a `K` row as well) |
| `F` (register) | 0 | no register exists yet |
| `/` (slash only) | 0 | every `/kcd set` path also has a row |
| `—` (gap) | **34** | 32 gap items, SC-1 to SC-32; SC-5 covers two cells (G9 and C5), SC-26 two (C25 and C26) |
| `n/a` | 7 | G19, G37, T4, C11, X5, X6, P4 |
| **Total** | **109** | 60 + 1 + 5 + 2 + 0 + 0 + 34 + 7 |

**Per client.** Every row exists on both Retail and WoW Forever. Two read differently: G27 (the countdown
format) is a Retail client limit, because the remaining time is a secret value there that only C-side
formatting may touch; on Forever the value is plain but the same single format is used so both clients
draw alike. C14 (the cast time format) is not secret-bound for the choice of format string, on either
client. No row is `n/a` on one client only.

**Coverage now:** 68 of 109 rows (62%) are reached by a row, a token, a library spec or an allow row;
34 cells (32 items) are gaps; 7 are not applicable. Of the 32 gap items, 03_GAP_LIST.md recommends 8 to
build, 4 for later and 20 for the register. Ruled as recommended, coverage after Phase 2 would be 98 of
109 covered or registered (68 + 10 built cells + 20 register rows), with the 4 *later* items carried to the
next bundle.

## 1.5 The standards check

| Rule | State | Evidence |
|---|---|---|
| options-ui-§25, look through the skin | **compliant.** Every look literal is a token read or a `K` row. The one look with no row, the charges badge (G31), follows `hud.font`, `hud.text`, `hud.shadow` and the Font outline. No per-addon look row duplicates a token: each look row is a composed picker or swatch behind its `<key>FromSkin` companion. | `tests/skin_facts.lua` (16 rows); `core/SkinSetup.lua:685` (`kc.glow`) |
| options-ui-§25, size, position, what shows are rows | **gaps.** Countdown position (G26), charges size and corner (G32, G30), swipe on/off (G17), cast time format (C14), typed positions (G9, C5), strata (G38), cast bar scale and opacity (C25, C26), countdown text opacity (G42), item stack count (G44). | 03_GAP_LIST.md P2 and P3 rows |
| options-ui-§25, behavior knobs are settings | **gaps, mostly register.** GCD threshold, ticker interval, tooltip-while-locked, uncastable spells, items not carried, unlocked preview, truncation warning, cast-end hold, per-unit visibility, charge recharge look, channel fill direction, spell icon size cap. | SC-8, SC-9, SC-12, SC-13, SC-19 to SC-22, SC-28 to SC-30, SC-32 |
| options-ui-§25, the carve-out | applied to the Spells page only (P1 to P3) and to the cast bar's text inset (C15). The HUD displays are not complex windows: their own sizes, positions, scale, opacity and fonts are rows, as the carve-out requires. | SC-16, SC-23 to SC-25 |
| options-ui-§27, the register | **missing.** `docs/settings-panel.md` has no `## Fixed by design` section. It is owed from this bundle's rulings (Phase 2 writes it). | `grep -n "Fixed by design" docs/settings-panel.md` returns nothing |
| options-ui-§25, the library first | **one upstream item** (U-1, the tooltip placement has no host spec field) and the library chrome X1 to X4 left to the LibKa0s pilot run. | 03_GAP_LIST.md *Upstream items* |
| options-ui-§16, §17 | **compliant** for the font, border and bar blocks (composed, companions emitted). A new charges font (SC-2) must be the whole composed Font block, not a size row alone: the charges badge is the addon's own text, not text in a host frame, so §16's size-only carve-out does not reach it. | `settings/Icons.lua`, `settings/Castbar.lua` composer calls |
| options-ui-§30, scope | **compliant.** New settings proposed in the profile. | 03_GAP_LIST.md *Scope* fields |
| options-ui-§34, density | **within the ceilings.** No subsection passes 12 rows. Icons > Ready glow sits at 6 sections, the limit, so nothing may join it as a new section. The proposals add rows to Icons > Annotations (Cooldown text to 12, Charges to 12), Icons > Appearance > States, Icons > Size and layout (a third section) and Cast bar > Text > Cast time; each stays inside both ceilings. | `docs/settings-panel.md` tab table; `settings/Icons.lua` subgroups |
| anti-pattern #141 | not yet binding: KickCD's first ruled coverage bundle is this one. Until its rulings are applied, each `—` row is a coverage item. | options-ui-§25 *Commencement* |
| anti-patterns #142 to #144 | bind the settings Phase 2 adds. Each proposal's Default, Test, Hot path and Apply fields are written to meet them. | 03_GAP_LIST.md |
