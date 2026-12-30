-- tests/perf.lua — the offline scenario runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE. `lua tests/run.lua` does not invoke this and no commit
-- depends on it. What it asserts is the DETERMINISTIC half — WoW API calls and bytes allocated per
-- iteration — never wall-clock time, which varies with the machine and the CPU governor and would
-- turn this into a flake generator nobody reads. The frame-budget checks at the bottom are the one
-- exception (performance-§13): the kit judges their wall clock against the owner's budgets times its
-- machine factor, and their deterministic figures against ceilings.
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

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- Every check below goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line.
-- Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine
-- factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic
-- figures are held strictly to BUDGET_CEIL: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and per report the lines it wrote. The AceGUI
-- is the kit's MOCK, so the ms is the Lua logic alone; the widget counts carry the in-client cost,
-- and a count that grows is the regression this section exists to catch.
--
-- WHAT IS COVERED. KickCD has no window of its own: its HUD is the scenarios above. The library
-- windows it configures: the debug console, the perf panel, the sim step panel and the skin picker
-- (`/kcd skin`), first open and re-open each. The settings pages of its own building:
--   * the Spells page (settings/Spells.lua, a host-built row list) at the default list and at 25
--     rows: first draw, re-show (the OnHide release means every show rebuilds), an edit (the enable
--     check, through its 50 ms commit and the CONFIG_CHANGED it fires), a SPELLS_CHANGED while shown
--     and the add box's Spell/Item kind switch;
--   * the Units page (settings/Grid.lua + Panel_Render.lua, a host renderer: band, rail, strips):
--     first draw, re-show, every rail entry, every tab of each entry and the band's unit switch;
--   * the General page (library-rendered schema, host renderer callback): first draw and every tab.
-- The About page is the main panel. The report verbs that walk SavedVariables or the schema:
-- `/kcd diagnostics`, `/kcd list`, `/kcd profile`, `/kcd spells list` and `/kcd debug spells`
-- (the watched set with its cooldown reads). The mode starts: `/kcd unlock` (the preview) and
-- every sim scenario's start. Not here: the Profiles page (AceDBOptions' rows, not mocked). Nothing
-- in the addon is stepped, so there is no B:stepped check.
--
-- THE CEILINGS: measured 2026-12-20, one table per kit profile (the Retail Hunter and the Forever
-- Rogue draw different lists and widgets, so one shared table would let either drift unseen), plus
-- about 2% rounded up, a count at least one over (a byte ceiling never below 200, so a 0-byte re-show
-- is not a hair trigger). A count that has to grow moves its row in the same commit, and the commit
-- says why. The Spells page's 25-row edit and game-event rows are the audit's over-budget rows
-- (01_AUDIT.md, KickCD fixes 1-3): they pass the kit's factor offline, and their ceilings fall with
-- the fix.
--
-- MOVED BY THE FIXES (step 3 of PL-R-KickCD, 2026-12-20), each with its commit:
--   * fix 1, an edit patched in place: spellsEditToggle and spellsEditToggle25 build no widget and
--     no row (65 -> 0 and 239 -> 0 widgets on Retail). The 25-row game event and kind switch rows'
--     BYTE ceilings rose about 0.6-0.9 MB with no widget, row or API change: the mock AceGUI's
--     `__created` list (one entry per widget ever made) now crosses a table resize inside those
--     checks instead of inside the toggle's, a cost of the harness's bookkeeping, not the page's.
--     Every later fix moves that resize again, so a 25-row byte ceiling can move by up to 1 MB
--     with its widget, row and API counts still; those counts are the figures that carry.
--   * fix 2, the rows apart from the chrome: spellsListChange (new: a move through the bus, as a
--     drop or `/kcd spells` sends it) rebuilds the rows under a band that stays (63 -> 54 widgets
--     on Retail's default list), and spellsKindSwitch redraws the band alone (63 -> 9 widgets, 6
--     -> 0 rows; 234 -> 9 widgets at 25 rows).
--   * fix 3, the glyphs in place: spellsGameEvent and spellsGameEvent25 now run the page's 50 ms
--     glyph refresh inside the check, and it builds nothing (65 -> 0 and 239 -> 0 widgets); what
--     is left is the HUD's own SPELLS_CHANGED work. The other Spells rows' bytes moved by a few KB
--     (one glyph record a row).
--   * fix 4, a hide keeps the tree: spellsReshow and spellsReshow25 build nothing (65 -> 0 and 239
--     -> 0 widgets, about 4 and 16 ms -> under 0.1 ms). spellsDirtyShow (new) is the show that
--     still renders whole, after a list change made while the page was hidden. The 25-row list
--     now grows with the CONFIG_CHANGED a real write sends, and one show draws it before the 25-row
--     checks, so the HUD's 25 new icon frames are made there rather than in spellsEditToggle25
--     (frames 194 -> 0).
--   * fix 5, the open timer: each timed Spells refresh reads the clock (2 or 3 more API calls), and
--     reportDiagnostics gained the timing section's line and, on its first run, the long-frame
--     watch's one frame (made the first time logging goes on in a session).
--   * IDLE (performance-§13, X-7 / X-8): the first-run skin picker waits for the idle queue, so the
--     boot no longer builds its window in OnEnable's frame, and skinPickerFirstOpen is now the
--     window's true first build (85 KB, 25 API calls, 0 frames -> about 359 KB, 360 calls, 19
--     frames); with the descriptor's `skinPickerWarm = "idle"` its faces are already loaded (544 KB
--     without the warm). The budget section runs the idle jobs first, as a session has by the time
--     a player opens anything. A few small rows moved by tens of bytes.
--   * RE-VENDOR v1.138.0 (IR-RV-KickCD, 2026-12-22), the copy alone, no addon code changed:
--     debugConsoleFirstOpen measures 93 API calls on Retail and 95 on Forever, over the 92 and 94
--     ceilings, and generalTabSimulator 68,909 bytes on both, over 67,800, with every frame,
--     widget and row count unchanged. Ceilings re-set by the rule above (94 and 96 calls, 70,300).
--   * ICON CROP THROUGH THE LIBRARY (IR-R-KickCD, 2026-12-22): Icon:ApplyAppearance crops through
--     NS.CropIcon(icon, NS.IconFloor(zoom)), the library's CropIcon and IconFloor, and each reads its
--     zoom through the library's secret guard (one issecretvalue call), so every icon a relayout
--     touches costs two counted client calls it did not before. The Spells rows that relayout the
--     HUD (edit, game event, list change) and every sim start rose by 2-64 API calls on Retail and
--     2-5 on Forever, with no byte, frame, widget or row count moved; their API ceilings are re-set
--     by the rule above. (The mock's SetTexCoord now records the crop in one table per region, so
--     the harness bills no bytes to it.)
--   * THE POOLED REORDER LIST (IR-R-KickCD, LibKa0s#161, 2026-12-22): the Spells rows sit on
--     LibKa0s-Widgets' ReorderPool, made once a session and kept; a list change rebinds the rows in
--     place. spellsListChange builds no widget and no row (54 -> 0 widgets on Retail's default
--     list, 225 -> 0 at 25 rows; 18 -> about 8 ms at 25 rows, most of it now the HUD's re-read),
--     and its byte ceilings fall with it (867,800 -> 96,800; 3,495,900 -> 294,700). The first open
--     makes the pool (6 frames and 6 API calls more on Retail, 5 on Forever). simStartBoss's byte
--     ceiling rose 2% with no count moved. spellsPool25 (below the 25-row checks) asserts the
--     pool's own figures: a 25-row list change makes no pooled row and binds every row once.
--   * SETTINGS COVERAGE, ICONS (PIL-BLD-KC, 2026-12-24; the owner's ruling to re-baseline openly,
--     docs/settings-coverage/2026-12-24/06_PLAN.md): Icons gained 15 rows a unit (SC-1, SC-2, SC-4,
--     SC-7, SC-27, SC-31). unitsIconsTabAppearance draws two more checkboxes (35 -> 39 widgets) and
--     unitsIconsTabAnnotations the offsets, item count, anchor point and the nine-row Charges font
--     block (44 -> 74 widgets, 6 -> 10 API calls, 461,200 -> 755,600 bytes). reportList lists the
--     30 new paths (353 -> 377 lines, 238,600 -> 254,400 bytes). With no widget, row or API count
--     moved, unitsCastbarTabInterruptible (572,400 -> 657,300) and unitsLabelTabPlacement
--     (293,200 -> 428,300) and five Retail Spells rows (by 2-3%) take the byte shift the mock
--     AceGUI's `__created` list makes when its table resize lands in another check (fix 1 above).
--     Each ceiling is the highest of three runs per client, re-set by the rule above.
--   * SETTINGS COVERAGE, CAST BAR AND POSITIONS (PIL-BLD-KC, 2026-12-24, same ruling): Icons > Size
--     and layout gained the grid's X/Y position (SC-5), alwaysPerUnit, so the Icons strip on a
--     linked Focus is live and draws those two rows (unitsIconsTabSizeandlayout and unitsRailIcons
--     29 -> 36, unitsPageFirstOpen 31 -> 38, unitsBandSwitch 6 -> 13 widgets, the switch landing on
--     a linked Focus). Cast bar > Size and position gained scale and opacity (SC-26; the free X/Y
--     rows are hidden while Anchored), 34 -> 38 widgets; Text the format (SC-3), 50 -> 53;
--     General the hold (SC-9). reportList lists 16 more paths (377 -> 393 lines). Byte ceilings
--     moved with them, and with no count moved on Cast bar General, Icons Ready glow and Annotations
--     and Label Placement, by the mock AceGUI's table-resize shift (fix 1 above).
--   * SETTINGS REWORK, ADVANCED AND VISIBILITY (PIL-BLD-KC, 2026-12-24, same ruling): two new tabs,
--     so two new checks, measured and set by the rule above: generalTabAdvanced (Frame strata, SC-6:
--     3 widgets, 1 API call) and unitsIconsTabVisibility (Unit visibility, SC-8: 5 widgets, 1 call).
--     reportList lists 3 more paths (393 -> 396 lines). With no other count moved, General's first
--     open, Master controls, Simulator and Skin tabs, Icons Size and layout and both Label tabs take
--     the mock's table-resize shift in bytes.
--   * SETTINGS REVIEW, THE SIMULATOR FOLDED INTO ADVANCED (PIL-REV, PF-2, 2026-12-25): the one-row
--     Simulator tab is gone, so its check (generalTabSimulator) is too, and generalTabAdvanced draws
--     both rows under two subsection headings (3 -> 12 widgets, 82,800 -> 152,500 bytes). With no
--     count moved, unitsIconsTabReadyglow (812,500 -> 887,000) and unitsIconsTabVisibility (108,200
--     -> 275,300) take the mock AceGUI's table-resize shift (fix 1 above). The highest of three runs
--     per client, identical on both, re-set by the rule above.
--   * SETTINGS REVIEW, DEPENDENT ROWS GRAYED (PIL-REV, PF-14 to PF-29, 2026-12-25): every dependent
--     row now carries a `disabledIf` predicate (one closure a row, made at load, read at draw), so
--     unitsIconsTabAnnotations, whose countdown and charges font blocks gained theirs, draws its 73
--     widgets for 795,648 bytes, over 795,200 (-> 811,600). No count moved anywhere.
--   * THE RELEASE RUN'S ARGUMENTS (REL, 2026-12-26): the release battery runs this file with
--     `--out <bundle>/perf.json` and no `--label`, and under those arguments simStartPull, the first
--     sim start, reads 267,739 bytes on Retail (267,659 at d92c718, before the test and sim re-look,
--     so no code change moved it) against 262,523 when run bare or with a label; Forever's reads
--     279,937. No count moves. Both ceilings are re-set from the release shape by the rule above
--     (Retail 265,600 -> 273,100; Forever 277,200 -> 285,600).
--   * LIBKA0S v1.148.0 (RV-KC, 2026-12-28): the library's windows read the tool window scale as they
--     show, one or two frame calls and 144 to 328 bytes each: debugConsoleFirstOpen, debugConsoleReopen,
--     perfPanelFirstOpen, simPanelReopen, reportSpellsList and reportDebugSpells, on both clients. The
--     Window tab's fourth row, Tool window scale, moves the mock AceGUI's table-resize shift (fix 1
--     above) onto unitsLabelTabGeneral (121,740 -> 424,844 bytes, no count moved; without the row it is
--     within its old 124,000 again). Re-set from the release shape by the rule above.
--   * TEST AND SIM RE-LOOK (2026-12-30): the `friend` scenario's start, a new check. simStartFriend
--     reads 220,145 bytes and 804 API calls on Retail, 188,032 and 718 on Forever, set by the rule
--     above from the release shape. No other check moved.
--   * LIBKA0S v1.151.0 (the pre-release re-vendor, 2026-12-31): Label text is a save box, so drawing its
--     row makes the library's few more closures: unitsRailLabel reads 98,900 bytes on both clients,
--     over 98,800 (98,404 before). The diagnostics report is one line longer (78 -> 79 lines on Forever):
--     162,526 bytes there, over 161,700, and 212,722 on Retail, 178 under its ceiling. The three
--     ceilings are re-set by the rule above. No API, frame or widget count moved in the first.

local BUDGET_CEIL = {
    retail = {
        debugConsoleFirstOpen           = { bytes = 153900, api = 97, widgets = 0, frames = 17 },
        debugConsoleReopen              = { bytes = 1200, api = 4, widgets = 0, frames = 0 },
        perfPanelFirstOpen              = { bytes = 168300, api = 115, widgets = 0, frames = 14 },
        perfPanelReopen                 = { bytes = 8000, api = 4, widgets = 0, frames = 0 },
        simPanelFirstOpen               = { bytes = 614200, api = 275, widgets = 0, frames = 46 },
        simPanelReopen                  = { bytes = 31500, api = 6, widgets = 0, frames = 0 },
        skinPickerFirstOpen             = { bytes = 365900, api = 368, widgets = 6, frames = 20 },
        skinPickerReopen                = { bytes = 121300, api = 280, widgets = 6, frames = 0 },
        aboutPageFirstOpen              = { bytes = 294700, api = 4, widgets = 30, frames = 0 },
        generalPageFirstOpen            = { bytes = 352400, api = 9, widgets = 23, frames = 7 },
        generalTabAdvanced              = { bytes = 152500, api = 2, widgets = 13, frames = 0 },
        generalTabWindow                = { bytes = 124600, api = 10, widgets = 8, frames = 0 },
        generalTabAppearance            = { bytes = 576000, api = 2, widgets = 49, frames = 0 },
        generalTabMastercontrols        = { bytes = 237800, api = 2, widgets = 21, frames = 0 },
        unitsPageFirstOpen              = { bytes = 517800, api = 13, widgets = 38, frames = 11 },
        unitsPageReshow                 = { bytes = 800, api = 2, widgets = 0, frames = 0 },
        unitsIconsTabAppearance         = { bytes = 511800, api = 6, widgets = 39, frames = 0 },
        unitsIconsTabAnnotations        = { bytes = 811600, api = 10, widgets = 74, frames = 0 },
        unitsIconsTabReadyglow          = { bytes = 887000, api = 2, widgets = 63, frames = 0 },
        unitsIconsTabVisibility         = { bytes = 275300, api = 2, widgets = 6, frames = 0 },
        unitsIconsTabSizeandlayout      = { bytes = 510800, api = 2, widgets = 36, frames = 0 },
        unitsCastbarTabSizeandposition  = { bytes = 416500, api = 2, widgets = 38, frames = 0 },
        unitsCastbarTabText             = { bytes = 570900, api = 6, widgets = 53, frames = 0 },
        unitsCastbarTabInterruptible    = { bytes = 657300, api = 8, widgets = 56, frames = 0 },
        unitsCastbarTabNoninterruptible = { bytes = 656000, api = 8, widgets = 56, frames = 0 },
        unitsCastbarTabGeneral          = { bytes = 518800, api = 2, widgets = 13, frames = 0 },
        unitsLabelTabPlacement          = { bytes = 762500, api = 2, widgets = 27, frames = 0 },
        unitsLabelTabFont               = { bytes = 579500, api = 6, widgets = 22, frames = 0 },
        unitsLabelTabGeneral            = { bytes = 433400, api = 2, widgets = 7, frames = 0 },
        unitsRailCastbar                = { bytes = 508100, api = 3, widgets = 13, frames = 0 },
        unitsRailLabel                  = { bytes = 100900, api = 3, widgets = 7, frames = 0 },
        unitsRailIcons                  = { bytes = 387800, api = 3, widgets = 36, frames = 0 },
        unitsBandSwitch                 = { bytes = 164400, api = 2, widgets = 13, frames = 0 },
        spellsFirstOpen                 = { bytes = 1079100, api = 138, widgets = 67, frames = 24, rows = 7 },
        spellsReshow                    = { bytes = 800, api = 2, widgets = 0, frames = 0, rows = 0 },
        spellsEditToggle                = { bytes = 102400, api = 603, widgets = 0, frames = 0, rows = 0 },
        spellsGameEvent                 = { bytes = 90400, api = 552, widgets = 0, frames = 0, rows = 0 },
        spellsListChange                = { bytes = 99200, api = 595, widgets = 0, frames = 0, rows = 0 },
        spellsDirtyShow                 = { bytes = 897900, api = 49, widgets = 65, frames = 0, rows = 7 },
        spellsDirtyShow25               = { bytes = 3332100, api = 146, widgets = 239, frames = 0, rows = 26 },
        spellsKindSwitch                = { bytes = 126500, api = 17, widgets = 10, frames = 0, rows = 0 },
        spellsReshow25                  = { bytes = 800, api = 2, widgets = 0, frames = 0, rows = 0 },
        spellsEditToggle25              = { bytes = 288100, api = 1891, widgets = 0, frames = 0, rows = 0 },
        spellsGameEvent25               = { bytes = 284500, api = 1896, widgets = 0, frames = 0, rows = 0 },
        spellsListChange25              = { bytes = 304500, api = 2016, widgets = 0, frames = 0, rows = 0 },
        spellsKindSwitch25              = { bytes = 123600, api = 17, widgets = 10, frames = 0, rows = 0 },
        reportDiagnostics               = { bytes = 217000, api = 129, widgets = 0, frames = 2, lines = 85 },
        reportList                      = { bytes = 263100, api = 0, widgets = 0, frames = 0, lines = 396 },
        reportProfile                   = { bytes = 1900, api = 0, widgets = 0, frames = 0, lines = 4 },
        reportSpellsList                = { bytes = 9200, api = 21, widgets = 0, frames = 0, lines = 9 },
        reportDebugSpells               = { bytes = 10000, api = 21, widgets = 0, frames = 0, lines = 9 },
        unlockStart                     = { bytes = 34500, api = 255, widgets = 0, frames = 0 },
        simStartPull                    = { bytes = 273100, api = 853, widgets = 0, frames = 3 },
        simStartBoss                    = { bytes = 287100, api = 861, widgets = 0, frames = 3 },
        simStartMiss                    = { bytes = 227900, api = 825, widgets = 0, frames = 0 },
        simStartLeave                   = { bytes = 203300, api = 800, widgets = 0, frames = 0 },
        simStartItem                    = { bytes = 215400, api = 815, widgets = 0, frames = 0 },
        simStartFriend                  = { bytes = 224600, api = 821, widgets = 0, frames = 0 },
    },
    forever = {
        debugConsoleFirstOpen           = { bytes = 146100, api = 99, widgets = 0, frames = 17 },
        debugConsoleReopen              = { bytes = 1200, api = 4, widgets = 0, frames = 0 },
        perfPanelFirstOpen              = { bytes = 161000, api = 117, widgets = 0, frames = 14 },
        perfPanelReopen                 = { bytes = 8000, api = 4, widgets = 0, frames = 0 },
        simPanelFirstOpen               = { bytes = 591600, api = 293, widgets = 0, frames = 46 },
        simPanelReopen                  = { bytes = 31500, api = 6, widgets = 0, frames = 0 },
        skinPickerFirstOpen             = { bytes = 354300, api = 383, widgets = 6, frames = 20 },
        skinPickerReopen                = { bytes = 119700, api = 293, widgets = 6, frames = 0 },
        aboutPageFirstOpen              = { bytes = 294700, api = 4, widgets = 30, frames = 0 },
        generalPageFirstOpen            = { bytes = 352400, api = 9, widgets = 23, frames = 7 },
        generalTabAdvanced              = { bytes = 152500, api = 2, widgets = 13, frames = 0 },
        generalTabWindow                = { bytes = 124600, api = 10, widgets = 8, frames = 0 },
        generalTabAppearance            = { bytes = 576000, api = 2, widgets = 49, frames = 0 },
        generalTabMastercontrols        = { bytes = 237800, api = 2, widgets = 21, frames = 0 },
        unitsPageFirstOpen              = { bytes = 517800, api = 13, widgets = 38, frames = 11 },
        unitsPageReshow                 = { bytes = 800, api = 2, widgets = 0, frames = 0 },
        unitsIconsTabAppearance         = { bytes = 511800, api = 6, widgets = 39, frames = 0 },
        unitsIconsTabAnnotations        = { bytes = 811600, api = 10, widgets = 74, frames = 0 },
        unitsIconsTabReadyglow          = { bytes = 887000, api = 2, widgets = 63, frames = 0 },
        unitsIconsTabVisibility         = { bytes = 275300, api = 2, widgets = 6, frames = 0 },
        unitsIconsTabSizeandlayout      = { bytes = 510800, api = 2, widgets = 36, frames = 0 },
        unitsCastbarTabSizeandposition  = { bytes = 416500, api = 2, widgets = 38, frames = 0 },
        unitsCastbarTabText             = { bytes = 570900, api = 6, widgets = 53, frames = 0 },
        unitsCastbarTabInterruptible    = { bytes = 657300, api = 8, widgets = 56, frames = 0 },
        unitsCastbarTabNoninterruptible = { bytes = 656000, api = 8, widgets = 56, frames = 0 },
        unitsCastbarTabGeneral          = { bytes = 518800, api = 2, widgets = 13, frames = 0 },
        unitsLabelTabPlacement          = { bytes = 762500, api = 2, widgets = 27, frames = 0 },
        unitsLabelTabFont               = { bytes = 579500, api = 6, widgets = 22, frames = 0 },
        unitsLabelTabGeneral            = { bytes = 433400, api = 2, widgets = 7, frames = 0 },
        unitsRailCastbar                = { bytes = 508100, api = 3, widgets = 13, frames = 0 },
        unitsRailLabel                  = { bytes = 100900, api = 3, widgets = 7, frames = 0 },
        unitsRailIcons                  = { bytes = 387800, api = 3, widgets = 36, frames = 0 },
        unitsBandSwitch                 = { bytes = 164400, api = 2, widgets = 13, frames = 0 },
        spellsFirstOpen                 = { bytes = 917600, api = 122, widgets = 58, frames = 21, rows = 6 },
        spellsReshow                    = { bytes = 800, api = 2, widgets = 0, frames = 0, rows = 0 },
        spellsEditToggle                = { bytes = 69800, api = 428, widgets = 0, frames = 0, rows = 0 },
        spellsGameEvent                 = { bytes = 67700, api = 441, widgets = 0, frames = 0, rows = 0 },
        spellsListChange                = { bytes = 73700, api = 480, widgets = 0, frames = 0, rows = 0 },
        spellsDirtyShow                 = { bytes = 757800, api = 62, widgets = 56, frames = 0, rows = 6 },
        spellsDirtyShow25               = { bytes = 3327100, api = 266, widgets = 239, frames = 0, rows = 26 },
        spellsKindSwitch                = { bytes = 112100, api = 13, widgets = 10, frames = 0, rows = 0 },
        spellsReshow25                  = { bytes = 800, api = 2, widgets = 0, frames = 0, rows = 0 },
        spellsEditToggle25              = { bytes = 108600, api = 851, widgets = 0, frames = 0, rows = 0 },
        spellsGameEvent25               = { bytes = 114500, api = 980, widgets = 0, frames = 0, rows = 0 },
        spellsListChange25              = { bytes = 134200, api = 1100, widgets = 0, frames = 0, rows = 0 },
        spellsKindSwitch25              = { bytes = 109200, api = 13, widgets = 10, frames = 0, rows = 0 },
        reportDiagnostics               = { bytes = 165800, api = 126, widgets = 0, frames = 2, lines = 81 },
        reportList                      = { bytes = 263100, api = 0, widgets = 0, frames = 0, lines = 396 },
        reportProfile                   = { bytes = 1900, api = 0, widgets = 0, frames = 0, lines = 4 },
        reportSpellsList                = { bytes = 8500, api = 19, widgets = 0, frames = 0, lines = 8 },
        reportDebugSpells               = { bytes = 7000, api = 15, widgets = 0, frames = 0, lines = 6 },
        unlockStart                     = { bytes = 32900, api = 269, widgets = 0, frames = 0 },
        simStartPull                    = { bytes = 285600, api = 790, widgets = 0, frames = 13 },
        simStartBoss                    = { bytes = 238300, api = 771, widgets = 0, frames = 2 },
        simStartMiss                    = { bytes = 208200, api = 749, widgets = 0, frames = 0 },
        simStartLeave                   = { bytes = 183600, api = 725, widgets = 0, frames = 0 },
        simStartItem                    = { bytes = 195700, api = 740, widgets = 0, frames = 0 },
        simStartFriend                  = { bytes = 191800, api = 733, widgets = 0, frames = 0 },
    },
}

local PB = dofile(root .. "/tests/_kit/perf_budget.lua")
local budgetOver
do
    local AceGUI = mocks.LibStub("AceGUI-3.0", true)
    local H = NS.Settings.Helpers
    local SpellsPanel = NS.Settings.SpellsPanel

    -- Chat lines, for the verbs that print to chat, and to keep every verb quiet.
    local chatLines = 0
    local cf = mocks.DEFAULT_CHAT_FRAME
    local savedAdd = rawget(cf, "AddMessage")
    cf.AddMessage = function() chatLines = chatLines + 1 end
    -- Report lines: every line a `D:Report` body writes, counted on the way.
    local reportLines = 0
    do
        local D = NS.DebugLog
        local real = D.Report
        D.Report = function(self, cat, title, fn, ...)
            return real(self, cat, title, function(out, ...)
                return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
            end, ...)
        end
    end

    -- Client API calls only: a Lua builtin the world publishes (the Forever profile's secret-aware
    -- `type`) is set aside while the counter wraps, so it is not counted as a client call.
    local api
    do
        local builtins = {}
        for k, v in pairs(mocks) do
            if type(k) == "string" and type(v) == "function" and rawget(_G, k) ~= nil then builtins[k] = v end
        end
        for k in pairs(builtins) do mocks[k] = nil end
        api = PB.countCalls(mocks)
        for k, v in pairs(builtins) do mocks[k] = v end
    end
    local B = PB.new{ counters = {
        api     = api.count,
        widgets = function() return #AceGUI.__created end,
        frames  = function() return #mocks.__frames end,
    } }
    local function spec(name, t)
        t = t or {}
        t.ceilings = assert(BUDGET_CEIL[CLIENT][name], "no ceiling for budget check " .. name)
        return t
    end
    local function slash(line) NS:OnSlashCommand(line) end
    local function nextFrame() mocks.__fireTimers() end

    -- THE IDLE MOMENT HAS PASSED (performance-§13). In a session the idle queue's jobs run a few
    -- seconds after the world entry, long before a player opens anything: the font preload and the
    -- skin picker's face warm (settings/OptionsSetup.lua's `fontPreload` / `skinPickerWarm`), run
    -- here to the end so no check pays for them or finds their steps in its own frames. The
    -- first-run picker's job (core/KickCD.lua) is forgotten unrun: the picker window is then built
    -- by skinPickerFirstOpen below, the first `/kcd skin` on a profile that has seen it.
    do
        local Stepper = mocks.LibStub("LibKa0s-Stepper-1.0", true)
        if Stepper and Stepper.RunIdle then
            Stepper.RunIdle("LibKa0s-Options.fonts")
            Stepper.RunIdle("LibKa0s-Options.skinPicker")
            for _ = 1, 200 do
                if #mocks.__timers() == 0 then break end
                nextFrame()
            end
            Stepper.__resetIdle()
        end
    end

    -- ── the library windows this addon configures ──
    B:open("debugConsoleFirstOpen", function() NS.DebugLog:Show() end, spec("debugConsoleFirstOpen"))
    NS.DebugLog:Hide()
    B:frame("debugConsoleReopen", function() NS.DebugLog:Show() end,
        spec("debugConsoleReopen", { iters = 10, setup = function() NS.DebugLog:Hide() end }))
    NS.DebugLog:Hide()

    B:open("perfPanelFirstOpen", function() NS.Perf.ShowPanel() end, spec("perfPanelFirstOpen"))
    NS.Perf.HidePanel()
    B:frame("perfPanelReopen", function() NS.Perf.ShowPanel() end,
        spec("perfPanelReopen", { iters = 10, setup = function() NS.Perf.HidePanel() end }))
    NS.Perf.HidePanel()

    B:open("simPanelFirstOpen", function() NS.Sim:ShowPanel() end, spec("simPanelFirstOpen"))
    NS.Sim:HidePanel()
    B:frame("simPanelReopen", function() NS.Sim:ShowPanel() end,
        spec("simPanelReopen", { iters = 10, setup = function() NS.Sim:HidePanel() end }))
    NS.Sim:HidePanel()

    B:open("skinPickerFirstOpen", function() NS.RunSkinVerb() end, spec("skinPickerFirstOpen"))
    NS.HideSkinPicker()
    B:frame("skinPickerReopen", function() NS.RunSkinVerb() end,
        spec("skinPickerReopen", { iters = 10, setup = function() NS.HideSkinPicker() end }))
    NS.HideSkinPicker()

    -- ── the settings pages ──
    -- The mock's Show and Hide run OnShow and OnHide on a real transition, as the client's do. The
    -- Settings frame stays up, so a hide is a tab-away, not a full close.
    local function show(panel) panel:Show() end
    local function hide(panel) panel:Hide() end
    local function pageCtx(pageKey)
        for _, c in ipairs(H.__panels()) do
            if c.pageKey == pageKey then return c end
        end
    end
    local function tabButtons(ctx)
        local out = {}
        for _, f in ipairs(ctx.__tabKids or {}) do
            if f:GetObjectType() == "Button" then out[#out + 1] = f end
        end
        return out
    end
    -- Each tab of the strip from tab 1, and tab 1 from tab 2; ends on tab 1. A check is named by the
    -- tab's key, read off the ctx after a click on it.
    local function eachTab(prefix, ctx)
        local n = #tabButtons(ctx)
        local function click(i) return function() tabButtons(ctx)[i]:_run("OnClick") end end
        local keys = {}
        for i = 1, n do
            click(i)()
            keys[i] = prefix .. tostring(ctx.activeTab):gsub("%W", "")
        end
        click(1)()
        for i = 2, n do
            B:transition(keys[i], click(i), spec(keys[i], { iters = 10, setup = click(1) }))
        end
        if n >= 2 then
            B:transition(keys[1], click(1), spec(keys[1], { iters = 10, setup = click(2) }))
            click(1)()
        end
    end

    if mocks.SettingsPanel then mocks.SettingsPanel:Show() end
    for _, c in ipairs(H.__panels()) do c.panel:Hide() end
    local mainPanel
    for _, c in ipairs(H.__panels()) do
        if c.pageKey == nil then mainPanel = c.panel; break end
    end
    if mainPanel then
        B:open("aboutPageFirstOpen", function() show(mainPanel) end, spec("aboutPageFirstOpen"))
        hide(mainPanel)
    end

    local general = pageCtx("general").panel
    B:open("generalPageFirstOpen", function() show(general) end, spec("generalPageFirstOpen"))
    eachTab("generalTab", pageCtx("general"))
    hide(general)

    -- The Units page: the Unit band, the rail (Icons, Cast bar, Text label) and each entry's strip.
    local units = pageCtx("grid").panel
    B:open("unitsPageFirstOpen", function() show(units) end, spec("unitsPageFirstOpen"))
    hide(units)
    B:repaint("unitsPageReshow", function() show(units) end,
        spec("unitsPageReshow", { iters = 10, setup = function() hide(units) end }))
    do
        local ctx = pageCtx("grid")
        local function rail(i) return function() ctx.__railKids[i]:_run("OnClick") end end
        local railNames = { "unitsRailIcons", "unitsRailCastbar", "unitsRailLabel" }
        for i = 1, #ctx.__railKids do
            rail(i)()
            eachTab("units" .. tostring(ctx.activeSection):gsub("^%l", string.upper) .. "Tab", ctx)
        end
        for i = 2, #ctx.__railKids do
            B:transition(railNames[i], rail(i), spec(railNames[i], { iters = 10, setup = rail(1) }))
        end
        B:transition(railNames[1], rail(1), spec(railNames[1], { iters = 10, setup = rail(2) }))
        -- The band's unit switch: the shared selection moved, every shown page redrawn.
        local function viewUnit(u) return function()
            H.SetViewedUnit(u)
            H.RefreshAllPanels()
        end end
        B:transition("unitsBandSwitch", viewUnit("focus"),
            spec("unitsBandSwitch", { iters = 10, setup = viewUnit("target") }))
        viewUnit("target")()
    end
    hide(units)

    -- The Spells page, at the player's default list and at 25 rows.
    local spells = pageCtx("spells").panel
    local function spellsRows()
        local class, specID = SpellsPanel:GetSelection()
        local list = NS.Database:GetSpellList(class, specID)
        return list and #list or 0
    end
    -- Rows built: every Spells.BuildRow call (settings/Spells_Rows.lua), read at call time by the page.
    local rowsBuilt = 0
    do
        local real = SpellsPanel.BuildRow
        SpellsPanel.BuildRow = function(...) rowsBuilt = rowsBuilt + 1; return real(...) end
    end
    -- The last enable check the page built: a toggle of it is the edit a player makes most.
    local function lastCheck()
        for i = #AceGUI.__created, 1, -1 do
            local w = AceGUI.__created[i]
            if w.type == "CheckBox" and not w.__released then return w end
        end
    end
    local function spellsSet(suffix)
        local rows = { rows = function() return rowsBuilt end }
        if suffix == "" then
            B:open("spellsFirstOpen", function() show(spells) end, spec("spellsFirstOpen", { counters = rows }))
            hide(spells)
        end
        -- A re-show with nothing changed meanwhile: the kept tree (fix 4).
        B:repaint("spellsReshow" .. suffix, function() show(spells) end,
            spec("spellsReshow" .. suffix, { iters = 10, counters = rows, setup = function() hide(spells) end }))
        -- A show after a list change made while the page was hidden (a move through the bus, as
        -- `/kcd spells` sends it): the page is dirty and the library renders it whole.
        B:transition("spellsDirtyShow" .. suffix, function() show(spells) end,
            spec("spellsDirtyShow" .. suffix, { iters = 10, counters = rows, setup = function()
                hide(spells)
                local class, specID = SpellsPanel:GetSelection()
                NS.Database:MoveSpell(class, specID, 1, 2)
                H.FireConfigChanged("spells")
            end }))
        -- The enable toggle: the write, the 50 ms commit, CONFIG_CHANGED and everything it reaches.
        local on = false
        B:transition("spellsEditToggle" .. suffix, function()
            on = not on
            lastCheck():__fire("OnValueChanged", on)
            nextFrame()
        end, spec("spellsEditToggle" .. suffix, { iters = 10, counters = rows }))
        lastCheck():__fire("OnValueChanged", true); nextFrame()
        -- A SPELLS_CHANGED while the page is shown, with the page's 50 ms glyph refresh it arms
        -- (fix 3) run inside the check, so the work it deferred is counted.
        B:frame("spellsGameEvent" .. suffix, function()
            mocks.__fireEvent("SPELLS_CHANGED")
            nextFrame()
        end, spec("spellsGameEvent" .. suffix, { iters = 10, counters = rows }))
        -- A list change through the bus: a move, as a drop or `/kcd spells` sends it (the write,
        -- CONFIG_CHANGED "spells" and everything it reaches, the HUD's re-read included).
        B:transition("spellsListChange" .. suffix, function()
            local class, specID = SpellsPanel:GetSelection()
            NS.Database:MoveSpell(class, specID, 1, 2)
            H.FireConfigChanged("spells")
        end, spec("spellsListChange" .. suffix, { iters = 10, counters = rows }))
        -- The add box's kind switch, Spell to Item and back.
        local deps = SpellsPanel.__headerDeps
        local kind = "spell"
        B:transition("spellsKindSwitch" .. suffix, function()
            kind = (kind == "spell") and "item" or "spell"
            deps.setAddKind(kind)
            SpellsPanel:RefreshBand()   -- what the Type dropdown's OnValueChanged calls
        end, spec("spellsKindSwitch" .. suffix, { iters = 10, counters = rows }))
        deps.setAddKind("spell"); SpellsPanel:RefreshBand()
        hide(spells)
    end
    -- The first open seeds the selection to the player (freshOpen); the panel is shown to measure.
    spellsSet("")
    local defaultRows = spellsRows()
    do
        local class, specID = SpellsPanel:GetSelection()
        local id = 900000
        while spellsRows() < 25 do
            id = id + 1
            NS.Database:AddSpell(class, specID, id)
        end
        -- As a write announces itself; the hidden page is now dirty, and one show renders it at 25
        -- rows (the row frames' pool growing with it) before the 25-row checks measure.
        H.FireConfigChanged("spells")
        nextFrame()
        show(spells); hide(spells)
    end
    spellsSet("25")
    -- THE POOL HOLDS (LibKa0s#161, the library's migration step 7): a 25-row repaint through a list
    -- change makes no pooled row and binds every row once.
    do
        show(spells)
        local rl = assert(SpellsPanel.Reorder(), "the Spells page drew no pooled list")
        local before = rl:Stats()
        local class, specID = SpellsPanel:GetSelection()
        NS.Database:MoveSpell(class, specID, 1, 2)
        H.FireConfigChanged("spells")
        nextFrame()
        local after = rl:Stats()
        assert_(after.built == before.built, ("a 25-row list change made %d pooled rows")
            :format(after.built - before.built))
        assert_(after.binds - before.binds == spellsRows(), ("a 25-row list change bound %d rows, not %d")
            :format(after.binds - before.binds, spellsRows()))
        print(("spellsPool25: built %d, a list change binds %d, builds 0"):format(after.built, spellsRows()))
        hide(spells)
    end
    do
        local class, specID = SpellsPanel:GetSelection()
        local list = NS.Database:GetSpellList(class, specID)
        for i = #list, defaultRows + 1, -1 do table.remove(list, i) end
        -- The HUD back on the default list, as a write's CONFIG_CHANGED puts it.
        H.FireConfigChanged("spells")
        nextFrame()
    end

    -- ── report verbs ──
    -- Each into an emptied console, so every iteration is the same report. `lines` is what it wrote.
    local function lines() return reportLines + chatLines end
    local function reportCheck(name, line)
        B:frame(name, function() slash(line) end, spec(name, { iters = 10,
            setup = function() NS.DebugLog:Clear() end, counters = { lines = lines } }))
        NS.DebugLog:Hide()
    end
    -- The diagnostics report writes through the console directly (D:RunDiagnostics answers its lines).
    local diagLines = 0
    B:frame("reportDiagnostics", function()
        diagLines = diagLines + (NS.DebugLog:RunDiagnostics() or 0)
    end, spec("reportDiagnostics", { iters = 10, setup = function() NS.DebugLog:Clear() end,
        counters = { lines = function() return diagLines end } }))
    NS.DebugLog:Hide()
    -- The report turns logging on (diagnosticsEnablesLogging); the checks after it run with it off.
    NS.DebugLog:SetEnabled(false)
    reportCheck("reportList", "list")
    reportCheck("reportProfile", "profile")
    do
        local class, specID = SpellsPanel:GetSelection()
        reportCheck("reportSpellsList", ("spells list %s %s"):format(class, tostring(specID)))
    end
    reportCheck("reportDebugSpells", "debug spells")

    -- ── mode starts (performance-§13: test and sim starts are transitions) ──
    -- The preview: `/kcd unlock` draws the drag strips and the sample icons.
    B:transition("unlockStart", function() slash("unlock") end, spec("unlockStart", {
        iters = 10, setup = function() slash("lock") end }))
    slash("lock")
    -- Each sim scenario's start: the timeline built, the stored spells resolved, the panel up.
    -- This runner's world has no C_DurationUtil, and the simulator refuses a client that cannot build
    -- a duration, so the sim suites' own fake (tests/sim_support.lua's newDuration) stands in. The
    -- `item` scenario steps the list's first item row, so a Healthstone row is added for the starts
    -- and taken out after.
    local SimSupport = dofile(root .. "/tests/sim_support.lua")
    local savedDurations = mocks.C_DurationUtil
    mocks.C_DurationUtil = { CreateDuration = function() return SimSupport.newDuration(mocks) end }
    local class, specID = SpellsPanel:GetSelection()
    local itemKey = NS.Items.Key(5512)
    NS.Database:AddSpell(class, specID, itemKey)
    for _, name in ipairs(NS.SimHost.SCENARIOS.names) do
        local check = "simStart" .. name:gsub("^%l", string.upper)
        B:transition(check, function() slash("sim start " .. name) end, spec(check, {
            iters = 10, setup = function() slash("sim stop"); NS.Sim:HidePanel() end }))
        -- A refused start would measure a chat line: the check is only evidence if the session ran.
        assert(NS.Sim:IsActive(), "sim start " .. name .. " did not start a session")
        slash("sim stop"); NS.Sim:HidePanel()
    end
    NS.Database:RemoveSpell(class, specID, itemKey)
    mocks.C_DurationUtil = savedDurations

    cf.AddMessage = savedAdd
    api.restore()
    budgetOver = B:finish(true)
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

os.exit((#failures == 0 and budgetOver == 0) and 0 or 1)
