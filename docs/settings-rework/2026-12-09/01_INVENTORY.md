# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework` for Ka0s KickCD. Read-only on addon code.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from `master` on
  2026-12-09: `STANDARDS.md`, then `options-ui`, `skinning`, `preview-mode`, `launcher`,
  `savedvariables`, `localization`, `testing`, `documentation` and `anti-patterns`, found through its
  Sections list.
- **Library:** LibKa0s **v1.129.0** as vendored (`CLAUDE.md` provenance line). The renderer rules
  below are read from `libs/LibKa0s/`, not from memory.
- **Earlier bundles:** none under `docs/settings-rework/`. The last layout pass was the collection's
  item 020 (`Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA`, ids `KIC-L01` to
  `KIC-L33` and `KIC-L-new1` to `-new4`). This bundle builds on it. Its accepted set is
  `plan-data/accepted.json`, and **`KIC-L15` (rename *Annotations* to *Text and tooltip*) is the
  one KickCD id the owner did not accept.** `KIC-L29` was vetoed for XC-33.
- **Register read:** `docs/ARCHITECTURE.md` → `## Documented deviations`. Three of its rows bear on
  the panel. `options-ui-§15`: the General visibility value list. `options-ui-§13`: the Units-page
  Defaults is scoped to the unit in the band. `options-ui-§14`: the two-row Spells band.
- **Method:** the rows were dumped from the live schema. A scratch copy of `tests/run.lua`'s
  loader built one instance and walked `NS.Settings.Schema` in declaration order. That gave
  **338 rows**: 20 General, then 159 per unit (72 Icons, 68 Cast bar, 19 Text label) twice.
  *Read by* is a word-match grep of the row's leaf key under `core/` and `modules/`, with the
  debug and diagnostics files left out. A generic leaf (`enabled`, `flags`, `font`) therefore
  over-matches. The *Surface it changes* column is the one that was checked row by row.

## 1.1 The row inventory

Rows are listed in declaration order, which is the strip order (see *1.2 The renderer's rules*). Focus rows 233–300 (Cast
bar), 93–164 (Icons) and 320–338 (Text label) repeat the Target rows path for path. `tests/test_schema.lua`
pins that the two units partition the same way. Row 10, `units.focus.enabled`, is row 9's Focus twin.

| # | Path (Target shown; Focus identical) | Page | Tab (`group`) | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|
| 1 | `enabled`: Enable KickCD | General | Master controls | — | bool | startsLine | Castbar, Castbar_Events, Castbar_Handle, Cooldowns, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Visibility, KickCD, LauncherSetup, LifecycleSetup, Sim, SimStrip, UnitLabel, Units | the whole addon (every display) |
| 2 | `visibility`: General visibility | General | Master controls | — | string | — | Castbar, Castbar_Events, Compat, Constants, IconGrid, IconGrid_Render, IconGrid_Visibility, KickCD, PerfSetup, SkinSetup, State, UnitLabel | the whole addon (every display) |
| 3 | `scale`: Master scale | General | Master controls | — | number | startsLine | Castbar, Cooldowns, IconGrid, IconGrid_Handle, IconGrid_Render, SimScenario | the whole addon (every display) |
| 4 | `alpha`: Master opacity | General | Master controls | — | number | — | Castbar, Castbar_Events, Castbar_Frame, Castbar_Skin, Compat, Constants, Cooldowns, CoreSetup, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Ticker, IconGrid_Visibility, SkinSetup, State, UnitLabel | the whole addon (every display) |
| 5 | `locked`: Lock frame | General | Master controls | — | bool | startsLine | Castbar, Castbar_Frame, Cooldowns, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Visibility, KickCD, LauncherSetup, Sim, SkinSetup | the whole addon (every display) |
| 6 | `state.sim`: Sim mode | General | Master controls | — | bool | sessionOnly | `NS.IsSimMode` / `NS.ToggleSim` | the simulator window and session |
| 7 | `state.debugConsole`: Debug console | General | Master controls | — | bool | sessionOnly, startsLine | row get/set (session) | the debug console window |
| 8 | `global.minimap.shown`: Minimap button | General | Master controls | — | bool | — | Castbar, Castbar_Events, Castbar_Frame, Constants, Database, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Visibility, LauncherSetup, LifecycleSetup, Sim, SimSetup, SkinSetup, UnitLabel | the minimap button |
| 9 | `units.target.enabled`: Enable this unit | General (drawn in the Units band) | Units | — | bool | skipRender | Castbar, Castbar_Events, Castbar_Handle, Cooldowns, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Visibility, KickCD, LauncherSetup, LifecycleSetup, Sim, SimStrip, UnitLabel, Units | one unit's whole display (grid, cast bar, label) |
| 11 | `units.focus.link`: Link to Target | General (drawn in the Units band) | Units | — | bool | skipRender | Castbar_Events, Castbar_Handle, IconGrid, IconGrid_Render, UnitLabel, Units | Focus's styling source (data source) |
| 12 | `skin.source`: Skin source | General | Skin (key `Appearance`) | — | string | skipRender | Castbar, Castbar_Events, Castbar_Handle, Castbar_Skin, Constants, Database, IconGrid, IconGrid_Render, IconGrid_Visibility, KickCD, LifecycleSetup, PerfSetup, SkinSetup, SpellInput, State, UnitLabel, Units | every surface (the skin) |
| 13 | `skin.skin`: Skin | General | Skin (key `Appearance`) | — | string | skipRender | Castbar, Castbar_Events, Castbar_Handle, Castbar_Skin, CoreSetup, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Render, KickCD, LifecycleSetup, MediaSetup, Sim, SimStrip, SkinSetup, UnitLabel | every surface (the skin) |
| 14 | `skin.ignorePanel`: Ignore settings panel | General | Skin (key `Appearance`) | — | bool | skipRender | SkinSetup | every surface (the skin) |
| 15 | `skin.ignoreFonts`: Ignore fonts | General | Skin (key `Appearance`) | — | bool | skipRender | SkinSetup | every surface (the skin) |
| 16 | `skin.font`: Font | General | Skin (key `Appearance`) | — | string | skipRender | Castbar, Castbar_Skin, Constants, Database, Database_Migrations, IconGrid, IconGrid_Render, MediaSetup, SkinSetup, UnitLabel | every surface (the skin) |
| 17 | `skin.texture`: Texture | General | Skin (key `Appearance`) | — | string | skipRender | Castbar, Castbar_Events, Castbar_Frame, Castbar_Skin, Compat, Constants, CoreSetup, Database_Migrations, IconGrid, IconGrid_Render, MediaSetup, PerfSetup, SimDrivers, SimWorld, SkinSetup, SpellRanks | every surface (the skin) |
| 18 | `skin.outline`: Font outline | General | Skin (key `Appearance`) | — | string | skipRender | Castbar_Skin, Database_Migrations, IconGrid_Render, SkinSetup, UnitLabel | every surface (the skin) |
| 19 | `skin.pickerSeen`: Skin picker seen | General | Skin (key `Appearance`) | — | bool | skipRender | Database, SkinSetup | the first-run skin picker (never drawn) |
| 20 | `sim.stepDelay`: Simulation step delay (seconds) | General | Simulator | — | number | — | Sim | the simulator's pace |
| 21 | `units.target.icons.primarySize`: Primary size (px) | Units > Icons | Size and layout | Size | number | — | IconGrid, IconGrid_Layout | the icon grid |
| 22 | `units.target.icons.secondarySize`: Secondary size (fraction of primary) | Units > Icons | Size and layout | Size | number | — | IconGrid, IconGrid_Layout | the icon grid |
| 23 | `units.target.icons.gap`: Gap (px) | Units > Icons | Size and layout | Size | number | — | Castbar_Frame, Constants, IconGrid, IconGrid_Handle, IconGrid_Layout, IconGrid_Render, PerfSetup | the icon grid |
| 24 | `units.target.icons.zoom`: Icon zoom | Units > Icons | Size and layout | Size | number | — | IconGrid, IconGrid_Render | the icon grid |
| 25 | `units.target.icons.anchor`: Primary icon anchor point | Units > Icons | Size and layout | Secondary block | string | — | Castbar, Castbar_Events, Castbar_Frame, Castbar_Handle, Castbar_Skin, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Layout, IconGrid_Render, PerfSetup, SimStrip, UnitLabel, Units, Util | the icon grid |
| 26 | `units.target.icons.secondaryGrow`: Growth direction | Units > Icons | Size and layout | Secondary block | string | — | IconGrid, IconGrid_Handle | the icon grid |
| 27 | `units.target.icons.secondaryRows`: Rows | Units > Icons | Size and layout | Secondary block | number | — | IconGrid | the icon grid |
| 28 | `units.target.icons.secondaryCols`: Columns | Units > Icons | Size and layout | Secondary block | number | — | IconGrid | the icon grid |
| 29 | `units.target.icons.secondaryOffsetX`: X offset (px) | Units > Icons | Size and layout | Secondary block | number | — | IconGrid | the icon grid |
| 30 | `units.target.icons.secondaryOffsetY`: Y offset (px, positive = down) | Units > Icons | Size and layout | Secondary block | number | — | IconGrid | the icon grid |
| 31 | `units.target.icons.readyAlpha`: Ready opacity | Units > Icons | Appearance | States | number | — | IconGrid, IconGrid_Render | the icon grid |
| 32 | `units.target.icons.cooldownAlpha`: Cooldown opacity | Units > Icons | Appearance | States | number | — | IconGrid, IconGrid_Render | the icon grid |
| 33 | `units.target.icons.cooldownTint`: Cooldown tint | Units > Icons | Appearance | States | color | startsLine | IconGrid, IconGrid_Render | the icon grid |
| 34 | `units.target.icons.useClassColorCooldownTint`: Use class color | Units > Icons | Appearance | States | bool | — | IconGrid_Render | the icon grid |
| 35 | `units.target.icons.suppressGCDSwipe`: Suppress GCD swipe and text | Units > Icons | Appearance | States | bool | — | IconGrid_Render | the icon grid |
| 36 | `units.target.icons.borderShow`: Show border | Units > Icons | Appearance | Border | bool | startsLine | Castbar, IconGrid_Render | the icon grid |
| 37 | `units.target.icons.borderTexture`: Border style | Units > Icons | Appearance | Border | string | disabledIf, startsLine | Castbar_Skin, IconGrid_Render | the icon grid |
| 38 | `units.target.icons.borderSize`: Border thickness (px) | Units > Icons | Appearance | Border | number | disabledIf | Castbar_Skin, IconGrid_Render | the icon grid |
| 39 | `units.target.icons.borderColor`: Border color | Units > Icons | Appearance | Border | color | startsLine | Castbar_Skin, IconGrid_Render | the icon grid |
| 40 | `units.target.icons.useClassColorBorder`: Use class color | Units > Icons | Appearance | Border | bool | — | Castbar_Skin, IconGrid_Render | the icon grid |
| 41 | `units.target.icons.borderTextureFromSkin`: Use the skin's border | Units > Icons | Appearance | Border | bool | startsLine | Castbar_Skin, Database_Migrations, IconGrid_Render | the icon grid |
| 42 | `units.target.icons.borderColorFromSkin`: Use the skin's color | Units > Icons | Appearance | Border | bool | — | Castbar_Skin, Database_Migrations, IconGrid_Render | the icon grid |
| 43 | `units.target.icons.showCooldownText`: Show cooldown text | Units > Icons | Annotations | Cooldown text | bool | solo | IconGrid_Render, IconGrid_Ticker | the icon grid |
| 44 | `units.target.icons.cooldownTextFont`: Font | Units > Icons | Annotations | Cooldown text | string | disabledIf, startsLine | Database_Migrations, IconGrid_Render | the icon grid |
| 45 | `units.target.icons.cooldownTextSize`: Font size | Units > Icons | Annotations | Cooldown text | number | — | IconGrid_Render | the icon grid |
| 46 | `units.target.icons.cooldownTextColor`: Font color | Units > Icons | Annotations | Cooldown text | color | startsLine | IconGrid_Render | the icon grid |
| 47 | `units.target.icons.useClassColorCooldownText`: Use class color | Units > Icons | Annotations | Cooldown text | bool | — | IconGrid_Render | the icon grid |
| 48 | `units.target.icons.cooldownTextFlags`: Font flags | Units > Icons | Annotations | Cooldown text | string | — | Database_Migrations, IconGrid_Render | the icon grid |
| 49 | `units.target.icons.cooldownTextShadow`: Font shadow | Units > Icons | Annotations | Cooldown text | bool | disabledIf | IconGrid_Render | the icon grid |
| 50 | `units.target.icons.cooldownTextFontFromSkin`: Use the skin's font | Units > Icons | Annotations | Cooldown text | bool | startsLine | Database_Migrations, IconGrid_Render | the icon grid |
| 51 | `units.target.icons.cooldownTextColorFromSkin`: Use the skin's color | Units > Icons | Annotations | Cooldown text | bool | — | Database_Migrations, IconGrid_Render | the icon grid |
| 52 | `units.target.icons.cooldownTextShadowFromSkin`: Use the skin's shadow | Units > Icons | Annotations | Cooldown text | bool | — | Database_Migrations, IconGrid_Render | the icon grid |
| 53 | `units.target.icons.showCharges`: Show charges | Units > Icons | Annotations | Charges | bool | solo | IconGrid_Render | the icon grid |
| 54 | `units.target.icons.chargesOffsetX`: Charges X offset (px) | Units > Icons | Annotations | Charges | number | — | IconGrid_Render | the icon grid |
| 55 | `units.target.icons.chargesOffsetY`: Charges Y offset (px) | Units > Icons | Annotations | Charges | number | — | IconGrid_Render | the icon grid |
| 56 | `units.target.icons.showTooltip`: Show tooltip on hover | Units > Icons | Annotations | Tooltip | bool | — | IconGrid_Handle, IconGrid_Render | hover behavior over an icon (GameTooltip) |
| 57 | `units.target.icons.primaryGlowTrigger`: Primary glow trigger | Units > Icons | Ready glow | Effect | string | — | Compat, IconGrid_Render | the icon grid |
| 58 | `units.target.icons.secondaryGlowTrigger`: Secondary glow trigger | Units > Icons | Ready glow | Effect | string | — | Compat, IconGrid_Render | the icon grid |
| 59 | `units.target.icons.primaryGlowType`: Primary glow style | Units > Icons | Ready glow | Effect | string | disabledIf | IconGrid_Render | the icon grid |
| 60 | `units.target.icons.secondaryGlowType`: Secondary glow style | Units > Icons | Ready glow | Effect | string | disabledIf | IconGrid_Render | the icon grid |
| 61 | `units.target.icons.primaryGlowColor`: Primary glow color | Units > Icons | Ready glow | Effect | color | startsLine | IconGrid_Render | the icon grid |
| 62 | `units.target.icons.useClassColorPrimaryGlowColor`: Use class color | Units > Icons | Ready glow | Effect | bool | — | IconGrid_Render | the icon grid |
| 63 | `units.target.icons.primaryGlowColorFromSkin`: Use the skin's color | Units > Icons | Ready glow | Effect | bool | — | Database_Migrations, IconGrid_Render | the icon grid |
| 64 | `units.target.icons.secondaryGlowColor`: Secondary glow color | Units > Icons | Ready glow | Effect | color | startsLine | IconGrid_Render | the icon grid |
| 65 | `units.target.icons.useClassColorSecondaryGlowColor`: Use class color | Units > Icons | Ready glow | Effect | bool | — | IconGrid_Render | the icon grid |
| 66 | `units.target.icons.secondaryGlowColorFromSkin`: Use the skin's color | Units > Icons | Ready glow | Effect | bool | — | Database_Migrations, IconGrid_Render | the icon grid |
| 67 | `units.target.icons.primaryGlowButtonFrequency`: Primary frequency | Units > Icons | Ready glow | Button (rotating rays) | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 68 | `units.target.icons.secondaryGlowButtonFrequency`: Secondary frequency | Units > Icons | Ready glow | Button (rotating rays) | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 69 | `units.target.icons.primaryGlowProcDuration`: Primary duration (seconds) | Units > Icons | Ready glow | Proc (flipbook) | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 70 | `units.target.icons.secondaryGlowProcDuration`: Secondary duration (seconds) | Units > Icons | Ready glow | Proc (flipbook) | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 71 | `units.target.icons.primaryGlowProcStartAnim`: Primary start animation | Units > Icons | Ready glow | Proc (flipbook) | bool | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 72 | `units.target.icons.secondaryGlowProcStartAnim`: Secondary start animation | Units > Icons | Ready glow | Proc (flipbook) | bool | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 73 | `units.target.icons.primaryGlowPixelLines`: Primary lines | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 74 | `units.target.icons.secondaryGlowPixelLines`: Secondary lines | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 75 | `units.target.icons.primaryGlowPixelFrequency`: Primary frequency | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 76 | `units.target.icons.secondaryGlowPixelFrequency`: Secondary frequency | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 77 | `units.target.icons.primaryGlowPixelLength`: Primary line length (0 = automatic) | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 78 | `units.target.icons.secondaryGlowPixelLength`: Secondary line length (0 = automatic) | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 79 | `units.target.icons.primaryGlowPixelThickness`: Primary thickness (px) | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 80 | `units.target.icons.secondaryGlowPixelThickness`: Secondary thickness (px) | Units > Icons | Ready glow | Pixel border | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 81 | `units.target.icons.primaryGlowPixelBorder`: Primary dark border | Units > Icons | Ready glow | Pixel border | bool | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 82 | `units.target.icons.secondaryGlowPixelBorder`: Secondary dark border | Units > Icons | Ready glow | Pixel border | bool | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 83 | `units.target.icons.primaryGlowAutocastParticles`: Primary particles | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 84 | `units.target.icons.secondaryGlowAutocastParticles`: Secondary particles | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 85 | `units.target.icons.primaryGlowAutocastFrequency`: Primary frequency | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 86 | `units.target.icons.secondaryGlowAutocastFrequency`: Secondary frequency | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 87 | `units.target.icons.primaryGlowAutocastScale`: Primary scale | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 88 | `units.target.icons.secondaryGlowAutocastScale`: Secondary scale | Units > Icons | Ready glow | Auto cast sparkles | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 89 | `units.target.icons.primaryGlowXOffset`: Primary X offset (px) | Units > Icons | Ready glow | Offset | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 90 | `units.target.icons.secondaryGlowXOffset`: Secondary X offset (px) | Units > Icons | Ready glow | Offset | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 91 | `units.target.icons.primaryGlowYOffset`: Primary Y offset (px) | Units > Icons | Ready glow | Offset | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 92 | `units.target.icons.secondaryGlowYOffset`: Secondary Y offset (px) | Units > Icons | Ready glow | Offset | number | disabledIf, shownWhen | IconGrid_Render (via `Const.GLOW_KNOBS`) | the icon grid |
| 165 | `units.target.castbar.enabled`: Enable cast bar | Units > Cast bar | General | — | bool | solo | Castbar, Castbar_Events, Castbar_Handle, Cooldowns, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Visibility, KickCD, LauncherSetup, LifecycleSetup, Sim, SimStrip, UnitLabel, Units | the cast bar |
| 166 | `units.target.castbar.orientation`: Orientation | Units > Cast bar | General | — | string | — | Castbar, Castbar_Events, Castbar_Skin, Units | the cast bar |
| 167 | `units.target.castbar.growDirection`: Growth direction | Units > Cast bar | General | — | string | — | Castbar_Skin, Units | the cast bar |
| 168 | `units.target.castbar.showSpark`: Show spark | Units > Cast bar | General | — | bool | — | Castbar_Skin | the cast bar |
| 169 | `units.target.castbar.autoSize`: Auto-size to icon grid | Units > Cast bar | Size and position | Size | bool | solo | Castbar_Events, Castbar_Skin | the cast bar, sized from the icon grid |
| 170 | `units.target.castbar.width`: Cast bar width (px) | Units > Cast bar | Size and position | Size | number | — | Castbar, Castbar_Events, Castbar_Frame, Castbar_Handle, Castbar_Skin, IconGrid, IconGrid_Handle, IconGrid_Layout, Util | the cast bar |
| 171 | `units.target.castbar.height`: Cast bar height (px) | Units > Cast bar | Size and position | Size | number | — | Castbar_Events, Castbar_Frame, Castbar_Skin, IconGrid, IconGrid_Layout, IconGrid_Render | the cast bar |
| 172 | `units.target.castbar.anchorMode`: Anchor mode | Units > Cast bar | Size and position | Position | string | solo | Castbar_Events, Castbar_Frame, IconGrid_Handle, IconGrid_Render, SimStrip | the cast bar |
| 173 | `units.target.castbar.anchorPoint`: Anchor on primary icon | Units > Cast bar | Size and position | Position | string | shownWhen | Castbar_Frame, IconGrid_Handle | the cast bar |
| 174 | `units.target.castbar.castbarPoint`: Anchor on cast bar | Units > Cast bar | Size and position | Position | string | shownWhen | Castbar_Frame, IconGrid_Handle | the cast bar |
| 175 | `units.target.castbar.anchorOffsetX`: X offset (px) | Units > Cast bar | Size and position | Position | number | shownWhen | Castbar_Frame | the cast bar |
| 176 | `units.target.castbar.anchorOffsetY`: Y offset (px) | Units > Cast bar | Size and position | Position | number | shownWhen | Castbar_Frame | the cast bar |
| 177 | `units.target.castbar.iconPosition`: Icon position | Units > Cast bar | Size and position | Spell icon | string | — | Castbar_Skin | the cast bar |
| 178 | `units.target.castbar.iconSize`: Icon size (px) | Units > Cast bar | Size and position | Spell icon | number | — | Castbar, Castbar_Events, Castbar_Skin | the cast bar |
| 179 | `units.target.castbar.showName`: Show spell name | Units > Cast bar | Text | Spell name | bool | — | Castbar, Castbar_Skin | the cast bar |
| 180 | `units.target.castbar.namePosition`: Anchor | Units > Cast bar | Text | Spell name | string | — | Castbar_Skin | the cast bar |
| 181 | `units.target.castbar.nameOffsetX`: X offset (px) | Units > Cast bar | Text | Spell name | number | — | Castbar_Skin | the cast bar |
| 182 | `units.target.castbar.nameOffsetY`: Y offset (px) | Units > Cast bar | Text | Spell name | number | — | Castbar_Skin | the cast bar |
| 183 | `units.target.castbar.nameTruncate`: Truncate after (characters) | Units > Cast bar | Text | Spell name | number | — | Castbar, Castbar_Events, Castbar_Skin | the cast bar |
| 184 | `units.target.castbar.showTime`: Show cast time | Units > Cast bar | Text | Cast time | bool | — | Castbar, Castbar_Events, Castbar_Skin | the cast bar |
| 185 | `units.target.castbar.timePosition`: Anchor | Units > Cast bar | Text | Cast time | string | — | Castbar_Skin | the cast bar |
| 186 | `units.target.castbar.timeOffsetX`: X offset (px) | Units > Cast bar | Text | Cast time | number | — | Castbar_Skin | the cast bar |
| 187 | `units.target.castbar.timeOffsetY`: Y offset (px) | Units > Cast bar | Text | Cast time | number | — | Castbar_Skin | the cast bar |
| 188 | `units.target.castbar.font`: Font | Units > Cast bar | Text | Font (both texts) | string | disabledIf, startsLine | Castbar, Castbar_Skin, Constants, Database, Database_Migrations, IconGrid, IconGrid_Render, MediaSetup, SkinSetup, UnitLabel | the cast bar |
| 189 | `units.target.castbar.fontSize`: Font size | Units > Cast bar | Text | Font (both texts) | number | — | Castbar_Skin | the cast bar |
| 190 | `units.target.castbar.textColor`: Cast time color | Units > Cast bar | Text | Font (both texts) | color | startsLine | Castbar_Skin | the cast bar |
| 191 | `units.target.castbar.useClassColorText`: Use class color | Units > Cast bar | Text | Font (both texts) | bool | — | Castbar_Skin | the cast bar |
| 192 | `units.target.castbar.fontFlags`: Font flags | Units > Cast bar | Text | Font (both texts) | string | — | Castbar_Skin, Database_Migrations | the cast bar |
| 193 | `units.target.castbar.fontShadow`: Font shadow | Units > Cast bar | Text | Font (both texts) | bool | disabledIf | Castbar_Skin | the cast bar |
| 194 | `units.target.castbar.fontFromSkin`: Use the skin's font | Units > Cast bar | Text | Font (both texts) | bool | startsLine | Castbar_Skin, Database_Migrations, UnitLabel | the cast bar |
| 195 | `units.target.castbar.textColorFromSkin`: Use the skin's color | Units > Cast bar | Text | Font (both texts) | bool | — | Castbar_Skin, Database_Migrations | the cast bar |
| 196 | `units.target.castbar.fontShadowFromSkin`: Use the skin's shadow | Units > Cast bar | Text | Font (both texts) | bool | — | Castbar_Skin, Database_Migrations | the cast bar |
| 197 | `units.target.castbar.interruptible.statusBarTexture`: Bar texture | Units > Cast bar | Interruptible | Bar | string | disabledIf, startsLine | Castbar_Skin | the cast bar |
| 198 | `units.target.castbar.interruptible.barAlpha`: Bar opacity | Units > Cast bar | Interruptible | Bar | number | — | Castbar | the cast bar |
| 199 | `units.target.castbar.interruptible.barColor`: Bar color | Units > Cast bar | Interruptible | Bar | color | startsLine | Castbar_Skin | the cast bar |
| 200 | `units.target.castbar.interruptible.useClassColorBar`: Use class color | Units > Cast bar | Interruptible | Bar | bool | — | Castbar_Skin | the cast bar |
| 201 | `units.target.castbar.interruptible.statusBarTextureFromSkin`: Use the skin's texture | Units > Cast bar | Interruptible | Bar | bool | startsLine | Castbar_Skin, Database_Migrations | the cast bar |
| 202 | `units.target.castbar.interruptible.bgColor`: Background color | Units > Cast bar | Interruptible | Background | color | startsLine | Castbar_Skin | the cast bar |
| 203 | `units.target.castbar.interruptible.useClassColorBgColor`: Use class color | Units > Cast bar | Interruptible | Background | bool | — | Castbar_Skin | the cast bar |
| 204 | `units.target.castbar.interruptible.bgColorFromSkin`: Use the skin's color | Units > Cast bar | Interruptible | Background | bool | — | Castbar_Skin, Database_Migrations | the cast bar |
| 205 | `units.target.castbar.interruptible.nameTextColor`: Spell name color | Units > Cast bar | Interruptible | Spell name | color | startsLine | Castbar | the cast bar |
| 206 | `units.target.castbar.interruptible.useClassColorNameTextColor`: Use class color | Units > Cast bar | Interruptible | Spell name | bool | — | Castbar | the cast bar |
| 207 | `units.target.castbar.interruptible.nameTextColorFromSkin`: Use the skin's color | Units > Cast bar | Interruptible | Spell name | bool | — | Castbar, Database_Migrations | the cast bar |
| 208 | `units.target.castbar.interruptible.borderShow`: Show border | Units > Cast bar | Interruptible | Border | bool | startsLine | Castbar, IconGrid_Render | the cast bar |
| 209 | `units.target.castbar.interruptible.borderTexture`: Border style | Units > Cast bar | Interruptible | Border | string | disabledIf, startsLine | Castbar_Skin, IconGrid_Render | the cast bar |
| 210 | `units.target.castbar.interruptible.borderSize`: Border thickness (px) | Units > Cast bar | Interruptible | Border | number | disabledIf | Castbar_Skin, IconGrid_Render | the cast bar |
| 211 | `units.target.castbar.interruptible.borderColor`: Border color | Units > Cast bar | Interruptible | Border | color | startsLine | Castbar_Skin, IconGrid_Render | the cast bar |
| 212 | `units.target.castbar.interruptible.useClassColorBorder`: Use class color | Units > Cast bar | Interruptible | Border | bool | — | Castbar_Skin, IconGrid_Render | the cast bar |
| 213 | `units.target.castbar.interruptible.borderTextureFromSkin`: Use the skin's border | Units > Cast bar | Interruptible | Border | bool | startsLine | Castbar_Skin, Database_Migrations, IconGrid_Render | the cast bar |
| 214 | `units.target.castbar.interruptible.borderColorFromSkin`: Use the skin's color | Units > Cast bar | Interruptible | Border | bool | — | Castbar_Skin, Database_Migrations, IconGrid_Render | the cast bar |
| 215 | `units.target.castbar.uninterruptible.statusBarTexture`: Bar texture | Units > Cast bar | Non-interruptible | Bar | string | disabledIf, startsLine | Castbar_Skin | the cast bar |
| 216 | `units.target.castbar.uninterruptible.barAlpha`: Bar opacity | Units > Cast bar | Non-interruptible | Bar | number | — | Castbar | the cast bar |
| 217 | `units.target.castbar.uninterruptible.barColor`: Bar color | Units > Cast bar | Non-interruptible | Bar | color | startsLine | Castbar_Skin | the cast bar |
| 218 | `units.target.castbar.uninterruptible.useClassColorBar`: Use class color | Units > Cast bar | Non-interruptible | Bar | bool | — | Castbar_Skin | the cast bar |
| 219 | `units.target.castbar.uninterruptible.statusBarTextureFromSkin`: Use the skin's texture | Units > Cast bar | Non-interruptible | Bar | bool | startsLine | Castbar_Skin, Database_Migrations | the cast bar |
| 220 | `units.target.castbar.uninterruptible.bgColor`: Background color | Units > Cast bar | Non-interruptible | Background | color | startsLine | Castbar_Skin | the cast bar |
| 221 | `units.target.castbar.uninterruptible.useClassColorBgColor`: Use class color | Units > Cast bar | Non-interruptible | Background | bool | — | Castbar_Skin | the cast bar |
| 222 | `units.target.castbar.uninterruptible.bgColorFromSkin`: Use the skin's color | Units > Cast bar | Non-interruptible | Background | bool | — | Castbar_Skin, Database_Migrations | the cast bar |
| 223 | `units.target.castbar.uninterruptible.nameTextColor`: Spell name color | Units > Cast bar | Non-interruptible | Spell name | color | startsLine | Castbar | the cast bar |
| 224 | `units.target.castbar.uninterruptible.useClassColorNameTextColor`: Use class color | Units > Cast bar | Non-interruptible | Spell name | bool | — | Castbar | the cast bar |
| 225 | `units.target.castbar.uninterruptible.nameTextColorFromSkin`: Use the skin's color | Units > Cast bar | Non-interruptible | Spell name | bool | — | Castbar, Database_Migrations | the cast bar |
| 226 | `units.target.castbar.uninterruptible.borderShow`: Show border | Units > Cast bar | Non-interruptible | Border | bool | startsLine | Castbar, IconGrid_Render | the cast bar |
| 227 | `units.target.castbar.uninterruptible.borderTexture`: Border style | Units > Cast bar | Non-interruptible | Border | string | disabledIf, startsLine | Castbar_Skin, IconGrid_Render | the cast bar |
| 228 | `units.target.castbar.uninterruptible.borderSize`: Border thickness (px) | Units > Cast bar | Non-interruptible | Border | number | disabledIf | Castbar_Skin, IconGrid_Render | the cast bar |
| 229 | `units.target.castbar.uninterruptible.borderColor`: Border color | Units > Cast bar | Non-interruptible | Border | color | startsLine | Castbar_Skin, IconGrid_Render | the cast bar |
| 230 | `units.target.castbar.uninterruptible.useClassColorBorder`: Use class color | Units > Cast bar | Non-interruptible | Border | bool | — | Castbar_Skin, IconGrid_Render | the cast bar |
| 231 | `units.target.castbar.uninterruptible.borderTextureFromSkin`: Use the skin's border | Units > Cast bar | Non-interruptible | Border | bool | startsLine | Castbar_Skin, Database_Migrations, IconGrid_Render | the cast bar |
| 232 | `units.target.castbar.uninterruptible.borderColorFromSkin`: Use the skin's color | Units > Cast bar | Non-interruptible | Border | bool | — | Castbar_Skin, Database_Migrations, IconGrid_Render | the cast bar |
| 301 | `units.target.label.show`: Show label | Units > Text label | General | — | bool | — | Castbar, Castbar_Frame, Castbar_Handle, Castbar_Skin, Compat, Constants, Cooldowns, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Visibility, KickCD, LauncherSetup, LifecycleSetup, PerfSetup, Sim, SimDrivers, SimStrip, SkinSetup, UnitLabel, Units | the text label |
| 302 | `units.target.label.text`: Label text | Units > Text label | General | — | string | alwaysPerUnit | Castbar, Castbar_Frame, Castbar_Handle, Castbar_Skin, Constants, Cooldowns, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Ticker, KickCD, LauncherSetup, PerfSetup, Sim, SimDrivers, SimStrip, SkinSetup, UnitLabel, Units | the text label |
| 303 | `units.target.label.style.attach`: Attach to | Units > Text label | Placement | Position | string | solo | IconGrid_Handle, IconGrid_Render, SkinSetup, UnitLabel | the label, attached to the grid or the cast bar |
| 304 | `units.target.label.style.relPoint`: Attached widget anchor point | Units > Text label | Placement | Position | string | — | UnitLabel | the text label |
| 305 | `units.target.label.style.point`: Label anchor point | Units > Text label | Placement | Position | string | — | Castbar, Castbar_Events, Castbar_Frame, Castbar_Handle, Castbar_Skin, Constants, Cooldowns, Database_Migrations, EnvSetup, IconGrid, IconGrid_Handle, IconGrid_Render, IconGrid_Ticker, KickCD, LifecycleSetup, PerfSetup, UnitLabel, Util | the text label |
| 306 | `units.target.label.style.offsetX`: X offset (px) | Units > Text label | Placement | Position | number | — | Castbar_Skin, UnitLabel | the text label |
| 307 | `units.target.label.style.offsetY`: Y offset (px) | Units > Text label | Placement | Position | number | — | UnitLabel | the text label |
| 308 | `units.target.label.style.justifyH`: Horizontal alignment | Units > Text label | Placement | Alignment | string | — | UnitLabel | the text label |
| 309 | `units.target.label.style.justifyV`: Vertical alignment | Units > Text label | Placement | Alignment | string | — | UnitLabel | the text label |
| 310 | `units.target.label.style.rotation`: Rotation (degrees) | Units > Text label | Placement | Alignment | number | — | Castbar_Skin, SimScenario, UnitLabel | the text label |
| 311 | `units.target.label.style.font`: Font | Units > Text label | Font | — | string | disabledIf, startsLine | Castbar, Castbar_Skin, Constants, Database, Database_Migrations, IconGrid, IconGrid_Render, MediaSetup, SkinSetup, UnitLabel | the text label |
| 312 | `units.target.label.style.size`: Font size | Units > Text label | Font | — | number | — | Castbar, Castbar_Events, Castbar_Handle, Castbar_Skin, Database, Database_Migrations, IconGrid, IconGrid_Handle, IconGrid_Layout, IconGrid_Render, SkinSetup, UnitLabel | the text label |
| 313 | `units.target.label.style.color`: Label color | Units > Text label | Font | — | color | startsLine | Castbar, Castbar_Events, Castbar_Frame, Castbar_Skin, Compat, Constants, CoreSetup, Database, Database_Migrations, IconGrid_Render, IconGrid_Ticker, KickCD, LauncherSetup, SimStrip, SkinSetup, UnitLabel, Units, Util | the text label |
| 314 | `units.target.label.style.useClassColor`: Use class color | Units > Text label | Font | — | bool | — | IconGrid_Render, UnitLabel | the text label |
| 315 | `units.target.label.style.flags`: Font flags | Units > Text label | Font | — | string | — | Castbar_Skin, Database, Database_Migrations, IconGrid_Render, IconGrid_Visibility, SkinSetup, State, UnitLabel | the text label |
| 316 | `units.target.label.style.shadow`: Font shadow | Units > Text label | Font | — | bool | disabledIf | Castbar_Skin, Cooldowns, IconGrid, IconGrid_Render, SkinSetup, UnitLabel | the text label |
| 317 | `units.target.label.style.fontFromSkin`: Use the skin's font | Units > Text label | Font | — | bool | startsLine | Castbar_Skin, Database_Migrations, UnitLabel | the text label |
| 318 | `units.target.label.style.colorFromSkin`: Use the skin's color | Units > Text label | Font | — | bool | — | Database_Migrations, UnitLabel | the text label |
| 319 | `units.target.label.style.shadowFromSkin`: Use the skin's shadow | Units > Text label | Font | — | bool | — | Castbar_Skin, Database_Migrations, IconGrid_Render, UnitLabel | the text label |

### Library drop-ins

| Drop-in | Where it lands | Takes `page` / `group` / words from |
|---|---|---|
| `H.MasterControls{…}` (`settings/General.lua:70`) | General > Master controls, rows 1–8 and the closing *Reset position* / *Reset all settings* pair (`masterTail`, an `afterGroup`) | Page `general` and group `H.MASTER_GROUP` come from the composer, and so do all labels and tooltips. The host passes `lockIsPreview`, `isSimMode` / `toggleSim` and the two stored defaults. The visibility value list is the one ratified override (`settings/General.lua:107-122`). |
| `H.AppearanceTab{…}` (`settings/General.lua:288`) | General > Skin, a host tab keyed `Appearance`. The eight `skin.*` rows (12–19) are `skipRender` and filed under that key. | Every word is the library's (`OptionsAppearance.lua`). The host supplies `get` and `set` only. |
| `H.FontGroup`, `H.BorderGroup`, `H.BarGroup`, `H.ColorPair` | Icons > Appearance > Border, Icons > Annotations > Cooldown text, Cast bar > Text > Font (both texts), Cast bar > Interruptible and Non-interruptible (all four blocks), Text label > Font | The host passes page, group, subgroup and keys. Labels are the composer's except two overrides: `labels.fontColor = "Cast time color"` (`settings/Castbar.lua:496`) and `labels.fontColor = "Label color"` (`settings/Label.lua:213`). |
| `O.PageBanner{ acts }` (`Helpers.RenderUnitPanel`) | Units page band: `[Unit] [Enable this unit] [Link to Target]* [Copy from Target]*` | Rows 9–11 stay stamped `panel = "general"`, a recorded choice (item 020, KIC-L01). |
| `O.NavRail` | Units page rail: Icons · Cast bar · Text label (`GRID_ORDER`, `settings/Panel_Render.lua:325`) | Host labels. |
| `O.IdList` / reorder (`settings/Spells.lua`) | Spells: one host tab `Spell list` (`settings/Spells.lua:728`) | No schema rows. Spell entries are bespoke (`architecture-§5` register row). |

### Host tabs and hooks

- **General:** `opts.tabs = { skinTab }`. `afterGroup = { [MASTER_GROUP] = masterTail }`.
  `untabbedSkipRender = true` keeps the `Units` group (rows 9–11, all `skipRender`) off the strip.
  The Defaults tooltip (`settings/General.lua:401`) names *Master controls and Simulator*, plus
  the three band rows. Skin is left out (the seam's `resetExempt`, `settings/SchemaSetup.lua:481`).
- **Units:** no `afterGroup` or `afterSubgroup` on any entry. The linked-Focus branch
  (`Helpers.RenderLinkedUnit`) draws its strip by hand from the same groups. Defaults restores the
  active entry for the band's unit (`Helpers.RestoreGridSection`, register row). Its tooltip is
  `settings/Grid.lua:37`.
- **Spells:** one host tab and a two-row band (register row).
- **Profiles:** AceDBOptions draws the whole page.
- **Pages behind an optional library:** none. `settings/General.lua:427` and
  `settings/Grid.lua:53` register whenever `NS.RegisterOptionsPage` exists, and the degraded stub
  defines it (`settings/OptionsSetup.lua:537`).

### Duplicates

None. No control is drawn on two pages. KickCD ships no `Bindings.xml`, so there is no Keybindings
tab to duplicate. The band's three rows are drawn only in the band, since item 020 removed the old
General > Units tab.

### Location strings

- `settings/Slash.lua:233-235`: `Units > Icons`, `Units > Cast bar`, `Units > Text label`, which
  name the Defaults buttons in `/kcd reset` hints. All three are correct.
- `settings/Grid.lua:37` and `settings/General.lua:401`: the WS-33 disclosures name *the General
  page's Defaults* and *the Units page's band*. Both are correct.
- No `Needs <row>.` dependent-row tail exists in `locales/enUS.lua` or under `settings/`. The
  dependent rows (the border style rows under *Show border*, the cooldown text font under *Show
  cooldown text*, the glow knobs under their trigger) each sit on their parent's tab, so
  `options-ui-§21` asks for no location tail.

## 1.2 The renderer's rules, read from `libs/LibKa0s/`

- **Tab order.** The strip has one tab per `group`, in declaration order across every row
  registered for the page. Host tabs come after that. **A host tab whose key matches a group
  takes that group's place** and does not go last (`OptionsTabbed.lua:93-113`, `collectTabs`).
  `placeTab` honors `before` only for a host tab that matches no group (`OptionsTabbed.lua:83-88`).
  So General's Skin tab sits wherever the first `Appearance` row is declared.
- **Subsection headings.** A heading is drawn when `row.subgroup` differs from the previous row's.
  The tracker resets at each group boundary (`OptionsFlow.lua:80-111`). So a subgroup that comes
  back after another subgroup inside one group draws its heading twice.
- **Rows with no `subgroup`.** They draw no heading. That is how *Enable cast bar*, *Show label*
  and the Text label Font tab lead unheaded.
- **Hooks.** `afterGroup` fires once, after a group's last row (`endGroup`, `OptionsFlow.lua:165-171`).
  `afterSubgroup` fires on a block's last row and is keyed by group and name
  (`OptionsFlow.lua:173-191`). A `skipRender` last row still closes its group, because the loop
  walks every row.
- **Host tabs.** These are appended after the schema tabs, or put before the tab named in `before`.
  The exception is a host tab keyed by a group, which takes that group's slot (above).

## 1.3 Diagnosis

Each item names the row, its tab, and what the player meets.

**D1. Skin is not the General page's last tab.** The strip reads `Master controls | Skin |
Simulator` (`tests/test_options_panel_degraded.lua:195-207` pins three tabs). The Skin rows are
declared at `settings/General.lua:303-345`, before the Simulator row at `:350`. The host tab takes
the `Appearance` group's slot (see *1.2 The renderer's rules*), so Skin lands second. `skinning-§3` says Skin is the
General page's **last** tab where there is no Keybindings tab, and it is a MUST. The cause is
R3-SIM-KC (`691a52f`, 2026-11-03), which appended Simulator without weighing the Skin rule. Its
commit records no ruling. The file header (`settings/General.lua:3`) still says *TWO tabs*, and
signed-off smoke row PANEL-31 (`docs/smoke-tests.md:370`) still says two tabs.

**D2. Simulator is a one-row tab.** `sim.stepDelay` is the tab's only row (row 20). `options-ui-§13`
says a tab SHOULD hold at least two lines, with four exceptions, and a Simulator tab is not one of
them. `options-ui-§21` (*Shared family names*) puts the pacing row "under a heading or tab named
exactly *Simulator*". `options-ui-§15` rules out the remaining home, because "a simulator or
developer knob is never an extra". On a General page whose only other schema tab is Master
controls, the row has no home that satisfies all three. **This is a gap in the standard, not
something this rework can fix.** It is filed in the gap ledger.

**D3. Spell name color is not on the Text tab.** On Cast bar > Text > Spell name, a player finds
*Show spell name*, *Anchor*, the offsets and *Truncate after*. The Font (both texts) block below
has only *Cast time color*. The spell name's color is per cast state, so it lives on the
Interruptible and Non-interruptible tabs (rows 205 and 223, `settings/Castbar.lua:574-584` and
`:620-630`). Nothing on the Text tab says so. *Show spell name*'s tooltip is *"Display the cast
spell's name on the bar."* (`settings/Castbar.lua:410-413`). This is the pattern where one
subject's inputs sit on two tabs and nothing says where the other half is.

**D4. The per-state tabs order their blocks off the house order.** Interruptible and
Non-interruptible each read `Bar | Background | Spell name | Border`. `options-ui-§16` (*Block
order on a styled tab*, SHOULD) gives `Fill`, `Font`, `Background`, `Border`. Spell name is the
font color, so it belongs before Background. The same section (*One tab per styled surface*,
SHOULD) names the bar block's subsection *Fill*. Under a tab named for a cast state, a *Bar*
heading over the bar's fill rows is the near-miss that rule fixes.

**D5. *Annotations* is jargon (carried over from item 020).** Icons > Annotations holds the
cooldown text (show switch and font block), the charges badge (switch and offsets) and *Show
tooltip on hover*. A player who wants the cooldown numbers bigger will not look for "Annotations".
`options-ui-§16` (*A show toggle leads its block*, a MUST bullet) says "a tab styling a surface's
text is named *Text*". The owner declined `KIC-L15` (*Text and tooltip*) on 2026-10-24, and that
decline is not re-litigated here. The open question is whether the MUST sentence now binds this
tab, which needs either a rename or a register row.

**D6. *Tooltip* is a one-row subsection.** Icons > Annotations > Tooltip holds only *Show tooltip on
hover* (row 56). `options-ui-§7` says a one-row subsection SHOULD merge unless its heading says
something the label does not. Here the heading repeats the label. The tab is in the host's
`TAB_MIXED` set, so every row needs a subgroup, and the row's only neighbors are text blocks it is
not part of. It stays as it is unless D5 moves it.

**D7. *Label color* departs from the composed label.** In Text label > Font, the composed font block's
color row is relabeled *Label color* (`settings/Label.lua:213`, and its skin companion at `:218`).
`options-ui-§16` (*The canonical labels bind*, MUST) keeps *Font color* and lets a color label name
its text "only where the block colors one of several texts". This block colors one text, the
label. *Cast time color* is the legitimate case: one block, two texts.

**D8. *Text label > Font* against the *Text* naming.** The same `options-ui-§16` sentence as D5
would rename this tab *Text*. On an entry whose whole surface is a text, *Text label > Text* would
hold the font block but not *Label text* (General, row 302, kept there as identity and
`alwaysPerUnit`). The standard does not address a text-only surface. This is filed as a gap, and
the tab stays *Font*.

**Checked and not confusing.** The Units page band, the rail and the strip match `options-ui-§13`
and `options-ui-§14`. Each strip on the rail is at or below the six-label ceiling (Cast bar has
five). There are four sub-pages, General · Units · Spells · Profiles, which is under
`options-ui-§4`'s five. No group resumes after the strip has left it. No subgroup is split.
Dependent rows sit on their parents' tabs. Ready glow's 36 rows are cut down by `shownWhen` to the
picked styles (`options-ui-§22`). Cast bar > General (*Enable cast bar*, *Orientation*, *Growth
direction*, *Show spark*) is the entry's switch and identity tab, and item 020 already emptied it
of size rows.
