-- tests/test_flow_traces.lua — debug-logging-§8 flow traces reachable headlessly
local T = _G.KICKCD_TEST
local test, assertTrue, assertEqual = T.test, T.assertTrue, T.assertEqual

test("OnProfileChanged logs a [Profile] line", function()
    local inst = T.load(true, true)
    local NS = inst.NS
    local Database = NS.Database
    inst.mocks.__flushTimers()
    NS.State.debug = true
    NS.DebugLog:Clear()
    Database:OnProfileChanged(nil, NS.db, "Raider")
    -- FindLine (not LastLine): OnProfileChanged's own SendMessage synchronously
    -- fans out to downstream subscribers (e.g. Cooldowns:Rebuild), which may
    -- log their own line after ours. We only assert OUR trace was emitted.
    assertTrue(NS.DebugLog:FindLine("[Profile] switched to 'Raider'"),
        "profile switch logs a [Profile] line naming the key")
    NS.State.debug = false   -- leave the shared/fresh instance clean
end)

-- ---------------------------------------------------------------------------
-- DL-KC-02: the debug-logging-§8 diagnosis lines and the §9 quiet steady state
-- ---------------------------------------------------------------------------
--
-- Each case below pins one line a support read of a pasted log depends on, or
-- pins that a repeating path stays SILENT when nothing it reports changed. The
-- quiet cases count the console's buffer across N passes: the console's `(xN)`
-- folding does not satisfy debug-logging-§9, so a folded repeat still has to fail them.

--- A fresh enabled instance with logging on and an empty console.
local function listening()
    local inst = T.load(true, true)
    local NS = inst.NS
    inst.mocks.__flushTimers()
    NS.DebugLog:SetEnabled(true)
    NS.DebugLog:Clear()
    return inst, NS
end

--- How many buffered lines contain `needle`, repeats included.
local function count(NS, needle)
    local n = 0
    for _, line in ipairs(NS.DebugLog.buffer) do
        if tostring(line):find(needle, 1, true) then n = n + 1 end
    end
    return n
end

local function entry(spellID) return { spellID = spellID, category = "interrupt", enabled = true } end

test("BuildActiveList writes ONE list summary for an unchanged list, however often it rebuilds", function()
    -- debug-logging-§9 quiet steady state: SPELLS_CHANGED fires several times at login and every
    -- `spells` write rebuilds, so an unchanged list must not log again.
    -- red under: logActiveList writing through NS.Debug rather than NS.DebugLog.DebugChanged
    local _, NS = listening()
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766), entry(47528) }
    local gi = IconGrid:GetInstance("target")
    for _ = 1, 6 do IconGrid:BuildActiveList(gi) end
    assertEqual(count(NS, "[IconGrid] [target] list HUNTER/"), 1, "one line for six identical rebuilds")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766) }
    IconGrid:BuildActiveList(gi)
    assertEqual(count(NS, "[IconGrid] [target] list HUNTER/"), 2, "a real change still logs")
    NS.DebugLog:SetEnabled(false)
end)

test("the list summary names the spells it could not draw and the duplicates it skipped", function()
    -- debug-logging-§8: the missing-icon answer. An unlearned choice-node sibling and a
    -- duplicated ID are both "the icon is not there"; the line says which.
    -- red under: drop the `trace.unknown` / `trace.dup` collection in seedList
    local inst, NS = listening()
    inst.mocks.C_SpellBook = { IsSpellKnown = function(id) return id ~= 47528 end,
                               IsSpellInSpellBook = function() return false end }
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766), entry(47528), entry(1766) }
    IconGrid:BuildActiveList(IconGrid:GetInstance("target"))
    assertTrue(NS.DebugLog:FindLine("1 icon(s) (1766); 1 not castable (47528); 1 duplicate spellID(s) skipped (1766)"),
        "the one summary carries drawn, not-castable and duplicate IDs")
    NS.DebugLog:SetEnabled(false)
end)

test("a cast bar logs its outcome once per change, not once per cast", function()
    -- debug-logging-§9 quiet steady state on a per-cast path, and debug-logging-§8's no-op reason: a bar the
    -- visibility mode suppressed says so, once.
    -- red under: logCastOutcome writing through NS.Debug rather than NS.DebugLog.DebugChanged
    local _, NS = listening()
    local Castbar = NS:GetModule("Castbar")
    NS.db.profile.locked, NS.db.profile.visibility = true, "always"
    local inst = Castbar:GetInstance("target")
    local rec = function()
        return { name = "Bolt", texture = "t", spellID = 1, notInterruptible = false, isChannel = false,
            duration = { GetTotalDuration = function() return 3 end,
                         GetElapsedDuration = function() return 1 end,
                         GetRemainingDuration = function() return 2 end } }
    end
    for _ = 1, 5 do Castbar:Start(inst, rec()); Castbar:Stop(inst) end
    assertEqual(count(NS, "[Castbar] [target] cast shown"), 1, "five shown casts are one line")
    NS.db.profile.visibility = "in_combat"
    NS.State.inCombat = false
    for _ = 1, 5 do Castbar:Start(inst, rec()) end
    assertEqual(count(NS, "[Castbar] [target] cast not shown: visibility in_combat"), 1,
        "the reason is named once, with the mode that did it")
    local noDuration = rec(); noDuration.duration = nil
    Castbar:Start(inst, noDuration)
    assertTrue(NS.DebugLog:FindLine("[Castbar] [target] cast skipped: the client returned no duration object"))
    NS.DebugLog:SetEnabled(false)
end)

test("a per-unit enable and disable edge is one line from each module", function()
    -- debug-logging-§8 diagnosis: the addon's own enable transitions. ReconcileUnits acts only
    -- on a mismatch, so a settings write that changes nothing logs nothing.
    -- red under: drop the `unit enabled` / `unit disabled` lines from EnableUnit / DisableUnit
    local _, NS = listening()
    local IconGrid, Castbar = NS:GetModule("IconGrid"), NS:GetModule("Castbar")
    NS.db.profile.units.focus.enabled = false
    IconGrid:ReconcileUnits(); Castbar:ReconcileUnits()
    assertTrue(NS.DebugLog:FindLine("[IconGrid] [focus] unit disabled"))
    assertTrue(NS.DebugLog:FindLine("[Castbar] [focus] unit disabled"))
    IconGrid:ReconcileUnits(); Castbar:ReconcileUnits()
    assertEqual(count(NS, "[focus] unit disabled"), 2, "a reconcile with no mismatch writes nothing")
    NS.db.profile.units.focus.enabled = true
    IconGrid:ReconcileUnits(); Castbar:ReconcileUnits()
    assertTrue(NS.DebugLog:FindLine("[IconGrid] [focus] unit enabled"))
    assertTrue(NS.DebugLog:FindLine("[Castbar] [focus] unit enabled"))
    NS.DebugLog:SetEnabled(false)
end)

-- The stand-down and stand-up edges are the library's lines since LibKa0s
-- v1.65.0 (Lifecycle minor 3): tests/test_library_lines.lua pins them landing in
-- this console, once each.

test("a rebuild that watches nothing says why, once for a repeated reason", function()
    -- debug-logging-§8's no-op reason for an empty grid, change-gated per debug-logging-§9: a slider drag
    -- rebuilds about twenty times a second.
    -- red under: Cooldowns:_logRebuildSkip writing through NS.Debug rather than DebugChanged
    local _, NS = listening()
    local Cooldowns = NS:GetModule("Cooldowns")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = nil
    for _ = 1, 5 do Cooldowns:Rebuild() end
    assertEqual(count(NS, "[Cooldowns] rebuild skipped: no stored spell list"), 1)
    NS.DebugLog:SetEnabled(false)
end)

test("Cooldowns:Refresh stays silent across passes that change nothing", function()
    -- debug-logging-§9 quiet steady state on the hottest path: SPELL_UPDATE_* fires many times
    -- a second in combat. Pinned rather than fixed: it already logs only material
    -- changes, and this keeps it that way.
    -- red under: log the `%d/%d changed` line when `logged == 0`
    local _, NS = listening()
    local Cooldowns = NS:GetModule("Cooldowns")
    Cooldowns:Rebuild()
    Cooldowns:Refresh()
    local before = NS.DebugLog:BufferSize()
    for _ = 1, 10 do Cooldowns:Refresh() end
    assertEqual(NS.DebugLog:BufferSize(), before, "ten unchanged polls added lines")
    NS.DebugLog:SetEnabled(false)
end)

test("a Clear re-arms the change-gated lines, so the next pass says where it stands", function()
    -- G2 of the LibKa0s debug-gaps run: the list, rebuild, cast-gate and
    -- cast-outcome lines are gated on the console (D.DebugChanged), which a
    -- Clear re-arms. The hand-rolled signatures they replaced never were, so a
    -- cleared console stayed silent until something changed.
    -- red under: any of the four gates kept on a field of its own
    local inst, NS = listening()
    local IconGrid, Cooldowns = NS:GetModule("IconGrid"), NS:GetModule("Cooldowns")
    local Castbar = NS:GetModule("Castbar")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766) }
    local gi = IconGrid:GetInstance("target")
    -- The cast gate reaches its log line on every pass only while the flag is
    -- secret (gateMoved stops a plain unchanged gate before the log), which is
    -- the path the console gate is there for: a boss chaining casts.
    local SECRET = {}
    inst.mocks.issecretvalue = function(v) return v == SECRET end
    inst.mocks.UnitCastingInfo = function() return "Bolt", nil, nil, nil, nil, nil, nil, SECRET end
    local realHostile = NS.State.IsHostileUnitCasting
    NS.State.IsHostileUnitCasting = function() return true end
    NS.db.profile.locked, NS.db.profile.visibility = true, "always"
    local bar = Castbar:GetInstance("target")
    local function rec()
        return { name = "Bolt", texture = "t", spellID = 1, notInterruptible = false, isChannel = false,
            duration = { GetTotalDuration = function() return 3 end,
                         GetElapsedDuration = function() return 1 end,
                         GetRemainingDuration = function() return 2 end } }
    end
    local LINES = {
        list    = "[IconGrid] [target] list HUNTER/",
        rebuild = "[Cooldowns] rebuild ",
        gate    = "[Cast] [target] cast gate: interruptible secret",
        outcome = "[Castbar] [target] cast shown",
    }
    --- One pass over the four gated paths, with nothing changed since the last.
    local function pass()
        IconGrid:BuildActiveList(gi)
        Cooldowns:Rebuild()
        IconGrid:RefreshAllGlows(gi)
        Castbar:Start(bar, rec()); Castbar:Stop(bar)
    end
    local function each(want, why)
        for name, needle in pairs(LINES) do
            assertEqual(count(NS, needle), want, name .. ": " .. why)
        end
    end
    pass(); pass()
    each(1, "one line for two unchanged passes")
    NS.DebugLog:Clear()
    pass()
    each(1, "the unchanged line is written again after a Clear")
    pass()
    each(1, "and it is quiet again after that")
    NS.State.IsHostileUnitCasting = realHostile
    NS.DebugLog:SetEnabled(false)
end)

test("a settings open refused in combat names the guard in the log", function()
    -- debug-logging-§8 diagnosis: refusals with the reason. Chat has the notice; the pasted
    -- log is what a report carries.
    -- red under: drop the `[Open] settings panel refused` line from NS:OpenSettings
    local _, NS = listening()
    NS.State.inCombat = true
    NS:OpenSettings()
    NS.State.inCombat = false
    assertTrue(NS.DebugLog:FindLine("[Open] settings panel refused: in combat"))
    NS.DebugLog:SetEnabled(false)
end)

test("the Cooldown Manager walk logs one build line, with the calls that raised", function()
    -- debug-logging-§8 diagnosis: a dependency's answer and the errors its pcalls caught, once
    -- per build; then the add it refuses names that gate.
    -- red under: drop logCmBuild from SpellInput.CooldownManagerSet, or the refusal line from Admissible
    local inst, NS = listening()
    local SI = NS.SpellInput
    SI.StandUp()
    inst.mocks.Enum = inst.mocks.Enum or {}
    inst.mocks.Enum.CooldownViewerCategory = { Essential = 0 }
    inst.mocks.C_CooldownViewer = {
        GetCooldownViewerCategorySet = function() return { 1, 2, 3 } end,
        GetCooldownViewerCooldownInfo = function(id)
            if id == 3 then error("bad cooldown id", 0) end
            return { spellID = 100 + id }
        end,
    }
    SI.CooldownManagerSet(); SI.CooldownManagerSet()
    assertEqual(count(NS, "[Spells] cooldown-manager set built: 2 spell(s); 1 viewer call(s) raised"), 1,
        "the memo means one build line")
    -- red under: drop noteError from collectCategorySpells, or the %s clause from logCmBuild
    assertEqual(count(NS, "1 viewer call(s) raised: GetCooldownViewerCooldownInfo: bad cooldown id"), 1,
        "the build line names the site and the message of the caught error")
    local ok = SI.Admissible(999, "HUNTER", NS.Const.SPEC.BEASTMASTERY)
    assertTrue(ok == false, "999 is not in the set")
    assertTrue(NS.DebugLog:FindLine("[Spells] add 999 to HUNTER/"), "the refusal is logged")
    assertTrue(NS.DebugLog:FindLine("refused: not in the cooldown-manager set"))
    inst.mocks.C_CooldownViewer = nil
    NS.DebugLog:SetEnabled(false)
end, T.RETAIL_ONLY)

test("a refused spell-list write names its guard, once, from the writer or the verb", function()
    -- debug-logging-§8 diagnosis: a command refused or a write rejected names the guard. The
    -- writer's line is shared by the Spells page and `/kcd spells`; the verb logs
    -- only the guards it owns (parse, usage, no list, db not ready).
    -- red under: drop refused() from core/Database.lua's writers, or refuse() from core/KickCD.lua's spells, lock or debug verbs
    local _, NS = listening()
    local DB, BM = NS.Database, NS.Const.SPEC.BEASTMASTERY
    assertTrue(DB:AddSpell("HUNTER", BM, 424240) ~= nil, "seed a list to refuse against")
    assertTrue(DB:RemoveSpell("HUNTER", BM, 424242) == false)
    assertTrue(NS.DebugLog:FindLine("[Spells] remove 424242 in HUNTER/"), "the writer names the act")
    assertEqual(count(NS, "refused: not in the list"), 1, "and the guard, once")
    assertTrue(DB:MoveSpell("HUNTER", BM, 1, 1) == false)
    assertTrue(NS.DebugLog:FindLine("refused: same position"))
    assertTrue(DB:MoveSpell("HUNTER", BM, 1, 999) == false)
    assertTrue(NS.DebugLog:FindLine("refused: index out of range"))
    assertTrue(DB:AddSpell("WARLORD", BM, 1) == nil)
    assertTrue(NS.DebugLog:FindLine("refused: unknown class"))
    NS:OnSlashCommand("spells add Zzqxnotaspell")
    assertTrue(NS.DebugLog:FindLine("[Spells] /kcd spells add refused: Unknown spell: Zzqxnotaspell"),
        "the verb names the parse failure")
    NS:OnSlashCommand("spells category 424240 bogus")
    assertTrue(NS.DebugLog:FindLine("[Spells] /kcd spells category refused: unknown category 'bogus'"))
    NS:OnSlashCommand("spells frobnicate")
    assertTrue(NS.DebugLog:FindLine("[Spells] /kcd spells frobnicate refused: unknown subcommand"))
    local db = NS.db
    NS.db = nil
    NS:OnSlashCommand("lock")
    NS.db = db
    assertTrue(NS.DebugLog:FindLine("[Set] /kcd lock refused: db not ready"), "a top-level host verb names its guard too")
    NS:OnSlashCommand("reset spells")
    assertTrue(NS.DebugLog:FindLine("[Set] /kcd reset spells refused: a retired page word, redirected"))
    NS:OnSlashCommand("debug frobnicate")
    assertTrue(NS.DebugLog:FindLine("[Debug] /kcd debug refused: unknown subcommand 'frobnicate'"),
        "a /kcd debug word it does not know names the word")
    local probe = NS.Compat.DebugInterrupt
    NS.Compat.DebugInterrupt = nil
    NS:OnSlashCommand("debug interrupt")
    NS.Compat.DebugInterrupt = probe
    assertTrue(NS.DebugLog:FindLine("[Debug] /kcd debug interrupt refused: Compat.DebugInterrupt unavailable"),
        "a debug topic with its module missing names what is missing")
    NS.DebugLog:SetEnabled(false)
end)

test("an optional library that did not load is named when logging is first turned on", function()
    -- debug-logging-§8 diagnosis: a dependency missing, once, at enable. Written at load with
    -- the flag off, so it goes through the console's at-enable queue and lands
    -- after the [Init] summary, once, not on every enable edge.
    -- red under: the OPTIONAL_LIBS walk in core/DebugLogSetup.lua writing through NS.Debug
    local inst = T.load(true, true, function(mocks) mocks.__libs["LibCustomGlow-1.0"] = nil end)
    local NS = inst.NS
    NS.DebugLog:Clear()
    NS.DebugLog:SetEnabled(true)
    assertEqual(count(NS, "[Init] LibCustomGlow-1.0 absent; no icon glows"), 1, "the missing glow library is named")
    assertEqual(count(NS, "LibSharedMedia-3.0 absent"), 0, "a library that loaded is not")
    NS.DebugLog:SetEnabled(false)
    NS.DebugLog:SetEnabled(true)
    assertEqual(count(NS, "LibCustomGlow-1.0 absent"), 1, "a second enable does not repeat it")
    NS.DebugLog:SetEnabled(false)
end)

-- ---------------------------------------------------------------------------
-- The debug coverage run of 2026-12-30 (docs/debug-coverage/), rows DC-3 and DC-8
-- ---------------------------------------------------------------------------

test("a cast that starts while the bar may not show says why, once per reason", function()
    -- debug-logging-§8: "my cast bar never shows" ends in nothing at the event, before
    -- Castbar:Start is reached, so the reason has to be written there.
    -- red under: OnCastStart and OnChannelStart returning before logCastOutcome
    local inst = T.load(true, true)
    local NS, m = inst.NS, inst.mocks
    m.__flushTimers()
    local p = NS.db.profile
    local bar = NS.Units.Castbar("target")
    p.locked = true
    NS.State.inCombat = false
    m.UnitExists = function(u) return u == "target" end
    m.UnitCastingDuration = function()
        return { GetTotalDuration = function() return 3 end, GetElapsedDuration = function() return 1 end,
                 GetRemainingDuration = function() return 2 end }
    end
    local casting, hostile = true, true
    m.UnitCanAttack = function() return hostile end
    m.UnitCastingInfo = function(u)
        if casting and u == "target" then return "Bolt", "Bolt", 1, 0, 3000, false, "id", false, 686 end
    end
    m.UnitChannelInfo = function() return nil end
    local function start(event) NS.DeliverEvent(event or "UNIT_SPELLCAST_START", "target", "id", 686) end
    p.visibility = "in_combat"
    start()
    assertEqual(#NS.DebugLog.buffer, 0, "nothing is written with logging off")
    NS.State.debug = true
    NS.DebugLog:Clear()
    local function says(reason)
        for _ = 1, 100 do start() end
        assertEqual(count(NS, "[Castbar] [target] cast not shown: " .. reason), 1, reason .. ": once for 100 casts")
    end
    says("visibility in_combat")
    p.visibility, bar.enabled = "always", false
    says("cast bar off")
    p.visibility, bar.enabled, hostile = "target_casting_interruptible", true, false
    says("visibility target_casting_interruptible")
    p.visibility, hostile, casting = "always", true, false
    says("the client returned no cast")
    NS.DebugLog:Clear()
    start("UNIT_SPELLCAST_CHANNEL_START")
    assertEqual(count(NS, "[Castbar] [target] cast not shown: the client returned no cast"), 1, "a channel says it too")
    casting = true
    start()
    assertEqual(count(NS, "[Castbar] [target] cast shown"), 1, "and a shown cast is the line it always was")
end)

test("a loading screen is one line, from one handler", function()
    -- debug-logging-§8 diagnosis: a loading screen the addon reacts to is an edge. Four modules
    -- refresh on it; the line is the tracker's alone.
    -- red under: no line in Cooldowns:OnPlayerEnteringWorld, or one in each module
    local inst = T.load(true, true)
    local NS = inst.NS
    inst.mocks.__flushTimers()
    NS.DeliverEvent("PLAYER_ENTERING_WORLD")
    assertEqual(#NS.DebugLog.buffer, 0, "nothing is written with logging off")
    NS.State.debug = true
    NS.DebugLog:Clear()
    NS.DeliverEvent("PLAYER_ENTERING_WORLD")
    assertEqual(count(NS, "loading screen"), 1)
    assertTrue(NS.DebugLog:FindLine("[State] loading screen: spells, grids, cast bars and labels refreshed"))
end)

--- How many `tostring` calls `file` makes while `fn` runs.
local function textsBuilt(file, fn)
    local real, n = _G.tostring, 0
    _G.tostring = function(...)
        if debug.getinfo(2, "S").short_src:find(file, 1, true) then n = n + 1 end
        return real(...)
    end
    local ok, err = pcall(fn)
    _G.tostring = real
    if not ok then error(err, 0) end
    return n
end

test("an icon list rebuild builds no list text while logging is off, and the same line while it is on", function()
    -- debug-logging-§4 and §9: the class and spec head is read by the debug line alone.
    -- red under: BuildActiveList joining the head before it knows whether logging is on
    local _, NS = listening()
    local IconGrid, spells = NS:GetModule("IconGrid"), NS.db.profile.spells.HUNTER
    local spec = NS.Const.SPEC.BEASTMASTERY
    local gi = IconGrid:GetInstance("target")
    local function build() return textsBuilt("IconGrid.lua", function() IconGrid:BuildActiveList(gi) end) end
    spells[spec] = { entry(1766), entry(47528) }
    NS.DebugLog:SetEnabled(false)
    NS.DebugLog:Clear()
    assertEqual(build(), 0, "texts built with logging off")
    assertEqual(#gi.ordered, 2, "the grid still lists both spells")
    spells[spec] = nil
    assertEqual(build(), 0, "texts built with logging off and no stored list")
    assertEqual(#NS.DebugLog.buffer, 0, "nothing is written with logging off")
    NS.DebugLog:SetEnabled(true)
    assertTrue(build() > 0, "sanity: the count sees the texts a listening console gets")
    assertEqual(count(NS, "[IconGrid] [target] list HUNTER/" .. spec .. " (no stored list): 0 icon(s) ()"), 1)
    spells[spec] = { entry(1766), entry(47528) }
    build()
    assertEqual(count(NS, "[IconGrid] [target] list HUNTER/" .. spec .. ": 2 icon(s) (1766,47528); 0 not castable"), 1)
    NS.DebugLog:SetEnabled(false)
end)
