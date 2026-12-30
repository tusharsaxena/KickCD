-- tests/test_sim_real_name.lua — test mode and the simulator never put the player's real name on
-- screen (LibKa0s#138, kit revision 75; RV-KC of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/).
--
-- KickCD draws no player in either mode: the unlocked preview is placeholder icons and a static cast
-- bar, and the simulator's party and enemies are LibKa0s-Sim-1.0's sample people. So there is nothing
-- to swap for Sim.SampleYou; these cases pin that, so a later change that names the player (a "[YOU]"
-- row, a narration line with the player's name) goes red.
--
-- HOW. The kit's guard (Kit.guardRealName) is installed in the load's mutate hook, before any addon
-- file runs, so every frame the addon builds records the text it is told and every player-name reader
-- answers a sentinel. Each span with test or sim mode on then also runs under T.assertNoRealName, and
-- the chat lines NS.Util.print would send are noted on the load-time guard, whose leaks must be none.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local S = dofile(T.root .. "/tests/sim_support.lua")

--- A fresh environment with the guard installed before load. Answers env and the guard.
local function guarded(opts)
    local guard
    opts = opts or {}
    local mutate = opts.mutate
    opts.mutate = function(mocks)
        if mutate then mutate(mocks) end
        guard = T.guardRealName(mocks)
    end
    local env = S.load(opts)
    env.advance(100)
    local NS = env.NS
    NS.Util.print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        guard:note("NS.Util.print", table.concat(parts, " "))
    end
    return env, guard
end

--- Fail naming every leak the load-time guard saw, then restore its readers.
local function assertNoLeaks(guard, what)
    local leaks = guard:leaks()
    guard:restore()
    local lines = {}
    for i, l in ipairs(leaks) do lines[i] = ("%s (%s): %s"):format(l.where, l.found, l.text) end
    assertEqual(#leaks, 0, what .. " drew the player's real name:\n  " .. table.concat(lines, "\n  "))
end

--- Play scenario `name` to its end under T.assertNoRealName.
local function play(env, name)
    local NS = env.NS
    NS.db.profile.locked = true
    T.assertNoRealName(env.mocks, function()
        local ok, why = NS.Sim:Start{ scenario = name, seed = 0 }
        assertTrue(ok, name .. " did not start: " .. tostring(why))
        env.advance(0)
        for i = 1, #NS.Sim:Steps() do
            local played = NS.Sim:Step()
            assertTrue(played ~= nil, ("%s step %d did not play"):format(name, i))
            env.advance(0)
        end
        NS.Sim:Stop()
        env.advance(0)
    end)
end

test("real name: the check is live on this host, a planted read of the player's name is caught", function()
    local env, guard = guarded({ client = "retail" })
    env.NS.Util.print("you are " .. tostring((env.mocks.UnitName("player"))))
    local leaks = guard:leaks()
    guard:restore()
    assertEqual(#leaks, 1, "the planted line is the one leak")
    assertEqual(leaks[1].found, "name")
end)

test("real name: the unlocked preview (KickCD's test mode) never names the player", function()
    local env, guard = guarded({ client = "retail" })
    local NS = env.NS
    T.assertNoRealName(env.mocks, function()
        NS.SetLocked(false)
        env.advance(0.5)
        NS.SetLocked(true)
        env.advance(0)
    end)
    assertNoLeaks(guard, "the unlocked preview")
end)

test("real name: the four Retail scenarios and `friend` never name the player", function()
    for _, name in ipairs({ "pull", "boss", "miss", "leave", "friend" }) do
        local env, guard = guarded({ client = "retail" })
        play(env, name)
        assertNoLeaks(guard, "Retail scenario " .. name)
    end
end)

test("real name: the four WoW Forever scenarios and `friend` never name the player, surname included", function()
    for _, name in ipairs({ "pull", "boss", "miss", "leave", "friend" }) do
        local env, guard = guarded({ forever = { class = "MAGE", learn = { 2139, 118 } } })
        play(env, name)
        assertNoLeaks(guard, "Forever scenario " .. name)
    end
end)

test("real name: `item` never names the player on either client (test and sim re-look 2026-12-14, TS-REV)", function()
    -- red under: an item step or narration that names the player rather than the item
    local function listHealthstone(env)
        env.mocks.C_Item = {
            GetItemCooldown = function() return 0, 0, true end,
            GetItemInfoInstant = function(id) return id, "Consumable", "", "", 538745 end,
            GetItemNameByID = function(id) return id == 5512 and "Healthstone" or nil end,
            RequestLoadItemDataByID = function() end,
            GetItemCount = function() return 0 end,
            IsEquippedItem = function() return false end,
        }
        local NS = env.NS
        local _, classFile = env.mocks.UnitClass("player")
        assertEqual(NS.Database:AddSpell(classFile, NS.Util.PlayerSpecID(), "item:5512"), "added")
    end
    for _, opts in ipairs({ { client = "retail" }, { forever = { class = "MAGE", learn = { 2139, 118 } } } }) do
        local env, guard = guarded(opts)
        listHealthstone(env)
        play(env, "item")
        assertNoLeaks(guard, (opts.client or "forever") .. " scenario item")
    end
end)
