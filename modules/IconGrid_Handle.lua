-- modules/IconGrid_Handle.lua — the icon grid's drag strip and ApplyLock (peeled from IconGrid.lua, #25)
--
-- LibKa0s-Widgets-1.0's DragHandle wearing this addon's strings and callbacks,
-- mirroring modules/Castbar_Handle.lua: the library resolution, the strip's
-- label (handleText), the block its place spec measures (fitBlock), the build (buildHandle,
-- published as IconGrid._BuildHandle for EnsureGrid) and IconGrid:ApplyLock,
-- which registers and clears the drag and shows and hides the strip together.
-- A pure move, for layout-§1's cap.
--
-- The save path stays in IconGrid.lua: onDragStop is the grid frame's own
-- OnDragStop script as well as the strip's, so it is published there as
-- IconGrid._OnDragStop and read here at file load. IconGrid.lua loads first
-- (KickCD.toc's LOAD-BEARING note).

local addonName, NS = ...
local IconGrid = NS:GetModule("IconGrid")
local onDragStop = IconGrid._OnDragStop

-- ---------------------------------------------------------------------------
-- The drag strip
-- ---------------------------------------------------------------------------
--
-- UNTIL NOW AN UNLOCKED GRID LOOKED EXACTLY LIKE A LOCKED ONE. ApplyLock below flips EnableMouse
-- and RegisterForDrag on the grid frame itself and nothing on screen says so: the grab target is
-- whatever icons happen to be laid out, which with a one-spell list is a single 48px square and
-- with an EMPTY list is nothing at all. That last case is why Layout keeps an empty grid visible at
-- primary-icon size in the first place -- "a small invisible square", modules/IconGrid.lua:493-497 -- a wart written
-- down as a wart because losing the only grab target was the worse of the two.
--
-- THE STRIP IS THE LIBRARY'S, NOT OURS. libs/LibKa0s/WidgetsDragHandle.lua (minor 4 vendored) ships the dark
-- fill, the 1px gold edge, the centered gold label, the help mark with its own art fallback and
-- resting tint, the tooltip bands, the drag scripts and the width arithmetic. AuraMaster
-- (modules/Anchors.lua) and ConsumableMaster (modules/MacroBar.lua) had each drawn that same widget
-- by hand, which is the argument it was published under; this file writing a third copy would have
-- been the argument again.
--
-- Resolved at file load like every other library seam in this addon. ABSENT, buildHandle answers
-- nil, inst.handle stays nil, and every use of it below is guarded -- so a degraded install loses
-- the affordance and nothing else: the grid is still SetMovable(true) (modules/IconGrid.lua:576), still registers for
-- drag while unlocked, and still saves through IconGrid.lua's onDragStop. That is why this seam needs no
-- stub-parity case: there is no stub, because there is nothing to degrade TO.
local KW   = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local HUD_LEVEL = NS.Const.LAYERS.LEVEL.HUD   -- frame-layering-§2 (core/Constants.lua LAYERS)

--- The strip's label: this addon, then which grid the strip moves.
---
--- THE UNIT HAS TO BE IN THE TEXT. Both instances draw the same 18px gold-on-black strip and both
--- are on screen at once whenever Focus is enabled, so a strip that said only the addon's name
--- would leave the player guessing which of two identical strips moves which grid. The unit is
--- spelled the way the options panel already spells it -- settings/Panel_Render.lua:133's
--- `(u == "target") and L["Target"] or L["Focus"]` -- rather than a second wording of the same two
--- words. The name is the bare "KickCD", never the brand (owner ruling 2026-12-19, standalone-windows
--- *Title text*: a drag strip names its display, and the brand stays in the settings and the AddOns list).
---
--- READ AT CALL TIME, not captured at file load: locales/enUS.lua loads before this file per the
--- TOC, but a module that reaches through NS for its strings costs nothing and cannot be wrong.
local function handleText(unit)
    local L = NS.L
    return ("%s — %s"):format("KickCD", (unit == "target") and L["Target"] or L["Focus"])
end

--- Build the strip the player drags THIS unit's grid by, or nil without LibKa0s-Widgets-1.0.
---
--- PARENTED TO THE GRID, ANCHORED OUTSIDE IT. The grid frame's rect is exactly the visible icons'
--- bounding box (docs/icon-grid.md, "Visible-count sizing"), so a strip drawn OVER it would cover
--- the primary icon -- the same reason AuraMaster puts its handle outside its anchor. It sits
--- one DRAG_HANDLE.GAP outside the block instead and nothing inside the grid moves to make room. Parenting is
--- what makes it inherit the grid's master scale and alpha for free (ApplyGeneral's SetScale /
--- SetAlpha, modules/IconGrid.lua:528-529) and hide with it when DisableUnit hides the grid, so there is nothing for
--- teardown to do. ApplyLock only shows and hides it; the place spec below places and sizes it.
---
--- THE MOVED FRAME IS THE GRID, AND THE SAVE PATH IS THE ONE THAT ALREADY EXISTS. onDragStop
--- persists the anchor and fires the `general` config message; routing the strip through it rather
--- than through a second copy is the whole point. The widget has already called
--- StopMovingOrSizing by the time it calls onDragStop, so that function's own call is a second one
--- on a frame that is no longer moving -- which the client treats as a no-op. One save path is
--- worth more than one saved line.
---
--- `canDrag` REPEATS THE LOCK CHECK onDragStart makes (modules/IconGrid.lua:537) even though ApplyLock hides the strip
--- while locked. The widget asks on every OnDragStart, and the guard is what keeps a locked grid
--- immovable on a path nobody has written yet -- a strip left shown by some future caller must
--- still move nothing. It deliberately does NOT add a combat gate: the grid is a plain frame on
--- UIParent (modules/IconGrid.lua:568) and dragging it in combat works today, so adding one here would be a behavior
--- change smuggled in under a widget adoption.
---
--- NO `number` GUARD AND NO `edge` PAINTER, because this addon needs neither. Both exist for
--- AuraMaster, whose anchor inherits DisableUntrustedLayoutScriptsTemplate and can therefore answer
--- a secret width and refuse a Backdrop's arithmetic. The grid is an ordinary CreateFrame("Frame",
--- frameName, UIParent) with no template, so the widget's own `tonumber` fallback and its own four
--- 1px strips are the right defaults rather than a gap.
---
--- THE TOOLTIP IS THE LIBRARY'S CHROME PLACEMENT (AD-92-KC, LibKa0s#92): the strip is the HUD
--- display's title bar, so its tooltip (and its marks') is attached and centered ABOVE the strip,
--- flipping below only without room above (LibKa0s-Tooltip-1.0's PlaceAttached, through the
--- widget's own default; standalone-windows, *Tooltip placement*, the chrome rule). There is no
--- `tooltipPlace` hook any more: TP-KC-01's beside-the-strip placement (NS.Util.PlaceTooltipBeside)
--- is retired with it, because the standard rules a chrome tooltip above its control.
--- @return table|nil
---
--- WHERE IT HANGS AND HOW WIDE IT IS ARE THE LIBRARY'S (PS-KC, LibKa0s#120: WidgetsDragHandle 18,
--- WidgetsDragPlace 1). The place spec centers the strip on the edge the grid grows away from, one
--- DRAG.GAP clear, as wide as the display (or its own natural width over a narrower one), and flips
--- it, with the docked sim strip, to the other edge while the stack would leave the screen. Through
--- PS-KC this file anchored the strip BOTTOM to the grid's TOP by hand and sized it to its label
--- alone, because a grid-floored width went stale on the Layout paths that skip ApplyLock; the
--- library re-measures on the extent's size change and on every host Place, so that reason is gone.
---
--- THE EXTENT IS THE UNIT'S WHOLE BLOCK, NOT THE GRID FRAME (NS.Util.FitHandleBlock). The grid's
--- edges are shared: the unit label hangs off the grid's TOP by default (the owner, in the client,
--- 2026-09-21: the strip and the label drew on top of each other, and the label is what tells two
--- grids apart, so the strip is what moves), and the anchored cast bar sits under the primary icon
--- by default. The block spans the grid's width and, vertically, the outermost thing on each edge:
---   top     the label above the grid, else (a cast bar anchored above the primary) the label
---           above that bar or the bar, else the grid;
---   bottom  the label below the grid, else (a cast bar anchored below the primary) the label
---           below that bar or the bar, else the grid.
--- The label answers are UnitLabel's FrameAbove / FrameBelow, read off the CONFIG (see there for
--- why) and answering the label's FONTSTRING, whose edges are the text's. Where the bar sits is
--- read off its anchor points: BOTTOM_* on the primary's TOP_* is above, TOP_* on BOTTOM_* below,
--- and anything else overlaps the icons and bounds nothing.

--- The vertical half of where an anchored, enabled cast bar sits on its grid: "TOP", "BOTTOM" or nil.
local function barEdge(unit)
    local c = NS.Units.Castbar(unit) or {}
    if (c.anchorMode or "PRIMARY") ~= "PRIMARY" or c.enabled == false then return nil end
    local mine, theirs = tostring(c.castbarPoint or "BOTTOM_MIDDLE"), tostring(c.anchorPoint or "TOP_MIDDLE")
    if mine:find("^BOTTOM") and theirs:find("^TOP") then return "TOP" end
    if mine:find("^TOP") and theirs:find("^BOTTOM") then return "BOTTOM" end
    return nil
end

--- UnitLabel's answer for `unit`'s label on one side of `attach` ("icons" or "castbar"), or nil.
local function labelFrame(lbl, query, unit, attach)
    local fn = lbl and lbl[query]
    return fn and fn(lbl, unit, attach) or nil
end

--- The outermost region on one `side` ("TOP" or "BOTTOM") of the grid: the label on that side of
--- the grid, else, when the cast bar sits on that side (`edge`), the label beyond the bar or the
--- bar, else nil (the grid bounds it). Split out of fitBlock for the CCN 15 ceiling (KCD-4).
local function edgeFrame(lbl, unit, side, bar, edge)
    local query = side == "TOP" and "FrameAbove" or "FrameBelow"
    local own = labelFrame(lbl, query, unit, "icons")
    if own then return own end
    if bar and edge == side then return labelFrame(lbl, query, unit, "castbar") or bar end
    return nil
end

--- Fit this unit's block to the regions its strip has to clear (the header above). Re-asked on
--- every PlaceHandle, because the label and the bar can be moved long after the strip was made.
local function fitBlock(inst)
    local block, grid = inst.handleBlock, inst.grid
    if not (block and grid) then return end
    local unit = inst.unit
    local lbl = NS:GetModule("UnitLabel", true)
    local edge = barEdge(unit)
    local Castbar = (edge ~= nil) and NS:GetModule("Castbar", true) or nil
    local bar = Castbar and Castbar.GetCastbarFrame and Castbar:GetCastbarFrame(unit) or nil
    NS.Util.FitHandleBlock(block, grid, edgeFrame(lbl, unit, "TOP", bar, edge),
        edgeFrame(lbl, unit, "BOTTOM", bar, edge))
end

--- The grid's growth for the place spec's side: the block of secondaries ABOVE the primary grows
--- up, BELOW it grows down, and beside it the secondary grow's own words decide ("down_right" is
--- on top, "up_right" under). Read on every placement, so a settings edit needs no rebuild.
local function growOf(inst)
    local cfg = NS.Units.Icons(inst.unit) or {}
    local side = tostring(cfg.anchor or "RIGHT_MIDDLE"):match("^(%u+)")
    if side == "TOP" then return "UP" end
    if side == "BOTTOM" then return "DOWN" end
    return cfg.secondaryGrow or "right_down"
end

--- The X's click (AF-STRIP-KC, the owner's ruling on the adoption smoke: every strip carries
--- [?][settings][close]). The grid has no switch of its own: the unit's Enable this unit
--- (`units.<unit>.enabled`) is the one that takes it down, and it takes the unit's cast bar and
--- label with it, which the X's tooltip says. Written through Helpers.SetAndRefresh, the Units
--- band's own path, so the switch the X turns off is the one the page and `/kcd set` turn back
--- on, the row's announce runs ReconcileUnits, and every setting under the unit is kept.
local function closeUnit(inst)
    local H = NS.Settings and NS.Settings.Helpers
    local path = "units." .. inst.unit .. ".enabled"
    if H and H.SetAndRefresh then return H.SetAndRefresh(path, false) end
    local S = NS.Settings and NS.Settings.Store
    if S and S.Set then return S.Set(path, false) end
end

--- The X's tooltip: what it turns off, and how to bring it back (page and verb), per unit.
local function closeTooltip(inst)
    local L = NS.L
    return {
        title = L["Hide this display"],
        body  = { L["Turns off this unit's icon grid, cast bar and label (Enable this unit). Their settings are kept."] },
        footer = { L["Bring it back on the Units page (%s) or with %s."]:format(
            L["Enable this unit"], "/kcd set units." .. inst.unit .. ".enabled true") },
    }
end

local function buildHandle(inst, grid)
    if not (KW and KW.DragHandle) then return nil end
    local label = handleText(inst.unit)
    inst.handleBlock = inst.handleBlock or NS.Util.NewHandleBlock(grid)
    local handle = KW.DragHandle(grid, {
        -- The skin owner (skinning-§1): the strip and its help mark wear KickCD's skin.
        owner        = addonName,
        label        = label,
        moveFrame    = grid,
        helpIcon     = NS.Icon and NS.Icon("ph:question") or nil,
        canDrag      = function()
            return not (NS.db and NS.db.profile and NS.db.profile.locked)
        end,
        onDragStop   = function() onDragStop(inst, grid) end,
        -- NO onRightClick (SRC-KC-02, as modules/Castbar_Handle.lua): the right-click is the
        -- gear's own action (DragHandle minor 17), this unit's Icons entry.
        -- The drag-handle settings mark (DragHandle minor 14, LibKa0s#86, AD-86-KC; standard
        -- from minor 15), with its own "Open settings" tooltip. From AF-STRIP-KC it opens THIS
        -- unit's Icons entry on the Units page (NS:OpenUnitSettings).
        settings     = function() NS:OpenUnitSettings(inst.unit, "icons") end,
        settingsTooltip = { title = NS.L["Open settings"] },
        -- The X (AF-STRIP-KC): turns this unit off and keeps its settings (closeUnit above).
        onClose      = function() closeUnit(inst) end,
        closeTooltip = closeTooltip(inst),
        -- The top of the unit's HUD band (HUD.HANDLE over UIParent), written as
        -- the widget's offset over the grid so its help mark is born above it:
        -- above the grid's icons and glow AND above this unit's cast bar, which
        -- can sit on the grid's TOP edge where this strip hangs (KIC-Z07, S06, S12).
        level        = HUD_LEVEL.HANDLE - HUD_LEVEL.GRID,
        tooltip      = {
            title = label,
            body  = { NS.L["Drag to move. Right-click for settings."] },
        },
        -- The placement and the width (PS-KC): the library's, on the unit's block. No onDrop and
        -- no snap, so onDragStop above stays the one save; every move path calls PlaceHandle.
        place        = { extent = inst.handleBlock, grow = function() return growOf(inst) end },
    })
    if not handle then return nil end
    fitBlock(inst)
    return handle
end

--- Fit the block and place the strip and its docked sim strip again: after every move the host
--- makes (a drop, a restored or reset position, a layout or scale pass, a label or cast bar edit),
--- because a move fires no script and without place.onDrop the library re-places only on the
--- strip's show and hide and the block's size change. Only while the strip shows, unless `force`
--- (modules/SimStrip.lua, whose strip takes the hidden strip's slot): a hidden strip places itself
--- on its next show, so a locked pass costs nothing.
function IconGrid:PlaceHandle(inst, force)
    local handle = inst and inst.handle
    if not (handle and handle.Place) then return end
    fitBlock(inst)
    if force or handle:IsShown() then handle:Place() end
end

function IconGrid:ApplyLock(inst)
    local grid = inst.grid
    if not grid then return end
    local profile  = NS.db and NS.db.profile
    local locked   = profile and profile.locked
    inst.cfg = NS.Units.Icons(inst.unit)
    local showTip  = inst.cfg and inst.cfg.showTooltip
    if locked then
        grid:RegisterForDrag()        -- clear all drag buttons
        grid:EnableMouse(false)
        -- SHOWN AND HIDDEN BY THE CALL THAT REGISTERS AND CLEARS THE DRAG, never anywhere else.
        -- A strip left up permanently would be advertising a drag the frame above has just
        -- refused; the two lines have to be the same two lines or they will drift apart.
        if inst.handle then inst.handle:Hide() end
    else
        grid:EnableMouse(true)
        grid:RegisterForDrag("LeftButton")
        -- The host says WHEN the strip shows; where and how wide are the place spec's (PS-KC). The
        -- block is re-fitted first, because every label and lock edit reaches this module through
        -- ApplyLock; a strip already up is placed again, and one coming up places on its own show.
        if inst.handle then
            if inst.handle:IsShown() then
                self:PlaceHandle(inst)
            else
                fitBlock(inst)
                inst.handle:Show()
            end
        end
    end
    -- Per-icon mouse follows (locked AND showTooltip): when locked the
    -- grid frame doesn't capture mouse, so individual icons can claim
    -- it for hover tooltips. When unlocked, the grid wants mouse for
    -- drag and icons must pass through.
    local enableIconMouse = (locked and showTip) and true or false
    for _, btn in ipairs(inst.ordered) do
        btn:EnableMouse(enableIconMouse)
    end
end

IconGrid._BuildHandle = buildHandle
