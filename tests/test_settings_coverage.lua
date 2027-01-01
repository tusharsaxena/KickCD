-- tests/test_settings_coverage.lua — the settings the 2026-12-24 coverage run built
-- (docs/settings-coverage/2026-12-24/, PIL-BLD-KC).
--
-- One block per approved item. Each pins the three things options-ui-§28 asks of a new setting:
-- the default draws or acts exactly as the code did before the setting existed (options-ui-§26),
-- the bounds hold on `/kcd set`, and the value reaches the draw or the decision it names. A
-- `red under:` line names the change each reach case dies under.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- One enabled instance, NumberFontNormal answering a 13-point face before the addon loads, so the
-- charges badge's default size (NS.CHARGES_FONT_SIZE) is read from it the way the client's is.
local inst = T.load(true, true, function(m)
    m.NumberFontNormal = { GetFont = function() return "Fonts\\ARIALN.TTF", 13, "OUTLINE" end }
end)
local NS, mocks = inst.NS, inst.mocks
local IconGrid = NS:GetModule("IconGrid")
local Store = NS.Settings.Store

local P = "units.target.icons."

--- Set `path` to `v` straight in the profile for one case, restoring it always.
local function with(values, fn)
    local before = {}
    for path, v in pairs(values) do
        before[path] = Store.Get(path)
        Store.Set(path, v)
    end
    local ok, err = pcall(fn)
    for path, v in pairs(before) do Store.Set(path, v) end
    if not ok then error(err, 0) end
end

--- A real pooled icon for Target, its config pass run.
local function newIcon()
    local btn = IconGrid.CreateIconWidget(mocks.UIParent)
    btn.unit = "target"
    btn.cfg = NS.Units.Icons("target")
    local drawSwipe = {}
    btn.cooldown.SetDrawSwipe = function(_, v) drawSwipe[#drawSwipe + 1] = v end
    btn:ApplyTextConfig(btn.cfg)
    return btn, drawSwipe
end

local function point(region)
    local p, rel, relP, x, y = region:GetPoint(1)
    return p, rel, relP, x, y
end

local function runVerb(input)
    local frame = mocks.DEFAULT_CHAT_FRAME
    local orig = frame.AddMessage
    frame.AddMessage = function() end
    NS:OnSlashCommand(input)
    frame.AddMessage = orig
end

-- ── SC-1: the countdown's position ──────────────────────────────────────────

test("SC-1 cooldown text offset: the default anchors CENTER 0, 0 as before", function()
    local btn = newIcon()
    local p, rel, relP, x, y = point(btn.cooldownText)
    assertEqual(p, "CENTER"); assertEqual(rel, btn); assertEqual(relP, "CENTER")
    assertEqual(x, 0); assertEqual(y, 0)
end)

test("SC-1 cooldown text offset: a set offset reaches SetPoint", function()
    -- red under: the CENTER 0, 0 literal kept in Icon:ApplyTextConfig
    with({ [P .. "cooldownTextOffsetX"] = 10, [P .. "cooldownTextOffsetY"] = -10 }, function()
        local btn = newIcon()
        local _, _, _, x, y = point(btn.cooldownText)
        assertEqual(x, 10); assertEqual(y, -10)
    end)
end)

test("SC-1 cooldown text offset: /kcd set clamps to -32..32 and a hand edit draws clamped", function()
    with({ [P .. "cooldownTextOffsetX"] = 0 }, function()
        runVerb("set " .. P .. "cooldownTextOffsetX 500")
        assertEqual(Store.Get(P .. "cooldownTextOffsetX"), 32)
        NS.db.profile.units.target.icons.cooldownTextOffsetY = -900
        local btn = newIcon()
        local _, _, _, _, y = point(btn.cooldownText)
        assertEqual(y, -32)
        NS.db.profile.units.target.icons.cooldownTextOffsetY = 0
    end)
end)

-- ── SC-7: the charges badge's anchor point ──────────────────────────────────

test("SC-7 charges anchor: the default pins BOTTOMRIGHT -2, 2 as before", function()
    local btn = newIcon()
    local p, rel, relP, x, y = point(btn.chargesText)
    assertEqual(p, "BOTTOMRIGHT"); assertEqual(rel, btn); assertEqual(relP, "BOTTOMRIGHT")
    assertEqual(x, -2); assertEqual(y, 2)
end)

test("SC-7 charges anchor: a set point reaches SetPoint, the offsets measured from it", function()
    -- red under: the BOTTOMRIGHT literal kept in Icon:ApplyChargesAnchor
    with({ [P .. "chargesAnchor"] = "TOPLEFT" }, function()
        local btn = newIcon()
        local p, _, relP, x, y = point(btn.chargesText)
        assertEqual(p, "TOPLEFT"); assertEqual(relP, "TOPLEFT")
        assertEqual(x, -2); assertEqual(y, 2)
    end)
end)

test("SC-7 charges anchor: /kcd set refuses a token outside the nine, a hand edit falls back", function()
    runVerb("set " .. P .. "chargesAnchor NOWHERE")
    assertEqual(Store.Get(P .. "chargesAnchor"), "BOTTOMRIGHT")
    assertEqual(IconGrid.ChargesAnchor("NOWHERE"), "BOTTOMRIGHT")
    assertEqual(#NS.Const.CHARGES_ANCHORS, 9)
end)

-- ── SC-4: the cooldown swipe ────────────────────────────────────────────────

test("SC-4 cooldown swipe: the default draws the swipe as before", function()
    local _, drawSwipe = newIcon()
    assertEqual(drawSwipe[#drawSwipe], true)
end)

test("SC-4 cooldown swipe: off turns the swipe off on the pooled frame", function()
    -- red under: no SetDrawSwipe call in Icon:ApplyTextConfig
    with({ [P .. "showCooldownSwipe"] = false }, function()
        local _, drawSwipe = newIcon()
        assertEqual(drawSwipe[#drawSwipe], false)
    end)
end)

-- ── SC-27: dim text with the icon ───────────────────────────────────────────

test("SC-27 text dim: the default dims the button, which carries the text, as before", function()
    local btn = newIcon()
    assertFalse(btn._dimArt, "the default writes the dim to the button")
    btn:_PaintCooldown(mocks.__makeDurationObject(30), true)
    assertTrue(btn.__alphaFromBoolean ~= nil or btn.__alpha ~= 1, "the button takes the curve")
    assertEqual(btn.icon.__alphaFromBoolean, nil, "the art is not written")
end)

test("SC-27 text dim: off writes the dim to the art and leaves the button, and the text, opaque", function()
    -- red under: the dim still written only to the button in Icon:_PaintCooldown
    with({ [P .. "dimTextWithIcon"] = false }, function()
        local btn = newIcon()
        assertTrue(btn._dimArt, "the toggle is cached on the icon by the config pass")
        btn:SetAlpha(1)
        btn:_PaintCooldown(mocks.__makeDurationObject(30), true)
        assertTrue(btn.icon.__alphaFromBoolean ~= nil or btn.icon.__alpha ~= 1, "the art takes the curve")
        assertEqual(btn.__alpha, 1, "the button stays at full opacity")
        assertEqual(btn.__alphaFromBoolean, nil, "the button is not written")
        -- A state change back to ready puts the art back.
        btn:Apply({ spellID = 1, ready = true, isActive = false }, true)
        assertEqual(btn.icon.__alpha, 1)
    end)
end)

-- ── SC-31: an item's carried count ──────────────────────────────────────────

test("SC-31 item count: off by default, the badge stays hidden on an item as before", function()
    local btn = newIcon()
    btn:Apply({ spellID = "item:5512", ready = true, isActive = false, count = 3 }, true)
    assertFalse(btn.chargesText:IsShown(), "no badge for an item while Show item count is off")
end)

test("SC-31 item count: on, the badge draws the count", function()
    -- red under: renderChargesBadge reading state.charges only
    with({ [P .. "showItemCount"] = true }, function()
        local btn = newIcon()
        btn:Apply({ spellID = "item:5512", ready = true, isActive = false, count = 3 }, true)
        assertTrue(btn.chargesText:IsShown())
        assertEqual(btn.chargesText:GetText(), "3")
    end)
end)

test("SC-31 item count: a secret count reads as none, a moved count is a state change", function()
    local orig = NS.Compat.GetItemCount
    -- Items.OwnedCount's count half, the one reader since PBR-KC-6 (Items.Count, its old twin, is gone).
    NS.Compat.GetItemCount = function() return T.secret(3) end
    assertEqual(select(2, NS.Items.OwnedCount(5512)), nil)
    NS.Compat.GetItemCount = function() return 4 end
    assertEqual(select(2, NS.Items.OwnedCount(5512)), 4)
    NS.Compat.GetItemCount = orig
    local Cooldowns = NS:GetModule("Cooldowns")
    local a = { spellID = "item:5512", ready = true, isActive = false, count = 3 }
    local b = { spellID = "item:5512", ready = true, isActive = false, count = 2 }
    with({ [P .. "showItemCount"] = true }, function()
        assertTrue(Cooldowns.StateChanged(a, b), "a moved count emits while a unit draws counts")
        assertFalse(Cooldowns.StateChanged(a, a), "an unchanged count does not")
    end)
    -- PBR-KC-6: with Show item count off no unit draws the count, so a moved one is no change.
    assertFalse(Cooldowns.StateChanged(a, b), "a moved count is no state change while off")
end)

-- ── SC-2: the charges badge's font ──────────────────────────────────────────

test("SC-2 charges font: the default is NumberFontNormal's size, on the skin's face as before", function()
    assertEqual(NS.CHARGES_FONT_SIZE, 13, "read from the template at load")
    assertEqual(NS.DEFAULT_PROFILE.units.target.icons.chargesSize, 13)
    assertEqual(Store.FindRow(P .. "chargesSize").default, 13, "row and AceDB default are one value")
    local btn = newIcon()
    local f = btn.chargesText.__font
    assertTrue(f ~= nil, "the badge's font is set")
    assertEqual(f.size, NS.SkinHudSize(13, true), "the template's size, scaled to the skin's HUD face")
end)

test("SC-2 charges font: a set size with the face companion off reaches the badge", function()
    -- red under: the size still read off NumberFontNormal at draw time
    with({ [P .. "chargesSize"] = 20, [P .. "chargesFontFromSkin"] = false }, function()
        local btn = newIcon()
        assertEqual(btn.chargesText.__font.size, 20)
    end)
end)

test("SC-2 charges font: /kcd set clamps the size to the composer's range", function()
    with({ [P .. "chargesSize"] = 13 }, function()
        runVerb("set " .. P .. "chargesSize 99")
        assertEqual(Store.Get(P .. "chargesSize"), Store.FindRow(P .. "chargesSize").max)
    end)
end)

-- ── The cast bar (SC-3, SC-9, SC-26) and the typed positions (SC-5) ────────

local CB = NS:GetModule("Castbar")
local B = "units.target.castbar."

--- A hostile Target casting Polymorph, 1.0 s into a 3.0 s cast, on the shared instance; returns
--- the Target bar with the cast started through the real Reevaluate.
local function castingBar()
    local p = NS.db.profile
    p.locked, p.visibility, p.enabled = true, "always", true
    mocks.UnitExists = function() return true end
    mocks.UnitIsDead = function() return false end
    mocks.UnitCanAttack = function() return true end
    mocks.UnitCastingInfo = function()
        return "Polymorph", "d", "tex", 1, 4, false, "cast-1", false, 118
    end
    mocks.UnitCastingDuration = function()
        return {
            GetTotalDuration     = function() return 3 end,
            GetElapsedDuration   = function() return 1 end,
            GetRemainingDuration = function() return 2 end,
        }
    end
    local bar = CB:GetInstance("target")
    CB:Reevaluate(bar)
    assertTrue(bar.current ~= nil, "fixture: the cast started")
    return bar
end

local function clearCast()
    mocks.UnitCastingInfo = function() return nil end
    mocks.UnitChannelInfo = function() return nil end
end

test("SC-3 cast time format: the default reads remaining / total as before", function()
    local bar = castingBar()
    bar.onUpdateScript()
    assertEqual(bar.frame.timeText:GetText(), "2.0 / 3.0")
    clearCast(); CB:Stop(bar)
end)

test("SC-3 cast time format: Remaining reaches the per-frame text through the cast's cache", function()
    -- red under: the "%.1f / %.1f" literal kept in onUpdate
    with({ [B .. "timeFormat"] = "remaining" }, function()
        local bar = castingBar()
        bar.onUpdateScript()
        assertEqual(bar.frame.timeText:GetText(), "2.0")
        -- OnUpdate reads the cast record, not the profile: a raw profile write does not reach it...
        NS.db.profile.units.target.castbar.timeFormat = "remaining_total"
        bar.onUpdateScript()
        assertEqual(bar.frame.timeText:GetText(), "2.0", "the hot path reads no profile table")
        -- ...and a write through the seam (the row, /kcd set) refreshes the cache mid-cast.
        Store.Set(B .. "timeFormat", "remaining_total")
        CB:OnConfigChanged(nil, { section = "castbar" })
        bar.onUpdateScript()
        assertEqual(bar.frame.timeText:GetText(), "2.0 / 3.0")
        clearCast(); CB:Stop(bar)
    end)
end)

test("SC-3 cast time format: /kcd set refuses a value outside the two entries", function()
    runVerb("set " .. B .. "timeFormat elapsed")
    assertEqual(Store.Get(B .. "timeFormat"), "remaining_total")
end)

--- A C_Timer.NewTimer stand-in that records each hold it arms on `armed` and hands back a handle
--- whose Cancel marks that record (KICKCD-F-01).
local function newTimerInto(armed)
    return function(d, fn)
        local t = { d = d, fn = fn }
        t.Cancel = function() t.canceled = true end
        armed[#armed + 1] = t
        return t
    end
end

test("SC-9 hold: the default hides the bar the moment the cast ends, as before", function()
    local bar = castingBar()
    clearCast()
    CB:OnCastStop("UNIT_SPELLCAST_STOP", "target")
    assertEqual(bar.current, nil)
    assertEqual(bar.holdTimer, nil, "no hold at 0")
end)

test("SC-9 hold: a set hold keeps the bar for that long, then hides it; a new cast cancels it", function()
    -- red under: OnCastStop calling Stop directly
    local orig, armed = mocks.C_Timer.NewTimer, {}
    mocks.C_Timer.NewTimer = newTimerInto(armed)
    local ok, err = pcall(function()
        with({ [B .. "holdAfterEnd"] = 1.5 }, function()
            local bar = castingBar()
            clearCast()
            local stops, realStop = 0, CB.Stop
            CB.Stop = function(self, i) stops = stops + 1; return realStop(self, i) end
            CB:OnCastStop("UNIT_SPELLCAST_INTERRUPTED", "target")
            assertEqual(stops, 0, "the bar holds rather than stopping")
            assertEqual(#armed, 1); assertEqual(armed[1].d, 1.5)
            assertTrue(bar.holdTimer ~= nil)
            armed[1].fn()
            assertEqual(stops, 1, "the hold's end stops the bar")
            assertEqual(bar.holdTimer, nil, "a hold that ended leaves no handle")
            -- A cast starting inside a hold cancels the hold's timer.
            castingBar(); clearCast()
            CB:OnCastStop("UNIT_SPELLCAST_STOP", "target")
            castingBar()
            assertTrue(armed[2].canceled, "the new cast canceled the hold")
            assertEqual(bar.holdTimer, nil)
            assertTrue(bar.current ~= nil, "the new cast is on the bar")
            CB.Stop = realStop
            clearCast(); CB:Stop(bar)
        end)
    end)
    mocks.C_Timer.NewTimer = orig
    if not ok then error(err, 0) end
end)

test("SC-9 hold: /kcd set clamps to 0..3", function()
    with({ [B .. "holdAfterEnd"] = 0 }, function()
        runVerb("set " .. B .. "holdAfterEnd 9")
        assertEqual(Store.Get(B .. "holdAfterEnd"), 3)
        assertEqual(CB.HoldSeconds({ holdAfterEnd = 7 }), 3, "a hand edit holds at most 3 s")
    end)
end)

-- PBR-KC-1: the client ends an interrupted or failed cast with a PAIR of end events
-- (INTERRUPTED or FAILED, and STOP, in either order). The second must not cancel the hold the
-- first armed, or the cases the hold exists for are never held.
for _, pair in ipairs({
    { "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_STOP" },
    { "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED" },
    { "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_STOP" },
}) do
    test("SC-9 hold: " .. pair[1] .. " then " .. pair[2] .. " keeps the one hold", function()
        -- red under: EndCast reaching Stop for the pair's second event (inst.current already nil)
        local orig, armed = mocks.C_Timer.NewTimer, {}
        mocks.C_Timer.NewTimer = newTimerInto(armed)
        local realStop = CB.Stop
        local ok, err = pcall(function()
            with({ [B .. "holdAfterEnd"] = 1.5 }, function()
                local bar = castingBar()
                clearCast()
                local stops = 0
                CB.Stop = function(self, i) stops = stops + 1; return realStop(self, i) end
                CB:OnCastStop(pair[1], "target")
                CB:OnCastStop(pair[2], "target")
                assertEqual(stops, 0, "the second end event leaves the held bar alone")
                assertEqual(#armed, 1, "one timer armed")
                assertTrue(bar.holdTimer ~= nil, "the hold is still live")
                armed[1].fn()
                assertEqual(stops, 1, "the hold's own end stops the bar")
                CB.Stop = realStop
                CB:Stop(bar)
            end)
        end)
        CB.Stop = realStop
        mocks.C_Timer.NewTimer = orig
        if not ok then error(err, 0) end
    end)
end

test("SC-26 scale and opacity: the defaults leave the bar at scale 1 and alpha 1 as before", function()
    local bar = castingBar()
    assertEqual(bar.frame:GetScale(), 1)
    assertEqual(bar.frame.kcdAlpha, 1)
    assertEqual(bar.frame.__alpha, 1)
    clearCast(); CB:Stop(bar)
end)

test("SC-26 scale and opacity: a set scale reaches SetScale and a set opacity the resting alpha", function()
    -- red under: no SetScale or kcdAlpha in Castbar:Reskin
    with({ [B .. "scale"] = 1.5, [B .. "alpha"] = 0.5 }, function()
        CB:OnConfigChanged(nil, { section = "castbar" })
        local bar = castingBar()
        assertEqual(bar.frame:GetScale(), 1.5)
        assertEqual(bar.frame.kcdAlpha, 0.5)
        assertEqual(bar.frame.__alpha, 0.5, "the mask writes the bar's opacity, not 1")
        clearCast(); CB:Stop(bar)
    end)
    CB:OnConfigChanged(nil, { section = "castbar" })
end)

test("SC-26 scale and opacity: /kcd set clamps to the rows' ranges", function()
    with({ [B .. "scale"] = 1, [B .. "alpha"] = 1 }, function()
        runVerb("set " .. B .. "scale 5")
        assertEqual(Store.Get(B .. "scale"), 2)
        runVerb("set " .. B .. "alpha 3")
        assertEqual(Store.Get(B .. "alpha"), 1)
    end)
end)

test("SC-5 position: the rows read the stored anchors, defaults 0, 120 / 260 as shipped", function()
    assertEqual(Store.FindRow("units.target.anchors.icons.y").default, 120)
    assertEqual(Store.FindRow("units.focus.anchors.icons.y").default, 260)
    assertEqual(Store.FindRow("units.target.anchors.castbar.x").default, 0)
    assertEqual(Store.Get("units.target.anchors.icons.y"), NS.db.profile.units.target.anchors.icons.y)
    assertTrue(Store.FindRow("units.focus.anchors.icons.x").alwaysPerUnit, "per unit while linked")
end)

test("SC-5 position: a typed X reaches the grid's SetPoint and a drag writes the key the row reads", function()
    -- red under: no row at units.<u>.anchors.icons.x, or a row on a section IconGrid does not re-anchor on
    local ok, err = pcall(function()
        NS.Settings.Helpers.SetAndRefresh("units.target.anchors.icons.x", 200)
        local grid = IconGrid:GetInstance("target").grid
        local _, _, _, x = grid:GetPoint(1)
        assertEqual(x, 200)
        grid:ClearAllPoints()
        grid:SetPoint("CENTER", mocks.UIParent, "CENTER", -50, 40)
        IconGrid._OnDragStop(IconGrid:GetInstance("target"), grid)
        assertEqual(Store.Get("units.target.anchors.icons.x"), -50)
        assertEqual(Store.Get("units.target.anchors.icons.y"), 40)
    end)
    NS.Settings.Helpers.ResetIconPosition()
    if not ok then error(err, 0) end
end)

test("SC-5 position: the free cast bar's rows show only while Anchor mode is Free", function()
    local row = Store.FindRow("units.target.anchors.castbar.x")
    assertEqual(row.shownWhen.path, "units.target.castbar.anchorMode")
    assertEqual(row.shownWhen.equals, "FREE")
    runVerb("set units.target.anchors.castbar.x 99999")
    assertEqual(Store.Get("units.target.anchors.castbar.x"), 2000)
    Store.Set("units.target.anchors.castbar.x", 0)
end)

-- ── Through the settings rework of the same day: SC-8 and SC-6 ─────────────

test("SC-8 unit visibility: the default follows General visibility for both units, as before", function()
    assertEqual(Store.Get("units.target.visibility"), "general")
    assertEqual(Store.Get("units.focus.visibility"), "general")
    for _, mode in ipairs({ "always", "in_combat", "target_casting_interruptible" }) do
        with({ visibility = mode }, function()
            assertEqual(NS.Units.VisibilityMode("target"), mode)
            assertEqual(NS.Units.VisibilityMode("focus"), mode)
        end)
    end
end)

test("SC-8 unit visibility: a unit's own mode reaches its grid's gate, its cast bar and the mask, alone", function()
    -- red under: IconGrid_Visibility, Castbar or Fade.Masked still reading profile.visibility
    with({ visibility = "target_casting_interruptible", ["units.focus.visibility"] = "always",
           ["units.focus.link"] = false, locked = true }, function()
        assertEqual(NS.Units.VisibilityMode("focus"), "always")
        assertEqual(NS.Units.VisibilityMode("target"), "target_casting_interruptible")
        assertTrue(NS.Fade.Masked("target"), "Target keeps the secret mask")
        assertFalse(NS.Fade.Masked("focus"), "Focus, always shown, is not masked")
        mocks.UnitCanAttack = function() return false end
        clearCast()
        local fInst = CB:GetInstance("focus")
        local tInst = CB:GetInstance("target")
        assertTrue(CB.IsVisible(fInst), "Focus's cast bar shows under its own Always")
        assertFalse(CB.IsVisible(tInst), "Target's stays gated on a hostile cast")
        local fGrid = IconGrid:GetInstance("focus")
        IconGrid:RefreshVisibility(fGrid)
        assertTrue(fGrid.lastVisible, "Focus's grid shows under its own Always")
        local tGrid = IconGrid:GetInstance("target")
        IconGrid:RefreshVisibility(tGrid)
        assertFalse(tGrid.lastVisible, "Target's grid stays hidden with no hostile cast")
    end)
end)

test("SC-8 unit visibility (TS3-4): unlocked, placement outranks each unit's own mode; re-locked, the modes rule again", function()
    -- red under: a unit's own visibility mode read before the unlocked check (IconGrid_Visibility,
    -- Castbar's isVisible), so an unlocked grid or bar hides out of combat with no cast (preview-mode,
    -- *Placement outranks a visibility rule out of combat*; test and sim re-look 2026-12-26, TS-4)
    local wasCombat = NS.State.inCombat
    NS.State.inCombat = false
    local ok, err = pcall(with, { ["units.focus.link"] = false, ["units.focus.visibility"] = "in_combat",
           ["units.target.visibility"] = "target_casting_interruptible", locked = false }, function()
        mocks.UnitCanAttack = function() return false end
        clearCast()
        local fGrid, tGrid = IconGrid:GetInstance("focus"), IconGrid:GetInstance("target")
        local fInst, tInst = CB:GetInstance("focus"), CB:GetInstance("target")
        IconGrid:RefreshVisibility(fGrid); IconGrid:RefreshVisibility(tGrid)
        assertTrue(fGrid.lastVisible, "unlocked, Focus's grid hid under its own In combat")
        assertTrue(tGrid.lastVisible, "unlocked, Target's grid hid with no interruptible cast")
        assertTrue(CB.IsVisible(fInst), "unlocked, Focus's cast bar is not on its preview")
        assertTrue(CB.IsVisible(tInst), "unlocked, Target's cast bar is not on its preview")
        Store.Set("locked", true)
        IconGrid:RefreshVisibility(fGrid); IconGrid:RefreshVisibility(tGrid)
        assertFalse(fGrid.lastVisible, "re-locked, Focus's grid shows out of combat")
        assertFalse(tGrid.lastVisible, "re-locked, Target's grid shows with no cast")
        assertFalse(CB.IsVisible(fInst), "re-locked, Focus's cast bar shows out of combat")
        assertFalse(CB.IsVisible(tInst), "re-locked, Target's cast bar shows with no cast")
    end)
    NS.State.inCombat = wasCombat
    if not ok then error(err, 0) end
end)

test("SC-8 unit visibility: /kcd set refuses a mode that is not on the list", function()
    runVerb("set units.target.visibility never")
    assertEqual(Store.Get("units.target.visibility"), "general")
    assertTrue(Store.FindRow("units.focus.visibility").alwaysPerUnit, "per unit while linked")
end)

test("SC-6 frame strata: the default draws every HUD display in MEDIUM, as before", function()
    assertEqual(Store.Get("general.strata"), "MEDIUM")
    assertEqual(IconGrid:GetInstance("target").grid:GetFrameStrata(), "MEDIUM")
    local bar = castingBar(); clearCast(); CB:Stop(bar)
    assertEqual(bar.frame:GetFrameStrata(), "MEDIUM")
end)

test("SC-6 frame strata: a set strata reaches the grids and the cast bars, their band order kept", function()
    -- red under: LAYERS.STRATA.HUD still read straight at the SetFrameStrata calls
    local ok, err = pcall(function()
        NS.Settings.Helpers.SetAndRefresh("general.strata", "HIGH")
        local grid = IconGrid:GetInstance("target").grid
        local bar = CB:GetInstance("target").frame
        assertEqual(grid:GetFrameStrata(), "HIGH")
        assertEqual(bar:GetFrameStrata(), "HIGH")
        assertTrue(bar:GetFrameLevel() > grid:GetFrameLevel(), "the cast bar's band stays over the grid's")
    end)
    NS.Settings.Helpers.SetAndRefresh("general.strata", "MEDIUM")
    if not ok then error(err, 0) end
    assertEqual(IconGrid:GetInstance("target").grid:GetFrameStrata(), "MEDIUM", "and back")
end)

test("SC-6 frame strata: /kcd set refuses a strata outside BACKGROUND..HIGH, a hand edit reads MEDIUM", function()
    runVerb("set general.strata DIALOG")
    assertEqual(Store.Get("general.strata"), "MEDIUM")
    NS.db.profile.general.strata = "TOOLTIP"
    assertEqual(NS.Util.HudStrata(NS.Const.LAYERS.STRATA.HUD), "MEDIUM")
    NS.db.profile.general.strata = "MEDIUM"
end)

-- ── Review fixes to new rows' tooltips (PBR-KC-2, -3, -4; options-ui-§21, §32, §33) ──────────

local function descOf(path) return Store.FindRow(path).desc end

test("PBR-KC-2 Unit visibility's tooltip names General visibility and the General page > Master controls", function()
    assertEqual(descOf("units.target.visibility"),
        "When this unit's displays (its icon grid, cast bar and label) are shown. Same as General visibility "
        .. "follows General visibility on the General page > Master controls. Enable KickCD still wins. "
        .. "Default: Same as General visibility.")
end)

test("PBR-KC-3 Frame strata's tooltip reads what it changes, then the library's tiers, then the default", function()
    -- Reordered by the 2026-12-25 settings review (PF-3): the host's row-specific sentence, in the
    -- glossary's Strata pattern, now opens (frame-layering-§1 lets it precede the library's text).
    local H = NS.Settings.Helpers
    local tip = H.StrataTooltip and H.StrataTooltip(NS.Const.LAYERS.STRATA.CHOICES) or ""
    local want = "Which layer the icon grids, cast bars and labels draw in, all three together. "
        .. "A higher layer draws over a lower one. "
    if tip ~= "" then want = want .. tip .. " " end
    assertEqual(descOf("general.strata"), want .. "Default: Medium.")
end)

test("PBR-KC-3 Cast bar scale and the hold use the glossary pattern and the label's unit", function()
    -- Both rows carry the dependent row's 'Needs ...' tail after the default (options-ui-§32 item 5).
    local scale = "Scales this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0."
    assertEqual(descOf(B .. "scale"):sub(1, #scale), scale)
    assertTrue(descOf(B .. "holdAfterEnd"):find("is interrupted. A new cast replaces it at once, and a target or "
        .. "focus change still hides it at once. Watch it with /kcd sim start pull. Default: 0 seconds.", 1, true) ~= nil)
end)

test("PBR-KC-4 the charges anchor tooltip says the offsets are not mirrored", function()
    assertEqual(descOf(P .. "chargesAnchor"),
        "The point of the icon the charges badge is pinned to. The two offsets measure from it and are "
        .. "not mirrored, so the default -2, 2 is an inset only at Bottom right: at another point, set "
        .. "them to suit. Default: Bottom right. Needs Show charges.")
end)
