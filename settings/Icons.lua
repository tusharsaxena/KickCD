-- settings/Icons.lua
--
-- The Units page's Icons entry (KickCD#33). Pure schema: every widget is a row in
-- KickCD.Settings.Schema; the Units page (settings/Grid.lua) draws it through
-- Helpers.RenderGridPage, which pins the Unit picker into the band, draws the rail, and hands the rows to
-- Helpers.RenderTabbedSchema -- five tabs (Visibility, the unit's own visibility
-- mode, first since the 2026-12-24 settings rework's SC-8; then Size and layout,
-- Appearance, Annotations, Ready glow; item 020 merged Sizing with Layout and
-- Visual states with Border), partitioned from `group` in declaration order (options-ui-§13). Adding an option means adding one row INSIDE the run
-- its group already owns: a row filed after the array has left that group
-- prints the tab a second time further down.
--
-- The border block, both annotation font blocks (the countdown's and, since the
-- 2026-12-24 settings coverage run's SC-2, the charges badge's under its own Charges
-- font heading) and every color swatch are COMPOSED (libs/LibKa0s/OptionsCompose.lua), not written out: options-ui-§16
-- and options-ui-§17 make the row set, its order and the class-color companion the
-- collection's rather than this page's. H.AddComposed stamps the host's own
-- `panel` / `section` / `unit` onto what comes back and appends it in place.
--
-- The 2026-12-24 settings coverage run (docs/settings-coverage/2026-12-24/) added, each at a new
-- path whose default is what the grid drew before: Show cooldown swipe and Dim text with the icon
-- (Appearance > States; SC-4, SC-27), the countdown's X and Y offsets (Annotations > Cooldown text;
-- SC-1), Show item count and Charges anchor point (Annotations > Charges; SC-31, SC-7) and the
-- Charges font block (SC-2).

local _, NS = ...
local L      = NS.L
local H      = NS.Settings.Helpers
local Store  = NS.Settings.Store

-- Through the seam's registry (settings/SchemaSetup.lua), so Store.FindRow
-- indexes the row the moment it lands.
local function add(t) Store.AddRows({ t }) end

-- A color's or a shadow's "Use the skin's ..." row (settings/SchemaSetup.lua), for a block's `extra`.
local SkinRow = NS.Settings.SkinCompanionRow

-- options-ui-§21's dependent tail on a hand-written row: " Needs <label>." or, with a location,
-- " Needs <label> (<where>)." The composed blocks take the same words through `needs`; their
-- `extra` skin companions are the host's rows, so they take it here (OptionsCompose minor 22).
local function needs(row, label, where)
    local tail = where and L["Needs %s (%s)."]:format(label, where) or L["Needs %s."]:format(label)
    row.desc = row.desc .. " " .. tail
    return row
end

-- Per-unit row generation ---------------------------------------------
-- Every row below is built once per unit in NS.Units.LIST (target,
-- focus): the row's `path` is prefixed with "units.<unit>." and tagged
-- `unit = unit` so Helpers.SchemaForPanel/RenderSchema can filter to
-- only the currently-selected unit's rows (Panel.lua). `section` stays
-- "icons" for every row — both grids react to an `icons` CONFIG_CHANGED
-- and resolve their own unit's data via NS.Units.Icons(unit).
local function addUnitRows(unit)

-- The two arguments every composed block on this page takes: where its stored
-- paths hang, and the host row fields H.AddComposed stamps onto what comes back
-- (settings/Panel.lua). Hoisted per unit so no composer call restates them.
local PREFIX = "units." .. unit .. ".icons."
local STAMP  = { panel = "icons", section = "icons", unit = unit }

-- Layout helpers ----------------------------------------------------
--
-- Layout is built up in three independent steps, picked from three
-- dropdowns/sliders below in order:
--   1. Anchor point — which side+alignment of the primary the secondary
--      block attaches to (12 options).
--   2. Grow direction — fill order inside the block as a compound
--      "<primary>_<secondary>" enum (8 options, all 8 always available).
--   3. Rows × Cols — vertical/horizontal extent of the block.
-- Anchor and grow are orthogonal: any anchor works with any grow.

-- Frame-anchor dropdown options. Sourced from H.AnchorValues so the
-- Icons grid anchor and the Cast bar position anchors share an
-- identical 13-option list. The IconGrid's parseAnchor / placeBlock
-- accept both the new `_MIDDLE` value tokens and legacy `_CENTER`
-- tokens (older saved profiles).
local ANCHOR_VALUES = H.AnchorValues()
local ANCHOR_VALUES_ORDER = H.AnchorOrder()

-- The charges badge's nine anchor points (SC-7), in core/Constants.lua's order.
local CHARGES_ANCHOR_LABELS = {
    TOPLEFT = L["Top left"], TOP = L["Top"], TOPRIGHT = L["Top right"],
    LEFT = L["Left"], CENTER = L["Center"], RIGHT = L["Right"],
    BOTTOMLEFT = L["Bottom left"], BOTTOM = L["Bottom"], BOTTOMRIGHT = L["Bottom right"],
}

local GROW_VALUES = {
    ["right_down"] = L["First right then down"],
    ["right_up"] = L["First right then up"],
    ["left_down"] = L["First left then down"],
    ["left_up"] = L["First left then up"],
    ["down_right"] = L["First down then right"],
    ["down_left"] = L["First down then left"],
    ["up_right"] = L["First up then right"],
    ["up_left"] = L["First up then left"],
}
local GROW_VALUES_ORDER = {
    "right_down",
    "right_up",
    "left_down",
    "left_up",
    "down_right",
    "down_left",
    "up_right",
    "up_left",
}

-- Visibility (SC-8, settings-coverage/2026-12-24; a new FIRST tab through the settings rework of the
-- same day, docs/settings-rework/2026-12-24/) ---------------------------------------------
-- The unit's own visibility mode, over General visibility. Stored at units.<u>.visibility, per unit
-- and never link-resolved (NS.Units.VisibilityMode), so the row is alwaysPerUnit and a linked Focus
-- still draws it. It reaches the unit's grid, its cast bar and the label parented to the grid.
-- Section "general": the grid's and the bar's general branches re-evaluate visibility, as a
-- General visibility change does. Declared first, so its tab leads the Icons strip.
local VISIBILITY_VALUES = {
    general                      = L["Same as General visibility"],
    always                       = L["Always"],
    in_combat                    = L["In combat"],
    target_casting               = L["When the tracked unit is casting"],
    target_casting_interruptible = L["When the tracked unit is casting an interruptible spell"],
}
add{
    panel = "icons", section = "general", unit = unit, group = L["Visibility"],
    alwaysPerUnit = true,
    path  = "units."..unit..".visibility", type = "string",
    label = L["Unit visibility"],
    desc = L["When this unit's displays (its icon grid, cast bar and label) are shown. Same as General visibility follows General visibility on the General page > Master controls. Enable KickCD still wins. Default: Same as General visibility."],
    default = "general",
    values  = VISIBILITY_VALUES,
    sorting = { "general", "always", "in_combat", "target_casting", "target_casting_interruptible" },
}

-- Size and layout ----------------------------------------------------
-- ONE TAB since item 020 (KIC-L08): how big the block is and where it sits is
-- one question, and the Cast bar entry already answers its own version on one
-- "Size and position" tab. Two subjects, so two subsection headings
-- (options-ui-§7):
--     Size             [Primary size (px)]          | [Secondary size (% of primary)]
--                      [Icon spacing (px)]          | [Icon crop (%)]
--     Secondary block  [Primary icon anchor point]  | [Growth direction]
--                      [Rows]                       | [Columns]
--                      [X offset (px)]              | [Y offset (px)]
-- The Secondary block heading carries the context the two long labels used to
-- spell out in parentheses (KIC-L09).
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Size"],
    path  = "units."..unit..".icons.primarySize", type = "number",
    label = L["Primary size (px)"],
    desc = L["Width and height of the primary icon, in pixels. Default: 64 px."],
    default = 64, min = 24, max = 96, step = 2, fmt = "%d px",
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Size"],
    path  = "units."..unit..".icons.secondarySize", type = "number",
    -- A percent readout over the stored fraction (isPercent, display only; PF-8 of the 2026-12-25
    -- settings review): the value, its range and its step are what they were.
    label = L["Secondary size (% of primary)"],
    desc = L["Width and height of each secondary icon, as a share of the primary icon's size. Default: 50%."],
    default = 0.5, min = 0.4, max = 1.0, step = 0.05, isPercent = true,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Size"],
    path  = "units."..unit..".icons.gap", type = "number",
    label = L["Icon spacing (px)"],
    desc = L["Gap between the icons, in pixels. Default: 0 px."],
    default = 0, min = 0, max = 24, step = 1, fmt = "%d px",
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Size"],
    path  = "units."..unit..".icons.zoom", type = "number",
    -- Icon crop (%), with a percent readout (isPercent, display only; PF-7 of the 2026-12-25 settings
    -- review): the stored fraction, its range and its step are what they were, and the path keeps
    -- the old name `zoom`, because a label change is never a migration (options-ui-§21).
    label = L["Icon crop (%)"],
    desc = L["How much of each icon's edge is cropped away. 8% trims the game's own icon border. Default: 10%."],
    -- The minimum is the library's ICON_CROP (0.08): game icon art never draws looser (the owner's
    -- R11), and IconGrid_Render floors a stored lower value at draw time, so 0..0.07 did nothing.
    default = 0.10, min = NS.ICON_CROP, max = 0.25, step = 0.01, isPercent = true,
}

add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.anchor", type = "string",
    label = L["Primary icon anchor point"],
    desc = L["The point of the primary icon the secondary block is pinned to. Default: Right middle."],
    default = "RIGHT_MIDDLE",
    values  = ANCHOR_VALUES, sorting = ANCHOR_VALUES_ORDER,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.secondaryGrow", type = "string",
    label = L["Growth direction"],
    desc = L["Which way new icons are added to the secondary block: the first direction fills a line, and the second picks where the next line starts. Default: First down then right."],
    default = "down_right",
    values  = GROW_VALUES, sorting = GROW_VALUES_ORDER,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.secondaryRows", type = "number",
    label = L["Rows"],
    desc = L["How many rows of icons the secondary block has. Default: 2."],
    default = 2, min = 1, max = 6, step = 1, fmt = "%d",
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.secondaryCols", type = "number",
    label = L["Columns"],
    desc = L["How many columns of icons the secondary block has. Default: 3."],
    default = 3, min = 1, max = 12, step = 1, fmt = "%d",
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.secondaryOffsetX", type = "number",
    label = L["X offset (px)"],
    desc = L["Horizontal offset of the secondary block from the anchor, in pixels (positive = right). Default: 0 px."],
    default = 0, min = -100, max = 100, step = 1, fmt = "%d px",
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Size and layout"],
    subgroup = L["Secondary block"],
    path  = "units."..unit..".icons.secondaryOffsetY", type = "number",
    -- The sign is the opposite of every other Y slider in the addon
    -- (IconGrid_Layout.lua: positive = down). The tooltip says so; the label's parenthesis holds a
    -- unit and a sentinel only (options-ui-§21; PF-9 of the 2026-12-25 settings review, which
    -- reverses KIC-L11's label warning). The sign itself is behavior and stays.
    label = L["Y offset (px)"],
    desc = L["Vertical offset of the secondary block from the anchor, in pixels. Positive moves it down, the opposite of the addon's other Y offsets. Default: 0 px."],
    default = 0, min = -100, max = 100, step = 1, fmt = "%d px",
}

-- Size and layout > Position (SC-5, settings-coverage/2026-12-24): the grid's typed position, at
-- the anchor a drag writes (units.<u>.anchors.icons, per unit and never link-resolved, so the rows
-- are alwaysPerUnit and a linked Focus still draws them). Section "general": IconGrid's general
-- branch re-anchors every grid from its own anchor, as a drag's announce does.
local gridAnchor = NS.DEFAULT_PROFILE.units[unit].anchors.icons
add{
    panel = "icons", section = "general", unit = unit, group = L["Size and layout"],
    subgroup = L["Position"], alwaysPerUnit = true,
    path  = "units."..unit..".anchors.icons.x", type = "number",
    label = L["X position (px)"],
    desc = L["Where the icon grid sits, in pixels from its anchor point on the screen (positive = right). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."]:format(gridAnchor.x),
    default = gridAnchor.x, min = -2000, max = 2000, step = 1, fmt = "%d px",
    startsLine = true,
}
add{
    panel = "icons", section = "general", unit = unit, group = L["Size and layout"],
    subgroup = L["Position"], alwaysPerUnit = true,
    path  = "units."..unit..".anchors.icons.y", type = "number",
    label = L["Y position (px)"],
    desc = L["Where the icon grid sits, in pixels from its anchor point on the screen (positive = up). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."]:format(gridAnchor.y),
    default = gridAnchor.y, min = -2000, max = 2000, step = 1, fmt = "%d px",
}

-- Appearance -----------------------------------------------------------
-- ONE TAB since item 020 (KIC-L12): Visual states and Border were two five-row
-- tabs about how one icon looks. Two subjects, two headings (options-ui-§7):
--     States  [Ready opacity]  | [Cooldown opacity]
--             [Cooldown color] | [Use class color]
--             [Suppress GCD swipe and text]
--     Border  the composed block, unchanged
add{
    panel = "icons", section = "icons", unit = unit, group = L["Appearance"],
    subgroup = L["States"],
    path  = "units."..unit..".icons.readyAlpha", type = "number",
    label = L["Ready opacity"],
    desc = L["Opacity of the icon while its spell is ready. Default: 100%."],
    default = 1.0, min = 0.0, max = 1.0, step = 0.05, isPercent = true,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Appearance"],
    subgroup = L["States"],
    path  = "units."..unit..".icons.cooldownAlpha", type = "number",
    label = L["Cooldown opacity"],
    desc = L["Opacity of the icon while its spell is on cooldown. Default: 25%."],
    default = 0.25, min = 0.0, max = 1.0, step = 0.05, isPercent = true,
}
-- The cooldown tint and its class-color companion (options-ui-§17). Composed
-- rather than hand-paired, because the composer sets `startsLine` on the swatch:
-- the pair then cannot be split across two lines by an odd number of widgets
-- above it, which is what "immediately to its right" actually requires.
--
-- classColorSource = "player", and THE PATH DOES NOT DECIDE THAT. Every icon on
-- this grid lives under `units.<unit>.` and draws the PLAYER'S OWN interrupt
-- cooldowns -- modules/Cooldowns.lua's ResolveClassSpec and
-- modules/IconGrid.lua's getActiveSpecKey both key the watched list on
-- UnitClass("player") -- so the class this tint means is the player's, on the
-- Focus page exactly as on the Target one.
H.AddComposed(H.ColorPair{
    prefix     = PREFIX,   page  = "icons", group = L["Appearance"],
    subgroup   = L["States"],
    -- The label says color, the glossary's word (options-ui-§33; PF-12 of the 2026-12-25 settings
    -- review); the stored key keeps its old name.
    key        = "cooldownTint", label = L["Cooldown color"],
    defaults   = { cooldownTint = { r = 1, g = 0.4, b = 0.4, a = 1 } },
    classColor = { source = "player" },
    -- A warning tint no skin moves (owner D5 "leave warning tints", docs/2026-11-01-FULL_SKINNING
    -- 00_PLAN.md:12; skinning-§9 meaning colors), so no cooldownTintFromSkin (OptionsCompose minor 20).
    colorFromSkin = false,
}, STAMP)
add{
    panel = "icons", section = "icons", unit = unit, group = L["Appearance"],
    subgroup = L["States"],
    path  = "units."..unit..".icons.suppressGCDSwipe", type = "bool",
    label = L["Suppress GCD swipe and text"],
    -- Classified by the cooldown's TOTAL length (IconGrid_Render's evaluateByTotal, through
    -- core/Compat.lua's duration shim on Forever), not by the time left (PF-13 of the 2026-12-25
    -- settings review).
    desc = L["Hide the cooldown swipe and countdown text on a cooldown 1.6 seconds long or shorter, which is the global cooldown. The icon still returns to its ready opacity and color. Default: on."],
    default = true,
}
-- SC-4 and SC-27 (settings-coverage/2026-12-24): how a cooldown looks, so beside the rows above.
-- Both default to what the icon drew before they existed (options-ui-§26). Read on the config pass
-- (Icon:ApplyTextConfig), never per tick: the ticker reads the icon's cached `_dimArt`.
add{
    panel = "icons", section = "icons", unit = unit, group = L["Appearance"],
    subgroup = L["States"],
    path  = "units."..unit..".icons.showCooldownSwipe", type = "bool",
    label = L["Show cooldown swipe"],
    desc = L["Show the radial swipe over an icon while its spell is on cooldown or recharging. While it is off, the cooldown opacity, color and text still show the cooldown. Default: on."],
    default = true,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Appearance"],
    subgroup = L["States"],
    path  = "units."..unit..".icons.dimTextWithIcon", type = "bool",
    label = L["Dim text with the icon"],
    desc = L["Dim the countdown and the charges number along with the icon while its spell is on cooldown. Off: the text stays at full opacity over a dimmed icon. Default: on."],
    default = true,
}

-- Appearance > Border ---------------------------------------------------
-- The canonical border block (options-ui-§16), composed. Four mandated rows,
-- led by this addon's own Show-border toggle (`spec.show`):
--     [Show border]
--     [Border style]  | [Border thickness (px)]
--     [Border color]  | [Use class color]
--
-- `keys` keeps the SHIPPED path: this addon has always stored the edge texture
-- at `icons.borderTexture`, and the composer must not change what is stored.
-- The border is drawn around the player's own cooldown icons, so it is
-- player-scoped for the same reason the cooldown tint above is.
H.AddComposed(H.BorderGroup{
    prefix   = PREFIX, page = "icons", group = L["Appearance"],
    subgroup = L["Border"],
    show     = true,
    keys     = { borderStyle = "borderTexture" },
    -- "Use the skin's border" (OptionsCompose minor 13): the skin's ICON border family, style and
    -- thickness both (icon.borderStyle / icon.borderSize, Solid 1px in every skin). The companion is
    -- `icons.borderTextureFromSkin`, defaulting true (X3); modules/IconGrid_Render.lua's
    -- ApplyAppearance resolves both through NS.Skin.Resolve. The color has a companion of its own.
    fromSkin = "icon",
    extra = { SkinRow(PREFIX .. "borderColorFromSkin", L["Use the skin's color"], L["Border color"]) },
    defaults = {
        borderShow  = true,
        borderStyle = "Blizzard Tooltip",
        borderSize  = 2,
        borderColor = { r = 0, g = 0, b = 0, a = 1 },
        borderStyleFromSkin = true,
    },
    classColor = { source = "player" },
}, STAMP)

-- Annotations --------------------------------------------------------
-- Everything drawn ON TOP of an icon: the countdown, the charges badge and the
-- hover tooltip. Three subjects on one tab, so each carries a subsection heading
-- (options-ui-§7) -- the tab label names the section, the headings name what
-- each block is (item 020, KIC-L14: the font heading names the text it styles,
-- and that text's switch heads its own block):
--     Cooldown text  [Show cooldown text]                       (solo)
--                    [Font]               | [Font size]
--                    [Font color]         | [Use class color]
--                    [Font flags]         | [Font shadow]
--     Charges        [Show charges]                             (solo)
--                    [Charges X offset]   | [Charges Y offset]
--     Tooltip        [Show tooltip on hover]
-- The font block styles the countdown only: the charges badge is
-- NumberFontNormal (modules/IconGrid_Render.lua).
--
-- The font block is R1d's canonical six (options-ui-§16), so it brings a font
-- COLOR and a font SHADOW this addon did not have. Both are honored:
-- modules/IconGrid_Render.lua's ApplyTextConfig paints and shadows the countdown
-- FontString from them.
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Cooldown text"],
    path  = "units."..unit..".icons.showCooldownText", type = "bool",
    label = L["Show cooldown text"],
    desc = L["Show the seconds left on each icon's cooldown, over the icon. Default: on."],
    default = true,
    solo    = true,
}

-- `keys` on all six leaves, because every one of them already had a stored name
-- on this page and the composer must not change what is stored. Two are NEW
-- settings rather than renames -- cooldownTextColor and cooldownTextShadow --
-- and they are the reason the block is contiguous and complete rather than the
-- five rows the screenshot showed.
--
-- The block styles the countdown, so it does nothing while Show cooldown text is off: every row
-- says so (`needs`, and the tail on its skin companions) and grays (H.GrayWhile), the class-color
-- pair excepted (options-ui-§17, §21, §32; PF-14 of the 2026-12-25 settings review).
local function cooldownTextOff() return Store.Get(PREFIX .. "showCooldownText") == false end
H.AddComposed(H.GrayWhile(H.FontGroup{
    needs  = L["Show cooldown text"],
    prefix = PREFIX, page = "icons", group = L["Annotations"],
    subgroup = L["Cooldown text"],
    keys = {
        font              = "cooldownTextFont",
        fontSize          = "cooldownTextSize",
        fontColor         = "cooldownTextColor",
        useClassColorFont = "useClassColorCooldownText",
        fontFlags         = "cooldownTextFlags",
        fontShadow        = "cooldownTextShadow",
    },
    -- "Use the skin's font" (`icons.cooldownTextFontFromSkin`, default true, X3): the face only
    -- (hud.font). The color and the shadow have a companion each (FS-KC-FLIP); the size stays stored.
    fromSkin = true,
    extra = {
        needs(SkinRow(PREFIX .. "cooldownTextColorFromSkin", L["Use the skin's color"], L["Font color"]), L["Show cooldown text"]),
        needs(SkinRow(PREFIX .. "cooldownTextShadowFromSkin", L["Use the skin's shadow"], L["Font shadow"]), L["Show cooldown text"]),
    },
    -- "From skin" leads Font flags and is its default (flagsFromSkin, LibKa0s v1.82.0, D-07): the
    -- flags then follow the Skin tab's Font outline; a flag the player picks wins.
    flagsFromSkin = true,
    defaults = {
        fontSize   = 14,
        fontColor  = { r = 1, g = 1, b = 1, a = 1 },
        fontShadow = false,
        fontFromSkin = true,
    },
    classColor = { source = "player" },
}, cooldownTextOff), STAMP)

-- SC-1 (settings-coverage/2026-12-24): where the countdown sits on the icon. It was the literal
-- CENTER 0, 0; the defaults are exactly that (options-ui-§26), and Icon:ApplyTextConfig clamps a
-- hand-edited value to the slider's range as it does the charges offsets.
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Cooldown text"],
    path  = PREFIX .. "cooldownTextOffsetX", type = "number",
    label = L["Cooldown text X offset (px)"],
    desc = L["Horizontal offset of the countdown from the icon's center, in pixels (positive = right). Default: 0 px. Needs Show cooldown text."],
    default = 0, min = -32, max = 32, step = 1, fmt = "%d px",
    startsLine = true, disabledIf = cooldownTextOff,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Cooldown text"],
    path  = PREFIX .. "cooldownTextOffsetY", type = "number",
    label = L["Cooldown text Y offset (px)"],
    desc = L["Vertical offset of the countdown from the icon's center, in pixels (positive = up). Default: 0 px. Needs Show cooldown text."],
    default = 0, min = -32, max = 32, step = 1, fmt = "%d px",
    disabledIf = cooldownTextOff,
}

-- The charges badge's inset from the icon's bottom-right corner. Promoted out
-- of modules/IconGrid_Render.lua, where it was the hardcoded
-- `SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)` and nothing else. The
-- defaults ARE those two numbers, so a profile that touches neither row draws
-- exactly the badge it drew before; a border or an aggressive icon zoom is
-- what makes the stock inset wrong, and both of those are settings on this
-- same page. Two literals, two questions, two rows — collapsing them into one
-- "badge inset" slider would answer neither.
--
-- `solo` on the toggle so the two offsets read ACROSS one line rather than the
-- first of them pairing with the toggle that governs whether the badge exists.
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Charges"],
    path  = "units."..unit..".icons.showCharges", type = "bool",
    label = L["Show charges"],
    desc = L["Show a charges badge on the icon of a spell with charges. Default: on."],
    default = true,
    solo    = true,
}
-- SC-31 and SC-7 (settings-coverage/2026-12-24). The item count is drawn BY the badge, so it needs
-- Show charges; the anchor point is the badge's corner, which the two offsets below measure from.
-- Both default to what the badge drew before (options-ui-§26): no count, bottom right.
local function chargesOff() return Store.Get(PREFIX .. "showCharges") == false end
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Charges"],
    path  = PREFIX .. "showItemCount", type = "bool",
    label = L["Show item count"],
    desc = L["Show how many of the item you carry in the charges badge, on an item's icon. /kcd sim start item shows it. Default: off. Needs Show charges."],
    default = false,
    startsLine = true, disabledIf = chargesOff,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Charges"],
    path  = PREFIX .. "chargesAnchor", type = "string",
    label = L["Charges anchor point"],
    desc = L["The point of the icon the charges badge is pinned to. The two offsets measure from it and are not mirrored, so the default -2, 2 is an inset only at Bottom right: at another point, set them to suit. Default: Bottom right. Needs Show charges."],
    default = "BOTTOMRIGHT",
    values = CHARGES_ANCHOR_LABELS, sorting = NS.Const.CHARGES_ANCHORS,
    disabledIf = chargesOff,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Charges"],
    path  = "units."..unit..".icons.chargesOffsetX", type = "number",
    label = L["Charges X offset (px)"],
    desc = L["Horizontal offset of the charges badge from its anchor point, in pixels (positive = right). Default: -2 px. Needs Show charges."],
    default = -2, min = -32, max = 32, step = 1, fmt = "%d px",
    startsLine = true, disabledIf = chargesOff,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Charges"],
    path  = "units."..unit..".icons.chargesOffsetY", type = "number",
    label = L["Charges Y offset (px)"],
    desc = L["Vertical offset of the charges badge from its anchor point, in pixels (positive = up). Default: 2 px. Needs Show charges."],
    default = 2, min = -32, max = 32, step = 1, fmt = "%d px",
    disabledIf = chargesOff,
}
-- SC-2 (settings-coverage/2026-12-24): the badge's composed font block, under its own heading so
-- neither Charges heading passes options-ui-§34's 12 rows. options-ui-§16 makes a font setting the
-- whole block, and every companion starts on, so the badge keeps following the skin's face, color,
-- shadow and Font outline as before; the size defaults to NumberFontNormal's at load
-- (NS.CHARGES_FONT_SIZE, defaults/Profile.lua), the size it drew at. It does nothing while Show
-- charges is off, so it grays then (H.GrayWhile, the class-color pair excepted), and its skin
-- companions take the tail the composer gives the rest (PF-15 of the 2026-12-25 settings review).
H.AddComposed(H.GrayWhile(H.FontGroup{
    prefix = PREFIX, page = "icons", group = L["Annotations"],
    subgroup = L["Charges font"],
    keys = {
        font              = "chargesFont",
        fontSize          = "chargesSize",
        fontColor         = "chargesColor",
        useClassColorFont = "useClassColorCharges",
        fontFlags         = "chargesFlags",
        fontShadow        = "chargesShadow",
    },
    fromSkin = true,
    extra = {
        needs(SkinRow(PREFIX .. "chargesColorFromSkin", L["Use the skin's color"], L["Font color"]), L["Show charges"]),
        needs(SkinRow(PREFIX .. "chargesShadowFromSkin", L["Use the skin's shadow"], L["Font shadow"]), L["Show charges"]),
    },
    flagsFromSkin = true,
    needs = L["Show charges"],
    defaults = {
        fontSize   = NS.CHARGES_FONT_SIZE,
        fontColor  = { r = 1, g = 1, b = 1, a = 1 },
        fontShadow = false,
        fontFromSkin = true,
    },
    classColor = { source = "player" },
}, chargesOff), STAMP)
-- Interaction rather than something drawn on the icon, so its own heading
-- rather than a pairing with the cooldown text's switch (KIC-L14). The tooltip shows only while the
-- frames are locked (unlocked, a press drags), so the row grays while Lock frame is off and names it
-- (options-ui-§21, §32; PF-16 of the 2026-12-25 settings review).
add{
    panel = "icons", section = "icons", unit = unit, group = L["Annotations"],
    subgroup = L["Tooltip"],
    path  = "units."..unit..".icons.showTooltip", type = "bool",
    label = L["Show tooltip on hover"],
    desc = L["Show the spell's tooltip while the pointer is over an icon. Default: off."]
        .. " " .. L["Needs %s (%s)."]:format(L["Lock frame"], L["the General page > Master controls"]),
    default = false,
    disabledIf = function() return Store.Get("locked") == false end,
}

-- Ready glow ---------------------------------------------------------
-- Per-slot glow with two orthogonal dropdowns:
--
--   * Trigger — WHEN the glow fires:
--       - "never"                       : glow off
--       - "always"                      : whenever the spell is ready
--       - "target_casting"              : ready AND target is casting
--       - "target_casting_interruptible": ready AND target is casting
--                                         an interruptible spell
--
--   * Type — WHICH visual is rendered (LibCustomGlow effects):
--       - "button"   : Blizzard rotating rays + spark
--       - "proc"     : Modern Blizzard proc flipbook
--       - "pixel"    : Animated pixel-art border
--       - "autocast" : Pet auto-cast sparkle particles
--
-- Color is a single RGBA tuple shared across types (each LCG function
-- accepts the same {r,g,b,a} shape). Primary and secondary icons each
-- get their own trigger + type + color, and their own copy of every
-- style's knobs (core/Constants.lua's Const.GLOW_KNOBS), only the chosen
-- style's read.

local GLOW_TRIGGER_VALUES = {
    ["never"] = L["Never"],
    ["always"] = L["Always"],
    ["target_casting"] = L["When the tracked unit is casting"],
    ["target_casting_interruptible"] = L["When the tracked unit is casting an interruptible spell"],
}
local GLOW_TRIGGER_VALUES_ORDER = {
    "never",
    "always",
    "target_casting",
    "target_casting_interruptible",
}

local GLOW_TYPE_VALUES = {
    ["button"] = L["Button (rotating rays)"],
    ["proc"] = L["Proc (flipbook)"],
    ["pixel"] = L["Pixel border"],
    ["autocast"] = L["Auto cast sparkles"],
}
local GLOW_TYPE_VALUES_ORDER = {
    "button",
    "proc",
    "pixel",
    "autocast",
}

-- Schema rows are interleaved primary/secondary so the two-column
-- renderer in settings/Panel.lua (Helpers.RenderSchema, pairs adjacent
-- entries into a Flow row) produces a layout where the left column is
-- the primary slot's controls and the right column mirrors it on the
-- secondary slot. The tab mixes kinds of control -- what fires the glow,
-- then each style's own knobs -- so every row carries a subsection
-- heading (options-ui-§7), and each style's heading is that style's own
-- name in the Style dropdown:
--
--   Effect                  Primary glow trigger | Secondary glow trigger
--                           Primary glow style   | Secondary glow style
--                           Primary glow color   | Use class color
--                           Secondary glow color | Use class color
--   Button (rotating rays)  Primary frequency    | Secondary frequency
--   Proc (flipbook)         duration, start animation
--   Pixel border            lines, frequency, length, thickness, border
--   Auto cast sparkles      particles, frequency, scale
--   Offset                  X offset, Y offset (pixel, auto cast and proc)

-- A slot's own trigger and style, read live, for its rows' `disabledIf`
-- predicates. The panel re-runs them on every write, so a style or trigger
-- change re-dims the tab on the same frame. Which groups are drawn at all is
-- pickedStyles' below.
local function slotGlow(slot)
    local get = Store.Get
    return get(PREFIX .. slot .. "GlowTrigger"), get(PREFIX .. slot .. "GlowType")
end

--- The style row is dimmed while its slot's trigger is Never: nothing glows.
local function styleOff(slot)
    return function() return (slotGlow(slot)) == "never" end
end

--- A knob row is dimmed while its slot glows not at all, or in a style the
--- knob does not apply to (Const.GLOW_KNOBS' `styles`): the column of a shown
--- group that only the other slot picks (options-ui-§22, "Hidden is not disabled").
local function knobOff(slot, styles)
    return function()
        local trigger, kind = slotGlow(slot)
        return trigger == "never" or not styles[kind]
    end
end

--- A style's group is drawn while either slot's Style dropdown picks a style
--- the knob applies to, and dropped otherwise, heading included (options-ui-§22,
--- LibKa0s#67). Style only: a trigger of Never leaves the picked group shown and
--- dimmed, as "Hidden is not disabled" asks.
local function pickedStyles(styles)
    local equals = {}
    for _, kind in ipairs(GLOW_TYPE_VALUES_ORDER) do
        if styles[kind] then equals[#equals + 1] = kind end
    end
    return { any = {
        { path = PREFIX .. "primaryGlowType", equals = equals },
        { path = PREFIX .. "secondaryGlowType", equals = equals },
    } }
end

-- Trigger row -----------------------------------------------------
add{
    panel = "icons", section = "icons", unit = unit, group = L["Ready glow"],
    subgroup = L["Effect"],
    path  = "units."..unit..".icons.primaryGlowTrigger", type = "string",
    label = L["Primary glow trigger"],
    desc = L["When to show the glow on the primary icon. Default: Never."],
    default = "never",
    values  = GLOW_TRIGGER_VALUES, sorting = GLOW_TRIGGER_VALUES_ORDER,
}
add{
    panel = "icons", section = "icons", unit = unit, group = L["Ready glow"],
    subgroup = L["Effect"],
    path  = "units."..unit..".icons.secondaryGlowTrigger", type = "string",
    label = L["Secondary glow trigger"],
    desc = L["When to show the glow on secondary icons. Default: Never."],
    default = "never",
    values  = GLOW_TRIGGER_VALUES, sorting = GLOW_TRIGGER_VALUES_ORDER,
}

-- Every row below does nothing while its slot's trigger is Never, so each
-- one ends its tooltip with that trigger's label (options-ui-§21, §32).
local GLOW_TRIGGER_LABEL = {
    primary   = L["Primary glow trigger"],
    secondary = L["Secondary glow trigger"],
}

-- Style row -------------------------------------------------------
add(needs({
    panel = "icons", section = "icons", unit = unit, group = L["Ready glow"],
    subgroup = L["Effect"],
    path  = "units."..unit..".icons.primaryGlowType", type = "string",
    label = L["Primary glow style"],
    desc = L["Visual style of the primary-icon glow. Default: Pixel border."],
    default = "pixel",
    values  = GLOW_TYPE_VALUES, sorting = GLOW_TYPE_VALUES_ORDER,
    disabledIf = styleOff("primary"),
}, GLOW_TRIGGER_LABEL.primary))
add(needs({
    panel = "icons", section = "icons", unit = unit, group = L["Ready glow"],
    subgroup = L["Effect"],
    path  = "units."..unit..".icons.secondaryGlowType", type = "string",
    label = L["Secondary glow style"],
    desc = L["Visual style of the secondary-icon glow. Default: Pixel border."],
    default = "pixel",
    values  = GLOW_TYPE_VALUES, sorting = GLOW_TYPE_VALUES_ORDER,
    disabledIf = styleOff("secondary"),
}, GLOW_TRIGGER_LABEL.secondary))

-- Color rows ------------------------------------------------------
-- The two swatches STOP mirroring each other across a line here, and that is
-- the rule rather than a slip: options-ui-§17 puts the class-color companion
-- IMMEDIATELY to the swatch's right, so each glow color takes a line of its own
-- with its companion beside it:
--     [Primary glow color]   | [Use class color]
--     [Secondary glow color] | [Use class color]
--
-- Never dimmed, even under trigger Never: a color pair carries no
-- `disabledIf`, on either half (options-ui-§17, the composer's rule). Each
-- row still ends with the trigger it needs, through `needs`.
--
-- Player-scoped, for the reason the cooldown tint above gives: a ready glow
-- fires on the PLAYER'S OWN interrupt being off cooldown. The tracked unit's
-- class has nothing to do with it, whichever unit's page you are on.
H.AddComposed(H.ColorPair{
    prefix     = PREFIX, page = "icons", group = L["Ready glow"],
    subgroup   = L["Effect"],
    key        = "primaryGlowColor", label = L["Primary glow color"],
    defaults   = { primaryGlowColor = { r = 1, g = 1, b = 0, a = 1 } },
    classColor = { source = "player" },
    needs      = GLOW_TRIGGER_LABEL.primary,
    extra      = { needs(SkinRow(PREFIX .. "primaryGlowColorFromSkin", L["Use the skin's color"], L["Primary glow color"]), GLOW_TRIGGER_LABEL.primary) },
}, STAMP)
H.AddComposed(H.ColorPair{
    prefix     = PREFIX, page = "icons", group = L["Ready glow"],
    subgroup   = L["Effect"],
    key        = "secondaryGlowColor", label = L["Secondary glow color"],
    defaults   = { secondaryGlowColor = { r = 1, g = 1, b = 0, a = 1 } },
    classColor = { source = "player" },
    needs      = GLOW_TRIGGER_LABEL.secondary,
    extra      = { needs(SkinRow(PREFIX .. "secondaryGlowColorFromSkin", L["Use the skin's color"], L["Secondary glow color"]), GLOW_TRIGGER_LABEL.secondary) },
}, STAMP)

-- Style knobs -----------------------------------------------------
-- One row per Const.GLOW_KNOBS entry per slot, primary then secondary, so
-- each knob reads across one line. The ranges, steps and defaults are the
-- constant's; the words are here. `heading` names the subsection a knob
-- opens under (the style's dropdown label, or Offset for the two offsets
-- three styles share).
local KNOB_TEXT = {
    ButtonFrequency = {
        heading = L["Button (rotating rays)"], fmt = "%.3f",
        labels  = { L["Primary frequency"], L["Secondary frequency"] },
        -- LibCustomGlow's ButtonGlow reads it as a throttle (0.25 / frequency * 0.01 s), so it is
        -- a relative speed with no unit, and the tooltip says what the number means (PF-18).
        desc    = L["How fast the rays turn, as a relative speed: 0.25 is the game's own pace, 0.5 twice as fast. Button style only."],
    },
    ProcDuration = {
        heading = L["Proc (flipbook)"], fmt = "%.2f s",
        labels  = { L["Primary duration (seconds)"], L["Secondary duration (seconds)"] },
        desc    = L["Seconds one loop of the flipbook takes. Proc style only."],
    },
    ProcStartAnim = {
        heading = L["Proc (flipbook)"],
        labels  = { L["Primary start animation"], L["Secondary start animation"] },
        desc    = L["Play the burst that opens the proc glow when it starts. Proc style only."],
    },
    PixelLines = {
        heading = L["Pixel border"], fmt = "%d",
        labels  = { L["Primary lines"], L["Secondary lines"] },
        desc    = L["Number of lines running around the icon. Pixel style only."],
    },
    PixelFrequency = {
        heading = L["Pixel border"], fmt = "%.2f",
        -- LibCustomGlow's PixelGlow takes a period of 1 / frequency seconds a lap (PF-18).
        labels  = { L["Primary frequency (laps per second)"], L["Secondary frequency (laps per second)"] },
        desc    = L["How many laps the lines make around the icon each second. Higher is faster. Pixel style only."],
    },
    PixelLength = {
        heading = L["Pixel border"], fmt = "%d px",
        -- "length", not "line length": under the Pixel border heading, beside "Primary lines", and
        -- within options-ui-§35's 40-character label proxy (the Secondary form ran to 41).
        labels  = { L["Primary length (px, 0 = automatic)"], L["Secondary length (px, 0 = automatic)"] },
        desc    = L["Length of each line, in pixels; 0 sizes the lines from the icon. Pixel style only."],
    },
    PixelThickness = {
        heading = L["Pixel border"], fmt = "%d px",
        labels  = { L["Primary thickness (px)"], L["Secondary thickness (px)"] },
        desc    = L["Thickness of each line in pixels. Pixel style only."],
    },
    PixelBorder = {
        heading = L["Pixel border"],
        labels  = { L["Primary dark border"], L["Secondary dark border"] },
        desc    = L["Draw a dark border inside the lines. Pixel style only."],
    },
    AutocastParticles = {
        heading = L["Auto cast sparkles"], fmt = "%d",
        labels  = { L["Primary particles"], L["Secondary particles"] },
        desc    = L["Number of sparkles in each ring. Auto cast style only."],
    },
    AutocastFrequency = {
        heading = L["Auto cast sparkles"], fmt = "%.3f",
        -- LibCustomGlow's AutoCastGlow: the first ring laps in 1 / frequency seconds, each further
        -- ring a whole multiple slower (PF-18).
        labels  = { L["Primary frequency (laps per second)"], L["Secondary frequency (laps per second)"] },
        desc    = L["How many laps the first ring of sparkles makes around the icon each second; each further ring is slower. Higher is faster. Auto cast style only."],
    },
    AutocastScale = {
        heading = L["Auto cast sparkles"], fmt = "%.1f",
        labels  = { L["Primary scale"], L["Secondary scale"] },
        desc    = L["Scales the sparkles. Auto cast style only."],
    },
    XOffset = {
        heading = L["Offset"], fmt = "%d px",
        labels  = { L["Primary X offset (px)"], L["Secondary X offset (px)"] },
        desc    = L["How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles."],
    },
    YOffset = {
        heading = L["Offset"], fmt = "%d px",
        labels  = { L["Primary Y offset (px)"], L["Secondary Y offset (px)"] },
        desc    = L["How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles."],
    },
}

-- Each knob's default sentence, in its label's unit (options-ui-§32; PF-31 of the 2026-12-25
-- settings review), from Const.GLOW_KNOBS' own default so the two cannot disagree.
local function knobDefault(knob, text)
    local v = knob.default
    local shown
    if knob.kind == "bool" then
        shown = v and L["on"] or L["off"]
    elseif knob.leaf == "PixelLength" and v == 0 then
        shown = L["0 (automatic)"]
    elseif knob.leaf == "ProcDuration" then
        shown = v == 1 and L["1 second"] or L["%s seconds"]:format(tostring(v))
    elseif text.fmt and text.fmt:find("px", 1, true) then
        shown = L["%s px"]:format(tostring(v))
    else
        shown = tostring(v)
    end
    return L["Default: %s."]:format(shown)
end

for _, knob in ipairs(NS.Const.GLOW_KNOBS) do
    local text = KNOB_TEXT[knob.leaf]
    local shownWhen = pickedStyles(knob.styles)
    local desc = text.desc .. " " .. knobDefault(knob, text)
    for i, slot in ipairs({ "primary", "secondary" }) do
        add(needs({
            panel = "icons", section = "icons", unit = unit, group = L["Ready glow"],
            subgroup = text.heading,
            path  = PREFIX .. slot .. "Glow" .. knob.leaf, type = knob.kind,
            label = text.labels[i],
            desc  = desc,
            default = knob.default,
            min = knob.min, max = knob.max, step = knob.step, fmt = text.fmt,
            disabledIf = knobOff(slot, knob.styles),
            shownWhen = shownWhen,
        }, GLOW_TRIGGER_LABEL[slot]))
    end
end

end

for _, u in ipairs(NS.Units.LIST) do addUnitRows(u) end

-- The Icons entry of the Units page (KickCD#33). The tooltip names the tabs as
-- they stand after item 020's merges (KIC-L32).
H.RegisterGridSection("icons", L["Icons"], {
    tooltip = L["The interrupt icons: size and layout, appearance, annotations and ready glow."],
})
