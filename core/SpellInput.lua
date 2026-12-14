-- core/SpellInput.lua
-- See docs/module-map.md.
--
-- What a player typed into "add a spell", turned into something the spell-list
-- writer (core/Database.lua) can take. ONE copy, called by both surfaces that
-- add a spell: the Spells page (settings/Spells.lua) and `/kcd spells add`
-- (core/KickCD.lua). Before this file each had its own resolver, and the command
-- line had no Cooldown Manager gate and split a multi-word name at its first
-- space (KICKCD-R-05), and took any CLASS token or spec number it was handed
-- (KICKCD-R-18).
--
--   * Resolve(input)          an id or a spell name -> spellID, name
--   * ParseTail(tokens)       `<id|name words...> [CLASS SPEC]` -> id, name, class, spec
--   * IsLivePair(class, spec) is this the logged-in player's own class + active spec
--   * Admissible(id, c, s)    the add gate, live pair only: the Blizzard Cooldown Manager on
--                             Retail; on WoW Forever anything the player or the pet knows plus
--                             KickCD's own Forever list for the class (owner ruling R8)
--
-- THE COOLDOWN MANAGER GATE IS RETAIL-ONLY (the WoW Forever port, MKF-KC-12; clients-§4): its set,
-- the "not tracked" tag the Spells page reads from it, the invalidator and the `cmcache` diagnostics
-- section are declared for `{ "retail" }` and are absent on WoW Forever, where Blizzard's sets hold
-- rank 1 alone and no pet spell, so they would refuse spells a player knows.
--
-- The Cooldown Manager set is memoized here too, and so is the listener that
-- drops it on a talent or spec change. That listener is an AceEvent target made
-- at FILE LOAD, not in the page's lazy builder, so the cache is correct even when
-- the Spells page is never opened (KICKCD-A-04, events-frames-taint-§1: no
-- private frame for ordinary event traffic).

local _, NS = ...

local SpellInput = {}
NS.SpellInput = SpellInput

local function debugOn() return NS.State and NS.State.debug end

--- Whether the Cooldown Manager gate exists on this client (by declaration, clients-§4).
--- @return boolean
function SpellInput.CooldownManagerGated()
    return NS.Compat.ForClient({ "retail" })
end

-- ---------------------------------------------------------------------------
-- Resolve
-- ---------------------------------------------------------------------------

--- An id or a spell name to (spellID, name), or nil. A name resolves only when
--- the client answers it with a NUMERIC spellID: the probe for "Wind Shear
--- SHAMAN" must miss rather than hand back something that is not an id.
-- @param input string|nil
-- @return number|nil spellID, string|nil name
function SpellInput.Resolve(input)
    if not input or input == "" then return nil end
    -- An item (KickCD#5): `item:<id>` or a whole item link resolves to the item's key, named by
    -- the item (or by the key while the client has not cached it). An id the game does not have
    -- resolves to nothing.
    local key, itemID = NS.Items.ParseKey(input)
    if key then
        if not NS.Items.Exists(itemID) then return nil end
        return key, NS.Items.Name(itemID) or key
    end
    local Compat = NS.Compat or {}
    if not Compat.GetSpellInfo then return nil end
    local id = tonumber(input)
    if id then
        local name = Compat.GetSpellInfo(id)
        if name then return id, name end
        return nil
    end
    local name, _, _, _, _, resolvedID = Compat.GetSpellInfo(input)
    if name and type(resolvedID) == "number" then return resolvedID, name end
    return nil
end

-- ---------------------------------------------------------------------------
-- Class and spec
-- ---------------------------------------------------------------------------

local function playerPair()
    local classFile
    if _G.UnitClass then
        local _, cf = _G.UnitClass("player")
        classFile = cf
    end
    return classFile, NS.Util.PlayerSpecID()
end

--- Is (class, spec) the logged-in player's own class and active spec? The
--- Cooldown Manager answers for that pair and no other: C_CooldownViewer takes
--- no class or spec parameter.
function SpellInput.IsLivePair(class, spec)
    local pClass, pSpec = playerPair()
    return pClass ~= nil and pSpec ~= nil and class == pClass and spec == pSpec
end

-- Does `spec` belong to `class`? The client's own spec list when it can answer,
-- else the running client's shipped defaults (they key every spec of every class).
local function specBelongs(class, spec)
    local order = NS.Util.SpecOrderForClass(class)
    if order then
        for _, s in ipairs(order) do
            if s == spec then return true end
        end
        return false
    end
    local source = NS.Database.DefaultSpells()
    local byClass = source and source[class]
    return type(byClass) == "table" and byClass[spec] ~= nil
end

-- One trailing token: a CLASS (taking the player's spec, but only when that spec
-- is one of the class's), or else a SPEC of the player's own class, so
-- `/kcd spells add 51490 ELEMENTAL` edits the player's Elemental list.
local function parseOneToken(token, pClass, pSpec)
    local class = NS.Util.NormalizeClassToken(token)
    if NS.Database.IsKnownClass(class) then
        if pSpec and specBelongs(class, pSpec) then return class, pSpec end
        -- WoW Forever: a class has one list, so the CLASS alone names it (MKF-KC-13).
        local one = NS.Util.OneSpecPerClass() and NS.Const.SPEC_FOREVER[class]
        if one then return class, one end
        return nil, "Specify a spec for " .. class
    end
    local spec = pClass and NS.Util.ResolveSpecID(token, pClass)
    if spec and specBelongs(pClass, spec) then return pClass, spec end
    return nil, "Unknown class " .. class
end

-- A trailing `[CLASS [SPEC]]` to (class, spec), or nil plus the line to print.
-- An empty tail is the player's own pair.
local function parseClassSpec(tail)
    local pClass, pSpec = playerPair()
    if #tail == 0 then
        if not (pClass and pSpec) then return nil, "Could not determine class+spec" end
        return pClass, pSpec
    end
    if #tail == 1 then return parseOneToken(tail[1], pClass, pSpec) end
    if #tail > 2 then
        return nil, NS.Util.SpellsWords("Usage: /kcd spells add <id|name> [CLASS SPEC]")
    end
    local class = NS.Util.NormalizeClassToken(tail[1])
    if not NS.Database.IsKnownClass(class) then
        return nil, "Unknown class " .. class
    end
    local spec = NS.Util.ResolveSpecID(tail[2], class)
    if not (spec and specBelongs(class, spec)) then
        return nil, ("Unknown spec %s for %s"):format(tail[2], class)
    end
    return class, spec
end

--- `<id|name words...> [CLASS SPEC]`, already split on whitespace, to
--- (spellID, name, class, spec) -- or nil plus the line to print.
---
--- The name is the LONGEST prefix of `tokens` that resolves, so "Wind Shear"
--- resolves before "Wind" is tried; whatever follows it is the CLASS and SPEC,
--- validated rather than trusted (KICKCD-R-18): an unknown class or a spec that
--- is not one of that class's answers nil, and nothing reaches the writer.
-- @param tokens string[]
-- @return number|nil spellID (or nil), string name (or the error line), class, spec
function SpellInput.ParseTail(tokens)
    if not tokens[1] then return nil, NS.Util.SpellsWords("Usage: /kcd spells add <id|name> [CLASS SPEC]") end
    for n = #tokens, 1, -1 do
        local id, name = SpellInput.Resolve(table.concat(tokens, " ", 1, n))
        if id then
            local class, spec = parseClassSpec({ unpack(tokens, n + 1) })
            if not class then return nil, spec end
            return id, name, class, spec
        end
    end
    return nil, "Unknown spell: " .. table.concat(tokens, " ")
end

-- ---------------------------------------------------------------------------
-- The Cooldown Manager set
-- ---------------------------------------------------------------------------
--
-- The spellIDs the Blizzard Cooldown Manager would surface for the player's
-- active spec: every CooldownViewerCategory enum value, unioned. Memoized in
-- `_cmCache` because the walk is every category x every cdID and the answer is
-- stable for a (login x spec x talent build). A marker table stands in for "the
-- API answered nothing", so an empty answer is not re-walked on every call.

local _cmCache         -- the set, or _CM_EMPTY, once computed; nil otherwise
local _CM_EMPTY = {}   -- sentinel: the API returned no data; don't recompute

-- The two C_CooldownViewer entry points the walk needs, or nil when this client
-- can't answer. Older clients have no C_CooldownViewer at all, and the Enum the
-- category walk iterates arrived with it.
local function cooldownViewerApi()
    if not C_CooldownViewer then return nil end
    local getCategorySet = C_CooldownViewer.GetCooldownViewerCategorySet
    local getInfo        = C_CooldownViewer.GetCooldownViewerCooldownInfo
    if not (getCategorySet and getInfo and Enum and Enum.CooldownViewerCategory) then
        return nil
    end
    return getCategorySet, getInfo
end

-- Record one caught viewer error for the build line: the site and the message,
-- once per distinct pair (debug-logging-§8, diagnosis: errors caught by an owned
-- pcall), capped so a client that raises per cooldown ID cannot grow the line.
-- `errs` is nil while the debug flag is off, so an off log builds no string.
local ERR_CAP = 3
local function noteError(errs, site, err)
    if not errs then return end
    local key = site .. ": " .. tostring(err)
    if errs[key] then return end
    errs[key] = true
    if #errs < ERR_CAP then errs[#errs + 1] = key else errs.more = (errs.more or 0) + 1 end
end

-- Union one category's spellIDs into `set`; returns whether it contributed any,
-- and how many of its calls raised (for the one build line, never per call).
-- Both pcalls are load-bearing: C_CooldownViewer throws on some category values
-- in some client builds, and one bad category must not abort the whole walk.
local function collectCategorySpells(getCategorySet, getInfo, category, set, errs)
    local ok, ids = pcall(getCategorySet, category)
    if not ok then
        noteError(errs, "GetCooldownViewerCategorySet", ids)
        return false, 1
    end
    if type(ids) ~= "table" then return false, 0 end
    local added, raised = false, 0
    for _, cdID in ipairs(ids) do
        local ok2, info = pcall(getInfo, cdID)
        if not ok2 then
            raised = raised + 1
            noteError(errs, "GetCooldownViewerCooldownInfo", info)
        elseif type(info) == "table" and info.spellID then
            set[info.spellID] = true
            added = true
        end
    end
    return added, raised
end

-- The one line a Cooldown Manager walk writes (debug-logging-§8, diagnosis: a
-- dependency's answer, and the errors its pcalls caught with their site and
-- message, once per build rather than once per call). The memo means this runs
-- once per login, talent swap or spec change, never per add. `n` counts the
-- set; nil for an empty answer. A walk that raised nothing keeps the short form.
local function logCmBuild(n, raised, errs)
    if not debugOn() then return end
    local what = n and ("built: " .. n .. " spell(s)") or "empty: the client answered nothing"
    if raised == 0 or not errs or #errs == 0 then
        return NS.Debug("Spells", "cooldown-manager set %s; %d viewer call(s) raised", what, raised)
    end
    NS.Debug("Spells", "cooldown-manager set %s; %d viewer call(s) raised: %s%s", what, raised,
        table.concat(errs, " | "), errs.more and (" (+" .. errs.more .. " more)") or "")
end

--- The Cooldown Manager's spell set for the active spec, or nil when the client
--- cannot answer (no opinion, never a rejection).
function SpellInput.CooldownManagerSet()
    if not SpellInput.CooldownManagerGated() then return nil end
    if _cmCache == _CM_EMPTY then return nil end
    if _cmCache then return _cmCache end

    local getCategorySet, getInfo = cooldownViewerApi()
    if not getCategorySet then
        _cmCache = _CM_EMPTY
        return nil
    end

    local set = {}
    local errs = debugOn() and {} or nil
    local seenAny, raised, n = false, 0, 0
    for _, category in pairs(Enum.CooldownViewerCategory) do
        -- Deliberately NOT `seenAny = seenAny or collect(...)`: that
        -- short-circuits and stops walking once anything has been found.
        local added, r = collectCategorySpells(getCategorySet, getInfo, category, set, errs)
        if added then seenAny = true end
        raised = raised + r
    end

    if not seenAny then
        _cmCache = _CM_EMPTY
        logCmBuild(nil, raised, errs)
        return nil
    end
    _cmCache = set
    if debugOn() then
        for _ in pairs(set) do n = n + 1 end
        logCmBuild(n, raised, errs)
    end
    return set
end

--- What the memo holds, WITHOUT computing it: "unbuilt" (nothing has asked
--- since login or the last invalidation), "empty" (the client answered
--- nothing), or "built" plus the number of spells in the set. `/kcd
--- diagnostics` reads this; calling CooldownManagerSet instead would force the
--- walk the report must never force (DX-KC).
-- @return string state, number|nil count
function SpellInput.CooldownManagerCacheState()
    if _cmCache == nil then return "unbuilt" end
    if _cmCache == _CM_EMPTY then return "empty" end
    local n = 0
    for _ in pairs(_cmCache) do n = n + 1 end
    return "built", n
end

--- May `id` be added to (class, spec)? True, or false plus the line to print.
---
--- The gate applies only on the player's LIVE pair, because that is the only
--- pair C_CooldownViewer answers for: a Mage editing a Hunter list would
--- otherwise be refused every Hunter spell. Off the live pair, and on a client
--- with no viewer API, the answer is lenient -- the resolver has already
--- confirmed the spell exists.
-- @return boolean, string|nil reason
function SpellInput.Admissible(id, class, spec)
    -- An item is the player's own, and no spell gate applies to it (KickCD#5).
    if NS.Items.IDOf(id) then return true end
    if not SpellInput.IsLivePair(class, spec) then return true end
    if not SpellInput.CooldownManagerGated() then return SpellInput.KnownOrListed(id, class, spec) end
    local cmSet = SpellInput.CooldownManagerSet()
    if not cmSet then
        if debugOn() then
            NS.Debug("Spells", "C_CooldownViewer unavailable; skipping cooldown-manager validation for spell %s", id)
        end
        return true
    end
    if cmSet[id] then return true end
    -- The refusal, named by its guard (debug-logging-§8, diagnosis). Chat gets
    -- the sentence below; the log gets the ID and the gate that said no.
    if debugOn() then
        NS.Debug("Spells", "add %s to %s/%s refused: not in the cooldown-manager set", id,
            tostring(class), NS.Util.SpecDisplay(spec))
    end
    local Compat = NS.Compat or {}
    local name = (Compat.GetSpellInfo and Compat.GetSpellInfo(id)) or tostring(id)
    return false, ("Spell %s (#%d) is not tracked by the Blizzard Cooldown Manager for this specialization."):format(name, id)
end

-- ---------------------------------------------------------------------------
-- WoW Forever's gate (owner ruling R8)
-- ---------------------------------------------------------------------------

-- Is `id`'s family on KickCD's own default list for (class, spec)? The running client's list,
-- through Database.DefaultSpells (defaults/Spells_Forever.lua on WoW Forever).
local function onDefaultList(id, class, spec)
    local source = NS.Database and NS.Database.DefaultSpells and NS.Database.DefaultSpells()
    local list = type(source) == "table" and type(source[class]) == "table" and source[class][spec]
    if type(list) ~= "table" then return false end
    local family = NS.SpellRanks.Family(id)
    for _, e in ipairs(list) do
        if (e.spellID or e[1]) == family then return true end
    end
    return false
end

--- WoW Forever's add gate on the live pair (owner ruling R8): anything the player or the pet knows,
--- any rank of a family, or a spell on KickCD's own Forever list for the class, so an unlearned
--- talent on that list can be put back. Anything else is refused: it would save a row that never
--- draws. The known set is read afresh, because nothing may have rebuilt since the last learn.
-- @return boolean, string|nil reason
function SpellInput.KnownOrListed(id, class, spec)
    local R = NS.SpellRanks
    R.Invalidate()
    if R.IsAvailable(id) or onDefaultList(id, class, spec) then return true end
    if debugOn() then
        NS.Debug("Spells", "add %s to %s/%s refused: not known, not on the class's list", id,
            tostring(class), NS.Util.SpecDisplay(spec))
    end
    local Compat = NS.Compat or {}
    local name = (Compat.GetSpellInfo and Compat.GetSpellInfo(id)) or tostring(id)
    return false, ("Spell %s (#%d) is not known to you or your pet, and is not on KickCD's list for your class."):format(name, id)
end

-- ---------------------------------------------------------------------------
-- The invalidator
-- ---------------------------------------------------------------------------
--
-- A talent swap or a spec change flips what C_CooldownViewer returns, so a set
-- cached before either is stale. The listener is an AceEvent target made at
-- FILE LOAD -- NS.NewBusTarget is core/KickCD.lua's, one TOC line up -- so it is
-- armed whether or not the Spells page is ever built.

local function invalidate()
    _cmCache = nil
end

local ev = NS.NewBusTarget()

-- File-scope rows, so a stand-up allocates nothing (anti-patterns #43).
local INVALIDATE_EVENTS = {
    { "TRAIT_CONFIG_UPDATED",          invalidate },
    { "PLAYER_SPECIALIZATION_CHANGED", invalidate },
}

--- Arm the cache invalidator, on Retail only: the gate it serves is absent on WoW Forever
--- (MKF-KC-12). Idempotent: AceEvent keys on (event, target).
function SpellInput.Arm()
    if ev and SpellInput.CooldownManagerGated() then NS.RegisterEventList(ev, INVALIDATE_EVENTS) end
end

--- Release it. Called by core/LifecycleSetup.lua's standDown (slash-commands-§7).
function SpellInput.StandDown()
    if ev then ev:UnregisterAllEvents() end
end

--- Put it back, dropping the cached set on the way: the spec or the talent build
--- can have changed while nothing was listening.
function SpellInput.StandUp()
    _cmCache = nil
    SpellInput.Arm()
end

--- The private target, for the harness's registration survey.
SpellInput.__ev = ev

SpellInput.Arm()
