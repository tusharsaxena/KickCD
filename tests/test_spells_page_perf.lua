-- tests/test_spells_page_perf.lua — the Spells page's edits, refreshes and shows, kept small
--
-- The 2026-12-19 perf run (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md,
-- KickCD fixes 1-4) found every edit, game event and show of this page rebuilding the whole widget
-- tree: the band, the add box, the tab strip and every row. These cases pin what each path builds
-- now, counted in AceGUI widgets acquired, the figure the client pays for (performance-§13). The
-- budgets themselves are tests/perf.lua's; these are the behaviors behind them.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SHAMAN_CLASS_ID = 7

--- A fully-enabled Elemental Shaman with every Settings panel shown and the editor seeded, as
--- tests/test_settings_spells_editor.lua builds it.
local function editorInstance()
    local inst = T.load(true, true, function(mocks)
        mocks.UnitClass = function() return "Shaman", "SHAMAN", SHAMAN_CLASS_ID end
        mocks.__setPlayerSpec(SHAMAN_CLASS_ID, 1)
    end)
    for _, ctx in ipairs(inst.NS.Settings.Helpers.__panels()) do ctx.panel:Show() end
    local p = inst.NS.Settings.SpellsPanel
    p:SeedSelectionToPlayer()
    p:RefreshRows()
    return inst, p
end

local function activeList(inst)
    local class, spec = inst.NS.Settings.SpellsPanel:GetSelection()
    return inst.NS.Database:GetSpellList(class, spec)
end

--- The Spells page's ctx (the library's, from H.__panels()).
local function spellsCtx(inst)
    for _, c in ipairs(inst.NS.Settings.Helpers.__panels()) do
        if c.pageKey == "spells" then return c end
    end
end

--- The rows on the page now: the scroll's children that hold the eight row widgets.
local function liveRows(inst)
    local rows = {}
    local scroll = spellsCtx(inst).scroll
    for _, w in ipairs(scroll and scroll.children or {}) do
        local kids = w.children
        if kids and #kids == 8 and kids[3].type == "InteractiveLabel" then rows[#rows + 1] = w end
    end
    return rows
end

--- AceGUI widgets acquired while fn runs.
local function widgetsDuring(inst, fn)
    local g = inst.mocks.__aceGUI
    local mark = #g.__created
    fn()
    return #g.__created - mark
end

--- Every CONFIG_CHANGED payload sent while fn runs.
local function configChanges(inst, fn)
    local seen = {}
    local target = inst.NS.NewBusTarget()
    target:RegisterMessage(inst.NS.MSG.CONFIG_CHANGED, function(_, payload) seen[#seen + 1] = payload end)
    fn()
    target:UnregisterAllMessages()
    return seen
end

-- ── fix 1: an edit that keeps the row set patches in place ──────────────────

test("an enable toggle commits without rebuilding the page (fix 1)", function()
    -- red under: rowEnableCheck's commit through the structural commitSoon, whose CONFIG_CHANGED
    -- the page's own subscriber answered with a full RefreshRows (65 widgets on the default list).
    local inst = editorInstance()
    local list = activeList(inst)
    local row = liveRows(inst)[1]
    local payloads
    local built = widgetsDuring(inst, function()
        payloads = configChanges(inst, function()
            row.children[4]:__fire("OnValueChanged", false)
            inst.mocks.__flushTimers()
        end)
    end)
    assertEqual(built, 0, "a toggle acquires no widget")
    assertEqual(list[1].enabled, false, "the write still lands")
    assertEqual(#payloads, 1, "one CONFIG_CHANGED, so the HUD still hears of the edit")
    assertEqual(payloads[1].section, "spells")
end)

test("a category change commits without rebuilding the page (fix 1)", function()
    -- red under: rowCategoryDropdown's commit through the structural commitSoon.
    local inst = editorInstance()
    local list = activeList(inst)
    local row = liveRows(inst)[1]
    local built = widgetsDuring(inst, function()
        row.children[7]:__fire("OnValueChanged", "stun")
        inst.mocks.__flushTimers()
    end)
    assertEqual(built, 0, "a category change acquires no widget")
    assertEqual(list[1].category, "stun", "the write still lands")
end)

test("a remove in the same commit window as a toggle still rebuilds the rows (fix 1)", function()
    -- The throttle coalesces a burst into one commit; a structural edit anywhere in it must win.
    local inst = editorInstance()
    local list = activeList(inst)
    local before = #list
    local rows = liveRows(inst)
    local built = widgetsDuring(inst, function()
        rows[1].children[4]:__fire("OnValueChanged", false)
        rows[2].children[8]:__fire("OnClick")
        inst.mocks.__flushTimers()
    end)
    assertEqual(#list, before - 1, "the remove landed")
    assertTrue(built > 0, "the rows were rebuilt for the shorter list")
    assertEqual(#liveRows(inst), before - 1, "and show the shorter list")
end)
