-- tests/test_disabled.lua — the stand-down conformance suite (slash-commands-§7).
--
-- WHAT THIS SUITE IS FOR, AND WHY IT ASSERTS WHAT IT ASSERTS.
--
-- "Disabled" used to mean a DRAW GATE in this addon, as it did in all eleven addons in the
-- collection: the grid and the bar went away, every registration stayed, and the client went on
-- walking KickCD's registration list on every SPELL_UPDATE_COOLDOWN in a twenty-five-man raid,
-- building the argument frame, entering Lua and running the comparison that decided to leave. The
-- addon had not stopped watching -- it had stopped REACTING -- and from outside the two are
-- indistinguishable, which is exactly how the draw gate survived eleven audits.
--
-- So the assertions here are about the REGISTRATION SET and nothing else. A case written as "call
-- the handler and assert it returned early" would be the draw gate passing its own test: an early
-- return is what a draw gate does. Step 3 below asks the mock's registry what this addon is still
-- registered for, by count and by name, and that is the case the whole file exists for.
--
-- The ten steps are slash-commands-§7's own, in its order.
--
-- ── TWO SURFACES, ONE QUESTION ──────────────────────────────────────────────────────────────
--
-- `mocks.__registrationSet()` (tests/wow_mock.lua) is the union of the kit's `__registrations()`
-- -- the AceEvent events, the bus messages and the buckets -- and this addon's own frame registry,
-- because KickCD's frame model is the host mock's rather than the kit's. Both halves REMOVE on
-- unregister, which is the property that makes "the set is empty" falsifiable in the useful
-- direction: a registry that only ever grew would report a perfectly torn-down addon as still
-- watching everything, and a suite written against it would be tuned until it stopped asking.
--
-- ── WHY THE SAVED-VARIABLES CHECK IS A DIFF RATHER THAN THE KIT'S ───────────────────────────
--
-- The kit's `__svWrites()` reads through the kit's own AceDB fake. This addon's mock carries its
-- own AceDB (tests/wow_mock.lua, and it predates the kit's by a long way: it stages a
-- pre-migration account out of `mocks.KickCDDB`, which several migration suites depend on), so the
-- kit's survey has no root to diff. The diff below is the same idea over the live `NS.db`: deep
-- snapshot, then compare leaf by leaf. What it cannot see is a write of the identical value over
-- itself; what it is asked to prove is that a stood-down addon wrote NOTHING, and a write that
-- changed nothing changed nothing.

local T = _G.KICKCD_TEST
local test         = T.test
local assertTrue   = T.assertTrue
local assertFalse  = T.assertFalse
local assertEqual  = T.assertEqual
local assertNil    = T.assertNil

-- ---------------------------------------------------------------------------
-- Surveys
-- ---------------------------------------------------------------------------

--- One registration as a comparable string: kind, event and unit token. Per UNIT TOKEN rather than
--- per event, because the per-unit filter is the thing a stand-down most often widens by accident --
--- an addon that re-registers UNIT_SPELLCAST_START for every unit instead of the enabled ones has
--- the same event count and a different registration set.
local function key(reg)
    return ("%s|%s|%s"):format(reg.kind, tostring(reg.event), tostring(reg.unit))
end

--- The registration set as a counted bag of those keys, plus its size.
local function registrations(inst)
    local bag, n = {}, 0
    for _, reg in ipairs(inst.mocks.__registrationSet()) do
        bag[key(reg)] = (bag[key(reg)] or 0) + 1
        n = n + 1
    end
    return bag, n
end

--- Every name still registered, sorted, for a failure message that says WHAT survived rather than
--- how many did. A count alone sends the next reader back to the mock to find out which.
local function survivors(inst)
    local names = {}
    for name in pairs((registrations(inst))) do names[#names + 1] = name end
    table.sort(names)
    return table.concat(names, ", ")
end

--- Frames that are actually ON SCREEN: shown, with every ancestor shown, and POSITIONED.
---
--- The position is what separates a display frame from an event-dispatch frame. CreateFrame'd
--- frames start shown in the client and in this mock, and the addon never hides the private frames
--- it uses purely to receive events -- there is nothing to hide, they draw nothing and they carry no
--- anchor. Asking for a SetPoint is how this suite says "the things the player can see" without
--- reaching into the modules for their instance tables.
---
--- One library frame is left out by name: the drag handle's measurer host (LibKa0s v1.82.0,
--- WidgetsDragHandle minor 8, LK-09), a shared 1x1 frame the library parks off screen and keeps shown
--- so a strip title measures in the font it draws in. It is the library's, for every Ka0s addon, and
--- draws nothing, so it is not a frame this addon stands down.
local function measureHost(inst)
    local W = inst.mocks.LibStub and inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    if not (W and W.__DragHandleMeasurer) then return nil end
    return (select(2, W.__DragHandleMeasurer()))
end

--- The other one is the font preload's host (LibKa0s v1.83.0, OptionsScroll): shared, 1x1, parked off
--- screen and kept shown so the client loads a face, and the first-run skin picker reaches it now.
local function preloadHost(inst)
    local O = inst.mocks.LibStub and inst.mocks.LibStub("LibKa0s-Options-1.0", true)
    return O and O.__fontPreload and O.__fontPreload.frame
end

local function shownFrames(inst)
    local out = {}
    local skip = measureHost(inst)
    local host = preloadHost(inst)
    for _, f in ipairs(inst.mocks.__frames or {}) do
        if f ~= skip and f ~= host and f.__points and #f.__points > 0 and f.IsVisible and f:IsVisible() then
            out[#out + 1] = f
        end
    end
    return out
end

--- A deep snapshot of the addon's whole stored tree, for the write diff described in the header.
local function svSnapshot(inst)
    local copy = inst.mocks.__deepcopy
    local db = inst.NS.db
    return { profile = copy(db.profile), global = copy(db.global) }
end

--- Every leaf that differs between two snapshots, as dotted paths.
local function svDiff(before, after)
    local out = {}
    local function walk(prefix, now, was)
        if type(now) ~= "table" then return end
        for k, v in pairs(now) do
            local path = prefix .. "." .. tostring(k)
            local old
            if type(was) == "table" then old = was[k] end
            if type(v) == "table" then
                walk(path, v, old)
            elseif v ~= old then
                out[#out + 1] = path
            end
        end
        if type(was) == "table" then
            for k, v in pairs(was) do
                if now[k] == nil and type(v) ~= "table" then out[#out + 1] = prefix .. "." .. tostring(k) end
            end
        end
    end
    walk("profile", after.profile, before.profile)
    walk("global",  after.global,  before.global)
    table.sort(out)
    return out
end

--- Everything NS.Util.print emits while `fn` runs.
local function say(inst, fn)
    local lines, real = {}, inst.NS.Util.print
    inst.NS.Util.print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        lines[#lines + 1] = table.concat(parts, " ")
    end
    local ok, err = pcall(fn)
    inst.NS.Util.print = real
    if not ok then error(err, 0) end
    return lines
end

-- ---------------------------------------------------------------------------
-- Driving the switch
-- ---------------------------------------------------------------------------

--- Write the enable path THROUGH THE SINGLE WRITE SEAM -- never by calling a teardown function
--- directly. slash-commands-§7 step 2 is explicit about this: the test has to exercise the route the checkbox and
--- the `/kcd disable` verb take, or it proves the teardown works and says nothing about whether
--- anything reaches it.
local function setEnabled(inst, on, keepTimers)
    inst.NS.Settings.Helpers.SetAndRefresh("enabled", on)
    -- The flush settles whatever the write itself coalesced, so the assertions after it are about
    -- the addon rather than about a queue that happened to be mid-window. `keepTimers` is for the
    -- one case that is ABOUT the queue: flushing there would fire the pending timer and empty the
    -- queue whether or not the stand-down canceled anything, which is an assertion that cannot
    -- fail.
    if not keepTimers then inst.mocks.__flushTimers() end
end

--- A fresh, fully enabled instance with its baseline surveys taken: the registration set as a bag
--- and its size, and T_on, the armed-timer count (slash-commands-§7 step 1 captures both).
---
--- PLAYER_LOGIN is fired first because in the client OnEnable IS PLAYER_LOGIN, so by the time a
--- player can type `/kcd disable` the one-shot login listener in core/State.lua has seeded the flag
--- and released itself. Leaving it registered here would make the baseline a state the client never
--- reaches, and the re-enable case would then demand a stand-up restore a login event that will not
--- fire again (KICKCD-R-17).
local function baseline()
    local inst = T.load(true, true)
    inst.mocks.__fireEvent("PLAYER_LOGIN")
    inst.mocks.__flushTimers()
    local bag, n = registrations(inst)
    local tOn = #inst.mocks.__timers()
    return inst, bag, n, tOn
end

-- ---------------------------------------------------------------------------
-- Steps 1-3: the registration set
-- ---------------------------------------------------------------------------

test("baseline: an ENABLED addon registers something worth standing down", function()
    -- Step 1. Without this every later assertion is trivially true: an addon that registers nothing
    -- when it is on passes "registers nothing when it is off" without being tested at all.
    local inst, _, n, tOn = baseline()
    assertTrue(n > 20,
        "an enabled KickCD must hold a real registration set; got " .. n)
    assertEqual(type(tOn), "number", "step 1 records T_on, the armed-timer set's size")
    assertTrue(#shownFrames(inst) > 0, "and must be drawing something")
end)

test("DISABLED: the registration set is EMPTY, by count and by name", function()
    -- Step 3, and the case this whole file exists for. It is written against the mock's REGISTRY,
    -- never against a handler's return value -- a handler that early-returns is precisely the draw
    -- gate this is here to catch, and it would pass a return-value assertion happily.
    --
    -- red under: drop the `Suspend` call out of core/LifecycleSetup.lua's standDown, or make
    -- NS.RefreshEnabledHold a no-op, and this reddens with the whole registration set named
    local inst = baseline()
    setEnabled(inst, false)
    local _, n = registrations(inst)
    assertEqual(n, 0, "a disabled addon must be registered for NOTHING; still live: " .. survivors(inst))
end)

test("DISABLED: nothing is left armed to wake up", function()
    -- Step 4. `mocks.__timers()` CALLED is the live set -- every un-canceled timer and ticker and
    -- every frame still carrying an OnUpdate -- rather than the pending queue, because a repeating
    -- ticker that has just fired is absent from the queue for a moment and is still very much alive.
    --
    -- The cast bar's OnUpdate and the 0.1s cooldown ticker are the two this addon has, and the
    -- ticker is the shape slash-commands-§7 calls the most expensive survivor of the lot: it wakes ten times a
    -- second to find nothing to paint.
    --
    -- ONE IS ARMED FIRST, deliberately. An addon idling in a headless harness has nothing
    -- scheduled, so "no timer is armed after disabling" would be true of a stand-down that cancels
    -- nothing at all -- an assertion that cannot fail is the draw gate wearing a different hat. A
    -- SPELL_UPDATE_COOLDOWN arms Cooldowns' coalescing throttle, which is this addon's own example
    -- of the shape the rule names: it wakes on the next frame to re-poll a spell list that is no
    -- longer being drawn.
    --
    -- red under: drop `self._cancelRefresh()` from Cooldowns:Suspend, or hand Util.Throttle back to
    -- C_Timer.After, which returns no handle and therefore cannot be canceled at all
    local inst = baseline()
    inst.mocks.__fire("SPELL_UPDATE_COOLDOWN")     -- armed, and deliberately NOT flushed
    assertTrue(#inst.mocks.__timers() > 0, "sanity: the coalescer really did arm a timer")

    setEnabled(inst, false, true)
    assertEqual(#inst.mocks.__timers(), 0, "a disabled addon must have no timer, ticker or OnUpdate armed")

    -- And nothing re-arms for the rest of the run: the events that would have are gone.
    inst.mocks.__fire("SPELL_UPDATE_COOLDOWN")
    assertEqual(#inst.mocks.__timers(), 0, "a disabled addon armed a timer after the fact")
end)

test("DISABLED: the skin notice's combat retry is canceled with the addon", function()
    -- Step 4 for the one-shot the notice used to arm with C_Timer.After, which hands back no handle
    -- and so cannot be canceled: in combat the notice asks again every 5 seconds, and a stand-down
    -- inside that window must leave nothing to wake up (KCD-3).
    --
    -- red under: arm the retry with C_Timer.After again, or drop NS.CancelSkinNotice from standDown
    local inst = baseline()
    local NS, mocks = inst.NS, inst.mocks
    NS.db.global.skinNotice = nil
    mocks.LibStub("LibKa0s-Options-1.0").__noticeClaimed = nil
    mocks.InCombatLockdown = function() return true end
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat", "sanity: the notice waits out combat")
    assertTrue(#mocks.__timers() > 0, "sanity: the retry is armed")
    setEnabled(inst, false, true)
    assertEqual(#mocks.__timers(), 0, "a disabled addon must leave the notice retry canceled")
end)

test("DISABLED: a debounced set-log line is settled, its timer canceled, with the addon", function()
    -- The per-path [Set] debounce (settings/SchemaSetup.lua's logSet) is armed only while the debug
    -- log is on. It used to be a C_Timer.After, so a stand-down inside its window left it armed
    -- (KCD-3). The line is logged at once instead, and the timer goes.
    --
    -- red under: arm logSet's debounce with C_Timer.After again
    local inst = baseline()
    local NS, mocks = inst.NS, inst.mocks
    NS.State.debug = true
    NS.Settings.Helpers.SetAndRefresh("locked", false)
    assertTrue(#mocks.__timers() > 0, "sanity: the set-log debounce is armed")
    setEnabled(inst, false, true)
    assertEqual(#mocks.__timers(), 0, "a disabled addon must leave no set-log debounce armed")
    assertTrue(NS.DebugLog:FindLine("[Set] locked = false"), "the pending line was logged, not lost")
end)

test("DISABLED: the cast bar's hold timer is canceled with the addon", function()
    -- Step 4 for SC-9's *Hold after a cast ends*, up to 3 seconds. The hold used to be a
    -- C_Timer.After guarded by a token: the stand-down dropped the token, and the callback still
    -- woke once to find nothing to do (KICKCD-F-01).
    --
    -- red under: arm the hold with C_Timer.After again, or drop the cancel from Castbar:Stop
    local inst = baseline()
    local NS, mocks = inst.NS, inst.mocks
    NS.db.profile.locked, NS.db.profile.visibility = true, "always"
    NS.db.profile.units.target.castbar.holdAfterEnd = 3
    mocks.UnitExists = function() return true end
    mocks.UnitIsDead = function() return false end
    mocks.UnitCanAttack = function() return true end
    mocks.UnitCastingInfo = function()
        return "Polymorph", "d", "tex", 1, 4, false, "cast-1", false, 118
    end
    mocks.UnitCastingDuration = function()
        return {
            GetTotalDuration     = function() return 3 end,
            GetElapsedDuration   = function() return 1 end,
            GetRemainingDuration = function() return 2 end,
        }
    end
    local CB = NS:GetModule("Castbar")
    local bar = CB:GetInstance("target")
    CB:Reevaluate(bar)
    assertTrue(bar.current ~= nil, "sanity: the cast started")
    mocks.__flushTimers()
    mocks.UnitCastingInfo = function() return nil end
    CB:OnCastStop("UNIT_SPELLCAST_STOP", "target")
    -- The cast's OnUpdate leaves the live set as the hold's timer joins it, so a live count alone
    -- would not say which one is there: look for the hold's own delay on the queue.
    local held = 0
    for _, t in ipairs(mocks.__timers) do if t.delay == 3 then held = held + 1 end end
    assertEqual(held, 1, "sanity: the ended cast armed its 3 second hold")
    assertTrue(bar.frame:IsShown(), "sanity: the held bar is on screen")

    setEnabled(inst, false, true)
    assertEqual(#mocks.__timers(), 0, "a disabled addon must leave the cast bar's hold canceled")
end)

test("DISABLED: every frame that was on screen is off it", function()
    -- Step 5, and it is enforced at the SOURCE rather than by hiding: the show ladders' first rung
    -- asks the latch (NS.IsDown), so a combat transition, a target swap or a settings change cannot
    -- re-show a grid behind the switch's back. This case measures the OUTCOME; the "settings change
    -- while disabled" case further down measures that it holds afterwards.
    local inst = baseline()
    local before = shownFrames(inst)
    setEnabled(inst, false)
    for _, f in ipairs(before) do
        assertFalse(f:IsVisible(), "a frame the addon was drawing is still on screen")
    end
end)

-- ---------------------------------------------------------------------------
-- Step 6: fire everything at it anyway
-- ---------------------------------------------------------------------------

--- Fire `event` AT `target` whether or not it is still registered.
---
--- THE FALSIFICATION HALF, and it is not a convenience. `mocks.__fire` over an empty registry runs
--- nothing, so "no write, no line, no frame shown" is true of a correctly stood-down addon AND of a
--- harness that has lost the ability to dispatch at all. Firing at a target whose registration has
--- been REMOVED is what proves a survivor would have been caught: the handler is still there, it is
--- simply no longer reachable from the client, and this reaches it anyway.
---
--- Frames go through the host mock's own `_fire` rather than the kit's `__fireUnconditional`,
--- because this addon's frames keep their scripts as a LIST (HookScript stacks them) and the kit's
--- helper expects the single-function shape.
---
--- Answers how many handlers it reached, 1 or 0 (testing-§12): a 0 means the harness had nothing to
--- fire at, not that the addon is quiet, so step 6 asserts the count per recorded registration.
local function fireAt(inst, target, event, ...)
    if type(target) ~= "table" then return 0 end
    if target._fire then
        if not target._onevent then return 0 end
        target:_fire(event, ...)
        return 1
    end
    return inst.mocks.__fireUnconditional(target, event, ...) or 0
end

test("DISABLED: firing every event it USED to watch changes nothing", function()
    -- Step 6. The client will not fire these -- nothing is registered -- but a survivor would still
    -- be reached, so they are fired at the recorded targets directly. Three things must not happen:
    -- a SavedVariables write, a line to the player, or a frame coming back on screen.
    --
    -- PLAYER_REGEN_DISABLED is in the list BY NAME, and it is the one the rule was written for: the
    -- collection's live example is an addon that writes `locked = true` and prints to chat on
    -- entering combat while it is disabled, and the player's evidence that the addon is off is the
    -- absence of exactly that line.
    --
    -- red under: leave core/State.lua's combat listener registered in standDown -- the COMBAT_STATE
    -- publish then reaches the modules and the debug line reaches chat
    local inst = baseline()
    local recorded = {}
    local bus = inst.mocks.__msgRegistry or {}
    for _, reg in ipairs(inst.mocks.__registrationSet()) do
        -- A bus message's handler is the callable CallbackHandler stored, which unregister drops:
        -- taken NOW, while it is live, so the stood-down addon's handler can still be reached below.
        local fn = reg.kind == "message" and bus[reg.event] and bus[reg.event][reg.target] or nil
        recorded[#recorded + 1] = { target = reg.target, event = reg.event, unit = reg.unit, fn = fn }
    end
    setEnabled(inst, false)

    local before = svSnapshot(inst)
    local shownBefore = #shownFrames(inst)
    local unreached = {}
    local lines = say(inst, function()
        for _, reg in ipairs(recorded) do
            -- red under: a fireAt that dispatches nothing (the count is 0 for every registration)
            local n
            if reg.fn then reg.fn(reg.event); n = 1
            else n = fireAt(inst, reg.target, reg.event, reg.unit or "target") end
            if n < 1 then unreached[#unreached + 1] = tostring(reg.event) end
        end
        -- Named explicitly, in both directions, whether or not the survey happened to carry them.
        for _, ev in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD" }) do
            inst.mocks.__fire(ev)
            for _, reg in ipairs(recorded) do fireAt(inst, reg.target, ev) end
        end
        inst.mocks.__flushTimers()
    end)

    -- slash-commands-§7 step 6's falsification half: every recorded registration's handler was
    -- REACHED, so the silence below is the addon's and not the harness's.
    assertTrue(#recorded > 0, "sanity: the enabled addon recorded registrations to fire at")
    assertEqual(#unreached, 0, "fired at a handler the harness could not reach: " .. table.concat(unreached, ", "))
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(#writes, 0, "a disabled addon wrote to SavedVariables: " .. table.concat(writes, ", "))
    assertEqual(#lines, 0, "a disabled addon spoke to the player: " .. table.concat(lines, " / "))
    assertEqual(#shownFrames(inst), shownBefore, "a disabled addon put a frame back on screen")
    assertEqual(#inst.mocks.__timers(), 0, "a disabled addon armed a timer in response to an event")
    assertEqual((select(2, registrations(inst))), 0, "and it re-registered nothing")
end)

test("DISABLED: a settings change does not bring it back", function()
    -- The other half of "enforced at the source". A player who turns the addon off then goes and
    -- changes something is the ordinary case, and a CONFIG_CHANGED that reached EnableUnit would
    -- re-arm every per-unit cast filter on an addon that is supposed to be inert.
    --
    -- red under: restore `if NS.Perf and NS.Perf.suspended then return end` to ReconcileUnits --
    -- the perf hold is not taken here, so that guard reads false and the frames come back
    local inst = baseline()
    setEnabled(inst, false)
    local H = inst.NS.Settings.Helpers
    H.SetAndRefresh("units.focus.enabled", true)
    H.SetAndRefresh("icons.size", 40)
    inst.mocks.__flushTimers()
    assertEqual((select(2, registrations(inst))), 0,
        "a settings change re-registered a disabled addon: " .. survivors(inst))
    assertEqual(#shownFrames(inst), 0, "and it put the grid back on screen")
end)

-- ---------------------------------------------------------------------------
-- Step 7: the slash surface -- UNCHANGED, and that is the ruling
-- ---------------------------------------------------------------------------
--
-- This step is NOT the stand-down: steps 1-6 are, and a green step 7 says nothing about whether the
-- addon is inert. What it pins is the surface the standard reversed at v2.57.0 after narrowing it at
-- v2.56.0: every reserved verb answers normally while disabled and the bare `/kcd` opens the panel,
-- because a player must be able to read and repair settings, and reach the panel, while the addon is
-- off -- which is precisely when they are most likely to need to.

--- The live set: the library's thirteen reserved verbs plus this addon's `spells`, `profile` and `probe`,
--- TYPED here rather than read off the addon, so that the two lists have to be changed together. A
--- verb added to the addon's live set and not to this one goes red; a new FEATURE verb is refused by
--- default and passes without a word.
local LIVE = {
    "help", "config", "version", "enable", "disable", "debug", "diagnostics", "perf",
    "get", "set", "list", "reset", "resetall", "spells", "profile", "probe",
}

test("DISABLED: every reserved verb still answers, and the bare /kcd opens the panel", function()
    -- red under: passing a NARROWED `liveVerbs` in settings/Slash.lua, which is what v2.56.0 asked
    -- for and v2.57.0 reversed; or dropping `spells`, `profile` or `probe` from NS.EXTRA_LIVE_VERBS
    local inst = baseline()

    for _, verb in ipairs(LIVE) do
        -- Re-disabled before EVERY verb, and checked: `enable` turns the addon back on and
        -- `resetall` restores the default `enabled = true`, so without this every verb after them
        -- in the list would be dispatched to an ENABLED addon and could not go red here.
        setEnabled(inst, false)
        assertEqual(inst.NS.MasterEnabled(), false, "sanity: `/kcd " .. verb .. "` must be dispatched while disabled")
        local lines = say(inst, function() inst.NS:OnSlashCommand(verb) end)
        if verb == "help" then
            -- `help` CARRIES the refusal line, under its header, and that is not a refusal OF help:
            -- the index prints in full, because the player has to be able to SEE `enable` in it.
            assertTrue(#lines > 5, "`/kcd help` must still print the whole index")
        else
            for _, line in ipairs(lines) do
                assertNil(line:find("is disabled", 1, true), "`/kcd " .. verb .. "` refused: " .. line)
            end
        end
    end

    -- The bare command, which is the case that settled the reversal: it opens the settings panel,
    -- the one surface a player uses to switch a disabled addon back on by hand.
    setEnabled(inst, false)
    local opened, realOpen = 0, inst.NS.OpenSettings
    inst.NS.OpenSettings = function(self) opened = opened + 1; return realOpen(self) end
    say(inst, function() inst.NS:OnSlashCommand("") end)
    inst.NS.OpenSettings = realOpen
    assertEqual(opened, 1, "the bare `/kcd` must open the panel while disabled")
end)

test("DISABLED: a feature verb refuses on ONE line and reaches no write seam", function()
    -- slash-commands-§2's SHOULD, which this addon adopts: `lock`, `unlock`, `toggle` and `resetposition` drive the
    -- display -- unlocking IS this addon's preview (the launcher menu's Locked entry) -- and with the addon off
    -- there is no grid to unlock. Driven off NS.COMMANDS rather than a typed list, so the next verb
    -- added to the addon is covered here the day it lands.
    local inst = baseline()
    setEnabled(inst, false)
    local live = {}
    for _, verb in ipairs(LIVE) do live[verb] = true end

    local Sl = inst.mocks.LibStub("LibKa0s-Slash-1.0", true)
    local expected = Sl.DISABLED_LINE_FORMAT:format("Ka0s KickCD", "/kcd enable")

    local refused = 0
    for _, entry in ipairs(inst.NS.COMMANDS) do
        local verb = entry[1]
        if not live[verb] then
            refused = refused + 1
            local before = svSnapshot(inst)
            local lines = say(inst, function() inst.NS:OnSlashCommand(verb) end)
            assertEqual(#lines, 1, "`/kcd " .. verb .. "` must answer on exactly one line")
            assertEqual(lines[1], expected, "and it must be the collection's line, byte for byte")
            local writes = svDiff(before, svSnapshot(inst))
            assertEqual(#writes, 0, "`/kcd " .. verb .. "` wrote: " .. table.concat(writes, ", "))
        end
    end
    assertTrue(refused > 0, "sanity: this addon HAS feature verbs, so the SHOULD is testable here")
end)

test("PERF HOLD: a feature verb answers the perf line on ONE line, never the disabled line", function()
    -- slash-commands-§7, *Which refusal, by hold* (step 7's second half): enabled, the `perf` hold
    -- alone taken, a feature verb answers `Not available during a performance capture.` and writes
    -- nothing; with `disabled` taken too, the disabled line wins. Through Slash minor 24's
    -- descriptor `isPerfHeld` (LibKa0s v1.129.0), asked at dispatch time.
    -- red under: no `isPerfHeld` in settings/Slash.lua's descriptor (the verb then acts)
    local inst = baseline()
    setEnabled(inst, true)
    local lc = inst.NS.Lifecycle
    lc:Set(inst.NS.HOLD_PERF, true)
    lc:Reevaluate()
    assertTrue(lc:IsHeld(inst.NS.HOLD_PERF) and not lc:IsHeld("disabled"), "sanity: the perf hold alone")
    local Sl = inst.mocks.LibStub("LibKa0s-Slash-1.0", true)
    local before = svSnapshot(inst)
    local lines = say(inst, function() inst.NS:OnSlashCommand("unlock") end)
    assertEqual(#lines, 1, "`/kcd unlock` under the perf hold must answer on exactly one line")
    T.assertLibraryConstant(lines[1], "LibKa0s-Slash-1.0", "PERF_HELD_LINE")
    assertEqual(lines[1], "Not available during a performance capture.", "the collection's wording")
    assertNil(lines[1]:find("is disabled", 1, true), "never the disabled line under the perf hold alone")
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(#writes, 0, "`/kcd unlock` under the perf hold wrote: " .. table.concat(writes, ", "))
    -- Both holds: the disabled line wins.
    setEnabled(inst, false)
    assertTrue(lc:IsHeld(inst.NS.HOLD_PERF) and lc:IsHeld("disabled"), "sanity: both holds")
    lines = say(inst, function() inst.NS:OnSlashCommand("unlock") end)
    assertEqual(#lines, 1)
    assertEqual(lines[1], Sl.DISABLED_LINE_FORMAT:format("Ka0s KickCD", "/kcd enable"), "the disabled line wins")
    lc:Set(inst.NS.HOLD_PERF, false)
    lc:Reevaluate()
end)

test("DISABLED: both diagnostics forms write the report and stand nothing up", function()
    -- debug-logging-§14: the report is how a player shows what a disabled addon is doing, so it
    -- runs while disabled through BOTH `/kcd diagnostics` and `/kcd debug diagnostics`, and reads
    -- only: the registration set, the holds and SavedVariables are where they were.
    -- red under: `diagnostics` missing from the live set (the library's gate refuses it), or the
    -- `debug` handler not testing the word (it toggles the window and prints the list instead)
    local inst = baseline()
    setEnabled(inst, false)
    local D = inst.NS.DebugLog
    for _, form in ipairs({ "diagnostics", "debug diagnostics" }) do
        local _, regs = registrations(inst)
        local holds = table.concat(inst.NS.Lifecycle:Holds(), ",")
        local before, size = svSnapshot(inst), D:BufferSize()
        local lines = say(inst, function() inst.NS:OnSlashCommand(form) end)
        for _, line in ipairs(lines) do
            assertNil(line:find("is disabled", 1, true), "`/kcd " .. form .. "` refused: " .. line)
        end
        assertTrue(D:BufferSize() > size, "`/kcd " .. form .. "` wrote nothing to the console")
        assertTrue(D:FindLine("Ka0s KickCD diagnostics end:") ~= nil, "the report reached its end")
        local _, after = registrations(inst)
        assertEqual(after, regs, "`/kcd " .. form .. "` changed the registration count")
        assertEqual(table.concat(inst.NS.Lifecycle:Holds(), ","), holds, "the holds moved")
        local writes = svDiff(before, svSnapshot(inst))
        assertEqual(#writes, 0, "`/kcd " .. form .. "` wrote: " .. table.concat(writes, ", "))
    end
end)

-- ---------------------------------------------------------------------------
-- Step 8: the launcher
-- ---------------------------------------------------------------------------

-- The library's MenuUtil stand-in (LibKa0s tests/mock_menu.lua, copied whole), installed per
-- instance; the library resolves it at click time.
local MockMenu = assert(loadfile(T.root .. "/tests/mock_menu.lua"))()
local OWNER = { __name = "LibDBIcon10_KickCD" }

test("DISABLED: the launcher's LEFT click opens the settings panel and writes nothing", function()
    -- launcher-§2 (v2.67.0): the left button opens the panel on every addon, in either state. The
    -- panel is setup, not a feature, and it is one of the two routes slash-commands-§7 nominates
    -- for reaching an addon that is off. Opening it writes nothing.
    --
    -- red under: a left click that still drives the lock -- the audit found an addon whose minimap
    -- button writes the stored tree of an addon the player switched off
    local inst = baseline()
    setEnabled(inst, false)
    local opened, realOpen = 0, inst.NS.OpenSettings
    inst.NS.OpenSettings = function(self) opened = opened + 1; return realOpen(self) end
    local before = svSnapshot(inst)
    say(inst, function() inst.NS.Launcher:Object().OnClick(OWNER, "LeftButton") end)
    inst.NS.OpenSettings = realOpen
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(opened, 1, "left-click must open the settings panel while disabled")
    assertEqual(#writes, 0, "the click wrote SavedVariables: " .. table.concat(writes, ", "))
end)

test("DISABLED: the RIGHT click's menu keeps Enabled live and grays Locked", function()
    -- launcher-§2 (v2.67.0): while disabled the Locked entry drives a feature, so the library grays
    -- it with the note in its label and a click on it calls nothing -- not even one the client
    -- dispatched despite the gray (ForceClick reaches the library's own gate). Enabled stays live,
    -- and is the way back.
    -- red under: a host toggleLock that ignores the library's gray, or a host-built menu
    local inst = baseline()
    setEnabled(inst, false)
    local menu = MockMenu(inst.mocks)
    say(inst, function() inst.NS.Launcher:Object().OnClick(OWNER, "RightButton") end)
    local m = menu.last
    assertTrue(m ~= nil, "right-click must open the options menu while disabled")
    local texts = m:Texts()
    assertEqual(texts[1], "Enabled")
    assertEqual(texts[2], "Locked (enable the addon first)")
    assertFalse(m:Find("Enabled").enabled == false, "Enabled must stay clickable")
    assertEqual(m:Find("Locked").enabled, false, "Locked must be grayed")
    -- Sim mode drives a feature too (Launcher minor 7, core/LauncherSetup.lua's isSimMode /
    -- toggleSim), so the library grays it the same way.
    -- red under: a host toggleSim that ignores the library's gray
    assertEqual(m:Find("Sim mode").enabled, false, "Sim mode must be grayed")

    local before = svSnapshot(inst)
    say(inst, function() m:Click("Locked") end)
    say(inst, function() m:ForceClick("Locked") end)
    say(inst, function() m:Click("Sim mode") end)
    say(inst, function() m:ForceClick("Sim mode") end)
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(#writes, 0, "a grayed Locked or Sim mode wrote: " .. table.concat(writes, ", "))
    assertFalse(inst.NS.IsSimMode(), "a grayed Sim mode opened nothing")

    say(inst, function() m:Click("Enabled") end)
    assertTrue(inst.NS.db.profile.enabled, "the menu's Enabled turns the addon back on")
end)

-- ---------------------------------------------------------------------------
-- Step 9: back up, from CURRENT state
-- ---------------------------------------------------------------------------

test("DISABLED: a running Forever probe stops with the addon: no registration, no timer, no write", function()
    -- slash-commands-§7 (What MUST stand down) has no carve-out for a debug recorder: the probe's
    -- twelve events, its post-cast read and its db.global.probe writes all go with the addon (KCD-2,
    -- KCD-6). The post-cast read is ARMED first, so "no timer" can fail.
    --
    -- red under: drop the NS.Probe.Stop call from core/LifecycleSetup.lua's standDown
    local inst = baseline()
    local P = inst.NS.Probe
    assertTrue(P.Start(), "sanity: the probe starts on an enabled addon")
    P.OnEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1766)
    assertTrue(#inst.mocks.__timers() > 0, "sanity: the post-cast read is armed")

    setEnabled(inst, false, true)
    assertFalse(P.IsRunning(), "the stand-down stops the probe")
    local _, n = registrations(inst)
    assertEqual(n, 0, "a disabled addon's probe must be registered for nothing; still live: " .. survivors(inst))
    assertEqual(#inst.mocks.__timers(), 0, "the probe's post-cast read must be canceled")

    local before = svSnapshot(inst)
    inst.mocks.__fireEvent("PLAYER_REGEN_DISABLED")
    P.OnEvent("PLAYER_REGEN_DISABLED")
    -- Defense in depth: even a running flag left set records nothing while the addon stands down.
    P._state.running = true
    assertNil(P.Record("combat", {}), "a stood-down addon records nothing")
    P._state.running = false
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(#writes, 0, "a stood-down probe wrote: " .. table.concat(writes, ", "))
end)

test("DISABLED: `debug probe start` refuses on the disabled line and writes nothing", function()
    -- red under: drop the IsDown refusal from modules/Probe.lua's P.Start
    local inst = baseline()
    setEnabled(inst, false)
    local Sl = inst.mocks.LibStub("LibKa0s-Slash-1.0", true)
    local expected = Sl.DISABLED_LINE_FORMAT:format("Ka0s KickCD", "/kcd enable")
    local before = svSnapshot(inst)
    for _, line in ipairs({ "debug probe start", "probe start" }) do
        -- `probe` is a live verb (KCD-7), so the refusal is P.Start's own, on the same line.
        local lines = say(inst, function() inst.NS:OnSlashCommand(line) end)
        assertEqual(#lines, 1, "`/kcd " .. line .. "`: one line: " .. table.concat(lines, " / "))
        assertEqual(lines[1], expected, "the collection's disabled line, byte for byte")
        assertFalse(inst.NS.Probe.IsRunning(), "the probe did not start")
    end
    local _, n = registrations(inst)
    assertEqual(n, 0, "and registered nothing: " .. survivors(inst))
    local writes = svDiff(before, svSnapshot(inst))
    assertEqual(#writes, 0, "a refused start wrote: " .. table.concat(writes, ", "))
end)

test("RE-ENABLED: the registration set comes back, exactly", function()
    local inst, before, _, tOn = baseline()
    setEnabled(inst, false)
    setEnabled(inst, true)
    -- red under: a stand-up that re-arms a ticker the baseline did not hold, or loses one it did
    assertEqual(#inst.mocks.__timers(), tOn, "the armed-timer set comes back to T_on")
    local after = registrations(inst)
    for name, n in pairs(before) do
        assertEqual(after[name], n, "a registration did not come back: " .. name)
    end
    for name, n in pairs(after) do
        assertEqual(before[name] or 0, n, "a registration came back that was not there: " .. name)
    end
end)

--- The events core/SpellInput.lua's private target holds, sorted.
local function spellInputEvents(inst)
    local ev, out = inst.NS.SpellInput.__ev, {}
    for _, reg in ipairs(inst.mocks.__registrationSet()) do
        if reg.target == ev then out[#out + 1] = tostring(reg.event) end
    end
    table.sort(out)
    return table.concat(out, ",")
end

test("the Cooldown Manager cache's invalidator is in the set, and stands down with it", function()
    -- core/SpellInput.lua arms it at FILE LOAD, outside every module's Suspend.
    -- red under: dropping NS.SpellInput.StandDown from core/LifecycleSetup.lua.
    local inst = baseline()
    assertEqual(spellInputEvents(inst), "PLAYER_SPECIALIZATION_CHANGED,TRAIT_CONFIG_UPDATED",
        "an enabled addon keeps the cache honest")
    setEnabled(inst, false)
    assertEqual(spellInputEvents(inst), "", "a disabled addon holds none of it")
    setEnabled(inst, true)
    assertEqual(spellInputEvents(inst), "PLAYER_SPECIALIZATION_CHANGED,TRAIT_CONFIG_UPDATED",
        "and the stand-up puts it back")
end, T.RETAIL_ONLY)

test("DISABLED at a combat /reload: the parked options build registers no Spells-page events", function()
    -- Under InCombatLockdown the library parks CreateOptionsPanel (OptionsRegistry minor 24) and
    -- replays it at PLAYER_REGEN_ENABLED, AFTER OnEnable took the disabled hold. The replay builds
    -- the Spells page, whose ensurePanel calls Spells.RegisterPanelEvents (KCD-11).
    --
    -- red under: drop the NS.IsDown early return from settings/Spells.lua's RegisterPanelEvents
    local inCombat = true
    local inst = T.load(true, true, function(m)
        m.KickCDDB = { global = { schemaVersion = 10 }, profiles = { Default = { enabled = false } } }
        m.InCombatLockdown = function() return inCombat end
    end)
    local NS, mocks = inst.NS, inst.mocks
    assertTrue(NS.IsDown(), "sanity: the stored switch took the disabled hold at login")
    local O = mocks.LibStub("LibKa0s-Options-1.0")
    assertTrue(#O.__parkedPanels > 0, "sanity: the options registration is parked for combat's end")
    inCombat = false
    O.__OnParkEvent("PLAYER_REGEN_ENABLED")
    mocks.__flushTimers()
    assertEqual(#O.__parkedPanels, 0, "sanity: the parked registration replayed")
    local live = {}
    for _, reg in ipairs(mocks.__registrationSet()) do
        if NS.Settings.SpellsPanel.__ev ~= nil and reg.target == NS.Settings.SpellsPanel.__ev then
            live[#live + 1] = tostring(reg.event)
        end
    end
    assertEqual(#live, 0, "a stood-down addon's Spells page registered: " .. table.concat(live, ", "))
    local _, n = registrations(inst)
    assertEqual(n, 0, "and the whole set stays empty: " .. survivors(inst))

    -- The up edge puts the page's subscriptions back (Spells.StandUp).
    setEnabled(inst, true)
    local back = 0
    for _, reg in ipairs(mocks.__registrationSet()) do
        if reg.target == NS.Settings.SpellsPanel.__ev then back = back + 1 end
    end
    assertEqual(back, 7, "the enable re-registers the page's five events and two messages")
end)

test("RE-ENABLED: it rebuilds from CURRENT state, not from a snapshot", function()
    -- performance-§6, applied to the latch in full. A setting changed while the addon was down has to
    -- be reflected when it comes back, which is why standUp rebuilds rather than replaying what was
    -- live on the way down.
    --
    -- red under: an IconGrid:Resume that restores `inst.enabled` from a snapshot instead of asking
    -- NS.Units.IsEnabled now
    local inst = baseline()
    local H = inst.NS.Settings.Helpers
    H.SetAndRefresh("units.focus.enabled", false)
    inst.mocks.__flushTimers()
    local withoutFocus = select(2, registrations(inst))

    setEnabled(inst, false)
    H.SetAndRefresh("units.focus.enabled", true)   -- changed WHILE it is off
    setEnabled(inst, true)

    local withFocus = select(2, registrations(inst))
    assertTrue(withFocus > withoutFocus,
        "the rebuilt set must reflect the setting as it is NOW: " .. withoutFocus .. " -> " .. withFocus)
end)

test("two disable/enable cycles create no frames", function()
    -- events-frames-taint-§1: the per-(module, unit) cast filter frame is RE-ARMED across a
    -- disable/enable cycle, never rebuilt. The registration set above cannot see this -- an orphaned
    -- frame with its events unregistered is invisible to it -- so the frame registry is counted.
    --
    -- red under: an EnableUnit that builds fresh dispatch frames per enable (+36 frames per cycle
    -- before KC-05: 8 IconGrid + 10 Castbar per unit, two units)
    local inst = baseline()
    local function slashCycle()
        say(inst, function() inst.NS:OnSlashCommand("disable") end)
        inst.mocks.__flushTimers()
        say(inst, function() inst.NS:OnSlashCommand("enable") end)
        inst.mocks.__flushTimers()
    end
    local function perfCycle()
        inst.NS.Perf.Suspend()
        inst.NS.Perf.Resume()
        inst.mocks.__flushTimers()
    end
    -- One warm-up of each first: the first perf arm lazily builds the debug window (nine frames,
    -- once per session), which is a one-time cost and not the per-cycle leak this case is about.
    slashCycle()
    perfCycle()
    local before = #inst.mocks.__frames
    for _ = 1, 2 do slashCycle() end
    for _ = 1, 2 do perfCycle() end
    assertEqual(#inst.mocks.__frames - before, 0,
        "a disable/enable or suspend/resume cycle created frames")
    assertTrue(inst.mocks.__countFramesFor("UNIT_SPELLCAST_START") > 0,
        "sanity: the cast filters are armed again after the last cycle")
end)

-- ---------------------------------------------------------------------------
-- Step 10: the latch -- two holds, and neither releases the other
-- ---------------------------------------------------------------------------

test("LATCH: releasing the perf hold does NOT resurrect a disabled addon", function()
    -- The trap slash-commands-§7 names, and it is reachable by a player rather than only in theory: `/kcd disable`
    -- is a LIVE verb, so it can be typed during a suspended arm, and a resume that called a bare
    -- stand-up would bring the addon back under a player who had just switched it off.
    --
    -- red under: a `StandUp()` called directly from either arm instead of release-and-re-evaluate
    local inst = baseline()
    inst.NS.Perf.Suspend()
    assertEqual((select(2, registrations(inst))), 0, "sanity: the perf hold stands it down")

    setEnabled(inst, false)                        -- now BOTH holds are taken
    inst.NS.Perf.Resume()                          -- release one
    assertEqual((select(2, registrations(inst))), 0,
        "releasing the perf hold resurrected an addon the player disabled: " .. survivors(inst))
    assertFalse(inst.NS.Perf.suspended, "and the perf hold really is released")

    setEnabled(inst, true)                         -- release the last one
    assertTrue((select(2, registrations(inst))) > 20, "and it stands up when the LAST hold goes")
end)

test("LATCH: the holds are order-independent", function()
    -- The same trap approached from the other side: disable first, suspend second, release the
    -- DISABLED hold, and the addon must stay down because the perf arm still holds it.
    --
    -- red under: a disable path that stands the addon up directly on its way out
    local inst = baseline()
    setEnabled(inst, false)
    inst.NS.Perf.Suspend()
    setEnabled(inst, true)
    assertEqual((select(2, registrations(inst))), 0,
        "enabling mid-capture resurrected a suspended addon: " .. survivors(inst))
    assertTrue(inst.NS.Perf.suspended, "sanity: the perf hold is still taken")

    inst.NS.Perf.Resume()
    assertTrue((select(2, registrations(inst))) > 20, "and it comes back when the capture ends")
end)

test("LATCH: a profile switch that flips `enabled` is honored", function()
    -- slash-commands-§7 keeps AceDB's profile callbacks alive for exactly this: `enabled` is a stored setting like
    -- any other, and a profile switch can flip it with no checkbox ticked and no verb typed.
    --
    -- Driven through the db's own reset, which is the one profile event this addon's mock models
    -- end to end: with `enabled` stored false, a reset restores the default (true) and the addon
    -- must stand back up off the callback alone.
    local inst = baseline()
    setEnabled(inst, false)
    assertEqual((select(2, registrations(inst))), 0, "sanity: it is down")

    inst.NS.db.ResetProfile()
    inst.mocks.__flushTimers()
    assertTrue(inst.NS.db.profile.enabled ~= false, "sanity: the reset restored the default")
    assertTrue((select(2, registrations(inst))) > 20,
        "a profile event that re-enabled the addon left it stood down")
end)

-- ---------------------------------------------------------------------------
-- The library-absent load: `/kcd disable` and `/kcd enable` still work (WS-02 route (a))
-- ---------------------------------------------------------------------------
--
-- `enabled` is a COMPOSED row, so a load without LibKa0s has no row for it. It is on
-- NS.Settings.WRITE_THROUGH, the degraded Slash stub's CliSet writes a bool literal for it
-- through the Schema stub, and the announce takes the disabled hold -- so the verbs keep the
-- addon's one switch two-way on the load that most needs it.

--- A library-absent, enabled, logged-in instance, like baseline() above.
local function degradedBaseline()
    local inst = T.load(true, true, nil, { libFiles = {} })
    inst.mocks.__fireEvent("PLAYER_LOGIN")
    inst.mocks.__flushTimers()
    return inst
end

test("DEGRADED: `/kcd disable` writes enabled = false, stands down, confirms, raises nothing", function()
    -- red under: the stub's CliSet answering "unavailable" for every path
    local inst = degradedBaseline()
    assertTrue((select(2, registrations(inst))) > 20, "sanity: the degraded load is up")
    local lines
    local ok, err = pcall(function()
        lines = say(inst, function() inst.NS:OnSlashCommand("disable") end)
    end)
    inst.mocks.__flushTimers()
    assertTrue(ok, "the verb raised: " .. tostring(err))
    assertEqual(inst.NS.db.profile.enabled, false, "the write landed")
    assertEqual((select(2, registrations(inst))), 0, "and the addon stood down: " .. survivors(inst))
    assertEqual(#lines, 1, "one confirmation line: " .. table.concat(lines, " / "))
    assertEqual(lines[1], "enabled = false")
end)

test("DEGRADED: `/kcd enable` brings it back up", function()
    local inst = degradedBaseline()
    say(inst, function() inst.NS:OnSlashCommand("disable") end)
    inst.mocks.__flushTimers()
    assertEqual((select(2, registrations(inst))), 0, "sanity: it is down")
    local lines = say(inst, function() inst.NS:OnSlashCommand("enable") end)
    inst.mocks.__flushTimers()
    assertEqual(inst.NS.db.profile.enabled, true, "the write landed")
    assertTrue((select(2, registrations(inst))) > 20, "and the addon stood back up")
    assertEqual(lines[1], "enabled = true")
end)
