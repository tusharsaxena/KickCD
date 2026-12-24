-- core/Compat.lua
-- See docs/compat-layer.md and docs/midnight-quirks.md.
--
-- Thin compatibility shims for spell + settings APIs whose signatures
-- have churned across recent expansions. The runtime layer always goes
-- through KickCD.Compat.* so individual modules don't have to do their
-- own version-detection.
--
-- Every public function in this file is documented at the call site;
-- shapes match the table the caller expects from a "modern" Midnight
-- 12.0.5 client. When the underlying API isn't available we degrade
-- gracefully to safe defaults rather than throwing.

-- Establish the global addon namespace as early as possible. core/Compat.lua
-- is the first core file in the TOC load order, so anything that comes
-- after it can rely on _G.KickCD existing as a plain table to hang
-- helpers on (the AceAddon object replaces it later in core/KickCD.lua,
-- but the merge there preserves these fields).
local _, NS = ...

local Compat = {}
NS.Compat = Compat

-- LibKa0s-Compat-1.0 carries the readers two or more Ka0s addons wrote the same way, and the
-- secret-value seam. The members it owns are ROUTED through it below; everything else in this
-- file is KickCD's own and stays hand-written. Call sites keep calling NS.Compat.X either way, so
-- a test that swaps a member on NS.Compat still reaches every caller.
--
-- Library absent (a partial copy; the whole-payload case is announced by core/CoreSetup.lua):
--   * a READER answers the major's documented absent value -- nil, or 0, 0, false, 1, false --
--     and calls no client API (LibKa0s docs/api/Compat/version-1-docs.md, "Degradation");
--   * the GUARD re-implements its one-rung body, because "the library is absent" is not "the
--     client has no secrets system": answering "not secret" on a 12.x client would send a secret
--     into a comparison on exactly the degraded path.
local CompatLib = LibStub and LibStub("LibKa0s-Compat-1.0", true)

-- ---------------------------------------------------------------------------
-- The secret-value seam
-- ---------------------------------------------------------------------------

--- Whether `v` is a 12.0 secret value: a strict boolean, false on a client that
--- has no secrets system. The ONE place this addon asks the question -- feature
--- modules call NS.Compat.IsSecret rather than reading `issecretvalue` themselves.
-- Guard stub: deliberate, documented duplication of the library's one-rung body.
-- See LibKa0s docs/api/Compat/version-1-docs.md, "Degradation".
Compat.IsSecret = CompatLib and CompatLib.IsSecret or function(v)
    local fn = _G.issecretvalue
    if not fn then return false end
    return fn(v) and true or false
end

-- ---------------------------------------------------------------------------
-- Internal helpers
-- ---------------------------------------------------------------------------

--- Return only the FIRST return of `fn(...)` (or `nil` if `fn` is missing).
---
--- Used to collapse the multi-return of WoW APIs like `UnitCastingInfo` /
--- `UnitChannelInfo` to just their `name` slot for a truthy check. The
--- previous idiom was `(_G.UnitCastingInfo(unit))` — the extra parens
--- collapse the multi-return to a single value, but read as defensive
--- boilerplate that begs explanation. `Compat._firstReturn(fn, ...)`
--- makes the intent explicit at the call site.
---
--- Truthiness on the resulting value is always safe — `if x then` doesn't
--- perform arithmetic, so a secret-tainted name passes through unchanged.
--- Callers that want the actual value should still go through the full
--- API (this helper only exposes position 1).
---
--- @param fn function|nil  the API to call (may be nil on older clients)
--- @return any  fn's first return value, or nil when fn is missing
function Compat._firstReturn(fn, ...)
    if not fn then return nil end
    return (fn(...))
end

-- ---------------------------------------------------------------------------
-- Spell APIs
-- ---------------------------------------------------------------------------

-- 12.0 secret-value protection: certain spells (notably interrupts) return
-- "secret" timing values from C_Spell.GetSpellCooldown. Comparing or doing
-- arithmetic on a secret value from tainted (addon) execution errors out,
-- and there is NO addon-side strip: securecallfunction does not clear our
-- own taint, tonumber/tostring propagate the flag, and `+0` arithmetic is
-- itself the operation that errors. The supported pattern (per Cell et al.
-- in 12.0) is to detect via `issecretvalue()` and degrade gracefully —
-- pass timing through opaquely (Blizzard C methods like Cooldown:SetCooldown
-- handle secret values fine) and use the plain boolean `info.isActive` for
-- "is on cooldown" decisions.

--- Cooldown info for a spell. LibKa0s-Compat-1.0's member: C_Spell.GetSpellCooldown,
--- authoritative where it exists, then the pre-12.0 global with isActive derived from
--- a plain duration (and a legacy isEnabled of 0 read as disabled).
-- @param spellID number
-- @return startTime, duration, isEnabled, modRate, isActive -- always five values
--   On error / no cooldown: 0, 0, false, 1, false
--   startTime/duration/modRate may be "secret" — never compare or do
--   arithmetic on them in tainted scope; pass them straight to C-side APIs
--   (Cooldown:SetCooldown) or gate with Compat.IsSecret first.
Compat.GetSpellCooldown = CompatLib and CompatLib.GetSpellCooldown
    or function() return 0, 0, false, 1, false end

--- Secret-safe cooldown handle for a spell.
-- @param spellID number
-- @return CooldownDuration|nil  An opaque duration object as returned by
--   C_Spell.GetSpellCooldownDuration. Useful methods:
--     :GetRemainingDuration()           — returns the seconds remaining.
--                                         **Plain number out of combat,
--                                         secret-tainted in combat.** Only
--                                         pass directly into a Blizzard C
--                                         method (FontString:SetFormattedText,
--                                         Cooldown:SetCooldownFromDurationObject
--                                         et al.) — never bind it to a Lua
--                                         local for compare / format /
--                                         tostring, or you'll get
--                                         "attempt to compare local
--                                         '...' (a secret number value)".
--     :EvaluateRemainingDuration(curve) — pass remaining through a numeric
--                                         or color curve; same caveat
--                                         applies to the result.
--     :EvaluateTotalDuration(curve)     — same, but against the cooldown's
--                                         TOTAL length. This is the one that
--                                         separates a GCD lockout from a real
--                                         cooldown, since the two are
--                                         indistinguishable by remaining time
--                                         once the real one nears its end.
--     The object itself can be handed straight to
--     Cooldown:SetCooldownFromDurationObject for the radial swipe — that C
--     method handles the secret value internally.
--   Returns nil only when the API is missing (pre-12.0 client).
--
--   It does NOT return nil for a spell that is off cooldown — measured on
--   12.0.7, an idle spell yields a live but ZEROED object (GetTotalDuration
--   0, IsActive false, HasExpired true). So a non-nil handle is not a
--   "this spell is on cooldown" signal. Gate on the plain `isActive` from
--   Compat.GetSpellCooldown instead (what Cooldowns:PollSpell does, which is
--   why it only fetches the handle once isActive is already true).
--
--   Every getter on the returned object EXCEPT HasSecretValues() is
--   secret-tainted in combat — including the booleans, which therefore
--   cannot be branched on. See docs/midnight-quirks.md for the measured
--   table.
--
-- This is the API to reach for whenever you need timing info for a watched
-- spell — it works for both interrupt-style protected spells (whose raw
-- start/duration come back as 12.0 "secret values" that error on any
-- arithmetic / comparison) and ordinary spells alike.
function Compat.GetSpellCooldownDuration(spellID)
    if _G.C_Spell and _G.C_Spell.GetSpellCooldownDuration then
        return _G.C_Spell.GetSpellCooldownDuration(spellID)
    end
    return nil
end

--- File ID of the spell's icon texture. LibKa0s-Compat-1.0's member: exactly one
--- value (the client's second return, the original icon, is dropped).
-- @param spellID number|string
-- @return number|nil  fileID suitable for Texture:SetTexture()
Compat.GetSpellTexture = CompatLib and CompatLib.GetSpellTexture
    or function() return nil end

--- Basic spell info. LibKa0s-Compat-1.0's member: C_Spell.GetSpellInfo flattened and
--- authoritative, else the legacy global remapped from its real shape (rank dropped).
--- A typed NAME resolves too -- settings/Spells.lua and core/KickCD.lua read the
--- spellID off position 6.
-- @param spellID number|string
-- @return name, iconID, castTime, minRange, maxRange, spellID -- or a single nil
Compat.GetSpellInfo = CompatLib and CompatLib.GetSpellInfo
    or function() return nil end

--- The spell an aura or a form currently puts in `spellID`'s place, or nil when the client answers
--- none (the WoW Forever port, MKF-KC-10). C_Spell.GetOverrideSpell answers the id itself when
--- nothing overrides it; a secret or non-numeric answer reads as none. core/SpellRanks.lua asks it,
--- on WoW Forever only, for the families defaults/SpellRanks_Forever.lua declares (Feral Charge).
-- @param spellID number
-- @return number|nil
function Compat.GetOverrideSpell(spellID)
    local spell = _G.C_Spell
    if not (spell and spell.GetOverrideSpell) or type(spellID) ~= "number" then return nil end
    local id = spell.GetOverrideSpell(spellID)
    if id == nil or Compat.IsSecret(id) or type(id) ~= "number" or id <= 0 then return nil end
    return id
end

--- Charge info for a spell that has charges (Mind Freeze talents etc.).
-- @param spellID number
-- @return currentCharges, maxCharges, cooldownStartTime, cooldownDuration
--   Returns nil for spells without charges.
function Compat.GetSpellCharges(spellID)
    if _G.C_Spell and _G.C_Spell.GetSpellCharges then
        local c = _G.C_Spell.GetSpellCharges(spellID)
        if c then
            return c.currentCharges, c.maxCharges,
                   c.cooldownStartTime, c.cooldownDuration
        end
        return nil
    end
    if _G.GetSpellCharges then
        return _G.GetSpellCharges(spellID)
    end
    return nil
end

-- The spellbook banks (Enum.SpellBookSpellBank), with the documented values where the enum is
-- missing. Read at call time.
local BANK_PLAYER, BANK_PET = 0, 1

local function spellBank(name, fallback)
    local banks = _G.Enum and _G.Enum.SpellBookSpellBank
    local v = banks and banks[name]
    if type(v) == "number" then return v end
    return fallback
end

--- Whether the spell is actually accessible to the player right now.
-- Distinguishes "known to the spell DB" (which `GetSpellInfo` answers) from
-- "the player can currently cast this" (which is what we want for the icon
-- grid — choice-node siblings like Gorefiend's Grasp / Abomination Limb
-- must NOT both render when only one is picked).
--
-- Three rungs of C_SpellBook, the namespace both clients carry (MKF-KC-03, the WoW Forever port).
-- They are exactly what the deprecated IsPlayerSpell / IsSpellKnown shims called
-- (Blizzard_DeprecatedSpellBook/Deprecated_SpellBook.lua, identical on both clients), and those
-- shims load only while the CVar loadDeprecationFallbacks is on, so a client that drops them would
-- have made every spell unavailable.
--   1. IsSpellKnown(id, Player) -- IsPlayerSpell's body: the vast majority of cases, including
--      talent choice nodes (only the chosen branch answers true).
--   2. IsSpellInSpellBook(id, Player, false) -- IsSpellKnown(id)'s body: spells in the player's
--      spellbook that rung 1 misses (some racials, profession spells).
--   3. IsSpellInSpellBook(id, Pet, false) -- IsSpellKnown(id, true)'s body: pet spells used as
--      cast-stoppers, Counter Shot (147362), Spell Lock (19647; 19244 and 19647 on WoW Forever),
--      Optical Blast (119910), which appear only while the right pet is summoned. So a pet spell
--      hides while its pet is away, which matches "show only what's available right now."
-- On WoW Forever each rank is its own spell id, and a rank answers for itself only.
-- @param spellID number
-- @return bool
function Compat.IsSpellAvailable(spellID)
    if type(spellID) ~= "number" then return false end
    local book = _G.C_SpellBook
    if not (book and book.IsSpellKnown and book.IsSpellInSpellBook) then return false end
    local player, pet = spellBank("Player", BANK_PLAYER), spellBank("Pet", BANK_PET)
    if book.IsSpellKnown(spellID, player) then return true end
    if book.IsSpellInSpellBook(spellID, player, false) then return true end
    if book.IsSpellInSpellBook(spellID, pet, false) then return true end
    return false
end

--- Whether the spell is currently usable (resources / range / silence).
-- @param spellID number
-- @return usable (bool), noMana (bool)
function Compat.IsSpellUsable(spellID)
    if _G.C_Spell and _G.C_Spell.IsSpellUsable then
        local r1, r2 = _G.C_Spell.IsSpellUsable(spellID)
        -- Some Midnight builds return a SpellUsabilityInfo table,
        -- others return two booleans directly. Cover both.
        if type(r1) == "table" then
            return r1.usable == true, r1.noMana == true
        end
        return r1 == true, r2 == true
    end
    if _G.IsUsableSpell then
        local u, n = _G.IsUsableSpell(spellID)
        return u == true or u == 1, n == true or n == 1
    end
    return true, false
end

-- ---------------------------------------------------------------------------
-- Item APIs (KickCD#5: an item tracked beside the spells, the player's own)
-- ---------------------------------------------------------------------------
--
-- Each reader asks the C_Item member first, then the legacy global both clients may still carry,
-- and answers a fixed value when neither exists. Item cooldowns are not cooldown-restricted on
-- Retail (C_Item.GetItemCooldown declares no secret predicate; ConsumableMaster's
-- core/MacroDisplay.lua reads the plain triple in combat), but core/Items.lua still tests every
-- number through Compat.IsSecret before comparing it.

--- The item's cooldown. C_Item.GetItemCooldown, then C_Container.GetItemCooldown, then the global.
-- @param itemID number
-- @return startTime, duration, enable -- 0, 0, false when no reader exists
function Compat.GetItemCooldown(itemID)
    local item, container = _G.C_Item, _G.C_Container
    local fn = (item and item.GetItemCooldown) or (container and container.GetItemCooldown)
        or _G.GetItemCooldown
    if not fn then return 0, 0, false end
    return fn(itemID)
end

--- The item's icon file id, from the instant (uncached-safe) lookup.
-- @param itemID number
-- @return number|nil
-- GetItemInfoInstant first: it answers nil for an id the game does not have, which is what
-- core/Items.lua's Exists asks (GetItemIconByID hands back a question mark for anything).
function Compat.GetItemIcon(itemID)
    local item = _G.C_Item
    local fn = (item and item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if fn then return (select(5, fn(itemID))) end
    if item and item.GetItemIconByID then return item.GetItemIconByID(itemID) end
    return nil
end

--- The item's name, or nil while the client has not cached the item yet.
-- @param itemID number
-- @return string|nil
function Compat.GetItemName(itemID)
    local item = _G.C_Item
    if item and item.GetItemNameByID then return item.GetItemNameByID(itemID) end
    local fn = (item and item.GetItemInfo) or _G.GetItemInfo
    if not fn then return nil end
    return (fn(itemID))
end

--- Ask the client to cache the item, so a later Compat.GetItemName answers. Absent: nothing.
-- @param itemID number
function Compat.RequestLoadItem(itemID)
    local item = _G.C_Item
    if item and item.RequestLoadItemDataByID then item.RequestLoadItemDataByID(itemID) end
end

--- How many of the item the player carries (the bags, equipped items included). Absent: 0.
-- @param itemID number
-- @return number
function Compat.GetItemCount(itemID)
    local item = _G.C_Item
    local fn = (item and item.GetItemCount) or _G.GetItemCount
    if not fn then return 0 end
    return fn(itemID) or 0
end

--- Whether the player has the item equipped (a trinket). Absent: false.
-- @param itemID number
-- @return boolean
function Compat.IsEquippedItem(itemID)
    local item = _G.C_Item
    local fn = (item and item.IsEquippedItem) or _G.IsEquippedItem
    if not fn then return false end
    return fn(itemID) and true or false
end

-- ---------------------------------------------------------------------------
-- Specialization APIs
-- ---------------------------------------------------------------------------
--
-- 12.0 (Midnight) moved the specialization query behind the C_SpecializationInfo
-- namespace; the bare globals GetSpecialization / GetSpecializationInfo are the
-- deprecated pre-11.x seam. Route every caller through Compat so feature modules
-- never touch the deprecated globals directly (compat). Both members are
-- LibKa0s-Compat-1.0's: GetSpecialization returns the active spec INDEX;
-- GetSpecializationInfo(index) returns (id, localizedName, description, iconID,
-- role, ...), and answers nil for a nil index without calling the client.

--- Active specialization index (or nil if unavailable). Exactly one value.
-- @return number|nil
Compat.GetSpecialization = CompatLib and CompatLib.GetSpecialization
    or function() return nil end

--- Specialization info for a spec index. Multi-return passthrough of the
--- underlying API (id, localizedName, description, iconID, role, ...).
-- @param index number
Compat.GetSpecializationInfo = CompatLib and CompatLib.GetSpecializationInfo
    or function() return nil end

--- How many specs a class has. The namespaced C_SpecializationInfo member on both clients
--- (MKF-KC-04): the bare GetNumSpecializationsForClassID is Blizzard_DeprecatedSpecialization's
--- alias of it, loaded on Retail only while the CVar loadDeprecationFallbacks is on and not at all
--- on WoW Forever, where a class has one spec. Absent member: 0.
-- @param classID number
-- @return number
function Compat.GetNumSpecializationsForClassID(classID)
    local info = _G.C_SpecializationInfo
    local fn = info and info.GetNumSpecializationsForClassID
    if not fn then return 0 end
    return fn(classID) or 0
end

--- The playable class ids, in the client's order (MKF-KC-13, factcheck E). On WoW Forever,
--- C_SpecializationInfo.GetAllClassIDs (Forever's alone): its nine ids are 1-5, 7, 8, 9 and 11, so a
--- 1..GetNumClasses loop would never reach Druid. Elsewhere, and on a Forever client without that
--- member, 1..GetNumClasses as before. A fresh array per call; empty when neither answers.
-- @return number[]
function Compat.ClassIDs()
    local info = _G.C_SpecializationInfo
    if Compat.IsForever and Compat.IsForever() and info and info.GetAllClassIDs then
        local ids = info.GetAllClassIDs()
        if type(ids) == "table" then
            local out = {}
            for i, id in ipairs(ids) do out[i] = id end
            return out
        end
    end
    local out = {}
    if _G.GetNumClasses then
        for classID = 1, _G.GetNumClasses() do out[classID] = classID end
    end
    return out
end

--- A class's spec by index: the client global on both clients (there is no namespaced form).
--- Multi-return passthrough (specID, localizedName, description, iconID, role, ...). Absent: nil.
-- @param classID number
-- @param index number
function Compat.GetSpecializationInfoForClassID(classID, index)
    local fn = _G.GetSpecializationInfoForClassID
    if not fn then return nil end
    return fn(classID, index)
end

-- ---------------------------------------------------------------------------
-- Unit and cast readers (the simulator's seam answers these; docs/compat-layer.md)
-- ---------------------------------------------------------------------------
--
-- Host contract H1: every client read the simulator has to answer goes through
-- NS.Compat and is read off the table at CALL time, never captured in a local at
-- load. Each reader is a raw passthrough that answers its documented absent value
-- when the client API is missing. Values pass through untouched: a secret-tainted
-- return reaches the caller exactly as the inline `_G.Unit*` read used to hand it
-- over (docs/midnight-quirks.md), and no reader compares or formats anything.
-- Compat.DebugInterrupt and modules/Castbar_Debug.lua stay on the raw client on
-- purpose: they dump the REAL client, which is what a bug report wants.

--- Does `unit` exist? Absent API: false.
function Compat.UnitExists(unit)
    if not _G.UnitExists then return false end
    return _G.UnitExists(unit)
end

--- Can the player attack `unit`? The player is always the first argument at every
--- call site. Absent API: TRUE, which preserves the old
--- `if _G.UnitCanAttack and not _G.UnitCanAttack(...)` gate: a missing API never vetoed.
function Compat.UnitCanAttack(unit)
    if not _G.UnitCanAttack then return true end
    return _G.UnitCanAttack("player", unit)
end

--- Is `unit` dead? Absent API: false.
function Compat.UnitIsDead(unit)
    if not _G.UnitIsDead then return false end
    return _G.UnitIsDead(unit)
end

--- Raw multi-return passthrough of UnitCastingInfo (notInterruptible at 8). Absent: nil.
function Compat.UnitCastingInfo(unit)
    if not _G.UnitCastingInfo then return nil end
    return _G.UnitCastingInfo(unit)
end

--- Raw multi-return passthrough of UnitChannelInfo (notInterruptible at 7). Absent: nil.
function Compat.UnitChannelInfo(unit)
    if not _G.UnitChannelInfo then return nil end
    return _G.UnitChannelInfo(unit)
end

--- The cast's CastingDuration object (plain-number methods). Absent: nil.
function Compat.UnitCastingDuration(unit)
    if not _G.UnitCastingDuration then return nil end
    return _G.UnitCastingDuration(unit)
end

--- The channel's CastingDuration object. Absent: nil.
function Compat.UnitChannelDuration(unit)
    if not _G.UnitChannelDuration then return nil end
    return _G.UnitChannelDuration(unit)
end

--- A fresh duration object running `duration` seconds from `startTime`, or nil on any
--- failure (namespace missing, constructor or setter raising). PURE in the simulator's
--- seam: a constructor answers for nobody, so the seam never replaces it. The setter
--- name `SetTimeFromStart` is to be confirmed in the client by smoke check SM-KC-1.
function Compat.NewDuration(startTime, duration)
    local du = _G.C_DurationUtil
    if not (du and du.CreateDuration) then return nil end
    local ok, d = pcall(du.CreateDuration)
    if not (ok and d) then return nil end
    if not pcall(d.SetTimeFromStart, d, startTime, duration) then return nil end
    return d
end

-- ---------------------------------------------------------------------------
-- Cast / channel info (target cast bar)
-- ---------------------------------------------------------------------------
--
-- 12.0 secret-value protection: UnitCastingInfo / UnitChannelInfo positions
-- 4-5 (startTimeMS / endTimeMS) come back tainted in combat for spells the
-- player can interrupt with a protected interrupt. C_Spell.GetSpellInfo's
-- ENTIRE return table is also secret-tainted in that scenario (every
-- field — castTime, iconID, ...). Doing arithmetic / comparison / format
-- on a secret raises a Lua error in tainted (addon) scope, and the usual
-- "detox" workarounds (tonumber, +0, securecallfunction) don't help.
--
-- Solution: never read the secret timestamps. Blizzard ships
-- UnitCastingDuration(unit) / UnitChannelDuration(unit) which return a
-- CastingDuration object whose :GetTotalDuration / :GetElapsedDuration /
-- :GetRemainingDuration / :GetStartTime / :GetEndTime methods all return
-- PLAIN numbers — safe to compare, format, and feed straight into
-- StatusBar:SetValue. Conceptually identical to the CooldownDuration
-- object KickCD already consumes in modules/Cooldowns.lua, EXCEPT the
-- cast variant's
-- :GetRemainingDuration stays plain in combat (cooldown's goes secret —
-- they are different objects despite the similar shape).
--
-- We pull `name` / `texture` / `notInterruptible` / `spellID` straight
-- out of UnitCastingInfo without inspection. They may be secret-tainted
-- in combat, but the consumers we feed them to (Texture:SetTexture,
-- FontString:SetText, C_CurveUtil.EvaluateColorValueFromBoolean) accept
-- secret values without erroring — Blizzard's protection is on
-- arithmetic, not on UI rendering. Storing them as Lua locals is fine
-- as long as we never compare or format them ourselves.
--
-- Record shape:
--   { name, texture, spellID, notInterruptible, isChannel,
--     duration }                         -- CastingDuration object

--- A cast's notInterruptible as the sinks take it (MKF-KC-05): a PLAIN nil reads false, so the
--- cast is interruptible, and anything else passes through untouched. The flag is documented
--- `Nilable = true` on both clients while Frame:SetAlphaFromBoolean and
--- C_CurveUtil.EvaluateColorValueFromBoolean take a non-nil bool; Retail never hands nil for a live
--- cast, WoW Forever might. A secret is tested FIRST, before anything compares it, and comes back as
--- it came. PURE to the simulator's seam: it reads nothing.
--- @param flag any
--- @return any
function Compat.InterruptFlag(flag)
    if Compat.IsSecret(flag) then return flag end
    if flag == nil then return false end
    return flag
end

local function buildCastRecord(name, texture, notInterruptible, spellID,
                               isChannel, duration)
    return {
        name             = name,
        texture          = texture,
        spellID          = spellID,
        notInterruptible = notInterruptible,  -- may be secret; only feed to
                                              -- C_CurveUtil, never compare
        isChannel        = isChannel and true or false,
        duration         = duration,          -- CastingDuration; methods
                                              -- return plain numbers
    }
end

-- The raw UnitCastingInfo.notInterruptible field reports whether the
-- spell is FLAGGED uninterruptible — i.e. whether spell-interrupt
-- mechanics work on it AT ALL (Counterspell, Mind Freeze, Polymorph
-- in PvP, ...). It does NOT consider the per-player practical
-- interruptibility: you can't interrupt a friendly cast, you can't
-- interrupt your own self-cast, regardless of the API flag.
--
-- For the cast bar's color logic, "I can interrupt this" is the
-- useful question, so we override notInterruptible to true (force
-- "uninterruptible" visuals) when the player can't attack the unit.
-- This catches mount casts on yourself, friendly NPC casts, etc.
-- For hostile units the raw API flag is returned unchanged.
local function effectiveNotInterruptible(unit, raw)
    -- Compat.UnitCanAttack answers true with the API absent, so an absent API still never
    -- forces the override. Read through the table at call time (H1).
    if unit and not Compat.UnitCanAttack(unit) then
        return true
    end
    return Compat.InterruptFlag(raw)
end

--- Casting info for a unit, secret-value safe. Reads Compat.UnitCastingInfo /
--- Compat.UnitCastingDuration through the table at call time, so a swapped member
--- (the simulator's seam) answers here too.
-- @param unit string ("target", "focus", ...)
-- @return record (table)|nil   nil when the unit isn't casting AND isn't channeling.
function Compat.GetCastingInfo(unit)
    local name, _, texture, _, _, _, _, notInterruptible, spellID =
        Compat.UnitCastingInfo(unit)
    if name then
        local duration = Compat.UnitCastingDuration(unit)
        return buildCastRecord(
            name, texture, effectiveNotInterruptible(unit, notInterruptible),
            spellID, false, duration)
    end
    return Compat.GetChannelInfo(unit)
end

-- The "is this unit's cast one I should react to" feature decision used
-- to live here as Compat.IsHostileUnitCasting / Compat.ApplyInterruptibleAlpha.
-- Both are NOT API-shape normalization — they encode the addon's shared
-- visibility / glow gating policy and are now owned by core/State.lua
-- (KickCD.State.IsHostileUnitCasting / KickCD.State.ApplyInterruptibleAlpha).
-- Compat keeps the raw GetCastingInfo / GetChannelInfo shims above; reach
-- for State.* when you need the feature decision.

-- ── /kcd debug interrupt ────────────────────────────────────────────────────

-- Renderers by Lua type, so safeRender below is one lookup instead of a
-- ladder. Every entry is total: none of them can raise on the value it is
-- reached for.
local RENDER_BY_TYPE = {
    string  = function(v) return ("%q"):format(v) end,
    number  = tostring,
    boolean = tostring,
    ["nil"] = function() return "nil" end,
}

-- Stringify a value safely in tainted scope: secret → NS.SECRET (LibKa0s-Core-1.0
-- `lib.SECRET`, published by core/CoreSetup.lua on both paths), otherwise the
-- usual tostring (or "%q" for strings to quote them). NS.SECRET is read at call
-- time: this file loads before core/CoreSetup.lua, but the dump runs long after.
local function safeRender(value)
    if Compat.IsSecret(value) then
        return NS.SECRET
    end
    local t = type(value)
    local render = RENDER_BY_TYPE[t]
    if render then return render(value) end
    return "<" .. t .. ">"
end

-- One annotated line per reported value. The column widths are what make a
-- pasted dump line up and diff cleanly against another user's — leave them be.
local function describe(out, label, value)
    local t = type(value)
    local secret = Compat.IsSecret(value)
    out(("  %-20s type=%-8s isSecret=%-5s value=%s"):format(
        label, t, tostring(secret), safeRender(value)))
end

-- Position labels for the two cast APIs — the only difference between the two
-- dumps. UnitChannelInfo's signature is one position shorter than
-- UnitCastingInfo's: there is no isTradeSkill at 6, so notInterruptible lands
-- at 7 (not 8) and spellID at 8 (not 9). The numbering is spelled out rather
-- than derived because it is exactly what the reader diffs against.
local CASTING_FIELDS = {
    "1 name", "2 displayName", "3 texture", "4 startTimeMS", "5 endTimeMS",
    "6 isTradeSkill", "7 castID", "8 notInterruptible", "9 spellID",
}
local CHANNEL_FIELDS = {
    "1 name", "2 displayName", "3 texture", "4 startTimeMS", "5 endTimeMS",
    "6 isTradeSkill", "7 notInterruptible", "8 spellID",
}

-- Dump one API's return positions, or the idle line when nothing is in
-- progress. The varargs are the API's RAW returns: they are never concatenated
-- or formatted here, only handed one at a time to describe/safeRender.
local function dumpPositions(out, title, idle, fields, ...)
    local first = select(1, ...)
    if not first then
        out(title .. ": " .. idle)
        return
    end
    out(title .. " positions")
    for i = 1, #fields do
        describe(out, fields[i], (select(i, ...)))
    end
end

-- Report what the addon-wide visibility / glow logic decided. The visibility
-- mode is the addon-wide setting; per-icon glow triggers live in
-- units.<unit>.icons.{primary,secondary}GlowTrigger.
local function dumpVisibilityGate(out, unit)
    local profile = NS.db and NS.db.profile
    local mode = (profile and profile.visibility) or "always"
    out(("addon visibility mode = %s"):format(tostring(mode)))
    -- SC-8: the unit's own Unit visibility and the mode that governs it.
    local own = profile and profile.units and profile.units[unit] and profile.units[unit].visibility
    out(("unit visibility       = %s -> %s"):format(tostring(own or "general"),
        tostring(NS.Units and NS.Units.VisibilityMode and NS.Units.VisibilityMode(unit) or mode)))
    local icons = (NS.Units and NS.Units.Icons and NS.Units.Icons(unit)) or {}
    out(("primary glow trigger   = %s"):format(tostring(icons.primaryGlowTrigger)))
    out(("secondary glow trigger = %s"):format(tostring(icons.secondaryGlowTrigger)))
end

--- Print a verbose diagnostic dump of the unit's cast state. Wired to
--- `/kcd debug interrupt` — used to verify whether `notInterruptible`
--- is in fact coming back secret-tainted in the user's 12.0 client
--- (the root cause of the "uninterruptible cast still shows" bug
--- before the alpha-mask refactor).
---
--- Every value pulled from a `Unit*` API is funneled through
--- `safeRender` first because in combat *any* string field
--- (name, displayName, texture, even UnitName) can come back
--- secret-tainted. tostring/format on a secret propagate the taint
--- and table.concat on the resulting string then errors out — that's
--- why a naive "tostring(name)" inside :format() blew up combat.
---
--- `emit` is the line sink: omitted, every line goes to chat through
--- NS.Util.print exactly as before; the diagnostics report passes its own
--- sink to route the same lines into the debug console.
--- @param unit string|nil  default "target"
--- @param emit function|nil  (line) -> (), default NS.Util.print
function Compat.DebugInterrupt(unit, emit)
    -- Reads the raw client (_G.Unit*) on purpose, NOT the Compat unit readers: this dumps
    -- the REAL client, which is what a bug report wants, even while a simulation runs.
    local out = emit or NS.Util.print
    unit = unit or "target"

    if not (_G.UnitExists and _G.UnitExists(unit)) then
        out("DebugInterrupt: unit '" .. unit .. "' does not exist")
        return
    end

    -- The whole character name (First Surname on WoW Forever; forever-quirks-§4) through
    -- Compat.UnitCharacterName, which is PURE to the seam and so reads the real client too. canAttack
    -- is tested for a secret before it is branched on (MKF-KC-06).
    local rawName  = Compat.UnitCharacterName(unit)
    local canAttack = _G.UnitCanAttack and _G.UnitCanAttack("player", unit)
    local attackText = Compat.IsSecret(canAttack) and NS.SECRET or tostring(canAttack and true or false)
    out(("DebugInterrupt: unit=%s name=%s canAttack=%s"):format(
        unit, safeRender(rawName), attackText))

    if _G.UnitCastingInfo then
        dumpPositions(out, "UnitCastingInfo", "not casting", CASTING_FIELDS,
            _G.UnitCastingInfo(unit))
    end

    if _G.UnitChannelInfo then
        dumpPositions(out, "UnitChannelInfo", "not channeling", CHANNEL_FIELDS,
            _G.UnitChannelInfo(unit))
    end

    out(("State.IsHostileUnitCasting(%s) = %s"):format(
        unit, tostring(NS.State.IsHostileUnitCasting(unit))))

    dumpVisibilityGate(out, unit)
end

--- Channel info for a unit, secret-value safe. Same record shape as the
--- cast variant. Channels run total → 0 (full to empty); the consumer
--- chooses elapsed-vs-remaining for the bar value.
function Compat.GetChannelInfo(unit)
    -- UnitChannelInfo's signature is one position shorter than
    -- UnitCastingInfo: there's no isTradeSkill at position 6, so
    -- notInterruptible lands at 7 (not 8) and spellID at 8 (not 9).
    -- Read through the table at call time (H1); absent API answers nil.
    local name, _, texture, _, _, _, notInterruptible, spellID =
        Compat.UnitChannelInfo(unit)
    if not name then return nil end
    local duration = Compat.UnitChannelDuration(unit)
    return buildCastRecord(
        name, texture, effectiveNotInterruptible(unit, notInterruptible),
        spellID, true, duration)
end
