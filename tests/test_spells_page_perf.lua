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

-- ── fix 2: a list change rebuilds the rows, not the chrome ──────────────────

--- How many times H.PageHeader and H.TabStrip ran while fn runs: the chrome's two builders.
local function chromeBuilds(inst, fn)
    local H = inst.NS.Settings.Helpers
    local realHeader, realStrip, n = H.PageHeader, H.TabStrip, 0
    H.PageHeader = function(...) n = n + 1; return realHeader(...) end
    H.TabStrip   = function(...) n = n + 1; return realStrip(...) end
    local ok, err = pcall(fn)
    H.PageHeader, H.TabStrip = realHeader, realStrip
    if not ok then error(err, 0) end
    return n
end

test("a remove rebuilds the rows and leaves the band and the strip up (fix 2)", function()
    -- red under: the CONFIG_CHANGED subscriber's full RefreshRows (the band, the add box and the
    -- strip rebuilt for a list change).
    local inst = editorInstance()
    local list = activeList(inst)
    local before = #list
    local n = chromeBuilds(inst, function()
        liveRows(inst)[1].children[8]:__fire("OnClick")
        inst.mocks.__flushTimers()
    end)
    assertEqual(n, 0, "no chrome rebuilt")
    assertEqual(#liveRows(inst), before - 1, "the rows show the shorter list")
end)

test("an add through the box keeps the box it was typed into (fix 2)", function()
    -- red under: the full rebuild, which drew a new add box (and a new band) after every add.
    local inst = editorInstance()
    local g = inst.mocks.__aceGUI
    local label = inst.NS.L["Add a spell"]
    local eb
    for _, w in ipairs(g.__created) do
        if w.type == "EditBox" and not w.__released and w.labelText == label then eb = w end
    end
    assertTrue(eb ~= nil, "the add box was drawn")
    local before = #activeList(inst)
    local mark = #g.__created
    eb:__fire("OnEnterPressed", "12345")
    inst.mocks.__flushTimers()
    assertEqual(#activeList(inst), before + 1, "the spell was added")
    local boxes = 0
    for i = mark + 1, #g.__created do
        if g.__created[i].type == "EditBox" then boxes = boxes + 1 end
    end
    assertEqual(boxes, 0, "no new add box: the one typed into stays")
    assertEqual(#liveRows(inst), before + 1, "and the new row is drawn")
end)

test("a slash write while the page is shown rebuilds the rows only (fix 2)", function()
    local inst = editorInstance()
    local class, spec = inst.NS.Settings.SpellsPanel:GetSelection()
    local before = #activeList(inst)
    local n = chromeBuilds(inst, function()
        inst.NS.Database:AddSpell(class, spec, 12345)
        inst.NS.Settings.Helpers.FireConfigChanged("spells")
    end)
    assertEqual(n, 0, "no chrome rebuilt")
    assertEqual(#liveRows(inst), before + 1)
end)

test("the add box's Spell/Item switch redraws the band and keeps the rows (fix 2)", function()
    -- red under: the Type dropdown's full RefreshRows, every row rebuilt for a change above them.
    local inst = editorInstance()
    local typeDD
    for _, w in ipairs(inst.mocks.__aceGUI.__created) do
        if w.type == "Dropdown" and not w.__released and w.labelText == inst.NS.L["Add type"] then typeDD = w end
    end
    assertTrue(typeDD ~= nil, "the Type dropdown was drawn")
    local rowsBefore = liveRows(inst)
    local g = inst.mocks.__aceGUI
    local mark = #g.__created
    local n = chromeBuilds(inst, function() typeDD:__fire("OnValueChanged", "item") end)
    assertEqual(n, 2, "the band and the strip redrawn")
    local box
    for i = mark + 1, #g.__created do
        local w = g.__created[i]
        if w.type == "EditBox" and w.labelText == inst.NS.L["Add an item"] then box = w end
    end
    assertTrue(box ~= nil, "the box is rebuilt for items")
    local rowsAfter = liveRows(inst)
    assertEqual(#rowsAfter, #rowsBefore)
    assertTrue(rowsAfter[1] == rowsBefore[1], "the rows are the same widgets")
end)

test("a class or spec pick still rebuilds the whole page (fix 2)", function()
    -- The band names the selection, so a pick is the one list change that redraws it.
    local inst = editorInstance()
    local n = chromeBuilds(inst, function() inst.NS.Settings.SpellsPanel:RefreshRows() end)
    assertEqual(n, 2, "the band and the strip")
end)

-- ── fix 3: a spellbook event updates the known glyphs, once a burst ─────────

local NOT_READY = [[Interface\RaidFrame\ReadyCheck-NotReady]]
local READY     = [[Interface\RaidFrame\ReadyCheck-Ready]]

test("a SPELLS_CHANGED burst updates the glyphs in place and builds nothing (fix 3)", function()
    -- red under: refreshIfShown's full RefreshRows per event (three events, three whole pages).
    local inst = editorInstance()
    inst.NS.Compat.IsSpellAvailable = function() return true end
    inst.NS.Settings.SpellsPanel:RefreshRows()
    local rows = liveRows(inst)
    assertEqual(rows[1].children[5].image[1], READY)
    inst.NS.Compat.IsSpellAvailable = function() return false end
    local built = widgetsDuring(inst, function()
        inst.mocks.__fireEvent("SPELLS_CHANGED")
        inst.mocks.__fireEvent("TRAIT_CONFIG_UPDATED")
        inst.mocks.__fireEvent("SPELLS_CHANGED")
        inst.mocks.__flushTimers()
    end)
    assertEqual(built, 0, "no widget acquired")
    for i, row in ipairs(liveRows(inst)) do
        assertTrue(row == rows[i], "row " .. i .. " is the same widget")
        assertEqual(row.children[5].image[1], NOT_READY, "row " .. i .. " reads not known")
    end
end)

test("a burst of spellbook events reads the list's known state once (fix 3)", function()
    -- red under: one RowKnown pass per event.
    local inst = editorInstance()
    local p = inst.NS.Settings.SpellsPanel
    local real, reads = p.RowKnown, 0
    p.RowKnown = function(...) reads = reads + 1; return real(...) end
    inst.mocks.__fireEvent("SPELLS_CHANGED")
    inst.mocks.__fireEvent("SPELLS_CHANGED")
    inst.mocks.__fireEvent("SPELLS_CHANGED")
    inst.mocks.__flushTimers()
    p.RowKnown = real
    assertEqual(reads, #liveRows(inst), "one read a row for the whole burst")
end)

test("the glyph's hint follows its in-place update (fix 3)", function()
    local inst = editorInstance()
    inst.NS.Compat.IsSpellAvailable = function() return true end
    inst.NS.Settings.SpellsPanel:RefreshRows()
    inst.NS.Compat.IsSpellAvailable = function() return false end
    inst.mocks.__fireEvent("SPELLS_CHANGED")
    inst.mocks.__flushTimers()
    local glyph = liveRows(inst)[1].children[5]
    local said
    local tip = inst.mocks.GameTooltip
    local realSet = tip.SetText
    tip.SetText = function(_, text) said = text end
    glyph:__fire("OnEnter")
    tip.SetText = realSet
    assertEqual(said, inst.NS.L["Spell not known"])
end)

-- ── fix 4: a hide keeps the tree; the next show builds only what moved ──────

local function spellsPanel(inst) return spellsCtx(inst).panel end

--- A tab switch inside an open Settings window: SettingsPanel stays shown.
local function tabAway(inst)
    inst.mocks.SettingsPanel:Show()
    spellsPanel(inst):Hide()
end

--- The whole Settings window closed.
local function closeSettings(inst)
    inst.mocks.SettingsPanel:Hide()
    spellsPanel(inst):Hide()
end

test("a tab-back shows the kept rows and builds nothing (fix 4)", function()
    -- red under: OnHide's release of the whole tree, which made every show a full render.
    local inst = editorInstance()
    local rows = liveRows(inst)
    tabAway(inst)
    local built = widgetsDuring(inst, function() spellsPanel(inst):Show() end)
    assertEqual(built, 0, "no widget acquired")
    assertEqual(#liveRows(inst), #rows)
    assertTrue(liveRows(inst)[1] == rows[1], "the same row widgets")
end)

test("closing Settings on the player's own spec and opening it again builds nothing (fix 4)", function()
    local inst = editorInstance()
    closeSettings(inst)
    local built = widgetsDuring(inst, function()
        inst.mocks.SettingsPanel:Show()
        spellsPanel(inst):Show()
    end)
    assertEqual(built, 0, "no widget acquired")
end)

test("closing Settings while browsing another spec still re-seeds the next open (fix 4)", function()
    -- The fresh-open rule: a full close puts the next open back on the player's own spec.
    local inst = editorInstance()
    local p = inst.NS.Settings.SpellsPanel
    local ownClass, ownSpec = p:GetSelection()
    p.__headerDeps.setSelection("SHAMAN", 263)
    p:RefreshRows()
    closeSettings(inst)
    inst.mocks.SettingsPanel:Show()
    spellsPanel(inst):Show()
    local class, spec = p:GetSelection()
    assertEqual(class, ownClass)
    assertEqual(spec, ownSpec, "back on the player's own spec")
    assertEqual(#liveRows(inst), #activeList(inst), "and its rows drawn")
end)

test("a tab switch keeps a browsed spec (fix 4)", function()
    local inst = editorInstance()
    local p = inst.NS.Settings.SpellsPanel
    p.__headerDeps.setSelection("SHAMAN", 263)
    p:RefreshRows()
    tabAway(inst)
    spellsPanel(inst):Show()
    assertEqual(select(2, p:GetSelection()), 263, "the browsed spec survives a tab switch")
end)

test("a slash write while the page is hidden shows on the next show (fix 4)", function()
    local inst = editorInstance()
    local class, spec = inst.NS.Settings.SpellsPanel:GetSelection()
    local before = #activeList(inst)
    tabAway(inst)
    inst.NS.Database:AddSpell(class, spec, 12345)
    inst.NS.Settings.Helpers.FireConfigChanged("spells")
    spellsPanel(inst):Show()
    assertEqual(#liveRows(inst), before + 1, "the new row is drawn")
end)

test("a spellbook change while the page is hidden repaints the glyphs on the next show (fix 4)", function()
    local inst = editorInstance()
    inst.NS.Compat.IsSpellAvailable = function() return true end
    inst.NS.Settings.SpellsPanel:RefreshRows()
    tabAway(inst)
    inst.NS.Compat.IsSpellAvailable = function() return false end
    inst.mocks.__fireEvent("SPELLS_CHANGED")
    inst.mocks.__flushTimers()
    local built = widgetsDuring(inst, function() spellsPanel(inst):Show() end)
    assertEqual(built, 0, "no widget acquired")
    assertEqual(liveRows(inst)[1].children[5].image[1], NOT_READY)
end)

test("a spec change while the page is hidden shows the new spec's list on the next show (fix 4)", function()
    local inst = editorInstance()
    local p = inst.NS.Settings.SpellsPanel
    tabAway(inst)
    inst.mocks.__setPlayerSpec(SHAMAN_CLASS_ID, 2)
    p:OnPlayerSpecChanged()
    spellsPanel(inst):Show()
    assertEqual(select(2, p:GetSelection()), 263)
    assertEqual(#liveRows(inst), #activeList(inst), "the Enhancement rows are drawn")
end)

test("a write made while the addon stands down shows on the next show (fix 4)", function()
    -- The page's subscriptions are released while it stands down (Spells.StandDown), so a kept
    -- tree would miss a `/kcd spells` write made then.
    local inst = editorInstance()
    local class, spec = inst.NS.Settings.SpellsPanel:GetSelection()
    local before = #activeList(inst)
    tabAway(inst)
    inst.NS.Settings.Helpers.SetAndRefresh("enabled", false)
    inst.mocks.__flushTimers()
    assertTrue(inst.NS.IsDown(), "the addon is stood down")
    inst.NS.Database:AddSpell(class, spec, 12345)
    inst.NS.Settings.Helpers.FireConfigChanged("spells")
    spellsPanel(inst):Show()
    assertEqual(#liveRows(inst), before + 1, "the new row is drawn")
end)

test("an item row drawn before its name loaded is named on the next show (fix 4)", function()
    -- The client loads item names on demand, so a row can be drawn as "#item:N". Every show used
    -- to redraw the rows and pick the name up; a kept tree redraws them for exactly this.
    local inst = editorInstance()
    local p = inst.NS.Settings.SpellsPanel
    local class, spec = p:GetSelection()
    local Items = inst.NS.Items
    local realName = Items.Name
    Items.Name = function() return nil end
    inst.NS.Database:AddSpell(class, spec, Items.Key(5512))
    inst.NS.Settings.Helpers.FireConfigChanged("spells")
    local rows = liveRows(inst)
    assertEqual(rows[#rows].children[3].text, "#item:5512", "drawn before the name loaded")
    tabAway(inst)
    Items.Name = function() return "Healthstone" end
    spellsPanel(inst):Show()
    Items.Name = realName
    rows = liveRows(inst)
    assertEqual(rows[#rows].children[3].text, "Healthstone", "named on the next show")
end)

-- ── MEASURE (fix 5): the client's own figures, in /kcd debug ────────────────

--- How many times `label` was timed this session (the console's kept counts, D:Timings()).
local function timed(inst, label)
    for _, k in ipairs(inst.NS.DebugLog:Timings()) do
        if k.label == label then return k.count end
    end
    return 0
end

test("the Spells page's full render, rows-only render and band are each timed (fix 5)", function()
    -- red under: the three refreshes without NS.TimeOpen. The offline checks count widgets; only
    -- the client says how long a real AceGUI row takes, so each writes a [TIMING] line.
    local inst = editorInstance()
    assertTrue(timed(inst, "Spells page") >= 1, "the first render is timed")
    local rows0, band0 = timed(inst, "Spells rows"), timed(inst, "Spells band")
    liveRows(inst)[1].children[8]:__fire("OnClick")
    inst.mocks.__flushTimers()
    assertEqual(timed(inst, "Spells rows"), rows0 + 1, "a list change is timed once")
    inst.NS.Settings.SpellsPanel:RefreshBand()
    assertEqual(timed(inst, "Spells band"), band0 + 1, "a kind switch is timed once")
end)

test("the diagnostics report carries the library's timing section (fix 5)", function()
    local inst = editorInstance()
    local found
    for _, s in ipairs(inst.NS.Diagnostics.Sections()) do
        if s[1] == "timing" then found = s[2] end
    end
    assertTrue(found ~= nil, "a timing section is listed")
end)
