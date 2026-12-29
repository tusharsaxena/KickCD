-- tests/test_fade.lua — the fade (LibKa0s#98; FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER, calls C1-C5, C8).
--
-- KickCD routes its two HUD display families through the library's fader (core/FadeSetup.lua):
-- the icon grids (modules/IconGrid.lua, IconGrid_Visibility.lua) and the cast bars
-- (modules/Castbar.lua, Castbar_Frame.lua). The General page's Window tab writes the three
-- settings (`general.fade`, `general.fadeIn`, `general.fadeOut`), which the library reads for these
-- displays and for its own windows, and `general.toolScale`, the size of its own windows (LibKa0s#167).
--
-- The kit's mock sets LIBKA0S_FADE_MODE = "instant", so every other suite sees a show or hide
-- complete inside its call. These cases switch the fader to "live" and step it by hand
-- (W.FadeStep), then restore the environment's mode with an explicit W.FadeMode(nil). Each case
-- asserts END STATES: shown at the resting alpha, hidden after the fade-out, and a reversal that
-- never hides the frame.
--
-- The last case (test and sim re-look 2026-12-16, TS-3) runs the masked fade on Retail with the
-- kit's typed secrets (T.typedSecrets, Kit.secret), where the cases above feed plain booleans.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function near(a, b, msg)
    assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6,
        (msg or "alpha") .. ": expected " .. tostring(b) .. ", got " .. tostring(a))
end

--- A fresh enabled instance, its Widgets major, and the profile, with the fader live for `fn`.
local function live(fn)
    local inst = T.load(true, true)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    local ok, err = pcall(fn, inst, W, inst.NS.db.profile)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

--- A hostile unit casting on `unit`'s slot; `notInterruptible` is the cast's flag.
local function casting(mocks, notInterruptible)
    mocks.UnitExists = function() return true end
    mocks.UnitCanAttack = function() return true end
    mocks.UnitCastingInfo = function()
        return "Chaos Bolt", "", "tex", 1, 2, false, 7, notInterruptible, 116858
    end
    mocks.UnitChannelInfo = function() return nil end
end

-- ── the Window tab and the owner's config ────────────────────────────────────

test("the Window tab carries the library's three fade rows at general.*, defaults on, 0.2 s, 0.2 s", function()
    -- red under: dropping H.AddComposed(H.FadeRows{ base = "general" }, ...) from settings/General.lua
    local NS = T.NS
    local fade = NS.Settings.Store.FindRow("general.fade")
    local fin  = NS.Settings.Store.FindRow("general.fadeIn")
    local fout = NS.Settings.Store.FindRow("general.fadeOut")
    assertTrue(fade and fin and fout, "the three rows must be registered")
    assertEqual(fade.group, "Window")
    assertEqual(fade.label, "Fade windows and displays")
    assertEqual(fin.label, "Fade-in duration (s)")
    assertEqual(fout.label, "Fade-out duration (s)")
    assertEqual(fade.default, true)
    near(fin.default, 0.2, "fade-in default")
    near(fout.default, 0.2, "fade-out default")
    assertEqual(fin.min, 0); assertEqual(fin.max, 1); near(fin.step, 0.05, "step")
    assertEqual(fade.panel, "general")
    local d = NS.DEFAULT_PROFILE.general
    assertEqual(d.fade, true); near(d.fadeIn, 0.2); near(d.fadeOut, 0.2)
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row, the size of the library's own windows.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or a profile default without the key
    local inst = T.load(true, true)
    local NS, W = inst.NS, inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    local rows = {}
    for _, r in ipairs(NS.Settings.Schema) do
        if r.panel == "general" and r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4, "the Window tab holds four rows")
    local row = rows[4]
    assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2); assertEqual(row.step, 0.05)
    assertNil(row.disabledIf, "the fade switch does not dim it")
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(W.ToolScale("KickCD"), 1, "the fade source answers it")
    NS.Settings.Store.Set("general.toolScale", 1.5)
    assertEqual(W.ToolScale("KickCD"), 1.5, "a write reaches the library")
end)

-- LK-179 (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. KickCD
-- opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it opens
    -- left out, or masterScale left out
    local Store = T.load(true, true).NS.Settings.Store
    local tip = Store.FindRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, simulator = true, performance = true,
        ["skin picker"] = true, export = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(Store.FindRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, simulator, performance and skin picker windows. "
        .. "Separate from Master scale.")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    local inst = T.load(true, true)
    local NS = inst.NS
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.Settings.Store.Set("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open"); assertEqual(got[1], 1.5, "the new scale")
    NS.Settings.Store.Set("general.toolScale", 1)
    assertEqual(#got, 2, "and back"); assertEqual(got[2], 1, "the default")
end)

test("the owner's fade config is the live profile's Window tab, for KickCD's displays and the library's windows", function()
    -- red under: dropping NS.Fade.Register() from NS:OnInitialize (the library then answers its
    -- defaults, on / 0.2 / 0.2, whatever the Window tab says)
    local inst = T.load(true, true)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    local p = inst.NS.db.profile
    p.general.fade, p.general.fadeIn, p.general.fadeOut = false, 0.5, 0.75
    local on, fin, fout = W.FadeConfig("KickCD")
    assertFalse(on, "the switch reads the profile")
    near(fin, 0.5, "fade-in reads the profile")
    near(fout, 0.75, "fade-out reads the profile")
end)

-- ── the icon grid ────────────────────────────────────────────────────────────

--- The grid's LOGICAL shown state, read through the seam the displays use (C5).
local function logicallyShown(inst, gi) return inst.NS.Fade.Shown(gi.fader, gi.grid) end

test("the icon grid fades in to its Master alpha and out to hidden", function()
    -- red under: grid:Show() / grid:Hide() in IconGrid:RefreshVisibility instead of Fade.Show /
    -- Fade.Hide (the grid then shows at once, at full alpha, and hides at once)
    live(function(inst, W, p)
        local IconGrid = inst.NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local grid = gi.grid
        p.locked, p.visibility, p.alpha = true, "in_combat", 0.8
        inst.NS.State.inCombat = false
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()
        assertFalse(grid:IsShown(), "sanity: out of combat the grid is hidden")

        inst.NS.State.inCombat = true
        IconGrid:RefreshVisibility(gi)
        assertTrue(grid:IsShown(), "a fade-in shows the frame at once")
        assertEqual(W.FadeActive(), 1, "and runs one fade")
        W.FadeStep(0.1)
        near(grid:GetAlpha(), 0.4, "half way to the Master alpha")
        W.FadeStep(0.2)
        assertEqual(W.FadeActive(), 0, "the fade-in ends")
        near(grid:GetAlpha(), 0.8, "at the Master alpha")

        inst.NS.State.inCombat = false
        IconGrid:RefreshVisibility(gi)
        assertTrue(grid:IsShown(), "a fade-out keeps the frame up while it runs")
        assertFalse(logicallyShown(inst, gi), "but it is logically hidden from its start (C5)")
        W.FadeStep(0.3)
        assertFalse(grid:IsShown(), "hidden after the fade-out")
        near(grid:GetAlpha(), 0.8, "the resting alpha is put back on the hidden grid")
    end)
end)

test("a show during the grid's fade-out reverses it, and the grid is never hidden", function()
    -- red under: Fade.Show answering a fade-out with a plain Show (the fade-out then still ends in
    -- the real Hide, C5)
    live(function(inst, W, p)
        local IconGrid = inst.NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local grid = gi.grid
        p.locked, p.visibility, p.alpha = true, "in_combat", 1
        inst.NS.State.inCombat = true
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()
        inst.NS.State.inCombat = false
        IconGrid:RefreshVisibility(gi)
        W.FadeStep(0.1)
        assertEqual(gi.fader:IsFading(), "out")
        inst.NS.State.inCombat = true
        IconGrid:RefreshVisibility(gi)
        assertEqual(gi.fader:IsFading(), "in", "the second toggle reverses the fade")
        W.FadeStep(0.05)
        assertTrue(grid:IsShown(), "never hidden on the way back")
        W.FadeFinish()
        assertTrue(grid:IsShown(), "shown at the end")
        near(grid:GetAlpha(), 1, "at the resting alpha")
    end)
end)

test("0 s and the switch off show and hide the grid at once", function()
    -- red under: a FadeConfig source that ignores general.fadeIn / general.fade
    live(function(inst, W, p)
        local IconGrid = inst.NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local grid = gi.grid
        p.locked, p.visibility, p.alpha = true, "in_combat", 1
        inst.NS.State.inCombat = false
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()

        p.general.fadeIn = 0
        inst.NS.State.inCombat = true
        IconGrid:RefreshVisibility(gi)
        assertEqual(W.FadeActive(), 0, "0 s: no fade-in runs")
        assertTrue(grid:IsShown())
        near(grid:GetAlpha(), 1)

        p.general.fade = false
        inst.NS.State.inCombat = false
        IconGrid:RefreshVisibility(gi)
        assertEqual(W.FadeActive(), 0, "off: no fade-out runs")
        assertFalse(grid:IsShown(), "off: hidden at once")
    end)
end)

test("the Master alpha holds after a visibility refresh", function()
    -- red under: ApplyInterruptibilityMask writing 1 again (it put full opacity back over
    -- ApplyGeneral's Master alpha on every refresh until FF-2)
    local inst = T.load(true, true)
    local IconGrid = inst.NS:GetModule("IconGrid")
    local p = inst.NS.db.profile
    p.locked, p.visibility, p.alpha = true, "always", 0.6
    local gi = IconGrid:GetInstance("target")
    IconGrid:ApplyGeneral(gi)
    IconGrid:RefreshVisibility(gi)
    near(gi.grid:GetAlpha(), 0.6, "the refresh keeps the Master alpha")
end)

test("in the interruptible-only mode an uninterruptible cast's icons stay at 0 through the fade-in", function()
    -- red under: attaching the grid's fader to the frame itself (no setAlpha writer), which ramps a
    -- plain SetAlpha over the secret mask and shows the uninterruptible cast's icons
    live(function(inst, W, p)
        local IconGrid = inst.NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local grid = gi.grid
        p.locked, p.visibility, p.alpha = true, "target_casting_interruptible", 1
        inst.mocks.UnitExists = function() return false end
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()
        assertFalse(grid:IsShown(), "sanity: no cast, no grid")

        casting(inst.mocks, true)
        IconGrid:RefreshVisibility(gi)
        assertEqual(gi.fader:IsFading(), "in")
        W.FadeStep(0.1)
        near(grid:GetAlpha(), 0, "masked at every step")
        W.FadeStep(0.2)
        near(grid:GetAlpha(), 0, "and at the end")
        assertTrue(grid.__alphaFromBoolean ~= nil, "through SetAlphaFromBoolean")
    end)
end)

test("in the interruptible-only mode an interruptible cast fades in, and the cast's end hides at once", function()
    -- red under: a Fade.Hide in that mode (a fade-out from the resting alpha would flash an
    -- uninterruptible cast's icons once its flag is gone)
    live(function(inst, W, p)
        local IconGrid = inst.NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local grid = gi.grid
        p.locked, p.visibility, p.alpha = true, "target_casting_interruptible", 1
        casting(inst.mocks, false)
        inst.mocks.UnitExists = function() return false end
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()
        casting(inst.mocks, false)
        IconGrid:RefreshVisibility(gi)
        W.FadeStep(0.1)
        near(grid:GetAlpha(), 0.5, "an interruptible cast ramps")
        W.FadeFinish()
        near(grid:GetAlpha(), 1)

        inst.mocks.UnitExists = function() return false end
        IconGrid:RefreshVisibility(gi)
        assertEqual(W.FadeActive(), 0, "no fade-out in the masked mode")
        assertFalse(grid:IsShown(), "hidden at once")
    end)
end)

-- ── the cast bar ─────────────────────────────────────────────────────────────

test("the cast bar fades in, fades out to hidden, and a show mid-fade reverses it", function()
    -- red under: frame:Show() in Castbar:ShowPreview or frame:Hide() in Castbar:Stop instead of the
    -- fader (Fade.Show / hideBar)
    live(function(inst, W, p)
        local CB = inst.NS:GetModule("Castbar")
        local bar = CB:GetInstance("target")
        CB:EnsureFrame(bar)
        local frame = bar.frame
        inst.NS.Fade.HideNow(bar.fader, frame)   -- the enable left the unlocked preview up
        p.locked, p.visibility = false, "always"
        CB:ShowPreview(bar)
        assertTrue(frame:IsShown())
        assertEqual(bar.fader:IsFading(), "in", "the unlocked preview fades in")
        W.FadeFinish()
        near(frame:GetAlpha(), 1, "at its resting alpha")

        p.locked = true
        CB:Stop(bar)
        assertEqual(bar.fader:IsFading(), "out", "locked with no cast: it fades out")
        assertFalse(inst.NS.Fade.Shown(bar.fader, frame), "logically hidden at once")
        W.FadeStep(0.1)
        p.locked = false
        CB:ShowPreview(bar)
        assertEqual(bar.fader:IsFading(), "in", "a show mid-fade-out reverses it")
        W.FadeFinish()
        assertTrue(frame:IsShown(), "never hidden")

        p.locked = true
        CB:Stop(bar)
        W.FadeStep(0.3)
        assertFalse(frame:IsShown(), "hidden after the fade-out")
        near(frame:GetAlpha(), 1, "the resting alpha put back")
    end)
end)

test("in the interruptible-only mode the cast bar of an uninterruptible cast stays at 0 through the fade-in", function()
    -- red under: the bar's fader without its setAlpha writer (Castbar_Frame.lua EnsureFrame)
    live(function(inst, W, p)
        local CB = inst.NS:GetModule("Castbar")
        local bar = CB:GetInstance("target")
        CB:EnsureFrame(bar)
        local frame = bar.frame
        inst.NS.Fade.HideNow(bar.fader, frame)   -- the enable left the unlocked preview up
        p.locked, p.visibility = true, "target_casting_interruptible"
        casting(inst.mocks, true)
        inst.NS.Fade.Show(bar.fader, frame)
        W.FadeStep(0.1)
        near(frame:GetAlpha(), 0, "masked at every step")
        W.FadeFinish()
        near(frame:GetAlpha(), 0, "and at the end")
        assertNil(bar.fader:IsFading())
    end)
end)

-- ── every routed site (FF-REV: each would survive a plain Show / Hide without these) ──────────

local function castRecord(notInterruptible)
    return {
        name = "Chaos Bolt", texture = "tex", spellID = 116858,
        notInterruptible = notInterruptible == true, isChannel = false,
        duration = {
            GetTotalDuration     = function() return 3 end,
            GetElapsedDuration   = function() return 1 end,
            GetRemainingDuration = function() return 2 end,
        },
    }
end

test("a cast's start fades the locked cast bar in", function()
    -- red under: inst.frame:Show() in Castbar:Start instead of Fade.Show
    live(function(inst, W, p)
        local CB = inst.NS:GetModule("Castbar")
        local bar = CB:GetInstance("target")
        CB:EnsureFrame(bar)
        p.locked, p.visibility = true, "always"
        inst.NS.Fade.HideNow(bar.fader, bar.frame)
        CB:Start(bar, castRecord(false))
        assertTrue(bar.frame:IsShown(), "the bar is up at once")
        assertEqual(bar.fader:IsFading(), "in", "and fades in")
        W.FadeFinish()
        near(bar.frame:GetAlpha(), 1, "at its resting alpha")
    end)
end)

test("locking an idle unlocked cast bar fades its preview out", function()
    -- red under: frame:Hide() in Castbar:ApplyLock instead of Castbar.HideBar
    live(function(inst, W, p)
        local CB = inst.NS:GetModule("Castbar")
        local bar = CB:GetInstance("target")
        CB:EnsureFrame(bar)
        p.locked, p.visibility = false, "always"
        CB:ShowPreview(bar)
        W.FadeFinish()
        assertTrue(bar.frame:IsShown(), "sanity: the unlocked preview is up")
        p.locked = true
        CB:ApplyLock(bar)
        assertEqual(bar.fader:IsFading(), "out", "the lock fades the preview out")
        assertTrue(bar.frame:IsShown(), "still up while it fades")
        W.FadeFinish()
        assertFalse(bar.frame:IsShown(), "hidden at the end")
    end)
end)

test("a unit switched off fades its grid and its cast bar out", function()
    -- red under: inst.grid:Hide() in IconGrid:DisableUnit, or a plain frame:Hide() in
    -- Castbar:DisableUnit, instead of the fader
    live(function(inst, W, p)
        local NS = inst.NS
        local IconGrid, CB = NS:GetModule("IconGrid"), NS:GetModule("Castbar")
        local gi, bar = IconGrid:GetInstance("target"), CB:GetInstance("target")
        CB:EnsureFrame(bar)
        p.locked, p.visibility, p.alpha = true, "always", 1
        IconGrid:RefreshVisibility(gi)
        CB:Start(bar, castRecord(false))
        W.FadeFinish()
        assertTrue(gi.grid:IsShown() and bar.frame:IsShown(), "sanity: both up")

        IconGrid:DisableUnit("target")
        CB:DisableUnit("target")
        assertEqual(gi.fader:IsFading(), "out", "the grid fades out")
        assertEqual(bar.fader:IsFading(), "out", "the cast bar fades out")
        assertTrue(gi.grid:IsShown() and bar.frame:IsShown(), "both still up while they fade")
        W.FadeFinish()
        assertFalse(gi.grid:IsShown(), "the grid hidden at the end")
        assertFalse(bar.frame:IsShown(), "the cast bar hidden at the end")
    end)
end)

test("a stand-down hides the grid and the cast bar at once and leaves no fade running", function()
    -- red under: Fade.Hide instead of Fade.HideNow in IconGrid:Suspend or Castbar:Suspend
    live(function(inst, W, p)
        local NS = inst.NS
        local IconGrid, CB = NS:GetModule("IconGrid"), NS:GetModule("Castbar")
        local gi, bar = IconGrid:GetInstance("target"), CB:GetInstance("target")
        CB:EnsureFrame(bar)
        p.locked, p.visibility, p.alpha = true, "always", 1
        IconGrid:RefreshVisibility(gi)
        CB:Start(bar, castRecord(false))
        W.FadeStep(0.1)   -- both mid fade-in
        IconGrid:Suspend()
        CB:Suspend()
        assertEqual(W.FadeActive(), 0, "no fade runs while stood down")
        assertFalse(gi.grid:IsShown(), "the grid hidden at once")
        assertFalse(bar.frame:IsShown(), "the cast bar hidden at once")
    end)
end)

-- ── the masked fade on Retail's secret flag (test and sim re-look 2026-12-16, TS-3) ──────────

test("the masked fade (Retail) hands SetAlphaFromBoolean the cast's secret flag at every step, grid and bar", function()
    -- red under: a Compat.InterruptFlag that coerces (`flag and true or false`), which hands the
    -- setter `true` in place of the secret. Lua 5.1 cannot trap the boolean test itself (the kit's
    -- secrets.lua header), so the setter's argument being that same secret is the assertion; the
    -- kit's typed secrets (T.typedSecrets) trap every compare, arithmetic and concatenation, so a
    -- fade step that read the flag in Lua would raise here.
    local inst = T.load(true, true, function(m)
        T.retailClient(m)
        T.typedSecrets(m)
    end)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    local ok, err = pcall(function()
        local NS, p = inst.NS, inst.NS.db.profile
        local IconGrid, CB = NS:GetModule("IconGrid"), NS:GetModule("Castbar")
        local gi, bar = IconGrid:GetInstance("target"), CB:GetInstance("target")
        CB:EnsureFrame(bar)
        NS.Fade.HideNow(bar.fader, bar.frame)   -- the enable left the unlocked preview up
        p.locked, p.visibility, p.alpha = true, "target_casting_interruptible", 1
        inst.mocks.UnitExists = function() return false end
        IconGrid:RefreshVisibility(gi)
        W.FadeFinish()

        local flag = T.secret(true)
        casting(inst.mocks, flag)
        local seen = {}
        for _, f in ipairs({ gi.grid, bar.frame }) do
            local real = f.SetAlphaFromBoolean
            f.SetAlphaFromBoolean = function(self, b, ...)
                seen[#seen + 1] = { frame = self, flag = b }
                return real(self, b, ...)
            end
        end
        IconGrid:RefreshVisibility(gi)
        NS.Fade.Show(bar.fader, bar.frame)
        assertEqual(NS.Fade.Fading(gi.fader), "in", "sanity: the grid fades in")
        assertEqual(NS.Fade.Fading(bar.fader), "in", "sanity: the bar fades in")
        W.FadeStep(0.05)
        W.FadeStep(0.1)
        W.FadeFinish()

        local per = {}
        for i, call in ipairs(seen) do
            assertTrue(rawequal(call.flag, flag),
                ("call %d handed %s, not the cast's secret"):format(i, tostring(call.flag)))
            per[call.frame] = (per[call.frame] or 0) + 1
        end
        assertTrue((per[gi.grid] or 0) >= 3, "the grid's fade steps did not all go through the mask")
        assertTrue((per[bar.frame] or 0) >= 3, "the bar's fade steps did not all go through the mask")
        near(gi.grid:GetAlpha(), 0, "the grid masked at the end")
        near(bar.frame:GetAlpha(), 0, "the bar masked at the end")
    end)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end)
