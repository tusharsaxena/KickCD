-- modules/Castbar_Handle.lua -- the cast bar's drag strip (peeled from Castbar.lua)
--
-- LibKa0s-Widgets-1.0's DragHandle, wearing this addon's strings and callbacks:
-- the library resolution, the strip's label, and the build itself. Castbar_Frame.lua
-- (peeled from Castbar.lua, #24) keeps everything the strip calls BACK into -- whether a drag is allowed
-- (`Castbar.DragAllowed`, which the PRIMARY anchor mode refuses) and where the
-- anchor is written when one stops (`Castbar.SaveAnchor`) -- because both are
-- also the bar's own drag scripts' answers and neither is about the strip.
--
-- Peeled because adopting the widget took Castbar.lua to 1501 LOC against
-- layout-1's 1500 hard cap. modules/Castbar_Skin.lua was peeled from the same
-- file for the same reason at 1489, and its header describes the pattern this
-- one follows: shared helpers come off the module table rather than being
-- duplicated, and Castbar.lua loads first so they exist by the time anything
-- here runs.
--
-- The adoption was supposed to DELETE code, and against the hand-written hint it
-- did -- but the hint was four lines and a strip is a widget with a label, a
-- tooltip, a right-click and two gates, so the file grew. That is the honest
-- shape of this trade and it is why the peel came with it.

local addonName, NS = ...
local L = NS.L
local Castbar = NS:GetModule("Castbar")

-- The drag strip's library, resolved at file load beside LSM and for the same
-- reason: a VENDORED major either registered before modules/ was reached or never
-- will, so asking once is asking as often as the question can be answered.
-- LibKa0s-Widgets-1.0 publishes `lib.DragHandle` and `lib.DRAG_HANDLE` out of
-- libs/LibKa0s/WidgetsDragHandle.lua (its own minor 2, paired on the shell's) --
-- the dark fill, the 1px gold edge, the centered gold label bounded on both
-- sides, the help mark with its art fallback and its hover tint, the tooltip
-- bands, the two drag scripts and the width arithmetic. AuraMaster drew that
-- strip per container and ConsumableMaster over its macro bar; this file drew a
-- line of hint text, and the strip is what the hint is being traded for.
--
-- NIL IS A REAL ANSWER, exactly as it is for LSM above and for NS.Icon in
-- core/MediaSetup.lua: an install missing libs/LibKa0s gets a cast bar with no
-- strip, which is what buildHandle returns and what ApplyLock's
-- `if frame.dragHandle` guard already tolerates.
local KW = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local HUD_LEVEL = NS.Const.LAYERS.LEVEL.HUD   -- frame-layering-§2 (core/Constants.lua LAYERS)

--- The strip's label: the UNIT's, not the addon's.
---
--- Both bars can be unlocked at once and both strips are the same box in the same
--- gold, so a label reading "KickCD castbar" twice would not say which bar it
--- moves. The old hint could afford the addon's name because a FontString was all
--- there was; the strip's tooltip carries the addon name now (L["KickCD castbar"]
--- is its title, the same key RenderCast's preview still uses further down this
--- file) and the label spends its width on the thing that differs.
---
--- TWO WHOLE KEYS, not ("%s castbar"):format(unitWord). localization-§1/localization-§2 make
--- the key the English source string, and a sentence assembled at runtime is not
--- one -- it is two fragments no translator can see the shape of. The inline
--- unit test is drawUnitBand's (settings/Panel_Render.lua), which picks L["Target"] /
--- L["Focus"] the same way.
local function handleLabel(unit)
    return (unit == "focus") and L["Focus castbar"] or L["Target castbar"]
end

--- The unit whose cast bar settings govern this bar: Target's for a linked Focus (core/Units.lua's
--- sourceUnit, which Units.Castbar reads through), else the bar's own.
local function castbarSource(unit)
    return NS.Units.IsLinked(unit) and "target" or unit
end

--- The X's click (AF-STRIP-KC, the owner's ruling on the adoption smoke: every strip carries
--- [?][settings][close]): Enable cast bar off for the unit that governs this bar, through
--- Helpers.SetAndRefresh, the page's own write, so every other cast bar setting is kept and the
--- page's tick and `/kcd set` turn it back on. A linked Focus's own castbar.enabled is never read
--- while it is linked, so writing it would close nothing: the X writes Target's, and its tooltip
--- says that hides both bars. The Target X hides a linked Focus's bar for the same reason, and
--- its tooltip says so too.
local function closeBar(inst)
    local path = "units." .. castbarSource(inst.unit) .. ".castbar.enabled"
    local H = NS.Settings and NS.Settings.Helpers
    if H and H.SetAndRefresh then return H.SetAndRefresh(path, false) end
    local S = NS.Settings and NS.Settings.Store
    if S and S.Set then return S.Set(path, false) end
end

--- The X's tooltip: what it turns off and how to bring it back, read on each hover because the
--- Focus link can move while the strip lives.
local function closeTooltip(inst)
    return {
        title = L["Hide this display"],
        body  = {
            L["Turns off this unit's cast bar (Enable cast bar). Its settings are kept."],
            function()
                if castbarSource(inst.unit) ~= inst.unit then
                    return L["Focus follows Target's cast bar, so this hides both cast bars."]
                end
                -- The Target strip: a linked, enabled Focus reads this bar's settings, so
                -- the same switch hides Focus's bar too (AF-STRIP-KC review).
                if inst.unit == "target" and NS.Units.IsLinked("focus") and NS.Units.IsEnabled("focus") then
                    return L["Focus follows this cast bar, so this hides Focus's cast bar too."]
                end
            end,
        },
        footer = { function()
            return L["Bring it back on the Units page (%s) or with %s."]:format(L["Enable cast bar"],
                "/kcd set units." .. castbarSource(inst.unit) .. ".castbar.enabled true")
        end },
    }
end

--- Build the strip a player drags the bar by: LibKa0s-Widgets-1.0's handle,
--- wearing this addon's strings and callbacks. Parented to the BAR, so it hides,
--- restrata's and dies with it and no teardown path has to learn a new frame.
---
--- WHERE IT HANGS AND HOW WIDE IT IS ARE THE LIBRARY'S (PS-KC, LibKa0s#120:
--- WidgetsDragHandle 18, WidgetsDragPlace 1). The place spec centers the strip on
--- the bar's top edge one DRAG_HANDLE.GAP clear (a bar does not grow, so no `grow`
--- and the side is the top), flips it under the bar, with the docked sim strip,
--- while the stack would leave the top of the screen, and sizes it to
--- max(the bar's width, its own natural width). Through PS-KC this file set the
--- point once at build and the width to the label alone (`ApplyWidth(0)`), because
--- flooring at the frame's width read a VERTICAL bar's ~20px thickness
--- (modules/Castbar_Skin.lua's applyBarGeometry swaps the long axis); the library's
--- max() never truncates the label, so that reason is gone, and a horizontal bar's
--- strip now spans the bar it moves.
---
--- THE EXTENT IS THE BAR'S BLOCK (NS.Util.FitHandleBlock): the bar's width, from the
--- unit label above it (UnitLabel:FrameAbove, when the label is parked on the bar's
--- top) to the label below it (FrameBelow), else the bar's own edges, so the strip
--- clears the label on either side it sits (the owner's 2026-09-21 overlap ruling).
---
--- NO `edge` AND NO `number`: this addon has no house edge painter, and the bar is
--- a plain UIParent child -- nothing here is parented to a protected frame, so no
--- width or level read comes back secret and the widget's own tonumber guard is
--- the right one. Contrast AuraMaster, which must pass both.
---
--- THE TOOLTIP IS THE LIBRARY'S CHROME PLACEMENT (AD-92-KC, LibKa0s#92): the
--- strip is the bar's title bar, so the widget's default attaches its tooltip (and
--- its marks') centered ABOVE the strip, flipping below only without room above
--- (LibKa0s-Tooltip-1.0's PlaceAttached; never the cursor). TP-KC-01's
--- `tooltipPlace = NS.Util.PlaceTooltipBeside` (right or left of the strip) is
--- retired: the standard rules a chrome tooltip above its control.
---
--- @return table|nil  nil without LibKa0s-Widgets-1.0, and in a client that
---                    cannot make the frame -- ApplyLock guards on the field.
--- Fit the bar's block to the label above and below it, re-asked on every PlaceHandle because the
--- label can be parked on the bar, moved or hidden long after the strip was made.
local function fitBlock(inst, frame)
    local block = frame and frame.handleBlock
    if not block then return end
    local lbl = NS:GetModule("UnitLabel", true)
    local top = lbl and lbl.FrameAbove and lbl:FrameAbove(inst.unit, "castbar") or nil
    local bottom = lbl and lbl.FrameBelow and lbl:FrameBelow(inst.unit, "castbar") or nil
    NS.Util.FitHandleBlock(block, frame, top, bottom)
end

local function buildHandle(inst, frame)
    if not (KW and KW.DragHandle) then return nil end
    frame.handleBlock = frame.handleBlock or NS.Util.NewHandleBlock(frame)
    local handle = KW.DragHandle(frame, {
        -- The skin owner (skinning-§1): the strip and its help mark wear KickCD's skin.
        owner        = addonName,
        label        = handleLabel(inst.unit),
        moveFrame    = frame,
        helpIcon     = NS.Icon and NS.Icon("ph:question") or nil,
        canDrag      = function() return Castbar.DragAllowed(inst) end,
        onDragStop   = function() Castbar.SaveAnchor(inst, frame) end,
        -- NO onRightClick (SRC-KC-02; standalone-windows, *A right-click opens what the gear
        -- opens*, standard v2.118.0): DragHandle minor 17 answers a right-click on the strip and
        -- every mark with `settings` below, so the right-click opens this unit's Cast bar entry
        -- as the gear does. Through SRC-KC-01 it opened the parent page (NS:OpenSettings).
        -- The drag-handle settings mark (DragHandle minor 14, LibKa0s#86, AD-86-KC; standard
        -- from minor 15, right of the "?" and left of the X). From AF-STRIP-KC a left click
        -- opens THIS unit's Cast bar entry on the Units page (NS:OpenUnitSettings, whose combat
        -- refusal is OpenSettings'). Its tooltip is its own, "Open settings" as on the library
        -- windows' gears: without settingsTooltip the widget falls back to the strip's, whose
        -- "Drag to move" misreads a mark whose left click opens settings (AD-86-KC review).
        settings     = function() NS:OpenUnitSettings(inst.unit, "castbar") end,
        settingsTooltip = { title = L["Open settings"] },
        -- The X (AF-STRIP-KC): Enable cast bar off, settings kept (closeBar above).
        onClose      = function() closeBar(inst) end,
        closeTooltip = closeTooltip(inst),
        -- The top of the unit's HUD band (HUD.HANDLE over UIParent), written as
        -- the widget's offset over the cast bar, so the strip and its help mark
        -- clear the grid of the same unit as well as the bar (KIC-Z07, S06).
        level        = HUD_LEVEL.HANDLE - HUD_LEVEL.CASTBAR,
        tooltip      = {
            title = L["KickCD castbar"],
            body  = { L["Drag to move. Right-click for settings."] },
        },
        -- The placement and the width (PS-KC): the library's, on the bar's block. No onDrop
        -- and no snap, so Castbar.SaveAnchor stays the one save; every move calls PlaceHandle.
        place        = { extent = frame.handleBlock },
    })
    if not handle then return nil end
    fitBlock(inst, frame)
    return handle
end

--- Fit the block and place the strip and its docked sim strip again: after every move the host
--- makes (a drop, ApplyAnchor on a config, profile or grid-layout pass, a re-skin that resizes the
--- bar, a label edit), because a move fires no script and without place.onDrop the library
--- re-places only on the strip's show and hide and the block's size change. Only while the strip
--- shows, unless `force` (modules/SimStrip.lua): a hidden strip places itself on its next show.
local function placeHandle(inst, force)
    local frame = inst and inst.frame
    local handle = frame and frame.dragHandle
    if not (handle and handle.Place) then return end
    fitBlock(inst, frame)
    if force or handle:IsShown() then handle:Place() end
end

-- Published rather than local: EnsureFrame (Castbar_Frame.lua) is the only caller and it
-- reaches this file through the module table, the same way it reaches Castbar_Skin.
Castbar.BuildHandle = buildHandle
Castbar.PlaceHandle = placeHandle
