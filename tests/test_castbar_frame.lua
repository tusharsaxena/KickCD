-- tests/test_castbar_frame.lua — the cast bar's frame behavior, end to end.
--
-- This suite is what the stateful frame mock bought. Every assertion here was
-- previously impossible: against a no-op stub, IsShown() is permanently
-- truthy, SetValue is a no-op, and SetText goes nowhere — so "the bar rendered
-- the cast" and "the bar did nothing" were the same observation.
--
-- Two contracts get pinned that only show up at frame level:
--   * casts fill 0 → total while channels drain total → 0, and
--   * the dual interruptible/uninterruptible widget stack is alpha-switched
--     off the SECRET notInterruptible flag through C_CurveUtil, never through
--     a Lua branch.
local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

--- A fully enabled instance per test: the cast bar keeps a lot of per-unit
--- state (current cast, cached grid layout, OnUpdate script) and sharing it
--- across cases would make them order-dependent.
local function enabled()
    local inst = T.load(true, true)
    return inst.NS, inst.mocks, inst.NS:GetModule("Castbar")
end

--- A CastingDuration stand-in. Its getters return PLAIN numbers, which is the
--- documented difference from the cooldown duration object.
local function duration(total, elapsed)
    return {
        GetTotalDuration     = function() return total end,
        GetElapsedDuration   = function() return elapsed end,
        GetRemainingDuration = function() return total - elapsed end,
    }
end

-- `field = nil` is invisible to pairs(), and "a record with NO duration
-- object" is exactly one of the cases below, so clearing needs a sentinel.
local NIL = {}

local function castRecord(over)
    local rec = {
        name = "Chaos Bolt", texture = "tex", spellID = 116858,
        notInterruptible = false, isChannel = false, duration = duration(3, 1),
    }
    for k, v in pairs(over or {}) do
        if v == NIL then rec[k] = nil else rec[k] = v end
    end
    return rec
end

--- Put the profile into a state where the bar is allowed to show.
local function makeVisible(NS)
    NS.db.profile.locked = true
    NS.db.profile.visibility = "always"
    NS.db.profile.enabled = true
end

-- ── EnsureFrame ─────────────────────────────────────────────────────────────

test("EnsureFrame builds the full widget stack once and reuses it", function()
    -- Rebuilding on every call would orphan the previous frame and leak a
    -- widget stack per config change.
    local NS, _, Castbar = enabled()
    local inst = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    assertTrue(frame ~= nil)
    assertTrue(rawequal(Castbar:EnsureFrame(inst), frame), "the frame must be reused")
    assertTrue(rawequal(inst.frame, frame))
    assertTrue(NS ~= nil)
end)

test("EnsureFrame creates BOTH state bars and both backgrounds", function()
    -- The dual stack is the mechanism that lets a secret flag pick a look
    -- without a Lua branch; a single bar cannot express it.
    local _, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    assertTrue(frame.bar.interruptible ~= nil)
    assertTrue(frame.bar.uninterruptible ~= nil)
    assertTrue(frame.bgInterruptible ~= nil)
    assertTrue(frame.bgUninterruptible ~= nil)
    assertFalse(rawequal(frame.bar.interruptible, frame.bar.uninterruptible),
        "the two state bars must be distinct widgets")
end)

test("EnsureFrame parents the state bars inside the bar container", function()
    local _, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    assertTrue(rawequal(frame.bar.interruptible:GetParent(), frame.bar))
    assertTrue(rawequal(frame.bar.uninterruptible:GetParent(), frame.bar))
    assertTrue(rawequal(frame.bar:GetParent(), frame))
end)

test("EnsureFrame seeds both bars to an empty 0..1 range", function()
    -- An unseeded StatusBar renders a full bar, so a freshly built cast bar
    -- would flash 100% before the first cast. Built from a NON-enabled
    -- instance on purpose: the OnEnable cascade goes on to skin the bar and
    -- (while unlocked) park a mid-bar preview on it, which would hide the
    -- state of the raw build.
    local raw = T.load(true)
    local Castbar = raw.NS:GetModule("Castbar")
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local mn, mx = frame.bar.interruptible:GetMinMaxValues()
    assertEqual(mn, 0); assertEqual(mx, 1)
    assertEqual(frame.bar.interruptible:GetValue(), 0)
    assertEqual(frame.bar.uninterruptible:GetValue(), 0)
end)

test("target and focus get separate frames, not one shared bar", function()
    local _, _, Castbar = enabled()
    local t = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local f = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    assertFalse(rawequal(t, f))
end)

test("cast start installs ONE cached OnUpdate handler, per unit, not one per cast", function()
    -- M4-22. Start used to install `function() onUpdate(inst) end`, minting a
    -- closure per cast start; EnsureFrame now builds inst.onUpdateScript once
    -- and Start installs that. tests/perf.lua's castStart scenario measures the
    -- allocation (304.0 -> 208.0 bytes per start/stop pair), but that runner is
    -- deliberately outside the green gate, so the property itself is pinned
    -- here — identity, which is what "one closure per cast" actually means.
    --
    -- The per-UNIT half is the one worth having. The obvious way to kill the
    -- allocation is a single file-scope handler, and a single handler cannot
    -- carry the instance: focus would drive the target's bar, and every other
    -- case in this file would stay green because they drive one unit at a time.
    local NS, _, Castbar = enabled()
    makeVisible(NS)

    local t = Castbar:GetInstance("target")
    Castbar:Start(t, castRecord())
    local first = t.frame:GetScript("OnUpdate")
    assertTrue(first ~= nil, "cast start installed no OnUpdate handler")
    Castbar:Stop(t)
    assertTrue(t.frame:GetScript("OnUpdate") == nil, "Stop must tear the handler down")

    Castbar:Start(t, castRecord())
    assertTrue(rawequal(t.frame:GetScript("OnUpdate"), first),
        "the second cast start installed a DIFFERENT handler — Start is closing over the "
     .. "instance per cast again")
    assertTrue(rawequal(first, t.onUpdateScript),
        "the installed handler is not the one EnsureFrame cached")

    local f = Castbar:GetInstance("focus")
    Castbar:Start(f, castRecord())
    assertFalse(rawequal(f.frame:GetScript("OnUpdate"), first),
        "target and focus share one handler — the closure is not carrying its instance")
end)

test("GetCastbarFrame never creates an instance for an unknown unit", function()
    -- UnitLabel anchors to whatever exists; creating on read would leak an
    -- instance per query.
    local _, _, Castbar = enabled()
    assertTrue(Castbar:GetCastbarFrame("party3") == nil)
end)

-- ── Start / RenderCast ──────────────────────────────────────────────────────

test("Start renders the cast name into the bar's FontString", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertEqual(inst.frame.nameText:GetText(), "Chaos Bolt")
end)

test("Start applies the user's name truncation", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").nameTruncate = 5
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertEqual(inst.frame.nameText:GetText(), "Chaos…")
end)

test("Start blanks the name entirely when showName is off", function()
    -- Blanking rather than leaving the previous cast's name is the point:
    -- a stale name is worse than none.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").showName = false
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertEqual(inst.frame.nameText:GetText(), "")
end)

-- A spell the client has not cached (or an unknown id) reaches Start with no name (test and sim
-- re-look 2026-12-09, TS-8): the bar draws an empty name, never the last cast's, and raises nothing,
-- with truncation on as with it off.
-- red under: a truncateName that measures a nil name (utf8Prefix on nil), or a Start that leaves
-- the previous cast's name in place.
test("Start renders a record with no name without error and draws an empty name", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertEqual(inst.frame.nameText:GetText(), "Chaos Bolt")
    for _, cap in ipairs({ 0, 5 }) do
        NS.Units.Castbar("target").nameTruncate = cap
        Castbar:Start(inst, castRecord({ name = NIL }))
        assertEqual(inst.frame.nameText:GetText(), "", "nameTruncate " .. cap)
        assertTrue(inst.current ~= nil, "the nameless cast did not start (nameTruncate " .. cap .. ")")
    end
end)

test("Start pushes the cast's icon texture onto the icon widget", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").iconSize = 20
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ texture = "Interface\\Icons\\Chaos" }))
    assertEqual(inst.frame.icon:GetTexture(), "Interface\\Icons\\Chaos")
end)

test("a CAST fills the bar 0 -> total", function()
    -- Elapsed, not remaining: a cast bar that drains reads as a channel.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ isChannel = false, duration = duration(4, 1) }))
    local mn, mx = inst.frame.bar.interruptible:GetMinMaxValues()
    assertEqual(mn, 0); assertEqual(mx, 4)
    assertEqual(inst.frame.bar.interruptible:GetValue(), 1, "elapsed drives a cast")
end)

test("a CHANNEL drains the bar total -> 0", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ isChannel = true, duration = duration(4, 1) }))
    assertEqual(inst.frame.bar.interruptible:GetValue(), 3, "remaining drives a channel")
end)

test("both stacked bars carry identical values so the alpha switch is seamless", function()
    -- Only one is visible at a time, but the hidden one has to be in the same
    -- position or the bar jumps when interruptibility flips mid-cast.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ duration = duration(4, 2.5) }))
    assertEqual(inst.frame.bar.interruptible:GetValue(),
                inst.frame.bar.uninterruptible:GetValue())
    local imn, imx = inst.frame.bar.interruptible:GetMinMaxValues()
    local umn, umx = inst.frame.bar.uninterruptible:GetMinMaxValues()
    assertEqual(imn, umn); assertEqual(imx, umx)
end)

test("Start shows the frame and arms the per-frame OnUpdate", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertTrue(inst.frame:IsShown())
    assertTrue(inst.frame:GetScript("OnUpdate") ~= nil, "the animation must be running")
end)

test("Start refuses a record with no duration object rather than faking one", function()
    -- A pre-12.0 client (or a failed API call) yields no duration; inventing
    -- one would animate a bar against numbers nobody measured.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ duration = NIL }))
    assertTrue(inst.current == nil, "no cast may be tracked without a duration")
end)

test("the OnUpdate tick advances the bar as the cast progresses", function()
    -- The hot path. Driving it proves the animation reads the duration object
    -- live rather than the value seeded at cast start.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    local elapsed = 0
    local d = {
        GetTotalDuration     = function() return 4 end,
        GetElapsedDuration   = function() return elapsed end,
        GetRemainingDuration = function() return 4 - elapsed end,
    }
    Castbar:Start(inst, castRecord({ duration = d }))
    assertEqual(inst.frame.bar.interruptible:GetValue(), 0)
    elapsed = 2.5
    inst.frame:_run("OnUpdate")
    assertEqual(inst.frame.bar.interruptible:GetValue(), 2.5)
end)

test("the OnUpdate tick writes the remaining/total countdown when showTime is on", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").showTime = true
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ duration = duration(4, 1) }))
    inst.frame:_run("OnUpdate")
    assertEqual(inst.frame.timeText:GetText(), "3.0 / 4.0")
end)

test("the OnUpdate tick leaves the countdown alone when showTime is off", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").showTime = false
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    inst.frame.timeText:SetText("SENTINEL")
    inst.frame:_run("OnUpdate")
    assertEqual(inst.frame.timeText:GetText(), "SENTINEL")
end)

test("the OnUpdate script disarms itself once the cast record is gone", function()
    -- Otherwise the bar keeps ticking against a nil duration every frame for
    -- the rest of the session.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    inst.current = nil
    inst.frame:_run("OnUpdate")
    assertTrue(inst.frame:GetScript("OnUpdate") == nil)
end)

-- ── ApplyState: the secret-driven alpha switch ──────────────────────────────

test("an INTERRUPTIBLE cast shows the interruptible widgets and hides the others", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = false }))
    assertEqual(inst.frame.bar.interruptible:GetAlpha(), 1)
    assertEqual(inst.frame.bar.uninterruptible:GetAlpha(), 0)
    assertEqual(inst.frame.bgInterruptible:GetAlpha(), 1)
    assertEqual(inst.frame.bgUninterruptible:GetAlpha(), 0)
end)

test("an UNINTERRUPTIBLE cast flips the whole stack the other way", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = true }))
    assertEqual(inst.frame.bar.interruptible:GetAlpha(), 0)
    assertEqual(inst.frame.bar.uninterruptible:GetAlpha(), 1)
    assertEqual(inst.frame.bgInterruptible:GetAlpha(), 0)
    assertEqual(inst.frame.bgUninterruptible:GetAlpha(), 1)
end)

test("the alpha switch never branches on notInterruptible in Lua", function()
    -- The contract that keeps the cast bar working in combat. A flag that
    -- errors on every Lua operation must still drive the full render.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local secret = setmetatable({}, {
        __tostring = function() error("tostring() on a secret flag", 0) end,
        __eq       = function() error("compared a secret flag", 0) end,
        __concat   = function() error("concat on a secret flag", 0) end,
        __len      = function() error("# on a secret flag", 0) end,
    })
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = secret }))
    assertTrue(inst.frame:IsShown(), "a secret flag must not break the render")
end)

test("the no-cast state falls back to interruptible visuals", function()
    -- The preview the user drags: it has no cast, so there is no flag to
    -- switch on and the friendlier of the two looks is correct.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    inst.current = nil
    Castbar:ApplyState(inst)
    assertEqual(inst.frame.bar.interruptible:GetAlpha(), 1)
    assertEqual(inst.frame.bar.uninterruptible:GetAlpha(), 0)
    assertEqual(inst.frame.borderUninterruptible:GetAlpha(), 0)
end)

test("the uninterruptible warning border is on and the interruptible one off", function()
    -- Border show/hide is folded INTO the curve arguments rather than
    -- multiplied afterwards, because multiplying a secret result errors.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = true }))
    assertEqual(inst.frame.borderUninterruptible:GetAlpha(), 1)
    assertEqual(inst.frame.borderInterruptible:GetAlpha(), 0)
end)

test("the user's spell-name color reaches the label, in the keyed storage shape", function()
    -- KCD-R-01. Colors are STORED KEYED ({ r =, g =, b =, a = } — see the
    -- per-state block in core/Database.lua); ApplyState's local reader indexed
    -- [1]..[4]. Every channel read nil, fell back to 1, and the spell name
    -- rendered white for every user who ever set the option — silently, and
    -- only in game.
    --
    -- red under: restoring `c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1` in
    -- modules/Castbar.lua's rgba().
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local cb = NS.db.profile.units.target.castbar
    cb.interruptible.nameTextColor   = { r = 1, g = 0, b = 0, a = 1 }
    cb.uninterruptible.nameTextColor = { r = 0, g = 0, b = 1, a = 0.5 }
    cb.interruptible.nameTextColorFromSkin, cb.uninterruptible.nameTextColorFromSkin = false, false
    local inst = Castbar:GetInstance("target")

    -- Preview / no-cast path: the interruptible color, applied directly.
    Castbar:EnsureFrame(inst)
    inst.current = nil
    Castbar:ApplyState(inst)
    local r, g, b, a = inst.frame.nameText:GetTextColor()
    assertEqual(r, 1); assertEqual(g, 0); assertEqual(b, 0); assertEqual(a, 1)

    -- Live path: the same values routed through the curve evaluator.
    Castbar:Start(inst, castRecord({ notInterruptible = true }))
    r, g, b, a = inst.frame.nameText:GetTextColor()
    assertEqual(r, 0); assertEqual(g, 0); assertEqual(b, 1); assertEqual(a, 0.5)
end)

-- ── Stop ────────────────────────────────────────────────────────────────────

test("Stop clears the cast, empties both bars and disarms the animation", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    Castbar:Stop(inst)
    assertTrue(inst.current == nil)
    assertEqual(inst.frame.bar.interruptible:GetValue(), 0)
    assertEqual(inst.frame.bar.uninterruptible:GetValue(), 0)
    assertTrue(inst.frame:GetScript("OnUpdate") == nil)
end)

test("Stop HIDES the bar while locked", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertTrue(inst.frame:IsShown())
    Castbar:Stop(inst)
    assertFalse(inst.frame:IsShown())
end)

test("Stop leaves a PREVIEW on screen while unlocked, so it stays draggable", function()
    -- Hiding here would leave the user with nothing to grab the moment the
    -- target stopped casting.
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    NS.db.profile.locked = false
    Castbar:Stop(inst)
    assertTrue(inst.frame:IsShown(), "the unlocked bar must remain visible")
    assertEqual(inst.frame.bar.interruptible:GetValue(), 0.5, "the preview sits mid-bar")
end)

test("the preview resets the bar range so it doesn't inherit the last cast's total", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ duration = duration(30, 1) }))
    NS.db.profile.locked = false
    Castbar:Stop(inst)
    local mn, mx = inst.frame.bar.interruptible:GetMinMaxValues()
    assertEqual(mn, 0); assertEqual(mx, 1)
end)

test("Stop is safe before the frame has ever been built", function()
    local _, _, Castbar = enabled()
    Castbar:Stop(Castbar:GetInstance("focus"))
end)

-- ── Visibility gating ───────────────────────────────────────────────────────

test("a cast starting out of combat is suppressed in the in_combat mode", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.db.profile.visibility = "in_combat"
    NS.State.SetInCombat(false)
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    inst.frame:Hide()
    Castbar:Start(inst, castRecord())
    assertFalse(inst.frame:IsShown())
end)

test("the same cast shows once combat is flagged", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.db.profile.visibility = "in_combat"
    NS.State.SetInCombat(true)
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord())
    assertTrue(inst.frame:IsShown())
    NS.State.SetInCombat(false)
end)

test("disabling the cast bar for a unit keeps its frame hidden through a cast", function()
    local NS, _, Castbar = enabled()
    makeVisible(NS)
    NS.Units.Castbar("target").enabled = false
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    inst.frame:Hide()
    Castbar:Start(inst, castRecord())
    assertFalse(inst.frame:IsShown())
end)

test("the interruptible mode masks the bar's alpha from the SECRET flag", function()
    -- The two-step gate: shouldBeVisible lets any hostile cast through, then
    -- the mask hides the uninterruptible ones C-side.
    local NS, mocks, Castbar = enabled()
    makeVisible(NS)
    NS.db.profile.visibility = "target_casting_interruptible"
    mocks.UnitExists = function() return true end
    mocks.UnitCanAttack = function() return true end
    mocks.UnitCastingInfo = function()
        return "Chaos Bolt", nil, nil, nil, nil, nil, nil, true
    end
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = true }))
    assertEqual(inst.frame:GetAlpha(), 0,
        "an uninterruptible cast must be masked out")
    assertTrue(inst.frame.__alphaFromBoolean ~= nil,
        "the mask must go through SetAlphaFromBoolean, not a Lua branch")
end)

test("an interruptible cast in that mode stays fully visible", function()
    local NS, mocks, Castbar = enabled()
    makeVisible(NS)
    NS.db.profile.visibility = "target_casting_interruptible"
    mocks.UnitExists = function() return true end
    mocks.UnitCanAttack = function() return true end
    mocks.UnitCastingInfo = function()
        return "Chaos Bolt", nil, nil, nil, nil, nil, nil, false
    end
    local inst = Castbar:GetInstance("target")
    Castbar:Start(inst, castRecord({ notInterruptible = false }))
    assertEqual(inst.frame:GetAlpha(), 1)
end)

-- ── Anchoring ───────────────────────────────────────────────────────────────

test("ApplyAnchor in FREE mode restores the saved anchor against UIParent", function()
    local NS, mocks, Castbar = enabled()
    local c = NS.Units.Castbar("target")
    c.anchorMode = "FREE"
    NS.Units.SetAnchor("target", "castbar",
        { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 42, y = -17 })
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    Castbar:ApplyAnchor(inst)
    local point, relativeTo, relativePoint, x, y = inst.frame:GetPoint(1)
    assertEqual(point, "TOPLEFT")
    assertTrue(rawequal(relativeTo, mocks.UIParent))
    assertEqual(relativePoint, "TOPLEFT")
    assertEqual(x, 42); assertEqual(y, -17)
end)

test("re-anchoring never stacks a second point on the frame", function()
    -- ApplyAnchor runs on every config change and grid layout; leaking points
    -- would slowly drag the bar off position.
    local NS, _, Castbar = enabled()
    NS.Units.Castbar("target").anchorMode = "FREE"
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    Castbar:ApplyAnchor(inst)
    Castbar:ApplyAnchor(inst)
    Castbar:ApplyAnchor(inst)
    assertEqual(inst.frame:GetNumPoints(), 1)
end)

-- ── The drag strip (LibKa0s-Widgets-1.0) ────────────────────────────────────
--
-- The bar used to draw its own one-line "drag to move" hint; it now carries the
-- library's strip (libs/LibKa0s/WidgetsDragHandle.lua). These cases pin the four
-- things a swap like this gets wrong: that the hint is GONE rather than shipped
-- twice, that the label names the unit rather than the addon, that the strip
-- appears exactly where a drag would work, and that the two halves of the PRIMARY
-- rule agree -- a strip that survives a mode change must still refuse the drag
-- and persist nothing. The refusal is observed through the ANCHOR rather than
-- through StartMoving, because the mock's StartMoving is an inert no-op while
-- units.<unit>.anchors.castbar is real state the suite can read back.

test("EnsureFrame builds the library's drag strip in place of the hint text", function()
    local _, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    assertTrue(frame.dragHandle ~= nil, "the bar must carry LibKa0s-Widgets-1.0's strip")
    assertTrue(frame.dragHint == nil, "the hint FontString the strip replaces must be gone")
    assertTrue(frame.dragHandle.help ~= nil, "the strip carries the widget's help mark")
    assertEqual(frame.dragHandle.label:GetText(), "Target castbar",
        "the label names the unit -- two unlocked bars would otherwise read alike")
end)

test("hovering the strip attaches its tooltip centered above the strip, the mark's too", function()
    -- RE-PINNED (AD-92-KC, LibKa0s#92): this case pinned TP-KC-01's beside-the-strip hook
    -- (`tooltipPlace = NS.Util.PlaceTooltipBeside`). The standard's chrome rule puts the strip's
    -- tooltip attached and centered ABOVE it, the widget's own default (LibKa0s-Tooltip-1.0's
    -- PlaceAttached), so the hook is gone. red under: the hook, whose TOPLEFT sits on the strip's
    -- TOPRIGHT.
    local _, mocks, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local scr = dofile(T.root .. "/tests/_kit/mock_screen.lua")(mocks, { width = 1000, height = 800 })
    local strip, tip, owners = frame.dragHandle, mocks.GameTooltip, {}
    for k, v in pairs({ GetLeft = 300, GetBottom = 500, GetRight = 500, GetTop = 520,
                        GetEffectiveScale = 1 }) do
        rawset(strip, k, function() return v end)
    end
    rawset(tip, "GetWidth", function() return 200 end)
    rawset(tip, "GetHeight", function() return 60 end)
    rawset(tip, "GetEffectiveScale", function() return 1 end)
    tip.SetOwner = function(_, owner, anchor) owners[#owners + 1] = { owner, anchor } end
    strip:_run("OnEnter")
    assertEqual(#owners, 1, "owned once")
    assertTrue(rawequal(owners[1][1], mocks.UIParent), "owned by UIParent, as the widget does")
    assertEqual(owners[1][2], "ANCHOR_NONE")
    local point, rel, relPoint, x, y = tip:GetPoint(1)
    assertEqual(point, "BOTTOM")
    assertTrue(rawequal(rel, mocks.UIParent), "an absolute point, not one beside the strip")
    assertEqual(relPoint, "BOTTOMLEFT")
    assertEqual(x, 400, "centered on the strip")
    assertEqual(y, 522, "2 px above the strip's top")
    -- The ? mark shows the same tooltip in the same place: placed by the strip, not the mark.
    tip:ClearAllPoints()
    strip.help:_run("OnEnter")
    local _, _, _, xMark, yMark = tip:GetPoint(1)
    assertEqual(xMark, 400, "the mark's tooltip is centered on the strip too")
    assertEqual(yMark, 522)
    scr.restore()
end)

-- The settings mark (AD-86-KC, LibKa0s#86: DragHandle minor 14, opt-in).
test("the cast bar's strip carries the settings mark beside its help mark", function()
    -- red under: a spec without `settings`, which builds no mark (handle.settings nil).
    local _, mocks, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local strip = frame.dragHandle
    assertTrue(strip.settings ~= nil, "the strip must carry the drag-handle settings mark")
    assertTrue(strip.help ~= nil, "the help mark stays")
    -- AF-STRIP-KC (the owner's ruling: all three marks on every strip, reversing X-03): the X sits
    -- in the corner and the gear left of it, so the strip reads [?][settings][close].
    local DH = mocks.LibStub("LibKa0s-Widgets-1.0", true).DRAG_HANDLE
    assertTrue(strip.close ~= nil, "the cast bar strip carries the X")
    local cp, crel, crp, cx = strip.close:GetPoint(1)
    assertEqual(cp, "RIGHT"); assertTrue(rawequal(crel, strip), "the X sits in the strip's corner")
    assertEqual(crp, "RIGHT"); assertEqual(cx, -DH.HELP_INSET)
    local sp, srel, srp, sx = strip.settings:GetPoint(1)
    assertEqual(sp, "RIGHT"); assertTrue(rawequal(srel, strip.close), "the gear sits left of the X")
    assertEqual(srp, "LEFT"); assertEqual(sx, -DH.CLOSE_GAP)
    -- RE-PINNED (AF-RV-KC, LibKa0s v1.107.0, DragHandle minor 15): left to right the strip reads
    -- "?", then settings (the window header's order): the help mark's RIGHT edge hangs off the
    -- gear's LEFT, one CLOSE_GAP clear. Through minor 14 the gear sat left of the "?".
    local point, rel, relPoint, x = strip.help:GetPoint(1)
    assertEqual(point, "RIGHT")
    assertTrue(rawequal(rel, strip.settings), "the ? is anchored to the gear, so it sits left of it")
    assertEqual(relPoint, "LEFT")
    assertEqual(x, -mocks.LibStub("LibKa0s-Widgets-1.0", true).DRAG_HANDLE.CLOSE_GAP,
        "one CLOSE_GAP between the ? and the gear")
end)

test("the cast bar strip's settings mark says what its click does", function()
    -- AD-86-KC review: red under a spec without `settingsTooltip`, where the gear fell back to the
    -- strip's own tooltip ("KickCD castbar" and "Drag to move. Right-click for settings.").
    local _, mocks, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local tip, titles = mocks.GameTooltip, {}
    tip.SetText = function(_, s) titles[#titles + 1] = s end
    frame.dragHandle.settings:_run("OnEnter")
    assertEqual(titles[#titles], "Open settings", "the gear's tooltip names its click, as the library windows' gears do")
    frame.dragHandle:_run("OnEnter")
    assertEqual(titles[#titles], "KickCD castbar", "the strip keeps its own tooltip")
end)

test("a left click on the cast bar strip's settings mark opens this addon's settings", function()
    local NS, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    -- RE-PINNED (AF-STRIP-KC): the left click opens this unit's Cast bar entry
    -- (NS:OpenUnitSettings). SRC-KC-02: the right-click is the gear's too (next case).
    local opened, entry = 0, 0
    NS.OpenSettings = function() opened = opened + 1 end
    NS.OpenUnitSettings = function() entry = entry + 1 end
    frame.dragHandle.settings:_run("OnClick", "LeftButton")
    assertEqual(entry, 1, "the mark opens the bar's own entry")
    assertEqual(opened, 0)
end)

test("a right-click anywhere on the cast bar strip opens what its gear opens", function()
    -- SRC-KC-02 (standalone-windows, *A right-click opens what the gear opens*, standard v2.118.0):
    -- red under the spec's old `onRightClick = NS:OpenSettings()`, which opened the parent page
    -- while the gear opened this unit's Cast bar entry. With no onRightClick, DragHandle minor 17
    -- answers a right-click on the band and on every mark with the gear's own action.
    local NS, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    local h = frame.dragHandle
    local opened, seen = 0, {}
    NS.OpenSettings = function() opened = opened + 1 end
    NS.OpenUnitSettings = function(_, unit, entry) seen[#seen + 1] = unit .. "/" .. entry end
    h:_run("OnClick", "RightButton")
    h.help:_run("OnClick", "RightButton")
    h.settings:_run("OnClick", "RightButton")
    h.close:_run("OnClick", "RightButton")
    assertEqual(#seen, 4, "the band, the ?, the gear and the X each answer the right-click")
    for i = 1, 4 do assertEqual(seen[i], "focus/castbar", "right-click " .. i .. " opens the gear's entry") end
    assertEqual(opened, 0, "no right-click opens the parent page")
end)

-- ── The X and the gear's page (AF-STRIP-KC, LibKa0s v1.107.0: DragHandle minor 15) ─────────

test("the cast bar strip's gear opens the Units page on THIS unit's Cast bar entry", function()
    -- red under: the gear opening NS:OpenSettings, the addon's parent page.
    local NS, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    local seen
    NS.OpenUnitSettings = function(_, unit, entry) seen = { unit, entry } end
    frame.dragHandle.settings:_run("OnClick", "LeftButton")
    assertTrue(seen ~= nil, "the gear goes through NS:OpenUnitSettings")
    assertEqual(seen[1], "focus"); assertEqual(seen[2], "castbar")
end)

test("the cast bar strip's X turns this unit's cast bar off and keeps its settings", function()
    -- red under: no onClose (no X).
    local NS, _, Castbar = enabled()
    local inst = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    local cb = NS.db.profile.units.target.castbar
    cb.width = 333
    frame.dragHandle.close:_run("OnClick", "LeftButton")
    assertEqual(cb.enabled, false, "the X writes the unit's Enable cast bar")
    assertEqual(cb.width, 333, "its settings are kept")
    assertTrue(NS.db.profile.units.target.enabled ~= false, "the unit itself stays on (its grid stays)")
    assertFalse(frame:IsShown(), "the bar is hidden")
    NS.Settings.Store.Set("units.target.castbar.enabled", true)
    assertEqual(cb.enabled, true, "the switch the X wrote is the one the page and /kcd set write back")
end)

test("a linked Focus's cast bar X writes Target's switch, the one that governs it", function()
    -- A linked Focus reads Target's cast bar settings (core/Units.lua's sourceUnit), so its own
    -- castbar.enabled is never read: writing it would close nothing.
    local NS, _, Castbar = enabled()
    assertTrue(NS.Units.IsLinked("focus"), "Focus is linked by default")
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    frame.dragHandle.close:_run("OnClick", "LeftButton")
    assertEqual(NS.db.profile.units.target.castbar.enabled, false)
end)

test("the Target cast bar X hides a linked Focus's bar too, and only Target's when unlinked", function()
    -- A linked Focus reads Units.Castbar through Target, so Target's switch governs both bars.
    local NS, _, Castbar = enabled()
    assertTrue(NS.Units.IsLinked("focus"), "Focus is linked by default")
    local frameT = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    frameT.dragHandle.close:_run("OnClick", "LeftButton")
    assertEqual(NS.Units.Castbar("focus").enabled, false, "the linked Focus bar's governing switch is off")
    NS.Settings.Store.Set("units.target.castbar.enabled", true)
    NS.db.profile.units.focus.link = false
    frameT.dragHandle.close:_run("OnClick", "LeftButton")
    assertEqual(NS.db.profile.units.target.castbar.enabled, false)
    assertTrue(NS.Units.Castbar("focus").enabled ~= false, "an unlinked Focus keeps its bar")
end)

test("the cast bar strip's X says what it hides and how to bring it back", function()
    -- red under: no closeTooltip, where the X fell back to the strip's own tooltip.
    local NS, mocks, Castbar = enabled()
    local frameT = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local frameF = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    local tip, title, lines = mocks.GameTooltip, nil, {}
    tip.SetText = function(_, s) title = s; lines = {} end
    tip.AddLine = function(_, s) lines[#lines + 1] = s end
    frameT.dragHandle.close:_run("OnEnter")
    assertEqual(title, NS.L["Hide this display"])
    local all = table.concat(lines, "\n")
    assertTrue(all:find(NS.L["Enable cast bar"], 1, true) ~= nil, "it names the switch: " .. all)
    assertTrue(all:find("/kcd set units.target.castbar.enabled true", 1, true) ~= nil, "and the verb: " .. all)
    assertTrue(all:find(NS.L["Focus follows Target's cast bar, so this hides both cast bars."], 1, true) == nil)
    -- Focus is linked by default and reads Target's cast bar settings, so the Target X hides
    -- the Focus bar too, and says so (AF-STRIP-KC review). red under: the Target strip's
    -- tooltip carrying only "Turns off this unit's cast bar".
    assertTrue(NS.Units.IsLinked("focus"), "Focus is linked by default")
    assertTrue(all:find(NS.L["Focus follows this cast bar, so this hides Focus's cast bar too."], 1, true) ~= nil,
        "a linked Focus: the Target X says it reaches Focus's bar: " .. all)
    NS.db.profile.units.focus.link = false
    frameT.dragHandle.close:_run("OnEnter")
    all = table.concat(lines, "\n")
    assertTrue(all:find(NS.L["Focus follows this cast bar, so this hides Focus's cast bar too."], 1, true) == nil,
        "an unlinked Focus: the Target X hides only Target's bar: " .. all)
    NS.db.profile.units.focus.link = true
    frameF.dragHandle.close:_run("OnEnter")
    all = table.concat(lines, "\n")
    assertTrue(all:find(NS.L["Focus follows Target's cast bar, so this hides both cast bars."], 1, true) ~= nil,
        "a linked Focus says the X reaches Target's bar too: " .. all)
    assertTrue(all:find("/kcd set units.target.castbar.enabled true", 1, true) ~= nil, "Target's path: " .. all)
end)

test("the focus bar's strip is labeled for ITS unit", function()
    local _, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    assertEqual(frame.dragHandle.label:GetText(), "Focus castbar")
end)

-- ── where the cast bar's strip hangs, and how wide it is (PS-KC, LibKa0s#120) ──────────────
--
-- RE-PINNED by PS-KC. Written first as characterization of the hand placement: the strip anchored
-- BOTTOM on the bar's TOP (or on the label's text parked there) one GAP clear, set once at build,
-- and sized to its label alone (ApplyWidth(0)). The place spec now places it on the bar's BLOCK
-- (NS.Util.FitHandleBlock: the bar's width, from the label above it to the label below it) and
-- sizes it to max(the bar's width, its natural width).

local function armScreen(mocks, block, top, bottom, width)
    local scr = dofile(T.root .. "/tests/_kit/mock_screen.lua")(mocks, { width = 1000, height = 800 })
    for k, v in pairs({ GetTop = top, GetBottom = bottom, GetWidth = width, GetEffectiveScale = 1 }) do
        rawset(block, k, function() return v end)
    end
    return scr
end

local function freeBar(NS, Castbar, unit)
    local inst = Castbar:GetInstance(unit or "target")
    NS.db.profile.locked = false
    NS.Units.Castbar(unit or "target").anchorMode = "FREE"
    Castbar:ApplyLock(inst)
    return inst, inst.frame
end

test("the cast bar's strip hangs BOTTOM on the bar's block TOP, one GAP clear", function()
    local NS, mocks, Castbar = enabled()
    local _, frame = freeBar(NS, Castbar)
    local h = frame.dragHandle
    assertTrue(rawequal(h:Extent(), frame.handleBlock), "the place spec measures the bar's block")
    assertTrue(rawequal(frame.handleBlock:GetParent(), frame), "the block is the bar's child")
    local scr = armScreen(mocks, frame.handleBlock, 300, 280, 200)
    assertEqual(h:Place(), "TOP", "a bar does not grow: the strip is on top")
    local GAP = mocks.LibStub("LibKa0s-Widgets-1.0", true).DRAG_HANDLE.GAP
    local point, rel, relPoint, x, y = h:GetPoint(1)
    assertEqual(point, "BOTTOM")
    assertTrue(rawequal(rel, frame.handleBlock), "anchored on the bar's block")
    assertEqual(relPoint, "TOP")
    assertEqual(x, 0)
    assertEqual(y, GAP)
    scr.restore()
end)

test("near the screen's top the cast bar's strip flips under its bar", function()
    local NS, mocks, Castbar = enabled()
    local _, frame = freeBar(NS, Castbar)
    local scr = armScreen(mocks, frame.handleBlock, 795, 775, 200)
    assertEqual(frame.dragHandle:Place(), "BOTTOM")
    assertTrue(frame.dragHandle:IsFlipped())
    scr.restore()
end)

test("with the label parked on the bar's top, the bar's block reaches the label", function()
    local NS, _, Castbar = enabled()
    NS.db.profile.units.target.label.style.attach = "castbar"
    local lbl = NS:GetModule("UnitLabel")
    local inst = Castbar:GetInstance("target")
    inst.frame = nil
    local frame = Castbar:EnsureFrame(inst)
    assertTrue(rawequal(frame.handleBlock.__top, lbl:FrameAbove("target", "castbar")),
        "the label's text is what the strip clears")
    assertTrue(rawequal(frame.handleBlock.__bottom, frame))
    NS.db.profile.units.target.label.style.relPoint = "BOTTOM"
    NS:SendMessage(NS.MSG.CONFIG_CHANGED, { section = "label" })
    assertTrue(rawequal(frame.handleBlock.__top, frame), "a label edit re-fits the block")
    assertTrue(rawequal(frame.handleBlock.__bottom, lbl:FrameBelow("target", "castbar")),
        "a label under the bar bounds the bottom, where a flipped strip goes")
end)

test("the cast bar's strip spans its bar, or its natural width over a thin one", function()
    local NS, mocks, Castbar = enabled()
    mocks.LibStub("LibKa0s-Widgets-1.0", true).__DragHandleMeasurer = function()
        return { SetText = function() end, GetStringWidth = function() return 80 end }
    end
    local _, frame = freeBar(NS, Castbar)
    local h = frame.dragHandle
    local scr = armScreen(mocks, frame.handleBlock, 300, 280, 300)
    h:Place()
    assertEqual(h:GetWidth(), 300, "a horizontal bar: the strip spans it")
    rawset(frame.handleBlock, "GetWidth", function() return 20 end)
    h:Place()
    assertEqual(h:GetWidth(), h:Measure(), "a vertical bar's thickness never truncates the label")
    scr.restore()
end)

test("a drop, a re-anchor, a re-skin and a label edit each place the cast bar's strip", function()
    local NS, _, Castbar = enabled()
    local inst, frame = freeBar(NS, Castbar)
    local h, n = frame.dragHandle, 0
    local real = h.Place
    h.Place = function(self, ...) n = n + 1; return real(self, ...) end
    h:_run("OnDragStart"); h:_run("OnDragStop")
    assertTrue(n >= 1, "a drop places it"); n = 0
    Castbar:ApplyAnchor(inst)
    assertEqual(n, 1, "a restored position places it"); n = 0
    Castbar:Reskin(inst)
    assertEqual(n, 1, "a re-skin places it"); n = 0
    NS:SendMessage(NS.MSG.CONFIG_CHANGED, { section = "label" })
    assertTrue(n >= 1, "a label edit places it"); n = 0
    NS.db.profile.locked = true
    Castbar:ApplyLock(inst)
    n = 0
    Castbar:ApplyAnchor(inst); Castbar:Reskin(inst)
    assertEqual(n, 0, "a hidden strip places itself on its next show")
end)

test("ApplyLock shows the strip exactly where a drag would move the bar", function()
    local NS, _, Castbar = enabled()
    local inst  = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    local c     = NS.Units.Castbar("target")

    NS.db.profile.locked = false
    c.anchorMode = "FREE"
    Castbar:ApplyLock(inst)
    assertTrue(frame.dragHandle:IsShown(), "unlocked + FREE: the bar is draggable")

    c.anchorMode = "PRIMARY"
    Castbar:ApplyLock(inst)
    assertFalse(frame.dragHandle:IsShown(),
        "PRIMARY pins the bar to the grid, so a strip would advertise nothing")

    c.anchorMode = "FREE"
    NS.db.profile.locked = true
    Castbar:ApplyLock(inst)
    assertFalse(frame.dragHandle:IsShown(), "locked: no strip on any bar")
end)

test("a drag finished on the strip persists the bar's new position", function()
    local NS, mocks, Castbar = enabled()
    local inst  = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    NS.db.profile.locked = false
    NS.Units.Castbar("target").anchorMode = "FREE"
    -- Stand in for the move itself: StartMoving is inert in the mock, so the
    -- point the drag "ended" at is set directly and the strip's OnDragStop is
    -- what has to read it back out through Util.SaveAnchor.
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", mocks.UIParent, "TOPLEFT", 11, -22)
    frame.dragHandle:_run("OnDragStart")
    frame.dragHandle:_run("OnDragStop")
    local saved = NS.Units.Anchor("target", "castbar")
    assertEqual(saved.point, "TOPLEFT")
    assertEqual(saved.x, 11)
    assertEqual(saved.y, -22)
end)

test("the strip refuses a drag in PRIMARY mode and persists nothing", function()
    -- The strip is hidden in PRIMARY, but ApplyLock does not run on every path
    -- that can flip anchorMode, so a shown strip can outlive its mode. The
    -- widget's canDrag gate is what makes that survivor harmless.
    local NS, mocks, Castbar = enabled()
    local inst  = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    NS.db.profile.locked = false
    NS.Units.Castbar("target").anchorMode = "PRIMARY"
    local before = NS.Units.Anchor("target", "castbar")
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", mocks.UIParent, "TOPLEFT", 99, -99)
    frame.dragHandle:_run("OnDragStart")
    frame.dragHandle:_run("OnDragStop")
    assertTrue(rawequal(NS.Units.Anchor("target", "castbar"), before),
        "a refused drag must not write an anchor at all")
end)

-- ── OnGridLayout: the payload cache ────────────────────────────────────────

--- The relativeTo of the bar's most recent anchor point.
local function anchoredTo(frame)
    local _, rel = frame:GetPoint(frame:GetNumPoints())
    return rel
end

test("an empty grid announcement drops the cached primary icon and anchors to the grid frame", function()
    -- red under: Castbar_Events.lua guarding primaryIcon ~= nil
    -- IconGrid announces primaryIcon = nil once every watched spell is gone
    -- and releases the old button to its pool (ClearAllPoints + Hide). A
    -- cache that kept it would pin the bar to an orphan in PRIMARY mode.
    local NS, mocks, Castbar = enabled()
    local inst  = Castbar:GetInstance("target")
    local frame = Castbar:EnsureFrame(inst)
    NS.Units.Castbar("target").anchorMode = "PRIMARY"
    local grid, btnA = mocks.CreateFrame("Frame"), mocks.CreateFrame("Button")

    Castbar:OnGridLayout("Ka0s_KickCD_GridLayout",
        { unit = "target", gridFrame = grid, primaryIcon = btnA })
    assertTrue(rawequal(anchoredTo(frame), btnA), "a populated grid anchors to its first icon")

    local IconGrid = NS:GetModule("IconGrid")
    IconGrid.GetPrimaryIcon = function() return nil end
    Castbar:OnGridLayout("Ka0s_KickCD_GridLayout",
        { unit = "target", gridFrame = grid, primaryIcon = nil })
    assertEqual(inst.lastGridLayout.primaryIcon, nil, "nil means no primary icon, not 'field absent'")
    assertTrue(rawequal(anchoredTo(frame), grid), "an empty grid falls back to the grid frame")
end)

test("a focus grid announcement never touches the target bar's cache", function()
    local NS, mocks, Castbar = enabled()
    local inst = Castbar:GetInstance("target")
    Castbar:EnsureFrame(inst)
    Castbar:EnsureFrame(Castbar:GetInstance("focus"))
    NS.Units.Castbar("target").anchorMode = "PRIMARY"
    local grid, btnA = mocks.CreateFrame("Frame"), mocks.CreateFrame("Button")
    Castbar:OnGridLayout("Ka0s_KickCD_GridLayout",
        { unit = "target", gridFrame = grid, primaryIcon = btnA })

    Castbar:OnGridLayout("Ka0s_KickCD_GridLayout",
        { unit = "focus", gridFrame = mocks.CreateFrame("Frame"), primaryIcon = nil })
    assertTrue(rawequal(inst.lastGridLayout.primaryIcon, btnA), "the target's icon survives")
    assertTrue(rawequal(inst.lastGridLayout.gridFrame, grid), "the target's grid survives")
end)

test("the cast bar's spell icon is cropped at the library's 0.08, through the library", function()
    -- red under: frame.icon left uncropped, the Blizzard art's rough edge showing
    local NS, _, Castbar = enabled()
    local frame = Castbar:EnsureFrame(Castbar:GetInstance("target"))
    local l, t, _, _, r, _, _, b = frame.icon:GetTexCoord()
    assertEqual(l, NS.ICON_CROP); assertEqual(t, NS.ICON_CROP)
    assertEqual(r, 1 - NS.ICON_CROP); assertEqual(b, 1 - NS.ICON_CROP)
end)

-- ── SC-3's Remaining format on Retail's secret durations (test and sim re-look 2026-12-26, TS-6) ──

test("SC-3 Remaining (Retail): the tick hands the secret remaining duration to SetFormattedText and raises nothing", function()
    -- red under: a format chosen from the duration (`if d:GetRemainingDuration() < 10`), or any
    -- compare, arithmetic or concatenation on it: the kit's typed secrets trap each one
    local inst = T.load(true, true, function(m)
        T.retailClient(m)
        T.typedSecrets(m)
    end)
    local NS, Castbar = inst.NS, inst.NS:GetModule("Castbar")
    makeVisible(NS)
    local c = NS.Units.Castbar("target")
    local wasShow, wasFormat = c.showTime, c.timeFormat
    c.showTime, c.timeFormat = true, "remaining"
    local ok, err = pcall(function()
        local remaining = T.secret(2.5)
        local d = {
            GetTotalDuration     = function() return T.secret(4) end,
            GetElapsedDuration   = function() return T.secret(1.5) end,
            GetRemainingDuration = function() return remaining end,
        }
        local bar = Castbar:GetInstance("target")
        Castbar:Start(bar, castRecord({ duration = d }))
        local seen = {}
        bar.frame.timeText.SetFormattedText = function(_, fmt, ...)
            seen[#seen + 1] = { fmt = fmt, n = select("#", ...), a = (...) }
        end
        bar.frame:_run("OnUpdate")
        assertEqual(#seen, 1, "one countdown write per tick")
        assertEqual(seen[1].fmt, "%.1f", "Remaining writes the one number")
        assertEqual(seen[1].n, 1)
        assertTrue(seen[1].a == remaining, "the secret went to the C side as it came")
        assertTrue(T.isSecret(seen[1].a))
    end)
    c.showTime, c.timeFormat = wasShow, wasFormat
    if not ok then error(err, 0) end
end)
