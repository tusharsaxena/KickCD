-- modules/IconGrid_Render.lua — per-icon widget rendering (peeled from IconGrid.lua, KCD-05)
--
-- The icon-widget prototype (Icon), its factory (CreateIconWidget), the cooldown-
-- swipe / ready-glow rendering and the step-shaped per-unit alpha/tint curves —
-- everything that draws a single icon, apart from the countdown text and its
-- shared ticker (modules/IconGrid_Ticker.lua, #26). Core
-- (IconGrid.lua) owns the per-unit instances, pool, layout orchestration,
-- visibility, and message handlers; it calls IconGrid.CreateIconWidget /
-- IconGrid.BuildCurves (exposed at the bottom). The one reverse dependency
-- (the glow trigger needs "is this unit casting") goes through the instance
-- stamped on each icon (btn.instance / btn.unit) — inst.isCasting() is the
-- per-instance resolver published by core.

local _, NS = ...
-- Perf bracket upvalue (performance-§2 / anti-patterns #43): resolved ONCE at
-- file load, never through an NS lookup on the hot path. core/PerfSetup.lua
-- loads before modules/, so this is always the real instance or its stub.
local Perf = NS.Perf
local IconGrid = NS:GetModule("IconGrid")

local GCD_UPPER = NS.Const.GCD_UPPER
-- The icon's level ladder over its button (frame-layering-§3; core/Constants.lua LAYERS).
local ICON_LEVEL = NS.Const.LAYERS.LEVEL.ICON

-- Step-shaped curves (assigned by BuildCurves) read by Icon:Apply /
-- applyGcdSuppressionAlpha. Render-local state, formerly file-locals in IconGrid.lua.
--
-- The alpha and tint curves are PER UNIT (`_curves[unit] = {alpha, tint, sig}`):
-- their control-point values come from that unit's resolved appearance, so an
-- unlinked focus with its own readyAlpha / cooldownAlpha / cooldownTint renders
-- with those values instead of silently inheriting target's. A linked focus
-- resolves to target's table via NS.Units.Icons and simply builds an identical
-- pair — link-awareness lives in NS.Units, not here.
--
-- gcdSuppressCurve stays module-level and is built once: its control points are
-- the fixed flags 0 and 1 stepping at GCD_UPPER, with nothing config-derived to
-- vary per unit.
local _curves = {}
local gcdSuppressCurve

-- Returned by curvesFor when a unit has no curves yet, so every caller can
-- read `.alpha` / `.tint` unguarded. Shared and never written to.
local EMPTY_CURVES = {}

-- ---------------------------------------------------------------------------
-- Icon tooltip placement (AD-92-KC, LibKa0s#92)
-- ---------------------------------------------------------------------------
--
-- An icon is a BODY element of a HUD display (WowAddonStandards standalone-windows, *Tooltip
-- placement*), so its spell tooltip opens beside the WHOLE display, outside its outer edge: right
-- when it fits, else left, its top level with the hovered icon's, through LibKa0s-Tooltip-1.0's
-- PlaceBeside. Never at the cursor and never off a corner of the icon (the ANCHOR_RIGHT it had).
--
-- THE DISPLAY is the unit's grid plus what moves with it: the docked sim strip while shown, the
-- cast bar while it is anchored to the grid (anchorMode PRIMARY; a FREE bar is a display of its own,
-- as modules/SimStrip.lua says), and the unit label's text while it is shown on the grid or on that
-- anchored bar. Re-read on every hover, so a hidden member drops out. The drag strip is NOT a
-- member: an icon takes the mouse only while the grid is locked, and the strip shows only while it
-- is unlocked (modules/IconGrid_Handle.lua's ApplyLock), so the two never coexist.
--
-- LATE GROWTH. SetSpellByID on a spell whose data is not cached yet shows a short tooltip that
-- the client fills, and resizes, when the data arrives. The placement was clamped for the smaller
-- height, so LibKa0s-Tooltip-1.0's FollowGrowth (minor 2) re-runs it on each OnSizeChanged and once
-- on the next frame while an icon of ours still owns the shown tooltip: the same placer, the same
-- group, re-clamped for the new height. Another owner, or the tooltip hiding, ends the follow.

local TIP_MAJOR = "LibKa0s-Tooltip-1.0"
-- The standard's gap, for the no-library fallback only; with the major present it is read off
-- the library's published TIP_GAP, the one source.
local TIP_GAP_FALLBACK = 2

local function shownMember(list, f)
    if f and f.IsShown and f:IsShown() then list[#list + 1] = f end
end

--- `unit`'s cast bar, when anchored to the grid (a free bar is a display of its own).
local function anchoredCastbar(frames, unit)
    local Castbar = NS:GetModule("Castbar", true)
    if Castbar and Castbar.GetCastbarFrame then
        shownMember(frames, Castbar:GetCastbarFrame(unit))
    end
end

--- `unit`'s label, while shown and attached to the icons, or to a cast bar that is anchored.
local function labelMember(frames, unit, anchored)
    local UnitLabel = NS:GetModule("UnitLabel", true)
    local lbl = UnitLabel and UnitLabel.PeekInstance and UnitLabel:PeekInstance(unit)
    if not (lbl and lbl.frame and lbl.frame:IsShown()) then return end
    local attach = NS.Units.LabelStyle and NS.Units.LabelStyle(unit).attach
    if attach == "icons" or (attach == "castbar" and anchored) then
        frames[#frames + 1] = lbl.text or lbl.frame
    end
end

--- The frames of `unit`'s icon display, the grid first, or nil before the grid exists.
local function tipGroup(unit)
    local grid = IconGrid:GetGridFrame(unit)
    if not grid then return nil end
    local frames = { grid }
    local strips = NS.SimStrip and NS.SimStrip.__strips
    shownMember(frames, strips and strips[unit .. ":icons"])
    local anchored = (NS.Units.Castbar(unit).anchorMode or "PRIMARY") == "PRIMARY"
    if anchored then anchoredCastbar(frames, unit) end
    labelMember(frames, unit, anchored)
    return frames
end

--- Place the shown spell tooltip of icon `btn`: beside its display (PlaceBeside, which falls back
--- to above the icon when neither side fits), else attached above the icon (PlaceAttached), else
--- -- unreadable geometry -- by a relative point above it. Never the cursor. With Tooltip minor 2
--- this is one PlaceOr, remembered for Replace, and FollowGrowth re-places it as the tooltip grows;
--- a Tooltip 1 copy places the same chain by hand and does not follow growth; no major at all
--- takes the relative point.
local function placeIconTip(tip, btn)
    local Tip = LibStub and LibStub(TIP_MAJOR, true)
    local unit = btn.unit or "target"
    local function group() return tipGroup(unit) or btn end
    if Tip and type(Tip.PlaceOr) == "function" then
        Tip.PlaceOr(tip, btn, nil, group)
        Tip.FollowGrowth(tip, btn)
        return
    end
    if Tip then
        if Tip.PlaceBeside(tip, btn, group) then return end
        if Tip.PlaceAttached(tip, btn) then return end
    end
    tip:ClearAllPoints()
    tip:SetPoint("BOTTOM", btn, "TOP", 0, (Tip and Tip.TIP_GAP) or TIP_GAP_FALLBACK)
end

--- The icon's OnLeave: hide the tooltip only while `btn` still owns it (Tooltip.HideFor), so
--- another frame's hover is never dismissed.
local function hideIconTip(btn)
    local Tip = LibStub and LibStub(TIP_MAJOR, true)
    if Tip and type(Tip.HideFor) == "function" then
        Tip.HideFor(GameTooltip, btn)
    elseif GameTooltip and GameTooltip:GetOwner() == btn then
        GameTooltip:Hide()
    end
end

local function safeUnpackColor(c, fr, fg, fb, fa)
    -- Util.Unpack handles nil with sane defaults but we want module-specific
    -- fallbacks for the cooldown tint, so wrap it.
    if not c then return fr or 1, fg or 1, fb or 1, fa or 1 end
    return NS.Util.Unpack(c)
end

-- Resolve an LSM border-texture key to a file path, falling back to a
-- Blizzard-shipped tooltip border when the lib isn't loaded or the key
-- isn't registered. Mirrors fetchBorderTexture in modules/Castbar.lua so
-- the two pieces of UI share one fallback rule.
local function fetchBorderTexture(name)
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM and LSM.Fetch then
        local t = LSM:Fetch("border", name or "Blizzard Tooltip", true)
        if t then return t end
    end
    -- The flat edge or none for the two keys no file backs (core/MediaSetup.lua).
    return (NS.BORDER_EDGES and NS.BORDER_EDGES[name]) or "Interface\\Tooltips\\UI-Tooltip-Border"
end

--- The three inputs an alpha/tint curve pair is built from, flattened into a
--- comparison key. Only these five numbers change a curve's shape; every other
--- field in the "icons" config (border, font, layout, glow, zoom, tooltip)
--- leaves it identical.
---
--- Plain numbers throughout — nothing here is ever secret. These come from the
--- SavedVariables config, not from a cooldown API.
local function curveSignature(cfg)
    local r, g, b = NS.ResolveColor(cfg.cooldownTint, cfg.useClassColorCooldownTint, nil)
    return table.concat({
        cfg.readyAlpha    or 1.0,
        cfg.cooldownAlpha or 0.4,
        r, g, b,
    }, ":")
end

--- Build the shared 0/1 GCD-suppression curve. Config-independent, so it is
--- built once and never rebuilt.
---
--- Steps from 0 (hide swipe + text) to 1 (show) at GCD_UPPER, read against the
--- cooldown's TOTAL length. Same shape as a unit's alphaCurve but the values
--- are visibility flags rather than alphas.
--- The output rides through SetAlphaFromBoolean(true, value, 0) when
--- cfg.suppressGCDSwipe is on.
local function buildGcdSuppressCurve()
    if gcdSuppressCurve then return end

    gcdSuppressCurve = _G.C_CurveUtil.CreateCurve()
    if gcdSuppressCurve.SetType and Enum and Enum.LuaCurveType then
        gcdSuppressCurve:SetType(Enum.LuaCurveType.Linear)
    end
    gcdSuppressCurve:AddPoint(0,                 0)
    gcdSuppressCurve:AddPoint(GCD_UPPER,         0)
    gcdSuppressCurve:AddPoint(GCD_UPPER + 0.001, 1)
    gcdSuppressCurve:AddPoint(3600,              1)
end

--- (Re)build one unit's alpha/tint curves from its resolved icons config
--- (NS.Units.Icons — link-aware, so a linked focus resolves target's table).
---
--- Skips the rebuild when the three curve-shaping values are unchanged
--- (F-016): every "icons" Ka0s_KickCD_ConfigChanged used to land here, so a
--- border, font, layout or glow edit recreated all three curves for nothing.
--- Cheap either way — these are tiny 4-point curves — but the signature check
--- is cheaper still, and it makes "what actually shapes a curve" explicit.
local function buildUnitCurves(unit)
    local cfg = NS.Units.Icons(unit)
    if not cfg then return end

    local sig = curveSignature(cfg)
    local set = _curves[unit]
    if set and set.sig == sig then return end

    local readyAlpha    = cfg.readyAlpha    or 1.0
    local cooldownAlpha = cfg.cooldownAlpha or 0.4
    -- Resolved, not unpacked: the tint's "Use class color" companion feeds the
    -- CURVE, and it is already in the signature above -- so toggling it rebuilds
    -- the curves exactly as moving the swatch does, rather than leaving the old
    -- hue baked into a curve nobody rebuilds.
    local r, g, b = NS.ResolveColor(cfg.cooldownTint, cfg.useClassColorCooldownTint, nil)

    set = { sig = sig }

    -- Step from readyAlpha to cooldownAlpha at GCD_UPPER, read against the
    -- cooldown's TOTAL length (evaluateByTotal). The 0.001s gap
    -- between adjacent points yields a sharp transition under linear
    -- interpolation (LuaCurveType.Linear is the default).
    set.alpha = _G.C_CurveUtil.CreateCurve()
    if set.alpha.SetType and Enum and Enum.LuaCurveType then
        set.alpha:SetType(Enum.LuaCurveType.Linear)
    end
    set.alpha:AddPoint(0,                 readyAlpha)
    set.alpha:AddPoint(GCD_UPPER,         readyAlpha)
    set.alpha:AddPoint(GCD_UPPER + 0.001, cooldownAlpha)
    set.alpha:AddPoint(3600,              cooldownAlpha)

    if _G.C_CurveUtil.CreateColorCurve and CreateColor then
        set.tint = _G.C_CurveUtil.CreateColorCurve()
        if set.tint.SetType and Enum and Enum.LuaCurveType then
            set.tint:SetType(Enum.LuaCurveType.Linear)
        end
        set.tint:AddPoint(0,                 CreateColor(1, 1, 1, 1))
        set.tint:AddPoint(GCD_UPPER,         CreateColor(1, 1, 1, 1))
        set.tint:AddPoint(GCD_UPPER + 0.001, CreateColor(r, g, b, 1))
        set.tint:AddPoint(3600,              CreateColor(r, g, b, 1))
    end

    _curves[unit] = set
end

--- (Re)build the alpha/tint curves. Called once on enable and again on any
--- "icons" config change or profile swap.
---
--- @param unit string|nil  rebuild just this unit, or every unit when omitted.
--- Callers pass nothing: an "icons" edit on a linked pair moves both units'
--- resolved config, and the per-unit signature check makes the unaffected
--- unit's pass a no-op anyway.
local function BuildCurves(unit)
    if not (_G.C_CurveUtil and _G.C_CurveUtil.CreateCurve) then return end

    buildGcdSuppressCurve()

    if unit then
        buildUnitCurves(unit)
        return
    end
    for _, u in ipairs(NS.Units.LIST) do
        buildUnitCurves(u)
    end
end

--- The curve pair for a unit, or an empty table when curves were never built
--- (no C_CurveUtil — Icon:Apply then falls through to its non-curve path).
--- Never returns nil, so callers read `.alpha` / `.tint` without a guard.
---
--- Deliberately does NOT fall back to target's pair: inheriting another unit's
--- alpha/tint is the exact bug this per-unit split exists to fix, so an
--- unbuilt unit renders without curves rather than with the wrong ones.
local function curvesFor(unit)
    return _curves[unit or "target"] or EMPTY_CURVES
end
-- ---------------------------------------------------------------------------
-- Per-icon widget construction
-- ---------------------------------------------------------------------------

-- Methods copied onto each button via Mixin() in CreateIconWidget. We can't
-- setmetatable() a Frame widget — that would clobber the C-side metatable
-- where ClearAllPoints/Show/SetAlpha/etc. live, and they'd become nil calls.
local Icon = {}

-- Published so the headless suites can mix these methods onto a stand-in
-- frame and drive Icon:Apply directly. Not part of the inter-module
-- contract — nothing in the addon reads it; icons get the methods via
-- Mixin() in CreateIconWidget below.
IconGrid.Icon = Icon

local function CreateIconWidget(parent)
    -- A Button (not a Frame) so a future click-to-cast hook is one
    -- :SetAttribute() away. SecureActionButton is intentionally avoided
    -- to keep the icon grid free of protected-frame taint.
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(48, 48)
    btn:EnableMouse(false) -- the grid as a whole handles drag, not individual icons

    -- Spell icon texture. The TexCoord crop is applied by ApplyAppearance
    -- from cfg.zoom; we leave it untouched here so the user-configurable
    -- value is the single source of truth.
    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(btn)
    btn.icon = tex

    -- Per-icon border. A BackdropTemplate child sized over the button so
    -- the edgeFile slices render on top of the icon texture. It sits one rung
    -- ABOVE the cooldown swipe (BORDER over FILL): the two used to tie at
    -- button + 1, which left their order to creation order (KIC-S02). Same
    -- approach used by modules/Castbar.lua so the two pieces of UI share
    -- one LSM "border" texture surface.
    local border = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    border:SetAllPoints(btn)
    border:SetFrameLevel(btn:GetFrameLevel() + ICON_LEVEL.BORDER)
    border:Hide()
    btn.border = border

    -- Cooldown swipe. CooldownFrameTemplate gives us the radial sweep + the
    -- built-in OmniCC integration "for free" — any OmniCC-like addon will
    -- attach its own text overlay to this frame.
    local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
    cd:SetAllPoints(btn)
    -- Explicit, never the implicit parent + 1 (frame-layering-§3): the same
    -- value, now named, under the border.
    cd:SetFrameLevel(btn:GetFrameLevel() + ICON_LEVEL.FILL)
    cd:SetDrawBling(false)
    cd:SetDrawEdge(false)
    -- Hide the built-in CooldownFrameTemplate text so it doesn't fight with
    -- our optional cooldown FontString. Users running OmniCC will have the
    -- module re-show this if needed in a future release.
    if cd.SetHideCountdownNumbers then
        cd:SetHideCountdownNumbers(true)
    end
    -- The swipe is armed only on state work (KickCD#9), so the C side telling us
    -- it has FINISHED is the one signal that it is now stale while the spell may
    -- still be on cooldown: the GCD -> real-cooldown handoff, or a recharge
    -- rolling onto the next charge. A flag, not a re-arm: the ticker consumes it
    -- on its next pass (Icon:_TickCooldown), where it already holds a fresh
    -- handle and knows whether anything is still running.
    cd:SetScript("OnCooldownDone", function() btn._swipeDone = true end)
    btn.cooldown = cd

    -- Cooldown text overlay. We drive this FontString ourselves
    -- (from the shared 0.1s ticker, modules/IconGrid_Ticker.lua) instead of relying on
    -- CooldownFrameTemplate's built-in countdown numbers — those only
    -- render while the swipe is animating, which means they never appear
    -- for secret-protected interrupts where SetCooldown is skipped.
    -- Owning the text also lets us honor cooldownTextFont/Size/Flags and
    -- inherit the parent button's alpha (so the text dims with cooldownAlpha).
    --
    -- It and the charges badge live on their own TEXT OVERLAY frame, the top
    -- rung of the icon (KIC-Z01). A FontString on the button itself draws
    -- under every child frame of the button whatever its layer name, so the
    -- swipe darkened the countdown exactly while it counted and the border
    -- edge cut the badge's corner (KIC-S01). The overlay sits above the glow
    -- too (owner CALL-06), so the numbers stay legible over a proc glow. A
    -- plain child: it inherits the button's alpha, and it takes no mouse, so
    -- the icon's hover tooltip still reaches the button.
    local textLayer = CreateFrame("Frame", nil, btn)
    textLayer:SetAllPoints(btn)
    textLayer:SetFrameLevel(btn:GetFrameLevel() + ICON_LEVEL.OVERLAY)
    textLayer:EnableMouse(false)
    btn.textLayer = textLayer

    local cdText = textLayer:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    cdText:SetPoint("CENTER", btn, "CENTER", 0, 0)
    cdText:Hide()
    btn.cooldownText = cdText

    -- Charges badge — bottom-right corner, à la action-bar charges. The inset
    -- used to be the literal `-2, 2` here; it is icons.chargesOffsetX /
    -- chargesOffsetY now, defaulted to exactly those two numbers, and re-applied
    -- by ApplyChargesAnchor below on every config change.
    local charges = textLayer:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    charges:Hide()
    btn.chargesText = charges

    -- Ready glow. A plain child Frame sized to the icon; LibCustomGlow
    -- attaches its own animated children (textures + AnimationGroups)
    -- when StartGlow runs. The host sits on the EFFECT rung, above the
    -- cooldown swipe and the per-icon border and under the text overlay,
    -- and StartGlow passes LibCustomGlow a small explicit frame level
    -- (ICON_LEVEL.GLOW) so its default +8 no longer leaps over the text
    -- (KIC-Z03, KIC-S08).
    local glow = CreateFrame("Frame", nil, btn)
    glow:SetAllPoints(btn)
    glow:SetFrameLevel(btn:GetFrameLevel() + ICON_LEVEL.EFFECT)
    btn.glow = glow

    -- Per-widget state: cfg points at the owning unit's resolved appearance
    -- (NS.Units.Icons) during Apply so we can re-color/re-alpha without
    -- re-reading the db every time. spellID is set when the icon is acquired
    -- and used for fast lookup. unit / instance are stamped in AcquireIcon so
    -- a de-pooled icon still resolves the right unit's config + cast state.
    btn.spellID   = nil
    btn.cfg       = nil
    btn.unit      = nil
    btn.instance  = nil

    -- Hover tooltip. Only fires when EnableMouse(true) on the icon, which
    -- IconGrid:ApplyLock toggles based on (locked AND icons.showTooltip).
    -- While unlocked, EnableMouse(false) so the grid frame retains the
    -- mouse for dragging. Owned at ANCHOR_NONE and placed beside the unit's
    -- display by placeIconTip (AD-92-KC; was ANCHOR_RIGHT, a corner offset), and
    -- re-placed by Tooltip.FollowGrowth if the spell's data arrives late and the tooltip grows.
    btn:SetScript("OnEnter", function(self)
        local cfg = NS.Units.Icons(self.unit or "target")
        if not (cfg and cfg.showTooltip and self.spellID) then return end
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        -- An item icon shows the item's tooltip (core/Items.lua, KickCD#5).
        local itemID = NS.Items.IDOf(self.spellID)
        if itemID then
            NS.Items.SetTooltip(GameTooltip, itemID)
        elseif GameTooltip.SetSpellByID then
            GameTooltip:SetSpellByID(NS.SpellRanks.Resolve(self.spellID))
        end
        GameTooltip:Show()
        placeIconTip(GameTooltip, self)
    end)
    btn:SetScript("OnLeave", function(self)
        -- Only dismiss the tooltip if it's the one WE set. If the user
        -- moved the mouse from this icon onto another addon's frame
        -- that owns the tooltip, indiscriminately calling :Hide()
        -- would dismiss someone else's hover.
        hideIconTip(self)
    end)

    -- Mix in the Icon methods. The button itself is the public widget.
    return Mixin(btn, Icon)
end

-- The time-varying render (Icon:StartCooldownTick / StopCooldownTick /
-- _TickCooldown / _PaintCooldown) and the shared ticker that drives it live in
-- modules/IconGrid_Ticker.lua (#26, KickCD#9); renderFullCooldown /
-- renderChargeRecharge / renderIdle below call them on the icon, resolved when
-- the widget is mixed.

-- ---------------------------------------------------------------------------
-- Ready glow
-- ---------------------------------------------------------------------------
--
-- Glow rendering is delegated to LibKa0s-Glow-1.0 (core/GlowSetup.lua's
-- NS.GlowLib), the stateless driver over LibCustomGlow-1.0 (vendored under
-- libs/LibCustomGlow-1.0), which it resolves at call time. The driver owns the
-- knob-to-argument mapping and its traps; LibCustomGlow owns the textures,
-- animations and frame levels. We own the trigger decision, the per-slot
-- config plumbing, the knob ranges and clamp, and the unchanged-repaint gate.
--
-- Trigger values (units.<unit>.icons.{primary,secondary}GlowTrigger):
--   * "never"                       — glow off
--   * "always"                      — glow whenever the spell is ready
--   * "target_casting"              — only while target is casting (any spell)
--   * "target_casting_interruptible" — only for interruptible target casts
--
-- Type values are the driver's closed style vocabulary, 1:1 with
-- LibCustomGlow's four glow effects:
--   * "button"   — Blizzard rotating rays + spark
--   * "proc"     — modern Blizzard proc flipbook
--   * "pixel"    — animated pixel border
--   * "autocast" — pet auto-cast sparkles
--
-- Primary and secondary icons read independent trigger / type / color
-- settings and their own copy of each style's knobs (Const.GLOW_KNOBS:
-- lines, frequency, scale, offsets, ...) — Layout stamps `_isPrimary` on
-- each icon so UpdateGlow knows which slot it's in.

-- Per-frame key the driver's Start/Stop take, so addons sharing a button
-- (e.g. Masque ports) can coexist without each other's glow effects. The
-- button style takes no key (only one Blizzard-style glow per frame); the
-- other three styles do. A stop-all (style nil) is safe here because
-- self.glow is KickCD's own child frame, never a shared one.
--
-- Single-key constraint: today every glow trigger / type writes to the
-- same `"KickCD"` slot, so an icon can host at most one KickCD-managed
-- glow at a time. That's the right shape for the current mutually-exclusive
-- triggers (a spell is either ready-and-castable, or it isn't), but a
-- future "interruptible-target-cast PLUS spell-ready" combined glow
-- would need TWO concurrent glows on the same icon — and LCG enforces
-- that two different glow effects targeting the same key cancel each
-- other.
--
-- To extend safely:
--   1. Promote LCG_KEY to a small enum (LCG_KEY_PRIMARY / LCG_KEY_TARGET
--      or similar — pick names that describe the role, not the visual).
--   2. StartGlow / StopGlow take an explicit key argument; the per-slot
--      decision in UpdateGlow picks which key it's writing to.
--   3. The button style still has no key (one Blizzard-style glow per
--      frame, period) — that constraint is on Blizzard's side, not LCG's,
--      so a combined-glow scenario will need to pick one of the three
--      keyed effects (proc / pixel / autocast) for at least one slot.
-- Until then, leave LCG_KEY single — adding a second key has API churn
-- across StartGlow / StopGlow / UpdateGlow callers, and a real
-- combined-glow scenario hasn't materialized yet.
local LCG_KEY = "KickCD"

-- The out-of-table fallback stays local (the glow's default is not white), but
-- the read itself goes through NS.ResolveColor: colors are stored keyed, and it
-- is what honors the "Use class color" companion beside the swatch.
--
-- THE PLAYER'S CLASS, hence the nil unit token. A ready glow fires on the
-- PLAYER'S OWN interrupt coming off cooldown; that the setting is stored under
-- `units.<unit>.` says nothing about whose class it means (options-ui-§17).
--
-- `fromSkin` is the slot's "Use the skin's color": kc.glow, the swatch's yellow under Ka0s Default and
-- glow.color in every other skin (core/SkinSetup.lua). A class color still comes first.
local function unpackGlowColor(c, useClassColor, fromSkin)
    if type(c) ~= "table" and fromSkin ~= true then return 0.95, 0.95, 0.32, 1 end
    return NS.SkinHudColor(c, useClassColor, nil, fromSkin, "Color", "kc.glow")
end

function Icon:StopGlow()
    local g = self.glow
    if not g then return end
    -- Stop every effect kind unconditionally (style nil) so a stale glow from
    -- a previous type doesn't linger when the user switches types.
    NS.GlowLib.Stop(g, nil, LCG_KEY)
    self._glowKind, self._glowColor = nil, nil
end

-- The per-style knobs (core/Constants.lua's Const.GLOW_KNOBS), by slot. The
-- stored keys are built ONCE here, so the gate below indexes the config with
-- interned strings and concatenates nothing on the SPELL_STATE path. FIELD[i]
-- is the driver's knob name for knob i, the leaf with its first letter
-- lowered (XOffset -> xOffset, ButtonFrequency -> buttonFrequency): all
-- thirteen leaves map exactly onto LibKa0s-Glow-1.0's vocabulary.
local GLOW_KNOBS = NS.Const.GLOW_KNOBS
local KNOB_KEYS  = { primary = {}, secondary = {} }
local FIELD      = {}
for i, knob in ipairs(GLOW_KNOBS) do
    KNOB_KEYS.primary[i]   = "primaryGlow" .. knob.leaf
    KNOB_KEYS.secondary[i] = "secondaryGlow" .. knob.leaf
    FIELD[i] = knob.leaf:sub(1, 1):lower() .. knob.leaf:sub(2)
end

--- One knob's value for the glow call: the stored value clamped into the
--- slider's range, or the knob's default when the stored value is missing or
--- the wrong type. SavedVariables can hold anything (a hand edit, a broken
--- import), and a 900-line pixel glow is a frozen client rather than an error.
local function knobValue(cfg, key, knob)
    local v = cfg and cfg[key]
    if knob.kind == "bool" then
        if type(v) ~= "boolean" then return knob.default end
        return v
    end
    if type(v) ~= "number" then return knob.default end
    if v < knob.min then return knob.min end
    if v > knob.max then return knob.max end
    return v
end

--- Read this slot's knobs into `vals` (the icon's own reused table, keyed by
--- the driver's knob names, so it is handed to the driver as it stands).
--- Truthy when any of them moved since the last read, which is what restarts
--- a running glow for a knob edit as a swatch edit does.
local function readKnobs(vals, cfg, keys)
    local moved = false
    for i, knob in ipairs(GLOW_KNOBS) do
        local v = knobValue(cfg, keys[i], knob)
        local f = FIELD[i]
        if vals[f] ~= v then
            vals[f] = v
            moved = true
        end
    end
    return moved
end

--- Start (or keep) this icon's glow. `cfg` and `isPrimary` pick the slot's
--- knobs; both may be nil, and every knob then reads its default.
function Icon:StartGlow(kind, color, useClassColor, cfg, isPrimary, fromSkin)
    local g = self.glow
    if not g then return end
    -- Resolved HERE rather than in glowConfig so nothing allocates a table on a
    -- path that re-enters on every SPELL_STATE: the idempotency gate below
    -- compares the four resolved numbers, so a class-color toggle restarts the
    -- glow exactly as a swatch edit does and a no-op change still costs nothing.
    local r, gr, b, a = unpackGlowColor(color, useClassColor, fromSkin)
    -- The knobs ride the same gate: read into the icon's own table (made once),
    -- and a moved knob restarts the glow so a slider edit shows at once.
    local vals = self._glowKnobs
    if not vals then
        vals = {}
        self._glowKnobs = vals
    end
    local knobsMoved = readKnobs(vals, cfg, isPrimary and KNOB_KEYS.primary or KNOB_KEYS.secondary)
    -- Idempotency gate: UpdateGlow gets called on every SPELL_STATE re-emit
    -- (Cooldowns:Refresh fires for any non-trivially-equal poll, and charged
    -- secondaries hit this path multiple times per second because
    -- C_Spell.GetSpellCooldownDuration returns a fresh handle each call).
    -- Re-issuing Stop+Start unconditionally replays LCG's animIn — most
    -- visibly the ButtonGlow pop — so skip when nothing changed.
    local prev = self._glowColor
    if not knobsMoved and self._glowKind == kind and prev
       and prev[1] == r and prev[2] == gr and prev[3] == b and prev[4] == a
    then
        return
    end
    -- Stop first so a kind change (e.g. button → pixel) doesn't stack.
    self:StopGlow()
    -- A FRESH color array per restart, never mutated after hand-over: the
    -- button style keeps it by reference (driver trap 4). It doubles as the
    -- gate's record of what is drawing.
    local c = { r, gr, b, a }
    vals.color = c
    -- false when LibCustomGlow-1.0 (or the driver) is absent: no glow is
    -- drawing, so no state is recorded and the next apply tries again.
    if not NS.GlowLib.Start(g, kind, vals, LCG_KEY, ICON_LEVEL.GLOW) then return end
    self._glowKind = kind
    self._glowColor = c
end

-- Resolve the trigger condition for this icon's slot. Reuses the same
-- helpers the addon-wide visibility mode uses so triggers and visibility
-- stay in lockstep semantically.
--
-- The "target_casting_interruptible" branch fires for ANY hostile cast
-- — Lua can't decide notInterruptible because it's secret-tainted in
-- 12.0 — and UpdateGlow applies SetAlphaFromBoolean on the glow frame
-- to actually filter out uninterruptible casts (alpha 0). Same pattern
-- as RefreshVisibility / ApplyInterruptibilityMask above.
local function triggerSatisfied(trigger, inst)
    if trigger == "always" then
        return true
    elseif trigger == "target_casting" then
        return inst and inst.isCasting and inst.isCasting() or false
    elseif trigger == "target_casting_interruptible" then
        local unit = (inst and inst.unit) or "target"
        return NS.State
           and NS.State.IsHostileUnitCasting
           and NS.State.IsHostileUnitCasting(unit)
           or false
    end
    -- "never" or unknown — glow off.
    return false
end

-- Decide glow visibility from the current state, config, and trigger
-- condition. Called from Apply (state changed), ApplyTextConfig
-- (per-slot config changed via Layout), and IconGrid:RefreshAllGlows
-- (target / cast events fire the trigger reevaluation). state.ready is
-- the canonical "spell can be cast" boolean — see modules/Cooldowns.lua.
--
-- For the "target_casting_interruptible" trigger the glow STARTS for
-- any hostile cast (the trigger satisfied branch above) and the glow
-- frame's alpha is then driven by SetAlphaFromBoolean(notInterruptible,
-- 0, 1) — the C-side path that accepts the secret-tainted flag. So
-- uninterruptible casts run the animation invisibly until the flag
-- flips back (UNIT_SPELLCAST_INTERRUPTIBLE) or the cast ends.
--- The glow trigger, type and color for this slot — the primary and the
--- secondaries carry separate schema entries.
local function glowConfig(cfg, isPrimary)
    if isPrimary then
        return cfg.primaryGlowTrigger,   cfg.primaryGlowType,
               cfg.primaryGlowColor,     cfg.useClassColorPrimaryGlowColor,
               cfg.primaryGlowColorFromSkin
    end
    return cfg.secondaryGlowTrigger, cfg.secondaryGlowType,
           cfg.secondaryGlowColor,   cfg.useClassColorSecondaryGlowColor,
           cfg.secondaryGlowColorFromSkin
end

--- Per-cast interruptibility filter (alpha mask on the glow frame). Truthy
--- when the mask took over the glow's alpha, so the caller leaves it alone.
--- Only the target_casting_interruptible trigger masks.
local function applyInterruptibleMask(icon, trigger)
    return trigger == "target_casting_interruptible"
       and icon.glow
       and NS.State.ApplyInterruptibleAlpha
       and NS.State.ApplyInterruptibleAlpha(icon.glow, icon.unit or "target", 1)
end

function Icon:UpdateGlow(state)
    local cfg = self.cfg or NS.Units.Icons(self.unit or "target")
    if not cfg then return self:StopGlow() end

    local trigger, kind, color, useClassColor, fromSkin = glowConfig(cfg, self._isPrimary)

    local ready = state and state.ready and true or false
    if not ready or not triggerSatisfied(trigger, self.instance) then
        self:StopGlow()
        return
    end
    self:StartGlow(kind, color, useClassColor, cfg, self._isPrimary, fromSkin)

    if applyInterruptibleMask(self, trigger) then return end
    if self.glow then self.glow:SetAlpha(1) end
end

--- Evaluate one of the step curves against the cooldown's TOTAL length.
---
--- The curves ask "is this a real cooldown or just the GCD?", and that is a
--- question about how LONG the cooldown is, not how much of it is left. Read
--- off the remaining time instead (which is what shipped first), the final
--- GCD_UPPER seconds of a real 15s interrupt cooldown are indistinguishable
--- from a 1.5s GCD lockout, so the icon brightens — swipe and countdown
--- suppressed with it — a second or two before the spell is actually
--- castable. On an interrupt that is precisely the window being watched.
---
--- :EvaluateTotalDuration classifies once and never drifts: a GCD totals
--- ~1.5s for its whole life, a real cooldown totals 15s+ for its whole life.
--- Like its remaining-based sibling it runs C-side and returns a
--- possibly-secret value — pass the result straight on to a C method.
---
--- docs/midnight-quirks.md records the DurationObject surface as a measured
--- 12.0.7 snapshot rather than a contract, so a client without the method
--- falls back to the old approximation instead of erroring.
local function evaluateByTotal(cdObject, curve)
    if cdObject.EvaluateTotalDuration then
        return cdObject:EvaluateTotalDuration(curve)
    end
    return cdObject:EvaluateRemainingDuration(curve)
end

-- Apply the configured GCD-suppression alpha mask to the cooldown
-- swipe + countdown text using a duration object. When
-- cfg.suppressGCDSwipe is on, the gcdSuppressCurve evaluates to 0 for a
-- cooldown whose TOTAL is below GCD_UPPER (hide) and 1 above (show). The
-- result is fed through SetAlphaFromBoolean(true, value, 0) — both args
-- may be secret-tainted
-- in combat but the C method handles it.
local function applyGcdSuppressionAlpha(icon, cdObject)
    local cfg = icon.cfg or NS.Units.Icons(icon.unit or "target")
    if cfg and cfg.suppressGCDSwipe and gcdSuppressCurve and cdObject
        and icon.cooldown.SetAlphaFromBoolean and icon.cooldownText.SetAlphaFromBoolean
    then
        local visAlpha = evaluateByTotal(cdObject, gcdSuppressCurve)
        icon.cooldown:SetAlphaFromBoolean(true, visAlpha, 0)
        icon.cooldownText:SetAlphaFromBoolean(true, visAlpha, 0)
    else
        icon.cooldown:SetAlpha(1)
        icon.cooldownText:SetAlpha(1)
    end
end

-- Apply a Ka0s_KickCD_SpellState payload to this icon. Payload shape:
--   { spellID, ready, isActive, cdObject, chargeCdObject, charges, count }
--
-- Three branches:
--   1. cdObject non-nil — full spell-level cooldown (real CD or
--      just-GCD). Curves drive the icon-body alpha / tint so a GCD-only
--      window still reads as "ready"; a real CD past the GCD threshold
--      dims and tints the icon. Swipe + text render unconditionally,
--      gated on cfg.suppressGCDSwipe via gcdSuppressCurve.
--   2. chargeCdObject non-nil — partial-charge recharge timer ticking
--      while at least one charge is still available. Render swipe + text
--      WITHOUT mutating alpha / tint — the spell IS castable
--      (state.ready stays true), it just has fewer charges than max.
--   3. otherwise — no cooldown at all. Plain ready
--      visuals; no swipe / text.
--
-- The GCD-vs-real-CD and ready-vs-charging distinctions all happen
-- C-side via curve evaluation; Lua never compares the spell's
-- secret-tainted remaining time directly.
--
-- EMIT = STATE CHANGED, TICKER = TIME PASSED (KickCD#9). Apply does the state
-- work: picks the branch, arms the swipe, paints the first frame and puts the
-- icon on (or takes it off) the 0.1s ticker in modules/IconGrid_Ticker.lua.
-- From then on the ticker re-fetches the handle and re-runs the curves and the
-- text by itself, so Cooldowns emits only when a plain field moves.
--- Did any PLAIN state field move between two payloads?
---
--- The gate on Icon:Apply's state work. When none of the fields below moved,
--- the branch, the swipe, the glow and the ticker registration are all exactly
--- as the last apply left them, and the time-varying visuals are the ticker's.
--- Since KickCD#9 Cooldowns no longer re-emits for a fresh handle, so a
--- payload that fails this gate is the conservative secret-charges emit, a
--- second unit's fan-out, or a seed.
---
--- Charges are deliberately NOT part of this gate. They can be secret, and a
--- secret cannot be compared — while the badge renders one fine via
--- SetFormattedText's C-side path. Gating on an uncomparable value would
--- strand a stale count on screen for a whole fight, so the badge is simply
--- always refreshed; it is two calls.
local function plainStateMoved(prev, next_)
    if not prev then return true end
    if prev.ready    ~= next_.ready    then return true end
    if prev.isActive ~= next_.isActive then return true end
    -- Handle PRESENCE picks the render branch (full cooldown / charge
    -- recharge / idle); handle IDENTITY changes constantly and means nothing.
    if (prev.cdObject       == nil) ~= (next_.cdObject       == nil) then return true end
    if (prev.chargeCdObject == nil) ~= (next_.chargeCdObject == nil) then return true end
    return false
end

--- Arm the swipe from `h` and hand the icon to the ticker on `branch`.
--- The ONLY call to SetCooldownFromDurationObject on the state path: a fresh
--- handle per tick would risk restarting the swipe animation, and the C side
--- keeps animating the handle it was given. The ticker re-arms only a swipe
--- that has already finished (Icon:_TickCooldown).
local function armCooldown(icon, h, branch)
    icon.cooldown:SetCooldownFromDurationObject(h)
    icon.cooldown:Show()
    icon:StartCooldownTick(h, branch)
end

--- Branch 1: full spell-level cooldown (real CD or just-GCD). The first frame
--- of body alpha / tint, suppression alpha and text is painted by
--- StartCooldownTick with the same call a tick makes.
local function renderFullCooldown(icon, state)
    -- *Dim text with the icon* off (SC-27): the curve's alpha goes onto the art each tick
    -- (Icon:_PaintCooldown), so the button, which carries the text, stands at full opacity; on, the
    -- art is put back and the button takes the curve as before. A state change, never a tick.
    if icon._dimArt then
        icon:SetAlpha(1)
    elseif icon._artDimmed then
        IconGrid.ResetArtAlpha(icon)
    end
    armCooldown(icon, state.cdObject, 1)
end

--- Branch 2: charge recharge ticking; spell is still castable.
--- Show swipe + countdown text but keep the icon body at ready
--- visuals (no alpha dim, no tint shift). state.ready stays true
--- so the glow trigger keeps firing as configured.
local function renderChargeRecharge(icon, state, cfg)
    if icon._artDimmed then IconGrid.ResetArtAlpha(icon) end
    icon:SetAlpha(cfg.readyAlpha or 1.0)
    icon.icon:SetVertexColor(1, 1, 1)
    armCooldown(icon, state.chargeCdObject, 2)
end

--- Branch 3: no active cooldown of any kind. Plain ready visuals.
local function renderIdle(icon, cfg)
    if icon._artDimmed then IconGrid.ResetArtAlpha(icon) end
    icon:SetAlpha(cfg.readyAlpha or 1.0)
    icon.icon:SetVertexColor(1, 1, 1)
    icon.cooldown:Hide()
    icon.cooldown:Clear()
    icon:StopCooldownTick()
end

--- Charges badge. Visibility = "this spell has charges at all",
--- not "this spell has > 0 charges". Compat.GetSpellCharges returns nil
--- for spells that don't track charges (regular Mind Freeze etc.) and a
--- number (0..max) for spells that do, so the truthy check on `c` is
--- the right gate — and it works for plain numbers, secret-tainted
--- numbers (in-combat guarded spells), and the nil/no-charges case
--- alike. SetFormattedText is the canonical secret-safe render path
--- (the format is interpreted C-side, accepts secret args without
--- erroring; same pattern as the cooldown text overlay).
local function renderChargesBadge(icon, cfg, state)
    local c = state and state.charges
    -- An item's carried count (SC-31), only while Show item count is on: an item has no charges, and
    -- core/Items.lua's State carries a plain count (a secret one reads as none).
    if c == nil and cfg.showItemCount and state then c = state.count end
    if cfg.showCharges and c then
        icon.chargesText:SetFormattedText("%d", c)
        icon.chargesText:Show()
    else
        icon.chargesText:Hide()
    end
end

--- The state work: branch choice, swipe arm, first paint, ticker registration.
local function renderState(icon, state, cfg)
    -- Resolve THIS icon's unit curves, not a module-level pair — an unlinked
    -- focus has its own readyAlpha / cooldownAlpha / cooldownTint.
    local curves = curvesFor(icon.unit)
    -- The branch predicate is "which duration handle is non-nil", which an
    -- if/elseif states far more clearly than a dispatch table would.
    if state and state.cdObject and curves.alpha then
        renderFullCooldown(icon, state)
    elseif state and state.chargeCdObject then
        renderChargeRecharge(icon, state, cfg)
    else
        renderIdle(icon, cfg)
    end
end

--- Apply a Ka0s_KickCD_SpellState payload.
-- @param state table   the payload (see the block comment above)
-- @param force boolean pass true when re-applying after a CONFIG change
--        rather than a fresh poll. Config re-applies hand back the SAME
--        state table, so the gate would correctly conclude "nothing moved"
--        and skip the very work the config change was meant to refresh.
-- @param parentKey string|nil the Perf bucket this apply is running inside
--        (performance-§3). Only IconGrid:OnSpellState passes one; the other
--        two callers — BuildActiveList's initial paint and ApplyTextConfig's
--        re-apply — run under no bracket, and saying "spellState" for them
--        would report containment inside a handler that never ran.
function Icon:Apply(state, force, parentKey)
    local __t0 = Perf.on and debugprofilestop()
    local cfg = self.cfg or NS.Units.Icons(self.unit or "target")
    local stateWork = force or plainStateMoved(self._lastState, state)
    -- Cache so ApplyTextConfig can re-render with fresh cfg when the user
    -- toggles showCooldownText (or any other visual state) mid-cooldown
    -- without waiting for the next SPELL_STATE message.
    self._lastState = state

    if stateWork then
        renderState(self, state, cfg)
        -- Ready glow (off when on cooldown, on when castable). Driven from
        -- state.ready so it picks up the same "is castable" decision the
        -- rest of the UI uses; primary vs secondary chooses which schema
        -- entry's type/color applies. The trigger also depends on the UNIT's
        -- cast state, which changes independently of the spell — but
        -- IconGrid:OnUnitCastEvent already re-runs UpdateGlow across every icon
        -- on each UNIT_SPELLCAST_* transition, so that path stays covered.
        self:UpdateGlow(state)
    end

    renderChargesBadge(self, cfg, state)
    if __t0 then Perf.Note("iconApply", debugprofilestop() - __t0, parentKey) end
end

-- Apply zoom (icon TexCoord crop) and border (visibility / color /
-- thickness). Called from Layout() so any /kcd set or panel change
-- takes effect on the next layout pass without a full rebuild.
-- The zoom is floored at the library's ICON_CROP (0.08) at draw time (the owner's R11): a stored
-- value below it draws at 0.08, a tighter one (the 0.10 default) stands, nothing saved is rewritten.
function Icon:ApplyAppearance(cfg)
    cfg = cfg or NS.Units.Icons(self.unit or "target")
    NS.CropIcon(self.icon, NS.IconFloor(cfg.zoom))

    local show = cfg.borderShow and true or false
    if show then
        -- "Use the skin's border" (settings/Icons.lua, OptionsCompose's icon family): while the
        -- companion is set, the style AND the thickness are the skin's icon border
        -- (icon.borderStyle, icon.borderSize; Solid 1px in every skin), the stored picks kept for
        -- when it is off. Resolved here, in the layout pass, never per SPELL_STATE: the icon is
        -- pooled, so nothing is recorded on it (no S.IconBorder), it is re-resolved on every
        -- Layout and on the owner's OnLooksChanged (modules/IconGrid.lua).
        local follow = cfg.borderTextureFromSkin
        local size = tonumber(NS.SkinResolve("icon.borderSize", cfg.borderSize, follow)) or 1
        if size < 1 then size = 1 end
        -- BackdropTemplate's SetBackdrop wants the table verbatim each call.
        -- edgeFile is an LSM border texture; edgeSize is the thickness of
        -- that texture's edge slices. Color tints the texture via
        -- SetBackdropBorderColor.
        self.border:SetBackdrop({
            edgeFile = fetchBorderTexture(NS.SkinResolve("icon.borderStyle", cfg.borderTexture, follow)),
            edgeSize = size,
        })
        -- Through NS.ResolveColor so the border's "Use class color" companion is
        -- honored. Player-scoped (nil unit): the border frames the player's own
        -- interrupt icon, on the Focus grid exactly as on the Target one.
        self.border:SetBackdropBorderColor(NS.SkinHudColor(cfg.borderColor, cfg.useClassColorBorder, nil,
            cfg.borderColorFromSkin, "Color", "icon.border"))
        self.border:Show()
    else
        self.border:Hide()
    end
end

-- Wire the cooldown text font / size / flags on this icon in response to a
-- config change. The built-in CooldownFrameTemplate countdown numbers are
-- always suppressed — we render our own FontString via StartCooldownTick
-- so the text displays even when the swipe is hidden (interrupts) and
-- inherits parent alpha for free.
--- Clamp a hand-editable pixel offset into the range the slider offers.
---
--- These come from SavedVariables, where nothing stops a `chargesOffsetX = 900`
--- typed by hand or left by a broken import. Out of range is not an error, it is
--- a badge parked somewhere off the icon with no way to tell why — so it lands
--- on the nearest legal value instead, which is what the slider would have done.
local CHARGES_OFFSET_LIMIT = 32

local function chargesOffset(v, fallback)
    if type(v) ~= "number" then return fallback end
    if v < -CHARGES_OFFSET_LIMIT then return -CHARGES_OFFSET_LIMIT end
    if v >  CHARGES_OFFSET_LIMIT then return  CHARGES_OFFSET_LIMIT end
    return v
end

--- The charges badge's face: the skin's HUD face (hud.font), with the size of the NumberFontNormal
--- it was built from (DECISIONS D4: it has no setting of its own, so it follows the skin as the rest
--- of the HUD text does), scaled to the skin's HUD face (LibKa0s v1.82.0, D-09), and the Font
--- outline's flags (From skin, D-07: the template's OUTLINE under All text and HUD text only).
--- Read off the font OBJECT, never the FontString,
--- which carries the last face set here. A face LibSharedMedia cannot fetch keeps the template's,
--- and so does no face at all: while the Scope's Ignore fonts is on, the skin answers nil for
--- hud.font (LibKa0s v1.81.0, R-1) and the badge, having no pick of its own, draws the client's
--- number face. Nothing is fetched then, so no LibSharedMedia default can stand in for it.
---
--- The shadow is the skin's `hud.shadow` (SD-SK-KC.1, cause D6), through S.HudFont as the countdown's
--- is: a raw SetFont kept the template's shadow under every skin, where Ka0s Default states none.
---
--- SC-2 (settings-coverage/2026-12-24): the badge has the composed font block now
--- (settings/Icons.lua, Charges font), every companion defaulting on. With the companions on it draws
--- exactly as before: the face resolves with NO stored pick (so Ignore fonts and a skin with no face
--- still keep the template's), the size is the stored one, defaulting to the template's, and the
--- color is the skin's HUD text color, a skin with no answer leaving the template's. A companion
--- turned off draws the player's pick instead. Read on the config pass, never per tick.
local chargesOpts = {}

local function chargesFace(cfg, LSM, base)
    local key
    if cfg.chargesFontFromSkin ~= false then
        key = NS.SkinResolve("hud.font", nil, true)
    else
        key = cfg.chargesFont
    end
    return (key and LSM and LSM.Fetch and LSM:Fetch("font", key, true)) or base
end

local function applyChargesFont(icon, LSM, cfg)
    local fobj = _G.NumberFontNormal
    if not (fobj and fobj.GetFont and icon.chargesText and icon.chargesText.SetFont) then return end
    local base = fobj:GetFont()
    local face = chargesFace(cfg, LSM, base)
    if face then
        local fromSkin = cfg.chargesFontFromSkin ~= false
        chargesOpts.face = face
        chargesOpts.size = NS.SkinHudSize(cfg.chargesSize or NS.CHARGES_FONT_SIZE or 14, fromSkin)
        chargesOpts.flags = NS.SkinFontFlags(cfg.chargesFlags)
        chargesOpts.shadow = cfg.chargesShadow == true
        chargesOpts.shadowFromSkin = cfg.chargesShadowFromSkin ~= false
        NS.Skin.HudFont(icon.chargesText, chargesOpts)
    end
    if not icon.chargesText.SetTextColor then return end
    if cfg.chargesColorFromSkin ~= false and not cfg.useClassColorCharges then
        -- As before (cause D2): the skin's HUD text color; no answer leaves the template's.
        local r, g, b, a = NS.Skin.HudTextColor()
        if r then icon.chargesText:SetTextColor(r, g, b, a) end
        return
    end
    -- Player-scoped, as the countdown's color: the badge counts the player's own charges.
    icon.chargesText:SetTextColor(NS.SkinHudColor(cfg.chargesColor, cfg.useClassColorCharges, nil,
        cfg.chargesColorFromSkin, "HudTextColor"))
end

--- The badge's anchor point (SC-7): a stored token from core/Constants.lua's nine, else the bottom
--- right corner it always sat in.
local function chargesAnchor(v)
    if NS.Const.CHARGES_ANCHOR_SET[v] then return v end
    return "BOTTOMRIGHT"
end

--- Re-anchor the charges badge from this unit's configured point and inset.
function Icon:ApplyChargesAnchor(cfg)
    cfg = cfg or NS.Units.Icons(self.unit or "target")
    local point = chargesAnchor(cfg and cfg.chargesAnchor)
    self.chargesText:ClearAllPoints()
    self.chargesText:SetPoint(point, self, point,
        chargesOffset(cfg and cfg.chargesOffsetX, -2),
        chargesOffset(cfg and cfg.chargesOffsetY, 2))
end

local fontOpts = {}

function Icon:ApplyTextConfig(cfg)
    cfg = cfg or NS.Units.Icons(self.unit or "target")
    if self.cooldown.SetHideCountdownNumbers then
        self.cooldown:SetHideCountdownNumbers(true)
    end

    -- The badge's inset travels with the cooldown text's font: both are
    -- "annotations" on the icon, both come off the same cfg table, and both are
    -- re-applied by the one CONFIG_CHANGED pass that reaches this function.
    self:ApplyChargesAnchor(cfg)

    -- SC-1: the countdown's place, CENTER 0, 0 by default as it was built; clamped like the badge's.
    -- Re-anchored only when the offsets moved: a relayout re-runs this for every icon, and the
    -- anchor it set at build time (CreateIconWidget) is already CENTER 0, 0.
    local tx = chargesOffset(cfg.cooldownTextOffsetX, 0)
    local ty = chargesOffset(cfg.cooldownTextOffsetY, 0)
    if tx ~= (self._cdTextX or 0) or ty ~= (self._cdTextY or 0) then
        self.cooldownText:ClearAllPoints()
        self.cooldownText:SetPoint("CENTER", self, "CENTER", tx, ty)
        self._cdTextX, self._cdTextY = tx, ty
    end

    -- SC-4: the radial swipe, drawn unless the player turned it off. A property of the pooled frame,
    -- set here on every config pass and on every Layout that re-applies this icon.
    if self.cooldown.SetDrawSwipe then self.cooldown:SetDrawSwipe(cfg.showCooldownSwipe ~= false) end

    -- SC-27: where the ticker writes the cooldown dim, resolved once here so the tick reads a field
    -- (options-ui-§29). True: onto the art, the text at full opacity.
    self._dimArt = cfg.dimTextWithIcon == false

    local mediaFont = nil
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM then
        -- "Use the skin's font" (icons.cooldownTextFontFromSkin): the face is hud.font while it
        -- is set; the size stays stored, and flags, color and shadow have their own rows below.
        mediaFont = LSM:Fetch("font", NS.SkinResolve("hud.font", cfg.cooldownTextFont,
            cfg.cooldownTextFontFromSkin) or "")
    end
    applyChargesFont(self, LSM, cfg)
    local fontPath = mediaFont
    if not fontPath then
        fontPath = self.cooldownText:GetFont()
    end
    -- NS.SkinFontFlags: "NONE", the PRE-v5 stored token core/Database.lua rewrites, is the
    -- empty string the client's SetFont spells, for the frame or two before that migration
    -- lands; From skin (the default since LibKa0s v1.82.0) follows the Font outline. The size
    -- scales to the skin's HUD face while the face follows it (D-09).
    --
    -- The countdown's drop shadow goes with the face, through S.HudFont: a 12.0.7 client draws only
    -- a font object's shadow, and every call sets or clears it, so a shadow turned off does not
    -- keep drawing on the next spell to take this pooled string. S.HudShadow's answers are the
    -- library's to apply while the companion is on. The table is refilled, never rebuilt.
    fontOpts.face = fontPath
    fontOpts.size = NS.SkinHudSize(cfg.cooldownTextSize or 14, cfg.cooldownTextFontFromSkin)
    fontOpts.flags = NS.SkinFontFlags(cfg.cooldownTextFlags)
    fontOpts.shadow = cfg.cooldownTextShadow
    fontOpts.shadowFromSkin = cfg.cooldownTextShadowFromSkin == true
    NS.Skin.HudFont(self.cooldownText, fontOpts)

    -- The countdown's COLOR, after the font (S.HudFont's rule), applied unconditionally for the same
    -- pooled string.
    --
    -- classColorSource is "player" and the path does NOT decide that: this text
    -- counts down the PLAYER'S OWN interrupt, so it is the player's class the
    -- swatch defers to on both units' grids. Hence nil for the unit token.
    self.cooldownText:SetTextColor(NS.SkinHudColor(cfg.cooldownTextColor, cfg.useClassColorCooldownText,
        nil, cfg.cooldownTextColorFromSkin, "HudTextColor"))

    -- Re-render so a showCooldownText toggle (or any other visual state
    -- change) flowing through Layout takes effect immediately on a
    -- currently-active cooldown, without waiting for the next SPELL_STATE.
    if self._lastState then
        -- force=true: this hands back the SAME table, so the plain-state gate
        -- would see "nothing moved" and skip exactly the work this config
        -- change needs redone.
        self:Apply(self._lastState, true)
    else
        self.cooldownText:Hide()
    end
end

-- ---------------------------------------------------------------------------
-- Exposed to modules/IconGrid.lua
-- ---------------------------------------------------------------------------
IconGrid.CreateIconWidget = CreateIconWidget
IconGrid.BuildCurves      = BuildCurves
-- Published so the headless suites can assert that each unit got its OWN curve
-- pair and that an unchanged config reuses the same objects. Nothing in the
-- addon reads it — Icon:Apply calls the file-local directly.
IconGrid.CurvesFor        = curvesFor
IconGrid.CurveSignature   = curveSignature

-- ---------------------------------------------------------------------------
-- Exposed for unit testing
-- ---------------------------------------------------------------------------
--
-- Pure file-locals with no frame dependency, published so the headless
-- harness can reach them (same idiom as Castbar.AutoSizeLong). The addon
-- itself keeps calling the locals directly.
IconGrid.SafeUnpackColor = safeUnpackColor
IconGrid.UnpackGlowColor = unpackGlowColor
IconGrid.TriggerSatisfied = triggerSatisfied
IconGrid.PlainStateMoved  = plainStateMoved
-- The two curve painters the ticker (modules/IconGrid_Ticker.lua) runs per tick.
IconGrid.EvaluateByTotal         = evaluateByTotal
IconGrid.ApplyGcdSuppressionAlpha = applyGcdSuppressionAlpha
IconGrid.FetchBorderTexture = fetchBorderTexture
IconGrid.ChargesAnchor      = chargesAnchor
-- The icon tooltip's display group and placement (AD-92-KC).
IconGrid.TipGroup     = tipGroup
IconGrid.PlaceIconTip = placeIconTip
