-- tests/test_sim_panel_header.lua — the step panel's header marks never sit on each other.
--
-- The owner's report, 2026-12-12: the idle `/kcd sim` panel drew its settings gear on top of its
-- close mark in the top-right corner, where every other addon's panel shows the gear beside the
-- close. The panel is pinned while a session runs (`close = "session"`: no close mark, settings in
-- the corner) and closable while idle, so these cases read both marks in each state, on the addon's
-- real host: the panel opened before any session, and again after one stops.

local T = _G.KICKCD_TEST
local test, assertTrue = T.test, T.assertTrue
local S = dofile(T.root .. "/tests/sim_support.lua")

local PANEL_NAME = "KickCDSimPanel"

--- Every frame records its anchors (the base mock drops SetPoint), so a case reads where each mark
--- was really put: the strip's place step and the skin's S.Header both anchor it. And, as in the
--- client, showing a frame leaves its `__shown` field alone: the base mock keeps its visibility
--- there, which is the field HeaderButtons reads as a mark's slot, so there a `Show()` quietly
--- repaired a mark the library had left marked hidden (the bug this file was written for).
local function clientFrames(mocks)
    local create = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        local f = create(...)
        f.__anchors, f.__vis = {}, true
        function f:ClearAllPoints() self.__anchors = {} end
        function f:SetPoint(...) self.__anchors[#self.__anchors + 1] = { ... } end
        function f:Show() self.__vis = true; return self end
        function f:Hide() self.__vis = false; return self end
        function f:SetShown(v) self.__vis = not not v; return self end
        function f:IsShown() return self.__vis end
        return f
    end
end

local function fresh()
    local env = S.load({ mutate = clientFrames })
    env.advance(100)
    local NS = env.NS
    NS.db.profile.locked = true
    NS.Util.print = function() end
    return env, NS
end

local function panelFrame(env)
    for _, f in ipairs(env.mocks.__frames or {}) do
        if f.GetName and f:GetName() == PANEL_NAME then return f end
    end
end

--- A mark's last anchor's x, from the band's right edge.
local function lastAnchor(b)
    local a = b.__anchors and b.__anchors[#b.__anchors]
    return a and a[4]
end

--- Both marks shown on an idle panel, the gear left of the close, in the strip's layout record
--- (HeaderButtons' `offsets`) and in the anchors really set.
local function assertApart(env, how)
    local f = panelFrame(env)
    assertTrue(f ~= nil, how .. ": no " .. PANEL_NAME)
    local close, settings, hb = f.closeButton, f.settingsButton, f.headerButtons
    assertTrue(close ~= nil and settings ~= nil and hb ~= nil, how .. ": the panel lacks a header mark")
    assertTrue(close:IsShown(), how .. ": the idle panel hides its close mark")
    local cx, sx = hb.offsets.close, hb.offsets.settings
    assertTrue(cx ~= nil, how .. ": the strip lays no slot for the shown close mark")
    assertTrue(sx ~= nil and sx < cx,
        ("%s: the gear (x %s) is not left of the close (x %s)"):format(how, tostring(sx), tostring(cx)))
    local ax = lastAnchor(close)
    local bx = lastAnchor(settings)
    assertTrue(ax ~= nil and bx ~= nil and ax ~= bx,
        ("%s: the close and the gear are anchored on one spot (x %s, %s)"):format(how, tostring(ax), tostring(bx)))
end

test("sim panel header: idle before any session, the gear sits beside the close", function()
    local env, NS = fresh()
    NS.Sim:ShowPanel()
    env.flush()
    assertApart(env, "before a session")
end)

test("sim panel header: after a session stops, the gear moves back beside the close", function()
    local env, NS = fresh()
    NS:OnSlashCommand("sim start " .. NS.SimHost.SCENARIOS.names[1])
    env.flush()
    NS:OnSlashCommand("sim stop")
    env.flush()
    NS.Sim:ShowPanel()
    env.flush()
    assertApart(env, "after a stop")
end)
