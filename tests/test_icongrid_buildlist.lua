-- tests/test_icongrid_buildlist.lua — IconGrid:BuildActiveList.
--
-- This decides WHICH icons exist at all: it walks the player's saved list for
-- the active class+spec, drops what they can't cast, and produces the ordered
-- set every later stage (layout, glow, cooldown state) operates on. If it is
-- wrong, nothing downstream can be right.
--
-- Three rules are pinned in particular:
--   * availability, not mere existence — an unpicked talent choice-node
--     sibling is in the spell DB but must not render (Blood DK's Gorefiend's
--     Grasp vs Abomination Limb are both default-listed because either could
--     be picked; only the chosen one is castable);
--   * duplicate spellIDs are skipped, because AcquireIcon keys the pool by ID
--     and a second widget for the same ID orphans the first — leaving it
--     visible but permanently frozen, since it stops receiving SPELL_STATE;
--   * a SECRET icon texture is skipped rather than passed to SetTexture,
--     which would error out of the build partway and leave a half-built grid.
local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

--- A fresh enabled addon plus the target instance, with the player's saved
--- spell list replaced by `entries`. The mock player is a Beast Mastery
--- Hunter, so that is the (class, spec) the build reads.
local function withList(entries)
    local inst     = T.load(true, true)
    local NS       = inst.NS
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = entries
    local gi = IconGrid:GetInstance("target")
    IconGrid:BuildActiveList(gi)
    return gi, IconGrid, NS, inst.mocks
end

local function entry(spellID, over)
    local e = { spellID = spellID, category = "interrupt", enabled = true }
    for k, v in pairs(over or {}) do e[k] = v end
    return e
end

--- free, active for the instance's keyed pool. Counted with pairs, because the pool is keyed by
--- spellID and therefore has no array part for `#` to read — which is exactly why
--- LibKa0s-Pool-1.0 minor 2 ships CountsKeyed alongside Counts.
local function NS_Pool_Counts(gi)
    local free, active = #gi.pool.free, 0
    for _ in pairs(gi.pool.active) do active = active + 1 end
    return free, active
end

local function idsOf(gi)
    local out = {}
    for _, btn in ipairs(gi.ordered) do out[#out + 1] = btn.spellID end
    return out
end

-- ── Ordering and basic selection ────────────────────────────────────────────

test("BuildActiveList renders one icon per enabled entry", function()
    local gi = withList({ entry(1766), entry(47528), entry(19647) })
    assertEqual(#gi.ordered, 3)
end)

test("BuildActiveList preserves the saved list's ORDER", function()
    -- Index 1 is the primary interrupt and gets the large slot, so a
    -- reordering here silently demotes the user's chosen kick.
    local gi = withList({ entry(47528), entry(1766), entry(19647) })
    local ids = idsOf(gi)
    assertEqual(ids[1], 47528); assertEqual(ids[2], 1766); assertEqual(ids[3], 19647)
end)

test("the first entry becomes the primary icon the cast bar anchors to", function()
    local gi, IconGrid = withList({ entry(47528), entry(1766) })
    assertTrue(rawequal(IconGrid:GetPrimaryIcon("target"), gi.ordered[1]))
end)

test("BuildActiveList replaces the previous list rather than appending to it", function()
    -- It runs on every spec change, talent change and settings edit; appending
    -- would grow the grid without bound over a session.
    local gi, IconGrid = withList({ entry(1766), entry(47528) })
    IconGrid:BuildActiveList(gi)
    IconGrid:BuildActiveList(gi)
    assertEqual(#gi.ordered, 2)
end)

test("an empty list produces an empty grid, not an error", function()
    local gi = withList({})
    assertEqual(#gi.ordered, 0)
end)

-- ── The enabled flag ────────────────────────────────────────────────────────

test("a disabled entry is skipped", function()
    local gi = withList({ entry(1766), entry(47528, { enabled = false }), entry(19647) })
    local ids = idsOf(gi)
    assertEqual(#ids, 2)
    assertEqual(ids[1], 1766); assertEqual(ids[2], 19647)
end)

test("an entry with no enabled field is treated as enabled", function()
    -- The check is `enabled ~= false`, so a list written by an older build
    -- that omitted the field still renders.
    local gi = withList({ { spellID = 1766, category = "interrupt" } })
    assertEqual(#gi.ordered, 1)
end)

test("an entry with no spellID is skipped rather than acquiring a nil-keyed icon", function()
    local gi = withList({ entry(1766), { category = "interrupt", enabled = true } })
    assertEqual(#gi.ordered, 1)
end)

-- ── Availability filtering ──────────────────────────────────────────────────

test("a spell the player cannot currently cast is not rendered", function()
    -- The choice-node case: both siblings ship in the defaults, only the
    -- picked one may appear.
    local gi, IconGrid, _, mocks = withList({ entry(108199), entry(1263569) })
    mocks.C_SpellBook = { IsSpellKnown = function(id) return id == 108199 end,
                          IsSpellInSpellBook = function() return false end }
    IconGrid:BuildActiveList(gi)
    local ids = idsOf(gi)
    assertEqual(#ids, 1)
    assertEqual(ids[1], 108199)
end)

test("a spell missing from the client's spell DB is not rendered", function()
    -- Availability alone isn't enough — a nil name means there is nothing to
    -- draw or tooltip.
    local gi, IconGrid, _, mocks = withList({ entry(1766), entry(999999) })
    mocks.C_Spell.GetSpellInfo = function(id)
        if id == 999999 then return nil end
        return { name = "Spell" .. id, iconID = 1, spellID = id }
    end
    IconGrid:BuildActiveList(gi)
    assertEqual(#gi.ordered, 1)
end)

test("a pet spell appears only while its pet is out", function()
    -- Counter Shot / Spell Lock come and go with the pet; the grid follows.
    local gi, IconGrid, _, mocks = withList({ entry(147362) })
    -- The pet's bank is Enum.SpellBookSpellBank.Pet, 1.
    mocks.C_SpellBook = { IsSpellKnown = function() return false end,
                          IsSpellInSpellBook = function() return false end }
    IconGrid:BuildActiveList(gi)
    assertEqual(#gi.ordered, 0)

    mocks.C_SpellBook.IsSpellInSpellBook = function(_, bank) return bank == 1 end
    IconGrid:BuildActiveList(gi)
    assertEqual(#gi.ordered, 1)
end)

-- ── Duplicate spellIDs ──────────────────────────────────────────────────────

test("a duplicate spellID is skipped, keeping the pool 1:1 with the ID", function()
    -- A second widget for the same ID overwrites pool.active[id] and orphans
    -- the first, which stays on screen but never updates again.
    local gi = withList({ entry(1766), entry(47528), entry(1766) })
    local ids = idsOf(gi)
    assertEqual(#ids, 2)
    assertEqual(ids[1], 1766); assertEqual(ids[2], 47528)
end)

test("the FIRST occurrence of a duplicated spellID is the one kept", function()
    -- Position matters: index 1 is the primary slot.
    local gi = withList({ entry(1766), entry(1766), entry(47528) })
    assertEqual(idsOf(gi)[1], 1766)
    assertEqual(#gi.ordered, 2)
end)

test("a duplicate that is DISABLED doesn't suppress the enabled original", function()
    -- The dedupe is applied to entries that pass the enabled gate, so a
    -- disabled twin must be irrelevant.
    local gi = withList({ entry(1766), entry(1766, { enabled = false }) })
    assertEqual(#gi.ordered, 1)
end)

test("a duplicate is reported to the debug console when logging is on", function()
    -- Silent skipping would make a hand-edited SavedVariables file look like
    -- the addon simply lost a spell.
    local raw = T.load(true, true)
    local NS = raw.NS
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766), entry(1766) }
    local DebugLog = NS.DebugLog
    DebugLog:SetEnabled(true)
    DebugLog:Clear()
    IconGrid:BuildActiveList(IconGrid:GetInstance("target"))
    assertTrue(DebugLog:FindLine("1 duplicate spellID(s) skipped (1766)") ~= nil,
        "the skipped duplicate must be surfaced in the console")
    DebugLog:SetEnabled(false)
end)

-- ── Secret textures ─────────────────────────────────────────────────────────

test("a SECRET icon texture is skipped instead of erroring the whole build", function()
    -- SetTexture rejects a secret from tainted execution. Blanking one icon is
    -- survivable; aborting mid-list leaves a half-built grid.
    local gi, IconGrid, _, mocks = withList({ entry(1766), entry(47528) })
    local secret = T.secret(136048)
    local restore = T.installSecretValue(mocks)
    mocks.C_Spell.GetSpellTexture = function(id)
        if id == 47528 then return secret end
        return 12345
    end
    IconGrid:BuildActiveList(gi)
    restore()
    assertEqual(#gi.ordered, 2, "every icon must still be built")
    -- red under: applySpellTexture without its IsSecret check
    for _, btn in ipairs(gi.ordered) do
        assertFalse(rawequal(btn.icon:GetTexture(), secret), "the secret reached SetTexture")
    end
end)

test("a plain texture IS applied to the icon widget", function()
    -- The counterpart: the skip must be conditional on secrecy, not blanket.
    local gi, IconGrid, _, mocks = withList({ entry(1766) })
    mocks.C_Spell.GetSpellTexture = function() return "Interface\\Icons\\Kick" end
    IconGrid:BuildActiveList(gi)
    assertEqual(gi.ordered[1].icon:GetTexture(), "Interface\\Icons\\Kick")
end)

-- ── Missing data ────────────────────────────────────────────────────────────

test("a class+spec with no saved list renders nothing and creates no entry", function()
    -- The read is deliberately non-lazy: lazily creating the table here would
    -- write an empty list into SavedVariables for every spec ever inspected.
    local raw = T.load(true, true)
    local NS = raw.NS
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = nil
    local gi = IconGrid:GetInstance("target")
    IconGrid:BuildActiveList(gi)
    assertEqual(#gi.ordered, 0)
    assertTrue(NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] == nil,
        "the read must not lazy-create a spec entry")
end)

test("BuildActiveList caches the unit's resolved icon config on the instance", function()
    -- Later stages (layout, per-slot glow) read inst.cfg rather than
    -- re-resolving the link every time.
    local gi, _, NS = withList({ entry(1766) })
    assertTrue(rawequal(gi.cfg, NS.Units.Icons("target")))
end)

test("each unit builds from its own resolved config", function()
    -- Target and focus can have independent icon settings unless linked.
    local raw = T.load(true, true)
    local NS = raw.NS
    local IconGrid = NS:GetModule("IconGrid")
    NS.db.profile.units.focus.link = false
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = { entry(1766) }
    local t = IconGrid:GetInstance("target")
    local f = IconGrid:GetInstance("focus")
    IconGrid:BuildActiveList(t)
    IconGrid:BuildActiveList(f)
    assertFalse(rawequal(t.cfg, f.cfg), "an unlinked focus resolves its own config")
end)

-- ── The pool actually recycles (LibKa0s-Pool-1.0, keyed) ────────────────────
--
-- The assertion the whole library exists for, and the one no hand-rolled copy in
-- this collection could make. A release that only hides is an allocator wearing a
-- pool's name: the grid still draws, every other case here still passes, and the
-- client gets heavier every time a group composition changes. Counting is the
-- only way to see it.

test("pool: a release/rebuild cycle allocates NOTHING new", function()
    -- The leak signature, stated as the only thing that actually distinguishes a pool from an
    -- allocator: the TOTAL number of widgets in existence must not grow across a cycle. A release
    -- that hid without recycling would answer 0 free after the release and build two fresh icons
    -- on the rebuild, and every other case in this file would still pass.
    local gi, IconGrid = withList({ entry(1766), entry(47528) })
    local free0, active0 = NS_Pool_Counts(gi)
    local total0 = free0 + active0
    assertEqual(active0, 2, "two icons are out")

    IconGrid:ReleaseAll(gi)
    local freeR, activeR = NS_Pool_Counts(gi)
    assertEqual(activeR, 0, "the keyed map is emptied")
    assertEqual(freeR, total0, "and every widget is parked — a smaller number here is the leak")

    IconGrid:BuildActiveList(gi)
    local free1, active1 = NS_Pool_Counts(gi)
    assertEqual(active1, 2, "the rebuild drew two icons again")
    assertEqual(free1 + active1, total0, "taken from the free list; nothing was allocated")
end)

test("pool: the rebuild draws from the EXISTING widgets, not new ones", function()
    -- Note what is NOT claimed: a spellID does not get "its own" widget back. The free list is a
    -- stack and the pool is deliberately anonymous — `AcquireKeyed` hands out whichever widget is
    -- parked and files it under the key it was asked for. What must hold is that every widget in
    -- use after the cycle is one that already existed before it, which is the recycling claim
    -- stated as identity rather than as a count.
    local gi, IconGrid = withList({ entry(1766), entry(47528) })
    local known = {}
    for _, btn in pairs(gi.pool.active) do known[btn] = true end
    for _, btn in ipairs(gi.pool.free) do known[btn] = true end

    IconGrid:ReleaseAll(gi)
    IconGrid:BuildActiveList(gi)

    for id, btn in pairs(gi.pool.active) do
        assertTrue(known[btn] == true,
            "spellID " .. tostring(id) .. " is drawn by a widget that already existed")
    end
end)

test("pool: a release leaves no icon shown", function()
    local gi, IconGrid = withList({ entry(1766), entry(47528) })
    IconGrid:ReleaseAll(gi)
    for _, btn in ipairs(gi.pool.free) do
        assertFalse(btn.__shown, "a parked icon is hidden")
    end
end)

-- ── The rebuild seed (KICKCD-R-07) ──────────────────────────────────────────
--
-- Cooldowns and IconGrid both rebuild on PEW, SPELLS_CHANGED,
-- TRAIT_CONFIG_UPDATED and a profile change, and CallbackHandler runs the two
-- handlers in pairs order. When Cooldowns goes first its SPELL_STATE lands on
-- the pool IconGrid is about to release, so the seed is the only state a
-- rebuilt icon gets until the spell next changes. It has to be the real one.

test("an icon rebuilt after Cooldowns already emitted keeps its cooldown", function()
    -- red under: seedIcon painting every rebuilt icon ready regardless of
    -- what Cooldowns already knows.
    local gi, IconGrid, NS, mocks = withList({ entry(1766) })
    -- On the resolved id (core/SpellRanks.lua): under the kit's forever profile the mock knows every
    -- rank, so Kick resolves to its rank 4; on Retail it is 1766 itself.
    mocks.spellCooldowns[NS.SpellRanks.Resolve(1766)] =
        { isEnabled = true, isActive = true, startTime = 100, duration = 15 }
    local Cooldowns = NS:GetModule("Cooldowns")
    Cooldowns:Rebuild()               -- the losing order: Cooldowns first
    assertEqual(Cooldowns:StateFor(1766) and Cooldowns:StateFor(1766).ready, false,
        "precondition: Cooldowns has the spell on cooldown")
    IconGrid:BuildActiveList(gi)
    local btn = gi.pool.active[1766]
    assertEqual(btn._lastState.ready, false, "the rebuilt icon shows the cooldown, not ready")
end)

test("with no Cooldowns state the seed is ready", function()
    local gi, IconGrid, NS = withList({ entry(1766) })
    NS:GetModule("Cooldowns").watched = {}
    IconGrid:BuildActiveList(gi)
    assertEqual(gi.pool.active[1766]._lastState.ready, true)
end)

test("every unwatched seed is the shared READY_SEED table", function()
    -- A rebuild runs on every settings edit; a fresh seed table per icon per
    -- rebuild is garbage the hot path does not need.
    local gi, IconGrid, NS = withList({ entry(1766), entry(47528) })
    NS:GetModule("Cooldowns").watched = {}
    IconGrid:BuildActiveList(gi)
    local a = gi.pool.active[1766]._lastState
    IconGrid:BuildActiveList(gi)
    local b, c = gi.pool.active[1766]._lastState, gi.pool.active[47528]._lastState
    assertTrue(rawequal(a, b), "the same table across rebuilds")
    assertTrue(rawequal(b, c), "the same table across icons")
end)
