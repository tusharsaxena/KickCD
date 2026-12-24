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
    NS.Compat.GetItemCount = function() return T.secret(3) end
    assertEqual(NS.Items.Count(5512), nil)
    NS.Compat.GetItemCount = function() return 4 end
    assertEqual(NS.Items.Count(5512), 4)
    NS.Compat.GetItemCount = orig
    local Cooldowns = NS:GetModule("Cooldowns")
    local a = { spellID = "item:5512", ready = true, isActive = false, count = 3 }
    local b = { spellID = "item:5512", ready = true, isActive = false, count = 2 }
    assertTrue(Cooldowns.StateChanged(a, b), "a moved count emits")
    assertFalse(Cooldowns.StateChanged(a, a), "an unchanged count does not")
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
