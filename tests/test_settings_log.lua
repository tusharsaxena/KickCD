-- tests/test_settings_log.lua — settings-change capture at the schema seam (debug-logging-§10)
--
-- The write seam is LibKa0s-Schema-1.0's (NS.Settings.Store, settings/SchemaSetup.lua):
-- the per-write `[Set]` line, the bulk bracket's one line and the profile reset's
-- count are the library's; the per-path debounce is the host's `debug` sink.
local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("Store.Set logs one debounced [Set] line with the settled value", function()
    local inst = T.load(true, true)
    local NS = inst.NS
    local Store = NS.Settings.Store
    inst.mocks.__flushTimers()
    NS.State.debug = true
    NS.DebugLog:Clear()

    -- Two rapid writes to the same path within the debounce window. NOTE:
    -- with the full lifecycle enabled (T.load(true, true)), a "general"
    -- CONFIG_CHANGED also triggers Cooldowns:Rebuild(), which logs its own
    -- synchronous "[Cooldowns] rebuild ..." line on every Set call — that's
    -- pre-existing, unrelated module behavior, not the debounced [Set] line
    -- under test here. Assertions below key off the "[Set]"-tagged line
    -- specifically (via FindLine) rather than raw BufferSize()/LastLine(),
    -- so this suite stays robust to that orthogonal noise.
    Store.Set("locked", false)
    Store.Set("locked", true)
    assertTrue(not NS.DebugLog:FindLine("[Set]"), "nothing [Set]-tagged logs before the debounce fires")

    inst.mocks.__flushTimers()
    assertTrue(NS.DebugLog:FindLine("[Set] locked = true"), "settled value is logged after the debounce fires")
    assertTrue(not NS.DebugLog:FindLine("[Set] locked = false"),
        "burst collapses to one [Set] line; the earlier value must not appear")
end)

test("Store.Set formats an RGBA table compactly", function()
    local inst = T.load(true, true)
    local NS = inst.NS
    inst.mocks.__flushTimers()
    NS.State.debug = true
    NS.DebugLog:Clear()
    NS.Settings.Store.Set("units.target.castbar.interruptible.barColor", { 1, 0.5, 0, 1 })
    inst.mocks.__flushTimers()
    assertTrue(NS.DebugLog:FindLine("{1,0.5,0,1}"), "RGBA renders as {r,g,b,a}")
end)

test("Store.Set prints a color in the keyed shape it is stored in", function()
    -- debug-logging-§10, path AND value (DC-6 of docs/debug-coverage/2026-12-30).
    -- red under: fmtSetValue listing the array part alone, which printed every stored color as {}
    local inst = T.load(true, true)
    local NS = inst.NS
    local path = "units.target.castbar.interruptible.barColor"
    inst.mocks.__flushTimers()
    NS.Settings.Store.Set(path, { r = 0.9, g = 0.4, b = 0.6, a = 1 })
    inst.mocks.__flushTimers()
    assertEqual(#NS.DebugLog.buffer, 0, "nothing is written with logging off")
    NS.State.debug = true
    NS.DebugLog:Clear()
    NS.Settings.Store.Set(path, { r = 0.2, g = 0.4, b = 0.6, a = 1 })
    inst.mocks.__flushTimers()
    assertTrue(NS.DebugLog:FindLine("[Set] " .. path .. " = {a=1, b=0.6, g=0.4, r=0.2}"),
        "the four channels by name, as the diagnostics report prints them")
end)

test("ResetIconPosition restores units.target.anchors.icons to the default (Task 8 fix)", function()
    local inst = T.load(true)
    local NS = inst.NS
    local Helpers = NS.Settings.Helpers

    -- Simulate the user having dragged the target grid away from default.
    NS.db.profile.units.target.anchors.icons = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 400, y = -300 }

    Helpers.ResetIconPosition()

    local d = NS.DEFAULT_PROFILE.units.target.anchors.icons
    local a = NS.db.profile.units.target.anchors.icons
    assertEqual(a.point, d.point, "point restored to default")
    assertEqual(a.relativePoint, d.relativePoint, "relativePoint restored to default")
    assertEqual(a.x, d.x, "x restored to default")
    assertEqual(a.y, d.y, "y restored to default")
end)

test("ResetIconPosition writes nothing when the defaults tree is absent (M4-18 / KICKCD-R-08)", function()
    -- RED before M4-18. Helpers.ResetIconPosition's header promises the default
    -- coordinate lives in exactly one place, DEFAULT_PROFILE.units.target.anchors
    -- .icons, "so we don't duplicate magic numbers across UI / CLI / Database
    -- layers" — and then the line under it duplicated the number anyway, and got
    -- it wrong: the fallback wrote y = -180 where defaults/Profile.lua ships
    -- y = +120. 300 px apart and opposite in sign, so a fallback that fired would
    -- have parked the grid below screen center instead of above it.
    --
    -- The branch cannot be reached in a shipping install — defaults/Profile.lua is
    -- a TOC-loaded file, so NS.DEFAULT_PROFILE is always there — which is exactly
    -- why nothing caught the wrong number for as long as it sat there. Taking the
    -- table away by hand is the only way to pin the contract. The right answer for
    -- a reset with no defaults to reset TO is to do nothing at all: leave the
    -- stored anchor where the user dragged it and publish nothing.
    local inst = T.load(true)
    local NS = inst.NS
    local Helpers = NS.Settings.Helpers

    NS.db.profile.units.target.anchors.icons =
        { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 400, y = -300 }
    NS.DEFAULT_PROFILE = nil

    local fired = false
    local busTarget = NS.NewBusTarget()
    busTarget:RegisterMessage(T.NS.MSG.CONFIG_CHANGED, function() fired = true end)
    Helpers.ResetIconPosition()
    busTarget:UnregisterMessage(T.NS.MSG.CONFIG_CHANGED)

    local a = NS.db.profile.units.target.anchors.icons
    assertEqual(a.point, "TOPLEFT", "no defaults tree, no write: the dragged point survives")
    assertEqual(a.x, 400, "no defaults tree, no write: the dragged x survives")
    assertEqual(a.y, -300, "no defaults tree, no write: the dragged y survives, and is not -180")
    assertTrue(not fired, "and nothing is published, because nothing changed")
end)

-- ---------------------------------------------------------------------------
-- Bulk resets (debug-logging-§10): ONE [Set] line per act, never one per row
-- ---------------------------------------------------------------------------

--- Every [Set]-tagged console line, read after the debounce has fired, because
--- a per-row line is a debounced one and would otherwise be missed.
local function setLines(inst)
    inst.mocks.__flushTimers()
    local out = {}
    for line in (inst.NS.DebugLog:CopyText() .. "\n"):gmatch("([^\n]*)\n") do
        if line:find("[Set]", 1, true) then out[#out + 1] = line end
    end
    return out
end

local function debugOn(inst)
    inst.mocks.__flushTimers()
    inst.NS.State.debug = true
    inst.NS.DebugLog:Clear()
end

--- Move exactly `n` of the profile's boolean rows off their default through the
--- raw seam, before the console is watched. A profile reset's count is the rows
--- whose stored value it changes, so these are the rows it should report.
local function dirtyRows(NS, n)
    local k = 0
    for _, def in ipairs(NS.Settings.Schema) do
        if k < n and def.type == "bool" and def.path and not def.sessionOnly and def.panel ~= "profiles" then
            NS.Settings.Store.Set(def.path, not def.default)
            k = k + 1
        end
    end
    assertEqual(k, n, "sanity: the schema has " .. n .. " boolean profile rows to move")
end

--- Every [Set] line a degraded load logs: it has no console, so NS.Debug is
--- replaced and read directly.
local function captureSet(NS)
    local set = {}
    NS.Debug = function(tag, fmt, ...)
        if tag == "Set" then set[#set + 1] = string.format(fmt, ...) end
    end
    return set
end

--- Move up to two of `page`'s boolean rows off their default through the raw
--- seam, before the console is watched. Returns how many it moved.
local function dirty(H, page)
    local k = 0
    for _, def in ipairs(H.SchemaForPanel(page)) do
        if k < 2 and def.type == "bool" and not def.sessionOnly then
            H.SetAndRefresh(def.path, not def.default)
            k = k + 1
        end
    end
    return k
end

-- The four schema pages whose Defaults button is LibKa0s' RestoreDefaults, and
-- the rows each one walks. General's 25 include sim.stepDelay (R3-SIM-KC), the session Sim mode row (R6-SIM), the Window tab's three fade rows (LibKa0s#98) and Tool window scale (LibKa0s#167) and the eight skin.* rows, which the walk passes
-- over (the seam's resetExempt, settings/SchemaSetup.lua). The three HUD pages count the "Use the
-- skin's ..." companions: castbar 13 per unit (5 KC-03, 8 FS-KC-FLIP), icons 7 (2, 5), label 3 (1, 2).
-- The 2026-12-24 settings coverage run (PIL-BLD-KC) added 15 icon rows per unit (SC-1, SC-2, SC-4,
-- SC-7, SC-27, SC-31), then 2 more (SC-5's grid position), and 6 cast bar rows per unit (SC-3,
-- SC-5's free bar position, SC-9, SC-26). The settings rework of the same day added Unit visibility
-- to icons (one a unit, SC-8) and Frame strata to general (SC-6).
for _, case in ipairs({ { "castbar", 148 }, { "icons", 180 }, { "label", 38 }, { "general", 25 } }) do
    local page, rows = case[1], case[2]
    test("the " .. page .. " page's Defaults logs ONE [Set] reset line counting the rows it changed",
    function()
        -- red under: a descriptor with no bulkBegin/bulkEnd, where every row the
        -- page resets logs its own [Set] <path> = <value> line; or a line that
        -- carries the library's count, every row walked (debug-logging-§10's N is
        -- the rows the act actually changed).
        local inst = T.load(true, true)
        local H = inst.NS.Settings.Helpers
        assertEqual(#H.SchemaForPanel(page), rows, "sanity: the " .. page .. " page walks " .. rows .. " rows")
        local moved = dirty(H, page)
        assertTrue(moved > 0, "sanity: the " .. page .. " page has a boolean row to move")
        debugOn(inst)
        H.RestoreDefaults(page)
        local lines = setLines(inst)
        inst.NS.State.debug = false
        assertEqual(#lines, 1, "one line for the whole page: " .. table.concat(lines, " | "))
        assertTrue(lines[1]:find("[Set] reset " .. page .. ": " .. moved .. " rows", 1, true) ~= nil,
            "it names the act, the page and the rows it changed (" .. moved .. "): " .. lines[1])
    end)
end

test("a Defaults on a page already at its defaults logs 0 rows, and no per-row line", function()
    -- The line is kept at N = 0 rather than dropped, so the press is still on
    -- the record.
    local inst = T.load(true, true)
    local H = inst.NS.Settings.Helpers
    debugOn(inst)
    H.RestoreDefaults("castbar")
    local lines = setLines(inst)
    inst.NS.State.debug = false
    assertEqual(#lines, 1, "one line for the whole page: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset castbar: 0 rows", 1, true) ~= nil,
        "110 rows walked, none changed: " .. lines[1])
end)

test("nested bulk acts log ONE line, the outermost's, with every level's rows", function()
    -- red under: each level logging as it closes, or the outer line counting
    -- only its own writes.
    local inst = T.load(true, true)
    local NS = inst.NS
    local H = NS.Settings.Helpers
    local S = NS.Settings.Store
    local moved = dirty(H, "general") + dirty(H, "label")
    debugOn(inst)
    S.BulkBegin("reset", "all")
    H.RestoreDefaults("general")
    H.RestoreDefaults("label")
    S.BulkEnd("reset", "all", 0, nil, { profileReset = false })
    local lines = setLines(inst)
    assertEqual(#lines, 1, "one line for the whole act: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset all: " .. moved .. " rows", 1, true) ~= nil,
        "the outer act's line, with both pages' rows (" .. moved .. "): " .. lines[1])

    -- A level that reset the whole profile silences the act: the profile
    -- handler's line is the only one.
    NS.DebugLog:Clear()
    S.BulkBegin("reset", "outer")
    H.ResetAll()
    S.BulkEnd("reset", "outer", 0, nil, { profileReset = false })
    lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 1, "one line for the whole act: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset profile 'Default' to defaults", 1, true) ~= nil,
        "and it is the handler's: " .. lines[1])
end)

test("the per-row [Set] line comes back after a Defaults, even one whose row raised", function()
    -- red under: a mute that is not released at bulkEnd, or released only when
    -- the walk returns normally.
    local inst = T.load(true, true)
    local NS = inst.NS
    local H = NS.Settings.Helpers
    local S = NS.Settings.Store
    debugOn(inst)
    H.RestoreDefaults("general")
    S.Set("locked", false)
    local lines = setLines(inst)
    assertEqual(#lines, 2, "the reset's line, then the single write's: " .. table.concat(lines, " | "))
    assertTrue(lines[2]:find("[Set] locked = false", 1, true) ~= nil, "a write after the reset logs: " .. lines[2])

    -- The page's first row reacts by raising. Its value is already at its
    -- default, so the write that landed before the raise moved nothing.
    NS.DebugLog:Clear()
    local first = H.SchemaForPanel("general")[1]
    local real = first.onChange
    first.onChange = function() error("boom", 0) end
    local ok, err = pcall(H.RestoreDefaults, "general")
    first.onChange = real
    assertTrue(not ok and err == "boom", "the row's error reaches the caller unchanged: " .. tostring(err))
    S.Set("locked", true)
    lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 2, "the aborted reset's line, then the write's: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset general: 0 rows (stopped by an error)", 1, true) ~= nil,
        "the aborted reset counts only what it wrote, and says it stopped: " .. lines[1])
    assertTrue(lines[2]:find("[Set] locked = true", 1, true) ~= nil, "and the mute did not stick: " .. lines[2])
end)

test("Reset all logs ONE line in total, the profile handler's, counting the rows it changed", function()
    -- red under: OnProfileReset worded as a switch, a sessionOnly row's own
    -- [Set] line, a bulkEnd that adds "[Set] reset all: N rows" beside it, or a
    -- count that is the schema's size (every row the profile stores) rather than
    -- the rows not at their default just before the reset.
    local inst = T.load(true, true)
    local NS = inst.NS
    local H = NS.Settings.Helpers
    debugOn(inst)
    H.ResetAll()
    local lines = setLines(inst)
    assertEqual(#lines, 1, "one line for the whole reset: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset profile 'Default' to defaults (0 rows)", 1, true) ~= nil,
        "a profile already at its defaults changes no row: " .. lines[1])
    assertTrue(not NS.DebugLog:FindLine("[Profile] switched"), "a reset is not reported as a switch")

    dirtyRows(NS, 3)
    debugOn(inst)
    H.ResetAll()
    lines = setLines(inst)
    assertEqual(#lines, 1, "one line for the whole reset: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset profile 'Default' to defaults (3 rows)", 1, true) ~= nil,
        "three rows off their default, three rows reset: " .. lines[1])

    NS.Settings.Store.Set("locked", false)
    lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 2, "and the mute is released afterwards: " .. table.concat(lines, " | "))
end)

-- RE-PINNED AT THE SCHEMA ADOPTION (LibKa0s-Schema-1.0's adoption notes, "The
-- degraded build's debug lines"). A library-less load runs the host's
-- degradation stub (settings/SchemaSetup.lua), which is WRITE-COMPLETING and
-- LOG-SILENT: it writes no per-write `[Set]` line, no bracket line and no reset
-- count. Those lines were never visible on that load anyway -- the degraded
-- DebugLog stub discards them. What stays pinned is what a player can observe:
-- the writes landed, and the profile handler's own line still says what happened.

test("with LibKa0s absent, Reset all logs only the profile handler's line, with no count", function()
    -- The degraded stub walks the sessionOnly rows itself and then resets the
    -- profile. red under: the handler's line worded as a switch, or the stub
    -- inventing a count it never took.
    local inst = T.load(true, false, nil, { libFiles = {} })
    local NS = inst.NS
    local set = captureSet(NS)
    inst.mocks.__flushTimers()
    dirtyRows(NS, 3)
    NS.State.debug = true
    NS.Settings.Helpers.RestoreAllDefaults()
    inst.mocks.__flushTimers()
    NS.Settings.Store.Set("locked", false)
    inst.mocks.__flushTimers()
    NS.State.debug = false
    assertEqual(#set, 1, "the handler's line alone: " .. table.concat(set, " | "))
    assertEqual(set[1], "reset profile 'Default' to defaults", "worded by the event, uncounted")
    assertEqual(NS.db.profile.locked, false, "and the write after it landed, through writeThrough")
end)

test("with LibKa0s absent, a Reset all that reset no profile still closes its bracket", function()
    -- red under: a stub bracket that stays open when the reset raises, which
    -- would leave every later sweep believing it is inside one.
    local inst = T.load(true, false, nil, { libFiles = {} })
    local NS = inst.NS
    local H = NS.Settings.Helpers
    local S = NS.Settings.Store
    local set = captureSet(NS)
    inst.mocks.__flushTimers()
    NS.State.debug = true
    local real = NS.db.ResetProfile
    NS.db.ResetProfile = nil
    H.RestoreAllDefaults()
    inst.mocks.__flushTimers()
    assertEqual(#set, 0, "no handler ran, and the stub has no line of its own: " .. table.concat(set, " | "))
    assertTrue(not S.InBulk(), "the bracket closed")

    NS.db.ResetProfile = function() error("boom", 0) end
    local ok, err = pcall(H.RestoreAllDefaults)
    NS.db.ResetProfile = real
    assertTrue(not ok and err == "boom", "the reset's error reaches the caller unchanged: " .. tostring(err))
    assertTrue(not S.InBulk(), "the bracket closed on the error path too")
    S.Set("locked", true)
    inst.mocks.__flushTimers()
    NS.State.debug = false
    assertEqual(#set, 0, "still silent: " .. table.concat(set, " | "))
    assertEqual(NS.db.profile.locked, true, "and a write after it landed")
end)

test("a profile reset driven straight at the db logs its one line with no count", function()
    -- AceDBOptions' Reset Profile button and a `/run` call db:ResetProfile()
    -- directly, so nothing counted the rows before the profile was replaced.
    -- red under: the handler printing the schema's size as the count.
    local inst = T.load(true, true)
    local NS = inst.NS
    dirtyRows(NS, 3)
    debugOn(inst)
    NS.db:ResetProfile()
    local lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 1, "one line for the reset: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset profile 'Default' to defaults", 1, true) ~= nil,
        "worded by the event: " .. lines[1])
    assertTrue(not lines[1]:find("rows", 1, true), "and no count, since none was taken: " .. lines[1])
end)

test("a count taken for a reset that raised does not leak into the next reset", function()
    -- red under: a stash cleared only by the handler, which a reset that raised
    -- before firing OnProfileReset never reached.
    local inst = T.load(true, true)
    local NS = inst.NS
    local H = NS.Settings.Helpers
    dirtyRows(NS, 3)
    debugOn(inst)
    local real = NS.db.ResetProfile
    NS.db.ResetProfile = function() error("boom", 0) end
    local ok, err = pcall(H.ResetAll)
    NS.db.ResetProfile = real
    assertTrue(not ok and err == "boom", "the reset's error reaches the caller unchanged: " .. tostring(err))
    local lines = setLines(inst)
    assertEqual(#lines, 1, "the failed act logs once: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset all: 0 rows (stopped by an error)", 1, true) ~= nil,
        "no handler ran, so the bracket logs, marked: " .. lines[1])

    NS.DebugLog:Clear()
    NS.db:ResetProfile()
    lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 1, "one line for the direct reset: " .. table.concat(lines, " | "))
    assertTrue(not lines[1]:find("rows", 1, true), "the failed reset's count is gone: " .. lines[1])
end)

test("a profile copy logs one [Set] copied line and announces the profile that is active", function()
    -- AceDB's OnProfileCopied hands the SOURCE profile as its third argument.
    -- red under: the one handler wording every event as a switch, and passing
    -- that source name on as the newly active profile's key.
    local inst = T.load(true, true)
    local NS = inst.NS
    debugOn(inst)
    local announced
    local bus = NS.NewBusTarget()
    bus:RegisterMessage(T.NS.MSG.PROFILE_CHANGED, function(_, payload)
        announced = payload and payload.newProfileKey
    end)
    NS.Database:OnProfileChanged("OnProfileCopied", NS.db, "Main")
    bus:UnregisterMessage(T.NS.MSG.PROFILE_CHANGED)
    local lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 1, "one line for the copy: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] copied profile 'Main' \226\134\146 'Default'", 1, true) ~= nil,
        "it names both profiles: " .. lines[1])
    assertTrue(not NS.DebugLog:FindLine("[Profile] switched"), "a copy is not reported as a switch")
    assertEqual(announced, "Default", "the copy made no other profile active")
end)

test("the schema CLI's resetall, handed the same bracket, logs one [Set] reset all line", function()
    -- Nothing in KickCD routes to Sl:CliResetAll (`/kcd resetall` is a host verb
    -- that reaches the Options walk), but the Slash descriptor takes the same
    -- pair, so a future route cannot bring the per-row lines back.
    local inst = T.load(true, true)
    local NS = inst.NS
    local S = NS.Settings.Store
    S.Set("locked", not S.FindRow("locked").default)
    debugOn(inst)
    NS.Slash.cli:CliResetAll()
    local lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 1, "one line for the whole walk: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] reset all: 1 rows", 1, true) ~= nil,
        "act, scope and the one row it changed: " .. lines[1])
end)

test("a write still pending when an act opens logs BEFORE the act's line, with its own value", function()
    -- red under: the debounced line firing after the act's synchronous one, so
    -- the log reads the act first and then a value the act already replaced.
    local inst = T.load(true, true)
    local NS = inst.NS
    local H = NS.Settings.Helpers
    local S = NS.Settings.Store
    local def = S.FindRow("locked")
    debugOn(inst)
    S.Set("locked", not def.default)
    H.RestoreDefaults("general")
    local lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 2, "the write's line, then the act's: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] locked = " .. tostring(not def.default), 1, true) ~= nil,
        "the write comes first, with the value it wrote: " .. lines[1])
    assertTrue(lines[2]:find("[Set] reset general: 1 rows", 1, true) ~= nil,
        "then the act, which changed that row back: " .. lines[2])
end)

test("a bulk copy that raises logs its one line once, marked, releases the mute and re-raises", function()
    -- A SetMany with `act` is one bracket. Every entry is stored before any
    -- onChange runs, so a raising reaction cannot leave the batch half-written:
    -- both rows land and both count. red under: a batch that logs only after its
    -- reactions returned, so a raising one lost the act's line entirely.
    local inst = T.load(true, true)
    local NS = inst.NS
    local S = NS.Settings.Store
    local def = S.FindRow("locked")
    local vis = S.FindRow("visibility")
    debugOn(inst)
    local real = vis.onChange
    vis.onChange = function() error("boom", 0) end
    local ok, err = pcall(S.SetMany,
        { { path = "locked", value = not def.default }, { path = "visibility", value = "always" } },
        { act = "copy", scope = "test" })
    vis.onChange = real
    assertTrue(not ok and err == "boom", "the row's error reaches the caller unchanged: " .. tostring(err))
    assertEqual(S.Get("visibility"), "always", "the batch stored every entry before reacting")
    S.Set("locked", def.default)
    local lines = setLines(inst)
    NS.State.debug = false
    assertEqual(#lines, 2, "the act's line, then the write's: " .. table.concat(lines, " | "))
    assertTrue(lines[1]:find("[Set] copy test: 2 rows (stopped by an error)", 1, true) ~= nil,
        "both rows it wrote, and that it stopped: " .. lines[1])
    assertTrue(lines[2]:find("[Set] locked = " .. tostring(def.default), 1, true) ~= nil,
        "and the mute did not stick: " .. lines[2])
end)
