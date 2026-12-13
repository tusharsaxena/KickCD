-- modules/UnitLabel.lua
--
-- One identity label per unit (target/focus). A holder frame is created on
-- UIParent, then on Apply is REPARENTED to the unit's ICON GRID — the frame
-- that honors General visibility on the visibility mode alone — so it
-- inherits the grid's shown state and effective alpha for free (i.e. it
-- follows the addon's General visibility, without being cast-gated by a
-- cast bar that hides itself between casts). Its POSITION still tracks the
-- chosen attach frame (cast bar or grid) live via SetPoint, independent of
-- the visibility parent, with no per-frame bookkeeping.
-- Appearance is link-resolved for a linked Focus via NS.Units.LabelStyle, and
-- visibility (show) via NS.Units.LabelShow; only the text stays per-unit
-- (NS.Units.Label). Replaces the two labels the dual-tracking work put on the
-- grid and cast bar directly.
--
-- The label text is a plain addon string (NS.Units.Label(unit).text), never
-- a 12.0 secret value, so SetText/SetFont on it are safe.

local _, NS = ...
local UnitLabel = NS:NewModule("UnitLabel", "AceEvent-3.0")

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

-- The OUTLINE-family flag string fed to FontString:SetFont is NS.SkinFontFlags' (core/SkinSetup.lua):
-- the library's canonical set spells "no flags" as the EMPTY STRING, a real stored value that maps to
-- itself; "NONE", the pre-v5 token, is "" for the frame or two before core/Database.lua's migration
-- lands; and From skin ("@skin", the default since LibKa0s v1.82.0) follows the Font outline.

-- Fallback for every style field Apply reads, in one place. `flags` is
-- deliberately absent: it resolves through NS.SkinFontFlags, which reads the
-- stored token (nil is From skin) rather than the field itself.
local STYLE_DEFAULTS = {
    font     = "Ka0s Prototype",
    size     = 14,
    justifyH = "CENTER",
    justifyV = "MIDDLE",
    rotation = 0,
    attach   = "castbar",
    point    = "BOTTOM",
    relPoint = "TOP",
    offsetX  = 0,
    offsetY  = 0,
}

--- One style field with its fallback applied. Truthiness, not `== nil`, so
--- this reads exactly like the `style.x or default` chain it replaces — an
--- unset field and a falsy one both land on the default, as before.
local function sv(style, key)
    local v = style[key]
    if v then return v end
    return STYLE_DEFAULTS[key]
end

local instances = {}   -- [unit] = { unit, frame, text, enabled }

local function titleCase(unit) return unit:sub(1, 1):upper() .. unit:sub(2) end

function UnitLabel:GetInstance(unit)
    unit = unit or "target"
    local inst = instances[unit]
    if not inst then inst = { unit = unit, frame = nil, text = nil, enabled = false }; instances[unit] = inst end
    return inst
end

--- The unit's instance or nil, never creating one (`/kcd diagnostics`).
function UnitLabel:PeekInstance(unit)
    return instances[unit or "target"]
end

-- The frame this unit's label anchors to, or nil if that widget isn't live.
local function attachFrame(unit, attach)
    if attach == "icons" then
        local m = NS:GetModule("IconGrid", true)
        return m and m:GetGridFrame(unit) or nil
    end
    local m = NS:GetModule("Castbar", true)
    return m and m:GetCastbarFrame(unit) or nil
end

local fontOpts = {}

--- Font face, size and outline flags. LSM is optional (the addon runs without
--- it), and its Fetch can still miss, so the client's own font is the last
--- resort.
local function applyLabelFont(fs, style)
    local fontPath
    if LSM and LSM.Fetch then
        -- "Use the skin's font" (label.style.fontFromSkin, default true): the face is hud.font
        -- while it is set. Read straight off the table, not through sv(), whose truthiness test
        -- would turn a player's false into the fallback.
        fontPath = LSM:Fetch("font", NS.SkinResolve("hud.font", sv(style, "font"), style.fontFromSkin), true)
    end
    -- The size scales to the skin's HUD face while the face follows it (LibKa0s v1.82.0, D-09); the
    -- stored size is never rewritten. Through S.HudFont, which puts the face and the drop shadow
    -- (options-ui-§16's sixth font row) on the string's own font object, the only place a 12.0.7
    -- client draws a shadow, and sets or clears it on every apply. The table is refilled and kept.
    fontOpts.face = fontPath or _G.STANDARD_TEXT_FONT
    fontOpts.size = NS.SkinHudSize(sv(style, "size"), style.fontFromSkin)
    fontOpts.flags = NS.SkinFontFlags(style.flags)
    fontOpts.shadow = style.shadow
    fontOpts.shadowFromSkin = style.shadowFromSkin == true
    NS.Skin.HudFont(fs, fontOpts)
end

--- Text color: a class color first, then the skin's label color while "Use the skin's color" is on
--- (hud.label, gold under Ka0s Default), then the stored swatch, and with neither the font
--- template's own.
---
--- Through NS.SkinHudColor, then NS.ResolveColor (LibKa0s-Core-1.0), so the
--- "Use class color" companion beside the swatch is honored here in the one
--- place, with the collection's rules: the stored ALPHA always applies, and an
--- unresolvable class falls through to the stored swatch rather than to a
--- substitute hue.
---
--- `unit` IS THE UNIT BEING DRAWN, not the unit the style table came from. A
--- linked Focus reads Target's `label.style` (NS.Units.LabelStyle resolves the
--- link) and still draws beside the FOCUS frame, so the class a reader expects
--- to see is their focus's — options-ui-§17's "the unit the surface describes".
local function applyLabelColor(fs, style, unit)
    if style.color or style.colorFromSkin == true then
        fs:SetTextColor(NS.SkinHudColor(style.color, style.useClassColor, unit,
            style.colorFromSkin, "HudLabelColor"))
    end
end

--- Position comes from the chosen attach frame; VISIBILITY comes from the
--- icon grid. The grid is the frame that honors General visibility
--- (IconGrid:RefreshVisibility Show/Hides it on the visibility mode alone),
--- whereas the cast bar additionally hides itself whenever there is no
--- active cast — so parenting to the cast bar would make the label
--- cast-gated instead of visibility-gated. Reparenting the label onto the
--- grid makes it inherit exactly the grid's shown state + effective alpha,
--- i.e. follow General visibility, with no extra event wiring; SetPoint to
--- the attach frame keeps position independent of the parent.
--- Returns the anchor frame (nil when that widget isn't live), which also
--- gates visibility.
local function applyLabelPlacement(f, unit, style)
    local anchorFrame = attachFrame(unit, sv(style, "attach"))
    local gridModule  = NS:GetModule("IconGrid", true)
    local visFrame    = gridModule and gridModule:GetGridFrame(unit) or nil

    f:ClearAllPoints()
    if anchorFrame then
        local parent = visFrame or anchorFrame
        f:SetParent(parent)  -- grid drives visibility; fall back to the anchor only if the grid isn't up yet
        -- AFTER the SetParent, every Apply: the reparent re-derives the level from
        -- the new parent, so a level set once at build would be lost (XS-18). The
        -- label band (HUD.LABEL over its parent) clears the cast bar's content as
        -- well as the grid's, so a label attached to the bar draws ON it, not
        -- under its fill and borders as it did from the grid's tree (KIC-Z06, S05).
        -- A plain non-secure Frame, so this is legal in combat.
        f:SetFrameLevel(parent:GetFrameLevel() + NS.Const.LAYERS.LEVEL.HUD.LABEL)
        f:SetPoint(sv(style, "point"), anchorFrame, sv(style, "relPoint"),
                   sv(style, "offsetX"), sv(style, "offsetY"))
    end
    return anchorFrame
end

--- The text hangs off its 1x1 holder by the LABEL'S OWN POINT, so it grows away from the attach
--- frame (KC-35, KickCD#35). Centered on the holder, as EnsureFrame first places it, a tall face
--- spread half its height below a BOTTOM-anchored holder and down over the icon grid; anchored
--- BOTTOM-to-BOTTOM its bottom edge stays exactly offsetY above the grid's top at any size. A
--- TOP label grows down, a LEFT one grows right, and CENTER stays centered, as before. Every
--- Apply, because the point is configurable. FrameAbove/FrameBelow hand out this FontString,
--- and a SetPoint against a region is live, so the drag strips follow the move (604e922).
local function anchorLabelText(fs, f, style)
    local p = sv(style, "point")
    fs:ClearAllPoints()
    fs:SetPoint(p, f, p, 0, 0)
end

-- Created on UIParent as a placeholder parent; Apply() reparents it to the
-- unit's icon grid once one exists, so its live parent (and therefore its
-- General-visibility show/hide + alpha) tracks the grid, not whichever
-- widget it's positionally anchored to.
function UnitLabel:EnsureFrame(inst)
    if inst.frame then return end
    local f = CreateFrame("Frame", "KickCDUnitLabel" .. titleCase(inst.unit), UIParent)
    f:SetSize(1, 1)
    local fs = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("CENTER", f, "CENTER", 0, 0)
    inst.frame, inst.text = f, fs
end

--- Resolve + apply this unit's label: text (per-unit), appearance + show
--- (both link-resolved), and position (anchored to the chosen attach frame).
--- Shown only when the unit is enabled, the link-resolved show is on, AND an
--- attach frame exists. The holder frame is reparented to the unit's ICON GRID (not the
--- attach frame), so it inherits the grid's own shown state + alpha — i.e.
--- the label follows the addon's General visibility, while its position
--- still tracks the chosen attach frame.
function UnitLabel:Apply(inst)
    self:EnsureFrame(inst)
    local lbl   = NS.Units.Label(inst.unit)
    local style = NS.Units.LabelStyle(inst.unit)
    local fs, f = inst.text, inst.frame

    fs:SetText(lbl.text or "")

    applyLabelFont(fs, style)
    applyLabelColor(fs, style, inst.unit)
    fs:SetJustifyH(sv(style, "justifyH"))
    fs:SetJustifyV(sv(style, "justifyV"))
    if fs.SetRotation then
        fs:SetRotation((sv(style, "rotation") * math.pi) / 180)
    end

    local anchorFrame = applyLabelPlacement(f, inst.unit, style)
    anchorLabelText(fs, f, style)

    -- Visibility follows the styling link (spec 2b): a linked focus mirrors
    -- target's label.show, so hiding the target label hides a linked focus too.
    -- (Text above stays per-unit.) IsEnabled + an attach frame still gate it.
    inst.enabled = NS.Units.IsEnabled(inst.unit)
    f:SetShown(inst.enabled and NS.Units.LabelShow(inst.unit) and anchorFrame ~= nil)
end

--- The label REGION a sibling widget has to clear above `attach`, or nil.
---
--- IT IS THE FONTSTRING, NOT THE FRAME, and the difference is a visible overlap. EnsureFrame
--- builds a 1x1 frame and Apply hangs the text off it by the label's own point (KC-35), so the
--- frame is a single pixel at one end of the text -- anchor anything to it and you land on the
--- label. The FontString is the only region here with the text's real extents, and a
--- SetPoint against one is as good as against a frame. Returning `inst.frame` is what the first
--- attempt did, and the strip still clipped the label (owner, in the client, 2026-09-21).
---
--- Asked by IconGrid and by Castbar_Handle, each of which hangs its drag strip off its own
--- frame's TOP -- the same place this label lands by default, so without this the two draw on
--- top of each other (owner, in the client, 2026-09-21). `attach` is the caller's own target,
--- "icons" or "castbar": the label can be parked on either, and it is only in the way of the
--- one it is actually parked on.
---
--- READ OFF THE CONFIG, NOT OFF THE FRAME, and that is the whole reason this is a function
--- rather than an `inst.frame:IsShown()` at the call site. Both modules answer the same
--- CONFIG_CHANGED, and nothing orders them: an IconGrid handler that ran first would read a
--- shown state this module had not updated yet and anchor the strip against the label's
--- previous answer. The inputs below are exactly the ones Apply uses to decide `SetShown`
--- and where to put the frame, so the two agree whichever runs first.
---
--- Three things all have to hold, and each is a real case:
---   * the label is ATTACHED to the caller's own frame -- a label parked on the cast bar is
---     not above the icon grid, and vice versa;
---   * it is enabled and its link-resolved show is on -- a hidden label occupies nothing;
---   * it hangs off a TOP edge of its anchor. The point is configurable, so a label anchored
---     under the grid, or centered on it, is not in the strip's way either.
--- Anything else answers nil, and IconGrid keeps the position it had before this existed.
---
--- THE FRAME IS MADE HERE IF IT DOES NOT EXIST YET, and that is the second half of reading the
--- config. core/LifecycleSetup.lua stands IconGrid and Castbar up BEFORE this module, so the
--- strips are built and anchored before the first Apply has made a label frame. This used to
--- answer nil for a missing frame, the strip went to the grid, and nothing asked again until the
--- next lock toggle: the overlap the owner still saw after /reload (2026-09-26). A SetPoint
--- against a region is live, so the strip can hang off the text before Apply has placed it, and
--- it follows the text when Apply moves it or changes its font size.
local function frameOnEdge(self, unit, attach, edge)
    local style = NS.Units.LabelStyle(unit)
    if sv(style, "attach") ~= attach then return nil end
    if not (NS.Units.IsEnabled(unit) and NS.Units.LabelShow(unit)) then return nil end
    if not tostring(sv(style, "relPoint")):find(edge, 1, true) then return nil end
    local inst = self:GetInstance(unit)
    self:EnsureFrame(inst)
    return inst.text or inst.frame
end

function UnitLabel:FrameAbove(unit, attach) return frameOnEdge(self, unit, attach, "TOP") end

--- The label region hanging off a BOTTOM edge of `attach`, or nil: FrameAbove's mirror, read the
--- same way off the config. Asked by the drag strips' place spec (PS-KC, LibKa0s#120), which puts a
--- strip UNDER its display for a grid growing up, or flipped near the screen's top, where a label
--- under the display would otherwise sit beneath it.
function UnitLabel:FrameBelow(unit, attach) return frameOnEdge(self, unit, attach, "BOTTOM") end

function UnitLabel:ApplyAll()
    for _, u in ipairs(NS.Units.LIST) do
        self:Apply(self:GetInstance(u))
    end
end

-- A label edit, a per-unit enable toggle, or — for a linked Focus — an
-- icons/castbar edit can all change the resolved label or its anchor, so
-- re-apply on any CONFIG_CHANGED. Cheap: two SetText/SetPoint passes.
function UnitLabel:OnConfigChanged() self:ApplyAll() end
function UnitLabel:OnProfileChanged() self:ApplyAll() end
-- A grid (re)created after we first anchored needs a fresh SetPoint target.
function UnitLabel:OnGridLayout() self:ApplyAll() end
function UnitLabel:OnPlayerEnteringWorld() self:ApplyAll() end
-- A skin, source or override change (the owner's OnLooksChanged, core/SkinSetup.lua) moves the
-- face a following label draws in. Never while the addon is stood down: Apply shows the frames,
-- and Suspend's promise is that nothing re-shows them behind the latch's back.
function UnitLabel:OnSkinLooksChanged()
    if NS.IsDown and NS.IsDown() then return end
    self:ApplyAll()
end
if NS.OnSkinLooksChanged then NS.OnSkinLooksChanged(function() UnitLabel:OnSkinLooksChanged() end) end

-- A target or focus swap moves the class a "Use class color" label reads (FB-KC-01): repaint that
-- unit's color alone. Plain SetTextColor on a non-secure string, so legal in combat.
function UnitLabel:RepaintColor(unit)
    local inst = instances[unit]
    if not (inst and inst.text) then return end
    applyLabelColor(inst.text, NS.Units.LabelStyle(unit), unit)
end
function UnitLabel:OnTargetChanged() self:RepaintColor("target") end
function UnitLabel:OnFocusChanged() self:RepaintColor("focus") end

-- The module's GAME events, as `{ event, method }` rows for
-- NS.RegisterEventList: FILE SCOPE so a stand-up allocates nothing (anti-patterns
-- #43), and a refused name is recorded rather than raised (events-frames-taint-§1).
local LIFECYCLE_EVENTS = {
    { "PLAYER_ENTERING_WORLD", "OnPlayerEnteringWorld" },
    { "PLAYER_TARGET_CHANGED", "OnTargetChanged" },
    { "PLAYER_FOCUS_CHANGED",  "OnFocusChanged" },
}

--- ONE WAY UP, and OnEnable is not it -- this is (slash-commands-§7). The
--- login path and the stand-up path are the same three subscriptions and the
--- same re-apply, written once, and ApplyAll reads the labels FROM CURRENT
--- STATE, so text edited while the addon was off comes back as edited.
function UnitLabel:Resume()
    self:RegisterMessage(NS.MSG.CONFIG_CHANGED,  "OnConfigChanged")
    self:RegisterMessage(NS.MSG.PROFILE_CHANGED, "OnProfileChanged")
    self:RegisterMessage(NS.MSG.GRID_LAYOUT,     "OnGridLayout")
    NS.RegisterEventList(self, LIFECYCLE_EVENTS)
    self:ApplyAll()
end

--- Stand this module down. It owns no timer and no per-unit dispatch frame, so
--- this is the whole of it: three message subscriptions, three game events, and the
--- label frames hidden.
---
--- Hiding here rather than through a show ladder is the one place this addon
--- does so, and it is not the imperative hide slash-commands-§7 warns about: a
--- label has no visibility RULE of its own -- it follows the grid it is anchored
--- to, and Apply only ever runs from a handler this function just unregistered.
--- Nothing can re-show it behind the latch's back, which is what that rule is
--- protecting.
function UnitLabel:Suspend()
    self:UnregisterAllMessages()
    self:UnregisterAllEvents()
    for _, inst in pairs(instances) do
        if inst.frame then inst.frame:Hide() end
    end
end

function UnitLabel:OnEnable()
    -- The latch may ALREADY be down when AceAddon gets here: NS:OnEnable takes
    -- the stored `disabled` hold, and AceAddon enables the addon before its
    -- modules.
    if NS.IsDown and NS.IsDown() then return end
    self:Resume()
end

function UnitLabel:OnDisable()
    self:UnregisterAllMessages()
    self:UnregisterAllEvents()
    for _, inst in pairs(instances) do
        if inst.frame then inst.frame:Hide() end
    end
end
