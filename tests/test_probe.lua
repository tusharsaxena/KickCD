-- tests/test_probe.lua -- `/kcd debug probe start|stop|status|clear` (the WoW Forever port, MKF-KC-16;
-- Ka0sAddonsCommonTasks docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT, the design's "Probe verbs";
-- LootHistory's modules/Probe.lua is the precedent, 2026-11-22 rulings R3 and R4).
--
-- While started, modules/Probe.lua records the client facts the port's safe defaults rest on into
-- ONE capped table, db.global.probe, stamped with the client and its build: a `start` entry of
-- facts read once, then an entry per watched event. docs/forever-probes.md maps each kind to the
-- probe it answers. Every case builds its own instance: the probe's state is per load.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

--- A Forever instance whose player is `classFile`, knowing `ids`; chat captured on `inst.lines`.
local function forever(classFile, ids, mutate)
    local inst = T.load(true, true, function(m)
        m.__setForeverClass(classFile or "ROGUE")
        m.__learn(ids or {})
        if mutate then mutate(m) end
    end, { world = "forever" })
    inst.lines = {}
    inst.NS.Util.print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        inst.lines[#inst.lines + 1] = table.concat(parts, " ")
    end
    return inst
end

local function slash(inst, line) inst.NS:OnSlashCommand(line) end
local function store(inst) return inst.NS.db.global.probe end
local function last(inst) local s = store(inst); return s.entries[#s.entries] end

local function target(inst) return inst.NS.Probe._state.target end

--- Fire `event` at the probe's private AceEvent target, as AceEvent would: the handler it holds.
local function fire(inst, event, ...)
    local f = target(inst)
    local handler = f and f.__events[event]
    assertTrue(type(handler) == "function", event .. " is not registered on the probe's target")
    handler(event, ...)
end

-- ── the verbs ───────────────────────────────────────────────────────────────

test("Probe: a bare probe and `status` answer one line, stopped and empty before a start", function()
    local inst = forever()
    slash(inst, "debug probe")
    slash(inst, "debug probe status")
    assertEqual(inst.lines[1], "probe: stopped, 0 entries (cap 500)")
    assertEqual(inst.lines[2], inst.lines[1])
    assertNil(store(inst), "a status makes no record")
end)

test("Probe: start stamps the client, its build and the addon, and writes a start entry", function()
    local inst = forever()
    slash(inst, "debug probe start")
    local s = store(inst)
    assertTrue(s ~= nil, "the record is db.global.probe")
    assertEqual(s.client, "forever")
    assertTrue(s.version ~= nil and s.build ~= nil, "the client's version and build")
    assertTrue(s.addonVersion ~= nil, "the addon's version")
    assertEqual(#s.entries, 1)
    assertEqual(s.entries[1].kind, "start")
    for _, part in ipairs({ "rules", "gcd", "deprecation", "classes", "spec", "ranks", "runes", "feral",
        "spells", "secrets", "viewer" }) do
        assertTrue(s.entries[1][part] ~= nil, "the start entry records " .. part)
    end
    assertTrue(inst.NS.Probe.IsRunning())
    assertTrue(inst.lines[1]:find("probe started", 1, true) ~= nil, tostring(inst.lines[1]))
end)

test("Probe: the start entry records each rank's answers and the rank the resolver picks", function()
    -- U15: whether a superseded rank stays known. Kick ranks 1 and 2 learned.
    local inst = forever("ROGUE", { 1766, 1767 })
    slash(inst, "debug probe start")
    local kick = store(inst).entries[1].ranks[1766]
    assertTrue(kick ~= nil, "the Kick family is recorded")
    assertEqual(kick.resolved, 1767, "the highest known rank")
    assertEqual(kick.ranks[1].id, 1766); assertEqual(kick.ranks[1].known, true)
    assertEqual(kick.ranks[3].id, 1768); assertEqual(kick.ranks[3].known, false)
end)

test("Probe: the start entry says whether the global cooldown spell answers", function()
    local inst = forever()
    slash(inst, "debug probe start")
    assertEqual(store(inst).entries[1].gcd.answers, false, "61304 has no row on WoW Forever")
end)

test("Probe: stop unregisters every event and stamps the record; start again resumes it", function()
    local inst = forever()
    slash(inst, "debug probe start")
    local f = target(inst)
    assertTrue(next(f.__events) ~= nil, "the probe registers while running")
    slash(inst, "debug probe stop")
    assertNil(next(f.__events), "nothing stays registered")
    assertFalse(inst.NS.Probe.IsRunning())
    assertTrue(store(inst).stopped ~= nil)
    assertEqual(last(inst).kind, "stop")
    slash(inst, "debug probe start")
    assertEqual(last(inst).kind, "start", "a second start appends to the same record")
end)

test("Probe: clear drops the record; while running a fresh, stamped one goes on", function()
    local inst = forever()
    slash(inst, "debug probe start")
    slash(inst, "debug probe clear")
    local s = store(inst)
    assertTrue(s ~= nil and #s.entries == 0, "a fresh record while running")
    assertEqual(s.client, "forever")
    slash(inst, "debug probe stop")
    slash(inst, "debug probe clear")
    assertNil(store(inst), "stopped, the record is gone")
end)

test("Probe: an unknown word prints the usage line", function()
    local inst = forever()
    slash(inst, "debug probe nope")
    assertEqual(inst.lines[1], "usage: /kcd probe start, stop, status or clear")
end)

test("Probe: its chat lines are read through NS.L (KCD-15)", function()
    -- red under: a probe line printed as an English literal (enUS's L returns the key, so only an
    -- override tells the two apart)
    local usage, status = "usage: /kcd probe start, stop, status or clear", "probe: stopped, %d entries (cap %d)"
    local inst = T.load(true, true, function(m) m.__setForeverClass("ROGUE") end, { world = "forever",
        afterFile = { ["locales/enUS.lua"] = function(NS)
            NS.L[usage] = "<usage>"
            NS.L[status] = "<stopped %d/%d>"
        end } })
    local lines = {}
    inst.NS.Util.print = function(line) lines[#lines + 1] = tostring(line) end
    inst.NS:OnSlashCommand("probe nope")
    inst.NS:OnSlashCommand("probe status")
    assertEqual(lines[1], "<usage>")
    assertEqual(lines[2], "<stopped 0/500>")
end)

test("Probe: `/kcd probe` is a top-level verb and `debug probe` its alias, the same line each", function()
    -- slash-commands-§2 (Reserved sub-verbs, `probe`), KCD-7: the verb sits in NS.COMMANDS, and
    -- `/kcd debug probe` stays as the alias it has been since MKF-KC-16.
    -- red under: drop the `probe` row from core/KickCD.lua's COMMANDS
    local inst = forever()
    slash(inst, "probe status")
    slash(inst, "debug probe status")
    assertEqual(#inst.lines, 2, table.concat(inst.lines, " / "))
    assertEqual(inst.lines[1], "probe: stopped, 0 entries (cap 500)")
    assertEqual(inst.lines[2], inst.lines[1], "the alias answers the same line")
    slash(inst, "probe start")
    assertTrue(inst.NS.Probe.IsRunning(), "`/kcd probe start` starts the probe")
    local found = false
    for _, row in ipairs(inst.NS.COMMANDS) do if row[1] == "probe" then found = true end end
    assertTrue(found, "`probe` is a row of NS.COMMANDS, so `/kcd help` lists it")
end)

test("Probe: the `/kcd debug` list names the probe", function()
    local inst = forever()
    slash(inst, "debug nope")
    assertTrue(table.concat(inst.lines, "\n"):find("probe", 1, true) ~= nil)
end)

-- ── the casts (U14: the flag a target's cast carries) ───────────────────────

local function casting(flag)
    return function(m)
        m.UnitExists = function() return true end
        m.UnitCastingInfo = function(unit)
            if unit ~= "target" then return nil end
            return "Shadow Bolt", "", 136197, 1000, 3000, false, 7, m.__flag, 686
        end
        m.__flag = flag
    end
end

test("Probe: a target's cast records whether its flag is nil, plain or secret", function()
    local inst = forever("ROGUE", {}, casting(nil))
    slash(inst, "debug probe start")
    fire(inst, "UNIT_SPELLCAST_START", "target", "Cast-1", 686)
    local e = last(inst)
    assertEqual(e.kind, "cast"); assertEqual(e.unit, "target"); assertEqual(e.spellID, 686)
    assertEqual(e.flag, "nil", "a plain nil is the fact the nil guard rests on")
    inst.mocks.__flag = false
    fire(inst, "UNIT_SPELLCAST_START", "target", "Cast-2", 686)
    assertEqual(last(inst).flag, false)
    inst.mocks.__flag = T.secret(true)
    fire(inst, "UNIT_SPELLCAST_START", "target", "Cast-3", 686)
    assertEqual(last(inst).flag, inst.NS.SECRET, "a secret is never stored")
end)

test("Probe: a cast on a unit the addon does not track is not recorded", function()
    local inst = forever("ROGUE", {}, casting(nil))
    slash(inst, "debug probe start")
    local n = #store(inst).entries
    fire(inst, "UNIT_SPELLCAST_START", "party1", "Cast-1", 686)
    assertEqual(#store(inst).entries, n)
end)

-- ── the form, the spellbook, combat ─────────────────────────────────────────

test("Probe: a form change records the form and Feral Charge's override (U16)", function()
    local inst = forever("DRUID", { 1238122 }, function(m)
        m.GetShapeshiftFormID = function() return 5 end
        m.C_Spell.GetOverrideSpell = function(id) return id == 1238122 and 16979 or id end
    end)
    slash(inst, "debug probe start")
    fire(inst, "UPDATE_SHAPESHIFT_FORM")
    local e = last(inst)
    assertEqual(e.kind, "form")
    assertEqual(e.feral.form, 5)
    assertEqual(e.feral.override, 16979)
    assertEqual(e.feral.inBook, true)
end)

test("Probe: a spellbook change is recorded only when its answers changed (U17)", function()
    local inst = forever("WARLOCK", {})
    slash(inst, "debug probe start")
    fire(inst, "SPELLS_CHANGED")
    local n = #store(inst).entries
    assertEqual(last(inst).kind, "spellbook")
    fire(inst, "SPELLS_CHANGED")
    assertEqual(#store(inst).entries, n, "the same answers twice are one entry")
    inst.mocks.__learn({ 19244 }, 1)
    fire(inst, "SPELLS_CHANGED")
    assertEqual(#store(inst).entries, n + 1)
    assertEqual(last(inst).pet[19244], true, "Spell Lock on the pet's bank")
end)

test("Probe: clear forgets the last spellbook answers, so the next change records a baseline", function()
    local inst = forever("WARLOCK", {})
    slash(inst, "debug probe start")
    fire(inst, "SPELLS_CHANGED")
    slash(inst, "debug probe clear")
    fire(inst, "SPELLS_CHANGED")
    local entries = store(inst).entries
    assertEqual(#entries, 1, "one spellbook baseline in the fresh record")
    assertEqual(entries[1].kind, "spellbook")
end)

test("Probe: the spellbook signature walks every Spell Lock rank in P.SPELL_LOCK", function()
    local inst = forever("WARLOCK", {})
    local P = inst.NS.Probe
    P.SPELL_LOCK[#P.SPELL_LOCK + 1] = 424242
    slash(inst, "debug probe start")
    fire(inst, "SPELLS_CHANGED")
    local n = #store(inst).entries
    inst.mocks.__learn({ 424242 }, 1)
    fire(inst, "SPELLS_CHANGED")
    assertEqual(#store(inst).entries, n + 1, "a rank added to the list moves the signature")
end)

test("Probe: a fired after-cast read drops its handle, so the list stays bounded", function()
    local inst = forever("ROGUE", { 1766 })
    slash(inst, "debug probe start")
    for _ = 1, 50 do
        fire(inst, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1766)
        inst.mocks.__fireTimers()
    end
    assertTrue(#inst.NS.Probe._state.timers <= 1, "timers: " .. #inst.NS.Probe._state.timers)
    assertEqual(last(inst).kind, "gcd", "the read still runs")
end)

test("Probe: combat start records the tracked kick's cooldown secrecy (U20)", function()
    local inst = forever("ROGUE", { 1766 })
    slash(inst, "debug probe start")
    fire(inst, "PLAYER_REGEN_DISABLED")
    local e = last(inst)
    assertEqual(e.kind, "combat")
    assertEqual(e.kick, 1766)
    assertTrue(e.cooldown ~= nil, "the cooldown's answers")
end)

-- ── the record's guards ─────────────────────────────────────────────────────

test("Probe: past the cap the oldest entry that is not a start goes, and is counted", function()
    local inst = forever()
    local P = inst.NS.Probe
    slash(inst, "debug probe start")
    for i = 1, P.CAP + 5 do P.Record("note", { i = i }) end
    local s = store(inst)
    assertEqual(#s.entries, P.CAP)
    assertEqual(s.entries[1].kind, "start", "the start entry survives")
    assertEqual(s.dropped, 6)
    slash(inst, "debug probe status")
    assertTrue(inst.lines[#inst.lines]:find("6 dropped", 1, true) ~= nil, inst.lines[#inst.lines])
end)

test("Probe: a long string is cut, and a table or function is stored as its type", function()
    local P = forever().NS.Probe
    assertEqual(#P.plain(string.rep("x", P.TEXT_MAX + 50)), P.TEXT_MAX)
    assertEqual(P.plain({}), "<table>")
    assertEqual(P.plain(print), "<function>")
    assertEqual(P.plain(T.secret("Shadow Bolt")), forever().NS.SECRET)
end)

test("Probe: a handler that raises is recorded as an error entry, never thrown", function()
    local inst = forever()
    slash(inst, "debug probe start")
    inst.NS.Probe._handlers.UPDATE_SHAPESHIFT_FORM = function() error("boom") end
    fire(inst, "UPDATE_SHAPESHIFT_FORM")
    local e = last(inst)
    assertEqual(e.kind, "error"); assertEqual(e.event, "UPDATE_SHAPESHIFT_FORM")
    assertTrue(tostring(e.err):find("boom", 1, true) ~= nil)
end)

test("Probe: nothing is recorded while a simulation runs, and the start refuses during one", function()
    local inst = forever()
    local P = inst.NS.Probe
    local active = true
    inst.NS.Sim.IsActive = function() return active end
    local ok, why = P.Start()
    assertFalse(ok); assertEqual(why, "simulation")
    active = false
    assertTrue(P.Start())
    local n = #store(inst).entries
    active = true
    assertNil(P.Record("note", {}))
    assertEqual(#store(inst).entries, n)
end)

test("Probe: Retail records the same start entry, stamped retail", function()
    local inst = T.load(true, true, T.retailClient)
    inst.NS.Util.print = function() end
    inst.NS:OnSlashCommand("debug probe start")
    local s = inst.NS.db.global.probe
    assertEqual(s.client, "retail")
    assertEqual(s.entries[1].kind, "start")
    assertEqual(s.entries[1].gcd.answers, true, "61304 answers on Retail")
end)

test("Probe: a refused start, stop or word is one line in the log naming its guard, and none with logging off", function()
    -- debug-logging-§8: a refusal names its guard in the pasted log, as every other /kcd refusal does.
    -- red under: P.OnVerb and its verbs saying the reason in chat only
    local inst = forever()
    local log = inst.NS.DebugLog
    local function refuseAll()
        log:Clear()
        slash(inst, "probe stop")
        slash(inst, "probe start")
        slash(inst, "debug probe start")
        slash(inst, "probe nonsense")
        slash(inst, "probe stop")
    end
    log:SetEnabled(false)
    refuseAll()
    assertEqual(#log.buffer, 0, "nothing is written with logging off")
    log:SetEnabled(true)
    refuseAll()
    local said = {}
    for _, line in ipairs(log.buffer) do said[#said + 1] = tostring(line):match("%[Debug%] .*$") end
    assertEqual(#said, 3, "one line per refusal, none for a start or a stop that worked")
    assertEqual(said[1], "[Debug] /kcd probe stop refused: not running")
    assertEqual(said[2], "[Debug] /kcd probe start refused: already running")
    assertEqual(said[3], "[Debug] /kcd probe refused: unknown subcommand 'nonsense'")
    log:SetEnabled(false)
end)
