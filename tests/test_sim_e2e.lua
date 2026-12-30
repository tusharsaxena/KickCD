-- tests/test_sim_e2e.lua — KickCD#38's four scenarios, end to end on the REAL engine (KC-08).
--
-- OWNER_SCOPE B4 takes #38's scenario list as scope, each with a headless end-to-end suite. Each
-- case starts a scenario of modules/SimScenario.lua with the member NS.Sim:Start{scenario, seed}
-- (nothing plays: Sim-1.0's members arm no run), plays every step with NS.Sim:Step(), draining
-- the zero-delay ticks after each one (the Cooldowns refresh coalesces to the next frame), and
-- asserts after the named steps what the real engine produced: NS.State, Cooldowns:StateFor, the
-- cast bars' instances, the icon grids, and the handlers the deliveries reached. The clock never
-- moves past a step, so the story's cooldowns hold for the whole run. One more case plays a
-- scenario on the auto-run a typed `/kcd sim start` arms.
--
-- Every case also asserts the session's end: FINISHED printed on the last step, KickCDDB byte for
-- byte as it was before the start (H4), and no live timer once the session stops. And every
-- scenario's timeline is pure: two calls answer equal step lists and fire nothing.
--
-- The fades-live block at the end (test and sim re-look 2026-12-16, TS-1 and TS-2) plays `pull` and
-- `miss` with the fader live at 1 s, where every other case runs the kit's instant fades: the stop
-- mid-cast, the masked fade through `miss`, and the plain fade both ways through `pull`.
--
-- The client is tests/sim_support.lua's Enhancement Shaman: Wind Shear (57994) is "your kick",
-- Capacitor Totem (192058) "your CC", and Hex (51514) is a further on-GCD spell. Every case builds
-- its own environment (tests/sim_support.lua says why). The story here is Retail's, so every case
-- pins the Retail client and runs the same on both kit profiles; WoW Forever's story (its party,
-- enemies, boss and off-GCD rule) is tests/test_sim_clients.lua's (MKF-KC-15).

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local S = dofile(T.root .. "/tests/sim_support.lua")

local KICK, CC = S.KICK, S.CC

--- Deep equality of two plain tables (SavedVariables and step shapes: no cycles).
local function deepEqual(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not deepEqual(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function canceled(t) return t.cancelled or (t.timer and t.timer.cancelled) end

--- The timers still live on the kit's queue, after the stop's zero-delay re-sync has drained and one
--- tick of the grid's shared 0.1 s cooldown ticker has passed: that ticker is the engine's own and
--- cancels itself lazily on the first fire that finds no icon cooling (modules/IconGrid_Ticker.lua),
--- so a live timer after it is one the session left behind, or an icon still cooling on real data.
local function liveTimers(env)
    env.advance(0)
    env.advance(0.2)
    local mocks = env.mocks
    local n = 0
    for _, t in ipairs(mocks.__timers) do if not canceled(t) then n = n + 1 end end
    return n
end

--- A fresh, locked environment with the clock off zero, NS.DeliverEvent spied (the real dispatch
--- still runs) and NS.Util.print captured. ctx = { env, NS, L, events, lines, delivered(event[, unit]),
--- said(line), bar(unit), grid(unit), state(id), spy(target, method) -> calls }.
local function fresh(profile)
    local env = S.load({ client = "retail" })
    env.advance(100)
    local NS = env.NS
    NS.db.profile.locked = true
    for k, v in pairs(profile or {}) do NS.db.profile[k] = v end
    local ctx = { env = env, NS = NS, L = NS.L, events = {}, lines = {} }
    local realDeliver = NS.DeliverEvent
    NS.DeliverEvent = function(event, ...)
        local rec = { event = event, unit = (...) }
        ctx.events[#ctx.events + 1] = rec
        rec.handlers = realDeliver(event, ...)
        return rec.handlers
    end
    NS.Util.print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        ctx.lines[#ctx.lines + 1] = table.concat(parts, " ")
    end
    function ctx.delivered(event, unit, from)
        for i = from or 1, #ctx.events do
            local e = ctx.events[i]
            if e.event == event and (unit == nil or e.unit == unit) then return e end
        end
        return nil
    end
    function ctx.said(line)
        for _, l in ipairs(ctx.lines) do if l == line then return true end end
        return false
    end
    function ctx.simLine(fmt, ...) return NS.L["[sim] %s"]:format(NS.L[fmt]:format(...)) end
    function ctx.bar(unit) return NS:GetModule("Castbar"):GetInstance(unit) end
    function ctx.grid(unit) return NS:GetModule("IconGrid"):GetGridFrame(unit) end
    function ctx.state(id) return NS:GetModule("Cooldowns"):StateFor(id) end
    ctx.spies = {}
    function ctx.spy(target, method)
        local calls, real = {}, target[method]
        ctx.spies[#ctx.spies + 1] = calls
        target[method] = function(...)
            calls[#calls + 1] = { select(2, ...) }
            return real(...)
        end
        return calls
    end
    return ctx
end

--- The library's FINISHED line, as the host prints it.
local function finishedLine(ctx)
    local lib = ctx.env.mocks.LibStub("LibKa0s-Sim-1.0")
    return lib.STRINGS.FINISHED:format("/kcd sim")
end

--- The scenario's step list, from its own timeline (what the panel previews while idle).
local function timelineOf(ctx, name)
    local def = ctx.NS.SimHost.SCENARIOS.defs[name]
    return def.timeline(def, { scenario = name, seed = 0 })
end

--- Index of the first step of `kind` (the `nth` one) in `steps`, so a check names its step.
local function nth(steps, kind, n)
    local seen = 0
    for i, s in ipairs(steps) do
        if s.kind == kind then
            seen = seen + 1
            if seen == (n or 1) then return i end
        end
    end
    error("no step " .. kind .. " #" .. tostring(n or 1))
end

--- Play scenario `name` step by step. `checks(steps)` answers { [index] = fn(ctx, step, from, mark) },
--- where `from` is the first event index the step delivered and `mark` maps each ctx.spy call
--- list to its length before the step, so `#calls > mark[calls]` means the step itself reached
--- the spied method. Then the session's end: FINISHED,
--- the stop, KickCDDB unchanged, no live timer.
local function play(ctx, name, checks)
    local NS, env = ctx.NS, ctx.env
    local before = env.snapshotDB()
    local ok, line = NS.Sim:Start{ scenario = name, seed = 0 }
    assertTrue(ok, name .. " did not start: " .. tostring(line))
    env.advance(0)
    local steps = NS.Sim:Steps()
    assertTrue(#steps > 0, name .. " has no steps")
    local byIndex = checks(steps)
    for i = 1, #steps do
        local from = #ctx.events + 1
        local mark = {}
        for _, calls in ipairs(ctx.spies) do mark[calls] = #calls end
        local played = NS.Sim:Step()
        assertTrue(played ~= nil, ("%s step %d did not play"):format(name, i))
        env.advance(0)
        assertTrue(played.detail ~= nil, ("%s step %d has no detail"):format(name, i))
        if byIndex[i] then byIndex[i](ctx, played, from, mark) end
    end
    assertEqual(ctx.lines[#ctx.lines], finishedLine(ctx), name .. ": FINISHED is the last line")
    NS.Sim:Stop()
    env.advance(0)
    assertFalse(NS.Sim:IsActive())
    assertTrue(deepEqual(before, env.snapshotDB()), name .. ": the session changed KickCDDB")
    assertEqual(liveTimers(env), 0, name .. ": a timer outlived the session")
end

-- ── the module ──────────────────────────────────────────────────────────────

test("SimScenario: the four #38 scenarios, `item` and `friend` fill NS.SimHost.SCENARIOS in order, each labeled", function()
    local ctx = fresh()
    local NS = ctx.NS
    local sc = NS.SimHost.SCENARIOS
    assertEqual(table.concat(sc.names, ","), "pull,boss,miss,leave,item,friend")
    assertEqual(sc.defs.pull.label, NS.L["Mythic+ pull, several kickers"])
    assertEqual(sc.defs.boss.label, NS.L["Boss kick rotation"])
    assertEqual(sc.defs.miss.label, NS.L["Kick on cooldown, uninterruptible cast"])
    assertEqual(sc.defs.leave.label, NS.L["Party member leaves mid-pull"])
    assertEqual(sc.defs.item.label, NS.L["Your item beside your kick"])
    assertEqual(sc.defs.friend.label, NS.L["A friendly caster, then a kick you cannot use"])
    -- Re-pinned at AD-87-KC: the party is four of the library's sample characters (below), each
    -- with its class's kick.
    local P = NS.SimScenario.PARTY
    assertEqual(P.samplehunter.spell, 147362); assertEqual(P.mockflame.spell, 2139)
    assertEqual(P.sampleblade.spell, 96231); assertEqual(P.mockshield.spell, 6552)
    for _, key in ipairs({ "casterA", "casterB", "boss" }) do
        local e = NS.SimScenario.ENEMIES[key]
        assertTrue(type(e.name) == "string" and type(e.cast) == "number" and type(e.channel) == "number", key)
    end
end)

-- ── the party is the collection's sample characters (AD-87-KC, LibKa0s#87) ──────────────────
--
-- preview-mode, *Sample characters*: a simulator's made-up people follow the naming convention
-- (Sample/Mock names, never localized) and are read from LibKa0s-Sim-1.0's Sim.Sample(client), and
-- only from there: no copy of the library's rows (FB2-KC-01, LibKa0s#104), so the party is empty
-- when the library is absent, as the sim itself is refused then.

local PARTY_KEYS = { "samplehunter", "sampleblade", "mockflame", "mockshield" }

--- The library's sample row named `name` for the running client, read on `ctx`'s instance.
local function sampleRow(ctx, name)
    for _, row in ipairs(ctx.env.mocks.LibStub("LibKa0s-Sim-1.0").Sample()) do
        if row.name == name then return row end
    end
end

test("SimScenario: each party member is a library sample character, its name never localized", function()
    -- red under: the lore party (Thrall, Jaina, Uther, Valeera) through NS.L
    local ctx = fresh()
    local NS = ctx.NS
    local P = NS.SimScenario.PARTY
    local n = 0
    for key, row in pairs(P) do
        n = n + 1
        local sample = sampleRow(ctx, row.name)
        assertTrue(sample ~= nil, key .. ": " .. tostring(row.name) .. " is not one of Sim.Sample()'s characters")
        assertEqual(key, row.name:lower(), key .. ": the key is the sample's name")
        assertEqual(row.class, sample.classFile, key .. " class")
        assertEqual(row.specID, sample.specID, key .. " specID")
        assertEqual(row.spec, sample.spec, key .. " spec (English data)")
        assertTrue(row.name:match("^Sample%l+$") or row.name:match("^Mock%l+$"), key .. ": " .. row.name)
        assertNil(rawget(NS.L, row.name), key .. ": a sample name must not be a locale key")
    end
    assertEqual(n, #PARTY_KEYS)
end)

test("SimScenario: without LibKa0s the party is empty, and the load raises nothing", function()
    -- red under: a fallback copy of the library's rows kept in modules/SimScenario.lua (LibKa0s#104,
    -- decision D1: every named sample person comes from the library)
    local inst = T.load(true, true, T.retailClient, { libFiles = {} })
    assertTrue(inst.NS.SimScenario ~= nil, "modules/SimScenario.lua did not load without the library")
    assertNil(next(inst.NS.SimScenario.PARTY), "the library-absent load still names a party")
end)

test("TOC: modules/SimScenario.lua loads straight after modules/Sim.lua, under a LOAD-BEARING comment", function()
    local at
    for i, rel in ipairs(T.tocFiles) do if rel == "modules/SimScenario.lua" then at = i end end
    assertTrue(at ~= nil, "modules/SimScenario.lua is not in KickCD.toc")
    assertEqual(T.tocFiles[at - 1], "modules/Sim.lua")
    local fh = assert(io.open(T.root .. "/KickCD.toc", "r"))
    local prev, found
    for line in fh:lines() do
        line = line:gsub("\r$", "")
        if line == "modules\\SimScenario.lua" then found = prev end
        if line:sub(1, 1) == "#" then prev = prev or line else prev = nil end
    end
    fh:close()
    assertTrue(found ~= nil and found:find("^# LOAD%-BEARING") ~= nil,
        "the comment block above modules\\SimScenario.lua must open '# LOAD-BEARING'")
end)

test("SimScenario: every timeline is pure: two calls answer equal steps and fire nothing", function()
    local ctx = fresh()
    local NS = ctx.NS
    for _, name in ipairs({ "pull", "boss", "miss", "leave", "item", "friend" }) do
        local a, b = timelineOf(ctx, name), timelineOf(ctx, name)
        assertTrue(#a > 0, name .. " is empty")
        assertTrue(a ~= b and a[1] ~= b[1], name .. " shares its tables between calls")
        assertTrue(deepEqual(a, b), name .. ": two calls differ")
        for i, step in ipairs(a) do
            assertTrue(type(NS.SimDrivers.DRIVERS[step.kind]) == "function",
                ("%s step %d: no driver for %s"):format(name, i, tostring(step.kind)))
            assertTrue(type(step.label) == "string" and step.label ~= "", ("%s step %d has no label"):format(name, i))
        end
    end
    assertEqual(#ctx.events, 0, "a timeline fired an event")
    assertEqual(#ctx.lines, 0, "a timeline printed")
    assertNil(NS.SimHost.world, "a timeline built a world")
end)

test("SimScenario: the panel's idle preview lists exactly the first scenario's step labels", function()
    local ctx = fresh()
    local NS = ctx.NS
    local steps = timelineOf(ctx, "pull")
    local rows = NS.Sim:PanelRows()
    assertEqual(#rows, #steps + 2)
    for i, step in ipairs(steps) do assertEqual(rows[i + 1].label, step.label, "row " .. i) end
end)

-- ── pull: Mythic+ pull, several kickers ─────────────────────────────────────

test("Sim e2e pull: combat, both bars, your kick, the party's kicks, the CC's GCD, a death", function()
    local ctx = fresh({ visibility = "target_casting" })
    local NS = ctx.NS
    local IconGrid = NS:GetModule("IconGrid")
    local spellStates = ctx.spy(IconGrid, "OnSpellState")
    play(ctx, "pull", function(steps)
        local c = {}
        c[1] = function() assertTrue(NS.State.inCombat, "the pull did not enter combat") end
        c[nth(steps, "CastStart", 1)] = function()
            assertTrue(ctx.bar("target").current ~= nil, "the target bar shows no cast")
            assertTrue(ctx.grid("target"):IsShown(), "target_casting did not show the target grid")
        end
        c[nth(steps, "Kick", 1)] = function(_, _, _, mark)
            assertTrue(ctx.state(KICK).isActive, "your kick is not cooling")
            assertNil(ctx.bar("target").current, "the kicked cast is still on the bar")
            local kicked = false
            for k = mark[spellStates] + 1, #spellStates do
                local payload = spellStates[k][2]
                if payload and payload.spellID == KICK and payload.isActive then kicked = true end
            end
            assertTrue(kicked, "the kick's SPELL_STATE did not reach IconGrid:OnSpellState")
        end
        c[nth(steps, "CastStart", 2)] = function()
            assertTrue(ctx.bar("target").current ~= nil, "the target bar lost its cast")
            assertTrue(ctx.bar("focus").current ~= nil, "the focus bar shows no cast beside the target's")
        end
        c[nth(steps, "ChannelStart", 1)] = function()
            local cur = ctx.bar("focus").current
            assertTrue(cur ~= nil and cur.isChannel == true, "the focus bar shows no channel")
        end
        c[nth(steps, "PartyKick", 1)] = function()
            assertTrue(ctx.bar("target").current == nil or ctx.bar("focus").current ~= nil,
                "Sampleblade's kick on the target cast took the focus bar's cast with it")
        end
        c[nth(steps, "PartyKick", 2)] = function()
            assertNil(ctx.bar("focus").current, "Samplehunter's kick left the focus bar's channel running")
        end
        c[nth(steps, "PartyKick", 3)] = function()
            assertTrue(ctx.state(KICK).isActive, "your kick came back too soon")
            -- Re-pinned at AD-87-KC: the sample's name, and its spec named by the client.
            assertTrue(ctx.said(ctx.simLine("%s (%s) interrupts %s with %s.", "Mockflame",
                NS.Util.SpecDisplayName(63), NS.L["Shadowcaster"], (NS.Compat.GetSpellInfo(2139)))),
                "Mockflame's line was not printed")
        end
        c[nth(steps, "Cc")] = function()
            assertTrue(ctx.state(CC).isActive, "the CC is not cooling")
            local others = 0
            for id, st in pairs(NS:GetModule("Cooldowns").watched) do
                if id ~= KICK and id ~= CC then
                    others = others + 1
                    assertTrue(st.isActive, "spell " .. id .. " shows no GCD")
                    assertEqual(st.cdObject:GetTotalDuration(), 1.5, "spell " .. id .. "'s GCD")
                end
            end
            assertTrue(others >= 1, "no other on-GCD spell is watched")
        end
        c[nth(steps, "Die")] = function()
            assertFalse(NS.Compat.UnitExists("target"), "the dead target is still targeted")
            assertNil(ctx.bar("target").current, "the target bar still runs")
        end
        c[#steps] = function() assertFalse(NS.State.inCombat, "the pull did not end combat") end
        return c
    end)
end)

-- ── boss: boss kick rotation, two charges ───────────────────────────────────

test("Sim e2e boss: your kick's charges go 2 -> 1 -> 0, and the expire step brings both back", function()
    local ctx = fresh()
    play(ctx, "boss", function(steps)
        local c = {}
        c[nth(steps, "Setup")] = function(_, _, from)
            assertTrue(ctx.delivered("SPELL_UPDATE_CHARGES", nil, from) ~= nil, "Setup fired no charges update")
            assertEqual(ctx.state(KICK).charges, 2)
        end
        c[nth(steps, "Kick", 1)] = function()
            assertEqual(ctx.state(KICK).charges, 1)
            assertFalse(ctx.state(KICK).isActive, "a charge is left, so the kick is not locked")
        end
        c[nth(steps, "Kick", 2)] = function()
            assertEqual(ctx.state(KICK).charges, 0)
            assertTrue(ctx.state(KICK).isActive, "no charge left, yet the kick is not locked")
        end
        -- TS-3 (test and sim re-look 2026-12-09): cast 4 is pushed back, and the bar re-reads it.
        -- red under: no Delay step in the boss timeline.
        c[nth(steps, "Delay")] = function(_, _, from)
            local e = ctx.delivered("UNIT_SPELLCAST_DELAYED", "target", from)
            assertTrue(e ~= nil, "the pushback fired no UNIT_SPELLCAST_DELAYED on the target")
            local cur = ctx.bar("target").current
            assertTrue(cur ~= nil, "the pushed-back cast left the bar")
            local D = ctx.NS.SimDrivers
            assertEqual(cur.duration:GetTotalDuration(), ctx.NS.SimScenario.CAST + D.PUSHBACK * D.Pace(),
                "the bar did not take the pushed-back length")
        end
        c[nth(steps, "Expire")] = function()
            assertEqual(ctx.state(KICK).charges, 2)
            assertFalse(ctx.state(KICK).isActive)
        end
        c[nth(steps, "Kick", 3)] = function()
            assertEqual(ctx.state(KICK).charges, 1)
            assertNil(ctx.bar("target").current, "the fifth cast was not kicked")
        end
        return c
    end)
end)

-- ── miss: kick on cooldown, uninterruptible cast ────────────────────────────

test("Sim e2e miss: the shield refuses a kick, breaks, the kick lands, the shield comes up, the cast completes", function()
    local ctx = fresh()
    local NS = ctx.NS
    local Castbar = NS:GetModule("Castbar")
    local flips = ctx.spy(Castbar, "OnInterruptibilityChanged")
    play(ctx, "miss", function(steps)
        local c = {}
        c[nth(steps, "CastStart", 1)] = function()
            local cur = ctx.bar("target").current
            assertTrue(cur ~= nil and cur.notInterruptible == true, "the cast is not uninterruptible")
        end
        c[nth(steps, "Kick", 1)] = function(_, _, from)
            assertEqual(#ctx.events, from - 1, "a refused kick fired an event")
            assertTrue(ctx.bar("target").current ~= nil, "the shielded cast ended")
        end
        c[nth(steps, "Interruptible")] = function()
            assertEqual(#flips, 1, "Castbar:OnInterruptibilityChanged did not run")
            assertEqual(flips[1][1], "UNIT_SPELLCAST_INTERRUPTIBLE")
            assertEqual(flips[1][2], "target")
        end
        c[nth(steps, "Kick", 2)] = function()
            assertTrue(ctx.state(KICK).isActive, "the kick did not land")
            assertNil(ctx.bar("target").current, "the kicked cast is still on the bar")
        end
        c[nth(steps, "Kick", 3)] = function(_, played, from)
            assertEqual(#ctx.events, from - 1, "a kick on cooldown fired an event")
            assertEqual(played.detail, NS.L["on cooldown"])
        end
        -- TS-4 (test and sim re-look 2026-12-09): the shield comes UP mid-cast, the bar takes the
        -- uninterruptible look, and the next kick meets the shield.
        -- red under: the miss timeline without the shield-up step and its kick.
        c[nth(steps, "Interruptible", 2)] = function()
            assertEqual(#flips, 2, "Castbar:OnInterruptibilityChanged did not run for the shield going up")
            assertEqual(flips[2][1], "UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
            local cur = ctx.bar("target").current
            assertTrue(cur ~= nil and cur.notInterruptible == true, "the bar did not take the uninterruptible look")
        end
        c[nth(steps, "Kick", 4)] = function(_, played, from)
            assertEqual(#ctx.events, from - 1, "a kick into the shield fired an event")
            assertEqual(played.detail, NS.L["uninterruptible"])
            assertTrue(ctx.bar("target").current ~= nil, "the shielded cast ended")
        end
        c[nth(steps, "Complete")] = function(_, _, from)
            assertTrue(ctx.delivered("UNIT_SPELLCAST_SUCCEEDED", "target", from) ~= nil, "the cast did not complete")
            assertNil(ctx.bar("target").current)
        end
        c[nth(steps, "Expire")] = function()
            assertFalse(ctx.state(KICK).isActive, "the kick did not come back")
        end
        return c
    end)
end)

-- ── leave: party member leaves mid-pull ─────────────────────────────────────

test("Sim e2e leave: the roster update reaches no handler; the target swap snaps onto the cast", function()
    local ctx = fresh()
    local NS = ctx.NS
    local Castbar = NS:GetModule("Castbar")
    local reevaluated = ctx.spy(Castbar, "Reevaluate")
    play(ctx, "leave", function(steps)
        local c = {}
        c[nth(steps, "Leave")] = function(_, played, from)
            local e = ctx.delivered("GROUP_ROSTER_UPDATE", nil, from)
            assertTrue(e ~= nil, "GROUP_ROSTER_UPDATE was not delivered")
            assertEqual(e.handlers, 0)
            assertEqual(played.detail, NS.L["%s left"]:format("Mockshield"))
            assertTrue(NS.Sim:IsActive(), "the simulated roster update stopped the session")
        end
        c[nth(steps, "Focus", 2)] = function()
            assertFalse(NS.Compat.UnitExists("focus"), "the focus was not cleared")
            assertNil(ctx.bar("focus").current)
        end
        c[nth(steps, "Target", 2)] = function(_, _, _, mark)
            assertTrue(#reevaluated > mark[reevaluated], "the target swap did not reach Castbar:Reevaluate")
            assertTrue(reevaluated[#reevaluated][1] == ctx.bar("target"), "Reevaluate ran on another bar")
            local cur = ctx.bar("target").current
            assertTrue(cur ~= nil, "the target bar did not snap onto the cast in progress")
            assertEqual(cur.spellID, NS.SimScenario.ENEMIES.casterB.cast)
        end
        c[nth(steps, "Kick")] = function()
            assertTrue(ctx.state(KICK).isActive, "your kick did not land")
            assertNil(ctx.bar("target").current, "the kicked cast is still on the bar")
        end
        return c
    end)
end)

-- ── item: your item beside your kick (test and sim re-look 2026-12-14, TS-1) ─

local ITEM_KEY = "item:5512"

--- Put a Healthstone (5512) on the Shaman's list. The live client has none of it, so whatever the
--- grid draws of it during a session is the world's answer.
local function withItemRow(ctx)
    ctx.env.mocks.C_Item = {
        GetItemCooldown = function() return 0, 0, true end,
        GetItemInfoInstant = function(id) return id, "Consumable", "", "", 538745 end,
        GetItemNameByID = function(id) return id == 5512 and "Healthstone" or nil end,
        RequestLoadItemDataByID = function() end,
        GetItemCount = function() return 0 end,
        IsEquippedItem = function() return false end,
    }
    assertEqual(ctx.NS.Database:AddSpell("SHAMAN", S.ENHANCEMENT, ITEM_KEY), "added")
end

test("Sim e2e item: your item is drawn carried and ready, cools on use, leaves and comes back, and is ready again", function()
    -- red under: no item provider (the item rides along at its live state: none carried, no icon)
    -- and no ItemUse driver
    local ctx = fresh()
    withItemRow(ctx)
    local NS = ctx.NS
    local gi = NS:GetModule("IconGrid"):GetInstance("target")
    play(ctx, "item", function(steps)
        local c = {}
        c[1] = function()
            assertTrue(gi.pool.active[ITEM_KEY] ~= nil, "the item is not drawn though the session carries it")
            assertFalse(ctx.state(ITEM_KEY).isActive, "the item is not ready at the start")
            assertEqual(NS.SimHost.StepLabel({ label = NS.L["You use your item"] }), "You use Healthstone",
                "the step label names the item")
        end
        c[nth(steps, "ItemUse")] = function(_, played, from)
            assertTrue(ctx.delivered("BAG_UPDATE_COOLDOWN", nil, from) ~= nil, "no BAG_UPDATE_COOLDOWN")
            assertTrue(ctx.state(ITEM_KEY).isActive, "the item is not cooling after the use")
            assertEqual(played.detail, NS.L["%s used"]:format("Healthstone"))
        end
        c[nth(steps, "ItemGone")] = function(_, _, from)
            -- red under: no ItemGone driver (TS-2)
            assertTrue(ctx.delivered("BAG_UPDATE_DELAYED", nil, from) ~= nil, "no BAG_UPDATE_DELAYED")
            assertNil(gi.pool.active[ITEM_KEY], "the item's icon stayed after it left")
            assertNil(ctx.state(ITEM_KEY), "the engine still watches an item the player no longer has")
        end
        c[nth(steps, "ItemBack")] = function()
            assertTrue(gi.pool.active[ITEM_KEY] ~= nil, "the item's icon did not come back")
            assertTrue(ctx.state(ITEM_KEY).isActive, "the item came back ready, not still cooling")
        end
        c[nth(steps, "Kick")] = function()
            assertTrue(ctx.state(KICK).isActive, "your kick did not land beside the item")
            assertTrue(ctx.state(ITEM_KEY).isActive, "the item stopped cooling")
        end
        c[nth(steps, "Expire")] = function()
            assertFalse(ctx.state(ITEM_KEY).isActive, "the item is still cooling after its expiry")
        end
        return c
    end)
    -- After the stop the grid follows real possession: the live client has none (TS-2).
    assertNil(gi.pool.active[ITEM_KEY], "the session's carried item outlived the stop")
end)

-- ── friend: a friendly caster, then a kick you cannot use (re-look 2026-12-30) ─

test("Sim e2e friend: a friendly cast opens nothing, an unusable kick is not ready, an empowered cast is kicked", function()
    local ctx = fresh({ visibility = "target_casting_interruptible" })
    local NS = ctx.NS
    NS.db.profile.units.target.icons.primaryGlowTrigger = "always"
    NS.db.profile.units.target.icons.secondaryGlowTrigger = "always"
    local function glowing()
        local icon = NS:GetModule("IconGrid"):GetInstance("target").pool.active[KICK]
        assertTrue(icon ~= nil, "your kick is not drawn")
        return icon._glowKind ~= nil
    end
    play(ctx, "friend", function(steps)
        local c = {}
        c[nth(steps, "CastStart", 1)] = function(_, _, from)
            -- red under (TS-2): the healer added hostile (SimDrivers' enemy() dropping row.hostile)
            assertTrue(ctx.delivered("UNIT_SPELLCAST_START", "target", from) ~= nil, "the heal fired no START")
            assertTrue(NS.Compat.UnitCastingInfo("target") ~= nil, "the healer is not casting")
            assertFalse(ctx.grid("target"):IsShown(), "a friendly cast opened the grid")
            assertNil(ctx.bar("target").current, "a friendly cast is on the bar")
        end
        c[nth(steps, "CastStart", 2)] = function()
            assertTrue(ctx.grid("target"):IsShown(), "the enemy's cast did not open the grid")
            assertTrue(ctx.state(KICK).ready, "your kick is not ready before the step")
            assertTrue(glowing(), "a ready kick does not glow under Always")
        end
        c[nth(steps, "Usable", 1)] = function(_, played, from)
            -- red under (TS-3): P.IsSpellUsable answering usable whatever the world says
            assertTrue(ctx.delivered("SPELL_UPDATE_USABLE", nil, from) ~= nil, "no SPELL_UPDATE_USABLE")
            assertFalse(ctx.state(KICK).ready, "an unusable kick reads ready")
            assertFalse(ctx.state(KICK).isActive, "an unusable kick shows a cooldown")
            assertFalse(glowing(), "an unusable kick still glows")
            assertEqual(played.detail, NS.L["not usable"])
        end
        c[nth(steps, "Kick", 1)] = function(_, _, from)
            assertEqual(#ctx.events, from - 1, "a refused kick fired an event")
            assertTrue(ctx.said(ctx.simLine("%s: your kick cannot be used right now.",
                (NS.Compat.GetSpellInfo(KICK)))), "the refusal was not said")
            assertTrue(ctx.bar("target").current ~= nil, "the cast ended without a kick")
        end
        c[nth(steps, "Usable", 2)] = function()
            assertTrue(ctx.state(KICK).ready, "your kick did not come back")
            assertTrue(glowing(), "the usable kick does not glow again")
        end
        c[nth(steps, "Kick", 2)] = function()
            assertTrue(ctx.state(KICK).isActive, "the kick did not land")
            assertNil(ctx.bar("target").current, "the kicked cast is still on the bar")
        end
        c[nth(steps, "EmpowerStart")] = function(_, _, from)
            -- red under (TS-1): no EmpowerStart driver, or one firing CHANNEL_START
            assertTrue(ctx.delivered("UNIT_SPELLCAST_EMPOWER_START", "target", from) ~= nil, "no EMPOWER_START")
            assertNil(ctx.delivered("UNIT_SPELLCAST_CHANNEL_START", "target", from), "CHANNEL_START fired too")
            local cur = ctx.bar("target").current
            assertTrue(cur ~= nil and cur.isChannel == true, "the empowered cast is not on the bar")
            assertEqual((select(9, NS.Compat.UnitChannelInfo("target"))), true, "isEmpowered")
        end
        c[nth(steps, "PartyKick")] = function(_, _, from)
            assertTrue(ctx.delivered("UNIT_SPELLCAST_EMPOWER_STOP", "target", from) ~= nil, "no EMPOWER_STOP")
            assertNil(ctx.delivered("UNIT_SPELLCAST_CHANNEL_STOP", "target", from), "CHANNEL_STOP fired too")
            assertNil(ctx.bar("target").current, "the kicked empowered cast is still on the bar")
        end
        return c
    end)
end)

test("Sim friend: the empowered cast left alone ends on its own time with EMPOWER_STOP", function()
    -- red under: stopEvent answering CHANNEL_STOP for an empowered cast
    local ctx = fresh({ visibility = "always" })
    local NS = ctx.NS
    assertTrue(NS.Sim:Start{ scenario = "friend", seed = 0 })
    for _ = 1, nth(NS.Sim:Steps(), "EmpowerStart") do NS.Sim:Step(); ctx.env.advance(0) end
    local from = #ctx.events + 1
    ctx.env.advance(NS.SimScenario.CHANNEL + 0.1)
    assertTrue(ctx.delivered("UNIT_SPELLCAST_EMPOWER_STOP", "target", from) ~= nil, "no EMPOWER_STOP")
    assertNil(ctx.bar("target").current, "the bar outlived the cast")
    NS.Sim:Stop()
    ctx.env.advance(0)
end)

test("SimScenario: the friendly caster is the library's healer, never a name of our own", function()
    -- red under: a typed name, or an ally with no `hostile = false`
    local ctx = fresh()
    local ally = ctx.NS.SimScenario.ENEMIES.ally
    local sample = sampleRow(ctx, ally.name)
    assertTrue(sample ~= nil and sample.classFile == "PRIEST", tostring(ally.name) .. " is not the sample healer")
    assertEqual(ally.hostile, false)
    assertNil(rawget(ctx.NS.L, ally.name), "a sample name must not be a locale key")
end)

-- ── the auto-run a typed start arms (LibKa0s v1.76.0, LK-01) ────────────────

test("Sim e2e auto-run: `start pull` plays every step at the step delay, then FINISHED", function()
    local ctx = fresh()
    local NS, env = ctx.NS, ctx.env
    local before = env.snapshotDB()
    local ok = NS.Sim:RunVerb("start pull")
    assertTrue(ok, "the typed start was refused: " .. table.concat(ctx.lines, " || "))
    local finished = finishedLine(ctx)
    for _ = 1, 40 do
        if ctx.said(finished) then break end
        env.advance(NS.SimHost.STEP_DELAY)
    end
    assertTrue(ctx.said(finished), "the auto-run never finished")
    for i, step in ipairs(NS.Sim:Steps()) do assertTrue(step.ranAt ~= nil, "step " .. i .. " never played") end
    assertFalse(NS.State.inCombat, "the pull did not end combat")
    NS.Sim:Stop()
    env.advance(0)
    assertTrue(deepEqual(before, env.snapshotDB()), "the session changed KickCDDB")
    assertEqual(liveTimers(env), 0, "a timer outlived the session")
end)

-- ── a slow pace (R3-FIX: the scenario's clock scales with sim.stepDelay) ────

--- Auto-run scenario `name` at a pace of `delay` seconds a step, recording each kick's branch with
--- whether the cast it met had already run out: { branch, expired, label } per Kick step.
local function runAtPace(name, delay)
    local ctx = fresh({ sim = { stepDelay = delay } })
    local NS, env = ctx.NS, ctx.env
    local kicks = {}
    local real = NS.SimDrivers.KickBranch
    NS.SimDrivers.KickBranch = function(key, id)
        local e = NS.SimHost.world and NS.SimHost.world.enemies[key]
        local c = e and e.cast
        local expired = c ~= nil and c.start + c.duration <= env.mocks.GetTime()
        local branch, left = real(key, id)
        kicks[#kicks + 1] = { branch = branch, expired = expired }
        return branch, left
    end
    assertTrue(NS.Sim:RunVerb("start " .. name), "the typed start was refused")
    local finished = finishedLine(ctx)
    for _ = 1, 60 do
        if ctx.said(finished) then break end
        env.advance(delay)
    end
    assertTrue(ctx.said(finished), name .. " never finished at a pace of " .. delay)
    NS.SimDrivers.KickBranch = real
    return ctx, kicks
end

test("Sim pace: at a step delay of 4 s no kick lands on a cast that has already run out", function()
    -- red under: casts of a fixed 3 s and a 15 s kick cooldown, so at 4 s a step the pull's kick met
    -- casterA's cast a second after it ended and still printed 'kicked' (the round's review, R3-FIX).
    for _, name in ipairs({ "pull", "boss", "miss", "leave", "friend" }) do
        local _, kicks = runAtPace(name, 4)
        assertTrue(#kicks > 0, name .. ": no kick played")
        for i, k in ipairs(kicks) do
            assertFalse(k.branch == "land" and k.expired, ("%s: kick %d landed on an expired cast"):format(name, i))
        end
    end
end)

test("Sim pace: at 4 s the story holds: the pull's kick lands and is still cooling; miss refuses on cooldown", function()
    -- red under: a 15 s kick cooldown that ran out between two 4 s steps, so 'casts again while your
    -- kick cools' found it ready, and the miss scenario's third kick landed instead of being refused.
    local ctx, kicks = runAtPace("pull", 4)
    assertEqual(kicks[1].branch, "land", "the pull's kick")
    assertTrue(ctx.said(ctx.simLine("%s (%s) interrupts %s with %s.", "Mockflame",
        ctx.NS.Util.SpecDisplayName(63), ctx.NS.L["Shadowcaster"], (ctx.NS.Compat.GetSpellInfo(2139)))),
        "Mockflame had no cast to interrupt")
    local _, miss = runAtPace("miss", 4)
    assertEqual(miss[1].branch, "immune")
    assertEqual(miss[2].branch, "land")
    assertEqual(miss[3].branch, "cooldown", "the kick is still on cooldown at a slow pace")
    assertEqual(miss[4].branch, "immune", "the shield that came up is still up, on a cast still live")
    local _, leave = runAtPace("leave", 1)
    assertEqual(leave[1].branch, "land", "the leave scenario's kick meets its cast at the default pace")
    for _, delay in ipairs({ 1, 4 }) do
        local _, friend = runAtPace("friend", delay)
        assertEqual(friend[1].branch, "unusable", "friend's first kick at " .. delay)
        assertEqual(friend[2].branch, "land", "friend's second kick meets its cast at " .. delay)
    end
end)

-- ── fades live (test and sim re-look 2026-12-16: TS-1, TS-2) ────────────────
--
-- Every case above runs the kit's instant fades (LIBKA0S_FADE_MODE = "instant"), so a show or hide
-- completes inside its call. These cases switch the fader to "live" at 1 s each way, step it by hand
-- with W.FadeStep, and restore the environment's mode with an explicit W.FadeMode(nil) whatever
-- happens, so no later case sees a live fader (each case is its own environment besides).

--- `fn(ctx, W)` on a fresh, locked environment with `profile` applied and the fader live at 1 s in
--- and 1 s out (the Window tab's maximum).
local function withLiveFades(profile, fn)
    local ctx = fresh(profile)
    local W = ctx.env.mocks.LibStub("LibKa0s-Widgets-1.0")
    local g = ctx.NS.db.profile.general
    g.fade, g.fadeIn, g.fadeOut = true, 1, 1
    W.FadeMode("live")
    local ok, err = pcall(fn, ctx, W)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

--- Start scenario `name` with the member Start (nothing plays until a Step) and play `n` steps,
--- draining each step's zero-delay ticks; answers the session's step list.
local function startAndStep(ctx, name, n)
    local NS, env = ctx.NS, ctx.env
    local ok, line = NS.Sim:Start{ scenario = name, seed = 0 }
    assertTrue(ok, name .. " did not start: " .. tostring(line))
    env.advance(0)
    for i = 1, n or 0 do
        assertTrue(NS.Sim:Step() ~= nil, ("%s step %d did not play"):format(name, i))
        env.advance(0)
    end
    return NS.Sim:Steps()
end

--- Play steps until step `n` has played, draining each step's zero-delay ticks.
local function stepTo(ctx, n)
    while (ctx.NS.Sim:Status().pos or 0) < n do
        assertTrue(ctx.NS.Sim:Step() ~= nil, "a step did not play")
        ctx.env.advance(0)
    end
end

local function near(a, b, msg)
    assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6,
        (msg or "alpha") .. ": expected " .. tostring(b) .. ", got " .. tostring(a))
end

--- Whether `unit`'s grid strip is up.
local function stripShown(NS, unit)
    local strip = NS.SimStrip.__strips[unit .. ":icons"]
    return strip ~= nil and strip:IsShown() == true
end

-- TS-1: the stop. The strips go at step a0, the re-sync at step b reaches Castbar:Stop, and outside
-- the masked mode that is a fade-out with the session's spell and icon still on the bar.

test("Sim stop with fades live: `stop` mid-cast under Always leaves the bar hidden, no fade running, no strip", function()
    -- red under: no OnStop step (d) in modules/Sim.lua: the re-sync's Castbar:Stop fades the target
    -- bar out over a second with the session's cast still drawn on it, after its strip has gone
    withLiveFades({ visibility = "always" }, function(ctx, W)
        local NS = ctx.NS
        startAndStep(ctx, "pull", 4)
        W.FadeFinish()
        local bar = ctx.bar("target")
        assertTrue(bar.current ~= nil and bar.frame:IsShown(), "sanity: the pull's first cast is on the bar")
        assertTrue(stripShown(NS, "target"), "sanity: the strip is up while the session runs")
        NS.Sim:RunVerb("stop")
        ctx.env.advance(0)
        assertFalse(NS.Sim:IsActive(), "the session did not stop")
        assertNil(bar.current, "the re-sync left the session's cast on the bar")
        assertFalse(bar.frame:IsShown(), "the bar outlived the stop")
        assertEqual(W.FadeActive(), 0, "a fade still runs after the stop")
        assertFalse(stripShown(NS, "target"), "a strip outlived the stop")
    end)
end)

test("Sim stop with fades live: in the masked mode the same stop already hid the bar at once", function()
    -- A characterization (green before TS-1): the masked mode's hide is HideNow (core/FadeSetup.lua,
    -- THE SECRET MASK), so this stop never faded. red under: hideBar fading out in that mode too.
    withLiveFades({ visibility = "target_casting_interruptible" }, function(ctx, W)
        local NS = ctx.NS
        startAndStep(ctx, "pull", 4)
        W.FadeFinish()
        local bar = ctx.bar("target")
        assertTrue(bar.current ~= nil and bar.frame:IsShown(), "sanity: the pull's first cast is on the bar")
        NS.Sim:RunVerb("stop")
        ctx.env.advance(0)
        assertFalse(bar.frame:IsShown(), "the bar outlived the stop")
        assertEqual(W.FadeActive(), 0, "a fade still runs after the stop")
        assertFalse(stripShown(NS, "target"), "a strip outlived the stop")
    end)
end)

-- TS-2: a scenario under live fades. `miss` is the one way a player sees the masked fade on demand
-- (SIM-30 clicks its steps inside a 1 s fade-in); `pull` under Always is the plain fade both ways.

test("Sim e2e miss with fades live, masked: 0 through the fade-in, up on the break, 0 mid-fade, gone at once", function()
    -- red under: the grid's or the bar's fader attached to the frame itself, without its setAlpha
    -- writer (core/FadeSetup.lua Fade.Attach): the uninterruptible cast's step-3 fade-in then ramps
    -- to the resting alpha, and the shield that comes up mid-fade at step 9 keeps the ramp
    withLiveFades({ visibility = "target_casting_interruptible" }, function(ctx, W)
        local NS = ctx.NS
        local steps = startAndStep(ctx, "miss", 0)
        local gi = NS:GetModule("IconGrid"):GetInstance("target")
        local bar = ctx.bar("target")
        local function both(fn) fn(gi.grid, gi.fader, "grid"); fn(bar.frame, bar.fader, "bar") end
        local shieldUp = nth(steps, "CastStart", 1)
        local second = nth(steps, "CastStart", 2)
        local flipUp = nth(steps, "Interruptible", 2)

        stepTo(ctx, shieldUp)
        both(function(f, fader, what)
            assertTrue(f:IsShown(), what .. ": the uninterruptible cast opens the display")
            assertEqual(NS.Fade.Fading(fader), "in", what .. ": and starts a fade-in")
        end)
        W.FadeStep(0.5)
        both(function(f, _, what) near(f:GetAlpha(), 0, what .. ": masked half way through the fade-in") end)
        W.FadeStep(0.6)
        both(function(f, fader, what)
            assertNil(NS.Fade.Fading(fader), what .. ": the fade-in ended")
            near(f:GetAlpha(), 0, what .. ": still masked at its end")
        end)

        stepTo(ctx, nth(steps, "Interruptible", 1))
        W.FadeFinish()
        both(function(f, _, what)
            assertTrue(f:IsShown(), what .. ": the shield's break keeps the display up")
            near(f:GetAlpha(), 1, what .. ": at its resting alpha once the cast is interruptible")
        end)

        stepTo(ctx, second)
        W.FadeStep(0.3)
        both(function(f, fader, what)
            assertEqual(NS.Fade.Fading(fader), "in", what .. ": the second cast fades in")
            near(f:GetAlpha(), 0.3, what .. ": an interruptible cast ramps")
        end)
        stepTo(ctx, flipUp)
        W.FadeStep(0.1)
        both(function(f, _, what) near(f:GetAlpha(), 0, what .. ": the shield up mid-fade drops it to 0") end)
        W.FadeFinish()
        both(function(f, _, what) near(f:GetAlpha(), 0, what .. ": and the fade ends at 0") end)

        stepTo(ctx, nth(steps, "Complete"))
        both(function(f, fader, what)
            assertFalse(f:IsShown(), what .. ": the cast's end hides it at once")
            assertNil(NS.Fade.Fading(fader), what .. ": with no fade-out")
        end)
        NS.Sim:Stop()
        ctx.env.advance(0)
    end)
end)

test("Sim e2e pull with fades live, Always: the first cast's bar fades in, and your kick fades it out", function()
    -- red under: Castbar:Start showing with frame:Show() or Castbar:Stop hiding with frame:Hide()
    -- instead of the fader (the bar then pops in and out inside the step)
    withLiveFades({ visibility = "always" }, function(ctx, W)
        local NS = ctx.NS
        local steps = startAndStep(ctx, "pull", 0)
        local bar = ctx.bar("target")
        stepTo(ctx, nth(steps, "CastStart", 1) - 1)
        W.FadeFinish()   -- the target and focus steps re-evaluate the idle bars (a fade-out)
        assertFalse(bar.frame:IsShown(), "sanity: no cast, no bar")
        stepTo(ctx, nth(steps, "CastStart", 1))
        assertTrue(bar.current ~= nil and bar.frame:IsShown(), "the first cast is on the bar")
        assertEqual(NS.Fade.Fading(bar.fader), "in", "the bar fades in at the cast's start")
        W.FadeStep(0.5)
        near(bar.frame:GetAlpha(), 0.5, "half way in")
        W.FadeFinish()
        near(bar.frame:GetAlpha(), 1, "at its resting alpha")

        stepTo(ctx, nth(steps, "Kick", 1))
        assertNil(bar.current, "your kick ended the cast")
        assertEqual(NS.Fade.Fading(bar.fader), "out", "the bar fades out after the kick")
        assertTrue(bar.frame:IsShown(), "still up while it fades")
        W.FadeFinish()
        assertFalse(bar.frame:IsShown(), "hidden at the fade-out's end")
        NS.Sim:Stop()
        ctx.env.advance(0)
    end)
end)

-- ── the SC-9 hold inside a session (test and sim re-look 2026-12-26, TS-2 and TS-3) ────────

--- A fresh retail environment with Target's cast bar holding `hold` seconds after a cast ends,
--- started on `pull` and played up to and including its first Kick. Answers ctx, the target bar and
--- the event index the kick's step began at.
local function pullToFirstKick(hold)
    local ctx = fresh({ visibility = "always" })
    local NS = ctx.NS
    NS.db.profile.units.target.castbar.holdAfterEnd = hold
    local steps = startAndStep(ctx, "pull", 0)
    local k = nth(steps, "Kick", 1)
    for _ = 1, k - 1 do NS.Sim:Step(); ctx.env.advance(0) end
    assertTrue(ctx.bar("target").current ~= nil, "sanity: the pull's first cast is on the target bar")
    local from = #ctx.events + 1
    NS.Sim:Step()
    ctx.env.advance(0)
    return ctx, ctx.bar("target"), from
end

test("Sim e2e hold (TS3-2): your kick ends the cast with the client's pair, and the held bar keeps its hold", function()
    -- red under: a Kick driver that fires UNIT_SPELLCAST_INTERRUPTED alone (no STOP), or PBR-KC-1
    -- reverted (the pair's second end drops the hold, so the bar hides at the kick)
    local ctx, bar, from = pullToFirstKick(1.5)
    local NS = ctx.NS
    local interrupted = ctx.delivered("UNIT_SPELLCAST_INTERRUPTED", "target", from)
    local stopped = ctx.delivered("UNIT_SPELLCAST_STOP", "target", from)
    assertTrue(interrupted ~= nil, "the kick delivered no UNIT_SPELLCAST_INTERRUPTED")
    assertTrue(stopped ~= nil, "the kick delivered no UNIT_SPELLCAST_STOP after it")
    local iAt, sAt
    for i = from, #ctx.events do
        if ctx.events[i] == interrupted then iAt = i end
        if ctx.events[i] == stopped then sAt = i end
    end
    assertTrue(iAt < sAt, "INTERRUPTED comes first, STOP second")
    assertTrue(bar.holdToken ~= nil, "the pair's second end dropped the hold")
    assertTrue(bar.frame:IsShown(), "the held bar hid at the kick")
    ctx.env.advance(1.6)
    assertNil(bar.holdToken, "the hold outlived its 1.5 s")
    assertFalse(bar.frame:IsShown(), "the bar stayed after its hold ended")
    NS.Sim:Stop()
    ctx.env.advance(0)
end)

test("Sim e2e hold (TS3-2): a party kick ends a cast with the same pair", function()
    -- red under: a PartyKick driver that fires UNIT_SPELLCAST_INTERRUPTED alone
    local NS = fresh().NS
    local events = NS.SimDrivers.EVENTS
    local function has(list, e) for _, v in ipairs(list) do if v == e then return true end end return false end
    assertTrue(has(events.Kick, "UNIT_SPELLCAST_STOP"), "Kick's EVENTS row lacks UNIT_SPELLCAST_STOP")
    assertTrue(has(events.PartyKick, "UNIT_SPELLCAST_STOP"), "PartyKick's EVENTS row lacks UNIT_SPELLCAST_STOP")
end)

test("Sim e2e hold (TS3-3): `stop` during a held bar hides it, drops the hold, and its timer shows nothing", function()
    -- red under: an EndCast whose timer runs Stop without the token check, or a stop re-sync that
    -- skips Stop on a unit with no cast (the held bar outlives the session)
    local ctx, bar = pullToFirstKick(3)
    local NS = ctx.NS
    assertTrue(bar.holdToken ~= nil and bar.frame:IsShown(), "sanity: the kicked cast's bar is held")
    NS.Sim:Step()
    ctx.env.advance(0)
    assertTrue(bar.holdToken ~= nil, "sanity: the party kick on the focus cast left the target's hold alone")
    NS.Sim:RunVerb("stop")
    ctx.env.advance(0)
    assertFalse(NS.Sim:IsActive(), "the session did not stop")
    assertNil(bar.holdToken, "the stop left the hold armed")
    assertFalse(bar.frame:IsShown(), "the held bar outlived the stop")
    local CB = NS:GetModule("Castbar")
    local stops, realStop = 0, CB.Stop
    CB.Stop = function(self, i) stops = stops + 1; return realStop(self, i) end
    ctx.env.advance(3.1)
    CB.Stop = realStop
    assertEqual(stops, 0, "the stale hold's timer ran Stop on a hidden bar")
    assertFalse(bar.frame:IsShown(), "the stale hold's timer showed the bar")
end)
