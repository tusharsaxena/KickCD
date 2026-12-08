-- tests/perf.lua — the offline scenario runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE. `lua tests/run.lua` does not invoke this and no commit
-- depends on it. What it asserts is the DETERMINISTIC half — WoW API calls and bytes allocated per
-- iteration — never wall-clock time, which varies with the machine and the CPU governor and would
-- turn this into a flake generator nobody reads.
--
-- Timings are printed for orientation ONLY. Read them as ratios between scenarios inside one run,
-- never as absolute numbers to compare across machines.
--
-- Why these scenarios: KickCD's cost is not driven by frame rate. Until KickCD#9 it was driven by
-- C_Spell.GetSpellCooldownDuration minting a FRESH handle on every call (docs/midnight-quirks.md):
-- Cooldowns:StateChanged compared handle identity, so the whole spellPoll -> spellState ->
-- iconApply chain re-ran ~10x/second per watched spell per enabled unit. Since KickCD#9 the emit
-- carries only a plain state change and the 0.1s ticker owns time, so the steady state is
-- spellPoll (still event-rate) plus one ticker pass (cdText) per icon on a cooldown. Those are the
-- buckets core/PerfSetup.lua declares for the in-game probe, and what is measured here.
--
-- Output is the shared record schema, encoded by the SAME NS.Perf.EncodeJSON the in-game probe
-- uses, so an offline record and an in-game record are guaranteed to be the same shape.

local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/perf%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Loader  = dofile(root .. "/tests/_kit/loader.lua")
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)

-- Each dofile of the kit loader returns a FRESH table, so this runner sets its own addonName
-- rather than inheriting one from tests/run.lua. Chunks are called as ("KickCD", NS) to match the
-- client's `local addonName, NS = ...` header — core/PerfSetup.lua reads that first argument.
Loader.addonName = "KickCD"

-- ── arguments ───────────────────────────────────────────────────────────────────────────────

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write("usage: lua tests/perf.lua [--out <path>] [--label <text>]\n")
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────
--
-- Both load lists are DERIVED, never typed here (testing-§9). This runner is not executed by
-- `lua tests/run.lua`, so a hand-maintained list would rot silently while the allocation figures
-- it produces were still being read as evidence. The library half comes from LibKa0s.xml — the
-- file the TOC actually reaches — because omitting Core.lua does not fail loudly: Perf simply
-- refuses to register, NS.Perf becomes the degradation stub, and the zero-overhead scenario
-- quietly measures a stub with no probe in it.

-- THE CLIENT. Under `KA0S_KIT_CLIENT=forever` this runner loads the WoW Forever world exactly as
-- tests/run.lua's `{ world = "forever" }` does (the kit's forever profile stamped, then
-- tests/wow_mock_forever.lua), with a Rogue who knows every rank, so the Forever seed and the rank
-- resolver (core/SpellRanks.lua) are what is measured. Without the world, the Retail Hunter's spec
-- ids match no Forever seed and the grid has nothing to draw (KCD-5). The world needs only the kit's
-- secret simulator, loaded on its own: framework.lua would re-run this script under its guard.
local CLIENT = os.getenv("KA0S_KIT_CLIENT") == "forever" and "forever" or "retail"

local mocks = mockmod.build()
if CLIENT == "forever" then
    local Kit = {}
    dofile(root .. "/tests/_kit/secrets.lua")(Kit)
    local foreverWorld = assert(loadfile(root .. "/tests/wow_mock_forever.lua"))()
    Loader.makeEnv(mocks)
    Loader.MockClient.apply(mocks, "forever")
    foreverWorld.apply(mocks, Kit)
    mocks.__setForeverClass("ROGUE")
end
mocks._G = Loader.makeEnv(mocks)

local NS = {}
Loader.loadAll(Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml"), NS, mocks)
do
    local toc = Loader.tocFiles(root .. "/KickCD.toc")
    for i, rel in ipairs(toc) do toc[i] = root .. "/" .. rel end
    Loader.loadAll(toc, NS, mocks)
end

assert(NS.Perf and NS.Perf.Note, "NS.Perf did not resolve — the library load list is wrong")
assert(NS.Perf.SCHEMA, "NS.Perf is the degradation stub, not the library instance")

if CLIENT == "forever" then
    assert(NS.SpellRanksForever, "the Forever rank families did not load")
    for _, ranks in pairs(NS.SpellRanksForever) do mocks.__learn(ranks) end
end

pcall(NS.OnInitialize, NS)
NS:__enableAll()
if mocks.__flushTimers then mocks.__flushTimers() end

local Cooldowns = NS:GetModule("Cooldowns")
local IconGrid  = NS:GetModule("IconGrid")

-- Both units enabled is the default profile AND the worst realistic case: every SPELL_STATE fans
-- out to two grids.
local target = IconGrid:GetInstance("target")
assert(target and target.enabled, "the target grid did not come up — nothing to measure")

local SPELL_ID
for id in pairs(target.pool.active) do
    if not SPELL_ID or id < SPELL_ID then SPELL_ID = id end
end
assert(SPELL_ID, "the target grid has no active icons — the default spell list did not seed")

local icon = target.pool.active[SPELL_ID]

-- ── the API counting layer ──────────────────────────────────────────────────────────────────
--
-- Wrapped HERE rather than inside tests/wow_mock.lua on purpose: the gated suite must keep
-- measuring the addon, not a counting shim, and a mock that counted for everyone would be one more
-- thing every future case has to reason about. `_G.C_Spell` resolves through the mock table on
-- every read (the loader's env has no local capture), so replacing the functions after load is
-- enough — core/Compat.lua's every spell read lands on one of these.

local apiCalls = 0
for name, fn in pairs(mocks.C_Spell) do
    if type(fn) == "function" then
        mocks.C_Spell[name] = function(...) apiCalls = apiCalls + 1; return fn(...) end
    end
end
-- The spellbook reads, counted apart: on WoW Forever the rank resolver's availability questions land
-- here (core/Compat.lua's IsSpellAvailable), and the spellPollRanks scenario asserts their count.
local bookCalls = 0
for name, fn in pairs(mocks.C_SpellBook or {}) do
    if type(fn) == "function" then
        mocks.C_SpellBook[name] = function(...) bookCalls = bookCalls + 1; return fn(...) end
    end
end

-- ── measurement helpers ─────────────────────────────────────────────────────────────────────

local results  = {}
local failures = {}

local function assert_(cond, msg)
    if not cond then failures[#failures + 1] = msg end
    return cond
end

--- Run `fn` `iterations` times, reporting wall time, API calls and bytes allocated PER ITERATION.
---
--- The allocation figure is the load-bearing one. A full collect either side isolates the garbage
--- this path actually produces, and garbage per poll is what turns a cheap-looking function into a
--- frame-rate problem once it runs at 10 Hz per spell per unit in combat.
local function measure(name, iterations, fn)
    collectgarbage("collect")
    collectgarbage("collect")
    apiCalls, bookCalls = 0, 0
    local kbBefore = collectgarbage("count")
    local t0 = os.clock()
    for i = 1, iterations do fn(i) end
    local elapsed = os.clock() - t0
    local kbAfter = collectgarbage("count")

    local r = {
        name         = name,
        iterations   = iterations,
        totalMs      = elapsed * 1000,
        msPerIter    = (elapsed * 1000) / iterations,
        apiCalls     = apiCalls,
        apiPerIter   = apiCalls / iterations,
        bookPerIter  = bookCalls / iterations,
        bytesPerIter = ((kbAfter - kbBefore) * 1024) / iterations,
    }
    results[#results + 1] = r
    return r
end

--- A fresh SPELL_STATE payload for a spell parked on an unchanged cooldown — a brand-new
--- cdObject handle carrying the same plain fields, which is exactly what the live API hands back.
local function onCooldownState()
    return {
        spellID = SPELL_ID, ready = false, isActive = true,
        cdObject = mocks.__makeDurationObject(12), chargeCdObject = nil, charges = nil,
    }
end

-- ── scenarios ───────────────────────────────────────────────────────────────────────────────

local ITERS = 2000

-- 1. spellPoll — Cooldowns:Refresh over the whole watched set. The coalescer collapses a burst of
--    SPELL_UPDATE_* into one of these, so this is the per-frame ceiling of the polling half.
local watchedCount = 0
for _ in pairs(Cooldowns.watched) do watchedCount = watchedCount + 1 end
assert_(watchedCount > 0, "nothing is being watched — spellPoll would measure an empty loop")

local spellPoll = measure("spellPoll", ITERS, function()
    Cooldowns:Refresh()
end)
assert_(spellPoll.apiPerIter > 0, "spellPoll made no API calls — the counting layer is not attached")
assert_(spellPoll.apiPerIter == watchedCount * 3,
    ("spellPoll makes %.1f API calls/pass over %d watched spells, expected %d (3 per spell)")
        :format(spellPoll.apiPerIter, watchedCount, watchedCount * 3))

-- 1b. spellPollRanks — WoW Forever only (KCD-5): the same pass through the rank resolver
--     (core/SpellRanks.lua), which every row's cooldown, icon and availability go through. The
--     known set is cached per family, so a warm pass asks the spellbook only the live availability
--     of each row's base rank: ONE C_SpellBook read per watched spell, never a walk over its ranks.
--     The cold arm (the cache dropped before each pass, as SPELLS_CHANGED does) is printed beside
--     it, so the record shows what the cache saves; it is asserted only to be dearer.
if CLIENT == "forever" then
    local warm = measure("spellPollRanks", ITERS, function()
        Cooldowns:Refresh()
    end)
    local cold = measure("spellPollRanksCold", ITERS, function()
        NS.SpellRanks.Invalidate()
        Cooldowns:Refresh()
    end)
    assert_(warm.bookPerIter == watchedCount,
        ("a warm Forever pass made %.1f spellbook reads over %d watched spells, expected %d (one "
         .. "live availability read per row; the ranks come from the cache)")
            :format(warm.bookPerIter, watchedCount, watchedCount))
    assert_(warm.apiPerIter == watchedCount * 3,
        ("a warm Forever pass made %.1f C_Spell calls over %d watched spells, expected %d (3 per spell)")
            :format(warm.apiPerIter, watchedCount, watchedCount * 3))
    assert_(cold.bookPerIter > warm.bookPerIter,
        "a cold pass read the spellbook no more than a warm one -- the scenario is not reaching the resolver")
end

-- 2. spellState — the fan-out. One cooldown-state change reaches every enabled unit's active pool.
local statePayload = onCooldownState()
measure("spellState", ITERS, function()
    IconGrid:OnSpellState(nil, statePayload)
end)

-- 3. iconApply — the innermost bucket, run once per icon per unit per emit. This is the steady
--    state: the same logical state re-applied, so the plain-state gate holds and only the charges
--    badge is refreshed (KickCD#9 moved the curves and the text onto the ticker, scenario 6). Since
--    Cooldowns no longer emits for a fresh handle, the live path reaches this only for the
--    conservative secret-charges emit and a second unit's fan-out.
local iconApply = measure("iconApply", ITERS, function()
    icon:Apply(statePayload)
end)

-- 4. THE ZERO-OVERHEAD SCENARIO (performance-§9 MUST). The instrumentation must be free when
--    capture is off, or the measurement tool is itself the regression. Same path, brackets dormant
--    versus armed.
local probeOff = measure("probeOverheadOff", ITERS, function()
    icon:Apply(statePayload)
end)
NS.Perf.on = true
local probeOn = measure("probeOverheadOn", ITERS, function()
    icon:Apply(statePayload)
end)
NS.Perf.on = false

-- The relation alone cannot go red the way it matters: if a regression adds allocation to
-- Icon:Apply itself, BOTH arms rise together and `off <= on + 1` still holds. The dormant arm
-- therefore also carries an ABSOLUTE ceiling, set just above the measured figure. Raise it only
-- with a recorded reason — a rise IS the finding.
-- RE-BASELINED 2026-10-01 under KickCD#9 (GI-KC-10), three consecutive runs. The steady-state
-- apply no longer paints the curves, the swipe or the text, so the old 900-byte ceiling (measured
-- 848.0 on 2026-09-08) stopped bounding anything.
--
--   measured   0.0 bytes/iter with the brackets dormant, in all three runs, and identical to the
--              plain `iconApply` figure, which is the point — the probe contributes none of it. A
--              figure taken this way reports what the collector has NOT reclaimed by the end of
--              the loop, so it can move with unrelated edits to this file.
--   ceiling    32 bytes.
--   margin     A table costs 64 bytes/pass under this interpreter (measured on 2026-09-08: one
--              empty table moved this scenario 848.0 -> 912.0), so the 32-byte margin admits NONE
--              of them. The smallest realistic regression on this path trips this line, which is
--              the whole of what it is for.
--
-- Raise it only by filling in those three lines again — a rise IS the finding.
local PROBE_OFF_BYTES_CEILING = 32

assert_(probeOff.bytesPerIter <= PROBE_OFF_BYTES_CEILING,
    ("a dormant pass allocated %.1f bytes/iter, over the %d-byte ceiling — Icon:Apply grew")
        :format(probeOff.bytesPerIter, PROBE_OFF_BYTES_CEILING))
assert_(probeOff.bytesPerIter <= probeOn.bytesPerIter + 1,
    ("a dormant bracket allocated %.1f bytes/iter against the armed arm's %.1f — the gating idiom "
     .. "is wrong (performance-§2 wants one upvalue read, one field read, one boolean test)")
        :format(probeOff.bytesPerIter, probeOn.bytesPerIter))
assert_(probeOff.apiPerIter == probeOn.apiPerIter,
    ("the probe changed how many API calls a pass makes: %.1f dormant against %.1f armed")
        :format(probeOff.apiPerIter, probeOn.apiPerIter))
assert_(math.abs(iconApply.bytesPerIter - probeOff.bytesPerIter) < 1,
    "the dormant arm did not reproduce the plain iconApply figure — the two are the same path")

-- 5. castStart — Castbar:Start / Castbar:Stop, the cast-start half of the cast bar.
--
--    Cast starts are EVENT-rate, not frame-rate: UNIT_SPELLCAST_START fires once per cast, and the
--    per-frame half of this module is `castTick`, which the in-game probe owns. So this scenario is
--    not here because the path is hot. It is here because M4-22 forbids the allocation fix without
--    it: the review found a fresh closure minted per cast start and graded the perf claim
--    "unverified", which is what an unmeasured path always is. The plan's wording is take it "only
--    with a scenario that measures them, added first — otherwise skip them", so this went in and
--    was watched red before modules/Castbar.lua moved.
--
--    THE PROFILE IS PUT INTO ITS STEADY STATE FIRST, and both writes are load-bearing. `locked` is
--    false by default, and an unlocked Stop calls ShowPreview — a full re-skin — so measuring the
--    shipped default would time the drag affordance rather than the cast. `visibility` defaults to
--    "target_casting_interruptible", which is evaluated against NS.State and would leave isVisible
--    false, so Start would render the cast and never reach the SetScript line this scenario is
--    about. A player watching a cast bar during combat is locked and visible; that is what is set.
--
--    THE CAST RECORD IS HELD CONSTANT across iterations, unlike the live path where
--    Compat.GetCastingInfo builds a fresh one per cast. That is deliberate: a per-iteration record
--    would put its own allocation in the column and bury the thing being measured. What this
--    scenario reports is what Start and Stop allocate GIVEN a record, and nothing else.
local Castbar = NS:GetModule("Castbar")
NS.db.profile.locked     = true
NS.db.profile.visibility = "always"

local castInst = Castbar:GetInstance("target")
Castbar:EnsureFrame(castInst)   -- the widget build is a one-off; keep it out of the loop

local castRecord = {
    name = "Chaos Bolt", texture = "tex", spellID = 116858,
    notInterruptible = false, isChannel = false,
    duration = {
        GetTotalDuration     = function() return 3 end,
        GetElapsedDuration   = function() return 1 end,
        GetRemainingDuration = function() return 2 end,
    },
}

local castStart = measure("castStart", ITERS, function()
    Castbar:Start(castInst, castRecord)
    Castbar:Stop(castInst)
end)

-- THE LOAD-BEARING ASSERTION IS AN IDENTITY, not a number. "Cast start mints a new closure" is a
-- property of the code rather than of this machine: it is the same on every interpreter, it cannot
-- drift with the live heap, and it states the defect exactly. The byte ceiling below is the backstop.
Castbar:Start(castInst, castRecord)
local handlerA = castInst.frame:GetScript("OnUpdate")
Castbar:Stop(castInst)
Castbar:Start(castInst, castRecord)
local handlerB = castInst.frame:GetScript("OnUpdate")
Castbar:Stop(castInst)

assert_(handlerA ~= nil, "cast start installed no OnUpdate handler — this scenario measured nothing")
assert_(rawequal(handlerA, handlerB),
    "two cast starts installed two DIFFERENT OnUpdate handlers — Castbar:Start is closing over the "
 .. "instance per cast again instead of installing inst.onUpdateScript")

-- And a byte ceiling beside it, because the identity alone does not forbid every per-cast
-- allocation: a shape that cached the handler and then built one small table per Start would pass
-- the line above untouched.
--
-- BASELINED 2026-09-08, three consecutive runs.
--
--   measured   208.0 bytes per start/stop pair, identical to the tenth in all three runs.
--   ceiling    288 bytes.
--   margin     80 bytes, and its size is measured rather than asserted: one empty table added to
--              this scenario's body moves the figure 208.0 -> 273.0, so a table costs 65 bytes per
--              pass under this interpreter and the margin admits exactly ONE of them. That is the
--              deliberate width — a benign edit that adds a table to RenderCast should not redden
--              a suite whose real assertion is the identity above, while the defect this line
--              exists to catch measured 304.0 over the same three runs and trips it by 16 bytes.
--
-- Raise it only by filling in those three lines again — a rise IS the finding.
local CAST_START_BYTES_CEILING = 288
assert_(castStart.bytesPerIter <= CAST_START_BYTES_CEILING,
    ("a cast start/stop pair allocated %.1f bytes, over the %d-byte ceiling — something on the "
     .. "cast-start path is allocating per cast again")
        :format(castStart.bytesPerIter, CAST_START_BYTES_CEILING))

-- 6. cdText — one ticker pass for one icon on a full cooldown (KickCD#9). This is the steady-state
--    cost now: the ticker re-fetches the handle and re-runs the body alpha / tint curves, the
--    GCD-suppression alpha and the countdown text, ten times a second per icon on a cooldown.
--
--    THE HANDLE IS HELD CONSTANT across iterations, unlike the live API, which mints a fresh one
--    per call: a per-iteration mock object would put its own allocation in the column. The bytes
--    column (800.0 on 2026-10-01) is still mostly the MOCK's: its SetAlphaFromBoolean records each
--    call into a fresh table and its SetFormattedText runs string.format in Lua, where the client
--    does both C-side. It is printed for orientation and not asserted.
--
--    THE LOAD-BEARING ASSERTION IS THE API COUNT: exactly two calls per tick (the plain isActive
--    read and the handle fetch). A tick that grew a third read — a charge count, a usability
--    check — would be paid ten times a second per icon.
local heldHandle = mocks.__makeDurationObject(12, 15)
-- The tick reads the RESOLVED id (core/SpellRanks.lua): the spell itself on Retail, its highest
-- known rank on WoW Forever, so that is the row the cooldown is parked on.
mocks.spellCooldowns[NS.SpellRanks.Resolve(SPELL_ID)] = { isEnabled = true, startTime = 0, duration = 0, isActive = true }
mocks.C_Spell.GetSpellCooldownDuration = function()
    apiCalls = apiCalls + 1
    return heldHandle
end
icon:Apply(onCooldownState(), true)        -- the state work puts the icon on branch 1
local cdTick = measure("cdText", ITERS, function()
    icon:_TickCooldown(1)
end)
assert_(cdTick.apiPerIter == 2,
    ("one ticker pass made %.1f API calls for one icon, expected 2 (isActive + the handle)")
        :format(cdTick.apiPerIter))

-- ── report ──────────────────────────────────────────────────────────────────────────────────

print(("Ka0s KickCD \226\128\148 offline perf  (v%s, label '%s', client %s)"):format(NS.VERSION, opts.label, CLIENT))
print(("%d spells watched, %d units enabled, spell %d measured")
    :format(watchedCount, #NS.Units.LIST, SPELL_ID))
print()
print(("%-18s %10s %12s %12s %12s %12s"):format("scenario", "iters", "ms/iter", "api/iter", "book/iter",
    "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-18s %10d %12.5f %12.1f %12.1f %12.1f")
        :format(r.name, r.iterations, r.msPerIter, r.apiPerIter, r.bookPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")

if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── record ──────────────────────────────────────────────────────────────────────────────────

if opts.out then
    local buckets = {}
    for _, r in ipairs(results) do
        -- Map the scenario onto the shared bucket shape: `calls` is the iteration count and
        -- `totalMs` / `maxMs` carry the same meaning as in-game, so one reader handles both
        -- sources. No `within`, deliberately: each scenario is driven directly and times only its
        -- own loop, so no scenario's total is contained in another's — which is precisely what a
        -- missing `within` means in the record schema. The in-game buckets DO nest; these do not,
        -- and claiming otherwise would be the exact false containment performance-§3 forbids.
        buckets[r.name] = {
            calls        = r.iterations,
            totalMs      = r.totalMs,
            maxMs        = r.msPerIter,
            apiPerIter   = r.apiPerIter,
            bookPerIter  = r.bookPerIter,
            bytesPerIter = r.bytesPerIter,
        }
    end

    local record = {
        schema    = NS.Perf.SCHEMA,
        addon     = "KickCD",
        source    = "offline",
        version   = NS.VERSION,
        interface = 0,          -- no client involved
        timestamp = os.time(),
        label     = opts.label,
        buckets   = buckets,
        fps       = {           -- fixed shape; an offline run has no frames to sample
            active    = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
            suspended = { seconds = 0, frames = 0, avgFps = 0, msPerFrame = 0 },
            deltaMsPerFrame = 0,
        },
        watched   = watchedCount,
        failures  = failures,
    }

    local fh, err = io.open(opts.out, "w")
    if not fh then
        io.stderr:write("cannot write " .. opts.out .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(NS.Perf.EncodeJSON(record), "\n")
    fh:close()
    print("wrote " .. opts.out)
end

os.exit(#failures == 0 and 0 or 1)
