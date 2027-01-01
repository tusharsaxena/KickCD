-- tests/test_sim_drivers.lua — the simulator's step drivers (modules/SimDrivers.lua).
--
-- KC-07 (KickCD#38; design-kc-sim §5.3). One driver per step kind: each edits the world through the
-- NS.SimWorld mutators, then fires the client's events in client order through NS.Sim:Fire, and
-- answers the step's one-line detail. The drivers are STATE-DRIVEN: a kick reads the world first, so
-- a paused run, a click-ahead or a long step delay never prints a false `[sim]` line.
--
-- Every case runs inside the addon's own NS.Sim on tests/sim_support.lua's injected `test` scenario
-- (bare hooks), with a fresh world installed and "your kick" / "your CC" resolved to the fixture's
-- Wind Shear and Capacitor Totem. NS.DeliverEvent is spied (the real dispatch still runs) and
-- NS.Util.print captured, so each case asserts the exact event sequence, the world edit, the detail
-- and the narration.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local S = dofile(T.root .. "/tests/sim_support.lua")

local KICK, CC = S.KICK, S.CC
local ENEMY_SPELL, CHANNEL_SPELL = 300001, 300002

--- A fresh environment with the clock moved off zero.
local function fresh(opts)
    local env = S.load(opts)
    env.advance(100)
    return env
end

--- Run fn(ctx) inside a test session over a fresh world. ctx = { env, NS, D, W, world, sim,
--- events (each { name, args... }), lines (printed), play(step) -> detail, names() }.
local function inSession(fn, opts)
    local env = fresh(opts)
    local NS = env.NS
    local ctx = { env = env, NS = NS, D = NS.SimDrivers, W = NS.SimWorld, events = {}, lines = {} }
    local realDeliver, realPrint = NS.DeliverEvent, NS.Util.print
    NS.DeliverEvent = function(event, ...)
        ctx.events[#ctx.events + 1] = { event, ... }
        return realDeliver(event, ...)
    end
    NS.Util.print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        ctx.lines[#ctx.lines + 1] = table.concat(parts, " ")
    end
    function ctx.play(step) return ctx.D.DRIVERS[step.kind](step) end
    function ctx.names()
        local out = {}
        for i, e in ipairs(ctx.events) do out[i] = e[1] end
        return table.concat(out, ",")
    end
    function ctx.reset() ctx.events, ctx.lines = {}, {} end
    local ok, err = pcall(S.withTestSession, env, { { kind = "Noop" } }, function(sim)
        ctx.sim = sim
        NS.SimHost.world = NS.SimWorld.Build({})
        NS.SimHost.kick, NS.SimHost.cc = KICK, CC
        NS.SimWorld.MarkOffGcd(KICK)
        ctx.world = NS.SimHost.world
        ctx.reset()
        fn(ctx)
    end)
    NS.DeliverEvent, NS.Util.print = realDeliver, realPrint
    NS.SimHost.world = nil
    if not ok then error(err, 0) end
end

--- The `[sim] ...` line for `fmt` formatted with the rest, as the host prints it.
local function simLine(NS, fmt, ...)
    return NS.L["[sim] %s"]:format(NS.L[fmt]:format(...))
end

local function spellName(NS, id) return (NS.Compat.GetSpellInfo(id)) end

--- Put enemy `key` on `units` (a list of "target" / "focus") and start a cast on it.
local function casting(ctx, key, units, castStep)
    for _, unit in ipairs(units) do ctx.play({ kind = unit == "target" and "Target" or "Focus", enemy = key }) end
    ctx.play(castStep or { kind = "CastStart", enemy = key, spell = ENEMY_SPELL, duration = 3 })
    ctx.reset()
end

-- ── the module ──────────────────────────────────────────────────────────────

test("SimDrivers: the module publishes DRIVERS and EVENTS, one EVENTS row per driver", function()
    local NS = fresh().NS
    local D = NS.SimDrivers
    assertTrue(type(D) == "table" and type(D.DRIVERS) == "table" and type(D.EVENTS) == "table")
    for _, kind in ipairs({ "Setup", "Combat", "Target", "Focus", "CastStart", "ChannelStart", "Interruptible",
        "Kick", "PartyKick", "Complete", "Cc", "Die", "Leave", "Expire", "Delay", "Usable", "ItemUse", "ItemGone", "ItemBack" }) do
        assertTrue(type(D.DRIVERS[kind]) == "function", "no driver for " .. kind)
        assertTrue(type(D.EVENTS[kind]) == "table" and #D.EVENTS[kind] > 0, "no EVENTS row for " .. kind)
    end
    for kind in pairs(D.EVENTS) do assertTrue(D.DRIVERS[kind] ~= nil, "EVENTS row without a driver: " .. kind) end
    assertEqual(D.KICK_CD, 15); assertEqual(D.CC_CD, 30); assertEqual(D.GCD, 1.5); assertEqual(D.RECHARGE, 15)
end)

test("TOC: modules/SimDrivers.lua loads between modules/SimWorld.lua and modules/Sim.lua", function()
    local at
    for i, rel in ipairs(T.tocFiles) do if rel == "modules/SimDrivers.lua" then at = i end end
    assertTrue(at ~= nil, "modules/SimDrivers.lua is not in KickCD.toc")
    assertEqual(T.tocFiles[at - 1], "modules/SimWorld.lua")
    assertEqual(T.tocFiles[at + 1], "modules/Sim.lua")
end)

test("SimDrivers: the host's Play runs the driver and the step tip names its events", function()
    inSession(function(ctx)
        local NS = ctx.NS
        local detail = NS.SimHost.Play({ kind = "Combat", on = true })
        assertEqual(detail, NS.L["in combat"])
        local tip = NS.SimHost.StepTip({ kind = "Combat" })
        assertEqual(tip[1][1], NS.L["Fires"])
        assertTrue(tip[1][2]:find("PLAYER_REGEN_DISABLED", 1, true) ~= nil)
    end)
end)

-- ── combat and unit changes ─────────────────────────────────────────────────

test("SimDrivers Combat: on fires PLAYER_REGEN_DISABLED, marks the session, and the engine enters combat", function()
    inSession(function(ctx)
        local NS = ctx.NS
        local detail = ctx.play({ kind = "Combat", on = true })
        assertEqual(ctx.names(), "PLAYER_REGEN_DISABLED")
        assertEqual(ctx.world.combat, true)
        assertEqual(NS.Sim:Session().simCombat, true)
        assertEqual(NS.State.inCombat, true)
        assertEqual(detail, NS.L["in combat"])
        ctx.reset()
        assertEqual(ctx.play({ kind = "Combat", on = false }), NS.L["out of combat"])
        assertEqual(ctx.names(), "PLAYER_REGEN_ENABLED")
        assertEqual(ctx.world.combat, false)
        assertEqual(NS.Sim:Session().simCombat, false)
        assertEqual(NS.State.inCombat, false)
        assertEqual(#ctx.lines, 0)
    end)
end)

test("SimDrivers Setup: your kick gets the step's charges, all ready, then SPELL_UPDATE_CHARGES", function()
    inSession(function(ctx)
        local NS = ctx.NS
        local detail = ctx.play({ kind = "Setup", charges = 2 })
        assertEqual(ctx.names(), "SPELL_UPDATE_CHARGES")
        local s = ctx.world.spells[KICK]
        assertEqual(s.maxCharges, 2); assertEqual(s.charges, 2)
        assertEqual(s.offGcd, true, "the kick stays off the GCD")
        assertEqual((NS.Compat.GetSpellCharges(KICK)), 2)
        assertEqual(detail, NS.L["%s: %d charges"]:format(spellName(NS, KICK), 2))
        assertEqual(#ctx.lines, 0)
        ctx.reset()
        NS.SimHost.kick = nil
        assertEqual(ctx.play({ kind = "Setup", charges = 2 }), NS.L["no kick tracked"])
        assertEqual(ctx.names(), "", "with no kick resolved Setup fires nothing")
    end)
end)

test("SimDrivers Target / Focus: set the unit (named from the scenario's enemies) and fire the change", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimScenario = { ENEMIES = { casterA = { name = "Shadowcaster" } }, PARTY = {} }
        local detail = ctx.play({ kind = "Target", enemy = "casterA" })
        assertEqual(ctx.names(), "PLAYER_TARGET_CHANGED")
        assertEqual(ctx.world.units.target, "casterA")
        assertEqual(ctx.world.enemies.casterA.name, "Shadowcaster")
        assertEqual(detail, NS.L["target: %s"]:format("Shadowcaster"))
        assertTrue(NS.Compat.UnitExists("target"))
        ctx.reset()
        ctx.play({ kind = "Focus", enemy = "casterB" })
        assertEqual(ctx.names(), "PLAYER_FOCUS_CHANGED")
        assertEqual(ctx.world.units.focus, "casterB")
        assertEqual(ctx.world.enemies.casterB.name, "casterB")
        ctx.reset()
        assertEqual(ctx.play({ kind = "Focus" }), NS.L["focus cleared"])
        assertEqual(ctx.names(), "PLAYER_FOCUS_CHANGED")
        assertNil(ctx.world.units.focus)
        assertFalse(NS.Compat.UnitExists("focus"))
    end)
end)

-- ── an enemy cast begins or changes ─────────────────────────────────────────

test("SimDrivers CastStart: fires UNIT_SPELLCAST_START for every unit showing the enemy", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.play({ kind = "Target", enemy = "a" })
        ctx.play({ kind = "Focus", enemy = "a" })
        ctx.reset()
        local detail = ctx.play({ kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3 })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_START,UNIT_SPELLCAST_START")
        local guid = ctx.world.enemies.a.cast.castGUID
        assertTrue(type(guid) == "string" and guid:find("^Cast%-sim%-%d+$") ~= nil, "castGUID " .. tostring(guid))
        assertEqual(ctx.events[1][2], "target"); assertEqual(ctx.events[1][3], guid)
        assertEqual(ctx.events[1][4], ENEMY_SPELL)
        assertEqual(ctx.events[2][2], "focus")
        assertEqual(ctx.world.enemies.a.cast.notInterruptible, false)
        assertEqual(ctx.world.enemies.a.cast.isChannel, false)
        assertEqual(ctx.world.enemies.a.cast.name, spellName(NS, ENEMY_SPELL))
        assertEqual(select(9, NS.Compat.UnitCastingInfo("target")), ENEMY_SPELL)
        assertEqual(detail, NS.L["%s casts %s"]:format("a", spellName(NS, ENEMY_SPELL)))
    end)
end)

test("SimDrivers CastStart: an uninterruptible cast, shown on no unit, fires nothing", function()
    inSession(function(ctx)
        ctx.play({ kind = "CastStart", enemy = "b", spell = ENEMY_SPELL, duration = 3, uninterruptible = true })
        assertEqual(ctx.names(), "")
        assertEqual(ctx.world.enemies.b.cast.notInterruptible, true)
    end)
end)

test("SimDrivers ChannelStart: fires UNIT_SPELLCAST_CHANNEL_START with (unit, castGUID, spellID)", function()
    inSession(function(ctx)
        ctx.play({ kind = "Focus", enemy = "b" })
        ctx.reset()
        ctx.play({ kind = "ChannelStart", enemy = "b", spell = CHANNEL_SPELL, duration = 5 })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_CHANNEL_START")
        assertEqual(ctx.events[1][2], "focus")
        assertEqual(ctx.events[1][4], CHANNEL_SPELL)
        assertEqual(ctx.world.enemies.b.cast.isChannel, true)
        assertEqual(select(8, ctx.NS.Compat.UnitChannelInfo("focus")), CHANNEL_SPELL)
    end)
end)

test("SimDrivers Interruptible: flips the flag and fires UNIT_SPELLCAST_INTERRUPTIBLE", function()
    inSession(function(ctx)
        casting(ctx, "a", { "target" },
            { kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3, uninterruptible = true })
        ctx.play({ kind = "Interruptible", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_INTERRUPTIBLE")
        assertEqual(ctx.events[1][2], "target")
        assertEqual(ctx.world.enemies.a.cast.notInterruptible, false)
    end)
end)

-- ── pushback (test and sim re-look 2026-12-09, TS-3) ────────────────────────
--
-- The cast bar routes UNIT_SPELLCAST_DELAYED and UNIT_SPELLCAST_CHANNEL_UPDATE to OnCastDelayed,
-- and no step fired either. The Delay kind lengthens the held cast by D.PUSHBACK story seconds (at
-- the pace) and fires the client's event per unit showing it, with (unit, castGUID, spellID).
-- red under: no Delay driver, or one that fires without lengthening the cast the readers answer.
test("SimDrivers Delay: lengthens the held cast and fires UNIT_SPELLCAST_DELAYED per unit showing it", function()
    inSession(function(ctx)
        local NS, D = ctx.NS, ctx.D
        casting(ctx, "a", { "target", "focus" })
        local cast = ctx.world.enemies.a.cast
        local before = cast.duration
        local detail = ctx.play({ kind = "Delay", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_DELAYED,UNIT_SPELLCAST_DELAYED")
        assertEqual(ctx.events[1][2], "target"); assertEqual(ctx.events[2][2], "focus")
        assertEqual(ctx.events[1][3], cast.castGUID); assertEqual(ctx.events[1][4], ENEMY_SPELL)
        assertTrue(type(D.PUSHBACK) == "number" and D.PUSHBACK > 0, "no D.PUSHBACK")
        assertEqual(cast.duration, before + D.PUSHBACK * D.Pace())
        assertEqual(NS.Compat.UnitCastingDuration("target"):GetTotalDuration(), before + D.PUSHBACK * D.Pace())
        assertEqual(detail, NS.L["pushed back"])
    end)
end)

test("SimDrivers Delay: a channel fires UNIT_SPELLCAST_CHANNEL_UPDATE; no cast fires nothing", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target" }, { kind = "ChannelStart", enemy = "a", spell = CHANNEL_SPELL, duration = 5 })
        ctx.play({ kind = "Delay", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_CHANNEL_UPDATE")
        assertEqual(ctx.events[1][4], CHANNEL_SPELL)
        ctx.play({ kind = "Target", enemy = "b" })
        ctx.reset()
        assertEqual(ctx.play({ kind = "Delay", enemy = "b" }), NS.L["no cast"])
        assertEqual(ctx.names(), "")
    end)
end)

-- red under: endOnTime's timer armed once at the cast's start, so a pushed-back cast ends at its old end.
test("SimDrivers Delay: a pushed-back cast runs to its new end, not the old one", function()
    inSession(function(ctx)
        local D = ctx.D
        casting(ctx, "a", { "target" })
        local cast = ctx.world.enemies.a.cast
        local oldEnd = cast.duration
        ctx.play({ kind = "Delay", enemy = "a" })
        ctx.reset()
        ctx.env.advance(oldEnd)
        assertEqual(ctx.names(), "", "the pushed-back cast ended at its old end")
        assertTrue(ctx.world.enemies.a.cast == cast, "the world dropped the cast early")
        ctx.env.advance(D.PUSHBACK * D.Pace())
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,UNIT_SPELLCAST_STOP")
        assertNil(ctx.world.enemies.a.cast)
    end)
end)

-- ── the player's kick ───────────────────────────────────────────────────────

test("SimDrivers Kick (a): no cast narrates, fires nothing, and answers `no cast`", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.play({ kind = "Target", enemy = "a" })
        ctx.reset()
        local detail = ctx.play({ kind = "Kick", enemy = "a" })
        assertEqual(ctx.names(), "")
        assertEqual(detail, NS.L["no cast"])
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s: %s is not casting, so there is nothing to kick.", spellName(NS, KICK), "a"))
        assertNil(ctx.world.spells[KICK].start, "a refused kick must not start the cooldown")
    end)
end)

test("SimDrivers Kick (b): an uninterruptible cast narrates and fires nothing", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target" },
            { kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3, uninterruptible = true })
        assertEqual(ctx.play({ kind = "Kick", enemy = "a" }), NS.L["uninterruptible"])
        assertEqual(ctx.names(), "")
        assertEqual(#ctx.lines, 1)
        assertTrue(ctx.lines[1]:find("cast is uninterruptible", 1, true) ~= nil, ctx.lines[1])
        assertTrue(ctx.world.enemies.a.cast ~= nil, "the cast goes on")
    end)
end)

test("SimDrivers Kick (d): lands: cooldown, then SUCCEEDED, SPELL_UPDATE_COOLDOWN, then INTERRUPTED and STOP per unit", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target", "focus" })
        local guid = ctx.world.enemies.a.cast.castGUID
        local detail = ctx.play({ kind = "Kick", enemy = "a" })
        assertEqual(ctx.names(),
            "UNIT_SPELLCAST_SUCCEEDED,SPELL_UPDATE_COOLDOWN,UNIT_SPELLCAST_INTERRUPTED,UNIT_SPELLCAST_INTERRUPTED,"
            .. "UNIT_SPELLCAST_STOP,UNIT_SPELLCAST_STOP")
        assertEqual(ctx.events[1][2], "player"); assertEqual(ctx.events[1][4], KICK)
        assertTrue(ctx.events[1][3] ~= guid)
        assertEqual(ctx.events[3][2], "target"); assertEqual(ctx.events[3][3], guid)
        assertEqual(ctx.events[3][4], ENEMY_SPELL)
        assertEqual(ctx.events[4][2], "focus")
        assertNil(ctx.world.enemies.a.cast)
        local start, dur = NS.Compat.GetSpellCooldown(KICK)
        assertTrue(start > 0); assertEqual(dur, 15)
        assertEqual(detail, NS.L["kicked %s"]:format("a"))
        assertEqual(#ctx.lines, 0)
    end)
end)

test("SimDrivers Kick: an empowered cast ends with UNIT_SPELLCAST_EMPOWER_STOP, which the Fires lines name", function()
    -- red under: fireInterrupted sending CHANNEL_STOP, or the events missing from EVENTS (TS-1)
    inSession(function(ctx)
        casting(ctx, "b", { "target" }, { kind = "EmpowerStart", enemy = "b", spell = CHANNEL_SPELL, duration = 5 })
        ctx.play({ kind = "Kick", enemy = "b" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,SPELL_UPDATE_COOLDOWN,UNIT_SPELLCAST_EMPOWER_STOP")
        assertNil(ctx.world.enemies.b.cast)
        for _, kind in ipairs({ "Kick", "PartyKick", "Complete", "Die" }) do
            assertTrue(table.concat(ctx.D.EVENTS[kind], ","):find("EMPOWER_STOP", 1, true) ~= nil, kind)
        end
    end, { client = "retail" })
end)

test("SimDrivers Kick (d): a channel ends with UNIT_SPELLCAST_CHANNEL_STOP", function()
    inSession(function(ctx)
        casting(ctx, "b", { "focus" }, { kind = "ChannelStart", enemy = "b", spell = CHANNEL_SPELL, duration = 5 })
        ctx.play({ kind = "Kick", enemy = "b" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,SPELL_UPDATE_COOLDOWN,UNIT_SPELLCAST_CHANNEL_STOP")
        assertNil(ctx.world.enemies.b.cast)
    end)
end)

test("SimDrivers Kick (c): on cooldown narrates the seconds left, fires nothing, and the cast goes on", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target" })
        ctx.play({ kind = "Kick", enemy = "a" })
        ctx.env.advance(4)
        ctx.play({ kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3 })
        ctx.reset()
        assertEqual(ctx.play({ kind = "Kick", enemy = "a" }), NS.L["on cooldown"])
        assertEqual(ctx.names(), "")
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s: your kick is on cooldown (%ds).", spellName(NS, KICK), 11))
        assertTrue(ctx.world.enemies.a.cast ~= nil)
    end)
end)

test("SimDrivers Kick (d): a charge spell spends a charge and also fires SPELL_UPDATE_CHARGES", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.W.SetCharges(KICK, 2)
        casting(ctx, "a", { "target" })
        ctx.play({ kind = "Kick", enemy = "a" })
        assertEqual(ctx.names(),
            "UNIT_SPELLCAST_SUCCEEDED,SPELL_UPDATE_COOLDOWN,SPELL_UPDATE_CHARGES,UNIT_SPELLCAST_INTERRUPTED,"
            .. "UNIT_SPELLCAST_STOP")
        assertEqual((NS.Compat.GetSpellCharges(KICK)), 1)
        assertEqual(ctx.world.spells[KICK].chargeDuration, 15)
        -- The last charge goes, then a third kick finds none left: refused with the recharge time.
        ctx.play({ kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3 })
        ctx.play({ kind = "Kick", enemy = "a" })
        assertEqual((NS.Compat.GetSpellCharges(KICK)), 0)
        ctx.play({ kind = "CastStart", enemy = "a", spell = ENEMY_SPELL, duration = 3 })
        ctx.reset()
        assertEqual(ctx.play({ kind = "Kick", enemy = "a" }), NS.L["on cooldown"])
        assertEqual(ctx.names(), "")
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s: your kick is on cooldown (%ds).", spellName(NS, KICK), 15))
    end)
end)

test("SimDrivers Kick: with no kick resolved it narrates and fires nothing", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimHost.kick = nil
        casting(ctx, "a", { "target" })
        assertEqual(ctx.play({ kind = "Kick", enemy = "a" }), NS.L["no kick tracked"])
        assertEqual(ctx.names(), "")
        assertEqual(table.concat(ctx.lines, "\n"), simLine(NS, "No kick is tracked, so nothing is kicked."))
    end)
end)

-- ── a party member's kick, a completed cast, crowd control ──────────────────

-- Sample characters (AD-87-KC, preview-mode): the fixture is a library sample's name. With no
-- specID the row's English `spec` is the label; with one, the client names it (case below).
local PARTY = { samplehunter = { name = "Samplehunter", spec = "Beast Mastery", spell = 147362 } }

test("SimDrivers PartyKick: narrates the member, spec, enemy and spell, then fires INTERRUPTED and STOP", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimScenario = { PARTY = PARTY, ENEMIES = { a = { name = "Shadowcaster" } } }
        casting(ctx, "a", { "target" })
        local detail = ctx.play({ kind = "PartyKick", member = "samplehunter", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_INTERRUPTED,UNIT_SPELLCAST_STOP")
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s (%s) interrupts %s with %s.", "Samplehunter", "Beast Mastery", "Shadowcaster",
                spellName(NS, 147362)))
        assertNil(ctx.world.enemies.a.cast)
        assertEqual(detail, NS.L["%s interrupts"]:format("Samplehunter"))
        assertNil(ctx.world.spells[KICK].start, "a party kick never touches your cooldowns")
    end)
end)

test("SimDrivers PartyKick: with no cast only narrates", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimScenario = { PARTY = PARTY, ENEMIES = {} }
        ctx.play({ kind = "Target", enemy = "a" })
        ctx.reset()
        assertEqual(ctx.play({ kind = "PartyKick", member = "samplehunter", enemy = "a" }), NS.L["no cast"])
        assertEqual(ctx.names(), "")
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s (%s) has nothing to interrupt on %s.", "Samplehunter", "Beast Mastery", "a"))
    end)
end)

test("SimDrivers PartyKick: a member with a specID names its spec in the client's own words", function()
    -- preview-mode rule 5: the data's spec label is English, for docs and tests; a host that draws
    -- a spec name asks the client. red under: narrating row.spec when the row carries a specID.
    inSession(function(ctx)
        local NS = ctx.NS
        local realName = NS.Util.SpecDisplayName
        NS.Util.SpecDisplayName = function(id) return id == 63 and "Feu" or realName(id) end
        NS.SimScenario = { PARTY = { mockflame = { name = "Mockflame", spec = "Fire", specID = 63, spell = 2139 } },
            ENEMIES = {} }
        local ok, err = pcall(ctx.play, { kind = "PartyKick", member = "mockflame", enemy = "a" })
        NS.Util.SpecDisplayName = realName
        assert(ok, err)
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s (%s) has nothing to interrupt on %s.", "Mockflame", "Feu", "a"))
    end)
end)

test("SimDrivers Complete: fires SUCCEEDED then STOP for each unit and ends the cast", function()
    inSession(function(ctx)
        casting(ctx, "a", { "target" })
        ctx.play({ kind = "Complete", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,UNIT_SPELLCAST_STOP")
        assertEqual(ctx.events[1][2], "target"); assertEqual(ctx.events[1][4], ENEMY_SPELL)
        assertNil(ctx.world.enemies.a.cast)
        ctx.reset()
        casting(ctx, "b", { "focus" }, { kind = "ChannelStart", enemy = "b", spell = CHANNEL_SPELL, duration = 5 })
        ctx.play({ kind = "Complete", enemy = "b" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,UNIT_SPELLCAST_CHANNEL_STOP")
        ctx.reset()
        assertEqual(ctx.play({ kind = "Complete", enemy = "b" }), ctx.NS.L["no cast"])
        assertEqual(ctx.names(), "")
    end)
end)

test("SimDrivers Cc: starts the 30 s CC cooldown and a 1.5 s GCD, fires SUCCEEDED and the cooldown update", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.play({ kind = "Target", enemy = "a" })
        ctx.reset()
        ctx.play({ kind = "Cc", enemy = "a" })
        assertEqual(ctx.names(), "UNIT_SPELLCAST_SUCCEEDED,SPELL_UPDATE_COOLDOWN")
        assertEqual(ctx.events[1][2], "player"); assertEqual(ctx.events[1][4], CC)
        local _, dur = NS.Compat.GetSpellCooldown(CC)
        assertEqual(dur, 30)
        assertEqual(ctx.world.gcd.duration, 1.5)
        local _, hexDur = NS.Compat.GetSpellCooldown(S.HEX)
        assertEqual(hexDur, 1.5, "an on-GCD spell shows the GCD")
        assertEqual((select(2, NS.Compat.GetSpellCooldown(KICK))), 0, "the kick is off the GCD")
        assertEqual(table.concat(ctx.lines, "\n"), simLine(NS, "You use %s on %s.", spellName(NS, CC), "a"))
    end)
end)

test("SimDrivers Cc: no CC resolved narrates only; a CC still cooling refuses truthfully", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.play({ kind = "Cc", enemy = "a" })
        ctx.reset()
        assertEqual(ctx.play({ kind = "Cc", enemy = "a" }), NS.L["on cooldown"])
        assertEqual(ctx.names(), "")
        NS.SimHost.cc = nil
        ctx.reset()
        assertEqual(ctx.play({ kind = "Cc", enemy = "a" }), NS.L["no crowd control tracked"])
        assertEqual(ctx.names(), "")
        assertEqual(table.concat(ctx.lines, "\n"), simLine(NS, "No crowd control is tracked, so nothing is cast on %s.", "a"))
    end)
end)

-- ── other world changes ─────────────────────────────────────────────────────

test("SimDrivers Die: kills, ends the cast with STOP, and clears target and focus that show it", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target", "focus" })
        ctx.play({ kind = "Die", enemy = "a" })
        assertEqual(ctx.names(),
            "UNIT_SPELLCAST_STOP,UNIT_SPELLCAST_STOP,PLAYER_TARGET_CHANGED,PLAYER_FOCUS_CHANGED")
        assertEqual(ctx.world.enemies.a.dead, true)
        assertNil(ctx.world.enemies.a.cast)
        assertNil(ctx.world.units.target); assertNil(ctx.world.units.focus)
        assertFalse(NS.Compat.UnitExists("target"))
    end)
end)

test("SimDrivers Die: an enemy shown on no unit and not casting fires nothing", function()
    inSession(function(ctx)
        ctx.play({ kind = "Target", enemy = "a" })
        ctx.reset()
        ctx.play({ kind = "Die", enemy = "b" })
        assertEqual(ctx.names(), "")
        assertEqual(ctx.world.units.target, "a")
    end)
end)

test("SimDrivers Leave: narrates, then fires GROUP_ROSTER_UPDATE to no handler without raising", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimScenario = { PARTY = { mockshield = { name = "Mockshield", spec = "Protection", spell = 6552 } } }
        local detail = ctx.play({ kind = "Leave", member = "mockshield" })
        assertEqual(ctx.names(), "GROUP_ROSTER_UPDATE")
        assertEqual(table.concat(ctx.lines, "\n"),
            simLine(NS, "%s (%s) leaves the party.", "Mockshield", "Protection"))
        assertEqual(NS.Sim:Fire("GROUP_ROSTER_UPDATE"), 0)
        assertEqual(detail, NS.L["%s left"]:format("Mockshield"))
        assertTrue(NS.Sim:IsActive(), "a simulated roster update never stops the session")
    end)
end)

test("SimDrivers Expire: kick: cancels the timer, clears the cooldown and fires SPELL_UPDATE_COOLDOWN", function()
    inSession(function(ctx)
        local NS = ctx.NS
        casting(ctx, "a", { "target" })
        ctx.play({ kind = "Kick", enemy = "a" })
        ctx.reset()
        ctx.play({ kind = "Expire", spell = "kick" })
        assertEqual(ctx.names(), "SPELL_UPDATE_COOLDOWN")
        assertEqual((select(2, NS.Compat.GetSpellCooldown(KICK))), 0)
        assertNil(ctx.world.timers[KICK])
        ctx.reset()
        ctx.env.advance(20)
        assertEqual(ctx.names(), "", "the canceled timer never fires")
    end)
end)

test("SimDrivers Expire: a charge spell is back to full and fires CHARGES then COOLDOWN; cc resolves too", function()
    inSession(function(ctx)
        local NS = ctx.NS
        ctx.W.SetCharges(KICK, 2)
        casting(ctx, "a", { "target" })
        ctx.play({ kind = "Kick", enemy = "a" })
        ctx.reset()
        ctx.play({ kind = "Expire", spell = "kick" })
        assertEqual(ctx.names(), "SPELL_UPDATE_CHARGES,SPELL_UPDATE_COOLDOWN")
        assertEqual((NS.Compat.GetSpellCharges(KICK)), 2)
        ctx.play({ kind = "Cc", enemy = "a" })
        ctx.reset()
        ctx.play({ kind = "Expire", spell = "cc" })
        assertEqual(ctx.names(), "SPELL_UPDATE_COOLDOWN")
        assertNil(ctx.world.spells[CC].start, "the CC's own cooldown is gone (the GCD may still run)")
    end)
end)

-- ── the player's item (test and sim re-look 2026-12-14, TS-1) ───────────────

local ITEM = 5512

--- A session whose "your item" is ITEM, carried and ready.
local function withItem(ctx)
    ctx.NS.SimHost.item = ITEM
    ctx.W.AddItem(ITEM, false)
end

test("SimDrivers ItemUse: puts your item on its cooldown and fires BAG_UPDATE_COOLDOWN", function()
    -- red under: no ItemUse driver (no scenario could show an item cooling)
    inSession(function(ctx)
        local NS = ctx.NS
        withItem(ctx)
        local detail = ctx.play({ kind = "ItemUse" })
        assertEqual(ctx.names(), "BAG_UPDATE_COOLDOWN,BAG_UPDATE_DELAYED")
        assertEqual(ctx.world.items[ITEM].duration, ctx.D.ITEM_CD)
        assertTrue((NS.Items.Cooldown(ITEM)), "the item key reads active")
        local state = NS:GetModule("Cooldowns"):PollSpell("item:5512")
        assertTrue(state ~= nil and state.isActive, "the engine polls it cooling")
        assertEqual(detail, NS.L["%s used"]:format(NS.L["your item"]))
        assertEqual(ctx.lines[1], simLine(NS, "You use %s.", NS.L["your item"]))
        ctx.reset()
        assertEqual(ctx.play({ kind = "ItemUse" }), NS.L["on cooldown"], "a second use meets the cooldown")
        assertEqual(ctx.names(), "", "and fires nothing")
    end)
end)

test("SimDrivers ItemUse: with no item tracked it narrates and fires nothing", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimHost.item = nil
        assertEqual(ctx.play({ kind = "ItemUse" }), NS.L["no item tracked"])
        assertEqual(ctx.names(), "")
        assertEqual(ctx.lines[1], simLine(NS, "No item is tracked, so nothing is used."))
    end)
end)

test("SimDrivers Expire: item clears your item's cooldown, cancels its timer and fires BAG_UPDATE_COOLDOWN", function()
    -- red under: an Expire that resolves only "kick" and "cc"
    inSession(function(ctx)
        local NS = ctx.NS
        withItem(ctx)
        ctx.play({ kind = "ItemUse" })
        ctx.reset()
        local detail = ctx.play({ kind = "Expire", spell = "item" })
        assertEqual(ctx.names(), "BAG_UPDATE_COOLDOWN")
        assertFalse((NS.Items.Cooldown(ITEM)), "ready again")
        assertEqual(detail, NS.L["%s ready"]:format(NS.L["your item"]))
        ctx.reset()
        ctx.env.advance(20)
        assertEqual(ctx.names(), "", "the canceled timer never fires")
    end)
end)

test("SimDrivers ItemGone / ItemBack: BAG_UPDATE_DELAYED hides your item's icon and brings it back, still cooling", function()
    -- red under: no ItemGone / ItemBack driver (test and sim re-look 2026-12-14, TS-2)
    inSession(function(ctx)
        local NS = ctx.NS
        withItem(ctx)
        local list = NS.db.profile.spells.SHAMAN[S.ENHANCEMENT]
        list[#list + 1] = { itemID = ITEM, category = "stun", enabled = true }
        local IconGrid = NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        IconGrid._itemSig = nil
        IconGrid:OnItemsChanged()
        assertTrue(gi.pool.active["item:5512"] ~= nil, "sanity: the carried item is drawn")
        ctx.play({ kind = "ItemUse" })
        ctx.reset()
        assertEqual(ctx.play({ kind = "ItemGone" }), NS.L["%s is gone"]:format(NS.L["your item"]))
        assertEqual(ctx.names(), "BAG_UPDATE_DELAYED")
        assertNil(gi.pool.active["item:5512"], "the icon stayed after the item left")
        assertEqual(ctx.play({ kind = "ItemUse" }), NS.L["not carried"], "an item not carried is not used")
        ctx.reset()
        assertEqual(ctx.play({ kind = "ItemBack" }), NS.L["%s is back"]:format(NS.L["your item"]))
        assertEqual(ctx.names(), "BAG_UPDATE_DELAYED")
        assertTrue(gi.pool.active["item:5512"] ~= nil, "the icon did not come back")
        assertTrue((NS.Items.Cooldown(ITEM)), "it came back still cooling")
        list[#list] = nil
    end)
end)

test("SimDrivers ItemGone / ItemBack: a worn item fires PLAYER_EQUIPMENT_CHANGED; no item fires nothing", function()
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimHost.item = ITEM
        ctx.W.AddItem(ITEM, true)
        ctx.play({ kind = "ItemGone" })
        assertEqual(ctx.names(), "PLAYER_EQUIPMENT_CHANGED")
        assertEqual(NS.Compat.IsEquippedItem(ITEM), false, "taken off")
        ctx.reset()
        ctx.play({ kind = "ItemBack" })
        assertEqual(ctx.names(), "PLAYER_EQUIPMENT_CHANGED")
        assertEqual(NS.Compat.IsEquippedItem(ITEM), true, "worn again")
        ctx.reset()
        NS.SimHost.item = nil
        assertEqual(ctx.play({ kind = "ItemGone" }), NS.L["no item tracked"])
        assertEqual(ctx.play({ kind = "ItemBack" }), NS.L["no item tracked"])
        assertEqual(ctx.names(), "")
    end)
end)

test("SimDrivers item count (TS3-1): with Show item count on, a use takes one from an unworn stack of 3; a worn item reads 1", function()
    -- red under: the world answering GetItemCount with `owned and 1 or 0` (modules/SimWorld.lua), or an
    -- ItemUse that takes nothing from the stack (test and sim re-look 2026-12-26, TS-1)
    inSession(function(ctx)
        local NS = ctx.NS
        withItem(ctx)
        local icons = NS.db.profile.units.target.icons
        local wasCount = icons.showItemCount
        icons.showItemCount = true
        local list = NS.db.profile.spells.SHAMAN[S.ENHANCEMENT]
        list[#list + 1] = { itemID = ITEM, category = "stun", enabled = true }
        local IconGrid = NS:GetModule("IconGrid")
        local gi = IconGrid:GetInstance("target")
        local function badge()
            ctx.env.advance(0.2)
            local icon = gi.pool.active["item:5512"]
            if not (icon and icon.chargesText:IsShown()) then return nil end
            return icon.chargesText:GetText()
        end
        IconGrid._itemSig = nil
        IconGrid:OnItemsChanged()
        NS:GetModule("Cooldowns"):Rebuild()
        assertEqual(NS.Compat.GetItemCount(ITEM), 3, "an unworn item is a stack of 3")
        assertEqual(badge(), "3")
        ctx.play({ kind = "ItemUse" })
        assertEqual(ctx.names(), "BAG_UPDATE_COOLDOWN,BAG_UPDATE_DELAYED")
        assertEqual(NS.Compat.GetItemCount(ITEM), 2, "the use took one")
        assertEqual(badge(), "2")
        ctx.play({ kind = "ItemGone" })
        assertEqual(NS.Compat.GetItemCount(ITEM), 0)
        assertNil(badge(), "no badge while the item is gone")
        ctx.play({ kind = "ItemBack" })
        assertEqual(NS.Compat.GetItemCount(ITEM), 2, "it comes back at the stack it left with")
        assertEqual(badge(), "2")
        list[#list] = nil
        icons.showItemCount = wasCount
    end)
    inSession(function(ctx)
        local NS = ctx.NS
        NS.SimHost.item = ITEM
        ctx.W.AddItem(ITEM, true)
        assertEqual(NS.Compat.GetItemCount(ITEM), 1, "a worn item is one")
        ctx.play({ kind = "ItemUse" })
        assertEqual(NS.Compat.GetItemCount(ITEM), 1, "using a worn item consumes nothing")
    end)
end)

test("SimDrivers item count (TS3-1): a use never takes an unworn stack below 1", function()
    -- red under: a W.UseItem that decrements without a floor (ItemGone stays the one step that shows 0)
    inSession(function(ctx)
        local NS = ctx.NS
        withItem(ctx)
        for _ = 1, 5 do
            ctx.play({ kind = "Expire", spell = "item" })
            ctx.play({ kind = "ItemUse" })
        end
        assertEqual(NS.Compat.GetItemCount(ITEM), 1)
    end)
end)
