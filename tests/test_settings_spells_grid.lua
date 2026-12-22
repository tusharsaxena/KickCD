-- tests/test_settings_spells_grid.lua — the Spells list draws through H.RenderGrid (KickCD#10)
--                                         and LibKa0s-Widgets' ReorderPool (LibKa0s#161)
--
-- The list is one wide RenderGrid item, the holder, with `{ gap = false }`; the holder carries the
-- library's pooled reorder list, which owns one row frame a data row, a ROW_HEIGHT apart, each
-- holding the group buildRow makes. What has to hold:
--
--   * the holder is the scroll's one child, exactly as tall as the pool's rows, with no spacer;
--   * the pool binds one row per entry, in list order, a ROW_HEIGHT stride apart, and each row's
--     group is the eight widgets buildRow draws;
--   * a list change rebinds the rows in place: no widget is built while the length holds, and a
--     longer list builds only the new row (the deviation docs/performance.md recorded until #161);
--   * with no ReorderPool (an older LibKa0s-Widgets) the rows still draw, one group per entry;
--   * the empty list still says what to do.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SHAMAN_CLASS_ID = 7

--- A fully-enabled Elemental Shaman with every Settings panel shown, so RefreshRows passes its
--- `panel:IsShown()` gate (the same fixture tests/test_settings_spells_editor.lua uses).
local function editorInstance()
    local inst = T.load(true, true, function(mocks)
        mocks.UnitClass = function() return "Shaman", "SHAMAN", SHAMAN_CLASS_ID end
        mocks.__setPlayerSpec(SHAMAN_CLASS_ID, 1)
    end)
    for _, ctx in ipairs(inst.NS.Settings.Helpers.__panels()) do ctx.panel:Show() end
    local p = inst.NS.Settings.SpellsPanel
    p:SeedSelectionToPlayer()
    return inst, p
end

local function activeList(inst)
    local class, spec = inst.NS.Settings.SpellsPanel:GetSelection()
    return inst.NS.Database:GetSpellList(class, spec)
end

local function spellsCtx(inst)
    for _, c in ipairs(inst.NS.Settings.Helpers.__panels()) do
        if c.pageKey == "spells" then return c end
    end
end

--- Run fn with H.RenderGrid spied: every call's (ctx, items, parent, opts) is recorded and the
--- real grid still draws.
local function spyGrid(inst, fn)
    local H = inst.NS.Settings.Helpers
    local real, calls = H.RenderGrid, {}
    H.RenderGrid = function(ctx, items, parent, opts)
        calls[#calls + 1] = { ctx = ctx, items = items, parent = parent, opts = opts }
        return real(ctx, items, parent, opts)
    end
    local ok, err = pcall(fn)
    H.RenderGrid = real
    if not ok then error(err, 0) end
    return calls
end

test("the list renders through H.RenderGrid into the page's scroll, as one holder item with no gap", function()
    -- red under: the per-entry hand-off to RenderGrid that ReorderList needed (one item a row)
    local inst, p = editorInstance()
    local calls = spyGrid(inst, function() p:RefreshRows() end)
    assertEqual(#calls, 1, "one RenderGrid call per render")
    local c, ctx = calls[1], spellsCtx(inst)
    assertTrue(c.parent ~= nil and c.parent == ctx.scroll, "the grid draws into the page's scroll")
    assertTrue(c.ctx == ctx, "with the page's ctx")
    assertEqual(c.opts and c.opts.gap, false, "and no spacer after it")
    assertEqual(#c.items, 1, "one holder for the whole list")
    assertEqual(c.items[1].wide, true, "a full-width row")
    assertEqual(c.items[1].path, "spells.list")
end)

test("the holder is the scroll's one child, exactly as tall as the pooled rows", function()
    -- red under: a holder that sizes to its (absent) AceGUI children, which collapses to 0 px
    local inst, p = editorInstance()
    p:RefreshRows()
    local scroll, list = spellsCtx(inst).scroll, activeList(inst)
    assertEqual(#scroll.children, 1, "the holder and nothing else")
    local holder = scroll.children[1]
    assertEqual(holder.autoAdjustHeight, false, "the holder keeps the height it is given")
    assertEqual(holder.height, #list * p.ROW_HEIGHT, "one ROW_HEIGHT a row, no gap")
end)

test("the pool binds one row per entry, in list order, a ROW_HEIGHT stride apart", function()
    -- red under: ReorderList (no pool), or a stride that drifts from the row height
    local inst, p = editorInstance()
    p:RefreshRows()
    local rl, list = p.Reorder(), activeList(inst)
    assertTrue(rl ~= nil, "the page built a pooled reorder list")
    assertEqual(rl.count, #list, "one bound row per entry")
    assertEqual(rl.stride, p.ROW_HEIGHT, "the stride is the row height")
    assertEqual(rl.rowHeight, p.ROW_HEIGHT)
    local rows = p.LiveRows()
    assertEqual(#rows, #list, "each row carries its group")
    for i = 1, #list do
        assertTrue(rl.frames[i].__kcdEntry == list[i], "row " .. i .. " is bound to entry " .. i)
        assertEqual(#rows[i].children, 8, "row " .. i .. " holds buildRow's eight widgets")
        assertTrue(rows[i] == rl.frames[i].__kcdGroup, "row " .. i .. "'s group sits on its pool row")
    end
end)

test("a list change rebinds the rows in place, building only what the list grew by (#161)", function()
    -- red under: the drain-and-rebuild a list change cost on ReorderList (9 widgets a row, 25-row
    -- lists past the owner's 16 ms; docs/performance.md's recorded deviation)
    local inst, p = editorInstance()
    p:RefreshRows()
    local list = activeList(inst)
    local g = inst.mocks.__aceGUI
    local rowsBefore = p.LiveRows()
    local first, second = list[1], list[2]
    list[1], list[2] = second, first
    local mark = #g.__created
    p:RefreshList()
    assertEqual(#g.__created - mark, 0, "a move builds no widget")
    local rows = p.LiveRows()
    assertTrue(rows[1] == rowsBefore[1], "the same row widgets, rebound")
    assertTrue(p.Reorder().frames[1].__kcdEntry == second, "row 1 now shows the moved entry")
    -- A longer list grows the pool by the new row alone.
    list[#list + 1] = { spellID = 1766, enabled = true, category = "interrupt" }
    mark = #g.__created
    p:RefreshList()
    local built = #g.__created - mark
    assertEqual(#p.LiveRows(), #list, "the new row is drawn")
    assertTrue(built > 0 and built <= 9, "one row's widgets and no more; got " .. built)
end)

--- What row group `g` shows: its icon art, name, enable box and category (buildRow's children 2,
--- 3, 4 and 7).
local function shown(g)
    local k = g.children
    return table.concat({
        tostring(k[2].image and k[2].image[1]), tostring(k[3].text),
        tostring(k[4].value), tostring(k[7].value),
    }, " | ")
end

test("a rebound row shows its new entry exactly as a freshly built row would (#161)", function()
    -- red under: a rebindRow that moves __kcdEntry but leaves the icon, the name, the enable box or
    -- the category of the entry the row showed before (the review of IR-R-KickCD)
    local inst, p = editorInstance()
    local list = activeList(inst)
    assertTrue(#list >= 3, "the fixture lists at least three spells")
    list[1].enabled = false
    list[1].category, list[2].category, list[3].category = "interrupt", "defensive", "other"
    -- The mock answers one texture for every spell; give each its own, so the icon is checked too.
    local deps = assert(p.__rowDeps, "the rows' deps table")
    local realIcon = deps.getSpellIcon
    deps.getSpellIcon = function(id) return "icon:" .. tostring(id) end
    local ok, err = pcall(function()
        p:RefreshRows()
        local before = {}
        for i, g in ipairs(p.LiveRows()) do before[i] = shown(g) end
        -- Reverse the list: every row is rebound to another entry, in place.
        for i = 1, math.floor(#list / 2) do list[i], list[#list + 1 - i] = list[#list + 1 - i], list[i] end
        local g = inst.mocks.__aceGUI
        local mark = #g.__created
        p:RefreshList()
        assertEqual(#g.__created - mark, 0, "the reverse rebinds; nothing is built")
        local rebound = {}
        for i, grp in ipairs(p.LiveRows()) do rebound[i] = shown(grp) end
        assertTrue(rebound[1] ~= before[1], "row 1 changed what it shows: " .. rebound[1])
        p:RefreshRows()
        for i, grp in ipairs(p.LiveRows()) do
            assertEqual(rebound[i], shown(grp), "row " .. i .. " shows what a fresh build shows")
        end
    end)
    deps.getSpellIcon = realIcon
    if not ok then error(err, 0) end
end)

test("a full render lays the same pool under the new holder and builds the rows' widgets afresh", function()
    -- red under: a new ReorderPool each render (a row frame, a handle and a box a row, every time),
    -- or a kept row group that would carry the previous skin's paint
    local inst, p = editorInstance()
    p:RefreshRows()
    local rl = p.Reorder()
    local built = rl:Stats().built
    local groupsBefore = p.LiveRows()
    p:RefreshRows()
    assertTrue(p.Reorder() == rl, "the same pool")
    assertEqual(rl:Stats().built, built, "no row frame made")
    local groups = p.LiveRows()
    assertEqual(#groups, #activeList(inst), "every row drawn")
    assertTrue(groups[1] ~= groupsBefore[1], "with widgets built for this render")
    assertTrue(groupsBefore[1].__released, "and the last render's given back")
end)

test("with no ReorderPool the rows still draw, one group per entry", function()
    -- red under: a page that draws nothing when the library's pool is missing (an older Widgets)
    local inst, p = editorInstance()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real = W.ReorderPool
    W.ReorderPool = nil
    local ok, err = pcall(function() p:RefreshRows() end)
    W.ReorderPool = real
    assertTrue(ok, tostring(err))
    local scroll, list = spellsCtx(inst).scroll, activeList(inst)
    assertEqual(#scroll.children, #list, "one group per entry")
    for i, kid in ipairs(scroll.children) do
        assertEqual(#(kid.children or {}), 8, "child " .. i .. " is a row")
    end
end)

test("an empty list renders the guidance label as the grid's one item", function()
    local inst, p = editorInstance()
    local list = activeList(inst)
    for i = #list, 1, -1 do table.remove(list, i) end
    local calls = spyGrid(inst, function() p:RefreshRows() end)
    assertEqual(#calls, 1, "the empty list draws through the grid too")
    assertEqual(#calls[1].items, 1, "as one item")
    assertEqual(calls[1].items[1].path, "spells.empty")
    local scroll = spellsCtx(inst).scroll
    assertEqual(#scroll.children, 1, "one child, and no spacer under it")
    local label = scroll.children[1].children[1]
    assertEqual(label and label.type, "Label")
    assertTrue(label.text:find("No spells tracked.", 1, true) ~= nil,
        "the empty list says what to do; got: " .. tostring(label and label.text))
end)
