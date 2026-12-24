-- settings/Castbar.lua
--
-- The Units page's Cast bar entry (KickCD#33). Pure schema: every widget is a row in
-- KickCD.Settings.Schema; the Units page (settings/Grid.lua) draws it through
-- Helpers.RenderGridPage: the Unit band, the rail, then the rows handed to
-- Helpers.RenderTabbedSchema. Adding a new castbar option means adding one
-- schema row here -- into the run of rows its `group` already owns, because
-- the strip is partitioned by group in declaration order (options-ui-§13) and
-- a row filed after the page has left its group prints that tab twice.
--
-- FIVE TABS since item 020: General, Size and position, Text, Interruptible,
-- Non-interruptible. The Icon tab folded into Size and position (KIC-L17), and
-- Font, Spell name and Cast time merged into Text (KIC-L18) -- see the comment
-- on each.
--
-- The font block and both per-state appearance blocks are COMPOSED
-- (libs/LibKa0s/OptionsCompose.lua): options-ui-§16 makes the bar, border and
-- font row sets the collection's rather than this page's, and options-ui-§17 makes the
-- class-color companion beside every swatch non-optional. H.AddComposed stamps
-- this addon's `panel` / `section` / `unit` onto what comes back.

local _, NS = ...
local L      = NS.L
local H      = NS.Settings.Helpers
local Store  = NS.Settings.Store

-- Through the seam's registry (settings/SchemaSetup.lua), so Store.FindRow
-- indexes the row the moment it lands.
local function add(t) Store.AddRows({ t }) end

-- A color's or a shadow's "Use the skin's ..." row (settings/SchemaSetup.lua), for a block's `extra`.
local SkinRow = NS.Settings.SkinCompanionRow

-- Every schema row's write goes through NS.Settings.Store.Set, which fires
-- Ka0s_KickCD_ConfigChanged { section = "castbar" }; the Castbar module
-- subscribes and re-applies its config from the bus listener. So no
-- row in this file needs an onChange purely for "redraw the live
-- frame" — the bus is the single dispatch path. Rows below only set
-- onChange when there's *additional* work beyond the bus dispatch
-- (e.g. the orientation row also writes through to growDirection and
-- refreshes the panel widgets).

-- The growth directions each orientation offers. One table, read by BOTH the
-- growDirection row's `values` (which looks the live orientation up) and its
-- `valuesFor` (which is handed an orientation), so the gating rule is written
-- once. Unit-independent, so it lives here rather than once per unit below.
-- An orientation this table does not name falls back to HORIZONTAL's pair,
-- exactly as the row always has.
local GROW_OPTIONS_FOR_ORIENTATION = {
    HORIZONTAL = {
        { value = "RIGHT", label = L["Right"] },
        { value = "LEFT",  label = L["Left"]  },
    },
    VERTICAL = {
        { value = "UP",   label = L["Up"]   },
        { value = "DOWN", label = L["Down"] },
    },
}

local function growOptionsFor(orientation)
    return GROW_OPTIONS_FOR_ORIENTATION[orientation]
        or GROW_OPTIONS_FOR_ORIENTATION.HORIZONTAL
end

--- Whether `grow` is one of the directions `orientation` offers.
local function onAxis(orientation, grow)
    for _, item in ipairs(growOptionsFor(orientation)) do
        if item.value == grow then return true end
    end
    return false
end

-- Per-unit row generation ---------------------------------------------
-- Every row below is built once per unit in NS.Units.LIST (target,
-- focus): the row's `path` is prefixed with "units.<unit>." and tagged
-- `unit = unit` so Helpers.SchemaForPanel/RenderSchema can filter to
-- only the currently-selected unit's rows (Panel.lua). `section` stays
-- "castbar" for every row — both bars react to a `castbar`
-- CONFIG_CHANGED and resolve their own unit's data via
-- NS.Units.Castbar(unit).
local function addUnitRows(unit)

-- What every composed block on this page takes: where its stored paths hang,
-- and the host row fields H.AddComposed stamps onto what comes back
-- (settings/Panel.lua). The two per-state blocks prefix further, off PREFIX.
local PREFIX = "units." .. unit .. ".castbar."
local STAMP  = { panel = "castbar", section = "castbar", unit = unit }

-- EVERY ROW BELOW ENABLE CAST BAR DOES NOTHING WHILE IT IS OFF, so each says so (options-ui-§21
-- *Dependent rows*, LibKa0s#135 KC RV130-1): " Needs Enable cast bar." on the General tab beside it,
-- and the location on every other tab. Hand-built rows go through addDep, composed blocks pass
-- NEEDS (the composer appends the same sentence), and their skin companions go through dep.
-- Wording only: no row is disabled, as the other parent switches on this page already do.
local NEEDS = { label = L["Enable cast bar"], where = L["Cast bar > General"] }
local function dep(row)
    local tail = row.group == L["General"] and L["Needs %s."]:format(NEEDS.label)
        or L["Needs %s (%s)."]:format(NEEDS.label, NEEDS.where)
    row.desc = row.desc .. " " .. tail
    return row
end
local function addDep(t) add(dep(t)) end

-- General --------------------------------------------------------------
-- The page's master toggle and the axis the bar runs on. NINE ROWS BECAME
-- FOUR: this tab had grown into the drawer everything landed in, and its other
-- rows were other subjects wearing its name. The size sliders, the spell icon
-- and (item 020, KIC-L16) Auto-size to icon grid are on "Size and position".
--
-- Order produces:
--     [Enable cast bar]                                (solo)
--     [Orientation]           | [Growth direction]
--     [Show spark]
--
-- The enable is solo because everything under it is inert without it. Then the
-- mode beside the thing it modes (growth direction's option list IS
-- orientation's axis).
add{
    panel = "castbar", section = "castbar", unit = unit, group = L["General"],
    path  = "units."..unit..".castbar.enabled", type = "bool",
    label = L["Enable cast bar"],
    desc = L["Show this unit's cast bar."],
    default = true,
    solo    = true,
}

local GROW_DEFAULT_FOR_ORIENTATION = {
    HORIZONTAL = "RIGHT",
    VERTICAL   = "UP",
}

addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["General"],
    path  = "units."..unit..".castbar.orientation", type = "string",
    label = L["Orientation"],
    desc = L["Horizontal: bar stretches across width. Vertical: bar runs up/down."],
    default = "HORIZONTAL",
    values  = {
        ["HORIZONTAL"] = L["Horizontal"],
        ["VERTICAL"] = L["Vertical"],
    },
    sorting = { "HORIZONTAL", "VERTICAL" },
    -- Reset growDirection to the new orientation's canonical default
    -- so we can never end up with an inconsistent pair (e.g. a
    -- horizontal bar with growDirection="UP"). The write goes through
    -- Store.Set, which fires Ka0s_KickCD_ConfigChanged a second time and
    -- re-runs ApplyConfig with both fields consistent.
    --
    -- ONLY WHEN THE STORED DIRECTION IS NOT ON THE NEW AXIS. A pair that is
    -- already consistent is left alone, and that is load-bearing for Copy
    -- styling: it is one Store.SetMany, which stores every row and THEN runs
    -- every onChange, so by the time this runs the copied growDirection is
    -- already stored. Resetting it unconditionally would overwrite the value
    -- the copy just carried across. Switching axis still resets it, because
    -- no direction is valid on both axes.
    --
    -- No manual ApplyConfig / Reskin call here: the seam has already fired
    -- Ka0s_KickCD_ConfigChanged { section = "castbar" } for the orientation
    -- write. Castbar:OnConfigChanged subscribes and reapplies -- adding a
    -- direct call would just double-dispatch the same work.
    onChange = function(value)
        local newGrow = GROW_DEFAULT_FOR_ORIENTATION[value]
        local growPath = "units."..unit..".castbar.growDirection"
        if newGrow and not onAxis(value, Store.Get(growPath)) then
            Store.Set(growPath, newGrow)
        end
        -- SCALAR, not structural, and the difference now matters. The library's
        -- dropdown refresher re-runs its `values` function before re-reading
        -- the value (libs/LibKa0s/OptionsWidgets.lua's makeDropdown/applyList),
        -- so a scalar sweep is already enough to rebuild the growth-direction
        -- option list on the new axis. A structural one would clear the scroll
        -- and rebuild the page from inside this dropdown's own OnValueChanged,
        -- releasing the widget mid-callback for no gain.
        H.RefreshScalars()
    end,
}

addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["General"],
    path  = "units."..unit..".castbar.growDirection", type = "string",
    label = L["Growth direction"],
    desc = L["Which side the cast bar fills toward. Options change with Orientation: horizontal gives Right / Left, vertical gives Up / Down."],
    default = "RIGHT",
    -- valueGate names the OTHER setting whose current value gates the
    -- options this dropdown returns. The slash command's invalid-value
    -- error appends `(depends on <gate> = <current>)` so a user who
    -- types `/kcd set castbar.growDirection LEFT` while orientation is
    -- VERTICAL gets a hint about why the value list is UP/DOWN.
    valueGate = "units."..unit..".castbar.orientation",
    -- Function so the dropdown re-evaluates its options every time
    -- it refreshes (libs/LibKa0s/OptionsWidgets.lua's makeDropdown re-runs `applyList`
    -- inside its refresh closure). Pulled together with the
    -- orientation onChange above this gives the dropdown a single
    -- valid pair of options at all times — no "(horizontal)" /
    -- "(vertical)" disambiguation suffixes needed in the labels.
    values  = function()
        local profile = NS.db and NS.db.profile
        local unitProfile = profile and profile.units and profile.units[unit]
        local orientation = unitProfile and unitProfile.castbar
                            and unitProfile.castbar.orientation
        return growOptionsFor(orientation)
    end,
    -- What `values` WOULD return were the gate set to `orientation`. Pure: it
    -- reads the table above and nothing else, so settings/Slash.lua's
    -- GateHint can say what flipping orientation would offer without writing
    -- a candidate into the live profile to find out (KICKCD-R-15).
    valuesFor = growOptionsFor,
}

addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["General"],
    path  = "units."..unit..".castbar.showSpark", type = "bool",
    label = L["Show spark"],
    desc = L["Render the leading-edge spark on the bar."],
    default = true,
}
-- SC-9 (settings-coverage/2026-12-24): read once at the cast's end (Castbar:EndCast), never per frame.
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["General"],
    path  = "units."..unit..".castbar.holdAfterEnd", type = "number",
    label = L["Hold after a cast ends (seconds, 0 = hide at once)"],
    desc = L["How long the bar stays, frozen where it stopped, after a cast finishes, fails or is interrupted. A new cast replaces it at once, and a target or focus change still hides it at once. Default: 0 (hide at once)."],
    default = 0, min = 0, max = 3, step = 0.1, fmt = "%.1f s",
}


-- Position ------------------------------------------------------------
-- Frame-anchor values for the "anchor on primary icon" and "anchor on
-- cast bar" dropdowns. Sourced from H.AnchorValues so this list stays
-- in lockstep with the Icons → Layout → Anchor point dropdown — both
-- expose the same 13 options (12 side+alignment + CENTER).
--
-- Runtime translation to SetPoint-compatible names happens in
-- modules/Castbar_Frame.lua's ApplyAnchor; legacy 9-point tokens (TOPLEFT,
-- TOP, BOTTOM, etc.) saved by older profiles still work because the
-- translator passes unrecognized values through unchanged.
local POSITION_ANCHOR_VALUES = H.AnchorValues()
local POSITION_ANCHOR_VALUES_ORDER = H.AnchorOrder()

-- "Size and position" -- renamed from "Position", because the two width/height
-- sliders moved here from the overloaded General tab and the tab now answers
-- both halves of "how big is this bar and where does it sit". Three subjects on
-- one tab, so each block carries a subsection heading (options-ui-§7); no
-- heading repeats the tab's own name.
--
-- Layout produces:
--     Size        [Auto-size to icon grid]                     (solo)
--                 [Cast bar width (px)]    | [Cast bar height (px)]
--                 [Cast bar scale]         | [Cast bar opacity]      (SC-26)
--     Position    [Anchor mode]                                (solo)
--                 [Anchor on primary icon] | [Anchor on cast bar]
--                 [X offset (px)]          | [Y offset (px)]
--                 [X position (px)]        | [Y position (px)]       (SC-5, Free only)
--     Spell icon  [Icon position]          | [Icon size (px)]
--
-- Item 020 put Auto-size directly above the two sliders it overrides (KIC-L16;
-- its onChange and the sliders' wiring are unchanged) and folded the two-row
-- Icon tab in as "Spell icon" (KIC-L17): the icon's position and size are the
-- same question as the bar's own geometry.
--
-- Anchor mode is a higher-level pivot than the two attach-point dropdowns it
-- controls, hence the row of its own.
--
-- NOTHING re-keyed an afterGroup over this rename: this page renders through
-- H.RenderUnitPanel with no afterGroup at all, so there was no hook to detach.
-- Renaming a group that DOES carry one detaches it silently, because the group
-- name IS the hook key.
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Size"],
    path  = "units."..unit..".castbar.autoSize", type = "bool",
    label = L["Auto-size to icon grid"],
    desc = L["When on, a horizontal bar's width matches the icon grid's width and a vertical bar's height matches the icon grid's height. The orthogonal dimension stays as configured below."],
    default = true,
    -- Solo, so the two sliders it overrides read across the line below it.
    solo    = true,
}

addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Size"],
    path  = "units."..unit..".castbar.width", type = "number",
    label = L["Cast bar width (px)"],
    desc = L["Cast bar width in pixels. Overridden by Auto-size to icon grid while the bar is horizontal."],
    default = 250, min = 100, max = 500, step = 5, fmt = "%d px",
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Size"],
    path  = "units."..unit..".castbar.height", type = "number",
    label = L["Cast bar height (px)"],
    desc = L["Cast bar height in pixels. Overridden by Auto-size to icon grid while the bar is vertical."],
    default = 24, min = 10, max = 60, step = 1, fmt = "%d px",
}
-- SC-26 (settings-coverage/2026-12-24): set on config by Castbar:Reskin, never read per frame.
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Size"],
    path  = "units."..unit..".castbar.scale", type = "number",
    label = L["Cast bar scale"],
    desc = L["Scale of this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0."],
    default = 1, min = 0.5, max = 2, step = 0.05, fmt = "%.2f",
    startsLine = true,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Size"],
    path  = "units."..unit..".castbar.alpha", type = "number",
    label = L["Cast bar opacity"],
    desc = L["Opacity of this unit's whole cast bar. The interruptible and non-interruptible states keep their own Bar opacity inside it. Default: 100%."],
    default = 1, min = 0, max = 1, step = 0.05, isPercent = true,
}
-- The anchor rows are the group Anchor mode picks (options-ui-§22, LibKa0s#67):
-- Free uses none of them, so they drop from the page while the bar is Free.
local anchored = { path = "units." .. unit .. ".castbar.anchorMode", equals = "PRIMARY" }
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    path  = "units."..unit..".castbar.anchorMode", type = "string",
    label = L["Anchor mode"],
    desc = L["Free: drag the bar anywhere. Anchored to primary icon: the bar follows the icon grid's primary icon at the configured anchor points and offsets."],
    default = "PRIMARY",
    values  = {
        ["FREE"] = L["Free (drag to move)"],
        ["PRIMARY"] = L["Anchored to primary icon"],
    },
    sorting = { "FREE", "PRIMARY" },
    solo    = true,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = anchored,
    path  = "units."..unit..".castbar.anchorPoint", type = "string",
    label = L["Anchor on primary icon"],
    desc = L["Which point on the primary icon the cast bar attaches to (only used when Anchor mode is set to Anchored to primary icon)."],
    default = "BOTTOM_LEFT",
    values  = POSITION_ANCHOR_VALUES, sorting = POSITION_ANCHOR_VALUES_ORDER,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = anchored,
    path  = "units."..unit..".castbar.castbarPoint", type = "string",
    label = L["Anchor on cast bar"],
    desc = L["Which point on the cast bar attaches to the primary icon (only used when Anchor mode is set to Anchored to primary icon)."],
    default = "TOP_LEFT",
    values  = POSITION_ANCHOR_VALUES, sorting = POSITION_ANCHOR_VALUES_ORDER,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = anchored,
    path  = "units."..unit..".castbar.anchorOffsetX", type = "number",
    label = L["X offset (px)"],
    desc = L["Horizontal pixel offset between the cast bar's anchor point and the icon's anchor point (positive = right)."],
    default = 0, min = -200, max = 200, step = 1, fmt = "%d px",
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = anchored,
    path  = "units."..unit..".castbar.anchorOffsetY", type = "number",
    label = L["Y offset (px)"],
    -- Passed to SetPoint unflipped (modules/Castbar_Frame.lua's ApplyAnchor), so
    -- positive is up, as for every other Y offset but the icon block's.
    desc = L["Vertical pixel offset between the cast bar's anchor point and the icon's anchor point (positive = up)."],
    default = -1, min = -200, max = 200, step = 1, fmt = "%d px",
}
-- SC-5 (settings-coverage/2026-12-24): the free bar's typed position, at the anchor a drag writes
-- (units.<u>.anchors.castbar, per unit, never link-resolved). Shown only while the bar is Free,
-- the one mode that reads it, and not drawn on a linked Focus, whose live Anchor mode is Target's.
local free = { path = "units." .. unit .. ".castbar.anchorMode", equals = "FREE" }
local barAnchor = NS.DEFAULT_PROFILE.units[unit].anchors.castbar
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = free,
    path  = "units."..unit..".anchors.castbar.x", type = "number",
    label = L["X position (px)"],
    desc = L["Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = right). Dragging the bar sets it too. Default: %d px."]:format(barAnchor.x),
    default = barAnchor.x, min = -2000, max = 2000, step = 1, fmt = "%d px",
    startsLine = true,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Position"],
    shownWhen = free,
    path  = "units."..unit..".anchors.castbar.y", type = "number",
    label = L["Y position (px)"],
    desc = L["Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = up). Dragging the bar sets it too. Default: %d px."]:format(barAnchor.y),
    default = barAnchor.y, min = -2000, max = 2000, step = 1, fmt = "%d px",
}

-- Size and position > Spell icon ----------------------------------------
-- The spell icon beside the bar: whether it is drawn at all, on which side, and
-- how big. Its own tab until item 020 (KIC-L17). The two hide paths name each
-- other in their tooltips (KIC-L28).
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Spell icon"],
    path  = "units."..unit..".castbar.iconPosition", type = "string",
    label = L["Icon position"],
    desc = L["Where to place the spell icon, or hide it entirely. Off hides the icon; so does Icon size 0."],
    default = "OFF",
    values  = {
        ["LEFT"] = L["Left"],
        ["RIGHT"] = L["Right"],
        ["OFF"] = L["Off"],
    },
    sorting = { "LEFT", "RIGHT", "OFF" },
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Size and position"],
    subgroup = L["Spell icon"],
    path  = "units."..unit..".castbar.iconSize", type = "number",
    label = L["Icon size (px)"],
    desc = L["Spell icon size in pixels (0 hides the icon). Capped at the bar's short axis so the icon never overflows it."],
    default = 24, min = 0, max = 60, step = 1, fmt = "%d px",
}

-- Text -----------------------------------------------------------------
-- ONE TAB since item 020 (KIC-L18): Font, Spell name and Cast time were three
-- tabs for one surface. Three subjects, three headings (options-ui-§7), in the
-- order a reader styles them:
--     Spell name         [Show spell name]  | [Anchor]
--                        [X offset (px)]    | [Y offset (px)]
--                        [Truncate after (characters)]
--     Cast time          [Show cast time]   | [Anchor]
--                        [X offset (px)]    | [Y offset (px)]
--     Font (both texts)  [Font]             | [Font size]
--                        [Cast time color]  | [Use class color]
--                        [Font flags]       | [Font shadow]
-- Each text's show toggle sits with its own anchor and offsets: a reader asking
-- "where does the spell name go?" wants the on/off switch in front of the
-- placement controls. The font block is shared by both texts, and its heading
-- says so (review P39); its color still colors only the cast time, now directly
-- under the Cast time block it colors.
--
-- The font block is COMPOSED (options-ui-§16), which is what brings the two
-- rows the old Font tab did not have: a color and a font shadow.
--
-- WHY THE COLOR IS LABELED "Cast time color" AND NOT "Font color". The spell
-- name already has two writers, one per cast state -- the `nameTextColor`
-- swatches on the Interruptible and Non-interruptible tabs, which have to be
-- per-state because the flag driving the choice can be a 12.0 secret value and
-- the switch is a curve evaluation. A third control over the same FontString
-- would be a control that loses every argument it has with those two. The cast
-- TIME text is the half of this tab's typography that had no color at all --
-- it was hardcoded white in modules/Castbar_Skin.lua -- so `castbar.textColor`
-- is what the composed swatch governs, and its label says so.
local TEXT_POSITION_VALUES = {
    ["INSIDE_LEFT"] = L["Inside left"],
    ["INSIDE_RIGHT"] = L["Inside right"],
    ["CENTER"] = L["Center"],
    ["OUTSIDE_LEFT"] = L["Outside left"],
    ["OUTSIDE_RIGHT"] = L["Outside right"],
}
local TEXT_POSITION_VALUES_ORDER = {
    "INSIDE_LEFT",
    "INSIDE_RIGHT",
    "CENTER",
    "OUTSIDE_LEFT",
    "OUTSIDE_RIGHT",
}


-- Spell name -----------------------------------------------------------
-- Renamed from "Spell name position" — now bundles the show-toggle with
-- the anchor + offsets so a user looking for "where does the spell name
-- go?" finds the on/off switch alongside the placement controls. Order:
--     [Show spell name] | [Anchor]
--     [X offset]        | [Y offset]
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Spell name"],
    path  = "units."..unit..".castbar.showName", type = "bool",
    label = L["Show spell name"],
    desc = L["Display the cast spell's name on the bar. Its color is set for each cast state, under Spell name on the Interruptible and Non-interruptible tabs."],
    default = true,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Spell name"],
    path  = "units."..unit..".castbar.namePosition", type = "string",
    label = L["Anchor"],
    desc = L["Where to anchor the spell name relative to the bar."],
    default = "CENTER",
    values  = TEXT_POSITION_VALUES, sorting = TEXT_POSITION_VALUES_ORDER,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Spell name"],
    path  = "units."..unit..".castbar.nameOffsetX", type = "number",
    label = L["X offset (px)"],
    desc = L["Horizontal pixel shift on top of the anchor (positive = right, negative = left)."],
    default = 0, min = -200, max = 200, step = 1, fmt = "%d px",
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Spell name"],
    path  = "units."..unit..".castbar.nameOffsetY", type = "number",
    label = L["Y offset (px)"],
    desc = L["Vertical pixel shift on top of the anchor (positive = up, negative = down)."],
    default = 0, min = -100, max = 100, step = 1, fmt = "%d px",
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Spell name"],
    path  = "units."..unit..".castbar.nameTruncate", type = "number",
    label = L["Truncate after (characters)"],
    desc = L["Maximum visible characters in the spell name before replacing the tail with an ellipsis. 0 disables truncation."],
    default = 0, min = 0, max = 60, step = 1, fmt = "%d",
}

-- Cast time ------------------------------------------------------------
-- Renamed from "Cast time position". Same shape as Spell name: the show-
-- toggle joins the placement controls so they're configured together.
-- Order:
--     [Show cast time] | [Anchor]
--     [X offset]       | [Y offset]
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Cast time"],
    path  = "units."..unit..".castbar.showTime", type = "bool",
    label = L["Show cast time"],
    desc = L["Display the remaining / total cast time on the bar."],
    default = true,
}
-- SC-3 (settings-coverage/2026-12-24): cached on the cast record (Castbar.CacheCastConfig), so
-- the per-frame OnUpdate reads a plain flag, never this row.
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Cast time"],
    path  = "units."..unit..".castbar.timeFormat", type = "string",
    label = L["Cast time format"],
    desc = L["What the cast time shows. Default: Remaining / total. Needs Show cast time."],
    default = "remaining_total",
    values  = {
        remaining_total = L["Remaining / total (2.1 / 3.0)"],
        remaining       = L["Remaining (2.1)"],
    },
    sorting = { "remaining_total", "remaining" },
    disabledIf = function() return Store.Get("units." .. unit .. ".castbar.showTime") == false end,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Cast time"],
    path  = "units."..unit..".castbar.timePosition", type = "string",
    label = L["Anchor"],
    desc = L["Where to anchor the remaining-time text relative to the bar."],
    default = "CENTER",
    values  = TEXT_POSITION_VALUES, sorting = TEXT_POSITION_VALUES_ORDER,
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Cast time"],
    path  = "units."..unit..".castbar.timeOffsetX", type = "number",
    label = L["X offset (px)"],
    desc = L["Horizontal pixel shift on top of the anchor (positive = right, negative = left)."],
    default = 0, min = -200, max = 200, step = 1, fmt = "%d px",
}
addDep{
    panel = "castbar", section = "castbar", unit = unit, group = L["Text"],
    subgroup = L["Cast time"],
    path  = "units."..unit..".castbar.timeOffsetY", type = "number",
    label = L["Y offset (px)"],
    desc = L["Vertical pixel shift on top of the anchor (positive = up, negative = down)."],
    default = -20, min = -100, max = 100, step = 1, fmt = "%d px",
}

H.AddComposed(H.FontGroup{
    needs    = NEEDS,
    prefix = PREFIX, page = "castbar", group = L["Text"],
    subgroup = L["Font (both texts)"],
    keys = {
        fontColor         = "textColor",
        useClassColorFont = "useClassColorText",
    },
    labels   = { fontColor = L["Cast time color"] },
    -- "Use the skin's font" (`castbar.fontFromSkin`, default true, X3): the face of both texts.
    fromSkin = true,
    -- The cast time's color and both texts' shadow have a companion each (FS-KC-FLIP).
    extra = {
        dep(SkinRow(PREFIX .. "textColorFromSkin", L["Use the skin's color"], L["Cast time color"])),
        dep(SkinRow(PREFIX .. "fontShadowFromSkin", L["Use the skin's shadow"], L["Font shadow"])),
    },
    -- "From skin" leads Font flags and is its default (flagsFromSkin, LibKa0s v1.82.0, D-07): the
    -- flags then follow the Skin tab's Font outline; a flag the player picks wins.
    flagsFromSkin = true,
    defaults = {
        fontSize   = 10,
        fontColor  = { r = 1, g = 1, b = 1, a = 1 },
        fontShadow = false,
        fontFromSkin = true,
    },
    -- The bar DESCRIBES the tracked unit, so its text takes that unit's class
    -- (options-ui-§17). Against an NPC boss -- which is most of the time -- the
    -- class is unresolvable and the stored swatch is what renders; that is the
    -- library's rule 2, it is intended, and the swatch's tooltip says so.
    classColor = { source = "unit", unit = unit },
}, STAMP)

-- Per-state appearance (interruptible vs uninterruptible casts) -------
--
-- Switching between the two states uses
-- C_CurveUtil.EvaluateColorValueFromBoolean on the cast's secret
-- notInterruptible bool — see modules/Castbar.lua:ApplyState. Each row
-- below targets one nested path (castbar.interruptible.* or
-- castbar.uninterruptible.*); the addon stacks two widgets and
-- alpha-curve-switches between them so a single cast renders only the
-- relevant half.
--
-- FOUR KINDS OF CONTROL ON ONE TAB, so each block carries a subsection heading
-- (options-ui-§7) and each is COMPOSED (options-ui-§16, options-ui-§17). The blocks run in the
-- house order, Fill, then the text (Spell name), then Background, then Border (options-ui-§16,
-- "Block order"), and the first is headed Fill, not Bar (settings rework 2026-12-09, D4):
--     Fill        [Bar texture]        | [Bar opacity]
--                 [Bar color]          | [Use class color]
--     Spell name  [Spell name color]   | [Use class color]
--     Background  [Background color]   | [Use class color]
--     Border      [Show border]
--                 [Border style]       | [Border thickness (px)]
--                 [Border color]       | [Use class color]
--
-- The BACKGROUND is not a bar group and gets no texture picker: it is a
-- SetColorTexture with no fill, so a texture control there would be wired to
-- nothing (options-ui-§16).
--
-- `Bar opacity` is NEW. It folds into the per-state alpha CURVE rather than
-- being a SetAlpha of its own — modules/Castbar.lua's ApplyState already
-- alpha-switches the two stacked bars off the secret flag, and a second
-- multiplication afterwards would either be overwritten or, worse, arithmetic
-- on a secret value.
--
-- The two composer calls per block differ only in their prefix. Called twice
-- rather than hand-duplicated, which is the rule and also the only way the two
-- states cannot drift apart.

-- Interruptible appearance --------------------------------------------
H.AddComposed(H.BarGroup{
    needs    = NEEDS,
    prefix   = PREFIX .. "interruptible.", page = "castbar", group = L["Interruptible"],
    subgroup = L["Fill"],
    keys     = { barTexture = "statusBarTexture" },
    fromSkin = true,   -- "Use the skin's texture": statusBarTextureFromSkin, default true (X3)
    -- The fill COLOR is a cast state, a meaning color no skin moves (skinning-§9; owner "Meaning
    -- colors stay", MC), so the block takes no barColorFromSkin (OptionsCompose minor 20's opt-out).
    colorFromSkin = false,
    defaults = { barAlpha = 1, barTextureFromSkin = true,
                 barColor = { r = 1, g = 0.85, b = 0.05, a = 1 } },
    classColor = { source = "unit", unit = unit },
}, STAMP)
H.AddComposed(H.ColorPair{
    needs    = NEEDS,
    prefix   = PREFIX .. "interruptible.", page = "castbar", group = L["Interruptible"],
    subgroup = L["Spell name"],
    key      = "nameTextColor", label = L["Spell name color"],
    defaults = { nameTextColor = { r = 1, g = 1, b = 1, a = 1 } },
    classColor = { source = "unit", unit = unit },
    extra    = { dep(SkinRow(PREFIX .. "interruptible.nameTextColorFromSkin", L["Use the skin's color"], L["Spell name color"])) },
}, STAMP)
H.AddComposed(H.ColorPair{
    needs    = NEEDS,
    prefix   = PREFIX .. "interruptible.", page = "castbar", group = L["Interruptible"],
    subgroup = L["Background"],
    key      = "bgColor", label = L["Background color"],
    defaults = { bgColor = { r = 0, g = 0, b = 0, a = 0.5 } },
    classColor = { source = "unit", unit = unit },
    extra    = { dep(SkinRow(PREFIX .. "interruptible.bgColorFromSkin", L["Use the skin's color"], L["Background color"])) },
}, STAMP)
H.AddComposed(H.BorderGroup{
    needs    = NEEDS,
    prefix   = PREFIX .. "interruptible.", page = "castbar", group = L["Interruptible"],
    subgroup = L["Border"],
    show     = true,
    keys     = { borderStyle = "borderTexture" },
    -- "Use the skin's border": the ICON family (OptionsCompose minor 13), style and thickness
    -- both (icon.borderStyle / icon.borderSize, Solid 1px in every skin), not the bar family, whose
    -- bar.borderStyle is "None" on Ka0s Default and most skins (KC-A1, the owner's ruling).
    -- borderTextureFromSkin, default true (X3). The color has a companion too.
    fromSkin = "icon",
    extra    = { dep(SkinRow(PREFIX .. "interruptible.borderColorFromSkin", L["Use the skin's color"], L["Border color"])) },
    defaults = { borderShow = true, borderStyle = "Blizzard Tooltip",
                 borderSize = 2, borderColor = { r = 0, g = 0, b = 0, a = 1 },
                 borderStyleFromSkin = true },
    classColor = { source = "unit", unit = unit },
}, STAMP)

-- Uninterruptible appearance ------------------------------------------
H.AddComposed(H.BarGroup{
    needs    = NEEDS,
    prefix   = PREFIX .. "uninterruptible.", page = "castbar", group = L["Non-interruptible"],
    subgroup = L["Fill"],
    keys     = { barTexture = "statusBarTexture" },
    fromSkin = true,   -- "Use the skin's texture": statusBarTextureFromSkin, default true (X3)
    colorFromSkin = false,   -- a cast state (MC), as the interruptible block says
    -- The unlocked placeholder draws the interruptible look only, and the preview-mode exception gives
    -- KickCD no held state word, so the state tab's first color row says how to see this look: the
    -- `miss` scenario (test and sim re-look 2026-12-09, TS-2). The composer's own sentence is kept,
    -- and it appends the class-color note itself (compose minor 10, options-ui-§16).
    tooltips = { barColor = L["The color the bar's fill is drawn in. Unlocking previews the interruptible look only: to see this one on your bar, lock the frames and run /kcd sim start miss."] },
    defaults = { barAlpha = 1, barTextureFromSkin = true,
                 barColor = { r = 0.85, g = 0.10, b = 0.10, a = 1 } },
    classColor = { source = "unit", unit = unit },
}, STAMP)
H.AddComposed(H.ColorPair{
    needs    = NEEDS,
    prefix   = PREFIX .. "uninterruptible.", page = "castbar", group = L["Non-interruptible"],
    subgroup = L["Spell name"],
    key      = "nameTextColor", label = L["Spell name color"],
    defaults = { nameTextColor = { r = 1, g = 1, b = 1, a = 1 } },
    classColor = { source = "unit", unit = unit },
    extra    = { dep(SkinRow(PREFIX .. "uninterruptible.nameTextColorFromSkin", L["Use the skin's color"], L["Spell name color"])) },
}, STAMP)
H.AddComposed(H.ColorPair{
    needs    = NEEDS,
    prefix   = PREFIX .. "uninterruptible.", page = "castbar", group = L["Non-interruptible"],
    subgroup = L["Background"],
    key      = "bgColor", label = L["Background color"],
    defaults = { bgColor = { r = 0, g = 0, b = 0, a = 0.5 } },
    classColor = { source = "unit", unit = unit },
    extra    = { dep(SkinRow(PREFIX .. "uninterruptible.bgColorFromSkin", L["Use the skin's color"], L["Background color"])) },
}, STAMP)
H.AddComposed(H.BorderGroup{
    needs    = NEEDS,
    prefix   = PREFIX .. "uninterruptible.", page = "castbar", group = L["Non-interruptible"],
    subgroup = L["Border"],
    show     = true,
    keys     = { borderStyle = "borderTexture" },
    -- "Use the skin's border": the ICON family (OptionsCompose minor 13), style and thickness
    -- both (icon.borderStyle / icon.borderSize, Solid 1px in every skin), not the bar family, whose
    -- bar.borderStyle is "None" on Ka0s Default and most skins (KC-A1, the owner's ruling).
    -- borderTextureFromSkin, default true (X3). The color has a companion too.
    fromSkin = "icon",
    extra    = { dep(SkinRow(PREFIX .. "uninterruptible.borderColorFromSkin", L["Use the skin's color"], L["Border color"])) },
    defaults = { borderShow = true, borderStyle = "Blizzard Tooltip",
                 borderSize = 2, borderColor = { r = 0, g = 0, b = 0, a = 1 },
                 borderStyleFromSkin = true },
    classColor = { source = "unit", unit = unit },
}, STAMP)
end

for _, u in ipairs(NS.Units.LIST) do addUnitRows(u) end

-- The Cast bar entry of the Units page (KickCD#33). The tooltip names the tabs as
-- they stand after item 020's merges (KIC-L32).
H.RegisterGridSection("castbar", L["Cast bar"], {
    tooltip = L["The cast bar: size and position, text, and the colors for casts you can and cannot interrupt."],
})
